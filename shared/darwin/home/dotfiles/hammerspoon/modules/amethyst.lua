function ext.utils.hasExternalScreen()
  for _, screen in ipairs(hs.screen.allScreens()) do
    if not (screen:name() or ""):match("^Built%-in") then
      return true
    end
  end
  return false
end

function ext.app.syncAmethyst()
  local bundleID = "com.amethyst.Amethyst"
  local amethyst = hs.application.get(bundleID)
  local external = ext.utils.hasExternalScreen()
  local launch = function()
    hs.application.launchOrFocusByBundleID(bundleID)
  end
  if external then
    if amethyst then
      amethyst:kill()
    end
  elseif amethyst and ext.cache.amethystHadExternal then
    amethyst:kill()
    ext.cache.amethystRelaunchTimer = hs.timer.waitUntil(function()
      return hs.application.get(bundleID) == nil
    end, launch, 0.5)
  elseif not amethyst then
    launch()
  end
  ext.cache.amethystHadExternal = external
end

if ext.host.isMini then
  if not hs.application.get("com.amethyst.Amethyst") then
    hs.application.launchOrFocusByBundleID("com.amethyst.Amethyst")
  end
else
  -- The watcher fires several times while displays change; act once they settle.
  ext.watchers.amethystScreens = hs.screen.watcher.new(function()
    if ext.cache.amethystSyncTimer then
      ext.cache.amethystSyncTimer:stop()
    end
    ext.cache.amethystSyncTimer = hs.timer.doAfter(5, ext.app.syncAmethyst)
  end):start()
  ext.app.syncAmethyst()
end
