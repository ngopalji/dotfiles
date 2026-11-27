// Side chat (mod.open:sidechat, bound to ctrl-s f): forks the Claude Code session
// in the focused pane into a split on its right. The fork starts with the whole
// conversation so far; the original carries on untouched and is never typed into.
//
// How it finds the session: Herdr knows the process in the pane, and Claude Code
// keeps ~/.claude/sessions/<pid>.json for every running session. That file is
// Claude Code's own bookkeeping, not a documented interface: if it moves, this
// says "No Claude session found" rather than guessing.

import { View, div } from "gpui-kit";
import { focused, terminals, hc, exec, run, readTextFile, home, props, closeOverlay, notify, theme } from "herdr";

async function session(addr) {
  const got = await hc(["get", addr, "--json"]);
  if (got.code !== 0) throw new Error(`Can't read ${addr}`);
  const t = JSON.parse(got.stdout);
  const pids = [t.foreground?.pid, t.pid].filter(Boolean);
  // Claude started from a shell in the pane is the shell's child.
  if (t.pid) {
    const kids = await exec("pgrep", ["-P", String(t.pid)]);
    pids.push(...kids.stdout.split("\n").map((s) => s.trim()).filter(Boolean));
  }
  for (const pid of pids) {
    let text = null;
    try { text = await readTextFile(`${home()}/.claude/sessions/${pid}.json`); } catch {}
    if (!text) continue;
    const s = JSON.parse(text);
    if (s.sessionId) return s;
  }
  throw new Error(`No Claude session found in ${addr}`);
}

export default class SideChat extends View {
  init(_props, cx) {
    cx.spawn(async () => {
      try {
        await this.fork();
      } catch (e) {
        notify({ title: "Side chat", body: String(e?.message ?? e), level: "error" });
      }
      closeOverlay(props().overlay);
    });
  }

  async fork() {
    const addr = focused()?.terminal;
    if (!addr) throw new Error("Focus a Claude pane first");
    if (addr.includes("/")) throw new Error("Side chats work on this computer only for now");
    const s = await session(addr);
    const taken = new Set(terminals().filter((t) => t.state === "live").map((t) => t.name));
    let n = 1;
    while (taken.has(`side-${addr}-${n}`)) n++;
    // --parent nests it under the session it came from in the agents list;
    // --no-notify keeps hc from typing notes about it into that session.
    const made = await hc(["run", "--bg", "--json", "--parent", addr, "--no-notify", "--cwd", s.cwd, "--name", `side-${addr}-${n}`,
      "--", "claude", "--resume", s.sessionId, "--fork-session"]);
    if (made.code !== 0) throw new Error(made.stderr || "Couldn't start the side chat");
    const fork = JSON.parse(made.stdout).address;
    // The window hears about the new terminal a moment after hc returns.
    for (let i = 0; i < 25 && !terminals().some((t) => t.address === fork); i++) await exec("sleep", ["0.2"]);
    run("terminal.keep", { terminal: fork, place: "right" });
  }

  render() {
    const t = theme();
    return div().size_full().px(12).flex().items_center().bg(t.popover).text_size(12.5).text_color(t.muted).child("Opening side chat…");
  }
}
