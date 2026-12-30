-- Rex key bindings, matching kitty (shared/base/home/dotfiles/config/kitty/common.conf).

-- Tabs: ctrl+N as in kitty, cmd+N kept.
for i = 1, 9 do
  rex.bind("ctrl+" .. i, "client.tab.goto", { index = i })
  rex.bind("cmd+" .. i, "client.tab.goto", { index = i })
end
rex.bind("ctrl+shift+t", "client.tab.new")

-- Splits.
rex.bind("ctrl+shift+-", "pane.split", { direction = "down" })
rex.bind("ctrl+shift+\\", "pane.split", { direction = "right" })

-- Pane focus.
for key, dir in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
  rex.bind("ctrl+shift+" .. key, "pane.focus", { direction = dir })
end
for _, dir in ipairs({ "left", "down", "up", "right" }) do
  rex.bind("ctrl+shift+" .. dir, "pane.focus", { direction = dir })
end

-- Paste, as well as cmd+v.
rex.bind("ctrl+shift+v", "pane.paste")
