hs.window.animationDuration = 0
hs.window.setShadows(false)

ext = {
  frame = {},
  win = {},
  app = {},
  utils = {},
  cache = {},
  watchers = {},
}

-- Rendered by tools templates from the host's vars.
local isMini = "${hostName}" == "Ivans-Mac-mini"
ext.host = {
  isMini = isMini,
  browser = "${defaultBrowserApp}",
  extraDisks = isMini and {
    { icon = "\u{F01BC}", path = "${externalVolume}" },
  } or {},
}

function reloadConfig(files)
  doReload = false
  for _, file in pairs(files) do
    if file:sub(-4) == ".lua" then
      doReload = true
    end
  end
  if doReload then
    hs.reload()
  end
end

myWatcher = hs.pathwatcher.new(os.getenv("HOME") .. "/.hammerspoon/", reloadConfig):start()

require("modules.apps")
require("modules.bar")
require("modules.amethyst")
require("modules.sysstats")
-- Battery reading from the battery-monitoring service on the mini.
if isMini then
  require("modules.battery")
end
