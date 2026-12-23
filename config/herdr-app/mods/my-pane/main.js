// A pane's header, for layouts that frame their panes:
//   { "tab": "active", "pane": { "header": { "content": { "mod": "my-pane" } } } }
// Shows the program's icon (the app's program table), the agent's name or
// the terminal's title, the folder, and the agent's status; buttons split, zoom and close
// this pane, plus one that opens the folder in an editor. Props from the app: { pane, terminal }.
// Click: focus the pane.
// The editor button opens this same mod as a popup (props { pane, overlay }), where it
// draws the editor picker instead: VS Code or Zed for the pane's folder.
// ↑/↓ move, Enter or 1/2 opens, Esc closes. The popup stays until the editor is
// launched, so nothing in between is dropped when it closes.

import { View, div, svg, image } from "gpui-kit";
import { h_flex, v_flex } from "gpui-base";
import { panes, props, run, theme, home, layout, spaces, exec, notify, openOverlay, closeOverlay } from "herdr";

// Match the first visible tab frame, including the active child of a stack.
function paneFrame(node) {
  if (!node || node.hidden) return null;
  if (node.content?.tab && node.content.pane) return node.content.pane;
  let children = node.children ?? [];
  if (node.type === "stack") {
    const visible = children.filter(child => !child.hidden);
    children = [visible.find(child => child.id === node.active) ?? visible[0]];
  }
  for (const child of children) {
    const frame = paneFrame(child);
    if (frame) return frame;
  }
  return null;
}

function icon(p, size, color) {
  if (!p?.icon) return null;
  return p.tint ? svg(p.icon).size(size).flex_none().text_color(color) : image(p.icon).w(size).h(size).flex_none();
}

function folder(cwd) {
  if (!cwd) return "";
  const h = home();
  return cwd === h ? "~" : cwd.startsWith(h + "/") ? "~" + cwd.slice(h.length) : cwd;
}

// The machine a pane lives on: null for this computer.
function machineOf(pane) {
  for (const space of spaces()) {
    if (space.tabs.some((tab) => tab.id === pane.tab)) return space.machine;
  }
  return null;
}

// The .code-workspace files for a folder: the ones in it, or, if it has none,
// the nearest ones above it, up to the repo root (or home).
const WORKSPACE_LOOKUP = 'd="$1"; while :; do found=$(ls -1 "$d"/*.code-workspace 2>/dev/null); if [ -n "$found" ]; then printf "%s\\n" "$found"; break; fi; [ "$d" = "$HOME" ] && break; [ -d "$d/.git" ] && break; p=$(dirname "$d"); [ "$p" = "$d" ] && break; d="$p"; done; exit 0';

// bash on this computer, or on `machine` (null here). The script's first
// argument is its $0, the rest are $1, $2, …
function sh(script, args, machine) {
  return exec("bash", ["-c", script, ...args], machine ? { on: machine, timeout: 5000 } : { timeout: 5000 });
}

async function workspaceFiles(folder, machine) {
  try {
    const r = await sh(WORKSPACE_LOOKUP, ["bash", folder], machine);
    return r.stdout.split("\n").map((line) => line.trim()).filter(Boolean);
  } catch {
    return [];
  }
}

// Is `command` on the PATH of this computer, or of `machine`?
async function installed(command, machine) {
  const r = await sh('command -v "$0" >/dev/null', [command], machine);
  return r.code === 0;
}

// The editor is detached (setsid --fork) with its output away from here, so
// Herdr never waits on it and the editor outlives this window.
function launch(command, args, machine) {
  return sh('setsid --fork "$0" "$@" >/dev/null 2>&1 </dev/null &', [command, ...args], machine);
}

