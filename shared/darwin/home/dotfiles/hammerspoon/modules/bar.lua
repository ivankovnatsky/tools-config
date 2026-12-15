hs.menuIcon(false)

-- Private-use codepoints (Nerd Font icons) render in HackNFP-Regular;
-- everything else in the menu bar font.
function ext.utils.menuTitle(text)
  local base = hs.styledtext.defaultFonts.menuBar
  local styles = {
    [false] = { font = base, baselineOffset = -1 },
    [true] = {
      font = { name = "HackNFP-Regular", size = base.size },
      baselineOffset = -1,
    },
  }
  local out, run, runIcon = nil, {}, false
  local function flush()
    if #run > 0 then
      local piece = hs.styledtext.new(table.concat(run), styles[runIcon])
      out = out and out .. piece or piece
      run = {}
    end
  end
  for _, c in utf8.codes(text) do
    local isIcon = (c >= 0xE000 and c <= 0xF8FF) or c >= 0xF0000
    if isIcon ~= runIcon then
      flush()
      runIcon = isIcon
    end
    table.insert(run, utf8.char(c))
  end
  flush()
  return out or hs.styledtext.new("", styles[false])
end

ext.cache.bar = { menu = hs.menubar.new(true, "hammerspoon"), seg = {}, refresh = {} }

function ext.app.barSet(name, order, title, tooltip)
  local b = ext.cache.bar
  b.seg[name] = { order = order, title = title, tip = tooltip }
  local list = {}
  for _, v in pairs(b.seg) do
    table.insert(list, v)
  end
  table.sort(list, function(x, y) return x.order < y.order end)
  local titles, tips = {}, {}
  for _, v in ipairs(list) do
    table.insert(titles, v.title)
    if v.tip then
      table.insert(tips, v.tip)
    end
  end
  b.menu:setTitle(ext.utils.menuTitle(table.concat(titles, "   ")))
  b.menu:setTooltip(table.concat(tips, "\n"))
end

function ext.app.barOnClick(fn)
  table.insert(ext.cache.bar.refresh, fn)
end

ext.cache.bar.menu:setClickCallback(function()
  for _, fn in ipairs(ext.cache.bar.refresh) do
    fn()
  end
end)
