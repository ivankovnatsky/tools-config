ext.cache.sys = {
  cpu = "–",
  gpu = "–",
  mem = "–",
  cpuTemp = "–",
  gpuTemp = "–",
  watt = "–",
  disk = "–",
  net = "–",
  extra = {},
  extraDisks = ext.host.extraDisks,
}

local function pct(x)
  return math.floor(x + 0.5) .. "%"
end

local function rate(bps)
  if bps >= 1e6 then
    return string.format("%.1fM", bps / 1e6)
  elseif bps >= 1e3 then
    return string.format("%dK", math.floor(bps / 1e3 + 0.5))
  end
  return string.format("%dB", math.floor(bps + 0.5))
end

local function volumePct(path)
  local v = hs.fs.volume.allVolumes()[path]
  if not v or not v.NSURLVolumeTotalCapacityKey or v.NSURLVolumeTotalCapacityKey == 0 then
    return "–"
  end
  local total = v.NSURLVolumeTotalCapacityKey
  return pct((total - (v.NSURLVolumeAvailableCapacityKey or 0)) / total * 100)
end

local function cpuPct()
  local t = hs.host.cpuUsageTicks().overall
  local busy = t.user + t.system + t.nice
  local all = busy + t.idle
  local prev = ext.cache.sys.cpuPrev
  ext.cache.sys.cpuPrev = { busy = busy, all = all }
  if not prev or all == prev.all then
    return "–"
  end
  return pct((busy - prev.busy) / (all - prev.all) * 100)
end

-- Activity Monitor's Swap Used.
local function memStats()
  local function gb(bytes)
    return string.format("%.1fGB", bytes / 2^30)
  end
  local swap = tonumber(hs.execute("/usr/sbin/sysctl -n vm.swapusage"):match("used = ([%d.]+)M"))
  return swap and gb(swap * 2^20) or "–"
end

local function netRates()
  local iface = hs.network.primaryInterfaces()
  if not iface then
    ext.cache.sys.netPrev = nil
    return "↓– ↑–"
  end
  local out = hs.execute("/usr/sbin/netstat -ibn -I " .. iface)
  local rx, tx
  for line in out:gmatch("[^\n]+") do
    if line:find("<Link#") then
      local cols = {}
      for c in line:gmatch("%S+") do
        table.insert(cols, c)
      end
      -- Name Mtu Network Address Ipkts Ierrs Ibytes Opkts Oerrs Obytes Coll
      rx, tx = tonumber(cols[7]), tonumber(cols[10])
      break
    end
  end
  if not rx or not tx then
    return "↓– ↑–"
  end
  local now = hs.timer.secondsSinceEpoch()
  local prev = ext.cache.sys.netPrev
  ext.cache.sys.netPrev = { rx = rx, tx = tx, t = now, iface = iface }
  if not prev or prev.iface ~= iface or now <= prev.t then
    return "↓– ↑–"
  end
  local dt = now - prev.t
  return "↓" .. rate(math.max(rx - prev.rx, 0) / dt) .. " ↑" .. rate(math.max(tx - prev.tx, 0) / dt)
end

function ext.app.updateSysDisks()
  local s = ext.cache.sys
  s.disk = volumePct("/")
  for i, d in ipairs(s.extraDisks) do
    s.extra[i] = volumePct(d.path)
  end
end

local function renderSysStats()
  local s = ext.cache.sys
  -- Nerd Font: oct-cpu, md-expansion_card, fa-bolt, fa-memory, md-harddisk, md-web.
  local items = {
    { "\u{F4BC}", s.cpu .. " " .. s.cpuTemp }, { "\u{F08AE}", s.gpu .. " " .. s.gpuTemp }, { "\u{F0E7}", s.watt }, { "\u{EFC5}", s.mem }, { "\u{F02CA}", s.disk },
  }
  local tips = { "CPU (usage, temp)", "GPU (usage, temp)", "Power (system)", "Memory", "Disk" }
  for i, d in ipairs(s.extraDisks) do
    table.insert(items, { d.icon, s.extra[i] or "–" })
    table.insert(tips, d.path)
  end
  table.insert(items, { "\u{F059F}", s.net })
  table.insert(tips, "Network")
  local parts = {}
  for _, it in ipairs(items) do
    table.insert(parts, it[1] .. " " .. it[2])
  end
  ext.app.barSet("sysstats", 20, table.concat(parts, "  "), table.concat(tips, " · "))
end

-- macmon samples for ~0.5s, so run it async and re-render on exit.
local function updateTemp()
  local s = ext.cache.sys
  if s.tempTask and s.tempTask:isRunning() then
    return
  end
  s.tempTask = hs.task.new("/opt/homebrew/bin/macmon", function(code, out)
    local ok, data = pcall(hs.json.decode, out or "")
    local temps = code == 0 and ok and type(data) == "table" and type(data.temp) == "table" and data.temp or {}
    local function deg(v)
      return type(v) == "number" and (math.floor(v + 0.5) .. "°C") or "–"
    end
    s.cpuTemp = deg(temps.cpu_temp_avg)
    s.gpuTemp = deg(temps.gpu_temp_avg)
    local w = code == 0 and ok and type(data) == "table" and data.sys_power
    s.watt = type(w) == "number" and (math.floor(w + 0.5) .. "W") or "–"
    local g = code == 0 and ok and type(data) == "table" and data.gpu_active_ratio
    s.gpu = type(g) == "number" and pct(g * 100) or "–"
    renderSysStats()
  end, { "pipe", "-s", "1", "-i", "500" })
  if not (s.tempTask and s.tempTask:start()) then
    s.cpuTemp = "–"
    s.gpuTemp = "–"
    s.watt = "–"
    s.gpu = "–"
  end
end

function ext.app.updateSysStats()
  local s = ext.cache.sys
  s.cpu = cpuPct()
  s.mem = memStats()
  s.net = netRates()
  renderSysStats()
  updateTemp()
end

ext.app.barOnClick(ext.app.updateSysStats)
ext.app.updateSysDisks()
ext.app.updateSysStats()
ext.cache.sysTimer = hs.timer.doEvery(20, ext.app.updateSysStats)
ext.cache.sysDiskTimer = hs.timer.doEvery(600, ext.app.updateSysDisks)