async function openInVSCode(pane) {
  // VS Code opens on this computer and reaches the pane's machine itself.
  if (!(await installed("code", null))) {
    notify({ title: "VS Code", body: "code is not on the PATH here.", level: "error" });
    return;
  }
  const machine = machineOf(pane);
  // A workspace file in the folder is what the editor should open, not the folder.
  const workspaces = await workspaceFiles(pane.cwd, machine);
  const workspace = workspaces[0] ?? null;
  if (workspace) {
    const name = workspace.split("/").pop();
    notify({ title: "VS Code", body: workspaces.length > 1 ? `${name} (of ${workspaces.length} workspace files)` : name, level: "info" });
  }
  const target = machine ? ["--remote", `${machine}:${workspace ?? pane.cwd}`] : [workspace ?? pane.cwd];
  await launch("code", target, null);
}

async function openInZed(pane) {
  // Zed's CLI has no remote flag: a pane on another machine opens through Zed's
  // own SSH remote (ssh://host:/path), from this computer like VS Code.
  if (!(await installed("zeditor", null))) {
    notify({ title: "Zed", body: "zeditor is not on the PATH here.", level: "error" });
    return;
  }
  const machine = machineOf(pane);
  await launch("zeditor", [machine ? `ssh://${machine}:${pane.cwd}` : pane.cwd], null);
}

const EDITORS = [
  { key: "vscode", name: "VS Code", icon: "mods/my-pane/vscode.svg", open: openInVSCode },
  { key: "zed", name: "Zed", icon: "mods/my-pane/zed.svg", open: openInZed },
];

async function openIn(editor, pane) {
  if (!pane.cwd) {
    notify({ title: editor.name, body: "This pane has no folder yet.", level: "warning" });
    return;
  }
  try {
    await editor.open(pane);
  } catch (e) {
    notify({ title: editor.name, body: String(e && e.message ? e.message : e), level: "error" });
  }
}

export default class Pane extends View {
  init(_p, cx) {
    this.hovered = false;
    this.at = 0;
    this.busy = null;
    this.handle = cx.focus_handle();
    // A header copy never takes the keyboard; the popup copy does.
    const overlay = props()?.overlay;
    if (!overlay) return;
    this.handle.focus();
    if (!this.me()) {
      notify({ title: "Open in editor", body: "No pane is focused.", level: "warning" });
      closeOverlay(overlay);
    }
  }

  // The pane this copy is about: the one it was given, else the focused one
  // (a picker opened from a key is given no pane).
  me() {
    const id = props()?.pane;
    return id ? panes().find((p) => p.pane === id) ?? null : panes().find((p) => p.focused) ?? null;
  }

  button(t, id, icon, command, args) {
    return div()
      .id(id)
      .p(3)
      .rounded(4)
      .text_color(t.dim)
      .hover((s) => s.bg(t.hover).text_color(t.foreground))
      .on_click((_e, cx) => {
        cx.stop_propagation();
        run(command, args);
      })
      .child(svg(`mods/my-pane/${icon}.svg`).size(14));
  }

  editorButton(t, id, info) {
    return div()
      .id(id)
      .p(3)
      .rounded(4)
      .flex_none()
      .text_color(t.dim)
      .hover((s) => s.bg(t.hover).text_color(t.foreground))
      .tooltip("Open this folder in an editor")
      .on_click((_e, cx) => {
        cx.stop_propagation();
        openOverlay({ mod: "my-pane", kind: "popup", width: 210, height: 96, props: { pane: info.pane } });
      })
      .child(svg("mods/my-pane/vscode.svg").size(14));
  }

  // The popup: pick the editor for the pane's folder.
  choose(i, cx) {
    const editor = EDITORS[i];
    const pane = this.me();
    if (!editor || !pane || this.busy) return;
    this.busy = editor.key;
    cx.notify();
    const overlay = props()?.overlay;
    cx.spawn(async () => {
      await openIn(editor, pane);
      if (overlay) closeOverlay(overlay);
    });
  }

