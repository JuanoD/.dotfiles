{ ... }:
let
  # --- Change these to match gmk's LAN ---
  # Free IPv4 range in the same L2 network as gmk, for MetalLB L2 advertisements.
  lbIpRange = "192.168.1.230-192.168.1.250";
  # Cilium runs without kube-proxy, so its agent needs a direct API server address.
  # 127.0.0.1 works on a single node; switch to a stable address reachable from all
  # nodes (node IP or VIP) before adding more nodes.
  apiServerHost = "127.0.0.1";
  apiServerPort = 6443;
  # Must match k3s' default --cluster-cidr.
  podCidr = "10.42.0.0/16";
  # Raise to 2/3 once a second node joins so volumes can be replicated.
  longhornReplicaCount = 1;
in
{
  den.aspects.k3s.nixos =
    { config, pkgs, ... }:
    {
      # Longhorn's host helpers (iscsiadm, mount.nfs, mkfs.ext4, nsenter) are
      # invoked from inside its containers; see nixpkgs k3s/docs/examples/STORAGE.md.
      environment.systemPackages = with pkgs; [
        kubectl
        nfs-utils
        openiscsi
        e2fsprogs
      ];
      services.openiscsi = {
        enable = true;
        name = "${config.networking.hostName}-initiatorhost";
      };
      boot.supportedFilesystems = [ "nfs" ];
      services.rpcbind.enable = true;
      # NixOS has no /usr/local/bin by default; Longhorn's container PATH expects
      # host tools there. Keep this in sync with /run/current-system/sw on rebuilds.
      systemd.tmpfiles.rules = [
        "L+ /usr/local/bin - - - - /run/current-system/sw/bin"
        "L+ /usr/local/sbin - - - - /run/current-system/sw/bin"
      ];

      users.groups.k3s-admin = { };
      users.users.juanod.extraGroups = [ "k3s-admin" ];

      # Flannel is disabled in favor of Cilium. With no CNI the node stays
      # NotReady and k3s' klipper-helm install Jobs can't create pod sandboxes,
      # so Cilium must be installed host-side (no pod sandbox). This runs the
      # cilium-cli once on first boot, idempotently; normal boots exit early.
      # (Cilium is intentionally NOT an autoDeployChart for now; migrate to
      # argocd later.)
      systemd.services.k3s-cni-bootstrap = {
        description = "Bootstrap Cilium CNI (host-side, first boot)";
        wantedBy = [ "multi-user.target" ];
        after = [ "k3s.service" ];
        wants = [ "k3s.service" ];
        path = [
          pkgs.cilium-cli
          pkgs.kubectl
          pkgs.coreutils
        ];
        environment = {
          KUBECONFIG = "/etc/rancher/k3s/k3s.yaml";
          HOME = "/root";
        };
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          Restart = "on-failure";
          RestartSec = 10;
          TimeoutStartSec = "10m";
        };
        script = ''
          until kubectl get --raw=/readyz >/dev/null 2>&1; do sleep 2; done
          # Already installed -> nothing to do (covers normal boots/reboots).
          if kubectl -n kube-system get daemonset cilium >/dev/null 2>&1; then
            exit 0
          fi
          cilium install --version 1.20.6 \
            --set kubeProxyReplacement=true \
            --set k8sServiceHost=${apiServerHost} \
            --set k8sServicePort=${toString apiServerPort} \
            --set ipam.operator.clusterPoolIPv4PodCIDRList[0]=${podCidr} \
            --set operator.replicas=1 \
            --set hubble.relay.enabled=true \
            --set hubble.ui.enabled=true
          cilium status --wait --wait-duration=5m
        '';
      };

      services.k3s = {
        enable = true;
        role = "server";
        # clusterInit = true; # only when moving to HA embedded etcd
        disable = [
          "traefik" # we manage ingress ourselves
          "servicelb" # Klipper conflicts with MetalLB
          "local-storage" # replaced by Longhorn
        ];
        extraFlags = [
          "--flannel-backend=none" # Cilium is the CNI
          "--disable-network-policy" # Cilium provides network policy
          "--disable-kube-proxy" # Cilium kube-proxy replacement from day one
          "--write-kubeconfig-mode=0640"
          "--write-kubeconfig-group=k3s-admin"
        ];

        # Cilium is installed by the host-side bootstrap unit below (not a
        # k3s autoDeployChart) so the CNI comes up without a pod sandbox.
        # Migrate to argocd later; keep the values in k3s-cni-bootstrap.

        # MetalLB: L2 mode (ARP announcements on gmk's LAN), no BGP/FRR needed.
        autoDeployCharts.metallb = {
          name = "metallb";
          repo = "https://metallb.github.io/metallb";
          version = "0.16.2";
          hash = "sha256-lmZ6gQvfm50ebTIK8WpOZsY7pWMBvCEAXmRc16HCmKQ=";
          targetNamespace = "metallb-system";
          createNamespace = true;
          values = {
            frrk8s.enabled = false;
          };
          extraDeploy = [
            {
              apiVersion = "metallb.io/v1beta1";
              kind = "IPAddressPool";
              metadata = {
                name = "lan-pool";
                namespace = "metallb-system";
              };
              spec.addresses = [ lbIpRange ];
            }
            {
              apiVersion = "metallb.io/v1beta1";
              kind = "L2Advertisement";
              metadata = {
                name = "lan-l2";
                namespace = "metallb-system";
              };
              spec.ipAddressPools = [ "lan-pool" ];
            }
          ];
        };

        # Longhorn: replicated block CSI (works with 1 replica today, attaches
        # on another node later). Creates the default StorageClass.
        autoDeployCharts.longhorn = {
          name = "longhorn";
          repo = "https://charts.longhorn.io";
          version = "1.13.1";
          hash = "sha256-jx/OaVnLb9kAIT1WormuOXZDAr/CbwjfboHRLH+DT00=";
          targetNamespace = "longhorn-system";
          createNamespace = true;
          values = {
            defaultSettings.defaultReplicaCount = longhornReplicaCount;
            longhornGlobalManager.replicas = 1;
          };
        };
      };

      networking.firewall = {
        allowedTCPPorts = [
          apiServerPort # k3s API
          80 # sample MetalLB LoadBalancer service
          # 10250 # kubelet metrics (metrics-server -> kubelet)
          # 7946 # metallb coordinator on multi-node
        ];
        allowedUDPPorts = [
          53
          # 7946 # metallb coordinator on multi-node
        ];
        # Cilium manages pod datapath; trust its interfaces so pod->host traffic
        # (e.g. hubble-relay -> hubble peer on :4244, health, host services) is
        # not dropped by the host firewall. `lxc+` matches per-pod veths (names
        # change). Note: this host uses the iptables backend; if you switch to
        # nftables, replace the wildcard with an explicit rule.
        trustedInterfaces = [
          "cilium_host"
          "cilium_net"
          "cilium_vxlan"
          "lxc+"
        ];
        # For multi-node later: 4240/TCP (Cilium health), 8472/UDP (VXLAN),
        # 2379-2380/TCP (etcd), 10250/TCP (kubelet).
      };
    };
}
