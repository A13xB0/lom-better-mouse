-- Better Mouse ++: calmer wheel zoom, and keyboard zoom.
--
-- The world's zoom is the Graphics.WorldZoom setting, a whole number from 1
-- to 8. Two things here change it:
--
-- 1. Keys. Ctrl = (and Ctrl Shift =, which is Ctrl + on most keyboards),
--    Ctrl - and Ctrl 0. They are key bindings, so they show on Settings ->
--    Controls to be rebound, and never fire while someone is typing.
--
-- 2. The wheel. Alt and the wheel zoom one step per notch, and that is done
--    by the client, out of an addon's reach. So this watches for Alt-wheel
--    moving the zoom, puts it straight back, and counts the steps itself:
--    only every Nth notch (the sensitivity, on this addon's page) takes a
--    step. The client's own step may show for a single frame before it is
--    put back.

local ADDON = ...

local kSetting = "Graphics.WorldZoom"
local kMin, kMax = 1, 8
local kShowMs = 1200
-- A zoom change while Alt is held, or this soon after it was let go, is
-- taken to be the wheel's.
local kAltMs = 250

local db = saved.open(ADDON)
local settings = db and db:get("settings", {}) or {}
if type(settings) ~= "table" then settings = {} end
if type(settings.notches) ~= "number" then settings.notches = 3 end
if type(settings.reverse) ~= "boolean" then settings.reverse = false end
if type(settings.tame) ~= "boolean" then settings.tame = true end
settings.notches = math.max(1, math.min(10, math.floor(settings.notches)))

local function save()
  if db then db:set("settings", settings) end
end

keys.add({action = "better_mouse.zoom_in", key = "=", control = true, label = L("Zoom in")})
keys.add({action = "better_mouse.zoom_in_shift", key = "=", control = true, shift = true,
          label = L("Zoom in (with Shift, for +)")})
keys.add({action = "better_mouse.zoom_out", key = "-", control = true, label = L("Zoom out")})
keys.add({action = "better_mouse.zoom_reset", key = "0", control = true, label = L("Zoom back to 1x")})

local shown_until, shown_text = 0, ""
local allowed = nil        -- the zoom we last agreed to
local notches = 0          -- wheel turned since the last step, signed
local last_alt_ms = -100000

local function current()
  local z = tonumber(tlom.setting(kSetting))
  if z == nil then return kMin end
  return math.floor(z)
end

local function apply(z, announce)
  z = math.max(kMin, math.min(kMax, z))
  if z ~= current() then
    local refused = tlom.set_setting(kSetting, z)
    if refused then
      tlom.log("better_mouse: " .. tostring(refused))
      return
    end
  end
  if announce and z ~= allowed then
    shown_text = L("Zoom {zoom}x", {zoom = z})
    shown_until = tlom.now() + kShowMs
  end
  allowed = z
end

-- The client steps the zoom once per notch while Alt is held. Each of its
-- steps is put back and counted; every `settings.notches` of them in one
-- direction make one real step. Counting the client's steps rather than
-- reading the wheel means it works whichever runs first in a frame.
local function wheel_step()
  local now = tlom.now()
  if tlom.key_held("alt") then last_alt_ms = now end

  local z = current()
  if z == allowed then return end
  if now - last_alt_ms > kAltMs then
    allowed = z                          -- the settings page, or anything else: take it
    return
  end

  local d = z - allowed
  apply(allowed)                         -- the client's step: undo it
  if settings.reverse then d = -d end
  if (notches > 0 and d < 0) or (notches < 0 and d > 0) then notches = 0 end
  notches = notches + d

  local n = settings.notches
  if notches >= n then
    notches = notches - n
    apply(allowed + 1, true)
  elseif notches <= -n then
    notches = notches + n
    apply(allowed - 1, true)
  end
end

panels[#panels + 1] = function()
  if window.scene ~= "game" then return end
  if allowed == nil then allowed = current() end

  if settings.tame then
    wheel_step()
  else
    allowed = current()
  end

  if keys.pressed("better_mouse.zoom_reset") then
    apply(kMin, true)
  else
    local step = 0
    if keys.pressed("better_mouse.zoom_in") or keys.pressed("better_mouse.zoom_in_shift") then
      step = step + 1
    end
    if keys.pressed("better_mouse.zoom_out") then step = step - 1 end
    if step ~= 0 then apply(current() + step, true) end
  end
end

-- A short "Zoom 3x" near the top of the screen after each step.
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

addons.register({
  id = ADDON,
  name = "Better Mouse ++",
  summary = "Calmer wheel zoom, and Ctrl + / - to zoom.",
  panel = function(w, x, y, width, height)
    local line = theme.line()
    if ui.checkbox({x = x, y = y, checked = settings.tame,
                    text = L("Slow down Alt and wheel zoom"), owner = w.id}) then
      settings.tame = not settings.tame
      notches = 0
      save()
    end

    art.text(x, y + line * 2,
             L("Wheel notches per zoom step: {n}", {n = settings.notches}), theme.text)
    local n = ui.slider({id = "better_mouse.notches", x = x, y = y + line * 3 + 6,
                         width = math.min(220, width), value = settings.notches,
                         min = 1, max = 10, owner = w.id})
    if n ~= settings.notches then
      settings.notches = n
      notches = 0
      save()
    end
    art.text(x, y + line * 5, L("1 is the game's own speed. Higher is calmer."), theme.grey)

    if ui.checkbox({x = x, y = y + line * 7, checked = settings.reverse,
                    text = L("Reverse the wheel's direction"), owner = w.id}) then
      settings.reverse = not settings.reverse
      notches = 0
      save()
    end

    art.text(x, y + line * 9,
             L("Ctrl and + or - zoom, Ctrl and 0 goes back to 1x. Rebind them in Settings, Controls."),
             theme.grey)
  end,
})
