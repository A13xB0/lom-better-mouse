-- Zoom Keys: Ctrl + / Ctrl - zoom the world, Ctrl 0 resets it.
--
-- The world's zoom is the Graphics.WorldZoom setting, a whole number from 1
-- to 8 (what Alt and the mouse wheel change). This steps it with key
-- bindings, so the keys show on Settings -> Controls where they can be
-- rebound, and never fire while someone is typing in a chat line.
--
-- "+" is Shift and "=" on most keyboards, and a binding matches its
-- modifiers exactly, so zoom in is bound twice: Ctrl = and Ctrl Shift =.

local ADDON = ...

local kSetting = "Graphics.WorldZoom"
local kMin, kMax = 1, 8
local kShowMs = 1200

keys.add({action = "zoom_keys.in", key = "=", control = true, label = L("Zoom in")})
keys.add({action = "zoom_keys.in_shift", key = "=", control = true, shift = true,
          label = L("Zoom in (with Shift, for +)")})
keys.add({action = "zoom_keys.out", key = "-", control = true, label = L("Zoom out")})
keys.add({action = "zoom_keys.reset", key = "0", control = true, label = L("Zoom back to 1x")})

local shown_until = 0
local shown_text = ""

local function current()
  local z = tonumber(tlom.setting(kSetting))
  if z == nil then return kMin end
  return math.floor(z)
end

local function set_zoom(z)
  z = math.max(kMin, math.min(kMax, z))
  if z == current() then return end
  local refused = tlom.set_setting(kSetting, z)
  if refused then
    tlom.log("zoom_keys: " .. tostring(refused))
    return
  end
  shown_text = L("Zoom {zoom}x", {zoom = z})
  shown_until = tlom.now() + kShowMs
end

panels[#panels + 1] = function()
  if window.scene ~= "game" then return end
  local step = 0
  if keys.pressed("zoom_keys.in") or keys.pressed("zoom_keys.in_shift") then step = step + 1 end
  if keys.pressed("zoom_keys.out") then step = step - 1 end
  if keys.pressed("zoom_keys.reset") then
    set_zoom(kMin)
  elseif step ~= 0 then
    set_zoom(current() + step)
  end
end

-- A short "Zoom 3x" near the top of the screen after each change.
overlays[#overlays + 1] = function()
  if window.scene ~= "game" then return end
  local now = tlom.now()
  if now >= shown_until then return end
  local left = (shown_until - now) / kShowMs
  local colour = theme.fade(theme.text, math.min(1, left * 3))
  local x = screen.left() + math.floor((screen.width() - theme.measure(shown_text)) / 2)
  local y = screen.top() + math.floor(screen.height() * 0.15)
  art.text(x, y, shown_text, colour)
end
