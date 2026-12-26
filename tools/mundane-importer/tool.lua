-- TTS-SELFUPDATE:mundane-importer
--
if __nqs_mundane_bus == nil then
__nqs_mundane_bus = { __seq = 0 }
function __nqs_mundane_bus.publish(json_string)
for _, obj in ipairs(getObjectsWithTag("gamerecorder")) do
pcall(obj.call, "bus_publish", json_string)
end
-- NQS's dice bar shows rolls on screen. Only when Global says it has one:
-- calling a function Global lacks prints an error that pcall does not catch.
if string.find(json_string, '"kind"%s*:%s*"roll"') then
local okv, has = pcall(function() return Global.getVar("NQS_DICE_BAR") end)
if okv and has ~= nil then pcall(function() Global.call("diceBarRoll", { json = json_string }) end) end
end
end
function __nqs_mundane_bus.nextSeq()
__nqs_mundane_bus.__seq = __nqs_mundane_bus.__seq + 1
return __nqs_mundane_bus.__seq
end
function __nqs_mundane_bus.faceOf(kind, value)
local R, n = __nqs_mundane_bus.rules, tonumber(value)
if type(R) == "table" and n ~= nil then
if kind == "FIREPOWER" and type(R.firepower) == "table" and type(R.firepower[n]) == "table" then
local fp, hits = R.firepower[n], tonumber(R.firepower[n].hits) or 1
local word = hits == 1 and "1 hit" or (tostring(hits) .. " hits")
if fp.ammo then return hits == 1 and "Ammo Check" or (word .. ", Ammo Check") end
return word
elseif kind == "INJURY" and type(R.injuryDice) == "table" and R.injuryDice[n] ~= nil then
local key = R.injuryDice[n]
local res = type(R.injury) == "table" and R.injury[key] or nil
return type(res) == "table" and res.label or tostring(key)
end
end
return tostring(value)
end
function __nqs_mundane_bus.diceArray(faces, kind)
local out = {}
for i, f in ipairs(faces) do
out[i] = { type = kind or "D6", value = f, face = __nqs_mundane_bus.faceOf(kind, f) }
end
return out
end
function __nqs_mundane_bus.emit(event)
event.seq = __nqs_mundane_bus.nextSeq()
event.t = Time.time
if __nqs_mundane_bus.stamp_guid and event.guid == nil then event.guid = self.getGUID() end
__nqs_mundane_bus.publish(JSON.encode(event))
end
end
function __nqs_mundane_bus.stampOf(obj)
local ok, v = pcall(function() return obj.getVar("MUNDA_STAMP") end)
return ok and v or nil
end
__nqs_mundane_bus.STAMPLESS = 3
function __nqs_mundane_bus.whenLoaded(objs, before, done)
local guids, bare = {}, {}
for i, o in ipairs(objs) do
local ok, g = pcall(function() return o.getGUID() end)
guids[i] = ok and g or nil
end
local function clock()
local ok, t = pcall(function() return Time.time end)
return ok and tonumber(t) or os.time()
end
local function loaded()
for i = 1, #objs do
local g = guids[i]
local ok, o = pcall(function() return g and getObjectFromGUID(g) end)
if ok and o then
local now = __nqs_mundane_bus.stampOf(o)
if now == nil then
bare[i] = bare[i] or clock()
if clock() - bare[i] < __nqs_mundane_bus.STAMPLESS then return false end
else
bare[i] = nil
if now == before[i] then return false end
end
end
end
return true
end
Wait.condition(function() done(guids, false) end, loaded, 20, function() done(guids, true) end)
end
function __nqs_mundane_bus.refreshed(objs, before, cards)
if #objs == 0 then
if cards then __nqs_mundane_bus.emit({ kind = "mundane_ready", cards = cards }) end
return
end
__nqs_mundane_bus.whenLoaded(objs, before, function(guids, timeout)
__nqs_mundane_bus.emit({ kind = "models_refreshed", guids = guids, timeout = timeout or nil })
if cards then __nqs_mundane_bus.emit({ kind = "mundane_ready", cards = cards, timeout = timeout or nil }) end
end)
end
local IMPORTER_NAME = "Mundane Importer"
local VERSION = "?"
local CHAT_PREFIX = "[Info] "
local IMPORT_TAG = "Mundane Import"
local IMPORTER_TAG = "Mundane Importer"
local CONTROLLER_TAG = "Mundane Controller"
local GANG_TAG = "Mundane Gang_"
local OLD_TAGS = { "Mundane Gang - ", "Mundane Controller_", "Mundane Gang: ", "Mundane Owner: " }
local function trim(s)
s = (s or ""):gsub("^%s+", "")
return (s:gsub("%s+$", ""))
end
local function gangOf(obj)
local ok, tags = pcall(function() return obj.getTags() end)
for _, pre in ipairs({ GANG_TAG, OLD_TAGS[1], OLD_TAGS[2] }) do
for _, t in ipairs(ok and tags or {}) do
if t:sub(1, #pre) == pre and #t > #pre then return t end
end
end
end
MUNDA_STAMP = table.concat({ os.time(), os.clock(), math.random(1, 999999999) }, "-")
local KNOWN, SAME_CARDS = {}, {}
local function engineHost()
local ok, list = pcall(function() return getObjectsWithTag(CONTROLLER_TAG) end)
for _, o in ipairs(ok and type(list) == "table" and list or {}) do
local okV, is = pcall(function() return o.getVar("MUNDA_ENGINE") end)
if okV and is then return o end
end
return nil
end
local function hasFunction(obj, fn)
if ENGINE and ENGINE.cardOf(obj) then return ENGINE.has(obj, fn) end
local okG, guid = pcall(function() return obj.getGUID() end)
guid = okG and type(guid) == "string" and guid or nil
local known, has = guid and KNOWN[guid], nil
if known then
local ok, stamp = pcall(function() return obj.getVar("MUNDA_STAMP") end)
if ok and stamp ~= nil and stamp == known.stamp then has = known.fns[fn] == true else KNOWN[guid] = nil end
end
if has == nil then
local ok, script = pcall(function() return obj.getLuaScript() end)
local stamp = nil
if ok and type(script) == "string" and guid and script:find("MUNDA_STAMP", 1, true) then
local okV, v = pcall(function() return obj.getVar("MUNDA_STAMP") end)
if okV then stamp = v end
end
if stamp ~= nil then
local a = script:find("local IMPORTED" .. " = ", 1, true)
local _, b = script:find("--@@MUNDA_" .. "IMPORT@@", a or 1, true)
local pre, post = a and b and script:sub(1, a - 1), a and b and script:sub(b + 1)
local key = pre and (#pre .. ":" .. #post)
local same = key and SAME_CARDS[key]
local fns = same and same.pre == pre and same.post == post and same.fns
if not fns then
fns = {}
for name in script:gmatch("function ([%w_]+)%(") do fns[name] = true end
if key then SAME_CARDS[key] = { pre = pre, post = post, fns = fns } end
end
KNOWN[guid] = { stamp = stamp, fns = fns }
has = fns[fn] == true
else
local thin = false
if ok and type(script) == "string" and script:find("MUNDA_THIN", 1, true) then
local okT, t = pcall(function() return obj.getVar("MUNDA_THIN") end)
thin = okT and t ~= nil
end
if not thin then
has = not (ok and type(script) == "string") or script:find("function " .. fn .. "(", 1, true) ~= nil
elseif ENGINE then
return false
else
local host = engineHost()
local okH, h = false, nil
if host and guid then
okH, h = pcall(function() return host.call("mundaCall", { guid = guid, fn = fn, has = true }) end)
end
if okH and h == true then return true, host end
return false
end
end
end
return has
end
local function callIfHas(obj, fn, arg)
local has, host = hasFunction(obj, fn)
if not has then return false end
if ENGINE and ENGINE.cardOf(obj) then return ENGINE.ask(obj, fn, arg) end
if host then
return pcall(function() return host.call("mundaCall", { guid = obj.getGUID(), fn = fn, arg = arg }) end)
end
return pcall(function() return obj.call(fn, arg) end)
end
local PANEL_DETAIL = 2
local PANEL_BG = "https://steamusercontent-a.akamaihd.net/ugc/12352082712112839381/58ABA6CE8570F5CB9E72C7E53BE4BE3A2CD8C9F7/"
local BG_RATIO = 1847 / 1337
local INK, PALE, PAPER = "#293133", "#F2F1EC", "#E6E5E1"
local WASH = "#FFFFFF40|#FFFFFF73|#FFFFFF26|#FFFFFF26"
local LIT = "#293133E6|#3A4447E6|#1C2224E6|#29313366"
local RED = "#7A2020D9|#963030D9|#5A1515D9|#7A202066"
local BEVEL = ' outline="#29313366" outlineSize="2 2"'
local function colors(c) return string.format("%s|%s|%s|%s", c, c, c, c) end
local function xmlEsc(s)
return (tostring(s or ""):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;"))
end
local function setLabel(id, text)
self.UI.setAttribute(id, "text", text)
self.UI.setValue(id, text)
end
local function panelLocal(panel, x, y)
local function nums(str)
local t = {}
for v in tostring(str):gmatch("%-?[%d%.]+") do t[#t + 1] = tonumber(v) end
return t
end
local pos, rot, sc = nums(panel.position), nums(panel.rotation), nums(panel.scale)
local px, py = x * (sc[1] or 1), y * (sc[2] or 1)
local a = math.rad(rot[3] or 0)
local ux = (pos[1] or 0) + px * math.cos(a) - py * math.sin(a)
local uy = (pos[2] or 0) + px * math.sin(a) + py * math.cos(a)
return ux / 100, uy / 100
end
local FEEDBACK = {
MARK = "✉︎", TEXT = "Feedback",
W = 124, H = 30, MARK_W = 22,
URL = "https://docs.google.com/forms/d/e/1FAIpQLSdOTHX_jjUigf9HpH9mRPav5yBvyKPLSV9g1Q09N9dnUHUU7g/viewform?usp=publish-editor",
NAME = "Mundane Feedback",
INFO_URL = "https://antaresx101.github.io/TTS_tools/mundane-ui-reference/",
INFO_NAME = "Mundane Supported Mechanics",
TAG = "Mundane Feedback",
OLD = { "Mundane Feedback_Mundane Importer", "Mundane Feedback_Mundane Controller" },
PAST = -4.5,
LIFT = 2,
TILT = 30,
TURN = 0,
}
function FEEDBACK.tablets()
local out = {}
local tags = { FEEDBACK.TAG }
for _, tag in ipairs(FEEDBACK.OLD) do tags[#tags + 1] = tag end
for _, tag in ipairs(tags) do
local ok, list = pcall(function() return getObjectsWithTag(tag) end)
for _, o in ipairs(ok and type(list) == "table" and list or {}) do
local okD, gone = pcall(function() return o.isDestroyed() end)
if not (okD and gone) then out[#out + 1] = o end
end
end
return out
end
function FEEDBACK.tablet()
return FEEDBACK.tablets()[1]
end
function FEEDBACK.showing()
local tab = FEEDBACK.tablet()
if not tab then return nil end
local ok, name = pcall(function() return tab.getName() end)
return (ok and name == FEEDBACK.INFO_NAME) and "info" or "feedback"
end
function FEEDBACK.page(what)
if what == "info" then return FEEDBACK.INFO_NAME, FEEDBACK.INFO_URL end
return FEEDBACK.NAME, FEEDBACK.URL
end
function FEEDBACK.xml()
local w, h, m = FEEDBACK.W, FEEDBACK.H, FEEDBACK.MARK_W
local left = -w / 2 + 8
local on = FEEDBACK.showing() == "feedback"
local ink = on and PALE or INK
return string.format([[
        <Panel id="feedbackBox" rectAlignment="MiddleRight" width="%d" height="%d" color="#00000000">
          <Button id="feedbackBtn" width="%d" height="%d" colors="%s" onClick="onFeedback"></Button>
          <Text id="feedbackMark" offsetXY="%g 0" width="%d" height="%d" fontSize="16" fontStyle="Bold"
                color="%s" raycastTarget="false">%s</Text>
          <Text id="feedbackText" offsetXY="%g 0" width="%d" height="%d" fontSize="16" fontStyle="Bold"
                color="%s" alignment="MiddleLeft" raycastTarget="false">%s</Text>
        </Panel>]], w, h, w, h, on and LIT or WASH, left + m / 2, m, h, ink, FEEDBACK.MARK,
left + m + 4 + (w - 8 - m - 4 - 8) / 2, w - 8 - m - 4 - 8, h, ink, FEEDBACK.TEXT)
end
function FEEDBACK.draw(on)
on = on == true or on == "feedback"
pcall(function()
self.UI.setAttribute("feedbackBtn", "colors", on and LIT or WASH)
self.UI.setAttribute("feedbackMark", "color", on and PALE or INK)
self.UI.setAttribute("feedbackText", "color", on and PALE or INK)
end)
end
function feedbackLit(on)
FEEDBACK.draw(on)
end
function FEEDBACK.drawAll(what)
FEEDBACK.draw(what)
local pass = what == "feedback" or what or false
for _, tag in ipairs({ IMPORTER_TAG, CONTROLLER_TAG }) do
local ok, list = pcall(function() return getObjectsWithTag(tag) end)
for _, o in ipairs(ok and type(list) == "table" and list or {}) do
if o ~= self then callIfHas(o, "feedbackLit", pass) end
end
end
end
function FEEDBACK.spot(panel, h)
local x, z = panelLocal(panel, 0, h / 2)
local ux, uz = panelLocal(panel, 0, h / 2 + 100)
local ok, a, b = pcall(function()
return self.positionToWorld({ -x, 0, -z }), self.positionToWorld({ -ux, 0, -uz })
end)
if not (ok and a and b) then return nil end
local ax, ay, az = a.x or a[1], a.y or a[2], a.z or a[3]
local dx, dz = (b.x or b[1]) - ax, (b.z or b[3]) - az
local len = math.sqrt(dx * dx + dz * dz)
if len < 1e-6 then dx, dz, len = 0, 1, 1 end
dx, dz = dx / len, dz / len
return { ax + dx * FEEDBACK.PAST, ay + FEEDBACK.LIFT, az + dz * FEEDBACK.PAST },
{ FEEDBACK.TILT, math.deg((math.atan2 or math.atan)(dx, dz)) + FEEDBACK.TURN, 0 }
end
function FEEDBACK.show(tab, url)
local ok, cur = pcall(function() return tab.Browser.url end)
if not (ok and cur) then ok, cur = pcall(function() return tab.getValue() end) end
if ok and cur == url then return end
if not pcall(function() tab.Browser.url = url end) then pcall(function() tab.setValue(url) end) end
end
function FEEDBACK.open(panel, h, what)
what = what or "feedback"
if FEEDBACK.spawning then return end
local tag = FEEDBACK.TAG
local name, url = FEEDBACK.page(what)
local up = FEEDBACK.tablets()
if #up > 0 then
if FEEDBACK.showing() == what then
for _, o in ipairs(up) do pcall(function() o.destruct() end) end
return FEEDBACK.drawAll(false)
end
for k = 2, #up do pcall(function() up[k].destruct() end) end
local tab = up[1]
pcall(function() tab.setName(name) end)
pcall(function() if not tab.hasTag(tag) then tab.addTag(tag) end end)
FEEDBACK.show(tab, url)
return FEEDBACK.drawAll(what)
end
local at, rot = FEEDBACK.spot(panel, h)
if not at then return end
FEEDBACK.spawning = true
local ok = pcall(function()
spawnObject({ type = "Tablet", position = at, rotation = rot, sound = false,
callback_function = function(o)
FEEDBACK.spawning = nil
o.setLock(true)
o.setName(name)
o.addTag(tag)
o.setPosition(at)
o.setRotation(rot)
FEEDBACK.show(o, url)
end })
end)
if not ok then FEEDBACK.spawning = nil; return end
pcall(function() Wait.time(function() FEEDBACK.spawning = nil end, 5) end)
FEEDBACK.drawAll(what)
end
local function panelShell(t)
return string.format([[
<Defaults>
  <Text color="%s" fontSize="16" alignment="MiddleCenter"/>
  <Button colors="%s" textColor="%s" fontSize="16" fontStyle="Bold" outline="#29313366" outlineSize="2 2"/>
  <InputField fontStyle="Bold" textColor="%s" colors="#FFFFFF40|#FFFFFF73|#FFFFFF26|#FFFFFF26"
              outline="#29313366" outlineSize="2 2"/>
</Defaults>
<Panel id="%s" position="%s" rotation="%s" scale="%s" width="%d" height="%d"
       color="%s" padding="3 3 3 3">
  <Panel id="panelField" color="%s">
    <Mask id="bgMask">
      <Image id="bgImage" image="mundanePanelBg" raycastTarget="false"
             rectAlignment="UpperCenter" width="%d" height="%d"/>
    </Mask>
    <VerticalLayout padding="9 9 9 9" spacing="6" childForceExpandHeight="false">
      <Panel id="headerPanel" preferredHeight="40" color="#00000000">
        <Text id="titleText" width="%d" height="40" fontSize="22" fontStyle="Bold">%s</Text>
        <Text id="versionText" rectAlignment="UpperLeft" offsetXY="0 -2" width="120" height="20" fontSize="15"
              fontStyle="Bold" alignment="MiddleLeft">v%s</Text>
        <Text rectAlignment="UpperLeft" offsetXY="0 -22" width="140" height="16" fontSize="11"
              alignment="MiddleLeft">Made by Antares77</Text>
%s
      </Panel>
%s
    </VerticalLayout>
%s
  </Panel>
</Panel>]], INK, WASH, INK, INK,
t.id, t.position, t.rotation, t.scale, t.width, t.height, INK, PAPER,
t.width - 6, math.floor((t.width - 6) * BG_RATIO),
t.width - 24, xmlEsc(t.title), xmlEsc(t.version), FEEDBACK.xml(), t.body, t.over or "")
end
local SIZE_ATTRS = { "fontSize", "preferredHeight", "preferredWidth", "spacing", "width", "height",
"padding", "outlineSize", "offsetXY" }
local function detailed(xml, root)
local k = PANEL_DETAIL
if k == 1 then return xml end
for _, a in ipairs(SIZE_ATTRS) do
xml = xml:gsub("(%s" .. a .. '=")([^"]*)(")', function(pre, v, post)
v = v:gsub("%-?[%d%.]+", function(n)
n = tonumber(n) * k
return a == "fontSize" and string.format("%d", math.floor(n + 0.5)) or string.format("%g", n)
end)
return pre .. v .. post
end)
end
return (xml:gsub('(<Panel id="' .. root .. '"[^>]-scale=")([^"]*)(")', function(pre, v, post)
return pre .. v:gsub("[%d%.]+", function(n) return string.format("%g", tonumber(n) / k) end) .. post
end))
end
local MODEL = {
BASE_SIZES = { 25, 28.5, 32, 40, 50, 60 },
BASE_SNAP = 2.5,
OVAL_SIZES = { {60, 35}, {75, 42}, {90, 52}, {105, 70}, {120, 92}, {170, 105} },
MM_PER_INCH = 25.4,
LOOKS_DEFAULT = {
background = "#1D2027",
headers = "#9AA3AE",
text = "#F2F2F2",
accent = "#E8C97A",
edges = "#6B5B33",
frame = "none", trim = "", tint = "yes",
},
LOOKS_COLORS = {
{ key = "background", label = "Background" },
{ key = "headers", label = "Headers" },
{ key = "text", label = "Text" },
{ key = "accent", label = "Accent" },
{ key = "edges", label = "Edges" },
},
LOOKS_KEYS = { "background", "headers", "text", "accent", "edges", "frame", "trim", "tint" },
LOOKS_OPEN = "[Mundane Appearance]",
LOOKS_CLOSE = "[/Mundane Appearance]",
}
do
local MM_PER_INCH = MODEL.MM_PER_INCH
local function trim(s)
s = tostring(s or ""):gsub("^%s+", "")
return (s:gsub("%s+$", ""))
end
function MODEL.baseRecord(mm, source, raw, how, guess, lengthMm, axis)
local oval = lengthMm ~= nil and lengthMm > mm + 0.01
return { diameter = mm / MM_PER_INCH, mm = mm, source = source,
raw = raw, how = how, guess = guess or nil,
shape = oval and "oval" or "round",
length = (oval and lengthMm or mm) / MM_PER_INCH, width = mm / MM_PER_INCH,
axis = axis == "x" and "x" or "z" }
end
function MODEL.footprint(b)
if b == nil then return nil end
local s, k = b.size, 1
if s == nil then s, k = b.extents, 2 end
if s == nil then return nil end
local x, z = tonumber(s.x or s[1]), tonumber(s.z or s[3])
if not (x and z) or x <= 0 or z <= 0 then return nil end
return math.min(x, z) * k
end
function MODEL.localSizes(X, Z, yaw)
local c2 = math.cos(2 * math.rad(tonumber(yaw) or 0))
local P, Q = (X / 2) ^ 2, (Z / 2) ^ 2
if math.abs(c2) < 0.2 or math.abs(X - Z) < 1e-9 then
local m = math.min(X, Z)
return m, m
end
local sum, dif = P + Q, (P - Q) / c2
local ax2, az2 = (sum + dif) / 2, (sum - dif) / 2
if az2 <= 0 or ax2 <= 0 then
local m = math.min(X, Z)
return m, m
end
return 2 * math.sqrt(ax2), 2 * math.sqrt(az2)
end
function MODEL.sizesOf(b, yaw)
if b == nil then return nil end
local s, k = b.size, 1
if s == nil then s, k = b.extents, 2 end
if s == nil then return nil end
local x, z = tonumber(s.x or s[1]), tonumber(s.z or s[3])
if not (x and z) or x <= 0 or z <= 0 then return nil end
x, z = x * k, z * k
if yaw then return MODEL.localSizes(x, z, yaw) end
return x, z
end
function MODEL.measureRaw(obj)
local yaw = 0
pcall(function() yaw = tonumber(obj.getRotation().y) or 0 end)
local function try(fn)
local ok, x, z = pcall(fn)
if ok and tonumber(x) and tonumber(z) then return x, z end
end
local x, z = try(function() return MODEL.sizesOf(obj.getComponent("MeshRenderer").get("bounds"), yaw) end)
if x then return x, z, "renderer" end
x, z = try(function()
local wx, wz
for _, c in ipairs(obj.getComponents()) do
if tostring(c.name):find("Collider", 1, true) then
local ok, cx, cz = pcall(function() return MODEL.sizesOf(c.get("bounds"), yaw) end)
if ok and cx and cx * cz > (wx and wx * wz or 0) then wx, wz = cx, cz end
end
end
return wx, wz
end)
if x then return x, z, "collider" end
x, z = try(function() return MODEL.sizesOf(obj.getBoundsNormalized(), nil) end)
if x then return x, z, "bounds" end
x, z = try(function() return MODEL.sizesOf(obj.getBounds(), yaw) end)
if x then return x, z, "bounds" end
end
function MODEL.snapBase(mm)
local near, under = nil, nil
for _, s in ipairs(MODEL.BASE_SIZES) do
if not near or math.abs(s - mm) < math.abs(near - mm) then near = s end
if s <= mm and (not under or s > under) then under = s end
end
if not near or math.abs(near - mm) <= MODEL.BASE_SNAP then return near or mm, false end
return under or near, true
end
function MODEL.snapOval(lenMm, widMm)
local best, bestErr
for _, s in ipairs(MODEL.OVAL_SIZES) do
local err = math.max(math.abs(s[1] - lenMm), math.abs(s[2] - widMm))
if not bestErr or err < bestErr then best, bestErr = s, err end
end
if not best then return nil end
return best[1], best[2], bestErr > MODEL.BASE_SNAP
end
function MODEL.measureBase(obj)
local x, z, how = MODEL.measureRaw(obj)
if not x then return nil end
local xm, zm = x * MM_PER_INCH, z * MM_PER_INCH
local lenMm, widMm = math.max(xm, zm), math.min(xm, zm)
local axis = xm > zm and "x" or "z"
local raw = math.floor(widMm * 10 + 0.5) / 10
if lenMm - widMm > MODEL.BASE_SNAP then
local L, W, guess = MODEL.snapOval(lenMm, widMm)
if L and not guess then
return MODEL.baseRecord(W, "measured", raw, how, false, L, axis)
end
if how == "renderer" then
return MODEL.baseRecord(math.floor(widMm + 0.5), "measured", raw, how, true,
math.floor(lenMm + 0.5), axis)
end
end
local mm, guess = MODEL.snapBase(widMm)
return MODEL.baseRecord(mm, "measured", raw, how, guess)
end
function MODEL.baseLine(desc)
for raw in (tostring(desc or "") .. "\n"):gmatch("([^\n]*)\n") do
local line = raw:gsub("\r", "")
local bare = line:gsub("%[/?[%w%-]*%]", ""):gsub("\195\151", "x")
local head = bare:match("^%s*[Bb][Aa][Ss][Ee]%s*:%s*(.-)%s*$")
if head then
head = head:gsub("%s+[Oo][Vv][Aa][Ll]$", "")
local a, b = head:match("^(%d+%.?%d*)%s*[Mm]?[Mm]?%s*[xX]%s*(%d+%.?%d*)%s*[Mm]?[Mm]?$")
if not a then a, b = head:match("^(%d+%.?%d*)%s*[Mm]?[Mm]?$"), nil end
local n1, n2 = tonumber(a), tonumber(b)
if n1 and n1 > 0 and (n2 == nil or n2 > 0) then
if n2 and math.abs(n1 - n2) > 0.01 then
return math.min(n1, n2), line, math.max(n1, n2)
end
return n2 and math.min(n1, n2) or n1, line
end
end
end
end
function MODEL.baseLabel(b)
if type(b) ~= "table" then return "?" end
local w = tonumber(b.mm) or (tonumber(b.diameter) or 0) * MM_PER_INCH
if b.shape == "oval" and tonumber(b.length) then
return string.format("%gx%gmm oval", math.floor(b.length * MM_PER_INCH + 0.5), math.floor(w + 0.5))
end
return string.format("%gmm", w)
end
function MODEL.axisOf(obj)
local x, z = MODEL.measureRaw(obj)
return (x and z and x > z + 0.01) and "x" or "z"
end
function MODEL.baseFromLine(obj, desc, prior)
local w, line, l = MODEL.baseLine(desc)
if not w then return nil end
if not l then return MODEL.baseRecord(w, "description"), line end
local axis = prior and prior.shape == "oval" and prior.axis
and math.abs((tonumber(prior.width) or 0) * MM_PER_INCH - w) < 0.05
and math.abs((tonumber(prior.length) or 0) * MM_PER_INCH - l) < 0.05 and prior.axis
if not axis then
local okG, guid = pcall(function() return obj.getGUID() end)
local key = tostring(okG and guid or obj) .. ":" .. w .. "x" .. l
MODEL.axisMemo = MODEL.axisMemo or {}
axis = MODEL.axisMemo[key]
if not axis then axis = MODEL.axisOf(obj); MODEL.axisMemo[key] = axis end
end
return MODEL.baseRecord(w, "description", nil, nil, nil, l, axis), line
end
function MODEL.yawOf(obj)
local ok, r = pcall(function() return obj.getRotation() end)
return ok and r and tonumber(r.y or r[2]) or 0
end
function MODEL.footprintOf(base, yaw)
local l, w = tonumber(base and base.length), tonumber(base and (base.width or base.diameter))
if not (l and w) or base.shape ~= "oval" or l <= w + 0.01 then return nil end
local t = math.rad(tonumber(yaw) or 0)
local ux, uz = math.sin(t), math.cos(t)
if base.axis == "x" then ux, uz = math.cos(t), -math.sin(t) end
return { length = l, width = w, ux = ux, uz = uz }
end
function MODEL.footprintPoly(e)
local A, B, ux, uz = e.r, e.r, 1, 0
if e.fp then A, B, ux, uz = e.fp.length / 2, e.fp.width / 2, e.fp.ux, e.fp.uz end
local pts = {}
for k = 0, 31 do
local t = k * math.pi / 16
local c, s = A * math.cos(t), B * math.sin(t)
pts[#pts + 1] = { e.x + c * ux - s * uz, e.z + c * uz + s * ux }
end
return pts
end
function MODEL.footprintGap(a, b)
local P, Q = MODEL.footprintPoly(a), MODEL.footprintPoly(b)
local sep = -math.huge
for _, poly in ipairs({ P, Q }) do
for i = 1, 16 do
local p, q = poly[i], poly[i + 1]
local nx, nz = -(q[2] - p[2]), q[1] - p[1]
local len = math.sqrt(nx * nx + nz * nz)
nx, nz = nx / len, nz / len
local pmin, pmax, qmin, qmax = math.huge, -math.huge, math.huge, -math.huge
for k = 1, 32 do
local dp = P[k][1] * nx + P[k][2] * nz
local dq = Q[k][1] * nx + Q[k][2] * nz
if dp < pmin then pmin = dp end
if dp > pmax then pmax = dp end
if dq < qmin then qmin = dq end
if dq > qmax then qmax = dq end
end
local g = math.max(qmin - pmax, pmin - qmax)
if g > sep then sep = g end
end
end
if sep > 1e-9 then
local best = math.huge
local function against(A, B)
for k = 1, 32 do
local px, pz = A[k][1], A[k][2]
for i = 1, 32 do
local s, e = B[i], B[i % 32 + 1]
local dx, dz = e[1] - s[1], e[2] - s[2]
local t = ((px - s[1]) * dx + (pz - s[2]) * dz) / (dx * dx + dz * dz)
t = t < 0 and 0 or (t > 1 and 1 or t)
local ex, ez = px - (s[1] + t * dx), pz - (s[2] + t * dz)
local d2 = ex * ex + ez * ez
if d2 < best then best = d2 end
end
end
end
against(P, Q); against(Q, P)
return math.sqrt(best)
end
local dx, dz = b.x - a.x, b.z - a.z
local dist = math.sqrt(dx * dx + dz * dz)
if dist < 1e-9 then dx, dz, dist = 1, 0, 0 else dx, dz = dx / dist, dz / dist end
local ha, hb = -math.huge, -math.huge
for k = 1, 32 do
ha = math.max(ha, (P[k][1] - a.x) * dx + (P[k][2] - a.z) * dz)
hb = math.max(hb, -((Q[k][1] - b.x) * dx + (Q[k][2] - b.z) * dz))
end
return math.min(0, dist - ha - hb)
end
function MODEL.height(obj)
local okP, p = pcall(function() return obj.getPosition() end)
local y = okP and p and tonumber(p.y or p[2])
if not y then return nil end
local okS, s = pcall(function() return obj.getScale() end)
local sy = math.max(0.01, math.abs(okS and s and tonumber(s.y or s[2]) or 1))
local function up(v)
local ok, n = pcall(function() return tonumber(v.y or v[2]) end)
return ok and n or nil
end
local function topOf(b)
local ok, t = pcall(function()
local c, z, e = up(b.center), up(b.size), up(b.extents)
return up(b.max) or (c and z and c + z / 2) or (c and e and c + e)
end)
return ok and tonumber(t) or nil
end
local best = nil
local function take(b)
local t = topOf(b)
if t and t > y and (not best or t > best) then best = t end
end
for _, get in ipairs({ "getVisualBoundsNormalized", "getBoundsNormalized", "getBounds" }) do
local ok, b = pcall(function() return obj[get]() end)
if ok then take(b) end
end
for _, kind in ipairs({ "MeshRenderer", "SkinnedMeshRenderer" }) do
local ok, list = pcall(function() return obj.getComponentsInChildren(kind) end)
if ok and type(list) == "table" then
for _, c in ipairs(list) do
local okE, on = pcall(function() return c.get("enabled") end)
if not (okE and on == false) then
local okB, b = pcall(function() return c.get("bounds") end)
if okB then take(b) end
end
end
end
end
if best then return (best - y) / sy, best - y end
end
function MODEL.hexColor(v)
local h = tostring(v or ""):match("^%s*#?(%x%x%x%x%x%x)%s*$")
return h and ("#" .. h:upper()) or nil
end
function MODEL.fullLooks(t)
t = type(t) == "table" and t or {}
local out = {}
for _, c in ipairs(MODEL.LOOKS_COLORS) do
out[c.key] = MODEL.hexColor(t[c.key]) or MODEL.LOOKS_DEFAULT[c.key]
end
out.frame = trim(t.frame)
out.trim = trim(t.trim)
out.tint = tostring(t.tint or "yes"):lower():match("^%s*n") and "no" or "yes"
return out
end
function MODEL.parseLooks(notes)
local OPEN, CLOSE = MODEL.LOOKS_OPEN, MODEL.LOOKS_CLOSE
notes = tostring(notes or "")
local a = notes:find(OPEN, 1, true)
if not a then return nil end
local b = notes:find(CLOSE, a, true) or #notes + 1
local t = {}
for line in notes:sub(a + #OPEN, b - 1):gmatch("[^\r\n]+") do
local eq = line:find("=", 1, true)
local k = eq and trim(line:sub(1, eq - 1)):lower()
if k and k ~= "" and not k:find("%A") then t[k] = trim(line:sub(eq + 1)) end
end
return t
end
function MODEL.formatLooks(t)
local lines = { MODEL.LOOKS_OPEN }
for _, k in ipairs(MODEL.LOOKS_KEYS) do
lines[#lines + 1] = string.format("%-10s = %s", k, tostring(t[k] or ""))
end
lines[#lines + 1] = MODEL.LOOKS_CLOSE
return table.concat(lines, "\n")
end
function MODEL.notesWithLooks(notes, block)
notes = tostring(notes or "")
local a = notes:find(MODEL.LOOKS_OPEN, 1, true)
if a then
local _, b = notes:find(MODEL.LOOKS_CLOSE, a, true)
notes = (notes:sub(1, a - 1) .. notes:sub((b or #notes) + 1)):gsub("^%s+", ""):gsub("%s+$", "")
end
if not block then return notes end
return notes == "" and block or (notes .. "\n\n" .. block)
end
end
local IMPORT_PREFIX = "[Mundane Importer] "
local CARD_SCRIPT
local THIN_SCRIPT
local PANEL = { position = "0 450 -5", rotation = "0 0 180", scale = "1 1 1" }
local TEMPLATES_URL = ""
local TEMPLATES_SOON = "...coming soon"
local CHANGELOG = {
{ version = "4.5.0", note = "Major Update", changes = {
"Tons of new, smaller additions and corrections",
"Support for XP tracking and objective control",
"Bug fixes and performance improvements"
} },
{ version = "4.4.0", note = "Major Update", changes = {
"New fighter picker interface",
"Minor additions"
} },
{ version = "4.3.0", note = "Major Update", changes = {
"Effects and Sounds added!",
"Better visibility for condition icons",
"Bug fixes"
} },
{ version = "4.2.0", note = "Major Update", changes = {
"Performance improvements and adjustments for TTS 2.0+",
"Bug fixes",
} },
{ version = "4.1.0", note = "Major Update", changes = {
"Visual Chain-Activation for Pets + Owners and Group Activation",
"Pet-abilities added (including Leash-dependent ones)",
"Full implementation of Escher, Goliath and Orlock Journal rules",
} },
{ version = "4.0.0", note = "Huge Update", changes = {
"Saves are much smaller now",
"Faster card building when loading a table, importing a gang or changing seats",
"Menus and weapon popups stay open a little longer after the cursor leaves",
"Bug fixes"
} },
{ version = "3.2.0", note = "Major Update", changes = {
"Spyrer special abilities (invulerable saves)",
"Rerolls reworked and Reroll/Modifier to Wound added",
"Performance improvements / faster loading",
"Game-setup like Deployment Zone, Crew Table, etc. now manually selectable"
} },
{ version = "3.1.1", note = "Minor Update", changes = {
"Heavy Hand Weapon rule adjusted, supports Mounted fighters now"
} },
{ version = "3.1.0", note = "Major Update", changes = {
"Loading and performance improvements",
"Spectating works correctly now",
"- Seat as Grey for performance",
"- Seat as a Color for the full experience",
"1v1, 1v2, 2v2 is supported now. Move another fighter to the scoreboard to initialize a team"
} },
{ version = "3.0.0", note = "Huge Update", changes = {
"Full Template, Blast and Unstable attacks support (+Homebrew option for unstable)",
"Dice effect tags (Shred, Blaze, Rending...) and much better chat messages",
"99% of skills, wargear and weapon traits are now fully integrated. All gang rules supported",
"Custom backgrounds for the UI: PNGs with transparency, any image height (they work now)",
"Online reference page for all supported abilities, rules, skills and traits (also on the Controller)",
"Many smaller fixes and readability improvements"
} },
{ version = "2.0.0", note = "Mundane Importer (N26) release", changes = {
} },
{ version = "1.0.0", note = "Mundane Importer (N23) release", changes = {
} },
}
local C = {
role = "[FFAA44]",
weap = "[C6C930]",
mode = "[888888]",
skey = "[56F442]",
trait = "[7BC596]",
skill = "[DC61ED]",
rule = "[BBBBBB]",
gear = "[00aeff]",
}
local R = "[-]"
local HEADER_SPACING = { M = 3, WS = 3, BS = 3, S = 3, T = 3, W = 3, I = 3, A = 3,
Sv = 3, Ld = 3, Cl = 3, Wil = 3, Int = 3 }
local STAT_SPACING = { M = 3, WS = 3, BS = 3, S = 3, T = 4, W = 3, I = 2, A = 3,
Sv = 3, Ld = 4, Cl = 4, Wil = 5, Int = 5 }
local SPACING_DEFAULT = 3
local STAT_PER_ROW = 8
local LOOKS_SPOT_CENTER = { 0, 0.25, 0 }
local LOOKS_SPOT_GAP = 2.25
local LOOKS_SPOT_COUNT = 3
local SPOT_POLL = 2
local LOOKS_SPOT_SIZE = 1.5
local LOOKS_SPOT_TURN = 0
local function looksSpots()
local spots, c = {}, LOOKS_SPOT_CENTER
for i = 1, LOOKS_SPOT_COUNT do
local dx = ((LOOKS_SPOT_COUNT + 1) / 2 - i) * LOOKS_SPOT_GAP
spots[i] = { c[1] + dx, c[2], c[3] }
end
return spots
end
local THEME_PRESETS = {
{ name = "Classic", background = "#1D2027", headers = "#9AA3AE", text = "#F2F2F2", accent = "#E8C97A", edges = "#6B5B33" },
{ name = "Ash", background = "#1E2124", headers = "#8F979F", text = "#F4F6F8", accent = "#C8D0D8", edges = "#56606A" },
{ name = "Blood", background = "#1F1515", headers = "#A38F8F", text = "#F5EDED", accent = "#E0574A", edges = "#6E2B25" },
{ name = "Toxin", background = "#141B15", headers = "#8FA795", text = "#EEF6EF", accent = "#A6E05A", edges = "#3F6B2B" },
{ name = "Azure", background = "#121923", headers = "#8B9BB1", text = "#EEF3FA", accent = "#6FB5F5", edges = "#2C4F76" },
{ name = "Wyrd", background = "#1A1522", headers = "#9A90A8", text = "#F3EFF8", accent = "#C08CF2", edges = "#54336E" },
{ name = "Brass", background = "#1E1A12", headers = "#A89A7C", text = "#F7F0E0", accent = "#D9A441", edges = "#7A5A26" },
{ name = "Ember", background = "#20140E", headers = "#B39A88", text = "#FBF1E8", accent = "#FF8A3D", edges = "#8A3A12" },
{ name = "Frost", background = "#0F1C22", headers = "#8FB3BF", text = "#EAF8FC", accent = "#7FE3F0", edges = "#2D6572" },
{ name = "Neon", background = "#150F1C", headers = "#A58FB5", text = "#FFF0FB", accent = "#FF4FD8", edges = "#1F9DA3" },
}
local THEMES_PER_ROW = 5
local SWATCH_HUES = {
{ 0, 0 },
{ 4, 1.0 },
{ 16, 0.85 },
{ 28, 1.0 },
{ 42, 1.0 },
{ 54, 1.0 },
{ 72, 0.75 },
{ 100, 0.85 },
{ 172, 0.9 },
{ 212, 1.0 },
{ 238, 0.9 },
{ 275, 0.9 },
{ 322, 0.9 },
}
local SWATCH_ROWS = {
background = { l = 0.14, s = 0.55 },
headers = { l = 0.64, s = 0.40 },
text = { l = 0.93, s = 1.00 },
accent = { l = 0.62, s = 0.95 },
edges = { l = 0.46, s = 0.62 },
}
local function hsl(hue, sat, light)
local c = (1 - math.abs(2 * light - 1)) * sat
local hp = (hue % 360) / 60
local x = c * (1 - math.abs(hp % 2 - 1))
local r, g, b = 0, 0, 0
if hp < 1 then r, g = c, x elseif hp < 2 then r, g = x, c elseif hp < 3 then g, b = c, x
elseif hp < 4 then g, b = x, c elseif hp < 5 then r, b = x, c else r, b = c, x end
local m = light - c / 2
return string.format("#%02X%02X%02X", math.floor((r + m) * 255 + 0.5),
math.floor((g + m) * 255 + 0.5), math.floor((b + m) * 255 + 0.5))
end
local SWATCHES = {}
for key, row in pairs(SWATCH_ROWS) do
SWATCHES[key] = {}
for n, hue in ipairs(SWATCH_HUES) do
SWATCHES[key][n] = (key == "text" and hue[2] == 0) and "#FFFFFF" or hsl(hue[1], row.s * hue[2], row.l)
end
end
local FRAME_PRESETS = {
{ name = "None", frame = "none", trim = "" },
{ name = "Hexagon", frame = "", trim = "", upload = true },
{ name = "Plate", frame = "", trim = "", upload = true },
{ name = "Bracket", frame = "", trim = "", upload = true },
{ name = "Riveted", frame = "", trim = "", upload = true },
}
local FIELD_LABELS = {
{ label = "Rating", key = "rating" },
{ label = "Skills", key = "skills" },
{ label = "Wargear", key = "wargear" },
{ label = "Rules", key = "rules" },
{ label = "Note", key = "note" },
}
local STAT_HEADER = "^M%s+WS%s+BS%s+S%s+T%s+W%s+I%s+A%s+Sv%s+Ld"
local WEAP_HEADER = "^Weapon%s+SR"
local COL = { sr = 1, lr = 2, str = 3, ap = 4, l = 5, traits = 6 }
local rosterText = ""
local function splitTab(line)
local parts = {}
for part in ((line or "") .. "\t"):gmatch("([^\t]*)\t") do
parts[#parts + 1] = trim(part)
end
return parts
end
local function extractField(t, label)
return t:match("^" .. label .. ":%s*(.*)")
end
local MAX_COPIES = 6
local function splitCount(str)
str = str or ""
local a, b, n = str:find("%s*%(%s*[xX]%s*(%d+)%s*%)")
n = tonumber(n)
if not n or n < 1 then return str, 1 end
return trim(str:sub(1, a - 1) .. " " .. str:sub(b + 1)), math.min(n, MAX_COPIES)
end
local function cleanItemName(str, removeInfo)
if not str or str == "" then return "" end
if removeInfo then str = str:gsub("%s*%b()%s*", "") end
str = trim(str)
return (str:lower():gsub("(%a)([%w_']*)", function(f, r) return f:upper() .. r end))
end
local function parseProfile(mode, raw)
local p = splitTab((raw or ""):gsub("^\t+", ""))
local function col(key, fallback)
local v = p[COL[key]]
if v == nil or v == "" then return fallback end
return v
end
return {
mode = mode or "",
sr = col("sr", "-"), lr = col("lr", "-"), str = col("str", "-"),
ap = col("ap", "-"), l = col("l", "-"), traits = col("traits", ""),
}
end
local function isEmptyProfile(p)
if p.traits ~= "" and p.traits ~= "-" then return false end
for _, k in ipairs({ "sr", "lr", "str", "ap", "l" }) do
if p[k] ~= "" and p[k] ~= "-" then return false end
end
return true
end
local function findBlockStarts(lines)
local starts = {}
for i, line in ipairs(lines) do
if line:match("^%d+\t%s*$") then
starts[#starts + 1] = i
elseif trim(line):match("^%d+$") then
for j = i + 1, math.min(i + 3, #lines) do
if trim(lines[j]):match("^Rating:%s*%d") then
starts[#starts + 1] = i
break
end
end
end
end
return starts
end
local WARGEAR_GRANTS = {
conduitofozostium = { subtype = "Wyrd", power = "Force Blast" },
glovesofozostium = { subtype = "Wyrd", power = "Flaming Weapon" },
}
local function grantKey(name) return (tostring(name or ""):lower():gsub("[^%w]", "")) end
local function listNames(s)
local out, depth, cur = {}, 0, {}
for c in (tostring(s or "") .. ","):gmatch(".") do
if c == "(" then depth = depth + 1 elseif c == ")" and depth > 0 then depth = depth - 1 end
if c == "," and depth == 0 then
local name = trim(table.concat(cur))
if name ~= "" then out[#out + 1] = name end
cur = {}
else
cur[#cur + 1] = c
end
end
return out
end
local function applyGrants(f)
for _, item in ipairs(listNames(f.wargear)) do
local g = WARGEAR_GRANTS[grantKey(item)]
if g and g.subtype then
local parts = {}
for p in (f.role .. "•"):gmatch("(.-)•") do parts[#parts + 1] = trim(p) end
local has = false
for tag in ((parts[2] or "") .. ","):gmatch("([^,]*),") do
has = has or grantKey(tag) == grantKey(g.subtype)
end
if not has then
if #parts < 2 or parts[2] == "" then parts[2] = g.subtype
else parts[2] = parts[2] .. ", " .. g.subtype end
f.role = table.concat(parts, " • ")
end
end
if g and g.power then
local has = false
for _, s in ipairs(listNames(f.skills)) do has = has or grantKey(s) == grantKey(g.power) end
if not has then
local s = trim(f.skills or "")
f.skills = (s ~= "" and s ~= "-" and s ~= "—") and (s .. ", " .. g.power) or g.power
end
end
end
end
local function parseBlock(lines)
local f = { name = "", role = "", statKeys = {}, statVals = {}, weapons = {} }
local statValIdx = nil
local i = 2
while i <= #lines do
local raw, t = lines[i], trim(lines[i])
i = i + 1
if t == "" then
elseif f.name == "" then
f.name = t
elseif t:match("%s•%s") then
f.role = t
else
local matched = false
for _, lbl in ipairs(FIELD_LABELS) do
local v = extractField(t, lbl.label)
if v then f[lbl.key] = trim(v); matched = true; break end
end
if not matched and t:match(STAT_HEADER) then
f.statKeys = splitTab(raw)
if i <= #lines then
f.statVals, statValIdx = splitTab(lines[i]), i
i = i + 1
end
end
end
end
local cur = nil
local function flush()
if cur and #cur.profiles > 0 then f.weapons[#f.weapons + 1] = cur end
cur = nil
end
local function isMeta(t, idx)
if idx == statValIdx or t == f.name or t:match("%s•%s") or t:match(STAT_HEADER) then
return true
end
for _, lbl in ipairs(FIELD_LABELS) do
if t:match("^" .. lbl.label .. ":") then return true end
end
return false
end
local function add(p) if not isEmptyProfile(p) then cur.profiles[#cur.profiles + 1] = p end end
local group = nil
i = 2
while i <= #lines do
local raw, t, idx = lines[i], trim(lines[i]), i
i = i + 1
if t == "" or isMeta(t, idx) then
elseif t:match(WEAP_HEADER) then
flush()
elseif t:match("^%- %a") then
if cur and i <= #lines then
group = t:match("^%- (.*)")
add(parseProfile(group, lines[i]))
i = i + 1
end
elseif t:match("^%-%-+ %a") then
if cur and i <= #lines then
local p = parseProfile(t:match("^%-%-+ (.*)"), lines[i])
p.group = group
add(p)
i = i + 1
end
elseif raw:find("\t") then
if cur then add(parseProfile("", raw)) end
else
flush()
cur, group = { name = t, profiles = {} }, nil
local nr = lines[i]
if nr and nr:find("\t") and not trim(nr):match("^%- %a") and trim(nr) ~= "" then
add(parseProfile("", nr))
i = i + 1
end
end
end
flush()
applyGrants(f)
return f
end
local function parseExport(raw)
local text = raw:gsub("\r\n", "\n"):gsub("\r", "\n")
local lines = {}
for ln in (text .. "\n"):gmatch("([^\n]*)\n") do
if trim(ln) ~= "" then lines[#lines + 1] = ln end
end
local starts, fighters = findBlockStarts(lines), {}
local gang = (starts[1] or 1) > 1 and trim(lines[1]) or nil
local kind = gang and (starts[1] or 1) > 2 and trim(lines[2]) or nil
if kind and (kind:find(":%s*$") or kind:find("^%d")) then kind = nil end
for bi, si in ipairs(starts) do
local block = {}
for k = si, (starts[bi + 1] or (#lines + 1)) - 1 do block[#block + 1] = lines[k] end
local f = parseBlock(block)
if f.name ~= "" then fighters[#fighters + 1] = f end
end
return fighters, gang, kind
end
local function fmtRange(sr, lr)
if sr == "T" or lr == "T" then return "T" end
if sr == "E" or lr == "E" then return "Melee" end
local hasS, hasL = sr ~= "-" and sr ~= "", lr ~= "-" and lr ~= ""
if hasS and hasL then return sr .. "/" .. lr end
if hasS then return sr end
if hasL then return lr end
return nil
end
local function buildDesc(f)
local out = {}
local function ln(s) out[#out + 1] = s or "" end
if f.role ~= "" then ln(C.role .. f.role .. R) end
if #f.statKeys > 0 and #f.statVals > 0 then
ln("")
local k1, v1, k2, v2, n = {}, {}, {}, {}, 0
for k, key in ipairs(f.statKeys) do
if key ~= "" then
n = n + 1
local pk = key .. string.rep(" ", math.max(1, HEADER_SPACING[key] or SPACING_DEFAULT))
local pv = (f.statVals[k] or "?") ..
string.rep(" ", math.max(1, STAT_SPACING[key] or SPACING_DEFAULT))
if n <= STAT_PER_ROW then k1[#k1 + 1], v1[#v1 + 1] = pk, pv
else k2[#k2 + 1], v2[#v2 + 1] = pk, pv end
end
end
if #k1 > 0 then ln(C.skey .. table.concat(k1) .. R); ln(table.concat(v1)) end
if #k2 > 0 then ln(""); ln(C.skey .. table.concat(k2) .. R); ln(table.concat(v2)) end
end
if #f.weapons > 0 then
ln("")
for _, w in ipairs(f.weapons) do
ln(C.weap .. cleanItemName(w.name) .. R)
for _, p in ipairs(w.profiles) do
local parts = {}
if p.mode ~= "" then
local mode = cleanItemName(p.mode, true)
if p.group then mode = cleanItemName(p.group, true) .. ": " .. mode end
parts[#parts + 1] = C.mode .. "> [" .. mode .. "]\n" .. R
end
local rng = fmtRange(p.sr, p.lr)
if rng then parts[#parts + 1] = rng end
parts[#parts + 1] = "S:" .. p.str .. " "
parts[#parts + 1] = "AP:" .. p.ap .. " "
parts[#parts + 1] = "L:" .. p.l .. " "
local row = table.concat(parts, " ") .. "\n"
if p.traits ~= "" and p.traits ~= "-" then
row = row .. " " .. C.trait .. p.traits .. R .. "\n"
end
ln(row)
end
end
end
if f.skills then ln(C.skill .. f.skills .. R) end
if f.wargear then ln(C.gear .. f.wargear .. R) end
if f.rules then ln(C.rule .. f.rules .. R) end
return table.concat(out, "\n")
end
local function traitValue(traits, pattern)
for t in ((traits or "") .. ","):gmatch("([^,]*),") do
local v = trim(t):lower():match("^" .. pattern .. "$")
if v then return v end
end
end
local RANKS = { leader = "Leader", champion = "Champion", ganger = "Ganger", prospect = "Prospect", brute = "Brute" }
local SPECIALISMS = { medic = "medic", tech = "tech", brawler = "melee",
heavy = "ranged", gunner = "ranged", gunslinger = "ranged", scout = "ranged", sniper = "ranged" }
local CATEGORY_ORDER = { "wyrd", "loner", "medic", "tech", "melee", "ranged", "beast" }
local function splitRole(role)
local parts = {}
for p in ((role or "") .. "•"):gmatch("(.-)•") do parts[#parts + 1] = trim(p) end
if #parts < 2 then return trim(role), nil, nil end
local rank, has = nil, {}
for tag in (parts[2] .. ","):gmatch("([^,]*),") do
local t = trim(tag):lower()
rank = rank or RANKS[t]
has[t] = true
end
if has.specialist then
local spec = SPECIALISMS[(parts[3] or ""):lower()]
if spec then has[spec] = true end
end
for _, c in ipairs(CATEGORY_ORDER) do
if has[c] then return parts[1], rank, c end
end
return parts[1], rank, nil
end
local function splitOwner(role)
local parts, owner = {}, nil
for p in ((role or "") .. "•"):gmatch("(.-)•") do
local name = trim(p):match("^[Oo][Ww][Nn][Ee][Rr]%s*:%s*(.-)$")
if name then
if trim(name) ~= "" then owner = trim(name) end
else
parts[#parts + 1] = trim(p)
end
end
if not owner then return role, nil end
return table.concat(parts, " • "), owner
end
local function meleeProfile(p)
for t in ((p.traits or "") .. ","):gmatch("([^,]*),") do
if trim(t):lower() == "melee" then return true end
end
return false
end
local function splitMixed(name, profiles)
local melee, ranged = {}, {}
for _, p in ipairs(profiles) do
if meleeProfile(p) then melee[#melee + 1] = p else ranged[#ranged + 1] = p end
end
if #melee == 0 or #ranged == 0 then return { { name = name, profiles = profiles } } end
local parts = {}
for part in (name .. "/"):gmatch("([^/]*)/") do
if trim(part) ~= "" then parts[#parts + 1] = trim(part) end
end
local function key(s) return trim((tostring(s or ""):lower():gsub("%b()", ""):gsub("%*", ""))) end
local function named(list)
local own = list[1].group or (#list == 1 and list[1].mode ~= "" and list[1].mode) or nil
if own and #parts >= 2 then
for _, part in ipairs(parts) do
if key(own) ~= "" and key(part):find(key(own), 1, true) then return part end
end
end
return own or name
end
return { { name = named(melee), profiles = melee, single = #melee == 1 },
{ name = named(ranged), profiles = ranged, single = #ranged == 1 } }
end
local function toCardFighter(f)
local stats = {}
for k, key in ipairs(f.statKeys) do
if key ~= "" then stats[key] = f.statVals[k] or "-" end
end
local weapons = {}
for wi = 1, #f.weapons do
local w = f.weapons[wi]
local name, copies = splitCount(w.name)
for _ = 1, copies do
for _, part in ipairs(splitMixed(name, w.profiles)) do
local profiles = {}
for _, p in ipairs(part.profiles) do
profiles[#profiles + 1] = {
name = not part.single and p.mode ~= "" and cleanItemName(p.mode, true) or nil,
SR = p.sr, LR = p.lr, S = p.str, AP = p.ap, L = p.l,
D = traitValue(p.traits, "damage%s*%(%s*(%d+)%s*%)") or "-",
Am = traitValue(p.traits, "ammo%s*%(%s*(%d%+?)%s*%)") or "-",
traits = p.traits,
}
end
weapons[#weapons + 1] = { name = cleanItemName(part.name), profiles = profiles }
end
end
end
local role, owner = splitOwner(f.role)
local ftype, rank, category = splitRole(role)
return {
name = f.name, rank = rank or "None", ftype = ftype ~= "" and ftype or "None", category = category,
role = role, owner = owner or f.petOf, rating = f.rating,
skills = f.skills or "", wargear = f.wargear or "",
rules = f.rules,
note = f.note,
stats = stats, weapons = weapons,
}
end
local function baseFor(obj, desc)
local ok, b = callIfHas(obj, "getBase")
local described = MODEL.baseFromLine(obj, desc, ok and type(b) == "table" and b or nil)
if described then return described end
if ok and type(b) == "table" and b.source == "manual" and tonumber(b.diameter) then
local d = tonumber(b.diameter)
return MODEL.baseRecord(tonumber(b.mm) or d * MODEL.MM_PER_INCH, "manual", nil, nil, nil,
b.shape == "oval" and tonumber(b.length) and b.length * MODEL.MM_PER_INCH or nil, b.axis)
end
return MODEL.measureBase(obj)
end
local function baseText(b)
if not b then return "not measured (the card assumes its default)" end
local t = MODEL.baseLabel(b)
if b.source ~= "measured" then return t .. " (" .. (b.source == "manual" and "set by hand" or "in description") .. ")" end
if b.guess then
return t .. string.format(" (GUESSED from the model's %s, narrow side %gmm -- check it; put \"Base: %s\" in its description)",
tostring(b.how or "?"), b.raw or 0, t:gsub("%s+oval$", ""))
end
return t
end
local function luaString(s)
return '"' .. s:gsub('[\1-\31\127"\\]', function(c)
if c == "\n" then return "\\n" elseif c == "\r" then return "\\r"
elseif c == "\t" then return "\\t" elseif c == '"' then return '\\"'
elseif c == "\\" then return "\\\\" end
local b = c:byte()
if b < 32 or b == 127 then return string.format("\\%03d", b) end
return c
end) .. '"'
end
local function toLua(v)
local t = type(v)
if t == "string" then return luaString(v) end
if t == "number" or t == "boolean" then return tostring(v) end
if t ~= "table" then return "nil" end
local keys = {}
for k in pairs(v) do keys[#keys + 1] = k end
table.sort(keys, function(a, b)
if type(a) == type(b) then return a < b end
return type(a) == "number"
end)
local parts = {}
for _, k in ipairs(keys) do
local key = type(k) == "number" and ("[" .. k .. "]") or ("[" .. luaString(k) .. "]")
parts[#parts + 1] = key .. " = " .. toLua(v[k])
end
return "{ " .. table.concat(parts, ", ") .. " }"
end
local IMPORT_MARKER = "local IMPORTED = nil --@@MUNDA_IMPORT@@"
local function modelScript() return THIN_SCRIPT or CARD_SCRIPT end
local function cardScriptFor(fighter, id)
local base = modelScript()
local a, b = base:find(IMPORT_MARKER, 1, true)
if not a then error("the embedded card script has no import line -- rebuild the importer") end
return base:sub(1, a - 1)
.. "local IMPORTED = " .. toLua({ id = id, fighter = fighter }) .. " --@@MUNDA_IMPORT@@"
.. base:sub(b + 1)
end
local function sameLooks(a, b)
for _, k in ipairs(MODEL.LOOKS_KEYS) do if (a[k] or "") ~= (b[k] or "") then return false end end
return true
end
local upgradeCard, cardIsCurrent
local function writeLooks(obj, t)
obj.setGMNotes(MODEL.notesWithLooks(obj.getGMNotes(), t and MODEL.formatLooks(t) or nil))
local ok, script = pcall(function() return obj.getLuaScript() end)
script = ok and tostring(script or "") or ""
if not script:find("@@MUNDA_IMPORT@@", 1, true) then return end
if cardIsCurrent(script) or not upgradeCard(obj, script) then callIfHas(obj, "reloadLooks") end
end
local function gangTag(name)
name = trim((tostring(name or ""):gsub("[^%w%s_%-%.']", ""):gsub("%s+", " ")))
return name ~= "" and (GANG_TAG .. name:sub(1, 60)) or nil
end
local function setGang(obj, tag)
local ok, tags = pcall(function() return obj.getTags() end)
for _, t in ipairs(ok and tags or {}) do
local old = t:sub(1, #GANG_TAG) == GANG_TAG
for _, o in ipairs(OLD_TAGS) do old = old or t:sub(1, #o) == o end
if old and t ~= tag then obj.removeTag(t) end
end
if tag and not obj.hasTag(tag) then obj.addTag(tag) end
end
local function cardModels(tag)
local out = {}
for _, obj in ipairs(getAllObjects()) do
if IMPORT_TAG ~= "" and obj.hasTag(IMPORT_TAG) and obj.hasTag(tag) then out[#out + 1] = obj end
end
return out
end
local lastGang = nil
local edit = MODEL.fullLooks(nil)
local targets = {}
local target = nil
local function installCard(obj, script, state)
if IMPORT_TAG ~= "" and not obj.hasTag(IMPORT_TAG) then obj.addTag(IMPORT_TAG) end
obj.setLuaScript("")
Wait.time(function()
if obj and not obj.isDestroyed() then
obj.setLuaScript(script)
if state then pcall(function() obj.script_state = state end) end
Wait.time(function()
if obj and not obj.isDestroyed() then obj.reload() end
end, 0.1)
end
end, 0.1)
end
local importCount = 0
local function splitCard(script)
local a = script:find("local IMPORTED = ", 1, true)
local _, b = script:find("--@@MUNDA_IMPORT@@", a or 1, true)
if not (a and b) then return nil end
return script:sub(1, a - 1), script:sub(a, b), script:sub(b + 1)
end
local CARD_PARTS = {}
cardIsCurrent = function(script)
if not CARD_PARTS.pre then
local base = modelScript()
local a, b = base:find(IMPORT_MARKER, 1, true)
if not a then return false end
CARD_PARTS.pre, CARD_PARTS.post = base:sub(1, a - 1), base:sub(b + 1)
end
local pre, _, post = splitCard(script)
return pre ~= nil and #pre == #CARD_PARTS.pre and #post == #CARD_PARTS.post
and pre == CARD_PARTS.pre and post == CARD_PARTS.post
end
upgradeCard = function(obj, script)
local slim = script:find("MUNDA_THIN = 1", 1, true) ~= nil
if slim and not THIN_SCRIPT then return false end
local _, line = splitCard(script)
local base = modelScript()
local a, b = base:find(IMPORT_MARKER, 1, true)
if not (line and a) then return false end
local state = nil
if THIN_SCRIPT and not slim then
if not engineHost() then return false end
local ok, s = callIfHas(obj, "onSave")
state = ok and type(s) == "string" and s or nil
end
installCard(obj, base:sub(1, a - 1) .. line .. base:sub(b + 1), state)
return true
end
local function readRoster(rawText)
if (rawText or ""):match("^%s*$") then
printToAll(IMPORT_PREFIX .. "Nothing to import -- paste a roster export first.", { 1, 0.5, 0.1 })
return nil
end
local ok, fighters, gang, gangType = pcall(parseExport, rawText)
if not ok then
printToAll(IMPORT_PREFIX .. "Parse error: " .. tostring(fighters), { 1, 0.2, 0.2 })
return nil, "Parse error: " .. tostring(fighters)
end
local function plain(s) return (tostring(s or ""):lower():gsub("[^%w]", "")) end
for _, f in ipairs(fighters) do
local role, owner = splitOwner(f.role)
local kind, tags = tostring(role or ""):match("^(.-)•(.*)$")
if not owner and kind and ("," .. tags .. ","):lower():find(",%s*pet%s*,") then
local found, n = nil, 0
for _, o in ipairs(fighters) do
local has = false
for item in ((o.wargear or "") .. ","):gmatch("([^,]*),") do has = has or plain(item) == plain(kind) end
if has and o ~= f then found, n = o.name, n + 1 end
end
if n == 1 then f.petOf = found end
end
end
return fighters, gang, gangType
end
local function applyImport(fighters, gang, gangType, modelFor, missing, rename)
importCount = importCount + 1
local batch = string.format("%s-%d-%d", self.getGUID(), os.time(), importCount)
local applied, notFound, used, bases = 0, {}, {}, {}
local busObjs, busStamps = {}, {}
local tag = gangTag(gang)
if tag then lastGang = tag end
for fi, f in ipairs(fighters) do
local obj = modelFor(fi, f, used)
if obj then
used[obj.getGUID()] = true
if rename then pcall(function() obj.setName(f.name) end) end
local okD, oldDesc = pcall(function() return obj.getDescription() end)
oldDesc = okD and oldDesc or ""
local base, kept = baseFor(obj, oldDesc), select(2, MODEL.baseLine(oldDesc))
obj.setDescription(buildDesc(f) .. (kept and ("\n\n" .. kept) or ""))
setGang(obj, tag)
if not MODEL.parseLooks(obj.getGMNotes()) then
obj.setGMNotes(MODEL.notesWithLooks(obj.getGMNotes(), MODEL.formatLooks(MODEL.fullLooks(nil))))
end
local cf = toCardFighter(f)
local height, tall = MODEL.height(obj)
cf.base, cf.height = base, height
cf.gangType = gangType
local okL, lift = callIfHas(obj, "getLift")
cf.lift = okL and tonumber(lift) or nil
busStamps[#busObjs + 1] = __nqs_mundane_bus.stampOf(obj)
busObjs[#busObjs + 1] = obj
installCard(obj, cardScriptFor(cf, batch .. "-" .. fi))
obj.highlightOn({ 0, 1, 0 }, 0.8)
applied = applied + 1
bases[#bases + 1] = f.name .. ": " .. baseText(base)
.. (tall and string.format(', %.1f" tall', tall) or ", height not measured")
else
notFound[#notFound + 1] = f.name
end
end
printToAll(string.format(IMPORT_PREFIX .. "Imported %d fighter(s) onto their models.", applied),
{ 0.3, 1, 0.4 })
if THIN_SCRIPT and applied > 0 and not engineHost() then
printToAll(IMPORT_PREFIX .. "No Mundane Controller on the table: the fighters' cards run in it, "
.. "and show once it is out.", { 1, 0.7, 0.2 })
end
if #notFound > 0 then
printToAll(IMPORT_PREFIX .. missing, { 1, 0.7, 0.2 })
for _, n in ipairs(notFound) do printToAll(IMPORT_PREFIX .. "    * " .. n, { 1, 0.85, 0.5 }) end
end
if #bases > 0 then
printToAll(IMPORT_PREFIX .. "Bases / Heights (put \"Base: XXmm\" (or \"Base: 90x52mm oval\") in descriptions before import, if it is not recognized correctly):",
{ 0.6, 0.85, 1 })
for _, n in ipairs(bases) do printToAll(IMPORT_PREFIX .. "    * " .. n, { 0.8, 0.92, 1 }) end
end
__nqs_mundane_bus.refreshed(busObjs, busStamps, applied)
return applied, notFound
end
local PICK = {
open = false, rows = {}, pending = nil, pendingColor = nil,
SYMBOLS = { leader = "♛", champion = "♚", ganger = "♞", prospect = "♟", brute = "♜" },
GREEN = { 0.3, 1, 0.4 },
SCAN_GLOW = 3,
NOT_MODELS = { Dice = true, Card = true, Deck = true, Tablet = true, Bag = true, Infinite = true,
Board = true, Surface = true, Hand = true, Scripting = true },
LOOK = {
idle = { WASH, INK, "#5C6264" },
wait = { LIT, PALE, "#C4C3BD" },
done = { "#3D6E3AE6|#4C8247E6|#2E5A2BE6|#3D6E3A66", PALE, "#D2E0CE" },
},
GREEN_LIT = "#3D6E3AE6|#4C8247E6|#2E5A2BE6|#3D6E3A66",
HINT = "Click a Fighter, then pick up its model on the table (hold left-click on it).",
RIGHT_HINT = "Right-click an entry to remove the assignment.",
}
function PICK.fill(fighters, gang, gangType)
PICK.fighters, PICK.gang, PICK.gangType = fighters, gang, gangType
PICK.rows, PICK.pending, PICK.pendingColor = {}, nil, nil
for _, f in ipairs(fighters) do
local ftype, rank = splitRole((splitOwner(f.role)))
PICK.rows[#PICK.rows + 1] = { name = f.name, ftype = ftype ~= "" and ftype or nil,
symbol = PICK.SYMBOLS[tostring(rank or ""):lower()] or "" }
end
end
function PICK.count()
local n = 0
for _, r in ipairs(PICK.rows) do if r.obj then n = n + 1 end end
return n
end
function PICK.eligible(obj)
if not obj or obj == self then return false end
local okD, gone = pcall(function() return obj.isDestroyed() end)
if okD and gone then return false end
local okT, kind = pcall(function() return obj.type end)
if okT and PICK.NOT_MODELS[tostring(kind)] then return false end
for _, tag in ipairs({ CONTROLLER_TAG, IMPORTER_TAG, FEEDBACK.TAG }) do
local okH, has = pcall(function() return obj.hasTag(tag) end)
if okH and has then return false end
end
return true
end
PICK.EM = {}
for em, chars in pairs({ [0.24] = "'", [0.28] = " .,:;!|ijlI", [0.34] = "ft-()[]", [0.39] = "r\"",
[0.5] = "z", [0.56] = "acekPsvxyJ0123456789", [0.61] = "bdghnopquFLTZ",
[0.67] = "ESVXY", [0.72] = "ABCDHKNRU", [0.78] = "wGOQ", [0.83] = "M",
[0.89] = "m", [0.94] = "W" }) do
for c in chars:gmatch(".") do PICK.EM[c] = em end
end
function PICK.em(text)
local w = 0
for c in tostring(text or ""):gmatch("[\1-\127\194-\244][\128-\191]*") do
w = w + (PICK.EM[c] or (c:match("^%u$") and 0.72) or 0.6)
end
return w
end
function PICK.cut(text, size, room)
text = tostring(text or "")
if PICK.em(text) * size <= room then return text end
local chars = {}
for c in text:gmatch("[\1-\127\194-\244][\128-\191]*") do chars[#chars + 1] = c end
local dots = PICK.em("...") * size
while #chars > 0 do
chars[#chars] = nil
local left = trim(table.concat(chars))
if PICK.em(left) * size + dots <= room then return left .. "..." end
end
return ""
end
function PICK.state(n)
local r = PICK.rows[n]
return PICK.pending == n and "wait" or (r and r.obj) and "done" or "idle"
end
function PICK.look(n)
return PICK.LOOK[PICK.state(n)]
end
function PICK.confirmLook()
local n = PICK.count()
if n == 0 then return "Confirm and Import", WASH, INK end
return string.format("Confirm and Import %d Fighter%s", n, n == 1 and "" or "s"), PICK.GREEN_LIT, PALE
end
PICK.shown = {}
function PICK.draw(n)
if not PICK.rows[n] then return end
local state = PICK.state(n)
if PICK.shown[n] == state then return end
PICK.shown[n] = state
local look = PICK.LOOK[state]
self.UI.setAttribute("pick_" .. n, "colors", look[1])
self.UI.setAttribute("pickSym_" .. n, "color", look[2])
self.UI.setAttribute("pickName_" .. n, "color", look[2])
self.UI.setAttribute("pickType_" .. n, "color", look[3])
end
function PICK.drawConfirm()
local text, tint, ink = PICK.confirmLook()
if PICK.shown.confirm == text then return end
PICK.shown.confirm = text
self.UI.setAttribute("pickConfirm", "colors", tint)
self.UI.setAttribute("pickConfirm", "textColor", ink)
setLabel("pickConfirm", text)
end
function PICK.hint(text)
text = text or PICK.HINT
if PICK.shown.hint == text then return end
PICK.shown.hint = text
self.UI.setValue("pickHint", text)
end
function PICK.light(obj, on)
if not obj then return end
pcall(function() if on then obj.highlightOn(PICK.GREEN) else obj.highlightOff() end end)
end
function PICK.wait(n, color)
local was = PICK.pending
PICK.pending, PICK.pendingColor = n, n and color or nil
if was and was ~= n then PICK.draw(was) end
if n then
PICK.draw(n)
PICK.hint("Now pick up the model for " .. PICK.rows[n].name .. " (click it again to stop).")
else
PICK.hint()
end
end
function PICK.give(n, obj)
local r = PICK.rows[n]
for k, other in ipairs(PICK.rows) do
if k ~= n and other.obj == obj then other.obj = nil; PICK.draw(k) end
end
if r.obj and r.obj ~= obj then PICK.light(r.obj, false) end
r.obj = obj
PICK.light(obj, true)
PICK.wait(nil)
PICK.draw(n)
PICK.drawConfirm()
end
function PICK.clear(n)
local r = PICK.rows[n]
if not r then return end
PICK.light(r.obj, false)
r.obj = nil
if PICK.pending == n then PICK.wait(nil) end
PICK.draw(n)
PICK.drawConfirm()
end
function PICK.pickedUp(color, obj)
if not (PICK.open and PICK.pending) then return end
if PICK.pendingColor and color and color ~= PICK.pendingColor then return end
if not PICK.eligible(obj) then return end
PICK.give(PICK.pending, obj)
end
function PICK.destroyed(obj)
if not PICK.open then return end
for k, r in ipairs(PICK.rows) do
if r.obj == obj then r.obj = nil; PICK.draw(k); PICK.drawConfirm() end
end
end
function PICK.scan()
if not PICK.open then return 0, 0, 0 end
PICK.wait(nil)
local wanted, named = {}, {}
for _, r in ipairs(PICK.rows) do wanted[tostring(r.name):lower()] = true end
for _, obj in ipairs(getAllObjects()) do
local ok, name = pcall(function() return obj.getName():lower() end)
if ok and wanted[name] and PICK.eligible(obj) then
named[name] = named[name] or {}
table.insert(named[name], obj)
end
end
local match, found = {}, 0
for k, r in ipairs(PICK.rows) do
local list = named[tostring(r.name):lower()]
if list and #list > 0 then match[k] = table.remove(list, 1); found = found + 1 end
end
local lost = 0
for k, r in ipairs(PICK.rows) do
local m = match[k]
if m then
if r.obj and r.obj ~= m then PICK.light(r.obj, false) end
r.obj = m
pcall(function() m.highlightOn(PICK.GREEN, PICK.SCAN_GLOW) end)
elseif r.obj then
for j, obj in pairs(match) do
if j ~= k and obj == r.obj then r.obj = nil; lost = lost + 1; break end
end
end
PICK.draw(k)
end
local left = #PICK.rows - PICK.count()
PICK.drawConfirm()
PICK.hint(found == 0 and "Scan Table: no models on the table are named like the Fighters."
or string.format("Scan Table: %d found by name%s%s.", found,
lost > 0 and string.format(" (%d from another Fighter)", lost) or "",
left > 0 and string.format(", %d still without a model", left) or ""))
return found, left, lost
end
function PICK.close()
for _, r in ipairs(PICK.rows) do PICK.light(r.obj, false) end
PICK.open, PICK.pending, PICK.pendingColor = false, nil, nil
end
local function framePresets()
local out = {}
for _, f in ipairs(FRAME_PRESETS) do
if not f.upload or f.frame ~= "" then out[#out + 1] = f end
end
return out
end
local function currentFrame()
for i, f in ipairs(framePresets()) do
if edit.frame == f.frame and edit.trim == (f.trim or "") then return i end
end
end
local ROSTER_HINT = "Paste the roster here (Print Options -> Roster -> Copy the table)..."
local FRAME_URL_HINT = "...or paste your own image URL (PNG or JPG, fixed width, any height)"
local function frameUrlText()
if currentFrame() or not tostring(edit.frame or ""):match("^https?://") then return FRAME_URL_HINT end
return edit.frame
end
local SWATCH_W = 25
local ROW_W = 92 + 28 + 86 + #SWATCH_HUES * SWATCH_W + (2 + #SWATCH_HUES) * 3
local PANEL_W = ROW_W + 2 * 9 + 2 * 3
local SECTION_H = 426
local IMPORT_H = 204
local PANEL_H = IMPORT_H + SECTION_H + 40 + 2 * 6 + 2 * 9 + 2 * 3
local EDIT_H = SECTION_H + 2 * 9 + 2 * 3
local function looksXml()
local rows = {}
local function add(s) rows[#rows + 1] = s end
add(string.format('<VerticalLayout id="appearanceSection"%s preferredHeight="%d" spacing="6" childForceExpandHeight="false">',
PICK.open and ' active="false"' or "", SECTION_H))
add('<Text preferredHeight="28" fontSize="20" fontStyle="Bold">UI Appearance</Text>')
for _, c in ipairs(MODEL.LOOKS_COLORS) do
local sw = {}
for n, hex in ipairs(SWATCHES[c.key]) do
sw[#sw + 1] = string.format('<Button id="pre_%s_%d" preferredWidth="%d" colors="%s"%s onClick="onSwatch" />',
c.key, n, SWATCH_W, colors(hex), BEVEL)
end
add(string.format(
'<HorizontalLayout preferredHeight="32" spacing="3" childForceExpandWidth="false">' ..
'<Text preferredWidth="92" fontSize="15" fontStyle="Bold" alignment="MiddleLeft">%s</Text>' ..
'<Image id="sw_%s" preferredWidth="28" color="%s"%s />' ..
'<InputField id="hex_%s" preferredWidth="86" fontSize="13" characterLimit="7" textAlignment="MiddleCenter" text="%s" onEndEdit="onHexEdit" />' ..
'%s</HorizontalLayout>', c.label, c.key, edit[c.key], BEVEL, c.key, edit[c.key], table.concat(sw)))
end
for first = 1, #THEME_PRESETS, THEMES_PER_ROW do
local th = {}
for n = first, first + THEMES_PER_ROW - 1 do
local t = THEME_PRESETS[n]
th[#th + 1] = t and string.format('<Button id="theme_%d" fontSize="14" onClick="onTheme">%s</Button>', n, t.name)
or '<Panel color="#00000000" />'
end
add('<HorizontalLayout preferredHeight="28" spacing="4">' .. table.concat(th) .. '</HorizontalLayout>')
end
local fr, cur = {}, currentFrame()
for n, f in ipairs(framePresets()) do
fr[#fr + 1] = string.format('<Button id="frame_%d" fontSize="14" colors="%s" textColor="%s" onClick="onFramePreset">%s</Button>',
n, n == cur and LIT or WASH, n == cur and PALE or INK, f.name)
end
add('<HorizontalLayout preferredHeight="28" spacing="4">' ..
'<Text preferredWidth="92" fontSize="15" fontStyle="Bold" alignment="MiddleLeft">Background</Text>' ..
table.concat(fr) .. '</HorizontalLayout>')
add(string.format('<HorizontalLayout preferredHeight="28" spacing="4" childForceExpandWidth="false">' ..
'<Text preferredWidth="92" fontSize="15" fontStyle="Bold" alignment="MiddleLeft">Templates</Text>' ..
'<InputField id="templatesUrl" preferredWidth="%d" fontSize="12" readOnly="true" textAlignment="MiddleLeft"' ..
' text="%s" />' ..
'</HorizontalLayout>', ROW_W - 96, xmlEsc(TEMPLATES_URL ~= "" and TEMPLATES_URL or TEMPLATES_SOON)))
add(string.format('<InputField id="frameUrl" preferredHeight="32" fontSize="13" textAlignment="MiddleLeft" text="%s"' ..
' onEndEdit="onFrameUrl" />', xmlEsc(frameUrlText())))
add(string.format(
'<HorizontalLayout preferredHeight="28" spacing="6">' ..
'<Button id="applyAll" fontSize="15" colors="%s" textColor="%s" onClick="onApplyAll">Apply UI to the whole Gang</Button>' ..
'<Button id="resetAll" fontSize="15" colors="%s" textColor="%s" onClick="onResetAll">Reset UI for the whole Gang</Button>' ..
'</HorizontalLayout>', LIT, PALE, RED, PALE))
add('</VerticalLayout>')
return table.concat(rows)
end
local function historyXml()
local lines = {}
for _, v in ipairs(CHANGELOG) do
lines[#lines + 1] = "v" .. v.version .. (v.note and ("  --  " .. v.note) or "")
for _, c in ipairs(v.changes) do lines[#lines + 1] = "   - " .. c end
lines[#lines + 1] = ""
end
return string.format([[
    <Panel id="historyPopup" active="false" rectAlignment="MiddleCenter" width="%d" height="%d"
           color="#1C2224F5" padding="14 14 12 12" outline="%s" outlineSize="2 2">
      <VerticalLayout spacing="8" childForceExpandHeight="false">
        <Text preferredHeight="30" fontSize="22" fontStyle="Bold" color="%s">Update History</Text>
        <Text preferredHeight="%d" fontSize="14" color="%s" alignment="UpperLeft">%s</Text>
        <Button preferredHeight="34" fontSize="16" colors="#FFFFFF26|#FFFFFF40|#FFFFFF1A|#FFFFFF1A"
                textColor="%s" outline="#E6E5E14D" onClick="onHistory">Close</Button>
      </VerticalLayout>
    </Panel>]], PANEL_W - 6, PANEL_H - 6, PAPER, PAPER, PANEL_H - 6 - 26 - 30 - 34 - 16, PAPER,
xmlEsc(table.concat(lines, "\n")), PAPER)
end
local PICK_ROW_H, PICK_GAP = 56, 6
local PICK_ROW_MIN = 44
local PICK_BAR = 12
local PICK_SIDE_W = 120
local PICK_H = IMPORT_H + SECTION_H + 6
local function fitFont(len, w, max)
return math.max(9, math.min(max, math.floor(w / (math.max(len, 1) * 0.6))))
end
function PICK.xml()
PICK.built, PICK.builtFor = PICK.open, PICK.open and PICK.roster or nil
if not PICK.open then return "" end
PICK.shown = { confirm = (PICK.confirmLook()), hint = PICK.HINT }
local inner = ROW_W
local listH = PICK_H - 28 - 18 - 16 - 3 - 3 - 36 - 6 * 6
local n = #PICK.rows
local rows = math.max(1, math.ceil(n / 2))
local rowH = math.min(PICK_ROW_H, math.max(PICK_ROW_MIN, math.floor((listH - (rows - 1) * PICK_GAP) / rows)))
local contentH = rows * rowH + (rows - 1) * PICK_GAP
local scroll = contentH > listH
local entriesW = scroll and inner - PICK_BAR - 4 or inner
local colW = (entriesW - PICK_GAP) / 2
local top = scroll and contentH or listH
local symW = math.floor(rowH * 0.8)
local textW = colW - symW - 12
local nameMax = math.max(10, math.min(19, math.floor(rowH * 0.36)))
local subMax = math.max(9, math.min(14, math.floor(rowH * 0.27)))
local out = {}
for k, r in ipairs(PICK.rows) do
local col, row = k <= rows and 0 or 1, (k - 1) % rows
local x = (col == 0 and -1 or 1) * (colW + PICK_GAP) / 2 - (inner - entriesW) / 2
local y = top / 2 - rowH / 2 - row * (rowH + PICK_GAP)
local textX = -colW / 2 + symW + 8 + textW / 2
local look = PICK.look(k)
PICK.shown[k] = PICK.state(k)
local sub = PICK.cut(r.ftype or "", subMax, textW)
out[#out + 1] = string.format([[
          <Panel offsetXY="%g %g" width="%g" height="%d" color="#00000000">
            <Button id="pick_%d" width="%g" height="%d" colors="%s" onMouseUp="onPickEntry"></Button>
            <Text id="pickSym_%d" offsetXY="%g 0" width="%d" height="%d" fontSize="%d" color="%s" raycastTarget="false">%s</Text>
            <Text id="pickName_%d" offsetXY="%g %g" width="%g" height="%g" fontSize="%d" fontStyle="Bold" color="%s"
                  alignment="MiddleLeft" raycastTarget="false">%s</Text>
            <Text id="pickType_%d" offsetXY="%g %g" width="%g" height="%g" fontSize="%d" fontStyle="Bold" color="%s"
                  alignment="MiddleLeft" raycastTarget="false">%s</Text>
          </Panel>]],
x, y, colW, rowH,
k, colW, rowH, look[1],
k, -colW / 2 + 6 + symW / 2, symW, rowH, math.floor(rowH * 0.62), look[2], r.symbol,
k, textX, rowH * 0.2, textW, rowH * 0.5, fitFont((utf8 and utf8.len(r.name)) or #r.name, textW, nameMax),
look[2], xmlEsc(r.name),
k, textX, -rowH * 0.24, textW, rowH * 0.45, subMax, look[3], xmlEsc(sub))
end
local title = "Select Fighters" .. (PICK.gang and PICK.gang ~= "" and ("  ·  " .. PICK.gang) or "")
local text, tint, ink = PICK.confirmLook()
local list = table.concat(out)
if scroll then
list = string.format([[
          <VerticalScrollView width="%g" height="%d" color="#00000000" scrollSensitivity="%d"
                              scrollbarBackgroundColor="#2931331A" scrollbarColors="#293133AA|#293133DD|#293133|#29313366">
            <Panel rectAlignment="UpperCenter" width="%g" height="%d" color="#00000000">%s
            </Panel>
          </VerticalScrollView>]], inner, listH, rowH, inner, contentH, list)
end
return string.format([[
      <VerticalLayout id="pickSection" preferredHeight="%d" spacing="6" childForceExpandHeight="false">
        <Text preferredHeight="28" fontSize="%d" fontStyle="Bold">%s</Text>
        <Text id="pickHint" preferredHeight="18" fontSize="14" fontStyle="Bold" verticalOverflow="Overflow">%s</Text>
        <Text preferredHeight="16" fontSize="13" fontStyle="Bold" color="#5C6264">%s</Text>
        <Image preferredHeight="3" color="#29313399" />
        <Panel id="pickList" preferredHeight="%d" color="#00000000">%s
        </Panel>
        <Image preferredHeight="3" color="#29313399" />
        <HorizontalLayout preferredHeight="36" spacing="6" childForceExpandWidth="false">
          <Button preferredWidth="%d" fontSize="17" onClick="onPickBack">Back</Button>
          <Button id="pickConfirm" preferredWidth="%d" fontSize="16" colors="%s" textColor="%s"
                  onClick="onPickConfirm">%s</Button>
          <Button id="pickScan" preferredWidth="%d" fontSize="17" onClick="onPickScan">Scan Table</Button>
        </HorizontalLayout>
      </VerticalLayout>]], PICK_H, fitFont(#title, inner, 20), xmlEsc(title), xmlEsc(PICK.HINT),
xmlEsc(PICK.RIGHT_HINT), listH, list, PICK_SIDE_W, inner - 2 * PICK_SIDE_W - 12, tint, ink, text, PICK_SIDE_W)
end
local function panelXml()
local body = string.format([[
      <VerticalLayout id="importSection"%s preferredHeight="%d" spacing="6" childForceExpandHeight="false">
      <Text preferredHeight="18" fontSize="14" fontStyle="Bold" verticalOverflow="Overflow">Paste a MundaManager roster export, then Select Fighters to pick their models.</Text>
      <Text preferredHeight="18" fontSize="14" fontStyle="Bold" verticalOverflow="Overflow">In the list, Scan Table picks the models already named like the Fighters.</Text>
      <Text preferredHeight="18" fontSize="14" fontStyle="Bold" verticalOverflow="Overflow">You can edit the UI of the Fighters by putting them on the pedestal.</Text>
      <Panel id="rosterBox" preferredHeight="47" color="#00000000">
        <InputField id="rosterInput" width="%d" height="47" lineType="MultiLineNewline" fontSize="13"
                    textAlignment="MiddleLeft" text="%s" onValueChanged="onRosterInputChanged"
                    onEndEdit="onRosterInputDone" />
      </Panel>
      <Button id="pickBtn" preferredHeight="36" fontSize="19" colors="%s" textColor="%s" onClick="onPickOpen">Select Fighters</Button>
      <HorizontalLayout preferredHeight="28" spacing="6" childForceExpandWidth="false">
        %s<Button id="historyBtn" preferredWidth="%g" fontSize="15" onClick="onHistory">Update History</Button>
      </HorizontalLayout>
      <Image preferredHeight="3" color="#29313399" />
      </VerticalLayout>
      %s%s]], PICK.open and ' active="false"' or "", IMPORT_H, ROW_W, xmlEsc(ROSTER_HINT), LIT, PALE,
THIN_SCRIPT and string.format('<Button id="convertBtn" preferredWidth="%g" fontSize="15" '
.. 'onClick="onConvertCards">Update Cards</Button>\n        ', (ROW_W - 6) / 2) or "",
THIN_SCRIPT and (ROW_W - 6) / 2 or ROW_W, looksXml(), PICK.xml())
return panelShell({ id = "importPanel", position = PANEL.position, rotation = PANEL.rotation, scale = PANEL.scale,
width = PANEL_W, height = PANEL_H, title = IMPORTER_NAME .. " (N26)", version = VERSION,
body = body, over = historyXml() })
end
local function panelAssets()
return { { name = "mundanePanelBg", url = PANEL_BG } }
end
local function currentGang()
return (target and gangOf(target)) or lastGang
end
local function drawEditor()
for _, c in ipairs(MODEL.LOOKS_COLORS) do
self.UI.setAttribute("sw_" .. c.key, "color", edit[c.key])
self.UI.setAttribute("hex_" .. c.key, "text", edit[c.key])
end
local cur = currentFrame()
for n in ipairs(framePresets()) do
self.UI.setAttribute("frame_" .. n, "colors", n == cur and LIT or WASH)
self.UI.setAttribute("frame_" .. n, "textColor", n == cur and PALE or INK)
end
self.UI.setAttribute("frameUrl", "text", frameUrlText())
end
local function editChanged()
drawEditor()
for _, o in ipairs(targets) do
if not o.isDestroyed() then writeLooks(o, edit) end
end
end
local function modelsOnSpots()
local found, seen = {}, {}
if not (Physics and Physics.cast and self.positionToWorld) then return found end
for _, spot in ipairs(looksSpots()) do
local p = self.positionToWorld(spot)
local hits = Physics.cast({ origin = { p.x, p.y + 1.5, p.z }, direction = { 0, 1, 0 }, type = 3,
size = { LOOKS_SPOT_SIZE, 3, LOOKS_SPOT_SIZE }, max_distance = 0 }) or {}
for _, h in ipairs(hits) do
local o = h.hit_object
if o and o ~= self and o.type ~= "Surface" and o.tag ~= "Surface" then
if not seen[o] then seen[o] = true; found[#found + 1] = o end
break
end
end
end
return found
end
local function panelPosition(h)
local function nums(str)
local t = {}
for n in tostring(str):gmatch("%-?[%d%.]+") do t[#t + 1] = tonumber(n) end
return t
end
local pos, rot, sc = nums(PANEL.position), nums(PANEL.rotation), nums(PANEL.scale)
local d = (PANEL_H - h) / 2 * (sc[2] or 1)
local rx, ry, rz = math.rad(rot[1] or 0), math.rad(rot[2] or 0), math.rad(rot[3] or 0)
local x, y, z = -d * math.sin(rz), d * math.cos(rz), 0
y, z = y * math.cos(rx) - z * math.sin(rx), y * math.sin(rx) + z * math.cos(rx)
x, z = x * math.cos(ry) + z * math.sin(ry), -x * math.sin(ry) + z * math.cos(ry)
local function f(v) return (string.format("%.2f", v):gsub("%.?0+$", "")) end
return f((pos[1] or 0) + x) .. " " .. f((pos[2] or 0) + y) .. " " .. f((pos[3] or 0) + z)
end
local function showSections()
local function show(id, on) self.UI.setAttribute(id, "active", on and "true" or "false") end
local editing = target ~= nil and not PICK.open
show("headerPanel", not editing)
show("importSection", not editing and not PICK.open)
show("appearanceSection", not PICK.open)
if PICK.built then show("pickSection", PICK.open) end
local h = editing and EDIT_H or PANEL_H
self.UI.setAttribute("importPanel", "height", tostring(h * PANEL_DETAIL))
self.UI.setAttribute("importPanel", "position", panelPosition(h))
end
local function checkSpot()
local now = modelsOnSpots()
local same = #now == #targets
for i = 1, #now do same = same and now[i] == targets[i] end
if same then return end
local was, newcomer = {}, nil
for _, o in ipairs(targets) do was[o] = true end
for _, o in ipairs(now) do
if not was[o] then
newcomer = newcomer or o
pcall(function() o.highlightOn({ 0.9, 0.8, 0.4 }, 1) end)
end
end
local changed = (#now == 0) ~= (#targets == 0)
targets, target = now, now[1]
if newcomer then edit = MODEL.fullLooks(MODEL.parseLooks(newcomer.getGMNotes())) end
drawEditor()
if changed then showSections() end
end
local function addSnapPoint(old)
if not (self.getSnapPoints and self.setSnapPoints) then return end
local c = LOOKS_SPOT_CENTER
local reach = (LOOKS_SPOT_COUNT + 1) / 2 * LOOKS_SPOT_GAP + LOOKS_SPOT_GAP
local function ours(q)
local x, z = q.x or q[1] or 0, q.z or q[3] or 0
for _, s in ipairs(old or {}) do
if math.abs(x - (s[1] or 0)) < 0.01 and math.abs(z - (s[3] or 0)) < 0.01 then return true end
end
return math.abs(z - c[3]) < 0.01 and math.abs(x - c[1]) <= reach
end
local pts = {}
for _, sp in ipairs(self.getSnapPoints() or {}) do
if not ours(sp.position or {}) then pts[#pts + 1] = sp end
end
for _, spot in ipairs(looksSpots()) do
pts[#pts + 1] = { position = spot, rotation = { 0, LOOKS_SPOT_TURN, 0 }, rotation_snap = true }
end
self.setSnapPoints(pts)
end
function onSave()
return JSON.encode({ version = VERSION, looks = edit, gang = lastGang, spots = looksSpots() })
end
function onLoad(saved)
if Updater_stateVersion then
local _ = nil
_, VERSION = Updater_stateVersion(saved)
end
local ok, data = pcall(function() return JSON.decode(saved or "") end)
if ok and type(data) == "table" then
if data.looks then edit = MODEL.fullLooks(data.looks) end
lastGang = data.gang
end
pcall(function()
if self.hasTag(CONTROLLER_TAG) then self.removeTag(CONTROLLER_TAG) end
if not self.hasTag(IMPORTER_TAG) then self.addTag(IMPORTER_TAG) end
end)
self.UI.setXml(detailed(panelXml(), "importPanel"), panelAssets())
addSnapPoint(ok and type(data) == "table" and data.spots or nil)
Wait.frames(drawEditor, 2)
Wait.time(checkSpot, SPOT_POLL, -1)
end
local spotToken = 0
local function spotSoon()
spotToken = spotToken + 1
local token = spotToken
Wait.time(function() if token == spotToken then checkSpot() end end, 0.5)
end
function onObjectDrop() spotSoon() end
function onObjectPickUp(color, obj) PICK.pickedUp(color, obj); spotSoon() end
function onObjectDestroy(obj) PICK.destroyed(obj); spotSoon() end
function onRosterInputChanged(player, value, id)
rosterText = value or ""
if rosterText == ROSTER_HINT then rosterText = "" end
end
function onRosterInputDone(player, value, id)
local text = value or rosterText
if text == nil or text == "" or text == ROSTER_HINT then return end
self.UI.setAttribute("rosterInput", "text", "")
self.UI.setAttribute("rosterInput", "text", text)
rosterText = text
end
function onFeedback(player, value, id)
FEEDBACK.open(PANEL, PANEL_H)
end
local historyOpen = false
function onPickOpen(player, value, id)
local fighters, gang, gangType = readRoster(rosterText)
if not fighters then return end
if #fighters == 0 then
printToAll(IMPORT_PREFIX .. "No fighters found in the roster -- copy the whole table from MundaManager.",
{ 1, 0.5, 0.1 })
return
end
PICK.fill(fighters, gang, gangType)
PICK.roster = rosterText
if historyOpen then onHistory() end
PICK.open = true
if PICK.built and PICK.builtFor == rosterText then
for k in ipairs(PICK.rows) do PICK.draw(k) end
PICK.drawConfirm()
PICK.hint()
showSections()
return
end
self.UI.setXml(detailed(panelXml(), "importPanel"), panelAssets())
Wait.frames(function()
if (rosterText or "") ~= "" then self.UI.setAttribute("rosterInput", "text", rosterText) end
drawEditor()
showSections()
end, 2)
end
function onPickEntry(player, value, id)
local n = tonumber(tostring(id or ""):match("pick_(%d+)$"))
if not (PICK.open and n and PICK.rows[n]) then return end
if value == "-2" then return PICK.clear(n) end
if value ~= "-1" and value ~= nil then return end
if PICK.pending == n then return PICK.wait(nil) end
local color = nil
pcall(function() color = player.color end)
PICK.wait(n, color)
pcall(function()
player.broadcast("Pick up the model for " .. PICK.rows[n].name .. " (hold left-click on it).", { 0.9, 0.8, 0.4 })
end)
end
function onPickScan(player, value, id)
PICK.scan()
end
function onPickBack(player, value, id)
PICK.close()
showSections()
end
function onPickConfirm(player, value, id)
if not PICK.open then return end
if PICK.count() == 0 then
printToAll(IMPORT_PREFIX .. "No models picked yet -- click a Fighter, then pick up its model.", { 1, 0.5, 0.1 })
return
end
local rows, fighters, gang, gangType = PICK.rows, PICK.fighters, PICK.gang, PICK.gangType
PICK.close()
showSections()
applyImport(fighters, gang, gangType, function(fi)
local obj = rows[fi] and rows[fi].obj
local okD, gone = pcall(function() return obj.isDestroyed() end)
if obj and okD and gone then return nil end
return obj
end, "No model picked for:", true)
end
local function findUnused(name, used)
local low = name:lower()
for _, obj in ipairs(getAllObjects()) do
if obj.getName():lower() == low and not used[obj.getGUID()] then return obj end
end
end
function importRoster(args)
local text = type(args) == "table" and (args.text or args[1]) or args
if type(text) ~= "string" or text:match("^%s*$") then
return { ok = false, error = "importRoster: expected a non-empty roster text" }
end
local fighters, gang, gangType = readRoster(text)
if not fighters then return { ok = false, error = tostring(gang or "importRoster: nothing to import") } end
local applied, notFound = applyImport(fighters, gang, gangType, function(_, f, used)
return findUnused(f.name, used)
end, "No model named:", false)
return { ok = true, applied = applied, notFound = notFound }
end
function onHistory(player, value, id)
historyOpen = not historyOpen
self.UI.setAttribute("historyPopup", "active", historyOpen and "true" or "false")
end
function onHexEdit(player, value, id)
local key = tostring(id or ""):match("^hex_(%a+)$")
local c = MODEL.hexColor(value)
if key and c then edit[key] = c end
editChanged()
end
function onSwatch(player, value, id)
local key, n = tostring(id or ""):match("^pre_(%a+)_(%d+)$")
local hex = key and SWATCHES[key] and SWATCHES[key][tonumber(n) or 0]
if hex then edit[key] = hex; editChanged() end
end
function onTheme(player, value, id)
local th = THEME_PRESETS[tonumber(tostring(id or ""):match("^theme_(%d+)$")) or 0]
if not th then return end
for _, c in ipairs(MODEL.LOOKS_COLORS) do edit[c.key] = th[c.key] end
editChanged()
end
function onFramePreset(player, value, id)
local f = framePresets()[tonumber(tostring(id or ""):match("^frame_(%d+)$")) or 0]
if not f then return end
edit.frame, edit.trim, edit.tint = f.frame, f.trim or "", "yes"
editChanged()
end
function onFrameUrl(player, value, id)
local url = trim(tostring(value or ""))
if url == FRAME_URL_HINT then url = "" end
if url == "" then edit.frame, edit.trim, edit.tint = "none", "", "yes"
else edit.frame, edit.trim, edit.tint = url, "", "no" end
editChanged()
end
local function wholeGang(looks, done, colour)
local gang = currentGang()
if not gang then
printToAll(CHAT_PREFIX .. "No gang yet: import one, or put one of its models on the appearance spot.",
{ 1, 0.7, 0.2 })
return
end
local n = 0
for _, obj in ipairs(cardModels(gang)) do writeLooks(obj, looks); n = n + 1 end
local name = gang
for _, pre in ipairs({ GANG_TAG, OLD_TAGS[1], OLD_TAGS[2] }) do
if name:sub(1, #pre) == pre then name = name:sub(#pre + 1) end
end
printToAll(string.format("[%s] %s on %d model(s) of %s.", name, done, n, name), colour)
end
function onApplyAll(player, value, id)
wholeGang(edit, "This appearance is now", { 0.3, 1, 0.4 })
end
function onResetAll(player, value, id)
wholeGang(nil, "Appearance reset to the default", { 1, 0.7, 0.2 })
end
local CURRENT = {}
local function notCard(obj, script)
if obj == self then return true end
for _, tag in ipairs({ IMPORTER_TAG, CONTROLLER_TAG }) do
local ok, has = pcall(function() return obj.hasTag(tag) end)
if ok and has then return true end
end
for _, mark in ipairs({ "CARD_SCRIPT", "THIN_SCRIPT", "function MUNDA_CARD" }) do
if script:find(mark, 1, true) then return true end
end
return false
end
local function holdsFighter(script)
local _, line = splitCard(script)
return line ~= nil and not line:find("^local IMPORTED = nil%s*%-%-@@MUNDA_IMPORT@@")
end
local function bringUpToDate(everything)
local out = {}
local busObjs, busStamps = {}, {}
for _, obj in ipairs(getAllObjects()) do
local tagged = IMPORT_TAG ~= "" and obj.hasTag(IMPORT_TAG)
if tagged or everything then
local guid = obj.getGUID()
local seen, same = CURRENT[guid], false
if seen then
local okV, stamp = pcall(function() return obj.getVar("MUNDA_STAMP") end)
same = okV and stamp ~= nil and stamp == seen
end
if not same then
CURRENT[guid] = nil
local ok, script = pcall(function() return obj.getLuaScript() end)
script = ok and tostring(script or "") or ""
if script:find("@@MUNDA_IMPORT@@", 1, true) and not notCard(obj, script)
and (tagged or holdsFighter(script)) then
if not cardIsCurrent(script) then
local busStamp = __nqs_mundane_bus.stampOf(obj)
if upgradeCard(obj, script) then
busStamps[#busObjs + 1] = busStamp
busObjs[#busObjs + 1] = obj
out[#out + 1] = guid
end
elseif script:find("MUNDA_STAMP", 1, true) then
local okV, stamp = pcall(function() return obj.getVar("MUNDA_STAMP") end)
if okV and stamp ~= nil then CURRENT[guid] = stamp end
end
end
end
end
end
__nqs_mundane_bus.refreshed(busObjs, busStamps)
return out
end
function upgradeCards() return bringUpToDate() end
function onConvertCards(player, value, id)
if not engineHost() then
printToAll(IMPORT_PREFIX .. "No Mundane Controller on the table: put it out first -- the fighters' cards run in it.",
{ 1, 0.5, 0.1 })
return
end
local n = #bringUpToDate(true)
printToAll(IMPORT_PREFIX .. (n > 0
and string.format("%d fighter card(s) converted: they reload now and run in the Mundane Controller.", n)
or "No old fighter cards on the table: every fighter already runs in the Mundane Controller."),
{ 0.3, 1, 0.4 })
end
THIN_SCRIPT = [=[
MUNDA_THIN = 1
local IMPORTED = nil --@@MUNDA_IMPORT@@
local CONTROLLER_TAG = "Mundane Controller"
MUNDA_TOKEN = table.concat({ os.time(), os.clock(), math.random(1, 999999999) }, "-")
local STATE = ""
local function engine()
for _, o in ipairs(getObjectsWithTag(CONTROLLER_TAG)) do
local ok, is = pcall(function() return o.getVar("MUNDA_ENGINE") end)
if ok and is then return o end
end
return nil
end
local function missing()
local name = self.getName()
if IMPORTED and IMPORTED.fighter and IMPORTED.fighter.name then name = IMPORTED.fighter.name end
name = tostring(name ~= "" and name or "Fighter"):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
self.UI.setXml(string.format([[<Panel position="0 0 -%d" rotation="0 0 180"><Panel rotation="-60 0 0" width="760" height="150" color="#000000CC"><Text offsetXY="0 30" fontSize="44" fontStyle="Bold" color="#E8C060">%s</Text><Text offsetXY="0 -36" fontSize="32" fontStyle="Bold" color="#FFFFFF">Mundane Controller missing</Text></Panel></Panel>]],
math.floor(self.getBounds().size.y * 100 / math.max(self.getScale().y, 0.01)) + 60, name))
end
function onLoad(saved)
STATE = saved or ""
local e = engine()
local ok, taken = false, false
if e then
ok, taken = pcall(function()
return e.call("mundaHello", { guid = self.getGUID(), state = STATE, imported = IMPORTED, token = MUNDA_TOKEN })
end)
end
if not (ok and taken) then missing() end
end
function onSave()
local e = engine()
if e then
local ok, s = pcall(function() return e.call("mundaSave", self.getGUID()) end)
if ok and type(s) == "string" then STATE = s end
end
return STATE
end
function mundaThin() return { imported = IMPORTED, token = MUNDA_TOKEN } end
-- fork: the game recorder and the card panels read and call the model itself, so
-- what they use is forwarded to the card in the Controller. The stamp's name is
-- split because hasFunction() takes a script that spells it for a full card.
_G["MUNDA_" .. "STAMP"] = MUNDA_TOKEN
GR_SHOWN_STATS = true
MUNDANE_PANEL_CARD = 1
for _, fn in ipairs({ "getShownStats", "getPanelState", "panelAction", "setPanelMode", "panelRegister" }) do
_G[fn] = function(arg)
local e = engine()
return e and e.call("mundaCall", { guid = self.getGUID(), fn = fn, arg = arg }) or nil
end
end
]=]
-- validate: SELF_UPDATE=false is intentional (fork pin)

-- ===========================================================================
-- Everything below this line is updater/updater.lua, pasted unchanged.
-- ===========================================================================

--[[ =========================================================================
  SELF-UPDATE BLOCK for keeping tools hosted via Github up to date.
  Source: https://github.com/Antaresx101/TTS_tools   (MIT)

  When using any of my tools with this functionality, in TabletopSimulator,
  typing "!update" in the chat as the host will automatically update all such
  tools in the session with the newest version (if it isn´t on it already).

  A tool is one file. Where it has an on-screen UI, that layout travels
  inside the script and goes on when the object loads, so an update is one
  download and one write, and cannot leave half a tool behind.

  Nothing happens until you ask. Loading a mod sends no requests and changes no
  scripts, it is triggered manually always.
========================================================================== ]]

-- CONFIG -- running someone else's tool and want it left exactly where it is:
-- Stop Updates permanently: set SELF_UPDATE to false and nothing below ever runs.
-- Adopting the block: set the three TOOL_ values.
-- Forking the repo: change REPO_BASE, the only string here that names a host.
local SELF_UPDATE    = false
local REPO_BASE      = "https://raw.githubusercontent.com/feuerfritas/antares-tts-tools/main"
local TOOL_ID        = "mundane-importer"
local TOOL_VERSION   = "4.5.0"                 -- bumped with manifest.json
local TOOL_SIGNATURE = "TTS-SELFUPDATE:mundane-importer"

-- Fixed conventions. MIN_BYTES only has to be large enough to throw out error
-- pages and truncated bodies; any file carrying this block is usually bigger
-- than that. scripts/validate.py enforces it at publish time.
local MIN_BYTES     = 1024
local APPLY_TIMEOUT = 20                       -- seconds to wait for a safe moment
local UI_FRAMES     = 5                        -- frames a layout takes to go live
local SPREAD        = 8                        -- seconds to smear checks across
local CHAT_COMMAND  = "!update"                -- host types it, every copy hears
local LABEL         = "[" .. TOOL_ID .. "] "   -- four tools, four named voices

local function report(msg)   -- host console only; never chat for everyone
  print("[" .. TOOL_ID .. " " .. TOOL_VERSION .. "] " .. msg)
end

local function url(file)     -- ?ts= defeats the ~5 minute raw.github cache
  return REPO_BASE .. "/tools/" .. TOOL_ID .. "/" .. file .. "?ts=" .. os.time()
end

-- Plain X.Y.Z only; a suffix such as "-rc1" is ignored. Each part has to stay
-- under 1000, which holds for every version this repo will ever publish.
local function rank(v)
  local a, b, c = string.match(tostring(v), "^(%d+)%.(%d+)%.(%d+)")
  return (tonumber(a) or 0) * 1000000 + (tonumber(b) or 0) * 1000 + (tonumber(c) or 0)
end

-- Every release newer than this copy, newest first, as the lines that hang
-- under the update message: a copy that sat out three releases sees all
-- three on update, thats why the manifest carries a history. Notes are one string
-- or a list of them; anything else renders as nothing.
local function whatsNew(m)
  local out = ""
  local function add(r)
    if type(r) ~= "table" or rank(r.version) <= rank(TOOL_VERSION) then return end
    local notes = type(r.notes) == "string" and { r.notes } or r.notes
    if type(notes) ~= "table" then return end
    for _, n in ipairs(notes) do out = out .. "\n  - " .. tostring(n) end
  end
  add(m.stable)
  for _, r in ipairs(type(m.history) == "table" and m.history or {}) do add(r) end
  return out
end

-- One message per tool: three dice rollers on a table are three scripts that
-- cannot see each other, so the first to speak leaves what it said here and
-- the rest read it and keep quiet. Two strings named after this tool are all
-- the block does with Global: one for an install, one for whichever answer.
local GLOBAL_KEY = "SELFUPDATE_" .. string.gsub(TOOL_ID, "%W", "_")
local function once(suffix, value, msg)
  local key = GLOBAL_KEY .. suffix
  local ok, said = pcall(function() return Global.getVar(key) end)
  if ok and said == value then return end
  pcall(function() Global.setVar(key, value) end)
  broadcastToAll(msg, {0.6, 0.9, 0.6})
end

-- Writes the new script and reloads only while the object is idle. If it never
-- goes idle we still write, and the new script starts on the next load. The
-- tool's UI rides inside the script, so there is nothing else here to write.
local function apply(code, version, notes)
  local function idle()
    return self.held_by_color == nil and not self.isSmoothMoving()
       and not self.spawning
  end
  local function commit(withReload)
    -- Carry the tool's own saved state across the reload, if it keeps any.
    pcall(function()
      if type(onSave) == "function" then self.script_state = onSave() end
    end)
    self.setLuaScript(code)              -- WRITE: the only script write, on self
    once("", version, LABEL .. "updated to v" .. version .. notes)
    if withReload then
      self.reload()                  -- self is invalid after this line
    else
      report("v" .. version .. " written; it starts on the next load")
    end
  end
  Wait.condition(function() commit(true) end, idle, APPLY_TIMEOUT,
                 function() commit(false) end)
end

-- The loop guard: writing back what is already running would reload forever.
-- One file is the whole tool now, so one comparison covers it.
local function install(code, version, notes)
  if code == self.getLuaScript() then
    return report("already running this code")
  end
  apply(code, version, notes)
end

local function onPayload(req, version, notes)
  if req.is_error or req.response_code ~= 200 then return end   -- silently
  local code = req.text or ""
  -- Three of the four gates: long enough, signed for this tool, and whole.
  -- The loop guard is the fourth. Any failure leaves the object as it is.
  if #code < MIN_BYTES then return report("rejected: shorter than MIN_BYTES") end
  if not string.find(code, TOOL_SIGNATURE, 1, true) then
    return report("rejected: TOOL_SIGNATURE missing")
  end
  -- The block's last function, named in halves so this line cannot match
  -- itself: the payload carries this file too, and a search for the whole
  -- literal would find the search. Finding the real one proves the body
  -- arrived to its last line rather than stopping somewhere in the middle.
  if not string.find(code, "function Updater_" .. "stateVersion", 1, true) then
    return report("rejected: cut short before the end of the block")
  end
  install(code, version, notes)
end

-- Answers: the repository is not there (offline, blocked, moved, private, 404),
-- or nothing needs fetching because this copy is the published one.
-- Once per tool per asking, either way. A manifest that arrives but will not
-- parse goes to the host console instead: the repository is alive so it´s on that author.
local function onManifest(req)
  if req.is_error or req.response_code ~= 200 then
    return once("_ANSWER", "offline", LABEL .. "could not reach its repository ("
                .. tostring(req.error or req.response_code) .. ")")
  end
  local ok, m = pcall(JSON.decode, req.text)
  if not ok or type(m) ~= "table" or type(m.stable) ~= "table" then
    return report("manifest unreadable")
  end
  local version = tostring(m.stable.version)
  if rank(version) <= rank(TOOL_VERSION) then            -- nothing to fetch
    return once("_ANSWER", "current", LABEL .. "up to date at v" .. TOOL_VERSION)
  end
  local notes = whatsNew(m)
  WebRequest.get(url("tool.lua"), function(r) onPayload(r, version, notes) end)
end

-- Seconds to hold this object's request for: over 0, under SPREAD, the same
-- number every session for any one object. Folded by hand because this Lua
-- rejects tonumber(guid, 36), and math.random belongs to the tool above.
local function stagger()
  local guid, n = tostring(self.getGUID() or ""), 0
  for i = 1, #guid do n = (n * 31 + string.byte(guid, i)) % 100003 end
  return (n % (SPREAD * 100 - 1) + 1) / 100
end

-- One check, now. The chat command calls this, and so can the tool above:
-- from its own code, or from Global with obj.call("Updater_check"). The tool
-- needs no call of its own for the command below to work.
function Updater_check()
  if not SELF_UPDATE then return end
  -- A fresh ask, a fresh answer: every copy clears the flag in this frame,
  -- long before the first reply can come back.
  pcall(function() Global.setVar(GLOBAL_KEY .. "_ANSWER", "") end)
  Wait.time(function() WebRequest.get(url("manifest.json"), onManifest) end,
            stagger())
end

-- The tool's UI, spliced in above this block as TOOL_XML by scripts/validate.py
-- and applied here rather than kept on the object. One file, one write: an
-- update cannot land half a tool, because there are no halves. The tool's own
-- onLoad runs first, so whatever it registers - the custom assets a layout
-- names by image="", for one - is in place before the layout that wants them.
-- A tool with no UI declares no TOOL_XML and this does nothing at all.
local toolLoad = onLoad
function onLoad(saved)
  if type(toolLoad) == "function" then toolLoad(saved) end
  if not TOOL_XML then return end
  self.UI.setXml(TOOL_XML)                        -- WRITE: the only UI write
  -- setXml is queued, and the elements it creates are not addressable in this
  -- frame or the next: setValue and setAttribute on them do nothing, and say
  -- nothing. A tool that fills its layout in at load does that from onUIReady
  -- and never has to guess a delay of its own - this is the only place that
  -- number lives, so getting it wrong is one edit rather than one per tool.
  if type(onUIReady) == "function" then Wait.frames(onUIReady, UI_FRAMES) end
end

-- Chat reaches object scripts, not just the Global one, so every copy on the
-- table hears the host's command for itself and checks itself: no object ever
-- speaks to another, and nothing has to be added to the Global script. The
-- only thing read out of chat is whether the line is exactly CHAT_COMMAND from
-- someone with admin. Whatever onChat the tool above defined is captured here
-- and still called with everything, so this cannot eat a tool's own commands.
local toolChat = onChat
function onChat(message, player)
  if SELF_UPDATE and message == CHAT_COMMAND and player and player.admin then
    Updater_check()
  end
  if type(toolChat) == "function" then return toolChat(message, player) end
end

-- Optional migration hook. Returns the version that wrote the saved state and
-- the version running now; do any migrating in the tool above, not here.
function Updater_stateVersion(saved)
  local ok, t = pcall(JSON.decode, saved or "")
  local v = (ok and type(t) == "table") and t.version or nil
  return v, TOOL_VERSION
end