  row(editor, i, t) {
    return h_flex()
      .id(`ed-${editor.key}`)
      .h(31)
      .px(8)
      .gap(9)
      .rounded(7)
      .items_center()
      .flex_none()
      .text_color(t.foreground)
      .when(i === this.at, (el) => el.bg(t.selected))
      .hover((s) => s.bg(t.hover))
      .on_hover((hovered, cx) => {
        if (hovered && this.at !== i && !this.busy) {
          this.at = i;
          cx.notify();
        }
      })
      .on_click((_e, cx) => {
        cx.stop_propagation();
        this.choose(i, cx);
      })
      .child(svg(editor.icon).size(14).flex_none().text_color(t.muted))
      .child(div().flex_1().child(editor.name))
      .child(this.busy === editor.key
        ? svg("mods/workspace-chrome/spinner.svg").size(12).flex_none().text_color(t.muted).spin(900)
        : div().text_size(11).text_color(t.dim).child(String(i + 1)));
  }

  // The popup's keys: ↑/↓ move, Enter or 1/2 opens. Esc is the app's.
  key(e, cx) {
    if (e.modifiers.control || e.modifiers.platform || e.modifiers.alt || this.busy) return;
    if (e.key === "down") this.at = (this.at + 1) % EDITORS.length;
    else if (e.key === "up") this.at = (this.at + EDITORS.length - 1) % EDITORS.length;
    else if (e.key === "enter") return this.choose(this.at, cx);
    else if (/^[1-9]$/.test(e.key)) return this.choose(Number(e.key) - 1, cx);
    else return;
    cx.notify();
  }

  menu() {
    const t = theme();
    const p = this.me();
    if (!p) return div();
    return v_flex()
      .id("editor-menu")
      .track_focus(this.handle)
      .w_full()
      .min_h(0)
      .p(5)
      .bg(t.popover)
      .text_size(12.8)
      .on_key_down((e, cx) => this.key(e, cx))
      .child(div().px(8).pt(3).pb(5).text_size(11).text_color(t.dim).truncate().child(p.cwd ? folder(p.cwd) : "No folder yet"))
      .children(EDITORS.map((editor, i) => this.row(editor, i, t)));
  }

  header() {
    const t = theme();
    const p = this.me();
    if (!p) return div();
    const name = ((p.program?.agent || p.program?.shell) && p.program.name) || p.title || p.program?.name || "shell";
    const pic = icon(p.program, 14, t.dim);
    const st = p.status;
    const pane = p.pane;
    const bottom = paneFrame(layout())?.header?.position === "bottom";
    return h_flex()
      .id(`pane-head-${pane}`)
      .size_full()
      .px(10)
      .gap(8)
      .items_center()
      .bg(t.background)
      .when(bottom, el => el.border_t(1))
      .when(!bottom, el => el.border_b(1))
      .border_color(t.border)
      .text_size(12)
      .on_hover((hovered, cx) => { this.hovered = hovered; cx.notify(); })
      .on_click(() => run("pane.focus", { pane }))
      .when(Boolean(pic), (el) => el.child(pic))
      .child(div().flex_none().truncate().max_w(260).font_medium().text_color(t.foreground).child(name))
      .child(div().flex_1().truncate().text_color(t.dim).child(folder(p.cwd)))
      .when(st === "working", el => el.child(svg("mods/workspace-chrome/spinner.svg").size(12).flex_none().text_color(t.working).spin(900)))
      .when(st === "blocked", el => el.child(div().flex_none().px(6).h(18).flex().items_center().rounded(5).bg(t.blocked + "26").text_size(10.5).font_semibold().text_color(t.blocked).child("Needs you")))
      .when(st === "done", el => el.child(div().size(7).flex_none().rounded(4).bg(t.done)))
      .when(this.hovered, el => el
        .child(this.editorButton(t, `ph-vc-${pane}`, p))
        .child(this.button(t, `ph-r-${pane}`, "split-right", "pane.split", { direction: "right", pane }))
        .child(this.button(t, `ph-d-${pane}`, "split-down", "pane.split", { direction: "down", pane }))
        .child(this.button(t, `ph-z-${pane}`, p.zoomed ? "unzoom" : "zoom", "pane.zoom", { pane }))
        .child(this.button(t, `ph-x-${pane}`, "close", "pane.close", { pane })));
  }

  render() {
    return props()?.overlay ? this.menu() : this.header();
  }
}
