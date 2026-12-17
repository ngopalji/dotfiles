-- Rex config, migrated from tmux, Herdr, Ghostty and iTerm2.

-- Prefix ctrl+s (tmux and Herdr). ctrl+s twice sends ctrl+s to the program.
rex.bind("ctrl+s>ctrl+s", "pane.send_key", { key = "ctrl+s" })

-- tmux (~/.tmux.conf)
rex.bind("ctrl+s>r", "client.config.reload")
rex.bind("ctrl+s>shift+\\", "pane.split", { direction = "right" })
rex.bind("ctrl+s>-", "pane.split", { direction = "down" })
rex.bind("ctrl+s>m", "pane.zoom")

-- tmux `bind -r`: repeat mode, entered with ctrl+s then ctrl+r
rex.mode("repeat", { exclusive = true })
rex.bind("ctrl+s>ctrl+r", "client.mode.enter", { name = "repeat" })
rex.bind("repeat/enter", "client.mode.exit")
rex.bind("repeat/escape", "client.mode.exit")
rex.bind("repeat/h", "pane.resize", { amount = 5, direction = "left" })
rex.bind("repeat/j", "pane.resize", { amount = 5, direction = "down" })
rex.bind("repeat/k", "pane.resize", { amount = 5, direction = "up" })
rex.bind("repeat/l", "pane.resize", { amount = 5, direction = "right" })
rex.bind("repeat/m", "pane.zoom")

-- Herdr (~/.config/herdr/config.toml)
rex.bind("ctrl+h", "pane.focus", { direction = "left" })
rex.bind("ctrl+j", "pane.focus", { direction = "down" })
rex.bind("ctrl+k", "pane.focus", { direction = "up" })
rex.bind("ctrl+l", "pane.focus", { direction = "right" })
rex.bind("alt+h", "pane.resize", { direction = "left" })
rex.bind("alt+j", "pane.resize", { direction = "down" })
rex.bind("alt+k", "pane.resize", { direction = "up" })
rex.bind("alt+l", "pane.resize", { direction = "right" })
rex.bind("ctrl+s>g", "session.switch")

-- Herdr resize mode, entered with ctrl+s then shift+r
rex.mode("resize", { exclusive = true })
rex.bind("resize/enter", "client.mode.exit")
rex.bind("resize/escape", "client.mode.exit")
rex.bind("ctrl+s>shift+r", "client.mode.enter", { name = "resize" })
rex.bind("resize/left", "pane.resize", { direction = "left" })
rex.bind("resize/down", "pane.resize", { direction = "down" })
rex.bind("resize/up", "pane.resize", { direction = "up" })
rex.bind("resize/right", "pane.resize", { direction = "right" })

-- iTerm2 (GlobalKeyMap): shift+enter sends a newline
rex.bind("shift+enter", "pane.send_key", { key = "ctrl+j" })

-- Sidebar mode, entered with ctrl+s then o. j/k walk the tabs, h/l walk the
-- sessions, 1-9 jump to a tab, u marks the tab unread, o shows or hides the
-- sidebar, / jumps to the tab filter.
rex.mode("sidebar", { exclusive = true })
rex.bind("ctrl+s>o", "client.mode.enter", { name = "sidebar" })
rex.bind("sidebar/enter", "client.mode.exit")
rex.bind("sidebar/escape", "client.mode.exit")
rex.bind("sidebar/j", "client.tab.next")
rex.bind("sidebar/k", "client.tab.previous")
rex.bind("sidebar/h", "session.previous")
rex.bind("sidebar/l", "session.next")
rex.bind("sidebar/o", "client.sidebar.toggle")
rex.bind("sidebar/u", "client.tab.unread", { unread = true })
for i = 1, 9 do
  rex.bind("sidebar/" .. i, "client.tab.goto", { index = i })
end
rex.action {
  name = "sidebar_filter",
  title = "Leave Sidebar Mode and Filter Tabs",
  run = function()
    rex.client.queue("client.mode.exit")
    rex.client.queue("client.sidebar.filter.focus")
  end,
}
rex.bind("sidebar//", "sidebar_filter")

-- New named session: ctrl+s n asks for a name, creates the session and switches to it
rex.action{
  name  = "new_named_session",
  title = "New Session with Name…",
  run   = function(ctx, args)
    local name = rex.ui.input{
      title       = "New session",
      placeholder = "Session name",
      confirm     = "Create session",
    }
    if name == nil then return end
    name = name:match("^%s*(.-)%s*$")
    local params = {
      initial_windows = {
        { layout = { block = { flavor = "com.superlogical.terminal.shell" } } },
      },
    }
    if name ~= "" then params.label = name end
    local s, err = rex.call("session.create", params)
    if s == nil then error(err, 0) end
    rex.client.queue("session.select", { session_id = s.session_id })
  end,
}
rex.bind("ctrl+s>n", "new_named_session")

-- Type here, send there: ctrl+s i opens a box in the app (typing is local, so a slow
-- link to the server doesn't lag), then pastes the text into the focused pane and presses Enter
rex.action{
  name  = "compose_send",
  title = "Type Here, Send to Pane…",
  run   = function(ctx, args)
    local text = rex.ui.input{
      title       = "Send to pane",
      placeholder = "Type your message",
      confirm     = "Send",
    }
    if text == nil or text == "" then return end
    local target = {
      session_id = (ctx and ctx.session_id) or rex.session_id,
      block_id   = (ctx and ctx.block_id) or rex.block_id,
    }
    local function send(event)
      local _, err = rex.call("block.event", { session_id = target.session_id, block_id = target.block_id, event = event })
      if err then error(err, 0) end
    end
    send{ type = "paste", payload = { text = text } }
    rex.sleep(0.2)
    send{ type = "key", payload = { key = "enter" } }
  end,
}
rex.bind("ctrl+s>i", "compose_send")
