-- TTS-SELFUPDATE:mundane-controller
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
function MUNDA_CARD(_ENV)
if __nqs_mundane_bus == nil then
__nqs_mundane_bus = { __seq = 0, stamp_guid = true }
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
local CFG = {
position = "0 0 -260",
scale = "0.15 0.15 0.15",
headGap = 0.25,
nameArrows = { down = "▼", up = "▲" },
liftStep = 0.1,
liftMax = 5,
billboard = true,
unseatedCopy = false,
standAngle = -60,
faceOffset = 180,
faceSmooth = 0.05,
faceIdle = 0.1,
faceEvery = 0.04,
faceStep = 1,
placeEvery = 3,
yaw = 0,
seatDelay = 0.5,
joinDelay = 3,
seatStagger = 0.5,
buildStagger = 0.25,
seatRecheck = 30,
watchSettle = 0.3,
watchEase = 0.6,
watchStep = 5,
snapSettle = 0.15,
snapStep = 3,
watchHint = 5,
holders = true,
holdEvery = 0.0625,
holdStep = 1,
flyoutLayers = true,
layerBehind = 0.01,
backBehind = 0.02,
frontLayer = true,
frontBefore = 0.01,
lighterXml = true,
ownArt = true,
timingLog = false,
textDetail = 1,
startVisible = true,
visibility = "",
rankSymbols = { leader = "♛", champion = "♚", ganger = "♞", prospect = "♟", brute = "♜" },
rankScale = 0.75,
groupMark = "🗲",
wyrdMark = "⏳",
knockMark = "↔",
seqRule = "-----",
seqStale = 120,
targetName = "[%s]",
targetMulti = "[%d Targets]",
targetIcon = 0.9,
targetGap = 0.3,
targetPoll = 0.25,
targetFill = 1.0,
blastCount = "[%d Targets selected]",
blastOne = "[1 Target selected]",
blastHit = "Blast: Select Targets",
blastScatter = 'Scatter Distance: %d"',
blastMisfire = "MISFIRE!",
smokeShow = 4.5,
twinAsk = "Twin-Linked: Re-roll?",
cloakAsk = "Did the target move?",
jumpAsk = "Activate Jump Booster?",
chemsAsk = "Use Combat Chems?",
glysAsk = "Use Glys Injector?",
dodgerAsk = "Use Bullet Dodger?",
lordAsk = "Use Bullet Lord?",
oneShotAsk = "Use One Shot?",
guardAsk = "Transfer to Bodyguard?",
loyalAsk = "Ignore Loyal Protector?",
stimmMovedAsk = 'Moved %s" away?',
explodeHit = "Exploding: Select Targets",
jumpDownAsk = "Jumping down?",
voidAsk = "Target has Void Soul",
disruptAsk = "Disrupt Power?",
disruptWait = "Awaiting Disruption",
disruptSkip = "Skip",
enrageGap = 3,
coverYes = "✔",
statOrder ={ "M", "I", "T", "Sv", "BS", "WS", "S", "A" },
statOrderHover = { "M", "I", "T", "Sv", "Ld", "Wil", "Int", "Cl" },
artRetry = 1.5,
popupLinger = 0.5,
tabLinger = 1,
diceShow = 4.5,
unstableShow = 1.5,
diceLeave = 1,
diceWait = 45,
diceJoin = 1,
diceArea = 3,
diceGap = 0.5,
diceKeep = 6,
diceSpin = 14,
dicePush = 1.5,
infoPrefix = "[Info] ",
statusFlash = 0.5,
weaponFlash = 1.5,
statusGlow = 0.9,
activeMark = 1,
diamondDepth = 1.35,
spendShade = 0.55,
baseDefault = 32,
autoEngage = true,
engageSlack = 0.005,
engageLevel = 1,
engageSettle = 3,
importTag = "Mundane Import",
gangTag = "Mundane Gang_",
oldGangTags = { "Mundane Gang - ", "Mundane Controller_" },
teamTag = "Mundane Team_",
wyrdTag = "Mundane Wyrd Power",
petTag = "Mundane Pet",
nerveRays = 3,
nerveSpread = 0.35,
controllerTag = "Mundane Controller",
}
local COL, looks, trimText, applyLooks
do
COL = {
frame = "#14161Af2",
frameTrim = "#B08C40ff",
diamond = "#20242Bff",
ready = "#62F384ff",
readyNext = "#F2D24Bff",
iconText = "#E8C97Aff",
statusInk = "#15171Bff",
hover = "#FFFFFF33",
press = "#FFFFFF55",
clear = "#00000000",
hpFull = "#C0392Bff",
hpEmpty = "#4B515Cff",
hpHover = "#E05A4Bff",
hpOut = "#FF5A1Fff",
hpBack = "#000000ff",
label = "#9AA3AE",
value = "#F2F2F2",
valueMod = "#F0916E",
valueUp = "#6EE07A",
valueBoth = "#F2D24B",
valueUser = "#7FD6FF",
valuePending = "#E9A6FF",
statPlate = "#0C0E12f2",
accent = "#E8C97A",
nameShadow = "#000000FF",
popupBg = "#0C0E12f2",
popupHead = "#8A93A0",
popupText = "#EDEDED",
popupTraits = "#B9A46A",
profileFill = "#171A20ff",
profileEdge = "#6B5B33",
profileOut = "#5A2E96ff",
profileJam = "#8A2020ff",
ammoOut = "#B48CF0",
ammoJam = "#E06B6B",
ammoSpent = "#E06B6B",
ammoCombi = "#F2D24B",
wyrdInk = "#B47AFF",
traitOn = "#4CFF6A",
traitUsed = "#FF4A4A",
chemOff = "#8B1A1A",
itemSpent = "#5C6168",
ammoSpared = "#7CC8FF",
marksman = "#7CC8FF",
weaponBlocked = "#E35049ff",
actionBg = "#262B35ff",
toggleOff = "#1D2027ff",
toggleOn = "#6B5B33ff",
toggleTextOff = "#FFFFFFff",
toggleTextOn = "#FFFFFFff",
ammoFine = "#9AA3AE",
iconPlate = "#2B303Bff",
actMovement = "#4E3F0Cff",
actClose = "#5A1A1Aff",
actShooting = "#1A2C52ff",
actUtility = "#12494Aff",
actWyrd = "#4A2A6Eff",
actCost = "#FFFFFFff",
actDimInk = "#80868Fff",
badge = "#0C0E12e6",
dicePanel = "#000000ff",
skillBack = "#262A31ff",
diceFace = "#1D2027ff",
diceInk = "#E8C97A",
diceFire = "#4A1616ff",
diceFireInk = "#F2EAD8",
diceAmmo = "#FF8C3A",
diceUnstable = "#F2C230ff",
diceUnstableInk = "#1F5BFF",
diceHurt = "#141416ff",
diceInjured = "#F2D24B",
diceSerious = "#FF8C3A",
diceOut = "#FF4040",
diceShock = "#6FC3FF",
diceKnock = "#EDE6D6",
dicePrecise = "#B58CFF",
diceRend = "#3DE3E8",
diceShred = "#FF6EC7",
diceConc = "#4A78D8",
diceBlaze = "#FFD54A",
diceBreach = "#3B5BFF",
diceWasted = "#C9B037",
diceInv = "#8FD8FF",
diceTagInk = "#141210",
}
local LOOKS_SHADES = {
frame = "background", diamond = "background", popupBg = "background",
profileFill = "background", actionBg = "background", toggleOff = "background",
iconPlate = "background", badge = "background", statPlate = "background",
diceFace = "background",
label = "headers", popupHead = "headers", ammoFine = "headers", actDimInk = "headers",
value = "text", popupText = "text", toggleTextOff = "text", toggleTextOn = "text",
actCost = "text",
accent = "accent", iconText = "accent", popupTraits = "accent", diceInk = "accent",
profileEdge = "edges", toggleOn = "edges", frameTrim = "edges",
}
looks = {}
for k, v in pairs(MODEL.LOOKS_DEFAULT) do looks[k] = v end
function trimText(s)
s = tostring(s or ""):gsub("^%s+", "")
return (s:gsub("%s+$", ""))
end
do
local COL_BASE = {}
for k, v in pairs(COL) do COL_BASE[k] = v end
function applyLooks(t)
for k, v in pairs(MODEL.fullLooks(t)) do looks[k] = v end
local function ch(hex, i) return tonumber(hex:sub(i, i + 1), 16) end
for key, base in pairs(LOOKS_SHADES) do
local from, to, c = MODEL.LOOKS_DEFAULT[base], looks[base], COL_BASE[key]
local out = "#"
for i = 2, 6, 2 do
out = out .. string.format("%02X", math.max(0, math.min(255, ch(c, i) + ch(to, i) - ch(from, i))))
end
COL[key] = out .. c:sub(8, 9)
end
end
end
end
local ASSETS = {
diamond = "https://steamusercontent-a.akamaihd.net/ugc/16547195976271425103/49D2C958CA710AA5E444E2D02E739373CA6CFED6/",
edge_line = "https://steamusercontent-a.akamaihd.net/ugc/13432909356284909624/B129FFCF81BACF983676DFEE7F7E71473280818C/",
diamond_frame = "https://steamusercontent-a.akamaihd.net/ugc/14782607483565015523/5A66DA23DFB6BD38FFD1692D8E5F435717D1134D/",
arrow_action = "https://steamusercontent-a.akamaihd.net/ugc/9860320468638083703/68146CB51CF0B3701D523DDC184852DCBE8EBEDC/",
arrow_condition = "https://steamusercontent-a.akamaihd.net/ugc/9965503659465258190/20A95228F5A8E02456F5F014A499B06C0CBFCA71/",
action_bg = "",
stat_die = "https://steamusercontent-a.akamaihd.net/ugc/12001738551517573707/F2E806437431BEE65DD78832C9C5A286D327A301/",
active_mark = "https://steamusercontent-a.akamaihd.net/ugc/9281115089520461063/F53E226583EE872913D80FBF0C8F7B4628221C57/",
target_mark = "https://steamusercontent-a.akamaihd.net/ugc/17880169358078946793/330D69EC1DDBF1DC38A417466667044005079BEC/",
diamond_turned = "https://steamusercontent-a.akamaihd.net/ugc/14627674008739862540/B906310FA31A4E1E71AE3D87DE09584FDF906AFE/",
diamond_frame_turned = "https://steamusercontent-a.akamaihd.net/ugc/10938171400375040008/49D616FAB434C00AB08C89754927346161B1F7E1/",
diamond_shape = "https://steamusercontent-a.akamaihd.net/ugc/12713810862437548284/6ED796BD4134E73430A9F0FA36CF9119064A1C16/",
edge_line_up = "https://steamusercontent-a.akamaihd.net/ugc/11384520381258212175/FB24DD11DDA86C8851D59DBF6DF763F0CB1D840B/",
arrow_action_left = "https://steamusercontent-a.akamaihd.net/ugc/15107155410953898541/825109DF76F00766AAA76929AE235A25D30C8527/",
arrow_condition_left = "https://steamusercontent-a.akamaihd.net/ugc/14532274883783070315/4E10A1393841D7D1340199DC9271F52BD57E8546/",
active_mark_left = "https://steamusercontent-a.akamaihd.net/ugc/14911076890604837808/164169688DF13945358663DDB4A2EB6126249F8A/",
status_glow = "https://steamusercontent-a.akamaihd.net/ugc/11856102754185019043/36BA8FF309C1B7B07526BA0D1184035FE72C620D/",
hp_segment = "https://steamusercontent-a.akamaihd.net/ugc/11541277657115134292/5B419CCE6C18B70D7A5D406D2000B5EFD8783580/",
status_active = "",
status_suppressed = "",
status_engaged = "",
status_seriously_injured = "",
cond_intoxicated = "https://steamusercontent-a.akamaihd.net/ugc/12427786278172164376/AA173745B2A38A177D61660DBFAB78228C24D88F/",
cond_radphage = "https://steamusercontent-a.akamaihd.net/ugc/11283545823330145507/00AF00B8C681D41AC21C1645D4D3333C3FF324E6/",
cond_concussion = "https://steamusercontent-a.akamaihd.net/ugc/16460778255637512568/815E86C426D99F2AB9A3A39FBE9F7ED67EEDAD7C/",
cond_shackled = "https://steamusercontent-a.akamaihd.net/ugc/11680554426613227028/7641F82C42A1B8070CF6A1C2303284BD63E885D0/",
cond_webbed = "https://steamusercontent-a.akamaihd.net/ugc/9237916920720992997/255FB43CED5FBECDDD141DA6FBB6A52362F8E38A/",
cond_insanity = "https://steamusercontent-a.akamaihd.net/ugc/14280399364781883923/6F84C7AC372740F5B30A9BFA4F1BFD60823CEA8D/",
cond_blind = "https://steamusercontent-a.akamaihd.net/ugc/12149855709979826673/013CB13F42E3144D863E36F64AB61D890D240B70/",
cond_feared = "https://steamusercontent-a.akamaihd.net/ugc/11151711576388475026/5CF74011F69D348EC17DDE57B18E82F26501266F/",
cond_maintaining_power = "https://steamusercontent-a.akamaihd.net/ugc/13568058608364494798/6E01547915A468E0DF55AE722FF1DECC72111E24/",
cond_special = "https://steamusercontent-a.akamaihd.net/ugc/16116723763441808920/A54859B6D2FA77FE9B9B61FFF8C7F91B8E6B5C28/",
cond_frenzy = "https://steamusercontent-a.akamaihd.net/ugc/18439163337286278787/F21DA356144992D2E4AF78DA6747BC234955AE92/",
cond_fearsome = "https://steamusercontent-a.akamaihd.net/ugc/18299705223356920427/C7B3F095D440FF3D5B1985EADB7DAB3BDA7EE8A1/",
menu_actions = "",
menu_conditions = "",
wpn_gun = "",
wpn_heavy = "",
wpn_sidearm = "",
wpn_melee = "",
wpn_melee_heavy = "",
wpn_grenade = "",
type_wyrd = "",
type_loner = "",
type_medic = "",
type_tech = "",
type_melee = "",
type_ranged = "",
type_beast = "",
dice_half = "https://steamusercontent-a.akamaihd.net/ugc/10983465679628948206/E524B4434A8F8B44E4893AC7E14879EAE1E846B1/",
dice_ammo = "https://steamusercontent-a.akamaihd.net/ugc/11665480591323161820/4F28BC74E0066C560A47499AB8AA53F03DE6EA92/",
dice_injured = "https://steamusercontent-a.akamaihd.net/ugc/17020447175444252033/0056BCF18973FB6173680CDE23D66B3B77A6330A/",
dice_serious = "https://steamusercontent-a.akamaihd.net/ugc/10099668034452400088/BB4C08CA9320F632D2C594299F3E9F7D0D2ED658/",
dice_out = "https://steamusercontent-a.akamaihd.net/ugc/17529322079219295649/569C26E282F3EE462E95EDF52DE2058C62063133/",
}
local RULES = {}
if __nqs_mundane_bus ~= nil then __nqs_mundane_bus.rules = RULES end
RULES.actionTypes = {
movement = "actMovement",
close = "actClose",
shooting = "actShooting",
utility = "actUtility",
wyrd = "actWyrd",
}
RULES.actions = {
{ key = "move", label = "Move", cost = "S", type = "movement", desc = "",
distance = { { "M", 1 } } },
{ key = "dash", label = "Dash", cost = "D", type = "movement", desc = "",
distance = { { "M", 1 }, { "I", 1 } } },
{ key = "engage", label = "Engage", cost = "S", type = "close", desc = "",
distance = { { "D6", 1 } } },
{ key = "charge", label = "Charge", cost = "D", type = "close", desc = "",
distance = { { "M", 1 }, { "D6", 1 } } },
{ key = "coup_de_grace", label = "Coup de Grace", cost = "S", type = "close", desc = "" },
{ key = "interact", label = "Interact", cost = "S", type = "utility", desc = "" },
{ key = "shoot", label = "Shoot", cost = "S", type = "shooting", desc = "" },
{ key = "braced_shot", label = "Braced Shot", cost = "D", type = "shooting", desc = "" },
{ key = "aimed_shot", label = "Aimed Shot", cost = "D", type = "shooting", desc = "" },
{ key = "reload", label = "Reload", cost = "S", type = "shooting", desc = "" },
{ key = "treat_ally", label = "Treat Ally", cost = "S", type = "utility", desc = "" },
{ key = "group_activation", label = "Group Activation", cost = "S", type = "utility", desc = "" },
{ key = "fight", label = "Fight", cost = "D", type = "close", desc = "" },
{ key = "retreat", label = "Retreat", cost = "D", type = "movement", desc = "",
distance = { { "I", 1 } } },
{ key = "crawl", label = "Crawl", cost = "D", type = "movement", desc = "",
distance = { { "S", 1 } } },
{ key = "desperate_escape", label = "Desperate Escape", cost = "D", type = "movement", desc = "",
escape = 3 },
{ key = "tend_wounds", label = "Tend Wounds", cost = "D", type = "utility", desc = "" },
{ key = "recovery_test", label = "Recovery Test", cost = "RT", type = "utility", always = true, desc = "" },
{ key = "maintain_control_f", label = "Maintain Control", cost = "F", type = "wyrd", wyrd = true, desc = "" },
{ key = "maintain_control_s", label = "Maintain Control", cost = "S", type = "wyrd", wyrd = true, desc = "" },
{ key = "concentrate", label = "Concentrate", cost = "S", type = "wyrd", wyrd = true, desc = "" },
}
RULES.statusActions = {
active = {
left = { "move", "dash", "engage", "charge", "coup_de_grace", "interact" },
right = { "shoot", "braced_shot", "aimed_shot", "reload", "treat_ally", "group_activation" },
},
suppressed = {
left = { "move", "engage", "coup_de_grace", "interact" },
right = { "shoot", "reload", "treat_ally", "group_activation" },
},
engaged = {
right = { "fight", "retreat" },
},
seriously_injured = {
right = { "crawl", "desperate_escape", "tend_wounds", "recovery_test" },
},
}
RULES.conditions = {
{ key = "intoxicated", label = "Intoxicated", short = "ITX", desc = "" },
{ key = "radphage", label = "Radphage", short = "RAD", desc = "",
mods = { T = -1 } },
{ key = "concussion", label = "Concussion", short = "CON", desc = "", stacks = true,
mods = { I = -1 } },
{ key = "shackled", label = "Shackled", short = "SHK", desc = "" },
{ key = "webbed", label = "Webbed", short = "WEB", desc = "" },
{ key = "insanity", label = "Insanity", short = "INS", desc = "" },
{ key = "blind", label = "Blind", short = "BLD", desc = "",
set = { WS = 6 }, hitOnly = { melee = 6 } },
{ key = "feared", label = "Feared", short = "FEA", desc = "",
set = { WS = 6 } },
{ key = "maintaining_power", label = "Maintaining Power", short = "PWR", desc = "" },
{ key = "special", label = "Special", short = "SPC", desc = "" },
{ key = "frenzy", label = "Frenzy", short = "FRZ", desc = "", auto = true,
mods = { A = 1 } },
{ key = "fearsome", label = "Fearsome", short = "FSM", desc = "", auto = true },
}
RULES.skills = {
{ name = "Counter-Attack", desc = "", counterAttack = true },
{ name = "Inspiring", desc = "", costs = { group_activation = "F" } },
{ name = "Juggernaut", desc = "", juggernaut = true },
{ name = "Fast Reload", desc = "", fastReload = true },
{ name = "Iron Will", desc = "", ironWill = 1 },
{ name = "Medicate", desc = "", action = "S", type = "utility", label = "Heal Ally", heal = 1,
statuses = { "active", "suppressed" } },
{ name = "Munitioneer", desc = "", action = "S", type = "utility",
label = "Distribute Ammo", distribute = 6, statuses = { "active", "suppressed" } },
{ name = "Catfall", desc = "", catfall = true },
{ name = "Dodge", desc = "", dodge = 6 },
{ name = "Spring Up", desc = "", springUp = true },
{ name = "Sprint", desc = "", action = "D", type = "movement", statuses = { "active" },
distance = { { "M", 1 }, { "I", 2 } } },
{ name = "Bull Charge", desc = "", bullCharge = true },
{ name = "Bulging Biceps", desc = "", biceps = true },
{ name = "Berserker", desc = "", condition = "frenzy" },
{ name = "Combat Master", desc = "", master = true },
{ name = "Headbutt", desc = "", weapon = { name = "Headbutt", profiles = {
{ SR = "E", LR = "-", S = "S+1", AP = "-", L = "1", traits = "Additional Attack (1), Melee" } } } },
{ name = "Heavy Blows", desc = "", meleeS = { heavy = 1 } },
{ name = "Rain Of Blows", desc = "", rainOfBlows = true },
{ name = "Two-Weapon Fighter", desc = "", secondary = 2 },
{ name = "Fearsome", desc = "", condition = "fearsome" },
{ name = "Iron Jaw", desc = "", ironJaw = 2 },
{ name = "Nerves Of Steel", desc = "", steel = true },
{ name = "Unstoppable", desc = "", unstoppable = true },
{ name = "Backstab", desc = "", backstab = true },
{ name = "Cut-Throat", desc = "", cutThroat = true },
{ name = "Lie Low", desc = "", lieLow = true },
{ name = "Fast Shot", desc = "", shoots = 2 },
{ name = "Gunfighter", desc = "", gunfighter = true },
{ name = "Hip-Shooting", desc = "", hipShooting = true },
{ name = "Marksman", desc = "", marksman = 1 },
{ name = "Sharpshooter", desc = "", aimed = 2 },
{ name = "Precision Shot", desc = "", precise = true },
{ name = "Acrobatic", desc = "" },
{ name = "Deadly Blows", desc = "", deadlyBlows = true },
{ name = "Let's Dance", desc = "", aka = { "Let´s Dance", "Lets Dance" }, letsDance = true },
{ name = "Lightning Reflexes", desc = "", meleeInv = 5, costs = { retreat = "F" } },
{ name = "Perfect Strike", desc = "", perfectStrike = 2 },
{ name = "Somersault", desc = "", action = "D", type = "movement", statuses = { "active" },
lines = { 'Move -> visible Point in 6"' } },
{ name = "Fists Of Steel", desc = "" },
{ name = "Ground Pound", desc = "", action = "D", type = "close", label = "Shockwave",
statuses = { "active" }, shockwave = { range = 6, need = 6 } },
{ name = "Immovable Object", desc = "", action = "D", type = "utility", label = "Stand Firm",
boost = { Sv = -2 }, standFirm = true },
{ name = "Tireless Worker", desc = "" },
{ name = "Unleash The Beast", desc = "", action = "D", type = "close", label = "Flex",
statuses = { "engaged" }, flex = { range = 1, stat = "S" } },
{ name = "Unstoppable Force", desc = "", chargeKnock = 4 },
{ name = "Bring It On!", desc = "", aka = { "Bring It On" } },
{ name = "Demolitionist", desc = "" },
{ name = "Shotgun Savant", desc = "", shotgun = { name = "shotgun", trait = "Reliable", coverLess = 1 } },
{ name = "Strong Arm", desc = "", grenadeRange = 3 },
{ name = "Sucker Punch", desc = "", sucker = true, weapon = { name = "Sucker Punch", profiles = {
{ SR = "E", LR = "-", S = "S", AP = "-", L = "1", traits = "Melee" } } } },
{ name = "Bodyguard", desc = "", bodyguard = { range = 2, ranks = { "leader", "champion" } } },
{ name = "Beast Trainer", desc = "", beastTrainer = { A = 1 } },
{ name = "Bigman", desc = "", aka = { "Big Man" }, legendary = true, coverLess = 1 },
{ name = "Bullet Dodger", desc = "", legendary = true, oneUse = true,
bulletDodger = { actions = { "move", "dash", "crawl", "retreat" } } },
{ name = "Bullet Lord", desc = "", legendary = true, oneUse = true, bulletLord = 3 },
{ name = "Chancer", desc = "", legendary = true },
{ name = "Iron Hard", desc = "", legendary = true, ironHard = { bottle = -2 } },
{ name = "Iron Stare", desc = "", legendary = true, oneUse = true, ironStare = "Cl" },
{ name = "Knockout", desc = "", aka = { "Knock Out", "Knock-Out" }, legendary = true, knockout = 2 },
{ name = "One Shot", desc = "", aka = { "One-Shot" }, legendary = true, oneUse = true, oneShot = 6 },
{ name = "Slippery Scummer", desc = "", legendary = true, firstFree = "retreat", escapeCold = true },
{ name = "Too Pretty For Primus", desc = "", legendary = true },
{ name = "True Grit", desc = "", legendary = true, oneUse = true, trueGrit = true },
{ name = "Force Blast", desc = "", action = "F/C", type = "wyrd",
weapon = { name = "Force Blast", profiles = {
{ SR = '8"', LR = '12"', S = "2", AP = "-1", L = "1", traits = "Knockback (3+)" } } } },
{ name = "Flaming Weapon", desc = "", action = "F/C", type = "wyrd", flaming = "Blaze (5+)" },
{ name = "Freeze Time", desc = "", action = "D", type = "wyrd",
area = { range = 12, side = "all", oneAction = true } },
{ name = "Weapon Jinx", desc = "", action = "S", type = "wyrd" },
{ name = "Terrify", desc = "", action = "D", type = "wyrd",
target = { range = 18, suppress = true, test = "Cl", ifReady = true, fail = "unready" } },
{ name = "Quickening", desc = "", action = "S/C", type = "wyrd",
maintained = { M = 3, I = 2 }, overLimit = true },
{ name = "Hypnosis", desc = "", action = "S", type = "wyrd" },
{ name = "Unbreakable Will", desc = "", action = "F/C", type = "wyrd",
aura = { range = 9, side = "friends", lend = { "Wil", "Cl" } } },
{ name = "Zealot", desc = "", action = "S/C", type = "wyrd" },
{ name = "Mind Control", desc = "", action = "S", type = "wyrd" },
{ name = "Assail", desc = "", action = "S", type = "wyrd",
target = { roll = "BS", suppress = true } },
{ name = "Force Wave", desc = "", action = "S", type = "wyrd" },
{ name = "Catalyst", desc = "", action = "F/C", type = "wyrd" },
{ name = "Hypnotic Gaze", desc = "", action = "D", type = "wyrd",
target = { range = 9, needReady = true, test = "agility", fail = "unready" } },
{ name = "The Horror", desc = "", action = "S", type = "wyrd",
target = { range = 12, test = "nerve" } },
{ name = "Leech Essence", desc = "", action = "S", type = "wyrd",
target = { range = 12, hit = { S = 3, AP = -1, L = 1 } } },
{ name = "Paroxysm", desc = "", action = "S/C", type = "wyrd",
target = { range = 9, base = { BS = 6, WS = 6 } } },
{ name = "Aura Of Despair", desc = "", action = "F/C", type = "wyrd",
aura = { side = "enemies", mods = { Cl = -1 } } },
{ name = "Hallucinations", desc = "", action = "S", type = "wyrd",
target = { range = 12, test = "Wil", fail = "insanity" } },
{ name = "Crush", desc = "", action = "F", type = "wyrd" },
{ name = "Force Field", desc = "", action = "S/C", type = "wyrd" },
{ name = "Terrible Truths", desc = "", action = "S", type = "wyrd",
target = { range = 6, test = "Wil", fail = "insanity" } },
{ name = "Psychotic Lure", desc = "", action = "S", type = "wyrd" },
{ name = "Deceitful Thoughts", desc = "", action = "D", type = "wyrd",
target = { range = 6, test = "Wil" } },
{ name = "Cacophony Of Silence", desc = "", action = "S/C", type = "wyrd", rerollHits = true },
{ name = "A Perfect Void", desc = "", action = "F/C", type = "wyrd", void = 10 },
{ name = "Eternal Slumber", desc = "", action = "S", type = "wyrd",
target = { range = 3, needStatus = "seriously_injured", out = true } },
{ name = "Scouring", desc = "", action = "F/C", type = "wyrd",
weapon = { name = "Scouring", profiles = {
{ SR = "T", LR = "-", S = "2", AP = "-", L = "1", traits = "Blaze (5+), Template" } } } },
{ name = "Levitation", desc = "", action = "F/C", type = "wyrd", maintained = { M = 3 } },
{ name = "Warp Strength", desc = "", action = "F/C", type = "wyrd", maintained = { S = 2 }, meleeL = 1 },
{ name = "Warp Shield", desc = "", action = "S", type = "wyrd",
area = { range = 3, side = "friends", self = true, mods = { Sv = -1 } } },
{ name = "Maddening Visions", desc = "", action = "S", type = "wyrd",
visions = { range = 3, condition = "insanity" } },
}
RULES.wargear = {
{ name = "Bio-Booster", desc = "", aka = { "Bio Booster", "Biobooster" },
bioBooster = 1, burns = true },
{ name = "Bomb Delivery Rats", desc = "" },
{ name = "Cult Icon", desc = "", groupReroll = true },
{ name = "Carapace Armour - Heavy", desc = "", aka = { "Heavy Carapace Armour", "Heavy Carapace", "Carapace Armour (Heavy)" },
agility = -1 },
{ name = "Chaos Familiar", desc = "" },
{ name = "Dirt Bike", desc = "" },
{ name = "Drop Rig", desc = "", action = "S", type = "utility", label = "Descend",
lines = { '3" horizontally', '12" vertically' } },
{ name = "Grapnel Launcher", desc = "", action = "D", type = "utility", label = "Grapnel",
lines = { '12" straight', "end on higher level" } },
{ name = "Grav Chute", desc = "", noFall = true },
{ name = "Hazard Suit", desc = "", immune = { "blaze", "radphage" } },
{ name = "Medicae Kit", desc = "", assist = 1 },
{ name = "Mesh Armour", desc = "", aka = { "Mesh Armor" },
mods = { Sv = -1 }, when = "engaged" },
{ name = "Reflec Shroud", desc = "", noAp = { "Las", "Plasma", "Melta" } },
{ name = "Photo-Goggles", desc = "", aka = { "Photo Goggles" }, flashMod = -2 },
{ name = "Refractor Field", desc = "", aka = { "Refractor Shield" }, inv = 5, burns = true },
{ name = "Respirator", desc = "", gasInv = 5 },
{ name = "Stimm-Slug Stash", desc = "", aka = { "Stim-Slug Stash" },
action = "F", type = "utility", label = "Stimm-Slug", once = true,
boost = { M = 2, S = 2, T = 2 }, reaction = { roll = 1, wounds = 1 } },
{ name = "Seven-Pointed Breastplate", desc = "" },
{ name = "Conduit Of Ozostium", desc = "", wyrdPower = "Force Blast" },
{ name = "Gloves Of Ozostium", desc = "", wyrdPower = "Flaming Weapon" },
{ name = "Seven-Pointed Talisman", desc = "", mods = { Cl = 1 },
aura = { range = 6, side = "all", mods = { Cl = 1 } } },
{ name = "Void Soul", desc = "", voidSoul = true },
{ name = "Extra Appendage", desc = "" },
{ name = "Horrific Appearance", desc = "", condition = "fearsome" },
{ name = "Massive Claws", desc = "" },
{ name = "Needle Spines", desc = "", mods = { Sv = -1 }, when = "engaged",
action = "S", type = "utility", label = "Fire Spines", once = true, spends = true,
statuses = { "active", "suppressed" },
burst = { range = 3, profile = { S = "-", AP = "-", L = "1", traits = "Toxin (3+)" } } },
{ name = "Tentacles", desc = "", agilityReroll = "all" },
{ name = "Toxic Blood", desc = "",
toxicBlood = { range = 1, profile = { S = "-", AP = "-", L = "1", traits = "Toxin (3+)" } } },
{ name = "Wing Membranes", desc = "", jumpDown = true },
{ name = "Exo Suit", desc = "", aka = { "Exo-Suit" }, immune = { "blaze", "radphage" } },
{ name = "Book Of The Redemption", desc = "" },
{ name = "Pyromantic Mantle", desc = "", activeMelee = "Blaze (5+)" },
{ name = "Psychomancer's Harness", desc = "", aka = { "Psychomancers Harness" } },
{ name = "Jump Booster", desc = "", aka = { "Jump-Booster" },
booster = { mods = { M = 3 }, flying = true, charge = { hit = 1, S = 1 }, unstable = true } },
{ name = "Augurspex", desc = "" },
{ name = "Refraction Cloak", desc = "", refraction = { moved = -1, still = -2 } },
{ name = "Servo-Medicae", desc = "", aka = { "Servo Medicae", "Servo-Medicate", "Servo Medicate" },
action = "F", type = "utility", label = "Auto-Medicate", check = "Int", heal = 1,
statuses = { "active" }, healOn = { "active", "suppressed" } },
{ name = "Vox Array", desc = "", costs = { group_activation = "F" } },
{ name = "Magnacles", desc = "", action = "D", type = "close", label = "Restrain",
statuses = { "engaged" }, restrain = { test = "agility", fail = "webbed", freeBy = "S" } },
{ name = "Orrus Hunting Rig", desc = "", tierInv = { 6, 5, 4 } },
{ name = "Sovereign Hunting Rig", desc = "", tierInv = { 6, 5 } },
{ name = "Yeld Hunting Rig", desc = "", tierCover = { tier = 2, bonus = 1 } },
{ name = "Corpse Grinder Cult Icon", desc = "", action = "S", type = "utility", label = "Enrage",
statuses = { "active" },
enrage = { range = 6, dice = 3, stat = "M", needReady = true, needStatus = "active" } },
{ name = "Blood Rush", desc = "", action = "S", type = "utility", label = "Stimm: Blood Rush",
once = true, statuses = { "active" }, asAction = "interact", stimm = { wounds = 1 } },
{ name = "Grace", desc = "", action = "S", type = "utility", label = "Stimm: Grace",
once = true, statuses = { "active" }, asAction = "interact",
stimm = { mods = { I = 1 }, agility = 1,
moved = { inches = 3, profile = { S = "2", AP = "-2", L = "1", traits = "" } } } },
{ name = "Hyper", desc = "", action = "S", type = "utility", label = "Stimm: Hyper",
once = true, statuses = { "active" }, asAction = "interact",
stimm = { mods = { M = 2 }, charge = { M = 1 }, hit = -1 } },
{ name = "Auto-Chem", desc = "", aka = { "Auto Chem", "Autochem" }, stimmCost = "F" },
{ name = "Multi-Harness", desc = "", aka = { "Multi Harness" }, lightTrait = "Reliable" },
{ name = "Adaptive Biology", desc = "", testReroll = { "S", "T" }, toxinWound = true },
{ name = "Adaptive Mind", desc = "" },
{ name = "Data-Slug Overlay", desc = "", aka = { "Data Slug Overlay" },
firstCheck = { stat = "Int", condition = "insanity" } },
{ name = "Iron Flesh", desc = "" },
{ name = "Overdeveloped Musculature", desc = "" },
{ name = "Over-Engineered", desc = "", aka = { "Over Engineered" } },
{ name = "Redundant Organs", desc = "" },
{ name = "Scar Tissue", desc = "", scarTissue = 1 },
{ name = "Stimm Implant", desc = "", aka = { "Stim Implant" },
action = "F", type = "utility", label = "Stimm Implant", activated = true,
boost = { S = 2 }, round = true, reaction = { from = 4, wounds = 1 } },
{ name = "Survivor", desc = "", survivor = true },
{ name = "Chem Slugger", desc = "", aka = { "Chem-Slugger" },
action = "S", type = "utility", label = "Chem Slug", statuses = { "active" }, chemSlug = { roll = 3 } },
{ name = "Medi Skull", desc = "", aka = { "Medi-Skull", "Mediskull" }, toggle = true,
costs = { treat_ally = "F", medicate = "F" }, injured = { "medicate" } },
{ name = "Bottle Of Wild Snake", desc = "", aka = { "Bottle of Wildsnake", "Wild Snake" },
action = "S", type = "utility", label = "Interact: Wild Snake", once = true,
statuses = { "active", "suppressed" }, asAction = "interact",
stimm = { mods = { Cl = 1, Wil = -1 }, chem = false } },
{ name = "Guard Mastiff", desc = "" },
{ name = "Mechanic Kit", desc = "", aka = { "Mechanic's Kit", "Mechanics Kit" }, vehicleAssist = 1 },
{ name = "Glys Injector", desc = "", aka = { "Glys-Injector" },
glys = { stat = "M", bad = 1, profile = { S = "4", AP = "-", L = "1", traits = "" } } },
{ name = "Gun Harness", desc = "" },
{ name = "Smoke Launcher", desc = "", aka = { "Smoke Launchers" },
action = "S", type = "utility", label = "Launch Smoke", once = true, statuses = { "active", "suppressed" } },
{ name = "Wheel Scythes", desc = "", aka = { "Wheel Scythe" }, chargeMods = { A = 1 } },
}
RULES.abilities = {
{ name = "Frenzied", desc = "", condition = "frenzy" },
{ name = "Fear Inducing", desc = "", condition = "fearsome" },
{ name = "Precognition", desc = "", inv = 4, invTag = { tag = "caryatid prime", inv = 3 } },
{ name = "Poison Blood", desc = "", toxinReroll = 1 },
{ name = "Regenerate", desc = "", action = "S", type = "utility", statuses = { "active" },
regen = { roll = 4, heal = 1 } },
{ name = "Lands On Their Feet", desc = "", aka = { "Lands On Its Feet" }, fallLess = 3 },
{ name = "Combat Chems Stash", desc = "", aka = { "Combat Chem Stash" },
chems = { dice = 3, stat = "A", low = 1, set = 1 } },
{ name = "Rule Of Iron", desc = "", bottleReroll = true },
{ name = "Erratic Movement", desc = "", erratic = { stat = "M", base = 3, dice = 3 } },
{ name = "Ambush Predator", desc = "", action = "D", type = "utility", label = "Fade", statuses = { "active" } },
{ name = "Small Target", desc = "", smallTarget = -1 },
{ name = "Ashwing Lure", desc = "", action = "S", type = "utility", label = "Deploy Lure",
statuses = { "active" } },
{ name = "Bodyguard", desc = "", bodyguard = { range = 2, ranks = { "leader", "champion" } } },
{ name = "Sensor Array", desc = "", sensorArray = { stat = "Int", dice = 3, drop = "highest" } },
{ name = "Loyal Protector", desc = "", loyalProtector = true },
{ name = "Tenacious", desc = "", tenacious = true },
{ name = "Omen Of Fortune", desc = "", ownerInv = 4 },
{ name = "Psychic Manifestation", desc = "", castReroll = true },
{ name = "Charmed Companion", desc = "", saveReroll = true },
{ name = "Target Paint", desc = "" },
{ name = "Spare Mount", desc = "" },
}
RULES.accessories = {
{ name = "Focusing Crystal" },
{ name = "Hotshot Las Pack" },
{ name = "Infra-Sight" },
{ name = "Las-Projector", coverShort = -1 },
{ name = "Mono-Sight", aimed = 2 },
{ name = "Suspensors" },
{ name = "Telescopic Sight", coverLong = -1 },
{ name = "Hallucinogen", chem = "gas", injured = { stat = "Wil", condition = "insanity" } },
{ name = "Lifting", chem = "gas" },
{ name = "Pyrophoric", chem = "gas", trait = "Blaze (5+)" },
{ name = "Exploding", chem = "poison", explode = { S = "-", AP = "-", L = "1", traits = "Gas, Toxin" } },
{ name = "Irradiating", chem = "poison", trait = "Rad-Phage" },
{ name = "Paralysing", chem = "poison", aka = { "Paralyzing" }, wounded = { stat = "T", condition = "webbed" } },
}
RULES.statRolls = {
I = { dice = 1, under = true },
T = { dice = 1, under = true },
S = { dice = 1, under = true },
Ld = { dice = 2, under = true },
Wil = { dice = 2, under = true },
Int = { dice = 2, under = true },
Cl = { dice = 2, under = true },
BS = { dice = 1, under = false },
WS = { dice = 1, under = false },
Sv = { dice = 1, under = false },
}
RULES.limits = {
M = { 1, 12 },
WS = { 2, 6 }, BS = { 2, 6 }, Sv = { 3, 6 },
S = { 1, 10 }, T = { 1, 10 }, I = { 1, 10 }, A = { 1, 10 },
Ld = { 4, 10 }, Cl = { 4, 10 }, Wil = { 4, 10 }, Int = { 4, 10 },
default = { 1, 10 },
}
RULES.traits = {
melee = "melee",
smoke = "smoke",
unstable = "unstable",
unwieldy = "unwieldy",
light = "light",
rapidFire = "rapid fire%s*%(%s*%d%+?%s*%)",
paired = "paired",
additional = "additional attacks?",
backstab = "backstab",
combi = "combi",
limited = "limited",
singleShot = "single shot",
shield = "shield",
parry = "parry",
reliable = "reliable",
ammo = "ammo",
scarce = "scarce",
heavy = "heavy",
assault = "assault",
independent = "independent",
toxin = "toxin",
shock = "shock",
knockback = "knockback",
blast = "blast[^,]*",
cursed = "cursed",
flash = "flash",
graviton = "graviton pulse",
lance = "lance",
driveBy = "drive[%s%-]?by",
lanceBomb = "lance%-bomb",
template = "template",
drag = "drag",
twinLinked = "twin%-linked",
blaze = "blaze",
damage = "damage",
rending = "rending",
breaching = "breaching",
shred = "shred",
concussive = "concussive",
gas = "gas",
web = "web",
radphage = "rad%-?phage",
}
RULES.injuryDice = { "injured", "injured", "serious", "serious", "serious", "out" }
RULES.injury = {
out = { label = "Out of Action", rank = 1, short = "OOA" },
serious = { label = "Serious Injury", rank = 2, short = "S. Inj" },
injured = { label = "Injury", rank = 3, short = "Inj" },
}
RULES.firepower = { { hits = 1, ammo = true }, { hits = 1 }, { hits = 1 }, { hits = 2 }, { hits = 2 }, { hits = 3 } }
RULES.cfg = {
engageRange = 0.2,
recoveryRange = 1,
nerveRanges = { leader = 12, champion = 6 },
nerveOutRange = 3,
nerveOutNone = { "pet" },
nerveOutFoes = false,
groupRange = 3,
leashPanic = { active = "Dash", suppressed = "Move", seriously_injured = "Crawl", engaged = "Retreat" },
independentBS = 4,
preMeasure = false,
baseOutlines = false,
agility = 4,
escherGang = { type = "House Escher", agility = "ones",
unless = { "Chaos Corrupted", "Genestealer Corrupted", "Genestealer Infected",
"Malstrain Corrupted" },
variants = { { type = "Wyld Hunt", agility = "all" },
{ type = "Chymist Cult", toxinShred = 6 } } },
coupGang = { type = "Genestealer Cults", mod = 1 },
corrupted = { "Chaos Corrupted", "Genestealer Corrupted", "Genestealer Infected", "Malstrain Corrupted" },
noGangRule = { "hanger-on" },
delaqueGang = { type = "House Delaque", range = 3, friends = 2, mods = { Ld = 1, Wil = 1 } },
goliathGang = { type = "House Goliath", charge = { S = 1 } },
wreckingCrew = { type = "House Orlock: Wrecking Crew", blastInv = 5 },
palaniteGang = { type = "Palanite Enforcers", costs = { group_activation = "F" }, status = "active" },
outcastGang = { type = "Outcasts", range = 6, nerve = true, fearsome = true },
readyMarks = { spyrer = 2, ["caryatid prime"] = 2 },
extraArm = { rule = "Extra Arm", cost = "S" },
fixedMove = { "mounted" },
mountedHeavy = { "mounted" },
bicepsMove = { "I" },
fallSave = 3,
fallLevels = { 3, 6 },
disruptRange = 18,
disruptMod = -2,
concentrateMod = 1,
maintainMod = 3,
powersLastNext = false,
shockNatural = false,
knockConcStack = true,
knockback = 1,
rapidOneHit = false,
unstableAll = true,
saveFails = 2,
weaponInv = { { name = "Mirror Shield", tierInv = { false, 6, 6, 5 } } },
coverShort = 1,
coverLong = 2,
coverTemplate = 1,
dicePause = 3,
performanceMode = false,
performanceFor = {},
qualityFor = {},
handWeapon = { light = true, name = "Hand Weapon", profiles = {
{ SR = "E", LR = "-", S = "S", AP = "-", L = "1", traits = "Melee" } } },
}
RULES.PARTS = {
actionTypes = "map", actions = "key", statusActions = "map", conditions = "key",
skills = "name", wargear = "name", statRolls = "map", limits = "map",
traits = "map", injury = "map", injuryDice = "list", firepower = "list",
cfg = "values", accessories = "name", abilities = "name",
}
function RULES.copy(v)
if type(v) ~= "table" then return v end
local t = {}
for k, x in pairs(v) do t[k] = RULES.copy(x) end
return t
end
function RULES.same(a, b)
if type(a) ~= "table" or type(b) ~= "table" then return a == b end
for k, v in pairs(a) do if not RULES.same(v, b[k]) then return false end end
for k in pairs(b) do if a[k] == nil then return false end end
return true
end
function RULES.isList(t) return t[1] ~= nil or next(t) == nil end
function RULES.lay(into, over)
for k, v in pairs(over) do
if v == false then into[k] = nil else into[k] = RULES.copy(v) end
end
return into
end
function RULES.id(kind, e)
if type(e) ~= "table" then return nil end
if kind == "name" then return e.name ~= nil and tostring(e.name):lower() or nil end
return e.key
end
function RULES.merge(over)
local out = RULES.copy(RULES.DEFAULT)
if type(over) ~= "table" then return out end
for part, kind in pairs(RULES.PARTS) do
local o, t = over[part], out[part]
if type(o) ~= "table" then
elseif kind == "list" then
out[part] = RULES.copy(o)
elseif kind == "map" or kind == "values" then
for k, v in pairs(o) do
if kind == "values" and t[k] == nil then
elseif v == false and kind == "map" then
t[k] = nil
elseif type(v) == "table" and type(t[k]) == "table" and not RULES.isList(v)
and not RULES.isList(t[k]) then
RULES.lay(t[k], v)
else
t[k] = RULES.copy(v)
end
end
else
for _, e in ipairs(o) do
local id = RULES.id(kind, e)
local at = nil
for i, x in ipairs(id ~= nil and t or {}) do
if RULES.id(kind, x) == id then at = i break end
end
if id == nil then
elseif e.disabled then
if at then table.remove(t, at) end
else
local entry = RULES.lay((at and not e.replace) and t[at] or {}, e)
entry.replace, entry.disabled = nil, nil
t[at or #t + 1] = entry
end
end
end
end
return out
end
RULES.followers = {}
function RULES.follow(fn)
RULES.followers[#RULES.followers + 1] = fn
fn()
end
function RULES.use(over)
local merged, changed = RULES.merge(over), false
for part in pairs(RULES.PARTS) do
local live = RULES[part]
if not RULES.same(live, merged[part]) then
for k in pairs(live) do live[k] = nil end
for k, v in pairs(merged[part]) do live[k] = v end
changed = true
end
end
if changed then
for _, fn in ipairs(RULES.followers) do fn() end
end
return changed
end
RULES.DEFAULT = {}
for part in pairs(RULES.PARTS) do RULES.DEFAULT[part] = RULES.copy(RULES[part]) end
local STATUSES = {
{ key = "active", label = "Active", short = "ACT", color = "#5CD65C" },
{ key = "suppressed", label = "Suppressed", short = "SUP", color = "#7CC8FF" },
{ key = "engaged", label = "Engaged", short = "ENG", color = "#FFB366" },
{ key = "seriously_injured", label = "Seriously Injured", short = "S.I.", color = "#FF4040" },
}
local ACTION_TYPES = {}
RULES.follow(function()
for k in pairs(ACTION_TYPES) do ACTION_TYPES[k] = nil end
for k, v in pairs(RULES.actionTypes) do ACTION_TYPES[k] = COL[v] or v end
end)
local ACTIONS, STATUS_ACTIONS = RULES.actions, RULES.statusActions
RULES.follow(function() for k, v in pairs(RULES.cfg) do CFG[k] = v end end)
local ACTIVATION = {
INJURY_DICE = RULES.injuryDice,
INJURY = RULES.injury,
FIREPOWER = RULES.firepower,
MAX_DICE = 6,
MAX_SHOWN = 10,
FALL_MAX = 24,
}
local CONDITIONS, SKILLS, WARGEAR = RULES.conditions, RULES.skills, RULES.wargear
local SKILL = {}
local PROFILE_COLS = {
{ key = "Hit", fit = "+0" },
{ key = "Wnd", fit = "+0" },
{ key = "SR", fit = '24"' },
{ key = "LR", fit = '48"' },
{ key = "S", fit = "S+2" },
{ key = "AP", fit = "-2" },
{ key = "L", fit = "10" },
{ key = "D", fit = "D3" },
{ key = "Am", fit = "6+" },
}
local STAT_ROLLS = RULES.statRolls
local STAT = {
LIMITS = RULES.limits,
NAMES = {
M = "Movement", WS = "Weapon Skill", BS = "Ballistic Skill", S = "Strength", T = "Toughness",
W = "Wounds", I = "Initiative", A = "Attacks", Ld = "Leadership", Cl = "Cool",
Wil = "Willpower", Int = "Intelligence", Sv = "Save", Inv = "Invulnerable Save",
},
}
local PROFILE_MODES = {
{ key = "attack", short = "ATK" },
{ key = "rapid_fire", short = "RF" },
}
local LAY = {
cardW = 1240, cardH = 340,
boundsW = 3000, boundsH = 2000,
frameW = 1240, frameX = 0, frameY = 0, frameTall = 4,
glowPad = 61,
activeGap = 44, activeReach = 0.82, activeLine = 22,
activeEcho = 34, activeEchoLine = 0.55,
frameArt = 1.25,
statusD = 150,
sideD = 120,
readySplit = 6,
sideX = 370,
iconPad = 0.62,
dieIcon = 0.78,
labelFill = 0.72,
colW = 650,
statGap = 1,
statSignScale = 0.6,
statY = 10, statRowH = 75,
statIconPad = 0.8,
condPad = 4, condGap = 0, condFont = 18, condCountFont = 48, condScale = 1.5,
skillPad = 4, skillScale = 0.85, skillRows = 3, skillLeading = 1.1, skillEven = false,
skillSpace = 1.1, skillMark = 0.24,
skillInfoFont = 26, skillInfoPad = 12,
midTitleFont = 52, midBtnFont = 44, midBtnH = 64, midGap = 16,
midDiamond = 66, midReviveW = 240,
midStatFont = 44,
coverFill = 0.92,
diceD = 136, diceSpace = 12, dicePip = 0.22, diceEdge = 6, diceWaitFont = 44,
diceSumFont = 62, diceSumGap = 20, dicePad = 10,
diceAmmoSize = 1.25, diceAmmoPad = 0.035,
diceTagH = 26, diceTagGap = 4, diceTagSplit = 3, diceTagClear = 3, diceTagPad = 2, diceTagStretch = 1.5,
diceHalf = 0.45,
hpY = 125,
hpH = 81,
hpGap = 0.1,
hpOutW = 7, hpOutFont = 50, hpOutText = "Skills disabled",
compactEdge = 6,
nameFont = 96, nameGap = 10, nameShadow = 0.1, nameOutline = 0.035,
nameArrow = 0.6, nameArrowGap = 16,
labelFont = 50, valueFont = 60, diamondFont = 26,
pop = {
scale = 2,
gap = 0,
pad = 6,
colGap = 5,
headH = 26,
headTop = 3,
headGap = 3,
rowH = 34,
boxGap = 6,
border = 2,
aimEdge = 3,
boxPad = 3,
traitFit = 0.96,
traitPad = 1,
btnW = 62,
iconPad = 0.8,
condIconPad = 1.15,
costPad = 0.7,
entryW = 150,
actionW = 170,
entryGap = 3,
tabH = 24, tabFont = 20,
panelRows = 4,
condRows = 5,
specialRows = 6,
titleFont = 28, headFont = 18, valueFont = 22, traitFont = 17, btnFont = 20,
nameLeading = 0.95,
nameFit = 0.96,
},
}
local function halfDiag(side) return side * math.sqrt(2) / 2 end
LAY.sideY = halfDiag(LAY.sideD)
LAY.statusX = LAY.sideX + halfDiag(LAY.statusD)
LAY.statusRestX = LAY.sideX + halfDiag(LAY.sideD)
LAY.weaponX = LAY.sideX + halfDiag(LAY.sideD)
LAY.glowL = -(LAY.statusRestX + halfDiag(LAY.sideD)) - LAY.glowPad
LAY.glowR = LAY.weaponX + halfDiag(LAY.sideD) + LAY.glowPad
LAY.glowH = 2 * (LAY.sideY + halfDiag(LAY.sideD) + LAY.glowPad)
LAY.activeTip = LAY.weaponX + halfDiag(LAY.sideD) + LAY.activeGap
LAY.activeArm = LAY.activeReach * (LAY.sideY + halfDiag(LAY.sideD))
LAY.activePad = 16
LAY.activeArtL = LAY.activeTip - LAY.activeArm - LAY.activeLine - LAY.activePad
LAY.activeArtR = LAY.activeTip + LAY.activeEcho + LAY.activeLine + LAY.activePad
LAY.activeArtH = 2 * (LAY.activeArm + LAY.activeLine + LAY.activePad)
LAY.skillY = -(LAY.sideY + halfDiag(LAY.sideD) / 2)
LAY.skillBand = halfDiag(LAY.sideD) - 2 * LAY.skillPad
LAY.condD = (halfDiag(LAY.sideD) - 2 * LAY.condPad) * LAY.condScale
LAY.condY = -(LAY.sideY + halfDiag(LAY.sideD) + LAY.condPad + LAY.condD / 2)
LAY.weaponSpots = {
{ x = LAY.weaponX, y = 0 },
{ x = LAY.sideX, y = LAY.sideY },
{ x = LAY.sideX, y = -LAY.sideY },
}
function LAY.weaponSpot(i)
local n = #LAY.weaponSpots
if i <= n then return LAY.weaponSpots[i] end
return { x = LAY.weaponX, y = -2 * halfDiag(LAY.sideD) * (i - n) }
end
LAY.hpW = 2 * LAY.sideX
LAY.nameW = 2 * LAY.sideX
LAY.blockW = 2 * LAY.sideX
LAY.blockH = 2 * (LAY.sideY + halfDiag(LAY.sideD))
LAY.compactDrop = -LAY.blockH / 2 - (LAY.hpY - LAY.hpH / 2 - LAY.compactEdge)
LAY.frameH = LAY.frameW * LAY.frameTall
LAY.popS = {}
for k, v in pairs(LAY.pop) do
local fixed = (k == "scale" or k == "gap" or k == "iconPad" or k == "condIconPad" or k == "costPad" or k == "panelRows"
or k == "specialRows" or k == "condRows"
or k == "nameLeading" or k == "nameFit" or k == "traitFit")
LAY.popS[k] = fixed and v or v * LAY.pop.scale
end
local function defaultFighter()
return {
name = "Unnamed Ganger",
gang = "",
rank = "Ganger",
ftype = "None",
status = "active",
stats = {
M = '4"', WS = "5+", BS = "3+", S = "6", T = "4", W = "3",
I = "5", A = "2", Ld = "7", Cl = "6", Wil = "8", Int = "7",
Sv = "6+",
},
usedActions = {},
actionsLeft = 0,
activation = nil,
startedSI = false,
lostAction = nil,
outOfAction = false,
recovery = nil,
treated = nil,
grouped = nil,
readyMarks = nil,
nextUp = nil,
petRound = nil,
statEdits = {},
wounds = { current = 3, max = 3 },
base = nil,
lift = nil,
conditions = {},
skills = { "Counter-attack", "Inspiring" },
wargear = {},
weapons = {
{
name = "Autogun",
profiles = {
{ SR = '8"', LR = '24"', S = "3", AP = "-", L = "-", D = "1", Am = "4+",
traits = "Rapid Fire (1)" },
},
},
{
name = "Stub Gun",
profiles = {
{ SR = '6"', LR = '12"', S = "3", AP = "-", L = "1", D = "-", Am = "4+",
traits = "Light" },
{ SR = '6"', LR = '12"', S = "3", AP = "-", L = "1",
D = "-", Am = "-", traits = "Light, Cursed, Limited" },
},
},
{
name = "Stilleto",
profiles = {
{ SR = "E", LR = "-", S = "-", AP = "-1", L = "1",
traits = "Melee, Toxin" },
{ SR = "E", LR = "-", S = "-", AP = "-1", L = "1",
traits = "Melee, Toxin" },
{ SR = "E", LR = "-", S = "-", AP = "-1", L = "1",
traits = "Melee, Toxin" },
{ SR = "E", LR = "-", S = "-", AP = "-1", L = "1",
traits = "Melee, Toxin" },
{ SR = "E", LR = "-", S = "-", AP = "-1", L = "1",
traits = "Melee, Toxin" },
},
},
},
}
end
local fighter = defaultFighter()
local IMPORTED = nil
if MUNDA_HOST then IMPORTED = MUNDA_HOST.imported end
local ui = {
visible = CFG.startVisible,
built = false,
viewers = { "all" },
view = {},
rawTexts = {},
}
local function view(key)
local v = ui.view[key]
if not v then
v = { hoverToken = 0, statsHover = false, yaw = CFG.yaw, compact = MPANEL and MPANEL.on or nil }
ui.view[key] = v
end
return v
end
local function weaponAt(i)
local n = #LAY.weaponSpots
if i <= n then return fighter.weapons[i] end
return (fighter.moreWeapons or {})[i - n]
end
local function weaponCount() return #LAY.weaponSpots + #(fighter.moreWeapons or {}) end
local function esc(s)
s = tostring(s == nil and "" or s)
s = s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
s = s:gsub('"', "&quot;"):gsub("'", "&apos;")
return s
end
local function clamp(n, lo, hi)
n = tonumber(n) or 0
if n < lo then return lo end
if n > hi then return hi end
return n
end
local function keyValue(a, b)
if type(a) == "table" and b == nil then return a.key, a.value end
return a, b
end
local dynamicAssets = {}
local function hasAsset(name)
if not name or name == "" then return false end
if dynamicAssets[name] and dynamicAssets[name] ~= "" then return true end
return ASSETS[name] ~= nil and ASSETS[name] ~= ""
end
local function imgAttr(name)
if hasAsset(name) then return string.format(' image="%s"', name) end
return ""
end
function ui.turned(d, image, fmt)
fmt = fmt or "%g"
local art = hasAsset(image) and image .. "_turned" or "diamond_shape"
if hasAsset(art) then
local s = d * math.sqrt(2)
return string.format(' width="' .. fmt .. '" height="' .. fmt .. '"', s, s), string.format(' image="%s"', art)
end
return string.format(' width="' .. fmt .. '" height="' .. fmt .. '" rotation="0 0 45"', d, d), imgAttr(image)
end
function ui.resolveIcon(value, autoName)
if type(value) ~= "string" or value == "" then return nil end
if value:match("^https?://") then
dynamicAssets[autoName] = value
return autoName
end
return value
end
function ui.buildAssetList(tag)
local list = {}
tag = tag or ""
for _, source in ipairs({ ASSETS, dynamicAssets }) do
for name, url in pairs(source) do
if type(url) == "string" and url ~= "" then list[#list + 1] = { name = tag .. name, url = url } end
end
end
return list
end
function ui.artTag(key)
if not CFG.ownArt then return "" end
if not ui.guid then
local ok, g = pcall(function() return self.getGUID() end)
ui.guid = ok and type(g) == "string" and g or "card"
end
if ui.surfaces and key then return ui.guid .. "_" .. key .. "_" end
return ui.guid .. "_"
end
local function indexOf(list, key)
for i, e in ipairs(list) do
if e.key == key then return i end
end
end
local function statusDef(key) return STATUSES[indexOf(STATUSES, key) or 1] end
function ui.glowing() return hasAsset("status_glow") and (tonumber(CFG.statusGlow) or 0) > 0 end
function ui.glowColor()
local a = math.floor(clamp(CFG.statusGlow, 0, 1) * 255 + 0.5)
return statusDef(fighter.status).color:sub(1, 7) .. string.format("%02X", a)
end
function ui.activeColor()
local a = math.floor(clamp(tonumber(CFG.activeMark) or 0, 0, 1) * 255 + 0.5)
return statusDef(fighter.status).color:sub(1, 7) .. string.format("%02X", a)
end
function ui.activeShown()
return fighter.activation == "active" and (tonumber(CFG.activeMark) or 0) > 0
end
function ui.activeXml()
local x, n = {}, 0
local function add(fmt, ...)
n = n + 1
x[#x + 1] = string.format(fmt, n, ...)
end
local col = ui.activeColor()
x[#x + 1] = string.format('<Panel id="activeMark" active="%s" width="%d"' ..
' height="%d" color="%s" raycastTarget="false">', tostring(ui.activeShown()), LAY.cardW, LAY.cardH, COL.clear)
for _, side in ipairs({ 1, -1 }) do
if hasAsset("active_mark") then
local left = side == -1 and hasAsset("active_mark_left")
add('<Image id="activeMark_%d" offsetXY="%g 0" width="%g" height="%g"' ..
'%s color="%s" image="%s" raycastTarget="false" />',
side * (LAY.activeArtL + LAY.activeArtR) / 2, LAY.activeArtR - LAY.activeArtL, LAY.activeArtH,
(side == 1 or left) and "" or ' rotation="0 0 180"', col, left and "active_mark_left" or "active_mark")
else
local function chevron(tip, t, ink)
local len = LAY.activeArm * math.sqrt(2) + t / 2
for _, up in ipairs({ 1, -1 }) do
local d = (len / 2 - LAY.activeArm * math.sqrt(2)) / math.sqrt(2)
add('<Panel id="activeMark_%d" offsetXY="%g %g" width="%g"' ..
' height="%g" rotation="0 0 %g" color="%s" raycastTarget="false" />',
side * (tip + d), -up * d, len, t, side * up * -45, ink)
end
end
chevron(LAY.activeTip, LAY.activeLine, col)
if LAY.activeEcho > 0 then
chevron(LAY.activeTip + LAY.activeEcho, LAY.activeLine * LAY.activeEchoLine, col)
end
end
end
x[#x + 1] = "</Panel>"
ui.activeParts = n
return table.concat(x)
end
local function rgbOf(hex)
local h = tostring(hex or ""):match("#?(%x%x%x%x%x%x)") or "E6E6E6"
return { tonumber(h:sub(1, 2), 16) / 255, tonumber(h:sub(3, 4), 16) / 255, tonumber(h:sub(5, 6), 16) / 255 }
end
function ui.gangOf(obj)
local ok, tags = pcall(function() return obj.getTags() end)
local prefixes = { CFG.gangTag }
for _, old in ipairs(CFG.oldGangTags or {}) do prefixes[#prefixes + 1] = old end
local teamPre = tostring(CFG.teamTag or "")
local gang, team = nil, nil
for _, t in ipairs(ok and type(tags) == "table" and tags or {}) do
if type(t) == "string" then
if teamPre ~= "" and t:sub(1, #teamPre) == teamPre and #t > #teamPre then
team = team or t:sub(#teamPre + 1)
elseif not gang then
for _, pre in ipairs(prefixes) do
if t:sub(1, #pre) == pre and #t > #pre then gang = t:sub(#pre + 1) break end
end
end
end
end
return gang, team
end
function ui.prefix()
local role = ACTIVATION.seqRole and ACTIVATION.seqRole()
if role then return "[" .. role .. "] " end
return ui.gangPrefix()
end
function ui.gangPrefix()
local gang = ui.gangOf(self)
if not gang or gang == "" then gang = trimText(fighter and fighter.gang or "") end
return gang ~= "" and ("[" .. gang .. "] ") or CFG.infoPrefix
end
local function chat(msg, rgb)
msg = ui.prefix() .. msg
if printToAll then pcall(printToAll, msg, rgb or { 0.9, 0.9, 0.9 }) else print(msg) end
end
local function flash(obj, rgb)
pcall(function() obj.highlightOn(rgb, CFG.statusFlash) end)
end
function ACTIVATION.actionGlow(key, kind)
local a = ACTIONS[indexOf(ACTIONS, key) or 0]
local c = rgbOf(ACTION_TYPES[kind or (a and a.type) or ""] or "#E6E6E6ff")
local top = math.max(c[1], c[2], c[3])
if top > 0 then for i = 1, 3 do c[i] = c[i] / top end end
return c
end
local function conditionCount(key)
local v = fighter.conditions[key]
local n = v == true and 1 or math.max(0, math.floor(tonumber(v) or 0))
if n == 0 and SKILL.grants then return SKILL.grants(key) end
return n
end
local function conditionLabel(c)
local n = conditionCount(c.key)
if c.stacks and n >= 2 then return string.format("%s x%d", c.label, n) end
return c.label
end
function STAT.range(key)
local r = STAT.LIMITS[key] or STAT.LIMITS.default
return r[1], r[2]
end
function STAT.clamp(key, n)
local lo, hi = STAT.range(key)
return math.max(lo, math.min(hi, n))
end
function STAT.better(key, d)
local roll = STAT_ROLLS[key]
if roll and not roll.under then return d < 0 end
return d > 0
end
function STAT.works(it, off)
if it.toggle and (fighter.switchedOff or {})[it.key] then return false end
if off == nil then off = SKILL.off() end
if it.kind ~= "skill" or not off then return true end
return (it.type == "wyrd" or SKILL.keptInjured(it.key)) and fighter.status ~= "seriously_injured"
and fighter.outOfAction ~= true
end
function ACTIVATION.tier(text)
if text == nil then text = fighter.note end
return math.max(0, math.floor(tonumber(tostring(text or ""):lower():match("tier%s*(%d+)")) or 0))
end
function ACTIVATION.byTier(list, tier)
if type(list) ~= "table" or #list == 0 then return nil end
local v = list[math.min(tier + 1, #list)]
return tonumber(v)
end
function STAT.itemInv(it)
if it.inv ~= nil then
local t = type(it.invTag) == "table" and it.invTag or nil
if t and tonumber(t.inv) and ACTIVATION.tags()[tostring(t.tag or ""):lower()] then return tonumber(t.inv) end
return tonumber(it.inv)
end
if type(it.tierInv) == "table" then return ACTIVATION.byTier(it.tierInv, ACTIVATION.tier()) end
return nil
end
function STAT.weaponInv()
local best, wname, ename = nil, nil, nil
local list = type(CFG.weaponInv) == "table" and CFG.weaponInv or {}
for _, ws in ipairs(#list > 0 and { fighter.weapons or {}, fighter.moreWeapons or {} } or {}) do
for _, w in ipairs(ws) do
local key = SKILL.key((tostring(w.name or ""):gsub("%s*%b()", "")))
for _, e in ipairs(list) do
if type(e) == "table" and SKILL.key(tostring(e.name or "")) == key then
local n = ACTIVATION.byTier(e.tierInv, ACTIVATION.tier(tostring(w.name or "")))
if n and not (best and best <= n) then best, wname, ename = n, tostring(w.name), tostring(e.name) end
end
end
end
end
return best, wname, ename
end
function STAT.inv()
local best, from = nil, nil
local function take(n, it)
if n and not (fighter.burnt or {})[it.key] and not (best and best <= n) then best, from = n, it end
end
for _, field in ipairs({ "inv", "tierInv" }) do
for _, it in ipairs(SKILL.with(field)) do take(STAT.itemInv(it), it) end
end
local n, wname = STAT.weaponInv()
if n then take(n, { name = wname, key = "weapon_" .. SKILL.key((wname:gsub("%s*%b()", ""))), inv = n }) end
local gift = ACTIVATION.petGift("ownerInv")
n = gift and tonumber(gift.value)
if n then take(n, { name = gift.name, key = "pet_inv", inv = n }) end
return best, from
end
function ACTIVATION.coverExtra()
local n, by = 0, nil
for _, it in ipairs(SKILL.with("tierCover")) do
local c = type(it.tierCover) == "table" and it.tierCover or {}
local b = math.floor(tonumber(c.bonus) or 0)
if ACTIVATION.tier() >= math.floor(tonumber(c.tier) or 0) and b > n then n, by = b, it.name end
end
return n, by
end
function STAT.hoverOrder()
if not STAT.inv() then return CFG.statOrderHover end
local out = {}
for i, k in ipairs(CFG.statOrderHover) do out[i] = k == "Sv" and "Inv" or k end
return out
end
function STAT.gives(it, key, ctx)
local g = type(it.glys) == "table" and type(fighter.glys) == "table" and fighter.glys.key == it.key
and (it.glys.stat or "M") == key and math.floor(tonumber(fighter.glys.n) or 0) or 0
if (it.kind == "wargear" or it.kind == "ability" or it.type == "wyrd") and STAT.fixed(key) then return g end
local n = g
if type(it.chargeMods) == "table" and ACTIVATION.charged() then n = n + (tonumber(it.chargeMods[key]) or 0) end
if it.mods and STAT.whenOn(it, ctx) and not SKILL.spent(it) then n = n + (tonumber(it.mods[key]) or 0) end
if it.boost and (fighter.boosted or {})[it.key] then n = n + (tonumber(it.boost[key]) or 0) end
local st = type(it.stimm) == "table" and (fighter.stimms or {})[it.key] ~= nil and it.stimm
if st then
n = n + (tonumber((st.mods or {})[key]) or 0)
if ACTIVATION.charged() then n = n + (tonumber((st.charge or {})[key]) or 0) end
end
local b = type(it.booster) == "table" and fighter.jumping == it.key and it.booster
if b then
n = n + (tonumber((b.mods or {})[key]) or 0)
if key == "S" and ACTIVATION.charged() then n = n + (tonumber((b.charge or {}).S) or 0) end
end
if it.maintained and SKILL.live(it) then n = n + (tonumber(it.maintained[key]) or 0) end
return n
end
function STAT.fixed(key)
if key ~= "M" then return false end
local tags = ACTIVATION.tags()
for _, t in ipairs(type(CFG.fixedMove) == "table" and CFG.fixedMove or {}) do
if tags[tostring(t):lower()] then return true end
end
return false
end
function STAT.whenOn(it, ctx)
if it.when == nil then return true end
if ctx and ctx.attack and it.when == "engaged" then return ctx.attack == "close" end
return it.when == fighter.status
end
function ACTIVATION.charged()
return fighter.activation == "active" and fighter.usedActions.charge == true
end
function STAT.over(key)
local n = 0
if not (type(fighter.wyrd) == "table" and fighter.wyrd.power) then return n end
for _, it in ipairs(SKILL.items()) do
if it.overLimit and STAT.works(it) then n = n + STAT.gives(it, key) end
end
return n
end
function STAT.hexed(key)
local m, base, lend = 0, nil, nil
if STAT.fixed(key) then return m, base, lend end
local group = {}
for _, h in pairs(fighter.hexes or {}) do
local n = tonumber(h.mods and h.mods[key]) or 0
if h.once then
local was = group[h.once]
if not was or math.abs(n) > math.abs(was) then group[h.once] = n end
else
m = m + n
end
local b = tonumber(h.base and h.base[key])
if b then base = b end
local l = tonumber(h.lend and h.lend[key])
if l and not (lend and not STAT.better(key, l - lend)) then lend = l end
end
for _, n in pairs(group) do m = m + n end
return m, base, lend
end
function STAT.hexWyrd(key)
for _, h in pairs(fighter.hexes or {}) do
if not h.gear and ((h.mods and (tonumber(h.mods[key]) or 0) ~= 0) or (h.base and h.base[key])
or (h.lend and h.lend[key])) then
return true
end
end
return false
end
local function statMod(key, ctx)
local m, off = 0, SKILL.off()
for _, c in ipairs(CONDITIONS) do
if c.mods and c.mods[key] then m = m + c.mods[key] * conditionCount(c.key) end
end
for _, it in ipairs(SKILL.items()) do
if STAT.works(it, off) then m = m + STAT.gives(it, key, ctx) end
end
return m + (STAT.hexed(key)) + (ACTIVATION.gangStat(key))
+ (ACTIVATION.petStat(key))
end
local pendingStats = {}
local function statOriginal(key) return tonumber(tostring(fighter.stats[key] or ""):match("%d+")) end
local function statEdited(key) return fighter.statEdits[key] ~= nil end
local function statPending(key) return pendingStats[key] ~= nil end
local function statKept(key)
if statOriginal(key) == nil then return nil end
return tonumber(fighter.statEdits[key]) or statOriginal(key)
end
local function statBase(key)
if statOriginal(key) == nil then return nil end
return pendingStats[key] and pendingStats[key].n or statKept(key)
end
local function statNumber(key, ctx, unset, nohex)
if key == "BS" and ctx and ctx.independent then return ctx.independent end
local base, m = statBase(key), statMod(key, ctx)
local hm, hbase, lend = STAT.hexed(key)
if nohex then m, hbase, lend = m - hm, nil, nil end
if base and hbase then base = hbase end
local over = STAT.over(key)
local function limit(n)
n = STAT.clamp(key, n - over) + over
if lend and STAT.better(key, lend - n) then n = lend end
return n
end
if key == "Sv" and ctx and ctx.save then
if not base then return limit(6 + over) end
return limit(base + m - 1)
end
if not base then return nil end
if key == "I" then
if ctx and ctx.sucker then return 10 end
if ctx and ctx.unwieldy then base = 1 end
if ACTIVATION.charged() then m = m + 2 end
end
local n = base + m
if not unset then
for _, c in ipairs(CONDITIONS) do
if c.set and c.set[key] and conditionCount(c.key) > 0 then n = c.set[key] + over end
end
end
return limit(n)
end
local function statText(key, ctx)
local v = tostring(fighter.stats[key] or "-")
local roll = STAT_ROLLS[key]
if roll and roll.under then v = (v:gsub("%+$", "")) end
local n = statNumber(key, ctx)
if n and not v:find("%d") then return n .. (roll and roll.under and "" or "+") end
if n and n ~= statOriginal(key) then v = (v:gsub("%d+", tostring(n), 1)) end
return v
end
function STAT.effects(key, ctx)
local out = {}
if statNumber(key, ctx) == nil then return out end
if key == "BS" and ctx and ctx.independent then
local plain = statNumber(key)
local up = plain == nil or ctx.independent < plain
out[1] = { kind = "weapon", i = ctx.ranged, up = up, down = not up and ctx.independent ~= plain }
return out
end
local function add(kind, i, d)
if d == 0 then return end
local up = STAT.better(key, d)
out[#out + 1] = { kind = kind, i = i, up = up, down = not up }
end
for i, c in ipairs(CONDITIONS) do
if c.mods and c.mods[key] then add("condition", i, c.mods[key] * conditionCount(c.key)) end
end
local items, sum, off = {}, 0, SKILL.off()
for _, it in ipairs(SKILL.items()) do
local d = STAT.works(it, off) and STAT.gives(it, key, ctx) or 0
if d ~= 0 and it.type == "wyrd" then
add("item", it.bar, d)
out[#out].wyrd = true
elseif d ~= 0 then
items[#items + 1], sum = { bar = it.bar, d = d }, sum + d
end
end
local raw = statBase(key) and statBase(key) + statMod(key, ctx)
local capped = raw ~= nil and sum ~= 0 and STAT.better(key, sum)
and STAT.clamp(key, raw) == STAT.clamp(key, raw - sum)
for _, e in ipairs(items) do
if capped and STAT.better(key, e.d) then out[#out + 1] = { kind = "item", i = e.bar, capped = true }
else add("item", e.bar, e.d) end
end
local hexed = statNumber(key, ctx) - (statNumber(key, ctx, nil, true) or statNumber(key, ctx))
if hexed ~= 0 then
add("hex", nil, hexed)
out[#out].wyrd = STAT.hexWyrd(key)
end
for i, c in ipairs(CONDITIONS) do
if c.set and c.set[key] and conditionCount(c.key) > 0 then
add("condition", i, statNumber(key, ctx) - statNumber(key, ctx, true))
end
end
if key == "I" and ACTIVATION.charged() then add("action", nil, 2) end
add("gang", nil, (ACTIVATION.gangStat(key)))
add("pet", nil, (ACTIVATION.petStat(key)))
if not ctx then return out end
if key == "I" and ctx.sucker then
out[#out + 1] = { kind = "weapon", i = ctx.melee, up = true }
elseif key == "I" and ctx.unwieldy then
out[#out + 1] = { kind = "weapon", i = ctx.melee, down = true }
elseif key == "BS" and ctx.combi then
out[#out + 1] = { kind = "weapon", i = tonumber(ctx.combi), down = true }
elseif key == "Sv" and ctx.save then
local plain = statNumber(key)
local up = not plain or statNumber(key, ctx) < plain
for _, i in ipairs(ctx.saveFrom or { false }) do
out[#out + 1] = { kind = "weapon", i = i or nil, up = up, capped = not up }
end
end
return out
end
function STAT.why(key, ctx, out)
out = out or {}
local function add(s)
if not s or s == "" then return end
for _, v in ipairs(out) do if v == s then return end end
out[#out + 1] = s
end
if statNumber(key, ctx) == nil then return out end
for _, c in ipairs(CONDITIONS) do
if conditionCount(c.key) > 0 and ((c.mods and (tonumber(c.mods[key]) or 0) ~= 0) or (c.set and c.set[key])) then
add(c.label)
end
end
local off = SKILL.off()
for _, it in ipairs(SKILL.items()) do
if STAT.works(it, off) and STAT.gives(it, key, ctx) ~= 0 then add(it.name) end
end
if key == "I" and ACTIVATION.charged() then add("Charge") end
add(select(2, ACTIVATION.gangStat(key)))
add(select(2, ACTIVATION.petStat(key)))
for _, h in pairs(fighter.hexes or {}) do
if (h.mods and (tonumber(h.mods[key]) or 0) ~= 0) or (h.base and h.base[key]) or (h.lend and h.lend[key]) then
add(tostring(h.label or "Wyrd power"))
end
end
if key == "Sv" and ctx and ctx.save then
for _, i in ipairs(ctx.saveFrom or {}) do
local w = weaponAt(i)
add(w and w.name)
end
end
if fighter.statEdits and fighter.statEdits[key] then add(key .. " set by hand") end
return out
end
function STAT.color(up, down, capped, wyrd)
if wyrd then return COL.wyrdInk end
if capped or (up and down) then return COL.valueBoth end
if up then return COL.valueUp end
if down then return COL.valueMod end
end
local function statColor(key, ctx)
if statPending(key) then return COL.valuePending end
local up, down, capped, wyrd = false, false, false, false
for _, e in ipairs(STAT.effects(key, ctx)) do
up, down, capped = up or e.up == true, down or e.down == true, capped or e.capped == true
wyrd = wyrd or e.wyrd == true
end
return STAT.color(up, down, capped, wyrd) or (statEdited(key) and COL.valueUser or COL.value)
end
local function idNum(id, prefix)
local n = tostring(id or ""):match("^" .. prefix .. "_(%d+)$")
return tonumber(n)
end
local function xyAttr(x, y) return string.format("%.1f %.1f", x, y) end
local textEm, textWidth, FIT, fitSize, textSize, textXml, iconXml,
layeredButton, diamond, edgeLineXml, edgeFrameXml, edgedBox
do
local GLYPH_EM = { default = 0.56 }
do
local function glyphs(chars, em) for c in chars:gmatch(".") do GLYPH_EM[c] = em end end
glyphs(" fijlrtI.,:;!|'/", 0.28)
glyphs("-()", 0.35)
glyphs('"', 0.42)
glyphs("ckszvxyJ", 0.50)
glyphs("ABEFKPSTVXYZ", 0.65)
glyphs("CDGHNOQRU", 0.75)
glyphs("mwM", 0.83)
glyphs("W", 0.94)
end
do
local known, count = {}, 0
function textEm(s)
s = tostring(s)
local hit = known[s]
if hit then return hit end
local w = 0
local key = s
s = s:gsub("⚠️", "W"):gsub("⚠", "W")
s = s:gsub("∑", "N")
s = s:gsub("↔", "W")
for _, sym in pairs(CFG.rankSymbols) do s = s:gsub(sym, "W") end
if (CFG.groupMark or "") ~= "" then s = s:gsub(CFG.groupMark, "W") end
if (CFG.wyrdMark or "") ~= "" then s = s:gsub(CFG.wyrdMark, "W") end
if (CFG.coverYes or "") ~= "" then s = s:gsub(CFG.coverYes, "W") end
if (CFG.knockMark or "") ~= "" then s = s:gsub(CFG.knockMark, "W") end
for c in s:gmatch(".") do w = w + (GLYPH_EM[c] or GLYPH_EM.default) end
if count > 4000 then known, count = {}, 0 end
known[key], count = w, count + 1
return w
end
end
function textWidth(s, size, bold)
return textEm(s) * size * (bold and 1.06 or 1)
end
FIT = 0.92
function fitSize(s, w, h, size, bold)
local wide = textWidth(s, size, bold)
if wide > w * FIT then size = size * w * FIT / wide end
return math.min(size, h / 1.2)
end
local TEXT_K = CFG.textDetail or 1
do
local known, count = {}, 0
function textSize(size, w, h)
local key = size .. "|" .. w .. "|" .. h
local hit = known[key]
if hit then return hit end
local fs, sc = nil, nil
if TEXT_K >= 1 then
fs, sc = math.max(1, math.floor(size * 100) / 100), 1
else
fs = math.max(1, math.floor(size * TEXT_K))
sc = size / fs
end
local function g(v) return (string.format("%.4f", v):gsub("0+$", ""):gsub("%.$", "")) end
local t = { fontSize = g(fs), scale = g(sc) .. " " .. g(sc) .. " 1",
width = string.format("%.2f", w / sc), height = string.format("%.2f", h / sc),
scaled = TEXT_K < 1 or math.abs(sc - 1) > 1e-6 }
if count > 4000 then known, count = {}, 0 end
known[key], count = t, count + 1
return t
end
end
function textXml(o)
local t = textSize(o.size, o.w, o.h)
if tostring(o.text or ""):find("[&<>]") and ui.rawTexts then
local raw = ui.rawTexts
if not o.id then raw.n = (raw.n or 0) + 1; o.id = "rawTxt_" .. raw.n end
raw[#raw + 1] = { id = o.id, text = tostring(o.text) }
end
local style = o.style or "Bold"
if CFG.lighterXml then
return string.format(
'<Text%s offsetXY="%s" width="%s" height="%s"%s' ..
' color="%s" fontSize="%s"%s%s>%s</Text>',
o.id and string.format(' id="%s"', o.id) or "", xyAttr(o.x or 0, o.y or 0),
t.width, t.height, t.scaled and string.format(' scale="%s"', t.scale) or "",
o.color, t.fontSize, style ~= "Bold" and string.format(' fontStyle="%s"', style) or "",
o.extra or "", esc(o.text))
end
return string.format(
'<Text%s offsetXY="%s" width="%s" height="%s"%s' ..
' color="%s" fontSize="%s" fontStyle="%s" alignment="MiddleCenter"' ..
' horizontalOverflow="Overflow" verticalOverflow="Overflow"%s>%s</Text>',
o.id and string.format(' id="%s"', o.id) or "", xyAttr(o.x or 0, o.y or 0),
t.width, t.height, t.scaled and string.format(' scale="%s"', t.scale) or "",
o.color, t.fontSize, style, o.extra or "", esc(o.text))
end
function iconXml(o)
local act = o.active ~= nil and string.format(' active="%s"', tostring(o.active)) or ""
if hasAsset(o.icon) then
return string.format(
'<Image%s%s offsetXY="%s" width="%.1f" height="%.1f"' ..
' image="%s" raycastTarget="false" />',
o.id and string.format(' id="%s"', o.id) or "", act, xyAttr(o.x, o.y), o.d, o.d, o.icon)
end
local plate = o.plate and string.format(
'<Image offsetXY="%s" width="%.1f" height="%.1f"' ..
' color="%s" raycastTarget="false" />', xyAttr(o.x, o.y), o.d, o.d, o.plate) or ""
local s = o.labelD or (o.plate and o.d * 0.8 or o.d)
return plate .. textXml{ id = o.id, x = o.x, y = o.y, w = s, h = s, text = o.label,
size = fitSize(o.label, s, s, o.labelSize, true), color = o.labelColor or COL.iconText,
style = "Bold", extra = act }
end
ui.routes = {}
function ui.on(name)
if not MUNDA_HOST then return name end
local route = ui.routes[name]
if not route then
route = MUNDA_HOST.handler(name)
ui.routes[name] = route
end
return route
end
function ui.hitXml(o)
local a = { string.format('<%s id="%s"', o.tint and "Button" or "Panel", o.id) }
if o.x or o.y then a[#a + 1] = string.format(' offsetXY="%g %g"', o.x or 0, o.y or 0) end
a[#a + 1] = string.format(' width="%g" height="%g"', o.w, o.h)
if o.rotation then a[#a + 1] = string.format(' rotation="0 0 %g"', o.rotation) end
if o.tint then
a[#a + 1] = string.format(' colors="%s|%s|%s|%s"', COL.clear, COL.hover, COL.press, COL.clear)
else
a[#a + 1] = string.format(' color="%s"', COL.clear)
end
if o.onClick then a[#a + 1] = string.format(' %s="%s"', o.tint and "onMouseUp" or "onClick", ui.on(o.onClick)) end
if o.onEnter then a[#a + 1] = string.format(' onMouseEnter="%s"', ui.on(o.onEnter)) end
if o.onExit then a[#a + 1] = string.format(' onMouseExit="%s"', ui.on(o.onExit)) end
a[#a + 1] = " />"
return table.concat(a)
end
function layeredButton(o)
local out = {}
local s = o.size
local w, h = o.w or s, o.h or s
local pos = string.format(' offsetXY="%g %g"', o.x, o.y)
local rot = o.rotation and string.format(' rotation="0 0 %g"', o.rotation) or ""
local diamond = o.rotation == 45 and w == h
if o.bgColor or hasAsset(o.bgAsset) then
local col = hasAsset(o.bgAsset) and (o.bgColor or "#FFFFFFff") or o.bgColor
if diamond then
local size, img = ui.turned(w, o.bgAsset)
out[#out + 1] = string.format('<Image%s%s color="%s"%s raycastTarget="false" />', pos, size, col, img)
else
out[#out + 1] = string.format(
'<Image%s width="%g" height="%g"%s color="%s"%s raycastTarget="false" />',
pos, w, h, rot, col, imgAttr(o.bgAsset))
end
end
out[#out + 1] = o.under
if hasAsset(o.frame) then
if diamond and hasAsset(o.frame .. "_turned") then
local size, img = ui.turned(w * LAY.frameArt, o.frame)
out[#out + 1] = string.format('<Image%s%s%s color="%s" raycastTarget="false" />',
pos, size, img, COL.accent)
else
out[#out + 1] = string.format(
'<Image%s width="%g" height="%g"%s image="%s" color="%s" raycastTarget="false" />',
pos, w * LAY.frameArt, h * LAY.frameArt, rot, o.frame, COL.accent)
end
end
if o.icon or o.label then
out[#out + 1] = iconXml{ id = o.iconId, x = o.x, y = o.y, d = math.min(w, h) * (o.iconPad or LAY.iconPad),
icon = o.icon, label = o.label or "", labelSize = o.labelSize, labelD = o.labelD, plate = o.plate,
labelColor = o.labelColor, active = o.iconActive }
end
out[#out + 1] = o.inner
if not o.hitImage then
out[#out + 1] = ui.hitXml{ id = o.id, x = o.x, y = o.y, w = w, h = h, rotation = o.rotation,
onClick = not o.disabled and o.onClick or nil, onEnter = o.onEnter, onExit = o.onExit,
tint = not o.disabled }
return table.concat(out)
end
local extra = ""
if o.onClick then extra = extra .. string.format(' onClick="%s"', ui.on(o.onClick)) end
if o.onEnter then extra = extra .. string.format(' onMouseEnter="%s"', ui.on(o.onEnter)) end
if o.onExit then extra = extra .. string.format(' onMouseExit="%s"', ui.on(o.onExit)) end
local tint = o.disabled and COL.clear or COL.hover
out[#out + 1] = string.format(
'<Button id="%s"%s width="%g" height="%g"%s%s colors="%s|%s|%s|%s"%s%s />',
o.id, pos, w, h, rot, imgAttr(o.hitImage), COL.clear, tint,
o.disabled and COL.clear or COL.press, COL.clear, extra,
o.disabled and ' interactable="false"' or "")
return table.concat(out)
end
function diamond(o)
o.rotation, o.bgAsset = 45, "diamond"
o.bgColor = o.bgColor or ui.gradTint(COL.diamond)
o.labelSize = o.labelSize or LAY.diamondFont
return layeredButton(o)
end
function LAY.diamondLabel(label, side, fill)
local reach = side / math.sqrt(2) * (fill or LAY.labelFill)
return math.floor(2 * reach / (textWidth(label, 1, true) + 0.72))
end
local BOX_FILL = {
profile = "profileFill", profile_out = "profileOut",
profile_jam = "profileJam",
tab_on = "toggleOn", tab_off = "toggleOff",
button = "actionBg",
}
function ui.boxColor(kind) return COL[BOX_FILL[kind]] end
local EDGE_ART = 2
function edgeLineXml(x, y, len, thick, rot, color)
local art = hasAsset("edge_line")
local across = art and thick * EDGE_ART or thick
if rot == 90 and (not art or hasAsset("edge_line_up")) then
return string.format(
'<Image offsetXY="%s" width="%.2f" height="%.1f"%s' ..
' color="%s" raycastTarget="false" />', xyAttr(x, y), across, len,
art and ' image="edge_line_up"' or "", color)
end
return string.format(
'<Image offsetXY="%s" width="%.1f" height="%.2f"%s%s' ..
' color="%s" raycastTarget="false" />', xyAttr(x, y), len, across,
(rot or 0) ~= 0 and string.format(' rotation="0 0 %g"', rot) or "",
art and ' image="edge_line"' or "", color)
end
function edgeFrameXml(x, y, w, h, b, color, rot, skip)
local out = {}
if rot == 45 then
local d = (w / 2 - b / 2) / math.sqrt(2)
out[#out + 1] = edgeLineXml(x - d, y + d, w, b, 45, color)
out[#out + 1] = edgeLineXml(x + d, y + d, w, b, 135, color)
out[#out + 1] = edgeLineXml(x + d, y - d, w, b, 45, color)
out[#out + 1] = edgeLineXml(x - d, y - d, w, b, 135, color)
else
out[#out + 1] = edgeLineXml(x, y + h / 2 - b / 2, w, b, 0, color)
out[#out + 1] = edgeLineXml(x, y - h / 2 + b / 2, w, b, 0, color)
if skip ~= "left" then out[#out + 1] = edgeLineXml(x - w / 2 + b / 2, y, h, b, 90, color) end
if skip ~= "right" then out[#out + 1] = edgeLineXml(x + w / 2 - b / 2, y, h, b, 90, color) end
end
return table.concat(out)
end
function edgedBox(id, x, y, w, h, kind, inner, hover)
local b = LAY.popS.border
local lines = hasAsset("edge_line")
local grad = kind:match("^profile") and imgAttr("hp_segment") or ""
return string.format(
'<Panel id="%sEdge" offsetXY="%s" width="%.1f"' ..
' height="%.1f" color="%s"' .. (hover and ' onMouseEnter="' .. ui.on("onProfileEnter") .. '" onMouseExit="' .. ui.on("onProfileExit") .. '"'
or ' raycastTarget="false"') .. '><Image id="%s"' ..
' width="%.1f" height="%.1f" color="%s"%s' ..
' raycastTarget="false" />%s%s</Panel>',
id, xyAttr(x, y), w, h, lines and COL.clear or COL.profileEdge, id,
w - 2 * b, h - 2 * b, ui.boxColor(kind), grad,
lines and edgeFrameXml(0, 0, w, h, b, COL.profileEdge) or "", inner or "")
end
end
do
function ui.hpMax() return math.max(1, math.floor(tonumber(fighter.wounds.max) or 1)) end
function ui.hpSegment(i, upTo)
local full = i <= clamp(fighter.wounds.current, 0, ui.hpMax())
local tint = full and COL.hpFull or COL.hpEmpty
local hover = full and COL.hpHover or COL.hpFull
local lit = i <= (upTo or 0)
return {
colors = table.concat(lit and { hover, hover, hover, hover } or { tint, hover, hover, tint }, "|"),
image = hasAsset("hp_segment") and "hp_segment" or "",
}
end
function ui.hpOut() return (tonumber(fighter.wounds.current) or 0) <= 0 end
local function hpOutXml()
local t, w, h = LAY.hpOutW, LAY.hpW, LAY.hpH
local parts = {
edgeLineXml(0, (h - t) / 2, w, t, 0, COL.hpOut),
edgeLineXml(0, -(h - t) / 2, w, t, 0, COL.hpOut),
}
local reach = halfDiag(LAY.sideD) - math.abs(LAY.hpY - LAY.sideY)
local textW = math.min(w, 2 * (LAY.sideX - math.max(0, reach)))
local textH = h - 2 * t
parts[#parts + 1] = textXml{ x = 0, y = 0, w = textW, h = textH, text = LAY.hpOutText,
color = COL.hpOut, size = fitSize(LAY.hpOutText, textW, textH, LAY.hpOutFont, true),
extra = ' raycastTarget="false"' }
return string.format(
'<Panel id="hpOut" active="%s" offsetXY="0 %g"' ..
' width="%g" height="%g" color="%s" raycastTarget="false">%s</Panel>',
tostring(ui.hpOut()), LAY.hpY, w, h, COL.clear, table.concat(parts))
end
function ui.hpBarXml()
local segs = {}
for i = 1, ui.hpMax() do
local s = ui.hpSegment(i, 0)
segs[i] = string.format(
'<Button id="hpSeg_%d" flexibleWidth="1" minWidth="8"%s colors="%s"' ..
' onClick="' .. ui.on("onClickHpSegment") .. '" onMouseEnter="' .. ui.on("onHpEnter") .. '" onMouseExit="' .. ui.on("onHpExit") .. '" />',
i, s.image ~= "" and string.format(' image="%s"', s.image) or "", s.colors)
end
return string.format(
'<HorizontalLayout id="hpBar" offsetXY="0 %g"' ..
' width="%g" height="%g" spacing="%g" childForceExpandWidth="true"' ..
' childForceExpandHeight="true">%s</HorizontalLayout>',
LAY.hpY, LAY.hpW, LAY.hpH, LAY.hpH * LAY.hpGap, table.concat(segs)) .. hpOutXml()
end
local function statColumns()
local n = math.max(1, #CFG.statOrder)
local pitch = LAY.colW / n + LAY.statGap
local cols = {}
for i = 1, n do cols[i] = { x = (i - (n + 1) / 2) * pitch, w = pitch } end
return cols
end
local function splitValue(text, x, size)
local num, sign = tostring(text):match("^(.-%d)(%D+)$")
if not num then num, sign = tostring(text), "" end
local signSize = size * LAY.statSignScale
local wn = textWidth(num, size, true)
local ws = sign ~= "" and textWidth(sign, signSize, true) or 0
local left = x - (wn + ws) / 2
local raise = sign:match("^[\"']") and 0.37 * (size - signSize) or 0
return { num = num, numX = left + wn / 2, numW = wn / FIT,
sign = sign, signX = left + wn + ws / 2, signW = math.max(ws, 1) / FIT,
signSize = signSize, signDy = raise }
end
function ui.statCells(hover, ctx)
local keys = hover and STAT.hoverOrder() or CFG.statOrder
local h = LAY.statRowH
local headSize, valSize = LAY.labelFont, LAY.valueFont
local cells = {}
for i, c in ipairs(statColumns()) do
local key = keys[i] or ""
cells[#cells + 1] = { id = "statHead_" .. i, text = key, x = c.x, y = h / 2,
w = c.w, h = h, color = COL.label, size = headSize }
local color = key == "Inv" and COL.value or statColor(key, ctx)
local v = splitValue(key == "Inv" and STAT.inv() .. "+" or statText(keys[i], ctx), c.x, valSize)
cells[#cells + 1] = { id = "statVal_" .. i, text = v.num, x = v.numX, y = -h / 2,
w = v.numW, h = h, color = color, size = valSize }
cells[#cells + 1] = { id = "statSign_" .. i, text = v.sign, x = v.signX,
y = -h / 2 + v.signDy, w = v.signW, h = h, color = color, size = v.signSize }
end
return cells
end
function ui.statTools(v)
local keys = v.statsHover and STAT.hoverOrder() or CFG.statOrder
local tools = {}
for i = 1, #statColumns() do
local stat = keys[i]
local open = v.statCol == i and stat ~= nil and statOriginal(stat) ~= nil
tools[i] = { set = open and statPending(stat) }
end
return tools
end
local function statPlateXml(id, btnId, x, y, w, label, onClick, active)
local h, k = LAY.statRowH, LAY.statIconPad
return string.format(
'<Panel id="%s" active="%s" offsetXY="%s" width="%.1f"' ..
' height="%.1f" color="%s" raycastTarget="false" onMouseEnter="' .. ui.on("onStatPlateEnter") .. '"' ..
' onMouseExit="' .. ui.on("onStatPlateExit") .. '">', id, tostring(active), xyAttr(x, y), w, h, COL.clear) ..
string.format('<Image width="%.1f" height="%.1f" color="%s"' ..
' raycastTarget="false" />', w, h, COL.statPlate) ..
textXml{ w = w * k, h = h * k, text = label, size = fitSize(label, w * k, h * k, LAY.labelFont, true),
color = COL.value, extra = ' raycastTarget="false"' } ..
ui.hitXml{ id = btnId, w = w, h = h, onClick = onClick, tint = true } ..
'</Panel>'
end
function ui.statPlatesXml()
local parts, h = {}, LAY.statRowH
local tools = ui.statTools({ statsHover = false })
for i, c in ipairs(statColumns()) do
parts[#parts + 1] = statPlateXml("statSet_" .. i, "statSetBtn_" .. i, c.x, LAY.statY + h / 2, c.w,
"Set", "onStatSet", tools[i].set)
end
return table.concat(parts)
end
function ui.statBlockXml(ctx)
local parts = {}
for _, c in ipairs(ui.statCells(false, ctx)) do parts[#parts + 1] = textXml(c) end
local h = LAY.statRowH
parts[#parts + 1] = string.format(
'<Image id="statHeadRow" offsetXY="0 %.1f" width="%g"' ..
' height="%.1f" color="%s" onMouseEnter="' .. ui.on("onStatsEnter") .. '" onMouseExit="' .. ui.on("onStatsHeadExit") .. '" />', h / 2, LAY.colW, h, COL.clear)
for i, c in ipairs(statColumns()) do
parts[#parts + 1] = string.format(
'<Panel id="statCol_%d" offsetXY="%s" width="%.1f"' ..
' height="%.1f" color="%s" onMouseEnter="' .. ui.on("onStatColEnter") .. '" onMouseExit="' .. ui.on("onStatColExit") .. '">',
i, xyAttr(c.x, -h / 2), c.w, h, COL.clear) ..
ui.hitXml{ id = "statValBtn_" .. i, w = c.w, h = h, onClick = "onStatClick", tint = true } ..
'</Panel>'
end
return string.format(
'<Panel id="statBlock" offsetXY="0 %g" width="%g"' ..
' height="%g" color="%s" onMouseExit="' .. ui.on("onStatsExit") .. '">%s</Panel>',
LAY.statY, LAY.colW, LAY.statRowH * 2, COL.clear, table.concat(parts))
end
end
function ACTIVATION.geometry(rowH)
local W, H = 2 * LAY.sideX, 2 * LAY.sideY
local titleH, seen = LAY.midTitleFont * 1.25, LAY.midTitleFont * 0.8
local pad = math.max(0, (H - seen - rowH) / 3)
return W, H, H / 2 - pad - seen / 2, titleH, -H / 2 + pad + rowH / 2
end
function ACTIVATION.button(id, x, y, w, label, onClick)
local h, pad = LAY.midBtnH, LAY.popS.boxPad
local inner = textXml{ id = id .. "Txt", w = w - 2 * pad, h = h, text = label, color = COL.value,
size = fitSize(label, w - 2 * pad, h, LAY.midBtnFont, true), extra = ' raycastTarget="false"' } ..
ui.hitXml{ id = id, w = w, h = h, onClick = onClick, tint = true }
return edgedBox(id .. "Box", x, y, w, h, "button", inner)
end
function ACTIVATION.outTitle() return fighter.outCold and "Out Cold" or "Out of Action" end
function ACTIVATION.panelXml()
local d = LAY.midDiamond
local function panel(id, on, title, color, inner, rowH, titleId)
local W, H, titleY, titleH = ACTIVATION.geometry(rowH)
return string.format(
'<Panel id="%s" active="%s" width="%g" height="%g" color="%s"' ..
' raycastTarget="true">', id, tostring(on), W, H, COL.statPlate:sub(1, 7) .. "ff") ..
textXml{ id = titleId, x = 0, y = titleY, w = W * 0.9, h = titleH, text = title, color = color,
size = fitSize(title, W * 0.9, titleH, LAY.midTitleFont, true), extra = ' raycastTarget="false"' } ..
inner .. '</Panel>'
end
local rowY = select(5, ACTIVATION.geometry(LAY.midBtnH))
local out = panel("outPanel", fighter.outOfAction == true, ACTIVATION.outTitle(), statusDef("seriously_injured").color,
ACTIVATION.button("reviveBtn", 0, rowY, LAY.midReviveW, "Revive", "onRevive"), LAY.midBtnH, "outTitle")
rowY = select(5, ACTIVATION.geometry(d * math.sqrt(2)))
local step = d * math.sqrt(2) + LAY.midGap
local rec = fighter.recovery
local function btn(id, i, label, onClick, icon, x, size, ink)
return diamond{ id = id, size = d, x = x or (i - 2) * step, y = rowY, icon = icon, label = label,
labelSize = size or LAY.midBtnFont, labelD = size and d or nil, iconId = id .. "Txt", labelColor = ink,
frame = "diamond_frame", onClick = onClick, iconPad = icon == "stat_die" and LAY.dieIcon or nil }
end
local W, H = ACTIVATION.geometry(d * math.sqrt(2))
local function group(id, on, inner)
return string.format('<Panel id="%s" active="%s" width="%g" height="%g"' ..
' color="%s" raycastTarget="false">', id, tostring(on), W, H, COL.clear) .. inner .. '</Panel>'
end
local dagger = "†"
local row = group("recoveryRow", not ACTIVATION.doomed(),
btn("recoveryVal", 1, tostring(rec and rec.dice or 1), "onRecoveryValue")
.. btn("recoveryRoll", 2, "D", "onRecoveryRoll", "stat_die")
.. btn("recoveryClose", 3, "X", "onRecoveryClose"))
.. group("recoveryDoom", ACTIVATION.doomed(), btn("recoveryOut", 2, nil, "onRecoveryOut")
.. (hasAsset("dice_out") and string.format('<Image id="recoveryOutIcon"' ..
' offsetXY="%s" width="%.1f" height="%.1f" image="dice_out" color="%s" raycastTarget="false" />',
xyAttr(0, rowY), d * 0.8, d * 0.8, statusDef("seriously_injured").color)
or textXml{ id = "recoveryOutTxt", x = 0, y = rowY, w = d, h = d * 1.3, text = dagger,
color = statusDef("seriously_injured").color,
size = fitSize(dagger, d, d * 1.3, LAY.midBtnFont * 1.6, true), extra = ' raycastTarget="false"' }))
local rec = panel("recoveryPanel", ACTIVATION.isOpen(), "Recovery Test", COL.accent, row, d * math.sqrt(2))
local v, s = ACTIVATION.nerveValue(), d * LAY.iconPad
local head, stat = ACTIVATION.nerveTexts()
local asking = ACTIVATION.questioning()
local goW, noW = LAY.midReviveW, d * math.sqrt(2)
local left = -(goW + LAY.midGap + noW) / 2
local coverSize = LAY.diamondLabel("+" .. ACTIVATION.coverMax(), d, LAY.coverFill)
row = group("nerveRow", not asking, btn("nerveVal", 1, nil, "onNerveValue")
.. btn("nerveRoll", 2, "D", "onNerveRoll", "stat_die")
.. group("nerveConfirm", ACTIVATION.nerveAsks(), btn("nerveOk", 2, "OK", "onNerveOk"))
.. btn("nerveClose", 3, "X", "onNerveClose")
.. textXml{ id = "nerveValTxt", x = -step, y = rowY, w = s, h = s, text = v, color = ACTIVATION.nerveInk(),
size = fitSize(v, s, s, LAY.midBtnFont, true), extra = ' raycastTarget="false"' }
.. textXml{ id = "nerveStat", x = stat.x, y = stat.y, w = stat.w, h = stat.h,
text = stat.text, color = COL.value, size = stat.size, extra = ' raycastTarget="false"' })
.. group("nerveQuestion", asking,
group("nerveQGo", not (ACTIVATION.asksPair() or ACTIVATION.asksYes() or ACTIVATION.asksSkip()),
ACTIVATION.button("nerveGo", left + goW / 2, rowY, goW, "Continue", "onNerveGo")
.. btn("nerveNo", 3, "X", "onNerveClose", nil, left + goW + LAY.midGap + noW / 2))
.. group("nerveQPair", ACTIVATION.asksPair(),
btn("nerveCover", 1, ACTIVATION.coverText(), "onNerveCover", nil, nil, coverSize, ACTIVATION.coverInk())
.. btn("nerveYes", 2, CFG.coverYes, "onNerveGo")
.. btn("nerveX", 3, "X", "onNerveClose"))
.. group("nerveQYes", ACTIVATION.asksYes(),
btn("nerveOkYes", 2, CFG.coverYes, "onNerveGo", nil, -step / 2)
.. btn("nerveOkNo", 3, "X", "onNerveClose", nil, step / 2))
.. group("nerveQSkip", ACTIVATION.asksSkip(),
ACTIVATION.button("nerveSkip", 0, rowY, goW, CFG.disruptSkip or "Skip", "onNerveGo")))
return out, rec, panel("nervePanel", ACTIVATION.nerveOpen(), head.text, head.ink, row, d * math.sqrt(2), "nerveTitle")
end
function ACTIVATION.isOpen() return fighter.recovery ~= nil and not fighter.outOfAction end
function ACTIVATION.doomed() return fighter.recovery ~= nil and fighter.recovery.foes ~= nil end
function ACTIVATION.nerveOpen() return ACTIVATION.nerve ~= nil and not fighter.outOfAction end
function ACTIVATION.nerveAsks() return ACTIVATION.nerve ~= nil and ACTIVATION.nerve.test == "height" end
function ACTIVATION.questioning() return ACTIVATION.nerve ~= nil and ACTIVATION.nerve.test == "question" end
function ACTIVATION.asksPair() return ACTIVATION.questioning() and ACTIVATION.nerve.pair == true end
function ACTIVATION.asksYes() return ACTIVATION.questioning() and ACTIVATION.nerve.yes == true end
function ACTIVATION.asksSkip() return ACTIVATION.questioning() and ACTIVATION.nerve.skip == true end
function ACTIVATION.blasting() return ACTIVATION.questioning() and ACTIVATION.nerve.blast ~= nil end
function ACTIVATION.coverInk()
if not ACTIVATION.asksPair() then return COL.iconText end
local n = ACTIVATION.nerve
if n.less then return COL.valueBoth end
local up = n.extra ~= nil and (tonumber(n.value) or 0) > 0
if up and n.coverBy then return COL.valueBoth end
if up then return COL.valueUp end
return n.coverBy and COL.valueMod or COL.iconText
end
function ACTIVATION.coverText()
local n = ACTIVATION.nerve
return string.format("+%d", ACTIVATION.asksPair() and tonumber(n.value) or 0)
end
function ACTIVATION.coverMax()
return math.max(tonumber(CFG.coverShort) or 0, tonumber(CFG.coverLong) or 0, tonumber(CFG.coverTemplate) or 0)
end
function ACTIVATION.nerveValue()
local n = ACTIVATION.nerve
if not (n and n.value) then return "-" end
if n.test == "height" then return n.value .. '"' end
return tostring(n.value)
end
function ACTIVATION.nerveInk()
local n = ACTIVATION.nerve
if n and n.test then return COL.iconText end
if n and n.hand then return COL.valueUser end
if n and n.group then return (n.minus or 0) > 0 and COL.valueMod or COL.iconText end
if n and n.from and n.value and (not n.own or n.value > n.own) then return COL.valueUp end
return COL.iconText
end
function ACTIVATION.nerveTexts()
local n = ACTIVATION.nerve
local title, stat = n and n.title or "Nerve Check", n and n.stat or "Cl"
local d = LAY.midDiamond * math.sqrt(2)
local W, _, _, titleH, rowY = ACTIVATION.geometry(d)
local size = LAY.midStatFont or LAY.midBtnFont
local tip = -(d + LAY.midGap) - d / 2
local edge = -LAY.sideX - math.min(0, rowY - 0.4 * size)
size = fitSize(stat, tip - LAY.midGap - edge, LAY.midDiamond, size, true)
local labelW = textWidth(stat, size, true)
return { text = title, w = W * 0.9, h = titleH, size = fitSize(title, W * 0.9, titleH, LAY.midTitleFont, true),
ink = n and n.titleInk or COL.accent },
{ text = stat, x = tip - LAY.midGap - labelW / 2, y = rowY, w = labelW * 1.2, h = LAY.midDiamond, size = size }
end
ACTIVATION.PIP_SPOTS = { { -1, 1 }, { 1, 1 }, { -1, 0 }, { 0, 0 }, { 1, 0 }, { -1, -1 }, { 1, -1 } }
ACTIVATION.PIPS = { { 4 }, { 2, 6 }, { 2, 4, 6 }, { 1, 2, 6, 7 }, { 1, 2, 4, 6, 7 }, { 1, 2, 3, 5, 6, 7 } }
ACTIVATION.STAND_IN = { injured = "INJ", serious = "S.I.", out = "†" }
function ACTIVATION.face(kind, v, D, hl, spared)
local f = { fill = COL.diceFace, ink = hl or COL.diceInk, pips = {} }
local ammoInk = spared and COL.ammoSpared or COL.diceAmmo
v = clamp(math.floor(tonumber(v) or 1), 1, 6)
local function text(t, ink, x, w, k)
f.num, f.numInk, f.numX, f.numY, f.numW, f.numH = t, ink, x, 0, w, D * 0.84
f.numSize = fitSize(t, w, D * 0.84, D * k, true)
end
if kind == "firepower" then
local fp = ACTIVATION.FIREPOWER[v]
f.fill = COL.diceFire
if fp.ammo then
text(tostring(fp.hits), COL.diceFireInk, -0.19 * D, 0.42 * D, 0.62)
if hasAsset("dice_ammo") then
f.icon, f.iconInk, f.iconX, f.iconD = "dice_ammo", ammoInk, 0.2 * D, 0.84 * D
else
f.mark, f.markInk, f.markX, f.markW = "!", ammoInk, 0.17 * D, 0.42 * D
f.markSize = fitSize("!", 0.42 * D, D * 0.84, D * 0.62, true)
end
else
text(tostring(fp.hits), COL.diceFireInk, 0, 0.84 * D, 0.72)
end
elseif kind == "injury" then
local r = ACTIVATION.INJURY_DICE[v] or "serious"
f.fill = COL.diceHurt
local art = ACTIVATION.injuryArt(r)
if art then
f.icon, f.iconInk, f.iconX, f.iconD = art, ACTIVATION.injuryInk(r), 0, 0.8 * D
else
text(ACTIVATION.STAND_IN[r], ACTIVATION.injuryInk(r), 0, 0.84 * D, 0.62)
end
else
if kind == "unstable" then f.fill, f.ink = COL.diceUnstable, hl or COL.diceUnstableInk end
for _, k in ipairs(ACTIVATION.PIPS[v]) do f.pips[k] = true end
end
return f
end
function ACTIVATION.injuryInk(r)
return r == "out" and COL.diceOut or r == "injured" and COL.diceInjured or COL.diceSerious
end
function ACTIVATION.injuryArt(r)
if hasAsset("dice_" .. r) then return "dice_" .. r end
return nil
end
function ACTIVATION.resultView(k)
local S1, b = LAY.diceSumFont, {}
b.ink, b.d = ACTIVATION.injuryInk(k), math.min(LAY.diceD * 0.8, S1 * 1.6)
local art = ACTIVATION.injuryArt(k)
if art then
b.icon, b.w, b.hh = art, b.d, b.d / 2
else
b.text, b.size = ACTIVATION.STAND_IN[k], S1
b.w, b.hh = textWidth(b.text, S1, true), S1 * 0.45
end
return b
end
function ACTIVATION.sumView(r)
if not r or r.rolling or not (r.sum or r.result) then return nil end
local S1, b = LAY.diceSumFont, {}
if r.result then return ACTIVATION.resultView(r.result) end
b.text, b.ink, b.size = r.sum, r.sumInk or COL.value, S1
b.w, b.hh = textWidth(b.text, b.size, true), b.size * 0.45
return b
end
function ACTIVATION.ammoView(r)
local st = r and not r.rolling and r.ammoState
if not st then return nil end
local S1 = LAY.diceSumFont
local b = { text = st:upper(), ink = COL["ammo" .. st:sub(1, 1):upper() .. st:sub(2)] or COL.diceAmmo, size = S1 }
b.w, b.hh = textWidth(b.text, S1, true), S1 * 0.45
return b
end
function ACTIVATION.ammoState(n, limited)
if (n or 0) < 1 then return nil end
return limited and "spent" or n >= 2 and "jam" or "out"
end
function ACTIVATION.leadView(r)
local text = r and not r.rolling and r.lead
if not text then return nil end
local size = LAY.diceSumFont
return { text = text, ink = r.leadInk or COL.value, size = size, w = textWidth(text, size, true), hh = size * 0.45 }
end
function ACTIVATION.linesView(r)
local list = r and not r.rolling and type(r.lines) == "table" and r.lines or nil
if not list or #list == 0 then return nil end
local n = math.min(2, #list)
local function y(k, sz) return n == 1 and 0 or (k == 1 and 0.6 or -0.6) * sz end
local function fits(sz)
if n * 1.2 * sz > 2 * LAY.sideY then return false end
for k = 1, n do
local half = LAY.sideX - LAY.dicePad - math.abs(y(k, sz)) - sz * 0.45
if textWidth(tostring(list[k]), sz, true) > 2 * half then return false end
end
return true
end
local size = LAY.diceSumFont
while size > 1 and not fits(size) do size = size - 1 end
local out = {}
for k = 1, 2 do
local text = k <= n and tostring(list[k]) or nil
out[k] = { text = text, ink = r.linesInk or COL.value, size = size, y = y(k, size),
w = text and textWidth(text, size, true) or 1 }
end
return out
end
function ACTIVATION.diceView()
local r = ACTIVATION.roll
local W, H = 2 * LAY.sideX, 2 * LAY.sideY
local rolling = r ~= nil and r.rolling == true
local v = { on = r ~= nil, rolling = rolling, W = W, H = H, slots = {}, rowY = 0 }
local faces = (r and not rolling) and r.faces or {}
local n = math.min(#faces, ACTIVATION.MAX_SHOWN)
local pad, gap = LAY.dicePad, LAY.diceSumGap
local tags = (r and not rolling and type(r.tags) == "table") and r.tags or {}
local half = (r and not rolling and type(r.half) == "table") and r.half or {}
local tagged = false
for i = 1, n do tagged = tagged or (type(tags[i]) == "table" and #tags[i] > 0) end
local D0 = tagged and math.min(LAY.diceD, ACTIVATION.tagRoom()) or LAY.diceD
local ex = tagged and math.max(0, ACTIVATION.markSide(D0) + LAY.diceTagGap + LAY.diceTagH - D0 / 2) or 0
local b = ACTIVATION.sumView(r)
local open = LAY.sideX - pad
local lead = ACTIVATION.leadView(r)
local after = r and not rolling and r.inline and b and b.text and b or nil
local l, D, step, w, x0 = nil, nil, nil, nil, nil
if lead or after then
if b and not after then b.x = open - b.hh - b.w / 2 end
local hh = LAY.diceSumFont * 0.45
local L = -open + hh
local R = (b and not after) and (b.x - b.w / 2 - gap) or open - hh
local function width()
local parts, total = 0, 0
for _, x in ipairs({ lead and lead.w or 0, w, after and after.w or 0 }) do
if x > 0 then parts, total = parts + 1, total + x end
end
return total + math.max(0, parts - 1) * gap
end
D, step = D0, D0 + LAY.diceSpace
w = n > 0 and (n * D + (n - 1) * (step - D)) or 0
local k = math.min(1, (R - L) / math.max(1, width()))
if k < 1 then
for _, t in ipairs({ lead or false, after or false }) do
if t then
t.size = math.max(1, math.floor(t.size * k))
t.w, t.hh = textWidth(t.text, t.size, true), t.size * 0.45
end
end
D, step = D0 * k, (D0 + LAY.diceSpace) * k
w = n > 0 and (n * D + (n - 1) * (step - D)) or 0
end
local x = (L + R) / 2 - width() / 2
if lead then lead.x, x = x + lead.w / 2, x + lead.w + gap end
x0 = x
if n > 0 then x = x + w + gap end
if after then after.x = x + after.w / 2 end
l = lead
else
if b then b.x = open - b.hh - b.w / 2 end
l = r and not rolling and r.best and ACTIVATION.resultView(r.best) or ACTIVATION.ammoView(r)
if l then l.x = -(open - l.hh - l.w / 2) end
local lo = l and (l.x + l.w / 2 + gap) or -open + ex
local hi = b and (b.x - b.w / 2 - gap) or open - ex
local k = (l and 0 or 1) + (b and 0 or 1)
local sp = math.max(0, n - 1) * LAY.diceSpace / D0
D = D0
if n > 0 then D = math.max(D0 * 0.3, math.min(D0, (hi - lo) / (n + sp + k * 0.5))) end
if not l then lo = lo + D / 2 end
if not b then hi = hi - D / 2 end
step = D + LAY.diceSpace * D / D0
w = n * D + math.max(0, n - 1) * (step - D)
local mid = lo + w / 2 > hi - w / 2 and (lo + hi) / 2 or clamp(0, lo + w / 2, hi - w / 2)
x0 = mid - w / 2
end
local ai = r and not rolling and r.ammoDie
for i = 1, ACTIVATION.MAX_SHOWN do
local kind = r and (r.kinds and r.kinds[i] or r.kind) or "d6"
local hl = r and (r.hls and r.hls[i] or r.hl)
local on = i <= n
local f = ACTIVATION.face(kind, faces[i] or 1, ACTIVATION.markSide(D), hl, r ~= nil and r.spare == i)
if on and half[i] then ACTIVATION.tint(f, half[i]) end
if on and ai == i then ACTIVATION.cartDie(f, faces[i], D, r.ammoGoal) end
v.slots[i] = { on = on, D = D, x = x0 + (i - 1) * step + D / 2, y = v.rowY, face = f,
tags = ACTIVATION.tagView(on and tags[i] or nil, D) }
end
v.sum = b
if r and r.best then v.best = l else v.ammo = l end
v.lines = ACTIVATION.linesView(r)
return v
end
ACTIVATION.EFFECTS = {
{ key = "shock", label = "SHOCK", short = "SHK", col = "diceShock" },
{ key = "knock", label = "KNOCK", short = "KB", col = "diceKnock" },
{ key = "precise", label = "PRECISE", short = "PRC", col = "dicePrecise" },
{ key = "rend", label = "REND", short = "RND", col = "diceRend" },
{ key = "shred", label = "SHRED", short = "SHR", col = "diceShred" },
{ key = "breach", label = "BREACH", short = "BRC", col = "diceBreach" },
{ key = "conc", label = "CONC", short = "CNC", col = "diceConc" },
{ key = "blaze", label = "BLAZE", short = "BLZ", col = "diceBlaze" },
}
function ACTIVATION.effect(key)
for _, e in ipairs(ACTIVATION.EFFECTS) do
if e.key == key then return e end
end
return nil
end
function ACTIVATION.effects(set)
local out = {}
for _, e in ipairs(ACTIVATION.EFFECTS) do
if set[e.key] then out[#out + 1] = e.key end
end
return #out > 0 and out or nil
end
function ACTIVATION.effectInk(e) return COL[e.col] or e.col end
function ACTIVATION.tagRoom()
local face = 2 * (LAY.sideY - LAY.diceTagClear - LAY.diceTagGap - LAY.diceTagH)
return face * (ACTIVATION.edgeArt() and LAY.frameArt or 1)
end
function ACTIVATION.tagView(list, D)
local W, h, g = ACTIVATION.markSide(D), LAY.diceTagH, LAY.diceTagSplit
local keys = {}
for _, key in ipairs(type(list) == "table" and list or {}) do
if ACTIVATION.effect(key) and #keys < 4 then keys[#keys + 1] = key end
end
local n = #keys
local spots = ({ { 1 }, { 1, 3 }, { 1, 3, 4 }, { 1, 2, 3, 4 } })[n] or {}
local shared = { n == 4, true, n >= 3, true }
local y = W / 2 + LAY.diceTagGap + h / 2
local out = {}
for k = 1, 4 do
out[k] = { on = false, text = "", ink = COL.diceShock, x = 0, y = 0, w = W, h = h, size = h / 2, sy = 1 }
end
for j, k in ipairs(spots) do
local e = ACTIVATION.effect(keys[j])
local w = shared[k] and (W - g) / 2 or W
local x = shared[k] and (k % 2 == 1 and -1 or 1) * (w + g) / 2 or 0
local text = shared[k] and e.short or e.label
local room, cap = h - 2 * LAY.diceTagPad, ACTIVATION.CART.cap
local size = fitSize(text, w - 2 * LAY.diceTagPad, math.huge, room / cap, true)
out[k] = { on = true, text = text, ink = ACTIVATION.effectInk(e), x = x, y = k <= 2 and y or -y, w = w, h = h,
size = size, sy = math.max(1, math.min(LAY.diceTagStretch, room / (cap * size))) }
end
return out
end
function ACTIVATION.tagText(g)
local t = textSize(g.size, g.w, g.h)
local sc = t.scaled and g.size / tonumber(t.fontSize) or 1
local sy = g.sy or 1
local function f(v) return (string.format("%.4f", v):gsub("0+$", ""):gsub("%.$", "")) end
return { fontSize = t.fontSize, scale = f(sc) .. " " .. f(sc * sy) .. " 1", width = t.width,
height = string.format("%.2f", g.h / (sc * sy)),
stretched = math.abs(sc - 1) > 1e-6 or math.abs(sy - 1) > 1e-6 }
end
function ACTIVATION.mix(a, b, k)
local function ch(hex, i) return tonumber(hex:sub(i, i + 1), 16) end
local out = "#"
for i = 2, 6, 2 do out = out .. string.format("%02X", math.floor(ch(a, i) + (ch(b, i) - ch(a, i)) * k + 0.5)) end
return out .. (#a >= 9 and a:sub(8, 9) or "ff")
end
function ACTIVATION.tint(f, key)
local e = ACTIVATION.effect(key)
if not e then return end
local col = ACTIVATION.effectInk(e)
if hasAsset("dice_half") then f.half = col:sub(1, 7) .. string.format("%02X", math.floor(LAY.diceHalf * 255 + 0.5))
else f.fill = ACTIVATION.mix(f.fill, col, 0.3) end
end
ACTIVATION.CART = { tall = 0.88, caseY = 0.64, caseW = 0.32, caseH = 0.40, cap = 0.72,
goalY = 0.29, goalW = 0.25, goalH = 0.15 }
function ACTIVATION.cartDie(f, v, D, goal)
local t = tostring(clamp(math.floor(tonumber(v) or 1), 1, 6))
local side = ACTIVATION.markSide(D)
f.pips = {}
f.num, f.numInk, f.numX, f.numY, f.numW, f.numH = t, f.ink, 0, 0, side * 0.84, side * 0.84
f.numSize = fitSize(t, side * 0.84, side * 0.84, side * 0.62, true)
if not hasAsset("dice_ammo") then return end
local A, C = ACTIVATION.cartSize(D), ACTIVATION.CART
f.cart = A
f.cartInk = f.ink == COL.valueMod and COL.diceAmmo or f.ink
local w, h = (C.caseW - 2 * LAY.diceAmmoPad) * A, (C.caseH - 2 * LAY.diceAmmoPad) * A
local size = fitSize(t, w, math.huge, h / C.cap, true)
f.numY, f.numW, f.numH = (0.5 - C.caseY) * A, C.caseW * A, size * 1.3
f.numSize, f.numInk = math.floor(size), COL.diceTagInk
if goal then
local gs = math.floor(fitSize(goal, C.goalW * A, math.huge, C.goalH * A / C.cap, true))
f.goal = { text = goal, size = gs, y = (0.5 - C.goalY) * A, w = C.goalW * A + gs, h = gs * 1.3 }
end
end
function ACTIVATION.cartTexts(f)
local g = f.cart ~= nil and f.goal or nil
return {
{ id = "dieGoal", on = g ~= nil, text = g and g.text or "", ink = COL.diceTagInk, x = 0,
y = g and g.y or 0, w = g and g.w or 1, h = g and g.h or 1, size = g and g.size or LAY.diceTagH },
}
end
function ACTIVATION.cartSize(D)
return math.min(D * LAY.diceAmmoSize, 2 * (LAY.sideY - LAY.diceTagClear) / ACTIVATION.CART.tall)
end
function ACTIVATION.edgeArt() return hasAsset("diamond_frame") end
function ACTIVATION.faceSide(D) return ACTIVATION.edgeArt() and D / LAY.frameArt or D - 2 * LAY.diceEdge end
function ACTIVATION.markSide(D) return ACTIVATION.edgeArt() and D / LAY.frameArt or D end
function ACTIVATION.faceArt() return hasAsset("diamond") and "diamond" or nil end
function ACTIVATION.pipAt(k, D)
local spot = ACTIVATION.PIP_SPOTS[k]
return spot[1] * 0.27 * D, spot[2] * 0.27 * D, D * LAY.dicePip / math.sqrt(2)
end
function ACTIVATION.diceXml()
local v, e = ACTIVATION.diceView(), LAY.diceEdge
local function img(id, on, x, y, w, color, rot, image)
local size, art = nil, image and string.format(' image="%s"', image) or ""
if rot then size, art = ui.turned(w, image, "%.1f")
else size = string.format(' width="%.1f" height="%.1f"', w, w) end
return string.format('<Image id="%s"%s offsetXY="%s"%s' ..
' color="%s"%s raycastTarget="false" />', id, on == nil and "" or string.format(' active="%s"', tostring(on)),
xyAttr(x, y), size, color, art)
end
local out = {
string.format('<Panel id="dicePanel" active="%s" width="%g" height="%g" color="%s"' ..
' raycastTarget="true" onMouseEnter="' .. ui.on("onDiceEnter") .. '" onMouseExit="' .. ui.on("onDiceExit") .. '">', tostring(v.on), v.W, v.H,
COL.dicePanel),
textXml{ id = "diceWait", x = 0, y = 0, w = v.W * 0.75, h = LAY.diceWaitFont * 1.25, text = "Rolling Dice...",
color = COL.accent, size = fitSize("Rolling Dice...", v.W * 0.75, LAY.diceWaitFont * 1.25,
LAY.diceWaitFont, true), extra = string.format(' active="%s" raycastTarget="false"', tostring(v.rolling)) },
}
for i, s in ipairs(v.slots) do
local f, D = s.face, s.D
out[#out + 1] = string.format('<Panel id="dieSlot_%d" active="%s" offsetXY="%s"' ..
' width="%.1f" height="%.1f" color="%s" raycastTarget="false">', i, tostring(s.on), xyAttr(s.x, s.y), D, D, COL.clear)
local plain = f.cart == nil
local half = hasAsset("dice_half") and img("dieHalf_" .. i, f.half ~= nil, 0, 0, ACTIVATION.faceSide(D),
f.half or COL.clear, nil, "dice_half") or ""
if ACTIVATION.edgeArt() then
out[#out + 1] = img("dieFace_" .. i, plain, 0, 0, ACTIVATION.faceSide(D), ui.gradTint(f.fill), nil,
ACTIVATION.faceArt())
.. half .. img("dieEdge_" .. i, plain, 0, 0, D, f.ink, nil, "diamond_frame")
else
out[#out + 1] = img("dieEdge_" .. i, plain, 0, 0, D, f.ink)
.. img("dieFace_" .. i, plain, 0, 0, D - 2 * e, ui.gradTint(f.fill), nil, ACTIVATION.faceArt())
.. half
end
if hasAsset("dice_ammo") then
out[#out + 1] = img("dieAmmo_" .. i, not plain, 0, 0, f.cart or ACTIVATION.cartSize(D), f.cartInk or f.ink, nil,
"dice_ammo")
for _, part in ipairs(ACTIVATION.cartTexts(f)) do
out[#out + 1] = textXml{ id = part.id .. "_" .. i, x = part.x, y = part.y, w = part.w, h = part.h,
text = part.text, color = part.ink, size = part.size,
extra = string.format(' active="%s" raycastTarget="false"', tostring(part.on)) }
end
end
for k = 1, #ACTIVATION.PIP_SPOTS do
local px, py, pw = ACTIVATION.pipAt(k, ACTIVATION.markSide(D))
out[#out + 1] = img("diePip_" .. i .. "_" .. k, f.pips[k] == true, px, py, pw, f.ink, true)
end
out[#out + 1] = textXml{ id = "dieNum_" .. i, x = f.numX or 0, y = f.numY or 0, w = f.numW or D, h = f.numH or D,
text = f.num or "", color = f.numInk or COL.diceInk, size = f.numSize or LAY.diceSumFont,
extra = string.format(' active="%s" raycastTarget="false"', tostring(f.num ~= nil)) }
out[#out + 1] = img("dieIcon_" .. i, f.icon ~= nil, f.iconX or 0, 0, f.iconD or D * 0.66,
f.iconInk or COL.diceInk, nil, f.icon)
out[#out + 1] = textXml{ id = "dieMark_" .. i, x = f.markX or 0, y = 0, w = f.markW or D, h = ACTIVATION.markSide(D) * 0.84,
text = "!", color = f.markInk or COL.diceAmmo, size = f.markSize or LAY.diceSumFont,
extra = string.format(' active="%s" raycastTarget="false"', tostring(f.mark ~= nil)) }
for k, g in ipairs(s.tags) do
out[#out + 1] = string.format('<Image id="dieTag_%d_%d" active="%s"' ..
' offsetXY="%s" width="%.1f" height="%.1f" color="%s" raycastTarget="false" />', i, k, tostring(g.on),
xyAttr(g.x, g.y), g.w, g.h, g.ink)
local t = ACTIVATION.tagText(g)
out[#out + 1] = string.format('<Text id="dieTagTxt_%d_%d" active="%s"' ..
' offsetXY="%s" width="%s" height="%s"%s color="%s" fontSize="%s"%s' ..
' raycastTarget="false">%s</Text>', i, k, tostring(g.on), xyAttr(g.x, g.y), t.width, t.height,
t.stretched and string.format(' scale="%s"', t.scale) or "",
COL.diceTagInk, t.fontSize, CFG.lighterXml and "" or
' fontStyle="Bold" alignment="MiddleCenter" horizontalOverflow="Overflow" verticalOverflow="Overflow"',
g.text)
end
out[#out + 1] = '</Panel>'
end
local b = v.sum or {}
local sz = b.size or LAY.diceSumFont
out[#out + 1] = textXml{ id = "diceSum", x = b.x or 0, y = 0, w = (b.w or 1) / FIT + 2, h = sz * 1.25,
text = b.text or "", color = b.ink or COL.value, size = sz,
extra = string.format(' active="%s" raycastTarget="false"', tostring(b.text ~= nil)) }
out[#out + 1] = img("diceSumIcon", b.icon ~= nil, b.x or 0, 0, b.d or LAY.diceD * 0.8, b.ink or COL.value, nil, b.icon)
local a = v.ammo
local asz = a and a.size or LAY.diceSumFont
out[#out + 1] = textXml{ id = "ammoSum", x = a and a.x or 0, y = 0,
w = (a and a.w or textWidth("OUT", asz, true)) / FIT + 2, h = asz * 1.25,
text = a and a.text or "OUT", color = a and a.ink or COL.ammoOut,
size = asz, extra = string.format(' active="%s" raycastTarget="false"', tostring(a ~= nil)) }
local l = v.best or {}
local lsz = l.size or LAY.diceSumFont
out[#out + 1] = textXml{ id = "diceBest", x = l.x or 0, y = 0, w = (l.w or 1) / FIT + 2, h = lsz * 1.25,
text = l.text or "", color = l.ink or COL.value, size = lsz,
extra = string.format(' active="%s" raycastTarget="false"', tostring(l.text ~= nil)) }
out[#out + 1] = img("diceBestIcon", l.icon ~= nil, l.x or 0, 0, l.d or LAY.diceD * 0.8, l.ink or COL.value, nil, l.icon)
for k = 1, 2 do
local t = v.lines and v.lines[k] or {}
local tsz = t.size or LAY.diceSumFont
out[#out + 1] = textXml{ id = "diceLine_" .. k, x = 0, y = t.y or 0, w = (t.w or 1) / FIT + 2, h = tsz * 1.25,
text = t.text or "", color = t.ink or COL.value, size = tsz,
extra = string.format(' active="%s" raycastTarget="false"', tostring(t.text ~= nil)) }
end
return table.concat(out) .. '</Panel>'
end
MUNDA_STAMP = table.concat({ os.time(), os.clock(), math.random(1, 999999999) }, "-")
ACTIVATION.scripts = {}
function ACTIVATION.cutCard(script)
local a = script:find("local IMPORTED" .. " = ", 1, true)
local _, b = script:find("--@@MUNDA_" .. "IMPORT@@", a or 1, true)
if not (a and b) then return nil end
return script:sub(1, a - 1), script:sub(b + 1)
end
function ACTIVATION.sameCard(script)
local own = ACTIVATION.own
if own == nil then
own = false
local ok, mine = pcall(function() return self.getLuaScript() end)
if ok and type(mine) == "string" and type(_G) == "table" and _G.engageInfo == engageInfo and not MUNDA_HOST then
local pre, post = ACTIVATION.cutCard(mine)
if pre then own = { pre = pre, post = post } end
end
ACTIVATION.own = own
end
if not own then return false end
local pre, post = ACTIVATION.cutCard(script)
return pre ~= nil and #pre == #own.pre and #post == #own.post and pre == own.pre and post == own.post
end
function ACTIVATION.has(obj, fn)
if MUNDA_HOST then
if MUNDA_HOST.isHost(obj) then return MUNDA_HOST.hostHas(fn) end
if MUNDA_HOST.runs(obj) then return MUNDA_HOST.has(obj, fn) end
end
local okG, guid = pcall(function() return obj.getGUID() end)
guid = okG and type(guid) == "string" and guid or nil
local known = guid and ACTIVATION.scripts[guid]
if known then
local ok, stamp = pcall(function() return obj.getVar("MUNDA_STAMP") end)
if ok and stamp ~= nil and stamp == known.stamp then
if known.same then return type(_G[fn]) == "function" end
return known.fns[fn] == true
end
ACTIVATION.scripts[guid] = nil
end
local ok, script = pcall(function() return obj.getLuaScript() end)
if not ok or type(script) ~= "string" then return true end
if ACTIVATION.sameCard(script) then
local okV, stamp = pcall(function() return obj.getVar("MUNDA_STAMP") end)
if guid and okV and stamp ~= nil then ACTIVATION.scripts[guid] = { stamp = stamp, same = true } end
return type(_G[fn]) == "function"
end
if guid and script:find("MUNDA_STAMP", 1, true) then
local okV, stamp = pcall(function() return obj.getVar("MUNDA_STAMP") end)
if okV and stamp ~= nil then
local fns = {}
for name in script:gmatch("function ([%w_]+)%(") do fns[name] = true end
ACTIVATION.scripts[guid] = { stamp = stamp, fns = fns }
end
end
return script:find("function " .. fn .. "(", 1, true) ~= nil
end
function ACTIVATION.ask(obj, fn, arg)
if obj ~= nil and type(_G) == "table" and type(_G[fn]) == "function" then
local okS, me = pcall(function() return obj == self or obj.getGUID() == self.getGUID() end)
if okS and me then return pcall(_G[fn], arg) end
end
if MUNDA_HOST and obj ~= nil then
if MUNDA_HOST.isHost(obj) then return MUNDA_HOST.hostCall(fn, arg) end
if MUNDA_HOST.runs(obj) then return MUNDA_HOST.ask(obj, fn, arg) end
end
if not (obj and ACTIVATION.has(obj, fn)) then return false end
return pcall(function() return obj.call(fn, arg) end)
end
function ACTIVATION.controllers()
local ok, objs = pcall(function() return getObjectsWithTag(CFG.controllerTag) end)
objs = ok and type(objs) == "table" and objs or {}
if not MUNDA_HOST then return objs end
local list = {}
local host = getObjectFromGUID(MUNDA_HOST.guid)
if host then list[1] = host end
for _, obj in ipairs(objs) do
if not MUNDA_HOST.isHost(obj) then list[#list + 1] = obj end
end
return list
end
function ACTIVATION.tags(f)
f = f or fighter
local memo = ui.memo and ui.memo.tags
if memo and memo[f] then return memo[f] end
local set, parts, kept = {}, {}, {}
for part in (tostring(f.role or "") .. "•"):gmatch("(.-)•") do
if not trimText(part):lower():find("^owner%s*:") then
parts[#parts + 1], kept[#kept + 1] = trimText(part):lower(), part
end
end
local role = table.concat(kept, "•")
if parts[1] and parts[1] ~= "" then set[parts[1]] = true end
for tag in ((parts[2] or "") .. ","):gmatch("([^,]*),") do
local t = trimText(tag)
if t ~= "" then set[t] = true end
end
for run in role:gmatch("[%w%s%-']+") do
local t = trimText(run):lower()
if t ~= "" then set[t] = true end
end
for _, v in ipairs({ f.category, f.rank, f.ftype }) do
if type(v) == "string" and v ~= "" then set[v:lower()] = true end
end
if memo then memo[f] = set end
return set
end
function ui.conditionSlots()
local on = {}
for i, c in ipairs(CONDITIONS) do
if conditionCount(c.key) > 0 then on[#on + 1] = i end
end
local step = LAY.condD + LAY.condGap
if #on > 1 then step = math.min(step, (LAY.colW - LAY.condD) / (#on - 1)) end
local slots = {}
for k, i in ipairs(on) do
slots[i] = { x = (k - (#on + 1) / 2) * step, y = LAY.condY }
end
return slots
end
function ui.badgePlate()
local f = LAY.condCountFont
return textWidth("x9", f, true) / FIT + 0.2 * f, f * 1.25
end
function ui.stackBadge(n)
local text = "x" .. n
local w, h = ui.badgePlate()
return text, fitSize(text, w, h, LAY.condCountFont, true)
end
function ui.conditionBarXml()
local slots, parts, d = ui.conditionSlots(), {}, LAY.condD
local bw, bh = ui.badgePlate()
for i, c in ipairs(CONDITIONS) do
local s, n = slots[i], conditionCount(c.key)
local badge, badgeSize = ui.stackBadge(n)
local icon = "cond_" .. c.key
parts[#parts + 1] = string.format(
'<Panel id="condSlot_%d" active="%s" offsetXY="%s"' ..
' width="%g" height="%g" color="%s" raycastTarget="false">',
i, tostring(s ~= nil), xyAttr(s and s.x or 0, s and s.y or LAY.condY), d, d, COL.clear)
parts[#parts + 1] = layeredButton{
id = "condBar_" .. i, size = d, x = 0, y = 0, icon = icon, iconPad = 1,
label = c.short, labelSize = LAY.condFont, plate = COL.iconPlate,
hitImage = icon, onClick = "onClearCondition", onEnter = "onInfoEnter", onExit = "onInfoExit",
inner = string.format(
'<Panel id="condBadge_%d" active="%s"' ..
' offsetXY="%s" width="%g" height="%g" color="%s" raycastTarget="false">',
i, tostring(n >= 2), xyAttr(d / 2 - bw / 2, -d / 2 + bh / 2), bw, bh, COL.badge)
.. textXml{ id = "condCount_" .. i, w = bw, h = bh, text = badge,
size = badgeSize, color = COL.value } .. "</Panel>",
}
parts[#parts + 1] = string.format(
'<Image id="condFx_%d" active="false" width="%g" height="%g"' ..
' color="%s" raycastTarget="false" />', i, d + LAY.condGap, d + LAY.condGap,
SKILL.fxTint(COL.valueMod))
parts[#parts + 1] = "</Panel>"
end
return table.concat(parts)
end
do
local S = SKILL
function S.key(name)
return (trimText(name):lower():gsub("[^%w]+", "_"):gsub("^_+", ""):gsub("_+$", ""))
end
function S.title(name)
return ((" " .. trimText(name)):gsub("([%s%-/%(])(%a)", function(a, b) return a .. b:upper() end):sub(2))
end
S.KINDS = {
{ kind = "skill", field = "skills", defs = SKILLS, ink = "value" },
{ kind = "wargear", field = "wargear", defs = WARGEAR, ink = "label" },
}
RULES.follow(function() S.index = nil end)
function S.def(name, kind)
kind = kind or "skill"
S.index = S.index or {}
if not S.index[kind] then
local idx, lists = {}, {}
for _, k in ipairs(S.KINDS) do
if k.kind == kind then lists[#lists + 1] = k.defs end
end
if kind == "ability" then lists[#lists + 1] = RULES.abilities end
for _, defs in ipairs(lists) do
for _, d in ipairs(defs) do
for _, a in ipairs(type(d.aka) == "table" and d.aka or {}) do idx[S.key(a)] = d end
end
for _, d in ipairs(defs) do idx[S.key(d.name)] = d end
end
S.index[kind] = idx
end
return S.index[kind][S.key(name)]
end
function S.abilityNames()
local out = {}
for _, name in ipairs(S.parse(fighter.rules)) do
if S.def(name, "ability") then out[#out + 1] = name end
end
return out
end
function S.parse(v)
local out, seen = {}, {}
local function add(name)
name = trimText(name)
local k = S.key(name)
if k ~= "" and not seen[k] then seen[k], out[#out + 1] = true, name end
end
if type(v) == "string" then
local depth, cur = 0, {}
for c in v:gmatch(".") do
if c == "(" or c == "[" then depth = depth + 1
elseif (c == ")" or c == "]") and depth > 0 then depth = depth - 1 end
if c == "," and depth == 0 then add(table.concat(cur)); cur = {} else cur[#cur + 1] = c end
end
add(table.concat(cur))
elseif type(v) == "table" then
for _, s in ipairs(v) do add(type(s) == "table" and tostring(s.name or "") or tostring(s)) end
end
return out
end
RULES.follow(function() S.ownedNames = nil end)
function S.items()
local was, n, same = S.ownedNames, 0, S.ownedNames ~= nil
local r = fighter.rules
local rules = type(r) == "table" and table.concat(S.parse(r), ",") or tostring(r or "")
for _, k in ipairs(S.KINDS) do
for _, name in ipairs(same and fighter[k.field] or {}) do
n = n + 1
same = same and was[n] == tostring(name)
end
n = n + 1
same = same and was[n] == false
end
same = same and was[n + 1] == rules
same = same and S.ownedWeapons == fighter.weapons and S.ownedMore == fighter.moreWeapons
if not (same and was[n + 2] == nil) then
local names = {}
for _, k in ipairs(S.KINDS) do
for _, name in ipairs(fighter[k.field] or {}) do names[#names + 1] = tostring(name) end
names[#names + 1] = false
end
names[#names + 1] = rules
S.ownedWeapons, S.ownedMore = fighter.weapons, fighter.moreWeapons
S.ownedList, S.ownedNames = S.entries(), names
end
return S.ownedList
end
function S.owned()
local out = {}
for i, it in ipairs(S.items()) do out[i] = it end
return out
end
function S.entries()
local out = {}
local function add(name, kind, ink, state)
local d = S.def(name, kind) or {}
if kind == "ability" then name = d.name or name end
out[#out + 1] = { kind = kind, ink = ink, key = S.key(name), name = S.title(name), short = d.short,
desc = d.desc or "", mods = d.mods, action = d.action, type = d.type,
costs = d.costs, weapon = d.weapon, meleeS = d.meleeS, secondary = d.secondary,
master = d.master, springUp = d.springUp, catfall = d.catfall,
distance = d.distance, lines = d.lines, fearsome = d.fearsome, ironJaw = d.ironJaw,
steel = d.steel, unstoppable = d.unstoppable, backstab = d.backstab,
cutThroat = d.cutThroat, lieLow = d.lieLow, shoots = d.shoots,
gunfighter = d.gunfighter, hipShooting = d.hipShooting, marksman = d.marksman,
aimed = d.aimed, fastReload = d.fastReload, ironWill = d.ironWill,
label = d.label, distribute = d.distribute, when = d.when, once = d.once,
boost = d.boost, reaction = d.reaction, noFall = d.noFall, assist = d.assist,
maintained = d.maintained, overLimit = d.overLimit, flaming = d.flaming,
meleeL = d.meleeL, target = d.target, area = d.area, aura = d.aura,
rerollHits = d.rerollHits, void = d.void, visions = d.visions,
inv = d.inv, burns = d.burns, noAp = d.noAp, immune = d.immune, gasInv = d.gasInv,
bioBooster = d.bioBooster, precise = d.precise, flashMod = d.flashMod,
condition = d.condition, juggernaut = d.juggernaut, heal = d.heal,
dodge = d.dodge, bullCharge = d.bullCharge, biceps = d.biceps,
rainOfBlows = d.rainOfBlows, agility = d.agility, statuses = d.statuses,
counterAttack = d.counterAttack, groupReroll = d.groupReroll,
agilityReroll = d.agilityReroll, spends = d.spends, burst = d.burst,
toxicBlood = d.toxicBlood, voidSoul = d.voidSoul, jumpDown = d.jumpDown,
activeMelee = d.activeMelee, booster = d.booster, refraction = d.refraction,
check = d.check, restrain = d.restrain, enrage = d.enrage,
invTag = d.invTag, regen = d.regen, fallLess = d.fallLess,
toxinReroll = d.toxinReroll, smallTarget = d.smallTarget,
bottleReroll = d.bottleReroll, chems = d.chems, erratic = d.erratic,
tierInv = d.tierInv, tierCover = d.tierCover,
stimm = d.stimm, meleeInv = d.meleeInv, deadlyBlows = d.deadlyBlows,
letsDance = d.letsDance, perfectStrike = d.perfectStrike,
stimmCost = d.stimmCost, lightTrait = d.lightTrait, healOn = d.healOn,
testReroll = d.testReroll, toxinWound = d.toxinWound, firstCheck = d.firstCheck,
scarTissue = d.scarTissue, survivor = d.survivor, chemSlug = d.chemSlug,
toggle = d.toggle, injured = d.injured, shockwave = d.shockwave,
standFirm = d.standFirm, flex = d.flex, chargeKnock = d.chargeKnock,
round = d.round, activated = d.activated,
legendary = d.legendary, oneUse = d.oneUse, coverLess = d.coverLess,
bulletDodger = d.bulletDodger, bulletLord = d.bulletLord, oneShot = d.oneShot,
ironHard = d.ironHard, ironStare = d.ironStare, knockout = d.knockout,
firstFree = d.firstFree, escapeCold = d.escapeCold, trueGrit = d.trueGrit,
shotgun = d.shotgun, grenadeRange = d.grenadeRange, sucker = d.sucker,
bodyguard = d.bodyguard, asAction = d.asAction, vehicleAssist = d.vehicleAssist,
glys = d.glys, chargeMods = d.chargeMods,
beastTrainer = d.beastTrainer, sensorArray = d.sensorArray,
loyalProtector = d.loyalProtector, tenacious = d.tenacious, ownerInv = d.ownerInv,
castReroll = d.castReroll, saveReroll = d.saveReroll,
bar = #out + 1, state = state }
if d.legendary then out[#out].toggle = true end
end
local carried = S.carried()
local legends = {}
for state, k in ipairs(S.KINDS) do
for _, name in ipairs(fighter[k.field] or {}) do
local d = k.kind == "skill" and S.def(name, "skill") or nil
if d and d.legendary then legends[#legends + 1] = name
elseif not (k.kind == "wargear" and carried(name)) then add(name, k.kind, k.ink, state) end
end
end
for _, name in ipairs(legends) do
add(name, "skill", "label", 2)
out[#out].kind = "wargear"
end
for _, name in ipairs(S.abilityNames()) do add(name, "ability", "label", 2) end
local _, _, ename = STAT.weaponInv()
if ename then
out[#out + 1] = { kind = "wargear", ink = "label", key = "inv_weapon", name = S.title(ename), desc = "",
invWeapon = true, bar = #out + 1, state = 2 }
end
return out
end
function S.grants(key)
for _, it in ipairs(S.with("condition")) do
if it.condition == key then return 1 end
end
return 0
end
function S.with(field)
local memo = ui.memo and ui.memo.with
local out = memo and memo[field]
if not out then
local off = S.off()
out = {}
for _, it in ipairs(S.items()) do
if it[field] ~= nil and STAT.works(it, off) then out[#out + 1] = it end
end
if memo then memo[field] = out end
end
if not memo then return out end
local copy = {}
for i, it in ipairs(out) do copy[i] = it end
return copy
end
function S.split()
local bar, actions = S.owned(), {}
for _, it in ipairs(bar) do
if it.action then
actions[#actions + 1] = { key = it.key, label = it.label or it.name, cost = it.action, type = it.type,
distance = it.distance, lines = it.lines, distribute = it.distribute, heal = it.heal,
kind = it.kind, burst = it.burst, check = it.check, restrain = it.restrain,
enrage = it.enrage, spends = it.spends, regen = it.regen,
once = it.once, boost = it.boost, reaction = it.reaction, item = it.name,
statuses = it.statuses, stimm = it.stimm, healOn = it.healOn,
round = it.round, activated = it.activated, chemSlug = it.chemSlug,
shockwave = it.shockwave, flex = it.flex, standFirm = it.standFirm,
asAction = it.asAction }
end
end
return bar, actions
end
function S.spent(it)
return it.spends == true and (fighter.usedOnce or {})[it.key] == true
end
function S.inUse(it)
if it.toggle then return not (fighter.switchedOff or {})[it.key] end
if type(it.glys) == "table" then return type(fighter.glys) == "table" and fighter.glys.key == it.key end
if type(it.chargeMods) == "table" then return ACTIVATION.charged() end
if it.stimm then return (fighter.stimms or {})[it.key] ~= nil end
if it.boost then return (fighter.boosted or {})[it.key] == true end
if type(it.booster) == "table" then return fighter.jumping == it.key end
if type(it.chems) == "table" then return (fighter.hexes or {})[ACTIVATION.chemsId(it)] ~= nil end
return false
end
function S.switchable(it)
return it.boost ~= nil or type(it.booster) == "table" or type(it.chems) == "table" or type(it.stimm) == "table"
or it.toggle == true or type(it.glys) == "table"
end
function S.stimmUsed(it)
return type(it.stimm) == "table" and ((fighter.usedOnce or {})[it.key] == true or S.inUse(it))
end
function S.rearmable(it)
local used = (fighter.usedOnce or {})[it.key] == true
if not used then return S.stimmUsed(it) end
return S.stimmUsed(it) or type(it.firstCheck) == "table" or it.oneUse == true or it.firstFree ~= nil
or (it.once == true and it.action ~= nil and not S.switchable(it))
end
function S.ready(field)
for _, it in ipairs(S.with(field)) do
if not (it.oneUse and (fighter.usedOnce or {})[it.key]) then return it end
end
return nil
end
function S.useUp(it)
fighter.usedOnce = fighter.usedOnce or {}
fighter.usedOnce[it.key] = true
S.drawBurnt()
end
function S.dosed()
local out = {}
for _, it in ipairs(S.with("stimm")) do
if type(it.stimm) == "table" and S.inUse(it) then out[#out + 1] = it end
end
return out
end
function S.live(it)
local w = fighter.wyrd
return it.kind == "skill" and it.type == "wyrd" and type(w) == "table" and w.power == it.key
end
function S.ink(it)
if S.live(it) then return COL.wyrdInk end
if it.oneUse and S.rearmable(it) then return COL.itemSpent end
if S.inUse(it) then return COL.valueUp end
if it.toggle then return COL.itemSpent end
if type(it.firstCheck) == "table" and S.rearmable(it) then return COL.itemSpent end
if it.once and it.action and S.rearmable(it) and not it.stimm then return COL.itemSpent end
if it.burns and (fighter.burnt or {})[it.key] then return COL.itemSpent end
if S.spent(it) then return COL.itemSpent end
return COL[it.ink] or COL.value
end
function S.label(it)
local n = S.invOf(it)
local save = n and string.format(" (%d++)", n) or ""
return (S.live(it) and (CFG.wyrdMark or "") or "") .. (it.short or it.name) .. save
end
function S.invOf(it)
if it.invWeapon then return (STAT.weaponInv()) end
return STAT.itemInv(it)
end
function S.savesShown(it) return it.invWeapon == true or it.inv ~= nil or type(it.tierInv) == "table" end
function S.room(it)
if S.savesShown(it) then return (it.short or it.name) .. " (6++)" end
local keep = it.kind == "skill" and it.type == "wyrd" and ACTIVATION.continuous({ cost = it.action })
return (keep and (CFG.wyrdMark or "") or "") .. (it.short or it.name)
end
function S.maintainable(it)
return it.kind == "skill" and it.type == "wyrd" and ACTIVATION.continuous({ cost = it.action }) and STAT.works(it)
end
function S.off()
return ui.hpOut() or fighter.status == "seriously_injured" or fighter.outOfAction == true
end
function S.listed()
local out = {}
for _, it in ipairs(S.items()) do
if it.state == 1 and STAT.works(it) then out[#out + 1] = it end
end
return out
end
function S.shape()
local t = {}
for _, it in ipairs(S.listed()) do t[#t + 1] = it.bar end
return table.concat(t, ",")
end
function S.hasWyrd()
for _, it in ipairs(S.items()) do
if it.kind == "skill" and it.type == "wyrd" then return true end
end
return false
end
function S.state(v)
if ACTIVATION.roll then return "roll" end
if S.coverBy() then return "target" end
if v and v.barFx then return v.barFx end
if v and v.target and not v.barHover then return "target" end
local n = { 0, 0 }
for _, it in ipairs(S.items()) do
if it.state == 2 or STAT.works(it) then n[it.state] = n[it.state] + 1 end
end
if n[1] == 0 then return 2 end
if n[2] == 0 then return 1 end
if not (v and v.barHover) then return 1 end
return v.barFlip and 1 or 2
end
function S.fxItems(stat, wargearOnly, owned)
local out = {}
for _, it in ipairs(owned or S.items()) do
local can = (it.mods and (it.mods[stat] or 0) ~= 0) or (it.boost and (it.boost[stat] or 0) ~= 0)
or (it.maintained and (it.maintained[stat] or 0) ~= 0)
if can and not (wargearOnly and it.kind == "skill" and it.type ~= "wyrd") then
out[#out + 1] = it
end
end
return out
end
function S.fxKey(stat, wargearOnly)
if #S.fxItems(stat, wargearOnly) == 0 then return nil end
return stat .. (wargearOnly and "_w" or "")
end
function S.fxInk(it, stat)
local d = STAT.gives(it, stat)
if d == 0 then return COL[it.ink] or COL.value end
return STAT.color(STAT.better(stat, d), not STAT.better(stat, d), nil, it.type == "wyrd")
end
local function rowWidth(y, size)
local half = LAY.sideX - halfDiag(LAY.sideD) - LAY.sideY - (y + 0.4 * size) - LAY.skillPad
return math.max(0, math.min(LAY.colW, 2 * half))
end
function S.rollTitle()
local roll = ACTIVATION.roll
local text = roll and roll.title or ""
local mod = roll and roll.mod ~= "" and roll.mod or nil
local full = mod and text .. " " .. mod or text
local lo, hi = 1, math.min(LAY.labelFont * LAY.skillScale, LAY.skillBand / 1.2)
local function fits(sz) return textWidth(full, sz, true) <= rowWidth(LAY.skillY, sz) * FIT end
if fits(hi) then lo = hi else
for _ = 1, 20 do
local mid = (lo + hi) / 2
if fits(mid) then lo = mid else hi = mid end
end
end
local t = { text = text, size = lo, w = math.max(1, rowWidth(LAY.skillY, lo)), x = 0,
mod = mod or "", modInk = roll and roll.modInk or COL.accent, mx = 0 }
if mod then
local all = textWidth(full, lo, true)
t.x = (textWidth(text, lo, true) - all) / 2
t.mx = (all - textWidth(mod, lo, true)) / 2
end
return t
end
function S.coverBy()
if ACTIVATION.asksPair() then return ACTIVATION.nerve.coverBy end
return ACTIVATION.questioning() and ACTIVATION.nerve.item or nil
end
function S.targetTitle(v)
local tg = v and v.target or {}
local by = S.coverBy()
if by then tg = { text = by, ink = COL.valueMod } end
local text = tg.text or ""
local art = hasAsset("target_mark") and not by
local k = art and (tonumber(CFG.targetIcon) or 1) or 0
local g = art and (tonumber(CFG.targetGap) or 0.3) or 0
local lo, hi = 1, LAY.skillBand * (tonumber(CFG.targetFill) or 1)
local function fits(sz) return textWidth(text, sz, true) + 2 * (k + g) * sz <= rowWidth(LAY.skillY, sz) * FIT end
if fits(hi) then lo = hi else
for _ = 1, 20 do
local mid = (lo + hi) / 2
if fits(mid) then lo = mid else hi = mid end
end
end
local d = math.min(k * lo, LAY.skillBand)
return { text = text, ink = tg.ink or COL.accent, size = lo, w = math.max(1, rowWidth(LAY.skillY, lo)),
icon = art, d = math.max(1, d), ix = textWidth(text, lo, true) / 2 + g * lo + d / 2 }
end
S.TARGET_MARKS = { { "targetMarkL", -1 }, { "targetMarkR", 1 } }
function S.titleFits(text)
local sz = math.min(LAY.labelFont * LAY.skillScale, LAY.skillBand / 1.2)
return textWidth(text, sz, true) <= rowWidth(LAY.skillY, sz) * FIT
end
function S.layout(items)
if #items == 0 then return { rows = {} } end
local band, top, space = LAY.skillBand, LAY.skillY + LAY.skillBand / 2, LAY.skillSpace
local std = LAY.labelFont * LAY.skillScale
local function wide(it, size) return textWidth(S.room(it), size, true) end
local function pack(n, size)
local h, rows, r = band / n, {}, 1
for k = 1, n do
local y = top - (k - 0.5) * h
rows[k] = { y = y, h = h, items = {}, room = rowWidth(y, size) * FIT, used = 0 }
end
for _, it in ipairs(items) do
local w = wide(it, size)
while rows[r] and #rows[r].items > 0 and rows[r].used + space * size + w > rows[r].room do r = r + 1 end
local row = rows[r]
if not row or w > row.room then return nil end
row.used = row.used + w + (#row.items > 0 and space * size or 0)
row.items[#row.items + 1] = it
end
local out = {}
for _, row in ipairs(rows) do if #row.items > 0 then out[#out + 1] = row end end
return out
end
local function best(n)
local hi = math.min(std, band / n / LAY.skillLeading)
local rows = pack(n, hi)
if rows then return hi, rows end
local lo = 0
for _ = 1, 24 do
local mid = (lo + hi) / 2
if pack(n, mid) then lo = mid else hi = mid end
end
return lo, pack(n, lo)
end
local size, rows = 0, nil
for n = 1, math.min(LAY.skillRows, #items) do
local s, r = best(n)
if r and #r == n and s > size + 0.01 then size, rows = s, r end
end
rows = rows or {}
local function used(row, sz)
local u = 0
for k, it in ipairs(row.items) do u = u + wide(it, sz) + (k > 1 and space * sz or 0) end
return u
end
local function fits(row, sz) return used(row, sz) <= rowWidth(row.y, sz) * FIT end
local smallest = math.huge
for _, row in ipairs(rows) do
local lo, hi = size, math.min(std, row.h / LAY.skillLeading)
if fits(row, hi) then lo = hi end
for _ = 1, 20 do
if hi - lo < 0.05 then break end
local mid = (lo + hi) / 2
if fits(row, mid) then lo = mid else hi = mid end
end
row.size, smallest = lo, math.min(smallest, lo)
end
for _, row in ipairs(rows) do
if LAY.skillEven then row.size = smallest end
local sz = row.size
local x = -used(row, sz) / 2
for k, it in ipairs(row.items) do
if k > 1 then x = x + space * sz end
local w = wide(it, sz)
it.x, it.w, x = x + w / 2, w, x + w
end
end
return { rows = rows }
end
local function stateXml(key, items, prefix, ink, buttons, on)
local parts, by = {}, LAY.skillY
for _, row in ipairs(S.layout(items).rows) do
local size = row.size
local space, mark = LAY.skillSpace * size, LAY.skillMark * size
local y = row.y - by
for k, it in ipairs(row.items) do
parts[#parts + 1] = textXml{ id = prefix .. it.bar, x = it.x, y = y, w = it.w / FIT, h = row.h,
text = S.label(it), size = size, color = ink(it), extra = ' raycastTarget="false"' }
if k > 1 and mark > 0 then
local size, art = ui.turned(mark, nil, "%.1f")
parts[#parts + 1] = string.format(
'<Image offsetXY="%s"%s color="%s"%s raycastTarget="false" />',
xyAttr(it.x - it.w / 2 - space / 2, y), size, COL.profileEdge, art)
end
if buttons then
parts[#parts + 1] = ui.hitXml{ id = "skillBtn_" .. it.bar, x = it.x, y = y, w = it.w + space,
h = row.h, onClick = "onBarClick", onEnter = "onSkillEnter", onExit = "onSkillExit" }
end
end
end
return string.format(
'<Panel id="skillState_%s" active="%s" width="%g" height="%.1f"' ..
' color="%s" raycastTarget="false">%s</Panel>',
key, tostring(on), LAY.colW, LAY.skillBand, COL.clear, table.concat(parts))
end
function S.barXml()
local owned, shown = S.owned(), S.state(nil)
local title = S.rollTitle()
local states = { string.format('<Panel id="skillState_roll" active="%s" width="%g"' ..
' height="%.1f" color="%s" raycastTarget="false">', tostring(shown == "roll"), LAY.colW, LAY.skillBand, COL.clear) ..
textXml{ id = "rollTitle", x = title.x, y = 0, w = title.w, h = LAY.skillBand, text = title.text, color = COL.accent,
size = title.size, extra = ' raycastTarget="false"' } ..
textXml{ id = "rollTitleMod", x = title.mx, y = 0, w = title.w, h = LAY.skillBand, text = title.mod,
color = title.modInk, size = title.size,
extra = string.format(' active="%s" raycastTarget="false"', tostring(title.mod ~= "")) } .. '</Panel>' }
local tt = S.targetTitle(nil)
local marks = {}
for _, m in ipairs(tt.icon and S.TARGET_MARKS or {}) do
marks[#marks + 1] = string.format('<Image id="%s" offsetXY="%s" width="%.1f"' ..
' height="%.1f" image="target_mark" color="%s" raycastTarget="false" />', m[1], xyAttr(m[2] * tt.ix, 0),
tt.d, tt.d, tt.ink)
end
states[#states + 1] = string.format('<Panel id="skillState_target" active="false"' ..
' width="%g" height="%.1f" color="%s" raycastTarget="false">', LAY.colW, LAY.skillBand, COL.clear) ..
textXml{ id = "targetTitle", x = 0, y = 0, w = tt.w, h = LAY.skillBand, text = "", color = tt.ink,
size = tt.size, extra = ' raycastTarget="false"' } .. table.concat(marks) .. '</Panel>'
for state = 1, #S.KINDS do
local items = {}
for _, it in ipairs(state == 1 and S.listed() or owned) do
if it.state == state then items[#items + 1] = it end
end
states[#states + 1] = stateXml(state, items, "skillTxt_", S.ink, true, state == shown)
end
S.fxStates = {}
local stats, seen = {}, {}
for _, list in ipairs({ CFG.statOrder, CFG.statOrderHover }) do
for _, k in ipairs(list) do if not seen[k] then seen[k], stats[#stats + 1] = true, k end end
end
for _, stat in ipairs(stats) do
for _, gearOnly in ipairs({ false, true }) do
local key = S.fxKey(stat, gearOnly)
if key and not S.fxStates[key] then
local items = {}
for i, it in ipairs(S.fxItems(stat, gearOnly, owned)) do
local copy = {}
for k2, v2 in pairs(it) do copy[k2] = v2 end
items[i] = copy
end
S.fxStates[key], S.fxStates[#S.fxStates + 1] = stat, key
states[#states + 1] = stateXml(key, items, "skillFx_" .. key .. "_", function(it)
return S.fxInk(it, stat)
end, false, false)
end
end
end
return string.format(
'<Panel id="skillBar" offsetXY="0 %.1f" width="%g" height="%.1f" color="%s"' ..
' onMouseEnter="' .. ui.on("onBarEnter") .. '" onMouseExit="' .. ui.on("onBarExit") .. '">%s%s</Panel>',
LAY.skillY, LAY.colW, LAY.skillBand, COL.clear,
ui.hitXml{ id = "skillBarHit", w = LAY.colW, h = LAY.skillBand, onClick = "onBarClick", onEnter = "onBarEnter" },
table.concat(states))
end
function S.wrap(text, w, size)
local lines = {}
for para in (tostring(text) .. "\n"):gmatch("([^\n]*)\n") do
local line = nil
for word in para:gmatch("%S+") do
local next = line and (line .. " " .. word) or word
if line and textWidth(next, size, true) > w * FIT then
lines[#lines + 1], line = line, word
else
line = next
end
end
if line then lines[#lines + 1] = line end
end
return lines
end
function S.infoXml(id, it)
local W, H = ACTIVATION.geometry(0)
local pad, df = LAY.skillInfoPad, LAY.skillInfoFont
local tw = 2 * (LAY.sideX - halfDiag(LAY.sideD)) - 2 * pad
local titleH = LAY.midTitleFont * 1.25
local desc = trimText(it.desc)
local lines = {}
if desc ~= "" then
repeat
lines = S.wrap(desc, tw, df)
if #lines * df * 1.25 <= H - 2 * pad - titleH or df <= 8 then break end
df = df - 1
until false
end
local lineH = df * 1.25
local top = (titleH + #lines * lineH) / 2
local parts = { textXml{ w = tw, h = titleH, x = 0, y = top - titleH / 2, text = it.name, color = COL.accent,
size = fitSize(it.name, tw, titleH, LAY.midTitleFont, true), extra = ' raycastTarget="false"' } }
for k, l in ipairs(lines) do
parts[#parts + 1] = textXml{ w = tw, h = lineH, x = 0, y = top - titleH - (k - 0.5) * lineH, text = l,
color = COL.popupText, size = fitSize(l, tw, lineH, df, true), extra = ' raycastTarget="false"' }
end
return string.format(
'<Panel id="%s" active="false" width="%g" height="%g"' ..
' color="%s" raycastTarget="false">%s</Panel>',
id, W, H, COL.statPlate:sub(1, 7) .. "ff", table.concat(parts))
end
function S.infosXml()
local out, ids = {}, {}
local function add(id, it) out[#out + 1], ids[#ids + 1] = S.infoXml(id, it), id end
for i, it in ipairs((S.split())) do add("skillInfo_" .. i, it) end
for i, c in ipairs(CONDITIONS) do add("condInfo_" .. i, { name = c.label, desc = c.desc }) end
for i, a in ipairs(ACTIONS) do
if trimText(a.desc) ~= "" then add("actInfo_" .. i, { name = a.label, desc = a.desc }) end
end
S.infoIds = ids
return table.concat(out)
end
end
local mixColor, PANELS
do
ui.flyoutBgs, ui.flyoutBg = {}, {}
local function flyoutPanel(id, x, w, h, inner, y)
y = y or 0
local inward = x > 0 and LAY.sideX or -LAY.sideX
local left = math.min(x - w / 2, inward)
local right = math.max(x + w / 2, inward)
ui.flyoutBgs[#ui.flyoutBgs + 1] = string.format(
'<Image id="%sBg" active="false" offsetXY="%s"' ..
' width="%.1f" height="%.1f" color="%s" raycastTarget="false" />',
id, xyAttr((left + right) / 2, y), right - left, h, COL.popupBg)
ui.flyoutBg[id] = ui.flyoutBgs[#ui.flyoutBgs]
return string.format(
'<Panel id="%s" active="false" offsetXY="%.1f %.1f"' ..
' width="%.1f" height="%.1f" color="%s" onMouseEnter="' .. ui.on("onFlyoutEnter") .. '"' ..
' onMouseExit="' .. ui.on("onFlyoutExit") .. '">%s</Panel>',
id, x, y, w, h, COL.clear, inner)
end
function ui.statusSpots()
local hd = halfDiag(LAY.statusD)
local cx = -LAY.statusX - hd
local spots = { { cx, hd }, { cx - hd, 0 }, { cx, -hd } }
local at, k = {}, 0
for _, s in ipairs(STATUSES) do
if s.key ~= fighter.status then
k = k + 1
at[s.key] = spots[k]
end
end
return at
end
function ui.statusIconsXml()
local parts = {}
for _, s in ipairs(STATUSES) do
parts[#parts + 1] = iconXml{ id = "statusIcon_" .. s.key, x = 0, y = 0,
d = LAY.sideD * LAY.iconPad, icon = "status_" .. s.key, label = s.short,
labelSize = LAY.diamondLabel(s.short, LAY.sideD), labelD = LAY.sideD,
active = s.key == fighter.status }
end
return table.concat(parts)
end
function ui.statusPickerXml()
local at, parts = ui.statusSpots(), {}
for _, s in ipairs(STATUSES) do
local p = at[s.key]
parts[#parts + 1] = string.format(
'<Panel id="statusOptBox_%s" active="%s" offsetXY="%s"' ..
' width="%d" height="%d" color="%s" raycastTarget="false">',
s.key, tostring(p ~= nil), xyAttr(p and p[1] or 0, p and p[2] or 0),
LAY.statusD, LAY.statusD, COL.clear)
parts[#parts + 1] = diamond{
id = "statusOpt_" .. s.key, size = LAY.statusD, x = 0, y = 0,
icon = "status_" .. s.key, label = s.short, frame = "diamond_frame",
labelSize = LAY.diamondLabel(s.short, LAY.statusD), labelD = LAY.statusD,
bgColor = ui.statusFill(s), labelColor = COL.statusInk,
onClick = "onPickStatus", onEnter = "onFlyoutEnter", onExit = "onFlyoutExit",
}
parts[#parts + 1] = "</Panel>"
end
return string.format(
'<Panel id="statusPick" active="false" width="%d"' ..
' height="%d" color="%s" raycastTarget="false">%s</Panel>',
LAY.cardW, LAY.cardH, COL.clear, table.concat(parts))
end
local function toggleLook(on)
if on then return COL.toggleOn, COL.toggleTextOn end
return COL.toggleOff, COL.toggleTextOff
end
function SKILL.costOf(a)
local c = SKILL.ownCost(a)
if not ACTIVATION.slugged() or a.roll or a.always then return c end
local first = tostring(c or ""):sub(1, 1)
if first == "D" then return "S" end
if first == "S" then return "F" end
return c
end
function SKILL.ownCost(a)
if fighter.freeStrike and fighter.activation == "active" and (a.key == "fight" or a.key == "coup_de_grace") then
return "F"
end
local arm = a.key == "braced_shot" and ACTIVATION.extraArm()
if arm and arm.cost then return arm.cost end
local g = CFG.palaniteGang
if type(g) == "table" and type(g.costs) == "table" and a.key and g.costs[a.key]
and (not g.status or g.status == fighter.status) and ACTIVATION.gangIs(g) then
return g.costs[a.key]
end
for _, d in ipairs(SKILL.with("costs")) do
if a.key and d.costs[a.key] then return d.costs[a.key] end
end
local free = a.key and SKILL.firstFree(a.key)
if free then return "F" end
if a.stimm and a.stimm.chem ~= false then
local d = SKILL.with("stimmCost")[1]
if d then return d.stimmCost end
end
return a.cost
end
function SKILL.firstFree(key)
for _, d in ipairs(SKILL.with("firstFree")) do
if d.firstFree == key and not (fighter.usedOnce or {})[d.key] then return d end
end
return nil
end
function SKILL.cost(a)
local c = tostring(SKILL.costOf(a) or ""):sub(1, 1)
return c == "D" and 2 or c == "F" and 0 or 1
end
local function actionDimmed(a)
if a.once and (fighter.usedOnce or {})[a.key] then return true end
if a.boost and (fighter.boosted or {})[a.key] then return true end
if a.activated and fighter.activation ~= "active" then return true end
if type(a.stimm) == "table" and a.stimm.wounds
and (tonumber(fighter.wounds.current) or 0) >= (tonumber(fighter.wounds.max) or 0) then return true end
if ACTIVATION.armBlocks(a.key) then return true end
if a.type == "wyrd" and fighter.activation == "active" and (fighter.wyrd or {}).locked then return true end
if a.roll or a.always or fighter.activation ~= "active" then return false end
if ACTIVATION.dodgeBlocks(a.key) then return true end
if a.asAction and fighter.usedActions[a.asAction] then return true end
return fighter.usedActions[a.key] == true or SKILL.cost(a) > fighter.actionsLeft
end
function ACTIVATION.dodgeBlocks(key)
if fighter.dodgeLimit ~= "on" or fighter.activation ~= "active" then return false end
for _, it in ipairs(SKILL.owned()) do
local d = type(it.bulletDodger) == "table" and it.bulletDodger
if d then
for _, k in ipairs(d.actions or {}) do if k == key then return false end end
return true, it
end
end
return false
end
function SKILL.shownLabel(a)
local mod = 0
if a.key == "coup_de_grace" then mod = ACTIVATION.gangMod(CFG.coupGang)
elseif a.roll == "agility" then
local rr = ACTIVATION.AGILITY_RR[ACTIVATION.agilityReroll() or ""]
local am = ACTIVATION.agilityMod()
local parts = {}
if rr then parts[#parts + 1] = rr end
if am ~= 0 then parts[#parts + 1] = string.format("%+d", am) end
if #parts > 0 then return string.format("%s (%s)", a.label, table.concat(parts, ", ")) end
end
if mod ~= 0 then return string.format("%s (%+d)", a.label, mod) end
return a.label
end
local function actionState(a) return false, SKILL.shownLabel(a), ACTION_TYPES[a.type or ""], actionDimmed(a) end
local function conditionState(c) return conditionCount(c.key) > 0, conditionLabel(c) end
function mixColor(a, b, k)
local function ch(hex, i) return tonumber(hex:sub(i, i + 1), 16) end
local out = "#"
for i = 2, 6, 2 do out = out .. string.format("%02X", math.floor(ch(a, i) + (ch(b, i) - ch(a, i)) * k + 0.5)) end
return out .. (#a >= 9 and a:sub(8, 9) or "ff")
end
function ACTIVATION.litColor(col)
return hasAsset("diamond") and col or mixColor(col, "#000000ff", 0.45)
end
function ui.gradTint(col)
if not hasAsset("diamond") then return col end
local k, out = tonumber(CFG.diamondDepth) or 1, "#"
for i = 2, 6, 2 do
out = out .. string.format("%02X", math.min(255, math.floor(tonumber(col:sub(i, i + 1), 16) * k + 0.5)))
end
return out .. (#col >= 9 and col:sub(8, 9) or "ff")
end
function ui.actionLit(spent)
local c = statusDef(fighter.status).color:sub(1, 7) .. "ff"
if spent then c = mixColor(c, "#000000ff", clamp(tonumber(CFG.spendShade) or 0.55, 0, 1)) end
return ACTIVATION.litColor(c)
end
function ACTIVATION.readyLook(n)
if n == 1 and fighter.lostAction and fighter.activation == "active" and fighter.actionsLeft < 2 then
local c = statusDef("suppressed").color:sub(1, 7) .. "ff"
return true, mixColor(c, "#000000ff", clamp(tonumber(CFG.spendShade) or 0.55, 0, 1))
end
return fighter.actionsLeft >= 3 - n, nil
end
function ui.statusFill(s) return s.color:sub(1, 7) .. "ff" end
function ui.entryLook(P, e, key)
local on, label, tint, dim = P.state(e, key)
local fill, ink = toggleLook(on)
fill = tint or fill
local costInk = COL.actCost
if dim then
fill, ink, costInk = mixColor(fill, COL.popupBg, 0.6), COL.actDimInk, COL.actDimInk
end
return { label = label, fill = fill, ink = ink, costInk = costInk }
end
PANELS = {}
function ui.actionPanelOf(status) return "act_" .. status end
RULES.follow(function()
for _, s in ipairs(STATUSES) do
local cols, list, spots = STATUS_ACTIONS[s.key] or {}, {}, {}
for c, side in ipairs({ "right", "left" }) do
local keys = {}
for _, key in ipairs(cols[side] or {}) do
if indexOf(ACTIONS, key) then keys[#keys + 1] = key end
end
for r, key in ipairs(keys) do
list[#list + 1] = ACTIONS[indexOf(ACTIONS, key)]
spots[#list] = { c = c, r = r - 1, n = #keys }
end
end
PANELS[ui.actionPanelOf(s.key)] = { id = "actionsPanel_" .. s.key, list = list, spots = spots,
w = LAY.popS.actionW, state = actionState, onClick = "onChooseAction", status = s.key }
end
local rows, spots, conds = math.max(1, LAY.popS.condRows or LAY.popS.panelRows), {}, {}
for _, c in ipairs(CONDITIONS) do
if not c.auto then conds[#conds + 1] = c end
end
for i = 1, #conds do
local c = math.floor((i - 1) / rows) + 1
spots[i] = { c = c, r = (i - 1) % rows, n = math.min(rows, #conds - (c - 1) * rows) }
end
PANELS.cond = { id = "conditionsPanel", list = conds, spots = spots,
w = LAY.popS.entryW, icon = "cond_", state = conditionState,
onClick = "onToggleCondition" }
end)
function ui.panelLayout(prefix)
local P, S = PANELS[prefix], LAY.popS
local hd = halfDiag(LAY.sideD)
local rowH = 4 * hd / math.max(1, S.panelRows)
local gap = S.entryGap
local dd = rowH - gap
local x0 = -(LAY.sideX + hd) - S.gap
local function rowY(sp) return ((sp.n - 1) / 2 - sp.r) * rowH end
local over = 0
for _, sp in pairs(P.spots) do
local y = rowY(sp)
local d = math.abs(math.abs(y) - hd)
if sp.c == 1 and d < hd then
local edge = -(LAY.sideX + hd - d)
over = math.max(over, x0 + dd / 2 + gap / 2 - edge)
end
end
x0 = x0 - over
local cols, most = 1, 0
for _, sp in pairs(P.spots) do cols, most = math.max(cols, sp.c), math.max(most, sp.n) end
local colR = { x0 }
for c = 2, cols do colR[c] = colR[c - 1] - P.w - (c == 2 and 0 or dd / 2) - gap end
local cells, left, right = {}, x0, x0 + dd / 2
for i = 1, #P.list do
local sp = P.spots[i]
local c = sp.c
local xr = colR[c]
local xl = xr - P.w
local cell = { x = (xl + xr) / 2, y = rowY(sp), w = P.w, h = dd, dd = dd }
if c == 1 then
cell.dx = xr
cell.textL, cell.textR = xl + S.boxPad, xr - dd / 2
cell.hitL, cell.hitR = xl, xr - dd / 2
else
cell.dx = xl
cell.textL, cell.textR = xl + dd / 2, xr - S.boxPad
cell.hitL, cell.hitR = xl + dd / 2, xr
end
cell.textX, cell.textW = (cell.textL + cell.textR) / 2, cell.textR - cell.textL
left = math.min(left, c == 1 and xl or xl - dd / 2)
cells[i] = cell
end
return cells, left - S.pad, right, most * rowH / 2 + S.pad
end
SKILL.ROLLS = {
{ key = "roll_dice", label = "Roll Dice", cost = "D6", roll = "d6" },
{ key = "roll_firepower", label = "Roll Firepower", cost = "FP", roll = "firepower" },
{ key = "roll_injuries", label = "Roll Injuries", cost = "INJ", roll = "injury" },
{ key = "agility_test", label = "Agility Test", cost = "AT", roll = "agility" },
{ key = "falling_down", label = "Falling Down", cost = "FD", roll = "fall" },
{ key = "nerve_check", label = "Nerve Check", cost = "NC", roll = "nerve" },
{ key = "recovery_roll", label = "Recovery Test", cost = "RT", roll = "recovery" },
{ key = "out_of_action", label = "Out of Action", cost = "†", roll = "out", icon = "dice_out" },
}
function SKILL.special(status)
if (status or fighter.status) == "seriously_injured" then return "act_spsi" end
if status == nil and SKILL.off() then return SKILL.gearActs() and "act_spw" or "act_spsi" end
return "act_sp"
end
SKILL.SPECIALS = { act_sp = "actionsPanel_sp", act_spw = "actionsPanel_spw", act_spsi = "actionsPanel_spsi" }
SKILL.SPECIAL_ORDER = { "act_sp", "act_spw", "act_spsi" }
function SKILL.stillWorks(a)
return a.kind == "wargear" or a.kind == "ability" or a.type == "wyrd" or SKILL.keptInjured(a.key)
end
function SKILL.keptInjured(key)
for _, it in ipairs(SKILL.items()) do
if type(it.injured) == "table" and it.kind ~= "skill" and not (it.toggle and (fighter.switchedOff or {})[it.key]) then
for _, k in ipairs(it.injured) do if k == key then return true end end
end
end
return false
end
function SKILL.gearActs()
local _, acts = SKILL.split()
for _, a in ipairs(acts) do if SKILL.stillWorks(a) then return true end end
return SKILL.wyrdActs()
end
function SKILL.wyrdActs() return fighter.category == "wyrd" or SKILL.hasWyrd() end
function SKILL.specialList(prefix)
prefix = prefix or SKILL.special()
local _, acts = SKILL.split()
local list, spots, rows = {}, {}, math.max(1, LAY.popS.specialRows or 6)
for k, r in ipairs(SKILL.ROLLS) do list[k], spots[k] = r, { c = 1, r = k - 1, n = #SKILL.ROLLS } end
local group = {}
if prefix == "act_spsi" then return list, spots end
if SKILL.wyrdActs() then
for _, a in ipairs(ACTIONS) do if a.wyrd then group[#group + 1] = a end end
end
for _, a in ipairs(acts) do
if (prefix == "act_sp" or SKILL.stillWorks(a)) and SKILL.inStatus(a) then group[#group + 1] = a end
end
for i, a in ipairs(group) do
local c = math.floor((i - 1) / rows)
list[#list + 1] = a
spots[#list] = { c = 2 + c, r = (i - 1) % rows, n = math.min(rows, #group - c * rows) }
end
return list, spots
end
function SKILL.inStatus(a, status)
if type(a.statuses) ~= "table" then return true end
status = status or fighter.status
for _, s in ipairs(a.statuses) do if s == status then return true end end
return false
end
function SKILL.statusSig()
local _, acts = SKILL.split()
local t = {}
for _, a in ipairs(acts) do
if type(a.statuses) == "table" and SKILL.inStatus(a) then t[#t + 1] = a.key end
end
return table.concat(t, ",")
end
function SKILL.panels()
SKILL.builtStatus = SKILL.statusSig()
for prefix, id in pairs(SKILL.SPECIALS) do
if prefix == "act_spw" and not SKILL.gearActs() then
PANELS[prefix] = nil
else
local list, spots = SKILL.specialList(prefix)
PANELS[prefix] = { id = id, list = list, spots = spots, w = LAY.popS.actionW,
state = actionState, onClick = "onChooseAction", special = true }
end
end
end
function SKILL.entryInfo(prefix, i)
local P = PANELS[prefix]
local e = P and P.list[i]
if not e then return nil end
if prefix == "cond" then return trimText(e.desc) ~= "" and "condInfo_" .. i or nil end
local n = indexOf(ACTIONS, e.key)
if n and ACTIONS[n] == e then return trimText(e.desc) ~= "" and "actInfo_" .. n or nil end
if P.special and not e.roll then
for k, it in ipairs((SKILL.split())) do
if it.action and it.key == e.key then return trimText(it.desc) ~= "" and "skillInfo_" .. k or nil end
end
end
return nil
end
function SKILL.mindStats(prefix, i)
local P = prefix ~= "cond" and PANELS[prefix] or nil
local e = P and P.list[i]
return e ~= nil and (e.type == "wyrd" or e.type == "utility" or e.roll == "nerve")
end
function SKILL.action(key)
for _, a in ipairs((SKILL.specialList())) do
if a.key == key and not a.roll then return a end
end
end
function SKILL.tabs(prefix)
local P = PANELS[prefix]
if not (P and (P.status or P.special) and PANELS[SKILL.special()]) then return nil end
local cells, _, _, half = ui.panelLayout(prefix)
local r1 = -(LAY.sideX + halfDiag(LAY.sideD))
for i, sp in ipairs(P.spots) do if sp.c == 1 then r1 = cells[i].dx break end end
local w, gap, th = P.w, LAY.popS.entryGap, LAY.popS.tabH
local l2 = r1 - 2 * w - gap
return { active = P.special and 2 or 1, base = half,
{ xl = r1 - w, xr = r1 - th, side = 1 },
{ xl = l2 + th, xr = l2 + w, side = -1 } }
end
function ui.panelXml(prefix)
local P, S = PANELS[prefix], LAY.popS
local cells, left, right, half = ui.panelLayout(prefix)
local tabs = SKILL.tabs(prefix)
local top = tabs and tabs.base + S.tabH + S.pad or half
if tabs then
left = math.min(left, tabs[2].xl - S.tabH - S.pad)
right = math.max(right, tabs[1].xr + S.tabH)
end
local cx, cy = (left + right) / 2, (top - half) / 2
local b = S.border
local parts = {}
local function img(id, x, y, w, h, color, rot, image)
local size, art = nil, imgAttr(image)
if rot then size, art = ui.turned(w, image, "%.1f")
else size = string.format(' width="%.1f" height="%.1f"', w, h) end
parts[#parts + 1] = string.format(
'<Image%s offsetXY="%s"%s' ..
' color="%s"%s raycastTarget="false" />', id and string.format(' id="%s"', id) or "",
xyAttr(x - cx, y - cy), size, color, art)
end
local tipX = -(LAY.sideX + halfDiag(LAY.sideD))
local cover = COL.popupBg:sub(1, 7) .. "ff"
img(nil, (left + tipX) / 2, cy, tipX - left, top + half, cover)
local hdN = math.min(halfDiag(LAY.sideD), half)
img(nil, tipX + halfDiag(LAY.sideD) - hdN, 0, hdN * math.sqrt(2), hdN * math.sqrt(2), cover, true)
if tabs then
local th, bot = S.tabH, tabs.base
for t, name in ipairs({ "Generic", "Special" }) do
local T, on = tabs[t], t == tabs.active
local fill = on and COL.toggleOn or COL.toggleOff
local w, tip = T.xr - T.xl, T.side > 0 and T.xr or T.xl
local out, far = T.side, T.side > 0 and T.xl or T.xr
img(prefix .. "Tab_" .. t, (T.xl + T.xr) / 2, bot + th / 2, w, th, fill)
img(prefix .. "TabTip_" .. t, tip, bot, th * math.sqrt(2), th * math.sqrt(2), fill, true)
img(nil, tip, bot - th / 2, 2 * th, th, cover)
local k = b / 2 / math.sqrt(2)
parts[#parts + 1] = edgeLineXml((T.xl + T.xr) / 2 - cx, bot + th - b / 2 - cy, w, b, 0, COL.profileEdge)
.. edgeLineXml(far - out * b / 2 - cx, bot + th / 2 - cy, th, b, 90, COL.profileEdge)
.. edgeLineXml((T.xl + T.xr) / 2 + out * th / 2 - cx, bot + b / 2 - cy, w + th, b, 0, COL.profileEdge)
.. edgeLineXml(tip + out * (th / 2 - k) - cx, bot + th / 2 - k - cy, th * math.sqrt(2), b,
-45 * out, COL.profileEdge)
parts[#parts + 1] = textXml{ id = prefix .. "TabTxt_" .. t, x = (T.xl + T.xr) / 2 - cx,
y = bot + th / 2 - cy, w = w - 2 * S.boxPad, h = th, text = name,
color = on and COL.toggleTextOn or COL.actDimInk,
size = fitSize(name, w - 2 * S.boxPad, th, S.tabFont, true) }
parts[#parts + 1] = ui.hitXml{ id = prefix .. "TabBtn_" .. t, x = (T.xl + T.xr) / 2 - cx,
y = bot + th / 2 - cy, w = w, h = th, onClick = "onActionTab", tint = not on }
end
end
local arrowArt = (P.w == S.actionW and "arrow_action") or (P.w == S.entryW and "arrow_condition") or nil
if arrowArt and not hasAsset(arrowArt) then arrowArt = nil end
for i, e in ipairs(P.list) do
local c = cells[i]
local look = ui.entryLook(P, e)
local label, fill, ink = look.label, look.fill, look.ink
local side = c.dd / math.sqrt(2)
local right = c.dx > c.x
local farX = right and b / 2 or -b / 2
local lines = hasAsset("edge_line") and not arrowArt
if not (lines or arrowArt) then img(nil, c.x, c.y, c.w, c.h, COL.profileEdge) end
img(prefix .. "Bg_" .. i, c.x + farX, c.y, c.w - b, c.h - 2 * b, fill, nil, "hp_segment")
if lines then
parts[#parts + 1] = edgeFrameXml(c.x - cx, c.y - cy, c.w, c.h, b, COL.profileEdge, 0,
right and "right" or "left")
elseif not arrowArt then
img(nil, c.dx, c.y, side, side, COL.profileEdge, true)
end
img(prefix .. "Dia_" .. i, c.dx, c.y, side - 2 * b, side - 2 * b, fill, true)
if lines then parts[#parts + 1] = edgeFrameXml(c.dx - cx, c.y - cy, side, side, b, COL.profileEdge, 45) end
if arrowArt then
local flip = not right and hasAsset(arrowArt .. "_left")
parts[#parts + 1] = string.format('<Image offsetXY="%s" width="%.1f" height="%.1f"%s' ..
' image="%s" color="%s" raycastTarget="false" />',
xyAttr(c.x + (right and c.dd / 4 or -c.dd / 4) - cx, c.y - cy), c.w + c.dd / 2 + 2 * b, c.h + 2 * b,
(right or flip) and "" or ' rotation="0 0 180"', flip and arrowArt .. "_left" or arrowArt, COL.profileEdge)
end
if P.icon then
parts[#parts + 1] = iconXml{ id = prefix .. "Icon_" .. i, x = c.dx - cx, y = c.y - cy,
d = c.dd / 2 * (S.condIconPad or S.iconPad), icon = P.icon .. e.key, label = e.short,
labelSize = S.btnFont }
else
local d, cost = c.dd * S.costPad, SKILL.costOf(e)
local art = e.icon and hasAsset(e.icon)
parts[#parts + 1] = textXml{ id = prefix .. "Cost_" .. i, x = c.dx - cx, y = c.y - cy,
w = d, h = d, text = art and "" or cost, color = look.costInk,
size = fitSize(cost, d, d, S.valueFont, true) }
if art then
parts[#parts + 1] = string.format('<Image id="%sCostIcon_%d"' ..
' offsetXY="%s" width="%.1f" height="%.1f" image="%s" color="%s" raycastTarget="false" />',
prefix, i, xyAttr(c.dx - cx, c.y - cy), d, d, e.icon, statusDef("seriously_injured").color)
end
end
parts[#parts + 1] = textXml{ id = prefix .. "Txt_" .. i, x = c.textX - cx, y = c.y - cy,
w = c.textW, h = c.h, text = label, color = ink,
size = fitSize(label, c.textW, c.h, S.valueFont, true) }
local info = (SKILL.entryInfo(prefix, i) or SKILL.mindStats(prefix, i) or ACTIVATION.spender(e, P)) and true
parts[#parts + 1] = ui.hitXml{ id = prefix .. "_" .. i, x = (c.hitL + c.hitR) / 2 - cx, y = c.y - cy,
w = c.hitR - c.hitL, h = c.h, onClick = P.onClick, tint = true,
onEnter = info and "onInfoEnter" or nil, onExit = info and "onInfoExit" or nil }
end
return flyoutPanel(P.id, cx, right - left, top + half, table.concat(parts), cy)
end
end
local hasTrait
do
local known, count = {}, 0
function hasTrait(p, pattern)
local traits = tostring(p.traits or "")
local key = traits .. "\0" .. pattern
local hit = known[key]
if hit ~= nil then return hit end
hit = (("," .. traits .. ","):lower():find(",%s*" .. pattern .. "%s*,")) ~= nil
if count > 4000 then known, count = {}, 0 end
known[key], count = hit, count + 1
return hit
end
end
local TRAIT = RULES.traits
local function isMelee(p) return hasTrait(p, TRAIT.melee) end
local function hasRapidFire(p) return not isMelee(p) and hasTrait(p, TRAIT.rapidFire) end
local WEAPON_TYPES = {
gun = "R", heavy = "RH", sidearm = "RL", melee = "M", melee_heavy = "MH", grenade = "G",
}
local function weaponType(weapon)
local profiles = (weapon and weapon.profiles) or {}
local function any(test)
for _, p in ipairs(profiles) do if test(p) then return true end end
return false
end
local function dash(v) return tostring(v or "-"):match("^%s*%-?%s*$") ~= nil end
if any(function(p) return hasTrait(p, TRAIT.light) end) then return "sidearm" end
if any(isMelee) then
return any(function(p) return hasTrait(p, TRAIT.heavy) end) and "melee_heavy" or "melee"
end
if any(function(p) return dash(p.SR) and not dash(p.LR) end) then return "grenade" end
if any(function(p) return hasTrait(p, TRAIT.heavy) end) then return "heavy" end
return "gun"
end
local function showsCol(p, key)
if key == "Am" then return not isMelee(p) end
if key == "D" then
local v = trimText(p.D)
return v ~= "" and v ~= "-"
end
return true
end
local function weaponCols(weapon)
local profiles, shown = (weapon and weapon.profiles) or {}, {}
for i, col in ipairs(PROFILE_COLS) do
shown[i] = #profiles == 0
for _, p in ipairs(profiles) do shown[i] = shown[i] or showsCol(p, col.key) end
end
return shown
end
local function profileMode(p)
if fighter.status == "engaged" and hasTrait(p, TRAIT.light) then return 1 end
return hasRapidFire(p) and indexOf(PROFILE_MODES, p.mode) or 1
end
local function profileDown(p) return p.ammo == "out" or p.ammo == "jam" or p.ammo == "spent" end
local TRAIT_RULES = { stabbing = {}, aiming = {}, volley = {}, support = {}, supportBy = {}, longShot = {},
reroll = {}, woundReroll = {} }
do
local R = TRAIT_RULES
function R.number(p, name)
local n = ("," .. tostring(p.traits or "") .. ","):lower()
:match(",%s*" .. name .. "%s*%(%s*(%d+)%s*%)%s*,")
return tonumber(n)
end
function R.paired(p) return isMelee(p) and R.number(p, TRAIT.paired) or nil end
function R.lightFight(p)
return fighter.status == "engaged" and not isMelee(p) and hasTrait(p, TRAIT.light)
end
function R.aa(p)
if R.lightFight(p) then return nil end
return R.number(p, TRAIT.additional)
end
function R.aaOn(p)
if not R.aa(p) then return false end
local own = nil
for i = 1, weaponCount() do
local w = weaponAt(i)
for _, q in ipairs((w and w.profiles) or {}) do if q == p then own = w end end
end
for i = 1, weaponCount() do
local w = weaponAt(i)
if w and w ~= own then
for _, q in ipairs(w.profiles or {}) do if isMelee(q) then return true end end
end
end
return false
end
function R.extra(p) return isMelee(p) and R.number(p, TRAIT.additional) or nil end
function R.aaCharge(p) return isMelee(p) and R.aaOn(p) and R.number(p, TRAIT.additional) or nil end
function R.stab(p)
if not isMelee(p) then return 0 end
local own, skill = hasTrait(p, TRAIT.backstab), #SKILL.with("backstab") > 0
return (own and 1 or 0) + (skill and 1 or 0)
end
function R.backstab(p) return R.stab(p) > 0 end
function R.combi(p) return not isMelee(p) and hasTrait(p, TRAIT.combi) end
function R.extraShots(p) return not isMelee(p) and R.aaOn(p) and R.aa(p) or nil end
function R.limited(p)
return not isMelee(p) and (hasTrait(p, TRAIT.limited) or hasTrait(p, TRAIT.singleShot))
end
function R.steps(p)
local s = { "charge" }
if R.paired(p) then s[#s + 1] = "paired" else s[#s + 1] = "plain" end
if R.extra(p) then s[#s + 1] = "extra" end
return s
end
function R.step(p, v)
if p.sucker then return 1 end
if v == nil then v = p.attacks end
local n = tonumber(v)
if n then return math.max(1, math.floor(n)) end
v = tostring(v or ""):lower():gsub("%s", "")
if (v == "paired" or v == "a+n") and R.paired(p) then return "paired" end
if (v == "plain" or v == "a") and not R.paired(p) then return "plain" end
if (v == "extra" or v == "xn") and R.extra(p) then return "extra" end
return "charge"
end
function R.combiUp(w, skip)
local n = 0
for _, q in ipairs((w and w.profiles) or {}) do
if q ~= skip and R.combi(q) and not profileDown(q) then n = n + 1 end
end
return n
end
function R.held(w, p)
local v = R.volley[w]
return v ~= nil and R.combi(p) and not v.fired[p]
end
function R.fire(w, p, combi)
if not combi or fighter.activation ~= "active" then return end
if R.held(w, p) then R.volley[w].fired[p] = true return end
R.volley[w] = { fired = { [p] = true }, aimed = (R.aiming[w] and R.canAim(p)) or nil }
end
function R.ammoState(w, p)
if p.ammo == "combi" then
return (R.combi(p) and (R.combiUp(w) >= 2 or R.held(w, p))) and "combi" or "fine"
end
if p.ammo == "extra" then return R.extraShots(p) and "extra" or "fine" end
return p.ammo or "fine"
end
function R.ammoNext(w, p, right)
local now = R.ammoState(w, p)
local down = R.limited(p) and "spent" or (right and "jam" or "out")
if now == down then
if R.combi(p) and not right and R.combiUp(w, p) >= 1 then return "combi" end
if R.extraShots(p) and not right then return "extra" end
return "fine"
end
if (now == "combi" or now == "extra") and not right then return "fine" end
return down
end
function R.empties()
local out = {}
for i = 1, weaponCount() do
local w = weaponAt(i)
for pi, p in ipairs((w and w.profiles) or {}) do
if R.ammoState(w, p) == "out" then out[#out + 1] = { i = i, pi = pi, w = w, p = p } end
end
end
return out
end
RULES.follow(function() R.accIndex, R.names = nil, {} end)
function R.accessory(name)
local function key(s) return (tostring(s):lower():gsub("[^%w]", "")) end
if not R.accIndex then
R.accIndex = {}
for _, d in ipairs(RULES.accessories) do
for _, a in ipairs(type(d.aka) == "table" and d.aka or {}) do R.accIndex[key(a)] = d end
end
for _, d in ipairs(RULES.accessories) do R.accIndex[key(d.name)] = d end
end
return R.accIndex[key(name)]
end
function R.named(w)
local full = trimText(w and w.name or "")
local got = R.names[full]
if not got then
local acc = {}
local name = full:gsub("%s*%(([^()]*)%)", function(inside)
local keep, found = {}, false
for each in (inside .. ","):gmatch("([^,]*),") do
local item = trimText(each)
local d = R.accessory(item)
if d then
acc[#acc + 1], found = { name = SKILL.title(item), def = d }, true
elseif item ~= "" then
keep[#keep + 1] = item
end
end
if not found then return nil end
return #keep > 0 and " (" .. table.concat(keep, ", ") .. ")" or ""
end)
got = { name = trimText(name), acc = acc }
R.names[full] = got
end
return got.name, got.acc
end
function SKILL.carried()
local set = {}
for _, ws in ipairs({ fighter.weapons or {}, fighter.moreWeapons or {} }) do
for _, w in ipairs(ws) do
local _, acc = R.named(w)
for _, a in ipairs(acc or {}) do set[a.def] = true end
end
end
return function(name)
local d = R.accessory(name)
return d ~= nil and set[d] == true
end
end
function R.chems(w)
local out = {}
if type(w) ~= "table" then return out end
for _, a in ipairs(select(2, R.named(w))) do
if a.def.chem then
local key = SKILL.key(a.def.name)
out[#out + 1] = { key = key, name = a.name, def = a.def, on = type(w.chems) == "table" and w.chems[key] == true }
end
end
return out
end
function R.chemTraits(w)
local line = ""
for _, c in ipairs(w and R.chems(w) or {}) do
if c.on and type(c.def.trait) == "string" then line = line .. "," .. c.def.trait end
end
return line
end
function R.chemPlan(w, p)
local out = nil
for _, c in ipairs(w and R.chems(w) or {}) do
local d = c.def
if c.on then
for _, f in ipairs({ "injured", "wounded" }) do
if type(d[f]) == "table" then
out = out or {}
out[f] = { stat = d[f].stat, condition = d[f].condition, name = c.name }
end
end
if type(d.explode) == "table" then
local q = {}
for k, v in pairs(d.explode) do q[k] = tostring(v) end
local n = R.toxin(p) or 3
q.traits = (q.traits or ""):gsub("([Tt]oxin)(%s*)$", "%1 (" .. n .. "+)")
:gsub("([Tt]oxin)(%s*),", "%1 (" .. n .. "+),")
out = out or {}
out.explode = { profile = q, name = c.name }
end
end
end
return out
end
function R.name(w)
local name = R.named(w)
return name ~= "" and name or "Weapon"
end
R.hitMax = 9
function R.hit(w)
local n = math.floor(tonumber(w and w.hit) or 0)
return math.max(-R.hitMax, math.min(R.hitMax, n))
end
function R.wound(w)
local n = math.floor(tonumber(w and w.wound) or 0)
return math.max(-R.hitMax, math.min(R.hitMax, n))
end
function R.shownHit(w, p)
if p and R.independent(p) then return 0, false, nil end
local n, combi = R.hit(w), false
for _, q in ipairs((w and w.profiles) or {}) do
if R.ammoState(w, q) == "combi" then n, combi = n - 1, true break end
end
if R.aiming[w] then n, combi = n + R.aimHit(w), false end
local support = p and isMelee(p) and w and R.support[w] or nil
n = n + (support or 0)
if p and R.longShot[p] then n = n + (select(3, R.marksman(p)) or 0) end
n = n + R.jumpHit(p, w)
n = n + R.stimmHit()
return math.max(-R.hitMax, math.min(R.hitMax, n)), combi, support
end
function R.stimmHit()
local n, by = 0, nil
for _, it in ipairs(SKILL.dosed()) do
local h = math.floor(tonumber(it.stimm.hit) or 0)
if h ~= 0 then n, by = n + h, by or it end
end
return n, by
end
function R.jumpHit(p, w)
local b = ACTIVATION.jumping()
if not b then return 0 end
if not (ACTIVATION.charged() or (p and R.charging(p, w))) then return 0 end
return math.floor(tonumber((b.charge or {}).hit) or 0)
end
function R.canAim(p)
return not isMelee(p) and not hasTrait(p, TRAIT.heavy) and not R.template(p) and not R.independent(p)
end
function R.aimHit(w)
local n = 1
for _, it in ipairs(SKILL.with("aimed")) do n = math.max(n, math.floor(tonumber(it.aimed) or 1)) end
return math.max(n, R.sight(w) or 1)
end
function R.sight(w, name)
local best = nil
for _, a in ipairs(select(2, R.named(w))) do
local n = math.floor(tonumber(a.def.aimed) or 0)
if n > 0 and (name == nil or R.accessory(name) == a.def) then best = math.max(best or 0, n) end
end
return best
end
function R.mayAim(w, p)
if not R.canAim(p) then return false end
if fighter.activation ~= "active" or fighter.status == "engaged" or R.held(w, p) then return true end
return not fighter.usedActions.dash and #(fighter.shots or {}) == 0
end
function R.attackAction(w, p)
local key = R.fightsWith(p) and "fight" or hasTrait(p, TRAIT.heavy) and "braced_shot"
or (R.aiming[w] and R.canAim(p)) and "aimed_shot" or "shoot"
local volley = R.held(w, p) and R.ammoState(w, p) == "combi"
local _, free = R.shot(w, p)
return key, (R.aaOn(p) or volley or free) and 0 or nil, free
end
function R.usable(p, w)
if R.multi and not R.spreads(p) then return false end
local back = ACTIVATION.back
if back and back.state == "armed" then
return R.fightReady(p) and (not back.extra or R.aa(p) ~= nil)
end
if back and back.state == "striking" then return false end
if fighter.status == "seriously_injured" then return false end
if w and w.fromWyrd then
if not ACTIVATION.wyrdCan() then return false end
elseif w and (w.fromKind == "skill" or w.needs) and SKILL.off() then
return false
end
if fighter.status == "engaged" then
return R.fightReady(p) and R.fightUsable(w, p)
end
if isMelee(p) then return false end
return not w or (R.shot(w, p)) == true
end
function R.hitStat(p)
if isMelee(p) or (fighter.status == "engaged" and hasTrait(p, TRAIT.light)) then return "WS" end
return "BS"
end
function R.blocked(w)
if not (w and w.profiles and #w.profiles > 0) then return false end
for _, p in ipairs(w.profiles) do
if R.usable(p, w) then return false end
end
return true
end
R.VOLLEY_SHADE = 0.3
function R.glow(w)
if R.flammable(w) then return COL.wyrdInk end
if R.blocked(w) then return COL.weaponBlocked end
for _, p in ipairs((w and w.profiles) or {}) do
if R.held(w, p) and R.ammoState(w, p) == "combi" and R.usable(p, w) then
return mixColor(COL.ammoCombi:sub(1, 7) .. "ff", "#000000ff", R.VOLLEY_SHADE)
end
end
return nil
end
function R.independent(p)
if not p or isMelee(p) or not hasTrait(p, TRAIT.independent) then return nil end
return clamp(math.floor(tonumber(CFG.independentBS) or 4), 2, 6)
end
function R.assault(p)
if isMelee(p) then return false end
return hasTrait(p, TRAIT.assault) or (not hasTrait(p, TRAIT.heavy) and #SKILL.with("hipShooting") > 0)
end
function R.shoots()
local n = 1
for _, it in ipairs(SKILL.with("shoots")) do n = math.max(n, math.floor(tonumber(it.shoots) or 1)) end
return n
end
function R.gunfight()
if #SKILL.with("gunfighter") == 0 then return false end
for i = 1, weaponCount() do
if (weaponAt(i) or {}).gunfight then return true end
end
return false
end
function R.shot(w, p)
if fighter.activation ~= "active" or fighter.status == "engaged" or isMelee(p) then return true end
if R.independent(p) then return true, "independent" end
if R.aaOn(p) or (R.held(w, p) and R.ammoState(w, p) == "combi") then return true end
local plain = not hasTrait(p, TRAIT.heavy) and not R.aiming[w]
if ACTIVATION.armBlocks(hasTrait(p, TRAIT.heavy) and "braced_shot" or plain and "shoot" or "aimed_shot") then
return false
end
local dashed = fighter.usedActions.dash == true
if plain and hasTrait(p, TRAIT.light) and not w.gunfight and R.gunfight() then return true, "gunfighter" end
if plain and hasTrait(p, TRAIT.light) and fighter.danceReady and #SKILL.with("letsDance") > 0 then
return true, "dance"
end
if plain and dashed and not fighter.assaulted and R.assault(p) then return true, "assault" end
if dashed then return false end
local shots = fighter.shots or {}
if #shots == 0 then return true end
if not plain or #shots >= R.shoots() then return false end
if fighter.actionsLeft <= 0 and (tonumber(fighter.shotsPaid) or 0) <= 0 then return false end
for _, key in ipairs(shots) do
if key ~= "shoot" then return false end
end
return true
end
function R.marksman(p)
if isMelee(p) or fighter.status == "engaged" then return nil end
local n = 0
for _, it in ipairs(SKILL.with("marksman")) do
n = math.max(n, it.marksman == true and 1 or tonumber(it.marksman) or 0)
end
if n <= 0 then return nil end
local function inches(key)
local t = R.parts(R.adjust(key, p[key] or "-", R.adjSteps(p, key)))
if not t or t.token then return nil end
return t.dash and 0 or t.num
end
local sr, lr = inches("SR"), inches("LR")
if not (sr and lr and lr > sr) then return nil end
return sr, lr, n
end
function R.slot(w)
for i = 1, weaponCount() do
if weaponAt(i) == w then return i end
end
return nil
end
function R.fightsWith(p)
return isMelee(p) or (fighter.status == "engaged" and hasTrait(p, TRAIT.light))
end
function R.fightReady(p)
if R.mountBlocked(p) then return false end
return isMelee(p) or (hasTrait(p, TRAIT.light) and not profileDown(p))
end
function R.mountBlocked(p)
if not (isMelee(p) and hasTrait(p, TRAIT.heavy)) then return false end
if (TRAIT.lance and hasTrait(p, TRAIT.lance)) or (TRAIT.driveBy and hasTrait(p, TRAIT.driveBy)) then return false end
local tags = ACTIVATION.tags()
for _, t in ipairs(type(CFG.mountedHeavy) == "table" and CFG.mountedHeavy or {}) do
if tags[tostring(t):lower()] then return true end
end
return false
end
function R.fightProfiles(w)
local out = {}
for _, p in ipairs((w and w.profiles) or {}) do
if (isMelee(p) or hasTrait(p, TRAIT.light)) and not R.mountBlocked(p) then out[#out + 1] = p end
end
return out
end
function R.aaWeapon(w)
for _, p in ipairs((w and w.profiles) or {}) do
if isMelee(p) and R.number(p, TRAIT.additional) then return true end
end
return false
end
function R.declarable(w, melee)
if type(w) ~= "table" or w.sucker or R.aaWeapon(w) then return false end
for _, p in ipairs(R.fightProfiles(w)) do
if not melee or isMelee(p) then return true end
end
return false
end
function R.canSecond(w)
if not R.declarable(w) then return false end
for _, p in ipairs(R.fightProfiles(w)) do
if not hasTrait(p, TRAIT.heavy) and not R.paired(p) then return true end
end
return false
end
function R.allowsSecond(w, biceps)
if not w then return true end
local paired, heavy = true, true
for _, p in ipairs(R.fightProfiles(w)) do
paired = paired and R.paired(p) ~= nil
heavy = heavy and hasTrait(p, TRAIT.heavy)
end
if biceps == nil then biceps = #SKILL.with("biceps") > 0 end
return not paired and not (heavy and not biceps)
end
function R.declared(role)
for i = 1, weaponCount() do
local w = weaponAt(i)
if w and w.role == role then return w, i end
end
return nil
end
function R.roleScore(w)
local best = nil
for _, p in ipairs(R.fightProfiles(w)) do
local s = tostring(p.S or ""):gsub("%s", "")
local sv = tonumber(s:match("^[Ss]([%+%-]%d+)$") or (s:upper() == "S" and "0") or "")
sv = sv or ((tonumber(s) or 3) - 3)
local ap = math.abs(tonumber((tostring(p.AP or ""):gsub("%s", ""))) or 0)
local d = tonumber((tostring(p.D or ""):gsub("%s", ""))) or 1
local n = sv + ap + 2 * d + (isMelee(p) and 0 or -2) + (hasTrait(p, TRAIT.parry) and 0.5 or 0)
best = math.max(best or n, n)
end
return best or -99
end
function R.roles()
local list, prim, sec = R.allWeapons(fighter), nil, nil
for _, w in ipairs(list) do
if w.role == "primary" and R.declarable(w) and not prim then prim = w
elseif w.role == "secondary" and R.canSecond(w) and not sec then sec = w
else w.role = nil end
end
local function pick(test)
local best, score = nil, nil
for _, w in ipairs(list) do
if not w.role and test(w) then
local n = R.roleScore(w)
if not best or n > score then best, score = w, n end
end
end
return best
end
if not prim then
prim = pick(function(w) return R.declarable(w, true) and not R.canSecond(w) end)
or pick(function(w) return R.declarable(w, true) end)
or sec
or pick(function(w) return R.declarable(w) end)
if prim == sec then sec = nil end
if prim then prim.role = "primary" end
end
if sec and not R.allowsSecond(prim) then sec.role, sec = nil, nil end
if not sec and not fighter.rolesChosen and R.allowsSecond(prim) then
sec = pick(function(w) return R.declarable(w, true) and R.canSecond(w) end)
or pick(function(w) return R.canSecond(w) end)
if sec then sec.role = "secondary" end
end
for _, w in ipairs(list) do
if w.role ~= "primary" or not R.declarable(w, true) then w.perfect, w.knockout = nil, nil end
end
end
function R.allWeapons(f)
local all = {}
for _, list in ipairs({ f.weapons or {}, f.moreWeapons or {} }) do
for i = 1, #list do if type(list[i]) == "table" then all[#all + 1] = list[i] end end
end
return all
end
function R.keepRoles(f, old)
if type(old) ~= "table" or old == f or old.name ~= f.name then return end
local chem = {}
for _, w in ipairs(R.allWeapons(old)) do
if type(w.chems) == "table" then chem[tostring(w.name or "")] = w.chems end
end
for _, w in ipairs(R.allWeapons(f)) do
local c = chem[tostring(w.name or "")]
if w.chems == nil and c then
w.chems = {}
for k, v in pairs(c) do w.chems[k] = v end
end
end
if not old.rolesChosen then return end
f.rolesChosen = true
local had = {}
for _, w in ipairs(R.allWeapons(old)) do
if w.role then
local k = tostring(w.name or "")
had[k] = had[k] or {}
table.insert(had[k], { role = w.role, perfect = w.perfect, knockout = w.knockout })
end
end
for _, w in ipairs(R.allWeapons(f)) do
local k = tostring(w.name or "")
if not w.role and had[k] and #had[k] > 0 then
local r = table.remove(had[k], 1)
w.role, w.perfect, w.knockout = r.role, r.perfect, r.knockout
end
end
end
function R.roleLocked()
local st = fighter.activation == "active" and fighter.fight
return (st and (st.primary or st.secondary)) and true or false
end
function R.defending()
return fighter.status == "engaged" and fighter.activation ~= "active"
end
function R.switchRole(slot)
local w = weaponAt(slot)
if fighter.status ~= "engaged" or R.roleLocked() or not R.declarable(w) then return false end
local prim, sec = R.declared("primary"), R.declared("secondary")
local ps, ko = R.perfectWS() ~= nil, R.knockoutNeed() ~= nil
if (ps or ko) and R.declarable(w, true) and not R.defending() then
if w.role == "primary" and (w.perfect or w.knockout) then
if w.perfect and ko then w.perfect, w.knockout = nil, true
else w.perfect, w.knockout = nil, nil end
fighter.rolesChosen = true
R.roles()
return true
end
if w.role == "secondary" or (w.role == "primary" and not sec) then
if w.role == "secondary" then
w.role = "primary"
if prim and prim ~= w then
prim.perfect, prim.knockout = nil, nil
prim.role = (R.canSecond(prim) and R.allowsSecond(w)) and "secondary" or nil
end
end
if ps then w.perfect = true else w.knockout = true end
fighter.rolesChosen = true
R.roles()
return true
end
end
if w.role == "primary" then
if not sec or R.defending() then return false end
sec.role, w.role = "primary", nil
if R.canSecond(w) and R.allowsSecond(sec) then w.role = "secondary" end
elseif w.role == "secondary" or R.defending() or not (R.canSecond(w) and R.allowsSecond(prim)) then
if w.role ~= "secondary" and sec then sec.role = nil end
w.role = "primary"
if prim and prim ~= w then
prim.role = (R.canSecond(prim) and R.allowsSecond(w)) and "secondary" or nil
end
else
if sec then sec.role = nil end
w.role = "secondary"
end
fighter.rolesChosen = true
R.roles()
return true
end
function R.roleShown(w) return R.declarable(w) or R.aaWeapon(w) end
function R.roleLabel(w)
if type(w) ~= "table" or fighter.status ~= "engaged" then return nil end
if w.role == "primary" then return R.perfect(w) and "PS" or R.knockout(w) and "KO" or "PRI" end
if R.defending() then return nil end
if w.role == "secondary" then return "SEC" end
if R.aaWeapon(w) and R.declared("primary") then return "AA" end
return nil
end
function R.perfectWS()
local n = nil
for _, it in ipairs(SKILL.with("perfectStrike")) do
local v = tonumber(it.perfectStrike)
if v then n = math.min(n or v, v) end
end
return n
end
function R.perfect(w)
if type(w) ~= "table" or not w.perfect or w.role ~= "primary" or not R.perfectWS() then return false end
if fighter.activation ~= "active" then return false end
return not (fighter.fight or {}).perfectDone
end
function R.knockoutNeed()
local n = nil
for _, it in ipairs(SKILL.with("knockout")) do
local v = tonumber(it.knockout)
if v then n = math.min(n or v, v) end
end
return n
end
function R.knockout(w)
if type(w) ~= "table" or not w.knockout or w.role ~= "primary" or not R.knockoutNeed() then return false end
if fighter.activation ~= "active" then return false end
return not (fighter.fight or {}).perfectDone
end
function R.secondaryOk(w, p)
if type(w) ~= "table" or w.role ~= "secondary" then return false end
local st = fighter.fight or {}
if st.secondary then return false end
local prim = R.declared("primary")
if R.perfect(prim) or R.knockout(prim) then return false end
if R.aa(p) then return false end
if hasTrait(p, TRAIT.heavy) or R.paired(p) then return false end
if st.primary then
return not st.paired and (not st.heavy or #SKILL.with("biceps") > 0)
end
return R.allowsSecond((R.declared("primary")))
end
function R.fightUsable(w, p)
if fighter.activation ~= "active" or not w then return true end
local st = fighter.fight or {}
if st.sucker then return false end
if w.sucker then
return not (st.done or st.primary or st.secondary or next(st.extra or {}))
end
if R.aa(p) then return not (st.extra or {})[R.slot(w)] end
if st.done then return false end
if w.role == "primary" then return not st.primary end
return R.secondaryOk(w, p)
end
function R.fought(w, p)
if fighter.activation ~= "active" or not R.fightsWith(p) then return end
fighter.danceReady = true
local slot = R.slot(w)
if not slot then return end
local st = fighter.fight or { round = 1 }
fighter.fight = st
if w.sucker then
st.sucker, st.done = slot, true
return
end
if R.aa(p) then
st.extra = st.extra or {}
st.extra[slot] = true
elseif w.role == "primary" and not st.primary then
st.primary, st.heavy = slot, hasTrait(p, TRAIT.heavy) or nil
st.paired, st.charged = R.paired(p) and true or nil, R.charging(p, w) or nil
st.perfect = (R.perfect(w) or R.knockout(w)) and isMelee(p) or nil
elseif w.role == "secondary" and not st.secondary then
st.secondary = slot
end
R.roundOver()
end
function R.roundOver()
local st = fighter.fight
if not st or st.done or not (st.primary or st.secondary) then return end
local left = false
for i = 1, weaponCount() do
local w = weaponAt(i)
for _, q in ipairs((w or {}).profiles or {}) do
if R.fightsWith(q) and R.fightReady(q) and not R.aa(q) then
left = left or (w.role == "primary" and not st.primary) or R.secondaryOk(w, q)
end
end
end
if left then return end
if st.round == 1 and fighter.status == "engaged" and #SKILL.with("rainOfBlows") > 0 then
fighter.fight = { round = 2, perfectDone = st.perfect }
chat(string.format("%s fights on -- Rain Of Blows: a second round", fighter.name), rgbOf(COL.valueUp))
else
st.done = true
end
end
function R.opening(w, p)
local own = nil
if not ACTIVATION.charged() then own = R.paired(p) and "paired" or "plain" end
if R.number(p, TRAIT.additional) then return own end
if isMelee(p) and (R.perfect(w) or R.knockout(w)) then return 1 end
if fighter.activation ~= "active" then
return #SKILL.with("counterAttack") > 0 and 2 or 1
end
if not R.secondaryOk(w, p) then return own end
if hasTrait(p, TRAIT.light) then return 1 end
local n = 1
for _, it in ipairs(SKILL.with("secondary")) do
n = math.max(n, math.floor(tonumber(it.secondary) or 1))
end
return n
end
function R.endFight()
fighter.fight, fighter.freeStrike = nil, nil
for i = 1, weaponCount() do
if weaponAt(i) then weaponAt(i).fought = nil end
end
ui.drawStats()
TRAIT_RULES.drawWeapons()
end
function R.melee(w)
for _, p in ipairs((w and w.profiles) or {}) do
if isMelee(p) then return true end
end
return false
end
function R.flammable(w)
local wy = fighter.wyrd
return type(wy) == "table" and wy.choosing == true and wy.power ~= nil and R.melee(w)
end
function R.warpL(p)
local n = 0
if not isMelee(p) then return n end
for _, it in ipairs(SKILL.with("meleeL")) do
if SKILL.live(it) then n = n + (tonumber(it.meleeL) or 0) end
end
return n
end
function R.blows(p)
local n = 0
if not isMelee(p) then return n end
for _, it in ipairs(SKILL.with("meleeS")) do
for trait, add in pairs(it.meleeS) do
if TRAIT[trait] and hasTrait(p, TRAIT[trait]) then n = n + (tonumber(add) or 0) end
end
end
return n
end
R.ADJ = {
SR = { min = 0, tokens = false }, LR = { min = 0, tokens = false },
S = { min = 1 }, AP = { lower = true, mod = true }, L = { min = 0 },
D = { min = 0 }, Am = { lower = true, min = 2, max = 6 },
}
function R.parts(v)
local s = trimText(v)
if s == "" or s == "-" then return { dash = true } end
local sign, n, rest = s:match("^([%+%-]?)(%d+)(.*)$")
if n then return { num = tonumber(n) * (sign == "-" and -1 or 1), suffix = rest } end
local tok, sg, m = s:match("^(%a%w*)%s*([%+%-])%s*(%d+)$")
if tok then return { token = tok, num = tonumber(m) * (sg == "-" and -1 or 1) } end
tok = s:match("^(%a%w*)$")
if tok then return { token = tok, num = 0 } end
return nil
end
function R.adjustable(p, key)
local a, v = R.ADJ[key], R.parts(p[key])
if not (a and v) then return false end
if v.dash then return a.mod == true end
return not (v.token and a.tokens == false)
end
function R.adjust(key, v, steps)
local a, t = R.ADJ[key], R.parts(v)
if not (a and t) or steps == 0 or (t.dash and not a.mod) or (t.token and a.tokens == false) then
return tostring(v or "-")
end
local n = (t.num or 0) + steps * (a.lower and -1 or 1)
if not t.token then n = math.max(a.min or -math.huge, math.min(a.max or math.huge, n)) end
if t.token then return t.token .. (n > 0 and "+" .. n or n < 0 and tostring(n) or "") end
if a.mod or t.dash then return n == 0 and "-" or string.format("%+d", n) end
return tostring(n) .. (t.suffix or "")
end
function R.adjSteps(p, key) return math.floor(tonumber(p.adj and p.adj[key]) or 0) end
function R.value(w, p, key)
if key == "Hit" and R.template(p) then return "-", COL.popupText end
if key == "Hit" and R.independent(p) then return "-", COL.popupText end
if key == "Wnd" then
if not TRAIT_RULES.woundRolls(p) then return "-", COL.popupText end
local n = R.wound(w)
return (n < 0 and "" or "+") .. n, n > 0 and COL.valueUp or n < 0 and COL.valueMod or COL.popupText
end
if key == "Hit" then
local n, combi, support = R.shownHit(w, p)
local col = n > 0 and COL.valueUp or (combi and COL.valueBoth)
or (n < 0 and COL.valueMod) or (support and COL.valueBoth) or COL.popupText
return (n < 0 and "" or "+") .. n, col
end
local steps = R.adjSteps(p, key)
local v = R.adjust(key, p[key] or "-", steps)
if trimText(v) == "" then v = "-" end
if key == "SR" or key == "LR" then
local reach = R.reach(w, p)
local n = reach > 0 and tonumber(tostring(v):match('^%s*(%d+%.?%d*)%s*"?%s*$')) or nil
if n then return tostring(n + reach) .. '"', COL.valueUp end
end
local warp = key == "L" and R.warpL(p) or 0
if warp ~= 0 and tonumber(v) then return tostring(math.max(0, tonumber(v) + warp)), COL.wyrdInk end
local more = key == "S" and (R.stabbing[w] and R.stab(p) or 0) + R.blows(p) + R.lance(p, w) + R.bull(p, w)
+ R.goliath(p, w) + R.jumpS(p, w) or 0
local function ink(up)
if not (up or steps < 0) then
return (key == "SR" or key == "LR") and R.marksman(p) and COL.marksman or COL.popupText
end
return STAT.color(up, steps < 0)
end
if more <= 0 then return v, ink(steps > 0) end
local n = tonumber(v)
if n then return tostring(math.min(10, n + more)), ink(true) end
local base, sign, m = v:match("^%s*(%a+)%s*([%+%-]?)%s*(%d*)%s*$")
if not base then return v, ink(steps > 0) end
local k = (tonumber(m) or 0) * (sign == "-" and -1 or 1) + more
return base .. (k > 0 and "+" .. k or k < 0 and tostring(k) or ""), ink(true)
end
function R.reach(w, p)
if isMelee(p) or weaponType(w) ~= "grenade" then return 0 end
local n = 0
for _, it in ipairs(SKILL.with("grenadeRange")) do n = n + (tonumber(it.grenadeRange) or 0) end
return n
end
function R.strength(w, p)
local t = R.parts(R.value(w, p, "S"))
if not t or t.dash then return nil end
if t.token then
if t.token:upper() ~= "S" then return nil end
local s = statNumber("S")
return s and math.max(1, s + t.num) or nil
end
return math.max(1, t.num)
end
function R.noAp(w, p)
local t = R.parts(R.value(w, p, "AP"))
return t ~= nil and (t.dash == true or t.num == 0)
end
function R.apOf(w, p)
local t = R.parts(R.value(w, p, "AP"))
return t and t.num and not t.token and t.num < 0 and -t.num or 0
end
function R.toxin(p)
local n = ("," .. tostring(p.traits or "") .. ","):lower()
:match(",%s*" .. TRAIT.toxin .. "%s*%(%s*(%d+)%s*%+?%s*%)%s*,")
return tonumber(n)
end
R.RANGE_SIGN = "↔"
function R.rangeView(w, p, g)
local S = LAY.popS
local a, b = indexOf(PROFILE_COLS, "SR"), indexOf(PROFILE_COLS, "LR")
if isMelee(p) or not (a and b and g.shown[a] and g.shown[b]) then return nil end
local function half(ci, key)
local val = R.value(w, p, key)
return textWidth(val, fitSize(val, g.need[ci], g.hd, S.valueFont, true), true) / 2
end
local l, r = g.colX[a] + half(a, "SR"), g.colX[b] - half(b, "LR")
local room = math.max(1, r - l)
return { on = R.marksman(p) ~= nil, x = (l + r) / 2 - g.boxW / 2, w = room,
size = math.max(1, fitSize(R.RANGE_SIGN, room, g.hd, S.valueFont, true)) }
end
function R.rapidFire(p)
if not hasRapidFire(p) or R.lightFight(p) then return nil end
return tonumber(("," .. tostring(p.traits or "") .. ","):lower():match(",%s*rapid fire%s*%(%s*(%d+)")) or 1
end
function R.ammoNeed(p)
if isMelee(p) then return nil end
local n = ("," .. tostring(p.traits or "") .. ","):lower()
:match(",%s*" .. TRAIT.ammo .. "%s*%(%s*(%d+)%s*%+?%s*%)%s*,")
n = tonumber(n or tostring(p.Am or ""):match("^%s*(%d)%s*%+?%s*$"))
local steps = R.adjSteps(p, "Am")
if n and steps ~= 0 then n = math.max(2, math.min(6, n - steps)) end
return n
end
function R.scarce(p)
if isMelee(p) or not TRAIT.scarce then return nil end
return tonumber((("," .. tostring(p.traits or "") .. ","):lower()
:match(",%s*" .. TRAIT.scarce .. "%s*%(%s*(%d+)%s*%+?%s*%)%s*,")))
end
function R.reliable(p)
return hasTrait(p, TRAIT.reliable) or (R.harness(p) or ""):lower():match("^" .. TRAIT.reliable .. "$") ~= nil
end
function R.harness(p)
if type(p) ~= "table" or isMelee(p) then return nil end
if hasTrait(p, TRAIT.light) then
for _, it in ipairs(SKILL.with("lightTrait")) do
local t = tostring(it.lightTrait)
if not hasTrait(p, (t:lower():gsub("%p", "%%%0"))) then return t end
end
end
return (R.savant(p))
end
function R.weaponOf(p)
for _, w in ipairs(R.allWeapons(fighter)) do
for _, q in ipairs(w.profiles or {}) do if q == p then return w end end
end
return nil
end
function R.savant(p, w)
if type(p) ~= "table" or isMelee(p) or not (R.ammoNeed(p) or hasRapidFire(p)) then return nil end
w = w or R.weaponOf(p)
local name = tostring(w and w.name or ""):lower()
for _, it in ipairs(SKILL.with("shotgun")) do
local s = type(it.shotgun) == "table" and it.shotgun or {}
if name:find(tostring(s.name or "shotgun"):lower(), 1, true) then
local t = tostring(s.trait or TRAIT.reliable)
if not hasTrait(p, (t:lower():gsub("%p", "%%%0"))) then return t, it end
return nil, it
end
end
return nil
end
function R.savantCover(w)
local name = tostring(w and w.name or ""):lower()
for _, it in ipairs(SKILL.with("shotgun")) do
local s = type(it.shotgun) == "table" and it.shotgun or {}
if name:find(tostring(s.name or "shotgun"):lower(), 1, true) and tonumber(s.coverLess) then
return tonumber(s.coverLess), it
end
end
return nil
end
function R.reliableReady(p) return R.reliable(p) and not p.reliableUsed end
function R.numbers(line, pattern)
local out = {}
for t in (tostring(line or "") .. ","):gmatch("([^,]*),") do
local n = trimText(t):lower():match("^" .. pattern .. "%s*%(%s*(%d+)%s*%+?%s*%)$")
if n then out[#out + 1] = tonumber(n) end
end
return out
end
function R.lowest(line, pattern)
local best = nil
for _, n in ipairs(pattern and R.numbers(line, pattern) or {}) do best = math.min(best or n, n) end
return best
end
function R.shock(p)
if not TRAIT.shock then return nil end
return R.lowest(p.traits, TRAIT.shock) or (hasTrait(p, TRAIT.shock) and 6) or nil
end
function R.knockback(p, w)
if not TRAIT.knockback then return nil end
local gained = R.bullTrait(p, w)
if gained then return R.lowest(gained, TRAIT.knockback) or 6 end
return R.lowest(p.traits, TRAIT.knockback) or (hasTrait(p, TRAIT.knockback) and 6) or nil
end
function R.blast(p) return TRAIT.blast ~= nil and hasTrait(p, TRAIT.blast) end
function R.blaze(p, w)
local line = tostring(p.traits or "")
local fire = w and isMelee(p) and ACTIVATION.flameTrait and ACTIVATION.flameTrait(w)
if fire then line = line .. "," .. fire end
local mantle = ACTIVATION.mantleTrait and ACTIVATION.mantleTrait(p)
if mantle then line = line .. "," .. mantle end
line = line .. R.chemTraits(w)
return R.lowest(line, TRAIT.blaze)
end
function R.hurts(w, p)
local line = tostring(p.traits or "")
local gained = R.gangShred(p)
if gained then line = line .. "," .. gained end
local chem = R.chemTraits(w)
line = line .. chem
local function n6(pat)
if not pat then return nil end
return R.lowest(line, pat) or (hasTrait(p, pat) and 6) or nil
end
local function has(pat)
return pat ~= nil and (hasTrait(p, pat) or (chem ~= "" and hasTrait({ traits = chem }, pat))) or nil
end
local most = nil
for _, n in ipairs(TRAIT.damage and R.numbers(line, TRAIT.damage) or {}) do most = math.max(most or n, n) end
local l = R.parts(R.value(w, p, "L"))
return { l = l and l.num and not l.token and math.max(0, l.num) or 0, dmg = most, rend = n6(TRAIT.rending), shred = n6(TRAIT.shred), conc = n6(TRAIT.concussive),
breach = n6(TRAIT.breaching),
gas = has(TRAIT.gas), web = has(TRAIT.web), rad = has(TRAIT.radphage) }
end
function R.gangShred(p)
if p.bare then return nil end
local g = ACTIVATION.escher()
local n = g and tonumber(g.toxinShred)
if not n or not TRAIT.shred or not R.toxin(p) then return nil end
if R.lowest(tostring(p.traits or ""), TRAIT.shred) or hasTrait(p, TRAIT.shred) then return nil end
return string.format("Shred (%d+)", math.floor(n))
end
function R.cursed(p) return TRAIT.cursed ~= nil and hasTrait(p, TRAIT.cursed) end
function R.flash(p) return TRAIT.flash ~= nil and not isMelee(p) and hasTrait(p, TRAIT.flash) end
function R.graviton(p) return TRAIT.graviton ~= nil and not isMelee(p) and hasTrait(p, TRAIT.graviton) end
function R.noWound(p) return R.flash(p) or R.smoke(p) end
function R.smoke(p) return TRAIT.smoke ~= nil and hasTrait(p, TRAIT.smoke) end
function R.noWoundWhy(p)
if R.flash(p) then return "Flash: no Wound roll" end
if R.smoke(p) then return "Smoke: no Wound roll" end
if R.graviton(p) then return "Graviton Pulse: Strength check" end
return nil
end
function R.drag(p) return TRAIT.drag ~= nil and hasTrait(p, TRAIT.drag) end
function R.twin(p) return TRAIT.twinLinked ~= nil and hasTrait(p, TRAIT.twinLinked) end
function R.closeTemplate(p)
return R.template(p) and fighter.status == "engaged" and hasTrait(p, TRAIT.light) or false
end
function R.template(p) return TRAIT.template ~= nil and not isMelee(p) and hasTrait(p, TRAIT.template) end
function R.wild(p) return R.template(p) and R.unstable(p) end
function R.unstable(p)
return (TRAIT.unstable ~= nil and hasTrait(p, TRAIT.unstable)) or R.jumpUnstable(p)
end
function R.jumpUnstable(p)
local b = ACTIVATION.jumping()
if not (b and b.unstable and TRAIT.unstable) or isMelee(p) or hasTrait(p, TRAIT.unstable) then return false end
local function dash(v) return tostring(v or "-"):match("^%s*%-?%s*$") ~= nil end
return R.template(p) or (dash(p.SR) and not dash(p.LR))
end
function R.hitButton(p) return not R.template(p) or R.wild(p) end
function R.spreads(p) return R.template(p) end
function R.spreadsAny()
for i = 1, weaponCount() do
for _, p in ipairs((weaponAt(i) or {}).profiles or {}) do
if R.spreads(p) then return true end
end
end
return false
end
function R.charging(p, w)
if not isMelee(p) then return false end
if R.bullForce or ACTIVATION.charged() or R.step(p) == "charge" then return true end
local st = fighter.activation == "active" and fighter.fight
return (w and st and st.charged and st.primary ~= R.slot(w)) and true or false
end
function R.lance(p, w)
if not (TRAIT.lance and isMelee(p) and hasTrait(p, TRAIT.lance)) then return 0 end
return (R.charging(p, w) and ACTIVATION.tags().mounted) and 1 or 0
end
R.BULL_TRAIT = "Knockback (6+)"
function R.lanceBomb(p) return TRAIT.lanceBomb ~= nil and isMelee(p) and hasTrait(p, TRAIT.lanceBomb) end
function R.bull(p, w)
if not isMelee(p) then return 0 end
if R.bullForce then return 1 end
if not R.charging(p, w) then return 0 end
return #SKILL.with("bullCharge") > 0 and 1 or 0
end
function R.goliath(p, w)
if ACTIVATION.charged() or not R.charging(p, w) then return 0 end
local g = ACTIVATION.gangRule("goliathGang")
local n = g and type(g.charge) == "table" and tonumber(g.charge.S) or 0
local t = n ~= 0 and R.parts(p.S or "-")
return (t and t.token and t.token:upper() == "S") and n or 0
end
function R.bullTrait(p, w)
if not isMelee(p) then return nil end
local n = R.bull(p, w) > 0 and 6 or nil
for _, it in ipairs(R.bullForce and SKILL.owned() or ((ACTIVATION.charged() and SKILL.with("chargeKnock")) or {})) do
local k = tonumber(it.chargeKnock)
if k then n = math.min(n or 6, clamp(math.floor(k), 2, 6)) end
end
if not n then return nil end
local own = TRAIT.knockback and (R.lowest(p.traits, TRAIT.knockback) or (hasTrait(p, TRAIT.knockback) and 6))
if own and own <= n then return nil end
return n == 6 and R.BULL_TRAIT or string.format("Knockback (%d+)", n)
end
function R.jumpS(p, w)
local b = ACTIVATION.jumping()
if not b or ACTIVATION.charged() or not R.charging(p, w) then return 0 end
local n = tonumber((b.charge or {}).S) or 0
local t = n ~= 0 and R.parts(p.S or "-")
return (t and t.token and t.token:upper() == "S") and n or 0
end
R.AIM_MARK = "<aimed>"
R.REROLL_MARK = "<reroll>"
R.CHEM_MARK = "<chem>"
RULES.follow(function()
R.AA_MARK = TRAIT.additional .. "%s*%(%s*%d+%s*%)"
R.MARKED = { TRAIT.reliable, TRAIT.shield, TRAIT.parry, R.AA_MARK }
end)
function R.markInk(p, mark, w, seg)
if mark == R.BULL_TRAIT then return COL.traitOn end
if mark == R.CHEM_MARK then return (seg and seg.chem and seg.chem.on) and COL.traitOn or COL.chemOff end
if mark == TRAIT.reliable then return p.reliableUsed and COL.traitUsed or COL.traitOn end
if mark == R.AA_MARK then return R.aaOn(p) and COL.traitOn or COL.popupTraits end
if mark == R.AIM_MARK then return (w and R.aiming[w] and R.canAim(p)) and COL.traitOn or COL.popupTraits end
if mark == R.REROLL_MARK then return COL.traitOn end
return R.saveUp() == mark and COL.traitOn or COL.popupTraits
end
function R.marked(p, w)
if R.bullTrait(p, w) then return true end
if R.reliable(p) then return true end
for _, m in ipairs(R.MARKED) do if hasTrait(p, m) then return true end end
if w and (R.reroll[w] or R.woundReroll[w]) then return true end
if #R.chems(w) > 0 then return true end
return R.canAim(p) and R.sight(w) ~= nil
end
function R.saveUp()
local t = R.saveTrait()
if not t then return nil end
local plain = statNumber("Sv")
return (not plain or statNumber("Sv", { save = t }) < plain) and t or nil
end
function R.segments(p, t, w)
if not R.marked(p, w) then return nil end
local sights = R.canAim(p) and R.sight(w) ~= nil
local rr = w and R.REROLL[R.reroll[w]]
local wrr = w and R.WOUND_REROLL[R.woundReroll[w]]
local chems = {}
for k, c in ipairs(R.chems(w)) do c.n = k; chems[c.name] = c end
local segs, space = {}, textWidth(" ", t.size, true)
for k, line in ipairs({ t.text, t.text2 }) do
local items, parts, cur = {}, {}, nil
for item in (tostring(line) .. ","):gmatch("([^,]*),") do items[#items + 1] = trimText(item) end
for n, item in ipairs(items) do
local comma = n < #items and "," or ""
local mark = nil
for _, m in ipairs(R.MARKED) do if item:lower():match("^" .. m .. "$") then mark = m end end
if not mark and sights and R.sight(w, item) then mark = R.AIM_MARK end
if not mark and ((rr and item == rr) or (wrr and item == wrr)) then mark = R.REROLL_MARK end
if not mark and item == R.bullTrait(p, w) then mark = R.BULL_TRAIT end
local chem = not mark and chems[item] or nil
if chem then mark = R.CHEM_MARK end
if mark then
parts[#parts + 1] = { text = item, mark = mark, gap = #parts > 0, chem = chem }
cur = nil
if comma ~= "" then
cur = { text = comma, gap = false }
parts[#parts + 1] = cur
end
elseif item ~= "" then
if cur then cur.text = cur.text .. " " .. item .. comma
else
cur = { text = item .. comma, gap = #parts > 0 }
parts[#parts + 1] = cur
end
end
end
local total = 0
for _, s in ipairs(parts) do
s.w = textWidth(s.text, t.size, true)
total = total + s.w + (s.gap and space or 0)
end
local x = -total / 2
for _, s in ipairs(parts) do
if s.gap then x = x + space end
s.x, s.y, s.h = x + s.w / 2, k == 1 and t.y or t.y2, t.h
x = x + s.w
segs[#segs + 1] = s
end
end
return segs
end
end
local function meleeAttacks(p)
if hasTrait(p, TRAIT.light) then return 1, "x1" end
local step = TRAIT_RULES.step(p)
if type(step) == "number" then return step, "x" .. step end
local A, N = statNumber("A") or 1, TRAIT_RULES.paired(p)
if step == "extra" then
local x = TRAIT_RULES.extra(p)
return x, "x" .. x
end
local more = (N or 0) + (TRAIT_RULES.aaCharge(p) or 0)
if step == "plain" or step == "paired" then
if more > 0 then return A + more, "A+" .. more end
return A, "A"
end
if more > 0 then return A + 1 + more, "A+1+" .. more end
return A + 1, "A + 1"
end
local function meleeStep(p, up)
local steps, step = TRAIT_RULES.steps(p), TRAIT_RULES.step(p)
local k = type(step) == "number" and #steps + step or 1
for i, s in ipairs(steps) do if s == step then k = i end end
k = math.max(1, k + (up and 1 or -1))
if k > #steps then return k - #steps end
return k > 1 and steps[k] or nil
end
local AMMO_LOOK = {
fine = { text = "AM", col = "ammoFine", box = "profile" },
out = { text = "OUT", col = "ammoOut", box = "profile_out" },
jam = { text = "JAM", col = "ammoJam", box = "profile_jam" },
spent = { text = "SPENT", col = "ammoSpent", box = "profile_jam" },
combi = { text = "Combi", col = "ammoCombi", box = "profile" },
extra = { text = "AA", col = "ammoCombi", box = "profile" },
}
local function ammoLook(w, p) return AMMO_LOOK[TRAIT_RULES.ammoState(w, p)] or AMMO_LOOK.fine end
local function traitLine(p, w)
local line = p.traits or ""
local fire = isMelee(p) and ACTIVATION.flameTrait(w)
if fire then line = trimText(line); line = line .. (line ~= "" and ", " or "") .. fire end
local mantle = ACTIVATION.mantleTrait(p)
if mantle then line = trimText(line); line = line .. (line ~= "" and ", " or "") .. mantle end
if TRAIT_RULES.jumpUnstable(p) then line = trimText(line); line = line .. (line ~= "" and ", " or "") .. "Unstable" end
local shred = TRAIT_RULES.gangShred(p)
if shred then line = trimText(line); line = line .. (line ~= "" and ", " or "") .. shred end
local gear = TRAIT_RULES.harness(p)
if gear then line = trimText(line); line = line .. (line ~= "" and ", " or "") .. gear end
for _, a in ipairs(select(2, TRAIT_RULES.named(w))) do
line = trimText(line)
line = line .. (line ~= "" and ", " or "") .. a.name
end
local rr = w and TRAIT_RULES.REROLL[TRAIT_RULES.reroll[w]]
if rr then line = trimText(line); line = line .. (line ~= "" and ", " or "") .. rr end
local wrr = w and TRAIT_RULES.WOUND_REROLL[TRAIT_RULES.woundReroll[w]]
if wrr then line = trimText(line); line = line .. (line ~= "" and ", " or "") .. wrr end
local bull = TRAIT_RULES.bullTrait(p, w)
if bull then line = trimText(line); line = line .. (line ~= "" and ", " or "") .. bull end
return line
end
TRAIT_RULES.REROLL = { once = "RR to Hit once", ones = "RR 1s to Hit" }
TRAIT_RULES.WOUND_REROLL = { once = "RR to Wound once", ones = "RR 1s to Wound" }
TRAIT_RULES.REROLL_USED = { hit = "RR to Hit used", wound = "RR to Wound used" }
TRAIT_RULES.REROLL_NEXT = { none = "once", once = "ones", ones = nil }
function TRAIT_RULES.rerollSaid(kind, how, used)
if how == "ones" then return (kind == "wound" and TRAIT_RULES.WOUND_REROLL or TRAIT_RULES.REROLL).ones end
if how == "once" and used then return TRAIT_RULES.REROLL_USED[kind] end
return nil
end
function TRAIT_RULES.woundRolls(p)
local R = TRAIT_RULES
if R.noWound(p) or R.graviton(p) then return false end
return R.toxin(p) ~= nil or not (R.parts(p.S) or { dash = true }).dash
end
function TRAIT_RULES.segRoom(w, p, g)
local memo = ui.memo and ui.memo.room
local kept = memo and memo[w] and memo[w][p] and memo[w][p][g or false]
if kept then return kept end
local most = TRAIT_RULES.segRoomNow(w, p, g)
if memo then
memo[w] = memo[w] or {}
memo[w][p] = memo[w][p] or {}
memo[w][p][g or false] = most
end
return most
end
function TRAIT_RULES.segRoomNow(w, p, g)
local R, was, wasW, most = TRAIT_RULES, TRAIT_RULES.reroll[w], TRAIT_RULES.woundReroll[w], 0
local bull = { false }
for _, it in ipairs(SKILL.owned()) do
if (it.bullCharge or it.chargeKnock) and isMelee(p) then bull[2] = true end
end
local hows = { false, "once", "ones" }
for _, how in ipairs(hows) do
for _, wh in ipairs(hows) do
for _, b in ipairs(bull) do
R.reroll[w], R.woundReroll[w], R.bullForce = how or nil, wh or nil, b or nil
local segs = R.segments(p, R.traitLines(traitLine(p, w), g), w)
most = math.max(most, segs and #segs or 0)
end
end
end
R.reroll[w], R.woundReroll[w], R.bullForce = was, wasW, nil
return most
end
do
local popGeoms = setmetatable({}, { __mode = "k" })
RULES.follow(function()
for k in pairs(popGeoms) do if type(k) == "table" then popGeoms[k] = nil end end
end)
function ui.popupGeom(weapon)
if type(weapon) == "table" and popGeoms[weapon] then return popGeoms[weapon] end
local g = popGeoms.of(weapon)
if type(weapon) == "table" then popGeoms[weapon] = g end
return g
end
function popGeoms.of(weapon)
local shown, sig = weaponCols(weapon), {}
for i = 1, #shown do sig[i] = shown[i] and "1" or "0" end
sig = table.concat(sig)
if popGeoms[sig] then return popGeoms[sig] end
local S, n = LAY.popS, #PROFILE_COLS
local g = { need = {}, colX = {}, shown = shown }
local count = 0
g.areaW = 0
for i, col in ipairs(PROFILE_COLS) do
g.need[i] = math.max(textWidth(col.key, S.headFont, true),
textWidth(col.fit, S.valueFont, true)) / FIT
if shown[i] then g.areaW, count = g.areaW + g.need[i], count + 1 end
end
g.areaW = g.areaW + S.colGap * math.max(0, count - 1)
g.boxW = 2 * S.boxPad + g.areaW
g.areaX = S.boxPad + g.areaW / 2
g.traitW = g.boxW - 2 * S.traitPad
local x = S.boxPad
for i = 1, n do
if shown[i] then
g.colX[i] = x + g.need[i] / 2
x = x + g.need[i] + S.colGap
end
end
g.hd = halfDiag(LAY.sideD)
g.tip = LAY.weaponX + g.hd
g.div = g.tip + S.btnW
g.cellL = g.tip
g.cellW = S.btnW
popGeoms[sig] = g
return g
end
function TRAIT_RULES.traitLines(line, g)
local S = LAY.popS
local w = g.traitW * S.traitFit / FIT
local t = { text = line, text2 = "", color = COL.popupTraits, y = -g.hd / 2, y2 = -g.hd / 2, h = g.hd,
size = fitSize(line, w, g.hd, S.traitFont, true) }
if t.size >= S.traitFont then return t end
local uneven = math.huge
for i = 1, #line do
if line:sub(i, i) == "," then
local a, b = trimText(line:sub(1, i)), trimText(line:sub(i + 1))
local size = math.min(fitSize(a, w, g.hd / 2, S.traitFont, true), fitSize(b, w, g.hd / 2, S.traitFont, true))
local off = math.abs(textEm(a) - textEm(b))
if b ~= "" and (size > t.size + 0.01 or (size > t.size - 0.01 and t.text2 ~= "" and off < uneven)) then
t.text, t.text2, t.size, t.h, uneven = a, b, size, g.hd / 2, off
t.y, t.y2 = -g.hd / 4, -3 * g.hd / 4
end
end
end
return t
end
function TRAIT_RULES.saveTrait(kind)
local engaged = fighter.status == "engaged"
if kind then engaged = kind == "close" end
local want = engaged and TRAIT.parry or TRAIT.shield
local from = {}
for i = 1, weaponCount() do
local w = weaponAt(i) or {}
local held = not engaged or w.role == "primary"
or (w.role == "secondary" and fighter.activation == "active")
for _, p in ipairs(held and w.profiles or {}) do
if hasTrait(p, want) then from[#from + 1] = i break end
end
end
if #from == 0 then return nil end
return engaged and "parry" or "shield", from
end
function TRAIT_RULES.saveContext(kind)
local t, from = TRAIT_RULES.saveTrait(kind)
if kind then return { save = t, saveFrom = t and from or nil, attack = kind } end
return t and { save = t, saveFrom = from } or nil
end
TRAIT_RULES.AIM_SIGN = "⊕"
function TRAIT_RULES.aimView(i, pi, p, mode)
local S, g = LAY.popS, ui.popupGeom(weaponAt(i))
local on = TRAIT_RULES.aiming[weaponAt(i)] == true and TRAIT_RULES.canAim(p)
local a = { on = on, color = on and COL.valueUp or COL.iconText, modes = {} }
for k, m in ipairs(PROFILE_MODES) do
local size = fitSize(m.short, g.cellW, g.hd, S.btnFont, true)
local x, signX = 0, 0
if on then
local em = (textEm(m.short) + textEm("O") + 0.1) * 1.06
size = math.min(size, g.cellW * FIT / em)
local left = -em * size / 2
signX = left + textWidth("O", size, true) / 2
x = left + em * size - textWidth(m.short, size, true) / 2
end
a.modes[k] = { size = size, x = x, signX = signX }
end
a.signX, a.signSize = a.modes[mode].signX, a.modes[mode].size
return a
end
function ui.profileView(i, pi, p)
local S, g = LAY.popS, ui.popupGeom(weaponAt(i))
local ammo = ammoLook(weaponAt(i), p)
local line = traitLine(p, weaponAt(i))
local v = {
box = ammo.box,
melee = isMelee(p),
rapidFire = hasRapidFire(p),
combi = TRAIT_RULES.combi(p),
mode = profileMode(p),
traits = TRAIT_RULES.traitLines(line, g),
}
v.aim = TRAIT_RULES.aimView(i, pi, p, v.mode)
v.segs = TRAIT_RULES.segments(p, v.traits, weaponAt(i))
for _, s in ipairs(v.segs or {}) do
s.color = s.mark and TRAIT_RULES.markInk(p, s.mark, weaponAt(i), s) or v.traits.color
end
local t = ammo.text
if ammo == AMMO_LOOK.extra then t = string.format("AA(%d)", TRAIT_RULES.extraShots(p)) end
if v.melee and p.ammo == "spent" then
v.second = { text = ammo.text, color = COL[ammo.col] }
t = ammo.text
elseif v.melee then
local _, label = meleeAttacks(p)
v.second = { text = label, color = COL.iconText }
t = label
else
v.second = { text = t, color = COL[ammo.col] }
end
v.second.size = fitSize(t, g.cellW, g.hd, v.melee and S.valueFont or S.btnFont, true)
return v
end
local function profileButtonsXml(i, pi, v, y, ox, oy)
local S, g = LAY.popS, ui.popupGeom(weaponAt(i))
local tag = function(t) return string.format("%s_%d_%d", t, i, pi) end
local cx = g.cellL + g.cellW / 2 - ox
local up, down = y + g.hd / 2 - oy, y - g.hd / 2 - oy
local labels = { string.format('<Panel offsetXY="%s" width="%g"' ..
' height="%g" color="%s" raycastTarget="false">', xyAttr(cx, up), g.cellW, g.hd, COL.clear) }
local aim = v.aim
for k, m in ipairs(PROFILE_MODES) do
if k == 1 or v.rapidFire then
labels[#labels + 1] = textXml{ id = tag("pmode") .. "_" .. k, x = aim.modes[k].x, y = 0,
w = g.cellW, h = g.hd, text = m.short, color = aim.color, size = aim.modes[k].size,
extra = string.format(' active="%s"', tostring(k == v.mode)) }
end
end
if not v.melee then
labels[#labels + 1] = textXml{ id = tag("paimSign"), x = aim.signX, y = 0, w = g.cellW, h = g.hd,
text = TRAIT_RULES.AIM_SIGN, color = COL.valueUp, size = aim.signSize,
extra = string.format(' active="%s"', tostring(aim.on)) }
end
labels[#labels + 1] = "</Panel>"
local edge = not v.melee and string.format('<Panel id="%s" active="%s"' ..
' offsetXY="%s" width="%g" height="%g" color="%s" raycastTarget="false">%s</Panel>',
tag("paimEdge"), tostring(aim.on), xyAttr(cx, up), g.cellW, g.hd, COL.clear,
edgeFrameXml(0, 0, g.cellW, g.hd, S.aimEdge, COL.valueUp)) or nil
local second = textXml{ id = tag("psecond"), x = cx, y = down, w = g.cellW, h = g.hd,
text = v.second.text, size = v.second.size, color = v.second.color }
local function cell(id, cy, inner, under, hover)
return layeredButton{ id = id, size = g.hd, w = g.cellW, x = cx, y = cy,
bgAsset = "action_bg", under = under, inner = inner, onClick = "onProfileButton",
onEnter = hover and "onProfileEnter" or nil, onExit = hover and "onProfileExit" or nil }
end
return cell(tag("patk"), up, table.concat(labels), edge, true)
.. cell(tag(v.melee and "pcnt" or "pammo"), down, second, nil, v.combi or not v.melee)
end
local function splitTwo(s)
local best, bestA, bestB = nil, nil, nil
for i in s:gmatch("() ") do
local a, b = s:sub(1, i - 1), s:sub(i + 1)
local worse = math.max(textEm(a), textEm(b))
if a ~= "" and b ~= "" and (not best or worse < best) then best, bestA, bestB = worse, a, b end
end
return bestA, bestB
end
function ui.weaponPopupXml(index, weapon)
if not weapon then return "" end
local dy = index > #LAY.weaponSpots and LAY.weaponSpot(index).y or 0
local S, g = LAY.popS, ui.popupGeom(weapon)
local profiles = weapon.profiles or {}
local n = #profiles
local title = (TRAIT_RULES.named(weapon))
local hd, tip, wx = g.hd, g.tip, LAY.weaponX
local line = S.border
local rowsTop = n * hd
local right = g.div + g.boxW + S.pad
local colY = rowsTop + S.headGap + S.headH / 2
local nameY = colY
local top = colY + S.headH / 2 + S.headTop
local bottom = n > 0 and -rowsTop - S.pad or -S.pad
local left = tip
local ox, oy = (left + right) / 2, (top + bottom) / 2
local function at(x, y) return x - ox, y - oy end
local slants = {}
for y = hd, rowsTop - hd + 1e-6, 2 * hd do
slants[#slants + 1] = y
slants[#slants + 1] = -y
end
local filled = (#slants > 0 and slants[#slants - 1] or 0) + hd
local function edgeX(y)
if n == 0 or math.abs(y) > filled + 1e-6 then return tip end
local m = (math.abs(y) % (2 * hd)) / hd
return wx + hd * math.abs(1 - m)
end
local bg = {}
local function rect(x0, x1, y0, y1)
bg[#bg + 1] = string.format(
'<Image offsetXY="%s" width="%.1f" height="%.1f"' ..
' color="%s" raycastTarget="false" />',
xyAttr((x0 + x1) / 2, (y0 + y1) / 2), x1 - x0, y1 - y0, COL.popupBg)
end
if n == 1 then
rect(wx, right, bottom, top)
else
if n > 0 then
rect(tip, right, bottom, rowsTop)
rect(wx, tip, -hd, hd)
end
rect(n > 0 and wx or tip, right, n > 0 and rowsTop - hd or bottom, top)
end
for _, y in ipairs(slants) do
local size, art = ui.turned(hd * math.sqrt(2), nil, "%.1f")
bg[#bg + 1] = string.format(
'<Image offsetXY="%s"%s color="%s"%s raycastTarget="false" />',
xyAttr(tip, y), size, COL.popupBg, art)
end
for pi = 1, n do
local rowY = (n + 1 - 2 * pi) * hd
bg[#bg + 1] = edgeLineXml((wx + g.div) / 2, rowY, g.div - wx, line, 0, COL.profileEdge)
end
ui.flyoutBgs[#ui.flyoutBgs + 1] = string.format(
'<Panel id="pop_%dBg" active="false" offsetXY="0 %.1f"' ..
' width="%d" height="%d" color="%s" raycastTarget="false">%s</Panel>',
index, dy, LAY.cardW, LAY.cardH, COL.clear, table.concat(bg))
ui.flyoutBg["pop_" .. index] = ui.flyoutBgs[#ui.flyoutBgs]
local parts = {}
local function hline(x0, x1, y, thick)
local cx, cy = at((x0 + x1) / 2, y)
parts[#parts + 1] = edgeLineXml(cx, cy, x1 - x0, thick or line, 0, COL.profileEdge)
end
local function slant(x0, y0, x1, y1)
local cx, cy = at((x0 + x1) / 2, (y0 + y1) / 2)
parts[#parts + 1] = edgeLineXml(cx, cy, math.sqrt((x1 - x0) ^ 2 + (y1 - y0) ^ 2), line,
(y1 - y0) * (x1 - x0) > 0 and 45 or -45, COL.profileEdge)
end
local nameL = n > 0 and wx or tip
local nameW = (n > 0 and g.div or right - S.pad) - nameL
local unstable = false
for _, p in ipairs(profiles) do unstable = unstable or TRAIT_RULES.unstable(p) end
local warn = "⚠"
if unstable then title = warn .. " " .. title end
local stripH = top - rowsTop
local function fit(s, w, h) return fitSize(s, w * S.nameFit / FIT, h, S.titleFont, true) end
local function fitName(w)
local one = fit(title, w, S.headH)
local a, b = splitTwo(title)
if a then
local two = math.min(fit(a, w, stripH / 2), fit(b, w, stripH / 2))
if two > one * 1.1 then return { a, b }, two end
end
return { title }, one
end
local lines, size = fitName(nameW)
local nameX, textW = nameL + nameW / 2, nameW
local function emit(id, l, y, h)
local x = nameX
if l:sub(1, #warn + 1) == warn .. " " then
l = l:sub(#warn + 2)
local sw, gap, nw = textWidth(warn, size, true), textWidth(" ", size, true), textWidth(l, size, true)
local left = nameX - (sw + gap + nw) / 2
local sx, sy = at(left + sw / 2, y)
parts[#parts + 1] = textXml{ id = "ptitleWarn_" .. index, x = sx, y = sy, w = size * 1.5,
h = h, text = warn, color = COL.accent, size = size }
x = left + sw + gap + nw / 2
end
local tx, ty = at(x, y)
parts[#parts + 1] = textXml{ id = id, x = tx, y = ty, w = textW, h = h, text = l,
color = COL.accent, size = size }
end
if #lines == 1 then
emit("ptitle_" .. index, lines[1], nameY, S.headH)
else
local pitch = size * S.nameLeading
for k, l in ipairs(lines) do
emit("ptitle_" .. index .. (k == 1 and "" or "_2"), l,
(rowsTop + top) / 2 + (k == 1 and 1 or -1) * pitch / 2, stripH / 2)
end
end
if n > 0 then
for i, col in ipairs(PROFILE_COLS) do
if g.shown[i] then
local hx, hy = at(g.div + g.colX[i], colY)
parts[#parts + 1] = textXml{ id = string.format("phead_%d_%d", index, i),
x = hx, y = hy, w = g.need[i], h = S.headH, text = col.key,
color = COL.popupHead, size = fitSize(col.key, g.need[i], S.headH, S.headFont, true) }
end
end
end
for pi, p in ipairs(profiles) do
local v, inner = ui.profileView(index, pi, p), {}
local rowY = (n + 1 - 2 * pi) * hd
local bx = g.div + g.boxW / 2
local lx = g.div
inner[#inner + 1] = edgeLineXml(lx + g.areaX - bx, 0, g.areaW, line, 0, COL.profileEdge)
local rv = TRAIT_RULES.rangeView(weapon, p, g)
if rv then
inner[#inner + 1] = textXml{ id = string.format("prange_%d_%d", index, pi), x = rv.x, y = hd / 2,
w = rv.w, h = hd, text = TRAIT_RULES.RANGE_SIGN, color = COL.marksman, size = rv.size,
extra = string.format(' active="%s" raycastTarget="false"', tostring(rv.on)) }
end
for i, col in ipairs(PROFILE_COLS) do
if g.shown[i] and showsCol(p, col.key) then
local val, tint = TRAIT_RULES.value(weapon, p, col.key)
inner[#inner + 1] = textXml{ id = string.format("pval_%d_%d_%d", index, pi, i),
x = lx + g.colX[i] - bx, y = hd / 2, w = g.need[i], h = hd, text = val,
color = tint, size = fitSize(val, g.need[i], hd, S.valueFont, true) }
local wnd = col.key == "Wnd" and TRAIT_RULES.woundRolls(p)
if (col.key == "Hit" and TRAIT_RULES.hitButton(p)) or wnd then
local bw = g.need[i] + 2 * math.max(0, S.boxPad - S.border)
local tagged = wnd and "pwnd" or "phit"
local on = (wnd and TRAIT_RULES.woundReroll or TRAIT_RULES.reroll)[weapon] ~= nil
inner[#inner + 1] = string.format('<Panel id="%sEdge_%d_%d" active="%s"' ..
' offsetXY="%s" width="%.1f" height="%.1f" color="%s"' ..
' raycastTarget="false">%s</Panel>', tagged, index, pi,
tostring(on), xyAttr(lx + g.colX[i] - bx, hd / 2), bw,
hd - 2 * S.border, COL.clear,
edgeFrameXml(0, 0, bw, hd - 2 * S.border, S.aimEdge, COL.valueUp))
inner[#inner + 1] = ui.hitXml{ id = string.format("%s_%d_%d", tagged, index, pi),
x = lx + g.colX[i] - bx, y = hd / 2, w = bw, h = hd - 2 * S.border, onClick = "onHitClick",
tint = true, onEnter = not wnd and "onHitEnter" or nil, onExit = not wnd and "onHitExit" or nil }
elseif TRAIT_RULES.adjustable(p, col.key) then
local function reach(dir)
for j = i + dir, dir > 0 and #PROFILE_COLS or 1, dir do
if g.shown[j] then return S.colGap / 2 end
end
return math.max(0, S.boxPad - S.border)
end
local l, r = reach(-1), reach(1)
inner[#inner + 1] = ui.hitXml{ id = string.format("padj_%d_%d_%d", index, pi, i),
x = lx + g.colX[i] - bx + (r - l) / 2, y = hd / 2, w = g.need[i] + l + r,
h = hd - 2 * S.border, onClick = "onProfileStatClick", tint = true,
onEnter = v.combi and "onProfileEnter" or nil, onExit = v.combi and "onProfileExit" or nil }
end
end
end
local tr = v.traits
inner[#inner + 1] = textXml{ id = string.format("ptraits_%d_%d", index, pi),
x = 0, y = tr.y, w = g.traitW, h = tr.h, text = v.segs and "" or tr.text,
color = tr.color, style = "BoldItalic", size = tr.size }
inner[#inner + 1] = textXml{ id = string.format("ptraits2_%d_%d", index, pi),
x = 0, y = tr.y2, w = g.traitW, h = tr.h, text = v.segs and "" or tr.text2,
color = tr.color, style = "BoldItalic", size = tr.size }
for n = 1, TRAIT_RULES.segRoom(weapon, p, g) do
local s = v.segs and v.segs[n] or { x = 0, y = tr.y, w = 0, h = tr.h, text = "", color = tr.color }
inner[#inner + 1] = textXml{ id = string.format("ptseg_%d_%d_%d", index, pi, n),
x = s.x, y = s.y, w = s.w / FIT + 2, h = s.h, text = s.text,
color = s.color, style = "BoldItalic", size = tr.size }
if s.mark == TRAIT.reliable then
inner[#inner + 1] = ui.hitXml{ id = string.format("prelBtn_%d_%d", index, pi),
x = s.x, y = s.y, w = s.w + 8, h = s.h, onClick = "onReliableClick", tint = true }
end
end
for k = 1, #TRAIT_RULES.chems(weapon) do
local s = nil
for _, x in ipairs(v.segs or {}) do if x.chem and x.chem.n == k then s = x end end
s = s or { x = 0, y = tr.y, w = 0, h = tr.h }
inner[#inner + 1] = ui.hitXml{ id = string.format("pchem_%d_%d_%d", index, pi, k),
x = s.x, y = s.y, w = s.w + 8, h = s.h, onClick = "onChemClick", tint = true }
end
local bxl, byl = at(bx, rowY)
parts[#parts + 1] = edgedBox(string.format("prof_%d_%d", index, pi), bxl, byl,
g.boxW, 2 * hd, v.box, table.concat(inner), v.combi)
if pi == 1 then
hline(edgeX(rowY + hd - line / 2), g.div, rowY + hd - line / 2)
else
hline(edgeX(rowY + hd), g.div, rowY + hd, 2 * line)
end
if pi == n then hline(edgeX(rowY - hd + line / 2), g.div, rowY - hd + line / 2) end
parts[#parts + 1] = profileButtonsXml(index, pi, v, rowY, ox, oy)
end
for _, y in ipairs(slants) do
local s = y > 0 and 1 or -1
slant(wx, y, tip, y + s * hd)
if math.abs(y) > hd then slant(wx, y, tip, y - s * hd) end
end
return string.format(
'<Panel id="pop_%d" active="false" offsetXY="%s"' ..
' width="%.1f" height="%.1f" color="%s" onMouseEnter="' .. ui.on("onFlyoutEnter") .. '"' ..
' onMouseExit="' .. ui.on("onFlyoutExit") .. '">%s</Panel>',
index, xyAttr(ox, oy + dy), right - left, top - bottom, COL.clear, table.concat(parts))
end
end
do
ui.SPECTATOR = "Grey"
ui.spectatorHint = -1e9
function ui.spectating(player, hint)
local ok, color = pcall(function() return player.color end)
if not (ok and color == ui.SPECTATOR) then return false end
local now = os.clock()
if hint and now - ui.spectatorHint >= (tonumber(CFG.watchHint) or 5) then
ui.spectatorHint = now
pcall(function()
broadcastToColor(CFG.infoPrefix .. "Spectators only watch. To play, sit at a colour and put one of your " ..
"gang's models in front of your side panel of the Mundane Controller.", ui.SPECTATOR, { 0.9, 0.8, 0.4 })
end)
end
return true
end
ui.playing = nil
function ui.watcher(key)
if key == ui.SPECTATOR then return true end
return ui.playing ~= nil and key ~= "all" and not ui.playing[key]
end
function ui.wantedViewers()
if CFG.billboard then
local allowed = CFG.visibility ~= "" and ("|" .. CFG.visibility .. "|") or nil
local function wanted(color) return not allowed or allowed:find("|" .. color .. "|", 1, true) end
local keys, seen = {}, {}
local okP, players = pcall(function() return Player.getPlayers() end)
for _, p in ipairs(okP and type(players) == "table" and players or {}) do
local ok, color, seated = pcall(function() return p.color, p.seated end)
if ok and type(color) == "string" and color ~= "" and color ~= ui.SPECTATOR
and seated and not seen[color] and wanted(color) then
seen[color], keys[#keys + 1] = true, color
end
end
if #keys > 0 then
table.sort(keys)
return keys
end
if not CFG.unseatedCopy then return {} end
end
return { "all" }
end
function ui.playerOf(color)
if type(color) ~= "string" then return color end
if color == "all" then return ui.facingPlayer("all") end
if color == "" or color == ui.SPECTATOR then return nil end
local ok, p = pcall(function() return Player[color] end)
return ok and p or nil
end
function ui.facingPlayer(key)
if key == ui.SPECTATOR then return nil end
if key == "all" then
local okP, all = pcall(function() return Player.getPlayers() end)
local list = okP and type(all) == "table" and all or {}
for _, p in ipairs(list) do
if ui.yawFor(p, 0) then return p end
end
return list[1]
end
local p = ui.playerOf(key)
local ok, seated = pcall(function() return p.seated end)
if ok and seated then return p end
end
function ui.yawFor(p, own)
local ok, r = pcall(function() return p.getPointerRotation() end)
if not ok or type(r) ~= "number" then return nil end
return ((own or self.getRotation().y) - r) % 360 + CFG.faceOffset
end
function ui.wrapAngle(d) return ((d + 180) % 360) - 180 end
local function looksArt()
local function pick(value, dyn)
for k in pairs(dynamicAssets) do
if k:sub(1, #dyn + 1) == dyn .. "_" then dynamicAssets[k] = nil end
end
if not value:match("^https?://") then return nil end
local h = 0
for i = 1, #value do h = (h * 31 + value:byte(i)) % 16777216 end
local name = dyn .. "_" .. h
dynamicAssets[name] = value
return name
end
return pick(looks.frame, "looks_frame"), pick(looks.trim, "looks_trim")
end
ui.numberLists = {}
function ui.numbers(text)
text = tostring(text or "")
local list = ui.numberLists[text]
if not list then
list = {}
for n in text:gmatch("[%d.%-]+") do list[#list + 1] = tonumber(n) end
ui.numberLists[text] = list
end
return list
end
function ui.placement()
local ok, s = pcall(function() return self.getScale() end)
local sx, sy, sz = 1, 1, 1
if ok and s then
sx, sy, sz = tonumber(s.x or s[1]) or 1, tonumber(s.y or s[2]) or 1, tonumber(s.z or s[3]) or 1
end
local k = math.max(0.01, (math.abs(sx) + math.abs(sz)) / 2)
sy = math.max(0.01, math.abs(sy))
local up = 1
if ui.surfaces then k, up, sy = 1, sy, 1 end
local c, p = {}, {}
for i, n in ipairs(ui.numbers(CFG.scale)) do c[i] = n / k end
for i, n in ipairs(ui.numbers(CFG.position)) do p[i] = n end
local h = tonumber(fighter.height)
if h then
local lift = LAY.cardH / 2 * c[2] * math.abs(math.sin(math.rad(CFG.standAngle)))
p[3] = -((h * up + CFG.headGap / sy) * 100 + lift)
end
p[3] = p[3] - (tonumber(fighter.lift) or 0) / sy * 100
return string.format("%.1f %.1f %.1f", p[1], p[2], p[3]),
string.format("%.4f %.4f %.4f", c[1], c[2], c[3])
end
function ui.nameView()
local nameH = LAY.nameFont * 1.25
local name = fighter.name or ""
if fighter.grouped and (CFG.groupMark or "") ~= "" then name = name .. " " .. CFG.groupMark end
local sym = CFG.rankSymbols[tostring(fighter.rank or ""):lower()]
local k = CFG.rankScale
local function across(size)
if not sym then return 0, 0, textWidth(name, size, true) end
return textWidth(sym, size * k, true), textWidth(" ", size, true), textWidth(name, size, true)
end
local s1, g1, n1 = across(1)
local size = math.min(LAY.nameFont, nameH / 1.2, LAY.nameW * FIT / math.max(s1 + g1 + n1, 1e-6))
local symW, gap, nmW = across(size)
local left = -(symW + gap + nmW) / 2
local sd, ol = LAY.nameShadow * LAY.nameFont, LAY.nameOutline * LAY.nameFont
local copies = {}
if sd > 0 then copies[#copies + 1] = { "Shadow", sd, -sd } end
if ol > 0 then
for i, c in ipairs({ { -1, 1 }, { 1, 1 }, { -1, -1 }, { 1, -1 } }) do
copies[#copies + 1] = { "Rim_" .. i, c[1] * ol, c[2] * ol }
end
end
copies[#copies + 1] = { "", 0, 0 }
local ad = LAY.nameArrow * LAY.nameFont
return { name = name, sym = sym, size = size, symSize = size * k, h = nameH,
y = LAY.cardH / 2 + LAY.nameGap + nameH / 2, w = symW + gap + nmW,
nameX = left + symW + gap + nmW / 2, symX = left + symW / 2, copies = copies,
arrowD = ad, arrowX = (symW + gap + nmW) / 2 + LAY.nameArrowGap + ad * 1.25 / 2 }
end
function ui.arrowsXml(nv)
local box, sd = nv.arrowD * 1.25, LAY.nameShadow * nv.arrowD
local out = { string.format('<Panel id="nameArrows" active="false" offsetXY="%s"' ..
' width="%.1f" height="%.1f" color="%s" raycastTarget="false">', xyAttr(0, nv.y),
LAY.nameW + 2 * (LAY.nameArrowGap + box), nv.h, COL.clear) }
for _, a in ipairs({ { "nameDown", -1, CFG.nameArrows.down }, { "nameUp", 1, CFG.nameArrows.up } }) do
local x = a[2] * nv.arrowX
out[#out + 1] = textXml{ id = a[1] .. "Shadow", x = x + sd, y = -sd, w = box, h = box, text = a[3],
color = COL.nameShadow, size = nv.arrowD, extra = ' raycastTarget="false"' }
out[#out + 1] = textXml{ id = a[1] .. "Txt", x = x, y = 0, w = box, h = box, text = a[3],
color = COL.value, size = nv.arrowD, extra = ' raycastTarget="false"' }
out[#out + 1] = ui.hitXml{ id = a[1], x = x, y = 0, w = box, h = box, onClick = "onNameArrow",
onEnter = "onNameEnter", onExit = "onNameExit", tint = true }
end
out[#out + 1] = "</Panel>"
return table.concat(out)
end
function ui.buildContent()
ui.flyoutBgs, ui.flyoutBg, ui.flyBody = {}, {}, {}
ui.rawTexts = {}
SKILL.panels()
SKILL.registerFlyouts()
local flyouts = {}
local function flyout(id, xml)
flyouts[#flyouts + 1] = xml
ui.flyBody[id] = xml
end
local picker = ui.statusPickerXml()
flyout(PANELS.cond.id, ui.panelXml("cond"))
for _, st in ipairs(STATUSES) do
local prefix = ui.actionPanelOf(st.key)
flyout(PANELS[prefix].id, ui.panelXml(prefix))
end
for _, prefix in ipairs(SKILL.SPECIAL_ORDER) do
if PANELS[prefix] then flyout(PANELS[prefix].id, ui.panelXml(prefix)) end
end
ui.registerWeaponFlyouts()
for i = 1, weaponCount() do
flyout("pop_" .. i, ui.weaponPopupXml(i, weaponAt(i)))
end
ui.flyBgsXml, ui.flyAllXml = table.concat(ui.flyoutBgs), table.concat(flyouts)
local FULL, COMPACT, HEADXY = { fill = "FULL" }, { fill = "COMPACT" }, { fill = "HEADXY" }
local function layer(id)
return string.format('<Panel id="%s" active="', id), FULL, string.format('" width="%d"' ..
' height="%d" color="%s" raycastTarget="false">', LAY.cardW, LAY.cardH, COL.clear)
end
local x = { layer("cardBack") }
local back = {}
local frameArt, trimArt = looksArt()
if frameArt then
back[#back + 1] = string.format(
'<Image id="frameArt" offsetXY="%g %g" width="%g"' ..
' height="%g" color="%s" image="%s" preserveAspect="true" raycastTarget="false" />',
LAY.frameX, LAY.frameY, LAY.frameW, LAY.frameH,
looks.tint == "no" and "#FFFFFFff" or COL.frame, frameArt)
end
if trimArt then
back[#back + 1] = string.format(
'<Image id="frameTrim" offsetXY="%g %g" width="%g"' ..
' height="%g" color="%s" image="%s" preserveAspect="true" raycastTarget="false" />',
LAY.frameX, LAY.frameY, LAY.frameW, LAY.frameH, COL.frameTrim, trimArt)
end
if ui.glowing() then
back[#back + 1] = string.format(
'<Image id="statusGlow" offsetXY="%g 0" width="%g"' ..
' height="%g" color="%s" image="status_glow" raycastTarget="false" />',
(LAY.glowL + LAY.glowR) / 2, LAY.glowR - LAY.glowL, LAY.glowH, ui.glowColor())
end
back[#back + 1] = ui.activeXml()
ui.flyBack = table.concat(back)
x[#x + 1] = { fill = "FLYBACK" }
x[#x + 1] = string.format(
'<Panel id="clickBlock" width="%g" height="%g"' ..
' color="%s" raycastTarget="true" />',
LAY.blockW, LAY.blockH, frameArt and COL.clear or COL.frame)
if not frameArt then
local grad = hasAsset("hp_segment")
x[#x + 1] = string.format(
'<Image id="skillBack" offsetXY="0 %.1f" width="%g" height="%.1f"' ..
' color="%s"%s raycastTarget="false" />',
-(LAY.sideY + halfDiag(LAY.sideD) / 2), 2 * LAY.sideX, halfDiag(LAY.sideD),
grad and COL.skillBack or COL.dicePanel, imgAttr("hp_segment"))
end
x[#x + 1] = { fill = "FLYBGS" }
x[#x + 1] = "</Panel>"
x[#x + 1] = '<Panel id="cardHead" offsetXY="'
x[#x + 1] = HEADXY
x[#x + 1] = string.format('" width="%d" height="%d" color="%s" raycastTarget="false">',
LAY.cardW, LAY.cardH, COL.clear)
local e = LAY.compactEdge
x[#x + 1] = '<Image id="hpBack" active="'
x[#x + 1] = COMPACT
x[#x + 1] = string.format('" offsetXY="0 %g" width="%g" height="%g" color="%s" raycastTarget="false" />',
LAY.hpY, LAY.hpW + 2 * e, LAY.hpH + 2 * e, COL.hpBack)
x[#x + 1] = ui.hpBarXml()
local nv = ui.nameView()
for _, c in ipairs(nv.copies) do
local col = c[1] == "" and COL.value or COL.nameShadow
if nv.sym then
x[#x + 1] = textXml{ id = "fighterRank" .. c[1], x = nv.symX + c[2], y = nv.y + c[3], w = LAY.nameW,
h = nv.h, text = nv.sym, color = col, size = nv.symSize, extra = ' raycastTarget="false"' }
end
x[#x + 1] = textXml{ id = "fighterName" .. c[1], x = nv.nameX + c[2], y = nv.y + c[3], w = LAY.nameW,
h = nv.h, text = nv.name, color = col, size = nv.size, extra = ' raycastTarget="false"' }
end
x[#x + 1] = ui.hitXml{ id = "nameBtn", x = 0, y = nv.y, w = nv.w, h = nv.h,
onClick = "onNameClick", onEnter = "onNameEnter", onExit = "onNameExit" }
x[#x + 1] = ui.arrowsXml(nv)
x[#x + 1] = "</Panel>"
for _, piece in ipairs({ layer("cardBody") }) do x[#x + 1] = piece end
x[#x + 1] = ui.conditionBarXml()
x[#x + 1] = SKILL.barXml()
x[#x + 1] = ui.statBlockXml(TRAIT_RULES.saveContext())
ui.frontPart = {}
local function front(id, xml)
local open = xml:match("^<Panel[^>]*>")
local inner = xml:sub(#open + 1, -#"</Panel>" - 1)
local off = open:match(' offsetXY="([^"]*)"')
ui.frontPart[id] = { inner = inner, body = string.format('<Panel%s width="%s" height="%s" color="%s"' ..
' raycastTarget="false">', off and string.format(' offsetXY="%s"', off) or "", open:match(' width="([^"]*)"'),
open:match(' height="([^"]*)"'), COL.clear) .. inner .. "</Panel>" }
x[#x + 1] = open
x[#x + 1] = { front = id }
x[#x + 1] = "</Panel>"
end
x[#x + 1] = table.concat({ ACTIVATION.panelXml() })
x[#x + 1] = SKILL.infosXml()
front("dicePanel", ACTIVATION.diceXml())
ui.frontStack = { "outPanel", "recoveryPanel", "nervePanel" }
for _, id in ipairs(SKILL.infoIds or {}) do ui.frontStack[#ui.frontStack + 1] = id end
ui.frontStack[#ui.frontStack + 1] = "dicePanel"
local triggers = { onClick = "onTriggerClick", onEnter = "onTriggerEnter", onExit = "onTriggerExit" }
local function trigger(o)
for k, v in pairs(triggers) do o[k] = v end
o.frame = "diamond_frame"
if o.label then o.labelSize, o.labelD = LAY.diamondLabel(o.label, o.size), o.size end
return diamond(o)
end
local function glowXml(id, on, gx, gy, col, d)
local size, art = ui.turned(d or LAY.sideD, "diamond")
return string.format(
'<Image id="%s" active="%s" offsetXY="%g %g"' ..
'%s color="%s"%s raycastTarget="false" />',
id, tostring(on), gx, gy, size, ACTIVATION.litColor(col), art)
end
x[#x + 1] = string.format(
'<Panel id="statusBox" offsetXY="%s" width="%g" height="%g"' ..
' scale="1 1 1" color="%s" raycastTarget="false">', xyAttr(-LAY.statusRestX, 0), LAY.sideD, LAY.sideD, COL.clear)
local split, first, later = ACTIVATION.readyHalves()
local function halfXml(id, on, rot)
return string.format(
'<Image id="%s" active="%s" width="%g" height="%g"' ..
' rotation="0 0 %d" color="%s"%s raycastTarget="false" />', id, tostring(on), LAY.sideD, LAY.sideD,
rot, ACTIVATION.litColor(ACTIVATION.readyColor()), imgAttr("dice_half"))
end
local halves = hasAsset("dice_half") and (halfXml("readyHalf_S", later, 45) .. halfXml("readyHalf2_S", first, 225) ..
string.format('<Panel id="readySplit_S" active="%s" width="%g" height="%g"' ..
' color="%s" raycastTarget="false">%s</Panel>', tostring(split), LAY.readySplit, LAY.sideD * math.sqrt(2),
COL.clear, edgeLineXml(0, 0, LAY.sideD * math.sqrt(2), LAY.readySplit, 90, COL.diamond))) or ""
x[#x + 1] = trigger{ id = "btnStatus", size = LAY.sideD, x = 0, y = 0,
under = glowXml("readyGlow_S", fighter.activation == "ready" and not split, 0, 0, ACTIVATION.readyColor(),
LAY.sideD) .. halves ..
string.format('<Image id="statusFill_S" active="false"%s color="%s"%s raycastTarget="false" />',
ui.turned(LAY.sideD, "diamond"), ui.statusFill(statusDef(fighter.status)),
select(2, ui.turned(LAY.sideD, "diamond"))),
inner = ui.statusIconsXml() }
x[#x + 1] = "</Panel>"
local function glow(n)
local on, lost = ACTIVATION.readyLook(n)
return glowXml("readyGlow_" .. n, on, -LAY.sideX, n == 1 and LAY.sideY or -LAY.sideY,
lost or statusDef(fighter.status).color:sub(1, 7) .. "ff")
end
local typeIcon = fighter.category and "type_" .. tostring(fighter.category)
x[#x + 1] = trigger{ id = "btnActions", size = LAY.sideD, x = -LAY.sideX, y = LAY.sideY, under = glow(1),
icon = (typeIcon and hasAsset(typeIcon)) and typeIcon or "menu_actions", label = "A" }
x[#x + 1] = trigger{ id = "btnConditions", size = LAY.sideD, x = -LAY.sideX, y = -LAY.sideY, under = glow(2),
icon = "menu_conditions", label = "C" }
ui.wpnStandIn = {}
local function weaponDiamond(i)
local w, spot = weaponAt(i), LAY.weaponSpot(i)
if w then
local kind, glow = weaponType(w), TRAIT_RULES.glow(w)
local fxSize, fxArt = ui.turned(LAY.sideD, "diamond")
local fx = string.format(
'<Image id="fxGlow_%d" active="false" offsetXY="%g %g"' ..
'%s color="%s"%s raycastTarget="false" />',
i, spot.x, spot.y, fxSize, SKILL.glowColor(COL.valueUp), fxArt)
local icon = ui.resolveIcon(w.icon, "wpnIcon_" .. i) or ("wpn_" .. kind)
local role = TRAIT_RULES.roleLabel(w)
ui.wpnStandIn[i] = not hasAsset(icon) or nil
local d = LAY.sideD * LAY.iconPad
local size = LAY.diamondLabel("PRI", LAY.sideD)
local plate = not ui.wpnStandIn[i] and string.format(
'<Image id="wpnRolePlate_%d" active="%s" offsetXY="%g %g"' ..
' width="%.1f" height="%.1f" color="%s" raycastTarget="false" />',
i, tostring(role ~= nil), spot.x, spot.y, d, d * 0.5, COL.badge) or ""
local bw, bh = LAY.sideD, LAY.sideD
if not ui.wpnStandIn[i] then bw, bh = d, d * 0.5 end
local roleText = TRAIT_RULES.roleShown(w) and (plate .. textXml{ id = "wpnRole_" .. i, x = spot.x, y = spot.y, w = bw, h = bh,
text = role or "", size = fitSize("PRI", bw, bh, size, true), color = COL.iconText,
style = "Bold", extra = string.format(' active="%s"', tostring(role ~= nil)) }) or nil
return trigger{ id = "btnWeapon_" .. i, size = LAY.sideD, x = spot.x, y = spot.y,
icon = icon, label = WEAPON_TYPES[kind], iconId = "wpnType_" .. i,
iconActive = not (ui.wpnStandIn[i] and role),
under = glowXml("blockedGlow_" .. i, glow ~= nil, spot.x, spot.y,
glow or COL.weaponBlocked) .. fx,
inner = roleText }
end
return diamond{ id = "btnWeapon_" .. i, size = LAY.sideD, x = spot.x, y = spot.y,
frame = "diamond_frame", disabled = true }
end
for i = 1, #LAY.weaponSpots do x[#x + 1] = weaponDiamond(i) end
if weaponCount() > #LAY.weaponSpots then
local more = {}
for i = #LAY.weaponSpots + 1, weaponCount() do more[#more + 1] = weaponDiamond(i) end
x[#x + 1] = string.format(
'<Panel id="moreWeapons" active="false" width="%d"' ..
' height="%d" color="%s" raycastTarget="false">%s</Panel>',
LAY.cardW, LAY.cardH, COL.clear, table.concat(more))
end
x[#x + 1] = ui.statPlatesXml()
x[#x + 1] = picker
x[#x + 1] = { fill = "FLYOUTS" }
x[#x + 1] = "</Panel>"
local pieces, run = {}, {}
for _, v in ipairs(x) do
if type(v) == "table" then
pieces[#pieces + 1] = table.concat(run)
pieces[#pieces + 1] = v
run = {}
else
run[#run + 1] = v
end
end
pieces[#pieces + 1] = table.concat(run)
return pieces
end
ui.copyMark = {}
function ui.copyVisibility(n, key)
local vis = key ~= "all" and key or CFG.visibility
local watchers = CFG.visibility == "" or ("|" .. CFG.visibility .. "|"):find("|" .. ui.SPECTATOR .. "|", 1, true)
if n == 1 and key ~= "all" and watchers then vis = vis .. "|" .. ui.SPECTATOR end
return vis
end
function ui.buildXml(reuse, skip)
local content = reuse and ui.content
if not content then
content = ui.buildContent()
ui.content = content
end
local all, copies = {}, {}
local pos, size = ui.placement()
ui.placed = pos .. "|" .. size
for n, key in ipairs(ui.viewers) do
if not (skip and skip[key]) then
local out = {}
local vis = ui.copyVisibility(n, key)
ui.copyMark[key] = vis
out[#out + 1] = ui.rootXml(key, vis, pos, size, ui.visible)
local compact = view(key).compact == true
local prefix = { d = ' id="' .. key .. '_', mage = ' image="' .. ui.artTag(key) }
local fill = { FULL = tostring(not compact), COMPACT = tostring(compact), HEADXY = ui.headXY(compact),
FLYBGS = "", FLYOUTS = "", FLYBACK = "" }
if not ui.layered then
fill.FLYBGS = ui.flyBgsXml:gsub(' i([dm]a?g?e?)="', prefix)
fill.FLYOUTS = ui.flyAllXml:gsub(' i([dm]a?g?e?)="', prefix)
fill.FLYBACK = ui.flyBack:gsub(' i([dm]a?g?e?)="', prefix)
end
for _, piece in ipairs(content) do
if type(piece) == "table" and piece.front then
out[#out + 1] = ui.fronted and "" or (ui.frontPart[piece.front].inner:gsub(' i([dm]a?g?e?)="', prefix))
elseif type(piece) == "table" then
out[#out + 1] = fill[piece.fill]
else
out[#out + 1] = (piece:gsub(' i([dm]a?g?e?)="', prefix))
end
end
out[#out + 1] = "</Panel></Panel>"
copies[key] = table.concat(out)
all[#all + 1] = copies[key]
end
end
return table.concat(all), copies
end
function ui.rootXml(key, vis, pos, size, active)
local specks = ""
if ui.layered then
local speck = '<Panel offsetXY="%g %g" width="2" height="2" color="#00000001" raycastTarget="false" />'
specks = speck:format(-LAY.boundsW / 2, LAY.boundsH / 2) .. speck:format(LAY.boundsW / 2, -LAY.boundsH / 2)
end
return string.format(
'<Panel id="%s_mundaRoot" active="%s" position="%s"%s' ..
' width="%d" height="%d" color="%s" raycastTarget="false"%s>' ..
'<Panel id="%s_mundaTilt" rotation="%g 0 0" scale="%s" width="%d" height="%d" color="%s"' ..
' raycastTarget="false">%s',
key, tostring(active), pos,
ui.surfaces and "" or string.format(' rotation="0 0 %.1f"', view(key).yaw), LAY.cardW, LAY.cardH,
COL.clear, vis ~= "" and string.format(' visibility="%s"', vis) or "",
key, CFG.standAngle, size, LAY.cardW, LAY.cardH, COL.clear, specks)
end
function ui.layering()
return CFG.flyoutLayers ~= false and CFG.ownArt == true and ui.holding()
end
function ui.layerKey(key) return key .. "_fly" end
function ui.layerTag(key) return ui.artTag(key) .. "L_" end
function ui.backKey(key) return key .. "_back" end
function ui.backTag(key) return ui.artTag(key) .. "B_" end
function ui.frontKey(key) return key .. "_front" end
function ui.frontTag(key) return ui.artTag(key) .. "F_" end
function ui.scanFlyouts()
if ui.scanned == ui.content and ui.scanFronted == ui.fronted then return end
ui.scanned, ui.scanFronted = ui.content, ui.fronted
ui.flyOf, ui.backOf, ui.frontOf = {}, {}, {}
for f, body in pairs(ui.flyBody) do
for _, xml in ipairs({ body, ui.flyoutBg[f] or "" }) do
for id in xml:gmatch(' id="([^"]+)"') do ui.flyOf[id] = f end
end
end
for id in ui.flyBack:gmatch(' id="([^"]+)"') do ui.backOf[id] = true end
if not ui.fronted then return end
for p, part in pairs(ui.frontPart) do
for id in part.body:gmatch(' id="([^"]+)"') do ui.frontOf[id] = p end
end
end
function ui.frontXml(key, list)
local prefix = { d = ' id="' .. key .. '_', mage = ' image="' .. ui.frontTag(key) }
local pos, size = ui.placement()
local out = { CFG.lighterXml and ui.XML_DEFAULTS or "", ui.rootXml(key, ui.copyMark[key] or "", pos, size, false),
string.format('<Panel width="%d" height="%d" color="%s" raycastTarget="false">', LAY.cardW, LAY.cardH, COL.clear) }
for _, id in ipairs(list) do
local part = ui.frontPart[id]
out[#out + 1] = (part.body:gsub(' i([dm]a?g?e?)="', prefix))
end
out[#out + 1] = "</Panel></Panel></Panel>"
return table.concat(out), pos .. "|" .. size
end
function ui.layerXml(key, f)
local prefix = { d = ' id="' .. key .. '_', mage = ' image="' .. (f and ui.layerTag(key) or ui.backTag(key)) }
local function own(xml, open)
if open then xml = xml:gsub(' active="false"', ' active="true"', 1) end
return (xml:gsub(' i([dm]a?g?e?)="', prefix))
end
local pos, size = ui.placement()
local panel = string.format('<Panel id="%s_%%s" width="%d" height="%d" color="%s" raycastTarget="false">',
key, LAY.cardW, LAY.cardH, COL.clear)
if not f then
return table.concat({
CFG.lighterXml and ui.XML_DEFAULTS or "",
ui.rootXml(key, ui.copyMark[key] or "", pos, size, ui.visible),
panel:format("cardBack"):gsub(">$", ' active="' .. tostring(view(key).compact ~= true) .. '">'),
own(ui.flyBack), "</Panel>",
"</Panel></Panel>" }), pos .. "|" .. size
end
return table.concat({
CFG.lighterXml and ui.XML_DEFAULTS or "",
ui.rootXml(key, ui.copyMark[key] or "", pos, size, false),
panel:format("cardBack"), own(ui.flyoutBg[f] or "", true), "</Panel>",
panel:format("cardBody"), own(ui.flyBody[f], true), "</Panel>",
"</Panel></Panel>" }), pos .. "|" .. size
end
end
local setAttr
do
local sent, seeding = {}, false
local function surface(key)
local s = ui.surfaces
if s == nil then return self end
return s[key]
end
function setAttr(id, name, value, key)
if not ui.built then return end
key = key or ui.only
if not key then
for _, k in ipairs(ui.viewers) do setAttr(id, name, value, k) end
return
end
value = tostring(value)
local plain = value
if name == "image" and value ~= "" then value = ui.artTag(key) .. value end
local full = key .. "_" .. id
local c = full .. "|" .. name
if sent[c] == value then return end
sent[c] = value
if MPANEL then MPANEL.touch() end
if not seeding then
if ui.layered then
if ui.backOf and ui.backOf[id] then ui.toBack(key, id, name, plain) return end
if ui.route(key, id, name, plain, c) then return end
if id == "mundaRoot" or id == "cardBack" then ui.toBack(key, id, name, plain) end
end
local o = surface(key)
if o then o.UI.setAttribute(full, name, value) end
end
end
local function setText(id, text, key)
if not ui.built then return end
key = key or ui.only
if not key then
for _, k in ipairs(ui.viewers) do setText(id, text, k) end
return
end
text = tostring(text)
local full = key .. "_" .. id
local c = full .. "|#text"
if sent[c] == text then return end
sent[c] = text
if MPANEL then MPANEL.touch() end
if not seeding then
if ui.layered and ui.route(key, id, "#text", text, c) then return end
local o = surface(key)
if o then o.UI.setValue(full, text) end
end
end
function ui.toBack(key, id, name, value)
local o = surface(ui.backKey(key))
if not o then return end
if name == "image" and value ~= "" then value = ui.backTag(key) .. value end
o.UI.setAttribute(key .. "_" .. id, name, value)
end
ui.layers = {}
ui.fronts = {}
ui.flyDirty = {}
local function toLayer(L, key, id, name, value, tag)
local full = key .. "_" .. id
if name == "#text" then L.obj.UI.setValue(full, value) return end
if name == "image" and value ~= "" then value = tag .. value end
L.obj.UI.setAttribute(full, name, value)
end
function ui.route(key, id, name, value, c)
local f = ui.flyOf and ui.flyOf[id]
local p = ui.frontOf and ui.frontOf[id]
local L = ui.layers[key]
if not (f or p or id == "mundaRoot" or (L and L.hides[id])) then return false end
if f or p then
local d = ui.flyDirty[key]
if not d then d = {}; ui.flyDirty[key] = d end
d[c] = id
end
if L and L.ready and L.obj and (id == "mundaRoot" or (f and L.shown == f)) then
toLayer(L, key, id, name, value, ui.layerTag(key))
end
local F = ui.fronts[key]
if F and F.ready and F.obj and (id == "mundaRoot" or (p and F.has[p])) then
toLayer(F, key, id, name, value, ui.frontTag(key))
end
if f or p then return true end
return L ~= nil and name == "active" and L.hides[id] == true
end
local function setTextSize(id, size, w, h, key)
local t = textSize(size, w, h)
setAttr(id, "fontSize", t.fontSize, key)
if t.scaled then setAttr(id, "scale", t.scale, key) end
setAttr(id, "width", t.width, key)
setAttr(id, "height", t.height, key)
end
local FLYOUT_OF = { btnStatus = "statusPick", btnConditions = "conditionsPanel" }
local FLYOUTS = { "statusPick", "conditionsPanel" }
local HAS_BG = { conditionsPanel = true }
ui.IS_ACTIONS = {}
for _, st in ipairs(STATUSES) do
local f = PANELS[ui.actionPanelOf(st.key)].id
FLYOUTS[#FLYOUTS + 1], HAS_BG[f], ui.IS_ACTIONS[f] = f, true, true
end
ui.registerWeaponFlyouts = function()
for k in pairs(FLYOUT_OF) do if k:match("^btnWeapon_") then FLYOUT_OF[k] = nil end end
for k in pairs(HAS_BG) do if k:match("^pop_") then HAS_BG[k] = nil end end
for j = #FLYOUTS, 1, -1 do if FLYOUTS[j]:match("^pop_") then table.remove(FLYOUTS, j) end end
for i = 1, math.max(#LAY.weaponSpots, fighter and weaponCount() or 0) do
FLYOUT_OF["btnWeapon_" .. i] = "pop_" .. i
FLYOUTS[#FLYOUTS + 1] = "pop_" .. i
HAS_BG["pop_" .. i] = true
end
end
ui.registerWeaponFlyouts()
function SKILL.registerFlyouts()
local ours = {}
for _, id in pairs(SKILL.SPECIALS) do ours[id] = true end
for k in pairs(HAS_BG) do if ours[k] then HAS_BG[k], ui.IS_ACTIONS[k] = nil, nil end end
for j = #FLYOUTS, 1, -1 do if ours[FLYOUTS[j]] then table.remove(FLYOUTS, j) end end
for prefix in pairs(SKILL.SPECIALS) do
local P = PANELS[prefix]
if P then FLYOUTS[#FLYOUTS + 1], HAS_BG[P.id], ui.IS_ACTIONS[P.id] = P.id, true, true end
end
end
function ui.flyoutOf(trigger, key)
if trigger == "btnActions" then
local sp = PANELS[SKILL.special()]
if sp and key and view(key).actTab == "special" then return sp.id end
return PANELS[ui.actionPanelOf(fighter.status)].id
end
return FLYOUT_OF[trigger]
end
local function drawBox(id, kind)
setAttr(id, "color", ui.boxColor(kind))
end
function ui.growStatus(key, on)
local k = LAY.statusD / LAY.sideD
setAttr("statusBox", "scale", on and string.format("%g %g 1", k, k) or "1 1 1", key)
setAttr("statusBox", "offsetXY", xyAttr(-(on and LAY.statusX or LAY.statusRestX), 0), key)
setAttr("statusFill_S", "active", on, key)
if on then setAttr("statusFill_S", "color", ui.statusFill(statusDef(fighter.status)), key) end
for _, s in ipairs(STATUSES) do
if not hasAsset("status_" .. s.key) then
setAttr("statusIcon_" .. s.key, "color", on and COL.statusInk or COL.iconText, key)
end
end
end
local openedFlyout, redrawActions
function ui.showFlyout(id, key, quiet)
local changed = false
for _, f in ipairs(FLYOUTS) do
local was = sent[key .. "_" .. f .. "|active"] == "true"
if was ~= (f == id) then changed = true end
setAttr(f, "active", f == id, key)
if HAS_BG[f] then setAttr(f .. "Bg", "active", f == id, key) end
if f == id and not was and not quiet and not seeding then openedFlyout(f, key) end
if was and f ~= id and not seeding and f:match("^pop_%d+$") then
TRAIT_RULES.setAim(tonumber(f:match("%d+")), false)
TRAIT_RULES.setReroll(tonumber(f:match("%d+")), nil)
TRAIT_RULES.setReroll(tonumber(f:match("%d+")), nil, true)
TRAIT_RULES.measure(tonumber(f:match("%d+")), nil, true)
end
end
if ui.layered and not seeding then ui.layerShow(key, id and ui.flyBody[id] and id or nil) end
ui.growStatus(key, id == "statusPick")
if weaponCount() > #LAY.weaponSpots then
setAttr("moreWeapons", "active", tostring(id or ""):match("^pop_") ~= nil, key)
end
local v = view(key)
if v.hitHover and id ~= "pop_" .. v.hitHover then
v.hitHover = nil
TRAIT_RULES.lightSupport()
end
if v.costHover and id ~= "pop_" .. (tostring(v.costHover):match("^r?(%d+)") or "") then
v.costHover = nil
if not seeding then ACTIVATION.drawReady() end
end
if v.actHover then
local P = PANELS[tostring(v.actHover):match("^(.-)_%d+$") or ""]
if not P or P.id ~= id then
v.actHover = nil
if not seeding then ACTIVATION.drawReady() end
end
end
local mind = v.mindFrom
if mind then
local P = PANELS[mind:match("^(.-)_%d+$") or ""]
if not P or P.id ~= id then v.mindFrom = nil end
end
if v.open ~= id or (mind and not v.mindFrom) then
v.open = id
if not seeding then ui.redrawStats(key) end
end
if v.infoFrom and not v.infoFrom:match("^condBar_") and not seeding then
local P = PANELS[v.infoFrom:match("^(.-)_%d+$") or ""]
if not P or P.id ~= id then
v.infoHover, v.infoFrom = nil, nil
SKILL.drawInfo(key)
end
end
if not ui.IS_ACTIONS[id or ""] then v.actTab = nil end
end
function ui.layerOf(key)
local L = ui.layers[key]
if not L then
L = { hides = {}, token = 0 }
ui.layers[key] = L
end
return L
end
function ui.layerHides(f)
local hides = {}
if ui.IS_ACTIONS[f] or f == PANELS.cond.id then hides.statusBox = true end
return hides
end
local function unhide(key, id)
local o = surface(key)
if o then o.UI.setAttribute(key .. "_" .. id, "active", sent[key .. "_" .. id .. "|active"] or "true") end
end
function ui.layerHolder(L, lk, current, again)
if L.obj then return true end
local got = MUNDA_HOST.holders({ lk })
if got then
L.obj = got[lk]
return true
end
if not L.asking then
L.asking = true
Wait.condition(function()
L.asking = nil
if current() then again() end
end, function() return not current() or MUNDA_HOST.holders({ lk }) ~= nil end)
end
return false
end
function ui.layerBuild(L, key, xml, placed, tag, owns, place, after)
L.ready, L.token, L.placed = false, L.token + 1, placed
local token = L.token
L.obj.UI.setXml(xml, ui.buildAssetList(tag))
place(key, true)
local function ready()
if L.token ~= token or not L.obj then return end
if L.obj.UI.loading or ui.loading() then Wait.frames(ready, 1) return end
L.ready = true
local built, own = ui.contentSent or {}, ui.artTag(key)
for c, id in pairs(ui.flyDirty[key] or {}) do
if owns(id) and sent[c] ~= built[c:sub(#key + 2)] then
local name, value = c:match("|([^|]*)$"), sent[c]
if name == "image" and value:sub(1, #own) == own then value = value:sub(#own + 1) end
toLayer(L, key, id, name, value, tag)
end
end
if L.placed ~= ui.placed then
local pos, size = ui.placed:match("^(.-)|(.*)$")
L.obj.UI.setAttribute(key .. "_mundaRoot", "position", pos)
L.obj.UI.setAttribute(key .. "_mundaTilt", "scale", size)
L.placed = ui.placed
end
L.obj.UI.setAttribute(key .. "_mundaRoot", "active", tostring(ui.visible))
if after then after() end
end
Wait.frames(ready, 1)
end
function ui.layerShow(key, f)
local L = ui.layerOf(key)
L.want = f
if f == nil then
if L.shown and L.obj then L.obj.UI.setXml("") end
L.shown, L.ready, L.token = nil, false, L.token + 1
for id in pairs(L.hides) do unhide(key, id) end
L.hides = {}
return
end
if L.shown == f then return end
if not ui.layerHolder(L, ui.layerKey(key), function() return ui.layers[key] == L end, function()
if L.want and L.want ~= L.shown then ui.layerShow(key, L.want) end
end) then return end
local hides = ui.layerHides(f)
for id in pairs(L.hides) do
if not hides[id] then unhide(key, id) L.hides[id] = nil end
end
ui.scanFlyouts()
local xml, placed = ui.layerXml(key, f)
L.shown = f
ui.layerBuild(L, key, xml, placed, ui.layerTag(key), function(id) return ui.flyOf[id] == f end, ui.layerPlace,
function()
local o = surface(key)
for id in pairs(hides) do
if not L.hides[id] and o then o.UI.setAttribute(key .. "_" .. id, "active", "false") end
L.hides[id] = true
end
end)
end
function ui.frontLayer(key)
local F = ui.fronts[key]
if not F then
F = { has = {}, token = 0 }
ui.fronts[key] = F
end
return F
end
function ui.frontWant(key)
if view(key).compact or not ui.visible then return {} end
local function shown(id) return sent[key .. "_" .. id .. "|active"] == "true" end
local list, top = {}, nil
for _, id in ipairs(ui.frontStack or {}) do
if shown(id) then top = id end
end
if top and ui.frontPart[top] then list[1] = top end
return list
end
function ui.frontSync(key)
if not ui.fronted or seeding then return end
key = key or ui.only
if not key then
for _, k in ipairs(ui.viewers) do ui.frontSync(k) end
return
end
ui.frontShow(key, ui.frontWant(key))
end
function ui.frontShow(key, list)
local F = ui.frontLayer(key)
local sig = table.concat(list, "|")
F.want = sig
if sig == "" then
if F.shown and F.obj then F.obj.UI.setXml("") end
F.shown, F.ready, F.token, F.has = nil, false, F.token + 1, {}
return
end
if F.shown == sig then return end
if not ui.layerHolder(F, ui.frontKey(key), function() return ui.fronts[key] == F end, function()
if F.want ~= "" and F.want ~= F.shown then ui.frontSync(key) end
end) then return end
ui.scanFlyouts()
local xml, placed = ui.frontXml(key, list)
local has = {}
for _, id in ipairs(list) do has[id] = true end
F.shown, F.has = sig, has
ui.layerBuild(F, key, xml, placed, ui.frontTag(key), function(id) return has[ui.frontOf[id] or ""] == true end,
ui.frontPlace)
end
function ui.standLayer(L, key, force, pos, yaw, d)
if not (L and L.obj and L.shown) then return end
pos = pos or ui.heldAt or self.getPosition()
yaw = yaw or ui.heldYaw[key] or ((self.getRotation().y - (view(key).yaw or 0)) % 360)
if not force and L.at and L.at.x == pos.x and L.at.y == pos.y and L.at.z == pos.z and L.yaw == yaw then return end
L.at, L.yaw = { x = pos.x, y = pos.y, z = pos.z }, yaw
L.obj.setPosition(ui.behind(pos, yaw, d))
L.obj.setRotation({ 0, yaw, 0 })
end
function ui.layerPlace(key, force, pos, yaw)
ui.standLayer(ui.layers[key], key, force, pos, yaw, tonumber(CFG.layerBehind) or 0.01)
end
function ui.frontPlace(key, force, pos, yaw)
ui.standLayer(ui.fronts[key], key, force, pos, yaw, -(tonumber(CFG.frontBefore) or 0.01))
end
function ui.behind(pos, yaw, d)
local r = math.rad(yaw)
return { pos.x + d * math.sin(r), pos.y, pos.z + d * math.cos(r) }
end
function ui.holderKeys(viewers)
if not ui.layering() then return viewers end
local keys = {}
for _, key in ipairs(viewers) do keys[#keys + 1] = key end
for _, key in ipairs(viewers) do keys[#keys + 1] = ui.backKey(key) end
return keys
end
function ui.layersClose(viewers)
local seated, keep = {}, {}
for _, key in ipairs(viewers) do seated[key] = true end
for key, L in pairs(ui.layers) do
ui.layerShow(key, nil)
if seated[key] then
if L.obj then keep[#keep + 1] = ui.layerKey(key) end
else
ui.layers[key] = nil
end
end
for key, F in pairs(ui.fronts) do
ui.frontShow(key, {})
if seated[key] then
if F.obj then keep[#keep + 1] = ui.frontKey(key) end
else
ui.fronts[key] = nil
end
end
return keep
end
local function weaponContext(key)
local v = view(key)
local i = tonumber(tostring(v.open or ""):match("^pop_(%d+)$"))
local w = i and weaponAt(i)
local ctx = nil
for pi, p in ipairs((w and w.profiles) or {}) do
if isMelee(p) then
ctx = ctx or {}
ctx.melee = i
if hasTrait(p, TRAIT.unwieldy) then ctx.unwieldy = true end
if p.sucker or w.sucker then ctx.sucker = true end
elseif TRAIT_RULES.independent(p) then
ctx = ctx or {}
ctx.independent, ctx.ranged = TRAIT_RULES.independent(p), i
elseif v.profHover == i .. "_" .. pi and TRAIT_RULES.ammoState(w, p) == "combi"
and not TRAIT_RULES.aiming[w] then
ctx = ctx or {}
ctx.combi = i
end
end
local save, from = TRAIT_RULES.saveTrait()
if save then
ctx = ctx or {}
ctx.save, ctx.saveFrom = save, from
end
return ctx
end
function ui.drawStats(key)
if not key then
TRAIT_RULES.drawMarks()
SKILL.drawBurnt()
for _, k in ipairs(ui.viewers) do ui.drawStats(k) end
return
end
local v = view(key)
for _, c in ipairs(ui.statCells(v.statsHover or v.mindFrom ~= nil, weaponContext(key))) do
setText(c.id, c.text, key)
setAttr(c.id, "offsetXY", xyAttr(c.x, c.y), key)
setTextSize(c.id, c.size, c.w, c.h, key)
setAttr(c.id, "color", c.color, key)
end
for i, t in ipairs(ui.statTools(v)) do setAttr("statSet_" .. i, "active", t.set, key) end
SKILL.drawSources(key)
end
function SKILL.glowColor(c) return c:sub(1, 7) .. "B3" end
function SKILL.fxTint(c) return c:sub(1, 7) .. "80" end
function SKILL.drawSources(key)
local v = view(key)
local stat = v.statCol and (v.statsHover and STAT.hoverOrder() or CFG.statOrder)[v.statCol]
local lit = { item = {}, weapon = {}, condition = {} }
if stat then
for _, e in ipairs(STAT.effects(stat, weaponContext(key))) do
if e.i then lit[e.kind][e.i] = STAT.color(e.up, e.down, e.capped, e.wyrd) end
end
end
local changed = stat and (next(STAT.effects(stat, weaponContext(key))) ~= nil
or statEdited(stat) or pendingStats[stat] ~= nil)
v.barFx = stat and (next(lit.item) and SKILL.fxKey(stat, SKILL.off()) or (changed and "none")) or nil
SKILL.drawBar(key)
local owned = SKILL.fxStates and #SKILL.fxStates > 0 and SKILL.owned() or nil
for _, fx in ipairs(SKILL.fxStates or {}) do
local st = SKILL.fxStates[fx]
for _, it in ipairs(SKILL.fxItems(st, fx ~= st, owned)) do
setAttr("skillFx_" .. fx .. "_" .. it.bar, "color", SKILL.fxInk(it, st), key)
end
end
local pulse = ACTIVATION.pulse
for i = 1, weaponCount() do
if weaponAt(i) then
local c = lit.weapon[i] or (pulse and pulse.weapons[i] and pulse.color) or nil
if c then setAttr("fxGlow_" .. i, "color", SKILL.glowColor(c), key) end
setAttr("fxGlow_" .. i, "active", c ~= nil, key)
end
end
for i = 1, #CONDITIONS do
if lit.condition[i] then setAttr("condFx_" .. i, "color", SKILL.fxTint(lit.condition[i]), key) end
setAttr("condFx_" .. i, "active", lit.condition[i] ~= nil, key)
end
end
function ui.drawHp(key)
if not key then
for _, k in ipairs(ui.viewers) do ui.drawHp(k) end
return
end
local upTo = idNum(view(key).hpHover, "hpSeg") or 0
for i = 1, ui.hpMax() do
local s = ui.hpSegment(i, upTo)
setAttr("hpSeg_" .. i, "colors", s.colors, key)
setAttr("hpSeg_" .. i, "image", s.image, key)
end
setAttr("hpOut", "active", ui.hpOut(), key)
SKILL.drawBar(key)
end
ui.redrawStats = ui.drawStats
function ui.drawStatus()
for _, s in ipairs(STATUSES) do
setAttr("statusIcon_" .. s.key, "active", s.key == fighter.status)
end
if ui.glowing() then setAttr("statusGlow", "color", ui.glowColor()) end
ACTIVATION.drawReady()
local at = ui.statusSpots()
for _, s in ipairs(STATUSES) do
local p = at[s.key]
if p then setAttr("statusOptBox_" .. s.key, "offsetXY", xyAttr(p[1], p[2])) end
setAttr("statusOptBox_" .. s.key, "active", p ~= nil)
end
end
function ACTIVATION.attackCost(i, pi)
local w = weaponAt(i)
local p = w and w.profiles and w.profiles[pi]
if not p or fighter.activation ~= "active" or fighter.actionsLeft <= 0 then return 0 end
if profileDown(p) or not TRAIT_RULES.usable(p, w) then return 0 end
local key, cost = TRAIT_RULES.attackAction(w, p)
if cost == nil and ACTIVATION.prepaid(key) then return 0 end
local entry = ACTIONS[indexOf(ACTIONS, key) or 0]
return math.min(fighter.actionsLeft, cost or (entry and SKILL.cost(entry)) or 1)
end
function ACTIVATION.prepaid(key)
if key == "fight" then return fighter.usedActions.fight == true end
return (tonumber(fighter.shotsPaid) or 0) > 0
end
ACTIVATION.PULSE = {
fight = function(p) return isMelee(p) end,
shoot = function(p) return not isMelee(p) end,
braced_shot = function(p) return not isMelee(p) and hasTrait(p, TRAIT.heavy) end,
aimed_shot = function(p) return TRAIT_RULES.canAim(p) end,
}
function ACTIVATION.pulseWeapons(key)
local fits = ACTIVATION.PULSE[key]
if not fits then return false end
local lit = {}
for i = 1, weaponCount() do
for _, p in ipairs((weaponAt(i) or {}).profiles or {}) do
if fits(p) then lit[i] = true end
end
end
if next(lit) == nil then return false end
local c, token = ACTIVATION.actionGlow(key), {}
ACTIVATION.pulse = { weapons = lit, token = token, color = string.format("#%02X%02X%02Xff",
math.floor(c[1] * 255 + 0.5), math.floor(c[2] * 255 + 0.5), math.floor(c[3] * 255 + 0.5)) }
for _, k in ipairs(ui.viewers) do SKILL.drawSources(k) end
Wait.time(function()
if not (ACTIVATION.pulse and ACTIVATION.pulse.token == token) then return end
ACTIVATION.pulse = nil
for _, k in ipairs(ui.viewers) do SKILL.drawSources(k) end
end, tonumber(CFG.weaponFlash) or 1.5)
return true
end
function ACTIVATION.hoverSpends(key)
local v = view(key)
local prefix, n = tostring(v.actHover or ""):match("^(act_.+)_(%d+)$")
local P = PANELS[prefix or ""]
local a = P and P.list[tonumber(n)]
if a then
if a.roll or a.always or fighter.actionsLeft <= 0 then return 0 end
return math.min(fighter.actionsLeft, SKILL.cost(a))
end
local r, i, pi = tostring(v.costHover or ""):match("^(r?)(%d+)_(%d+)$")
if r == "r" then return ACTIVATION.reloadCost(tonumber(i), tonumber(pi)) end
return i and ACTIVATION.attackCost(tonumber(i), tonumber(pi)) or 0
end
function ACTIVATION.reloadCost(i, pi)
local w = weaponAt(i)
local p = w and w.profiles and w.profiles[pi]
local entry = ACTIONS[indexOf(ACTIONS, "reload") or 0]
if not (p and entry) or TRAIT_RULES.ammoState(w, p) ~= "out" then return 0 end
if fighter.activation ~= "active" or fighter.actionsLeft <= 0 then return 0 end
return math.min(fighter.actionsLeft, SKILL.cost(entry))
end
function ACTIVATION.spender(e, P) return not P.icon and not e.roll and not e.always end
function ui.drawReady()
local split, first, later = ACTIVATION.readyHalves()
local ready = ACTIVATION.litColor(ACTIVATION.readyColor())
setAttr("readyGlow_S", "active", fighter.activation == "ready" and not split)
setAttr("readyGlow_S", "color", ready)
if hasAsset("dice_half") then
setAttr("readyHalf_S", "active", later)
setAttr("readyHalf2_S", "active", first)
setAttr("readySplit_S", "active", split)
setAttr("readyHalf_S", "color", ready)
setAttr("readyHalf2_S", "color", ready)
end
setAttr("activeMark", "active", ui.activeShown())
for n = 1, ui.activeParts or 0 do setAttr("activeMark_" .. n, "color", ui.activeColor()) end
local lost = {}
for n = 1, 2 do
local on = nil
on, lost[n] = ACTIVATION.readyLook(n)
setAttr("readyGlow_" .. n, "active", on)
end
for _, key in ipairs(ui.viewers) do
local after = fighter.actionsLeft - ACTIVATION.hoverSpends(key)
for n = 1, 2 do
local spent = fighter.actionsLeft >= 3 - n and after < 3 - n
setAttr("readyGlow_" .. n, "color", lost[n] and ACTIVATION.litColor(lost[n]) or ui.actionLit(spent), key)
end
end
ACTIVATION.drawReach()
end
ACTIVATION.drawReady = ui.drawReady
function ACTIVATION.hoverEnter(key, field, id)
local v = view(key)
v[field .. "Token"] = (v[field .. "Token"] or 0) + 1
if v[field] == id then return end
v[field] = id
ui.drawReady()
end
function ACTIVATION.hoverLeave(key, field, id)
local v = view(key)
if v[field] ~= id then return end
local tk = field .. "Token"
v[tk] = (v[tk] or 0) + 1
local token = v[tk]
Wait.time(function()
if token ~= v[tk] or v[field] ~= id then return end
v[field] = nil
ui.drawReady()
end, CFG.popupLinger)
end
function ACTIVATION.draw()
setAttr("outPanel", "active", fighter.outOfAction == true)
if fighter.outOfAction then
local W, _, _, titleH = ACTIVATION.geometry(LAY.midBtnH)
local t = ACTIVATION.outTitle()
setText("outTitle", t)
setTextSize("outTitle", fitSize(t, W * 0.9, titleH, LAY.midTitleFont, true), W * 0.9, titleH)
end
setAttr("recoveryPanel", "active", ACTIVATION.isOpen())
setAttr("recoveryRow", "active", not ACTIVATION.doomed())
setAttr("recoveryDoom", "active", ACTIVATION.doomed())
if fighter.recovery then setText("recoveryValTxt", tostring(fighter.recovery.dice)) end
setAttr("nervePanel", "active", ACTIVATION.nerveOpen())
if ACTIVATION.nerve then
local v, s = ACTIVATION.nerveValue(), LAY.midDiamond * LAY.iconPad
setText("nerveValTxt", v)
setTextSize("nerveValTxt", fitSize(v, s, s, LAY.midBtnFont, true), s, s)
setAttr("nerveValTxt", "color", ACTIVATION.nerveInk())
local head, stat = ACTIVATION.nerveTexts()
setText("nerveTitle", head.text)
setTextSize("nerveTitle", head.size, head.w, head.h)
setAttr("nerveTitle", "color", head.ink)
setText("nerveStat", stat.text)
setTextSize("nerveStat", stat.size, stat.w, stat.h)
setAttr("nerveStat", "offsetXY", xyAttr(stat.x, stat.y))
end
setAttr("nerveConfirm", "active", ACTIVATION.nerveAsks())
local asking = ACTIVATION.questioning()
setAttr("nerveRow", "active", not asking)
setAttr("nerveQuestion", "active", asking)
setAttr("nerveQGo", "active", not (ACTIVATION.asksPair() or ACTIVATION.asksYes() or ACTIVATION.asksSkip()))
setAttr("nerveQPair", "active", ACTIVATION.asksPair())
setAttr("nerveQYes", "active", ACTIVATION.asksYes())
setAttr("nerveQSkip", "active", ACTIVATION.asksSkip())
if ACTIVATION.asksPair() then
setText("nerveCoverTxt", ACTIVATION.coverText())
setAttr("nerveCoverTxt", "color", ACTIVATION.coverInk())
end
ui.frontSync()
SKILL.drawBar()
end
function ui.drawName()
local v = ui.nameView()
for _, c in ipairs(v.copies) do
if v.sym then
setTextSize("fighterRank" .. c[1], v.symSize, LAY.nameW, v.h)
setAttr("fighterRank" .. c[1], "offsetXY", xyAttr(v.symX + c[2], v.y + c[3]))
end
setText("fighterName" .. c[1], v.name)
setTextSize("fighterName" .. c[1], v.size, LAY.nameW, v.h)
setAttr("fighterName" .. c[1], "offsetXY", xyAttr(v.nameX + c[2], v.y + c[3]))
end
setAttr("nameBtn", "width", string.format("%g", v.w))
local sd = LAY.nameShadow * v.arrowD
for id, side in pairs({ nameDown = -1, nameUp = 1 }) do
setAttr(id .. "Shadow", "offsetXY", xyAttr(side * v.arrowX + sd, -sd))
setAttr(id .. "Txt", "offsetXY", xyAttr(side * v.arrowX, 0))
setAttr(id, "offsetXY", xyAttr(side * v.arrowX, 0))
end
end
function ui.drawArrows(key)
for _, k in ipairs(key and { key } or ui.viewers) do
setAttr("nameArrows", "active", view(k).nameHover == true and not (MPANEL and MPANEL.on), k)
end
end
function ACTIVATION.drawDice()
local v = ACTIVATION.diceView()
setAttr("dicePanel", "active", v.on)
if not v.on then ui.frontSync() return end
setAttr("diceWait", "active", v.rolling)
local function size(id, d)
local t = string.format("%.1f", d)
setAttr(id, "width", t)
setAttr(id, "height", t)
end
for i, s in ipairs(v.slots) do
local id, f, D = "_" .. i, s.face, s.D
setAttr("dieSlot" .. id, "active", s.on)
if s.on then
setAttr("dieSlot" .. id, "offsetXY", xyAttr(s.x, s.y))
size("dieSlot" .. id, D)
local plain = f.cart == nil
setAttr("dieEdge" .. id, "active", plain)
setAttr("dieFace" .. id, "active", plain)
if plain then
size("dieEdge" .. id, D)
setAttr("dieEdge" .. id, "color", f.ink)
size("dieFace" .. id, ACTIVATION.faceSide(D))
setAttr("dieFace" .. id, "color", ui.gradTint(f.fill))
end
if hasAsset("dice_half") then
setAttr("dieHalf" .. id, "active", f.half ~= nil)
if f.half then
size("dieHalf" .. id, ACTIVATION.faceSide(D))
setAttr("dieHalf" .. id, "color", f.half)
end
end
if hasAsset("dice_ammo") then
setAttr("dieAmmo" .. id, "active", not plain)
if not plain then
size("dieAmmo" .. id, f.cart)
setAttr("dieAmmo" .. id, "color", f.cartInk)
end
for _, part in ipairs(ACTIVATION.cartTexts(f)) do
local pid = part.id .. id
setAttr(pid, "active", part.on)
if part.on then
setText(pid, part.text)
setAttr(pid, "offsetXY", xyAttr(part.x, part.y))
setTextSize(pid, part.size, part.w, part.h)
end
end
end
for k = 1, #ACTIVATION.PIP_SPOTS do
local pid = "diePip" .. id .. "_" .. k
setAttr(pid, "active", f.pips[k] == true)
if f.pips[k] then
local px, py, pw = ACTIVATION.pipAt(k, ACTIVATION.markSide(D))
setAttr(pid, "offsetXY", xyAttr(px, py))
size(pid, pw)
setAttr(pid, "color", f.ink)
end
end
setAttr("dieNum" .. id, "active", f.num ~= nil)
if f.num then
setText("dieNum" .. id, f.num)
setAttr("dieNum" .. id, "color", f.numInk)
setAttr("dieNum" .. id, "offsetXY", xyAttr(f.numX, f.numY))
setTextSize("dieNum" .. id, f.numSize, f.numW, f.numH)
end
setAttr("dieIcon" .. id, "active", f.icon ~= nil)
if f.icon then
setAttr("dieIcon" .. id, "image", f.icon)
setAttr("dieIcon" .. id, "color", f.iconInk)
setAttr("dieIcon" .. id, "offsetXY", xyAttr(f.iconX, 0))
size("dieIcon" .. id, f.iconD)
end
setAttr("dieMark" .. id, "active", f.mark ~= nil)
if f.mark then
setAttr("dieMark" .. id, "color", f.markInk)
setAttr("dieMark" .. id, "offsetXY", xyAttr(f.markX, 0))
setTextSize("dieMark" .. id, f.markSize, f.markW, ACTIVATION.markSide(D) * 0.84)
end
for k, g in ipairs(s.tags) do
local tid, xid = "dieTag" .. id .. "_" .. k, "dieTagTxt" .. id .. "_" .. k
setAttr(tid, "active", g.on)
setAttr(xid, "active", g.on)
if g.on then
setAttr(tid, "color", g.ink)
setAttr(tid, "offsetXY", xyAttr(g.x, g.y))
setAttr(tid, "width", string.format("%.1f", g.w))
setAttr(tid, "height", string.format("%.1f", g.h))
setText(xid, g.text)
setAttr(xid, "offsetXY", xyAttr(g.x, g.y))
local t = ACTIVATION.tagText(g)
setAttr(xid, "fontSize", t.fontSize)
setAttr(xid, "scale", t.scale)
setAttr(xid, "width", t.width)
setAttr(xid, "height", t.height)
end
end
end
end
local b = v.sum or {}
setAttr("diceSum", "active", b.text ~= nil)
if b.text then
setText("diceSum", b.text)
setAttr("diceSum", "color", b.ink)
setAttr("diceSum", "offsetXY", xyAttr(b.x, 0))
setTextSize("diceSum", b.size, b.w / FIT + 2, b.size * 1.25)
end
setAttr("diceSumIcon", "active", b.icon ~= nil)
if b.icon then
setAttr("diceSumIcon", "image", b.icon)
setAttr("diceSumIcon", "color", b.ink)
setAttr("diceSumIcon", "offsetXY", xyAttr(b.x, 0))
size("diceSumIcon", b.d)
end
local a = v.ammo
setAttr("ammoSum", "active", a ~= nil)
if a then
setText("ammoSum", a.text)
setAttr("ammoSum", "color", a.ink)
setAttr("ammoSum", "offsetXY", xyAttr(a.x, 0))
setTextSize("ammoSum", a.size, a.w / FIT + 2, a.size * 1.25)
end
local l = v.best or {}
setAttr("diceBest", "active", l.text ~= nil)
if l.text then
setText("diceBest", l.text)
setAttr("diceBest", "color", l.ink)
setAttr("diceBest", "offsetXY", xyAttr(l.x, 0))
setTextSize("diceBest", l.size, l.w / FIT + 2, l.size * 1.25)
end
setAttr("diceBestIcon", "active", l.icon ~= nil)
if l.icon then
setAttr("diceBestIcon", "image", l.icon)
setAttr("diceBestIcon", "color", l.ink)
setAttr("diceBestIcon", "offsetXY", xyAttr(l.x, 0))
size("diceBestIcon", l.d)
end
for k = 1, 2 do
local t, id = v.lines and v.lines[k] or {}, "diceLine_" .. k
setAttr(id, "active", t.text ~= nil)
if t.text then
setText(id, t.text)
setAttr(id, "color", t.ink)
setAttr(id, "offsetXY", xyAttr(0, t.y))
setTextSize(id, t.size, t.w / FIT + 2, t.size * 1.25)
end
end
ui.frontSync()
end
function ACTIVATION.rolling(title, mod, modInk)
ACTIVATION.roll = { title = title, mod = mod, modInk = modInk, rolling = true }
ACTIVATION.rollToken = (ACTIVATION.rollToken or 0) + 1
ACTIVATION.drawDice()
SKILL.drawBar()
end
function ACTIVATION.showDice(roll)
ACTIVATION.roll = roll
ACTIVATION.rollToken = (ACTIVATION.rollToken or 0) + 1
roll.held = true
ACTIVATION.drawDice()
SKILL.drawBar()
Wait.time(function()
if ACTIVATION.roll ~= roll then return end
roll.held = nil
if not next(ACTIVATION.rollHover) and not ACTIVATION.leaving then ACTIVATION.hideDice() end
end, CFG.diceShow)
end
function ACTIVATION.hideDice()
ACTIVATION.roll, ACTIVATION.rollHover, ACTIVATION.leaving = nil, {}, nil
ACTIVATION.rollToken = (ACTIVATION.rollToken or 0) + 1
ACTIVATION.drawDice()
SKILL.drawBar()
end
ACTIVATION.rollHover = {}
function ACTIVATION.rollEnter(key)
if not ACTIVATION.roll then return end
ACTIVATION.rollHover[key] = true
ACTIVATION.leaveToken = (ACTIVATION.leaveToken or 0) + 1
ACTIVATION.leaving = nil
end
function ACTIVATION.rollLeave(key)
if not ACTIVATION.rollHover[key] then return end
ACTIVATION.rollHover[key] = nil
ACTIVATION.leaveToken = (ACTIVATION.leaveToken or 0) + 1
local t, roll = ACTIVATION.leaveToken, ACTIVATION.roll
ACTIVATION.leaving = t
Wait.time(function()
if ACTIVATION.leaving == t then ACTIVATION.leaving = nil end
if t == ACTIVATION.leaveToken and roll and ACTIVATION.roll == roll and not roll.rolling
and not roll.held and not next(ACTIVATION.rollHover) then
ACTIVATION.hideDice()
end
end, CFG.diceLeave or CFG.popupLinger)
end
function ui.drawToggle(prefix, i, key)
local P = PANELS[prefix]
local c = ui.panelLayout(prefix)[i]
local look = ui.entryLook(P, P.list[i], key)
setAttr(prefix .. "Bg_" .. i, "color", look.fill, key)
setAttr(prefix .. "Dia_" .. i, "color", look.fill, key)
setAttr(prefix .. "Txt_" .. i, "color", look.ink, key)
setText(prefix .. "Txt_" .. i, look.label, key)
setTextSize(prefix .. "Txt_" .. i, fitSize(look.label, c.textW, c.h, LAY.popS.valueFont, true),
c.textW, c.h, key)
if P.icon then return end
setAttr(prefix .. "Cost_" .. i, "color", look.costInk, key)
local e = P.list[i]
if not (e.icon and hasAsset(e.icon)) then
local d, cost = c.dd * LAY.popS.costPad, tostring(SKILL.costOf(e) or "")
setText(prefix .. "Cost_" .. i, cost, key)
setTextSize(prefix .. "Cost_" .. i, fitSize(cost, d, d, LAY.popS.valueFont, true), d, d, key)
end
end
function ui.drawActions(key)
if not key then
for _, k in ipairs(ui.viewers) do ui.drawActions(k) end
return
end
local prefixes = {}
for _, prefix in ipairs(SKILL.SPECIAL_ORDER) do prefixes[#prefixes + 1] = prefix end
for _, st in ipairs(STATUSES) do prefixes[#prefixes + 1] = ui.actionPanelOf(st.key) end
for _, prefix in ipairs(prefixes) do
for i = 1, #((PANELS[prefix] or {}).list or {}) do ui.drawToggle(prefix, i, key) end
end
end
redrawActions = ui.drawActions
function SKILL.drawInfo(key)
if not key then
for _, k in ipairs(ui.viewers) do SKILL.drawInfo(k) end
return
end
local v, owned = view(key), SKILL.owned()
local it = owned[v.skillHover or 0]
if it and it.state ~= SKILL.state(v) then v.skillHover = nil end
local shown = v.infoHover or (v.barInfo and v.skillHover and "skillInfo_" .. v.skillHover)
for _, id in ipairs(SKILL.infoIds or {}) do setAttr(id, "active", shown == id, key) end
end
function SKILL.drawBar(key)
if not key then
for _, k in ipairs(ui.viewers) do SKILL.drawBar(k) end
return
end
local shown = SKILL.state(view(key))
setAttr("skillState_roll", "active", shown == "roll", key)
setAttr("skillState_target", "active", shown == "target", key)
if shown == "target" then
local t = SKILL.targetTitle(view(key))
setText("targetTitle", t.text, key)
setAttr("targetTitle", "color", t.ink, key)
setTextSize("targetTitle", t.size, t.w, LAY.skillBand, key)
if hasAsset("target_mark") then
for _, m in ipairs(SKILL.TARGET_MARKS) do setAttr(m[1], "active", t.icon == true, key) end
end
for _, m in ipairs(t.icon and SKILL.TARGET_MARKS or {}) do
local d = string.format("%.1f", t.d)
setAttr(m[1], "offsetXY", xyAttr(m[2] * t.ix, 0), key)
setAttr(m[1], "width", d, key)
setAttr(m[1], "height", d, key)
setAttr(m[1], "color", t.ink, key)
end
end
if shown == "roll" then
local t = SKILL.rollTitle()
setText("rollTitle", t.text, key)
setAttr("rollTitle", "offsetXY", xyAttr(t.x, 0), key)
setTextSize("rollTitle", t.size, t.w, LAY.skillBand, key)
setAttr("rollTitleMod", "active", t.mod ~= "", key)
if t.mod ~= "" then
setText("rollTitleMod", t.mod, key)
setAttr("rollTitleMod", "color", t.modInk, key)
setAttr("rollTitleMod", "offsetXY", xyAttr(t.mx, 0), key)
setTextSize("rollTitleMod", t.size, t.w, LAY.skillBand, key)
end
end
for state = 1, #SKILL.KINDS do setAttr("skillState_" .. state, "active", state == shown, key) end
for _, fx in ipairs(SKILL.fxStates or {}) do setAttr("skillState_" .. fx, "active", fx == shown, key) end
SKILL.drawInfo(key)
end
function SKILL.drawWyrd()
for _, it in ipairs(SKILL.owned()) do
if it.kind == "skill" and it.type == "wyrd" and STAT.works(it) then
setAttr("skillTxt_" .. it.bar, "color", SKILL.ink(it))
setText("skillTxt_" .. it.bar, SKILL.label(it))
for _, fx in ipairs(SKILL.fxStates or {}) do
if SKILL.fxStates[fx] and it.maintained and (it.maintained[SKILL.fxStates[fx]] or 0) ~= 0 then
setText("skillFx_" .. fx .. "_" .. it.bar, SKILL.label(it))
end
end
end
end
end
function SKILL.drawBurnt()
for _, it in ipairs(SKILL.owned()) do
if SKILL.savesShown(it) and (it.kind ~= "skill" or STAT.works(it)) then
setText("skillTxt_" .. it.bar, SKILL.label(it))
end
if (it.burns or it.spends or it.firstCheck or SKILL.switchable(it)) and (it.kind ~= "skill" or STAT.works(it)) then
setAttr("skillTxt_" .. it.bar, "color", SKILL.ink(it))
end
end
end
function ui.drawConditionBar()
local slots = ui.conditionSlots()
for i, c in ipairs(CONDITIONS) do
local s, n = slots[i], conditionCount(c.key)
if s then
setAttr("condSlot_" .. i, "offsetXY", xyAttr(s.x, s.y))
local badge, size = ui.stackBadge(n)
setText("condCount_" .. i, badge)
local bw, bh = ui.badgePlate()
setTextSize("condCount_" .. i, size, bw, bh)
setAttr("condBadge_" .. i, "active", n >= 2)
end
setAttr("condSlot_" .. i, "active", s ~= nil)
if not s then
for _, key in ipairs(ui.viewers) do
local v = view(key)
if v.infoFrom == "condBar_" .. i then
v.infoHover, v.infoFrom = nil, nil
if not seeding then SKILL.drawInfo(key) end
end
end
end
end
end
function TRAIT_RULES.perViewer(key, fn)
key = key or ui.only
local keys = key and { key } or {}
if not key then
for _, k in ipairs(ui.viewers) do
if view(k).targetMulti then keys = ui.viewers break end
end
end
if #keys == 0 then return fn() end
local was, wasMulti = ui.only, TRAIT_RULES.multi
for _, k in ipairs(keys) do
ui.only, TRAIT_RULES.multi = k, view(k).targetMulti == true or nil
local ok, err = pcall(fn)
ui.only, TRAIT_RULES.multi = was, wasMulti
if not ok then error(err, 0) end
end
end
local drawProfileNow
function ui.drawProfile(i, pi, key)
TRAIT_RULES.perViewer(key, function() drawProfileNow(i, pi) end)
end
function drawProfileNow(i, pi)
local p = weaponAt(i) and weaponAt(i).profiles[pi]
if not p then return end
local v = ui.profileView(i, pi, p)
local tag = function(t) return string.format("%s_%d_%d", t, i, pi) end
drawBox(tag("prof"), v.box)
local g = ui.popupGeom(weaponAt(i))
for ci, col in ipairs(PROFILE_COLS) do
if g.shown[ci] and showsCol(p, col.key) then
local id = string.format("%s_%d", tag("pval"), ci)
local val, tint = TRAIT_RULES.value(weaponAt(i), p, col.key)
setText(id, val)
setAttr(id, "color", tint)
setTextSize(id, fitSize(val, g.need[ci], g.hd, LAY.popS.valueFont, true), g.need[ci], g.hd)
end
end
for _, k in ipairs({ "", "2" }) do
local id = tag("ptraits" .. k)
setText(id, v.segs and "" or v.traits["text" .. k])
setAttr(id, "color", v.traits.color)
setAttr(id, "offsetXY", xyAttr(0, v.traits["y" .. k]))
setTextSize(id, v.traits.size, g.traitW, v.traits.h)
end
for n = 1, TRAIT_RULES.segRoom(weaponAt(i), p, g) do
local s = v.segs and v.segs[n] or { x = 0, y = v.traits.y, w = 0, h = v.traits.h, text = "",
color = v.traits.color }
local id = tag("ptseg") .. "_" .. n
setText(id, s.text)
setAttr(id, "color", s.color)
setAttr(id, "offsetXY", xyAttr(s.x, s.y))
setTextSize(id, v.traits.size, s.w / FIT + 2, s.h)
if s.mark == TRAIT.reliable then
setAttr(tag("prelBtn"), "offsetXY", xyAttr(s.x, s.y))
setAttr(tag("prelBtn"), "width", string.format("%.1f", s.w + 8))
end
if s.chem then
local id2 = tag("pchem") .. "_" .. s.chem.n
setAttr(id2, "offsetXY", xyAttr(s.x, s.y))
setAttr(id2, "width", string.format("%.1f", s.w + 8))
end
end
for ci, col in ipairs(PROFILE_COLS) do
if col.key == "Hit" and g.shown[ci] and showsCol(p, col.key) and TRAIT_RULES.hitButton(p) then
setAttr(tag("phitEdge"), "active", TRAIT_RULES.reroll[weaponAt(i)] ~= nil)
end
if col.key == "Wnd" and g.shown[ci] and showsCol(p, col.key) and TRAIT_RULES.woundRolls(p) then
setAttr(tag("pwndEdge"), "active", TRAIT_RULES.woundReroll[weaponAt(i)] ~= nil)
end
end
setText(tag("psecond"), v.second.text)
setAttr(tag("psecond"), "color", v.second.color)
setTextSize(tag("psecond"), v.second.size, g.cellW, g.hd)
if v.rapidFire then
for k = 1, #PROFILE_MODES do setAttr(tag("pmode") .. "_" .. k, "active", k == v.mode) end
end
if v.melee then return end
local rv = TRAIT_RULES.rangeView(weaponAt(i), p, g)
if rv then
setAttr(tag("prange"), "active", rv.on)
setAttr(tag("prange"), "offsetXY", xyAttr(rv.x, g.hd / 2))
setTextSize(tag("prange"), rv.size, rv.w, g.hd)
end
setAttr(tag("paimEdge"), "active", v.aim.on)
for k in ipairs(PROFILE_MODES) do
if k == 1 or v.rapidFire then
local id, a = tag("pmode") .. "_" .. k, v.aim.modes[k]
setAttr(id, "color", v.aim.color)
setAttr(id, "offsetXY", xyAttr(a.x, 0))
setTextSize(id, a.size, g.cellW, g.hd)
end
end
setAttr(tag("paimSign"), "active", v.aim.on)
setAttr(tag("paimSign"), "offsetXY", xyAttr(v.aim.signX, 0))
setTextSize(tag("paimSign"), v.aim.signSize, g.cellW, g.hd)
end
function TRAIT_RULES.setAim(i, on)
local w = weaponAt(i)
if not w or (TRAIT_RULES.aiming[w] == true) == (on == true) then return end
TRAIT_RULES.aiming[w] = on and true or nil
for pi = 1, #(w.profiles or {}) do ui.drawProfile(i, pi) end
ui.drawStats()
end
function TRAIT_RULES.setReroll(i, how, wound)
local w = weaponAt(i)
local t = wound and TRAIT_RULES.woundReroll or TRAIT_RULES.reroll
if not w or t[w] == how then return end
t[w] = how
for pi = 1, #(w.profiles or {}) do ui.drawProfile(i, pi) end
end
function TRAIT_RULES.drawMarks()
for i = 1, weaponCount() do
local w = weaponAt(i)
for pi, p in ipairs((w and w.profiles) or {}) do
if TRAIT_RULES.marked(p, w) then ui.drawProfile(i, pi) end
end
end
end
function TRAIT_RULES.drawGlows(key)
TRAIT_RULES.perViewer(key, function()
for i = 1, weaponCount() do
local w = weaponAt(i)
if w then
local col = TRAIT_RULES.glow(w)
setAttr("blockedGlow_" .. i, "color", ACTIVATION.litColor(col or COL.weaponBlocked))
setAttr("blockedGlow_" .. i, "active", col ~= nil)
if TRAIT_RULES.roleShown(w) then
local role = TRAIT_RULES.roleLabel(w)
if role then setText("wpnRole_" .. i, role) end
setAttr("wpnRole_" .. i, "active", role ~= nil)
if ui.wpnStandIn and ui.wpnStandIn[i] then
setAttr("wpnType_" .. i, "active", role == nil)
else
setAttr("wpnRolePlate_" .. i, "active", role ~= nil)
end
end
end
end
end)
end
function TRAIT_RULES.drawWeapons(key)
TRAIT_RULES.perViewer(key, function()
TRAIT_RULES.drawGlows()
for i = 1, weaponCount() do
local w = weaponAt(i)
for pi = 1, #((w and w.profiles) or {}) do ui.drawProfile(i, pi) end
end
end)
end
function TRAIT_RULES.measure(i, player, draw)
local R, w = TRAIT_RULES, weaponAt(i)
local gap, aim, asked, changed = nil, nil, player == nil, false
for _, p in ipairs((w and w.profiles) or {}) do
local sr, lr = R.marksman(p)
if sr and not asked then
if R.gapTo then gap, aim = R.gapTo(player) end
asked = true
end
local void = gap and aim and tonumber(aim.void)
local on = (sr and gap and ((void and gap <= void + CFG.engageSlack)
or (gap > sr + CFG.engageSlack and gap <= lr + CFG.engageSlack))) and true or nil
changed = changed or on ~= R.longShot[p]
R.longShot[p] = on
end
if changed and draw then
for pi = 1, #w.profiles do ui.drawProfile(i, pi) end
end
return changed
end
function TRAIT_RULES.dropAims()
local R = TRAIT_RULES
for i = 1, weaponCount() do
local w = weaponAt(i)
if w and R.aiming[w] then
local may = false
for _, p in ipairs(w.profiles or {}) do may = may or R.mayAim(w, p) end
if not may then R.setAim(i, false) end
end
end
end
function TRAIT_RULES.shotFired(w, p, attack)
local R = TRAIT_RULES
if attack.free == "independent" then return end
if not attack.melee then fighter.aimedShot = nil end
if attack.melee or fighter.activation ~= "active" or fighter.status == "engaged" then return end
local function close()
for i = 1, weaponCount() do
if weaponAt(i) then weaponAt(i).gunfight = nil end
end
end
if attack.free == "dance" then
close()
fighter.danceReady = nil
fighter.shots = fighter.shots or {}
fighter.shots[#fighter.shots + 1] = attack.action
if hasTrait(p, TRAIT.light) and #SKILL.with("gunfighter") > 0 then w.gunfight = true end
elseif attack.free == "gunfighter" then
close()
elseif attack.free == "assault" or attack.cost == nil then
close()
fighter.danceReady = nil
if attack.free then fighter.assaulted = true else
fighter.shots = fighter.shots or {}
fighter.shots[#fighter.shots + 1] = attack.action
end
if attack.action == "shoot" and hasTrait(p, TRAIT.light) and #SKILL.with("gunfighter") > 0 then
w.gunfight = true
end
end
R.dropAims()
R.drawGlows()
end
function TRAIT_RULES.endShots()
fighter.shots, fighter.assaulted, fighter.shotsPaid, fighter.aimedShot = nil, nil, nil, nil
fighter.danceReady = nil
for i = 1, weaponCount() do
if weaponAt(i) then weaponAt(i).gunfight = nil end
end
TRAIT_RULES.drawGlows()
end
function TRAIT_RULES.endVolleys()
if next(TRAIT_RULES.volley) == nil then return end
TRAIT_RULES.volley = {}
TRAIT_RULES.drawWeapons()
ui.drawStats()
end
openedFlyout = function(id, key)
local R = TRAIT_RULES
local i = tonumber(tostring(id):match("^pop_(%d+)$"))
local w = i and weaponAt(i)
if not w then return end
local stab, melee = false, false
R.aiming[w] = nil
for _, p in ipairs(w.profiles or {}) do
if R.held(w, p) and not profileDown(p) then R.aiming[w] = R.volley[w].aimed end
if fighter.aimedShot and fighter.activation == "active" and R.mayAim(w, p) then R.aiming[w] = true end
end
for _, p in ipairs(w.profiles or {}) do
if isMelee(p) then
p.attacks = R.opening(w, p)
stab, melee = stab or R.backstab(p), true
else
if hasRapidFire(p) then p.mode = fighter.status == "engaged" and "attack" or "rapid_fire" end
if R.combi(p) and not profileDown(p) and (R.combiUp(w) >= 2 or R.held(w, p)) then p.ammo = "combi"
elseif R.extraShots(p) and not profileDown(p) then p.ammo = "extra" end
end
end
R.stabbing[w] = stab and R.backstabNear ~= nil and R.backstabNear(key) or nil
R.support[w], R.supportBy[w] = nil, nil
if melee and fighter.status == "engaged" and R.supportNear then
local n, by = R.supportNear(key)
R.support[w], R.supportBy[w] = n, n and by or nil
end
R.measure(i, CFG.preMeasure and key or nil)
for pi = 1, #(w.profiles or {}) do ui.drawProfile(i, pi) end
end
local function drawAll()
for _, key in ipairs(ui.viewers) do ui.showFlyout(nil, key, true) end
SKILL.wasOff = SKILL.off()
SKILL.wasShape = SKILL.shape()
SKILL.builtShape = SKILL.wasShape
ui.drawStats()
SKILL.drawWyrd()
SKILL.drawBurnt()
ui.drawHp()
ui.drawStatus()
ui.drawReady()
ACTIVATION.draw()
ACTIVATION.drawDice()
ui.drawActions()
for i = 1, #PANELS.cond.list do ui.drawToggle("cond", i) end
ui.drawConditionBar()
TRAIT_RULES.drawWeapons()
SKILL.drawInfo()
ui.drawName()
ui.drawArrows()
ui.drawCompact()
end
function ui.headXY(compact) return xyAttr(0, compact and LAY.compactDrop or 0) end
function ui.drawCompact(key)
for _, k in ipairs(key and { key } or ui.viewers) do
local on = view(k).compact == true
setAttr("cardBack", "active", not on, k)
setAttr("cardBody", "active", not on, k)
setAttr("hpBack", "active", on, k)
setAttr("cardHead", "offsetXY", ui.headXY(on), k)
ui.frontSync(k)
end
end
function ui.setCompact(key, on)
local v = view(key)
v.compact = on == true
v.actTab = nil
v.statsHover, v.statCol, v.headHeld = false, nil, nil
v.skillHover, v.barHover, v.barFx, v.barInfo, v.barFlip = nil, nil, nil, nil, nil
v.infoHover, v.infoFrom, v.mindFrom = nil, nil, nil
v.nameHover = nil
for stat, p in pairs(pendingStats) do
if p.by == key then pendingStats[stat] = nil end
end
ui.showFlyout(nil, key, true)
ui.drawStats(key)
SKILL.drawBar(key)
SKILL.drawInfo(key)
ui.drawArrows(key)
ui.drawCompact(key)
return v.compact
end
function ui.place()
local pos, size = ui.placement()
if pos .. "|" .. size == ui.placed then return end
ui.placed = pos .. "|" .. size
for _, key in ipairs(ui.viewers) do
local L, F = ui.layers[key], ui.fronts[key]
local b = ui.layered and surface(ui.backKey(key))
for _, o in ipairs({ surface(key) or false, L and L.ready and L.obj or false, b or false,
F and F.ready and F.obj or false }) do
if o then
o.UI.setAttribute(key .. "_mundaRoot", "position", pos)
o.UI.setAttribute(key .. "_mundaTilt", "scale", size)
end
end
if L and L.ready then L.placed = ui.placed end
if F and F.ready then F.placed = ui.placed end
end
end
function ui.loading()
local s = ui.surfaces
if s == nil then return self.UI.loading end
for _, o in pairs(s) do
if o.UI.loading then return true end
end
return false
end
function ui.holding()
return CFG.holders == true and MUNDA_HOST ~= nil and MUNDA_HOST.holders ~= nil
end
ui.heldYaw = {}
function ui.follow(own, force)
local s = ui.surfaces
if s == nil then return end
local pos = self.getPosition()
local at = ui.heldAt
local moved = force or at == nil
or math.abs(pos.x - at.x) + math.abs(pos.y - at.y) + math.abs(pos.z - at.z) > 0.0005
if moved then ui.heldAt = { x = pos.x, y = pos.y, z = pos.z } end
own = tonumber(own) or 0
for _, key in ipairs(ui.viewers) do
local o = s[key]
if o then
if moved then o.setPosition(pos) end
local yaw = (own - (view(key).yaw or 0)) % 360
local was = ui.heldYaw[key]
local turned = force or was == nil or math.abs(ui.wrapAngle(yaw - was)) > 0.01
if turned then
ui.heldYaw[key] = yaw
o.setRotation({ 0, yaw, 0 })
end
if (moved or turned) and ui.layers[key] then ui.layerPlace(key, false, pos, ui.heldYaw[key]) end
if (moved or turned) and ui.fronts[key] then ui.frontPlace(key, false, pos, ui.heldYaw[key]) end
local b = ui.layered and s[ui.backKey(key)]
if b and (moved or turned) then
b.setPosition(ui.behind(pos, ui.heldYaw[key], tonumber(CFG.backBehind) or 0.02))
b.setRotation({ 0, ui.heldYaw[key], 0 })
end
end
end
end
function ui.turn(key, own)
if ui.surfaces then
ui.heldYaw[key] = nil
ui.follow(own)
else
self.UI.setAttribute(key .. "_mundaRoot", "rotation", string.format("0 0 %.1f", view(key).yaw))
end
end
function refresh(reuse)
if ui.hold then ui.holdPending = true return end
ui.memo = { tags = {}, noGangRule = {}, gangIs = {}, with = {}, room = {} }
local ok, err = pcall(ui.rebuild, reuse)
ui.memo = nil
if not ok then error(err, 0) end
end
function ui.rebuild(reuse)
local t0 = os.clock()
local viewers = ui.wantedViewers()
local surfaces = nil
if ui.holding() then
surfaces = MUNDA_HOST.holders(ui.holderKeys(viewers))
if surfaces == nil then
local waiting, was = ui.holdAgain ~= nil, ui.holdAgain
if was == false or not reuse then ui.holdAgain = false
elseif was == true or reuse == true then ui.holdAgain = true
else ui.holdAgain = "seats" end
if not waiting then
Wait.condition(function()
local again = ui.holdAgain
ui.holdAgain = nil
refresh(again)
end, function() return MUNDA_HOST.holders(ui.holderKeys(ui.wantedViewers())) ~= nil end)
end
return
end
end
reuse = (reuse == true or reuse == "seats") and ui.content ~= nil and ui.contentSent ~= nil and reuse
local kept = {}
if reuse == "seats" and surfaces and ui.surfaces and ui.built then
local before = {}
for _, key in ipairs(ui.viewers or {}) do before[key] = true end
for n, key in ipairs(viewers) do
kept[key] = before[key] and surfaces[key] == ui.surfaces[key]
and surfaces[ui.backKey(key)] == ui.surfaces[ui.backKey(key)]
and ui.copyMark[key] == ui.copyVisibility(n, key) or nil
end
end
reuse = reuse ~= false and reuse ~= nil
local layerKeys = ui.layersClose(viewers)
ui.surfaces = surfaces
ui.layered = surfaces ~= nil and ui.layering()
ui.fronted = ui.layered and CFG.frontLayer ~= false
ui.viewers = viewers
ui.facing, ui.still = nil, nil
for k, p in pairs(pendingStats) do
if not kept[p.by] then pendingStats[k] = nil end
end
for _, key in ipairs(ui.viewers) do
if not kept[key] then
local v = view(key)
v.statsHover, v.hpHover, v.pushed, v.statCol = false, nil, nil, nil
v.skillHover, v.barHover, v.barFx, v.barInfo, v.barFlip = nil, nil, nil, nil, nil
v.infoHover, v.infoFrom, v.mindFrom = nil, nil, nil
v.nameHover = nil
v.target, v.targetSig, v.targetMulti = nil, nil, nil
local p = CFG.billboard and ui.facingPlayer(key)
local yaw = p and ui.yawFor(p)
if yaw then v.yaw = yaw % 360 end
end
end
local xml, copies = ui.buildXml(reuse, kept)
if ui.layered then ui.scanFlyouts() end
ui.builtCopies = 0
for _ in pairs(copies) do ui.builtCopies = ui.builtCopies + 1 end
local head = CFG.lighterXml and ui.XML_DEFAULTS or ""
local t1 = os.clock()
local mark = reuse and {} or nil
ui.catchUp = mark
if surfaces then
for _, key in ipairs(viewers) do
if copies[key] then
surfaces[key].UI.setXml(head .. copies[key], ui.buildAssetList(ui.artTag(key)))
local b = ui.layered and surfaces[ui.backKey(key)]
if b then b.UI.setXml((ui.layerXml(key)), ui.buildAssetList(ui.backTag(key))) end
end
end
for _, k in ipairs(ui.holderKeys(viewers)) do layerKeys[#layerKeys + 1] = k end
MUNDA_HOST.keepHolders(layerKeys)
if not ui.cleared then
ui.cleared = true
self.UI.setXml("")
end
ui.follow(self.getRotation().y, true)
else
self.UI.setXml(head .. xml, ui.buildAssetList(ui.artTag()))
end
local t2 = os.clock()
ui.built = true
local raw = ui.rawTexts
local function sendRaw()
for _, key in ipairs(ui.viewers) do
for _, r in ipairs(kept[key] and {} or raw) do
local c = key .. "_" .. r.id .. "|#text"
sent[c] = r.text
local o = surface(key)
if not (ui.layered and ui.route(key, r.id, "#text", r.text, c)) and o then
o.UI.setValue(key .. "_" .. r.id, r.text)
end
end
end
end
if reuse then
local function asBuilt()
local before = sent
sent = {}
for k, v in pairs(before) do
local key = k:match("^([^_]+)_")
if key and kept[key] then sent[k] = v end
end
for _, key in ipairs(ui.viewers) do
if not kept[key] then
for k, v in pairs(ui.contentSent) do sent[key .. "_" .. k] = v end
ui.flyDirty[key] = nil
end
end
end
asBuilt()
local function catchUp()
if ui.catchUp ~= mark then return end
if ui.loading() then Wait.frames(catchUp, 5) return end
ui.catchUp = nil
asBuilt()
sendRaw()
drawAll()
end
Wait.frames(catchUp, 1)
else
sent, seeding = {}, true
ui.flyDirty = {}
drawAll()
seeding = false
ui.contentSent = nil
if ui.viewers[1] then
local first = ui.viewers[1] .. "_"
ui.contentSent = {}
for k, v in pairs(sent) do
if k:sub(1, #first) == first then ui.contentSent[k:sub(#first + 1)] = v end
end
end
ui.frontSync()
end
if CFG.timingLog then ui.timing(t0, t1, t2, #xml, reuse) end
local function rawLater()
if ui.rawTexts ~= raw then return end
if ui.loading() then Wait.frames(rawLater, 5) return end
sendRaw()
end
if #raw > 0 and not reuse then Wait.frames(rawLater, 1) end
ui.retryArt()
end
function ui.timing(t0, t1, t2, bytes, reused)
local t3, w3, frames = os.clock(), os.time(), 0
local why, copies = (ui.why or "rebuild") .. (reused and ", content reused" or ""), ui.builtCopies or #ui.viewers
ui.why = nil
local function done()
frames = frames + 1
local ok, loading = pcall(ui.loading)
if ok and loading then Wait.frames(done, 1) return end
print(string.format("[Munda timing] %s (%s): script %.0f ms (XML %.0f, setXml %.0f, drawing %.0f) -- " ..
"TTS built it in %d frame(s), %.1f s (%d s by the wall) -- %d KB, %d cop%s",
tostring(fighter.name), why, (t3 - t0) * 1000, (t1 - t0) * 1000, (t2 - t1) * 1000, (t3 - t2) * 1000,
frames, os.clock() - t3, os.time() - w3, math.floor(bytes / 1024), copies, copies == 1 and "y" or "ies"))
end
Wait.frames(done, 1)
end
ui.XML_DEFAULTS = '<Defaults><Text verticalOverflow="Overflow" fontStyle="Bold" /></Defaults>\n'
ui.artShown = {}
function ui.retryArt()
local fresh = nil
for _, url in ipairs({ tostring(looks.frame or ""), tostring(looks.trim or "") }) do
if url:match("^https?://") and not ui.artShown[url] then ui.artShown[url], fresh = true, url end
end
if not fresh then return end
local function again()
if ui.loading() then Wait.frames(again, 5) return end
Wait.time(function()
if looks.frame == fresh or looks.trim == fresh then ui.why = "art"; refresh(true) end
end, (tonumber(CFG.artRetry) or 1.5) + ui.seatSlot())
end
Wait.frames(again, 1)
end
function ui.requestHide(key, delay)
local v = view(key)
v.hoverToken = v.hoverToken + 1
local token = v.hoverToken
Wait.time(function()
if token == v.hoverToken then ui.showFlyout(nil, key) end
end, delay or CFG.popupLinger)
end
function ui.cancelHide(key)
local v = view(key)
v.hoverToken = v.hoverToken + 1
end
function update()
if not ui.built or ui.loading() then return end
local held = ui.surfaces ~= nil
if held then ui.follow(self.getRotation().y) end
local now = os.clock()
if now - (ui.placeCheck or 0) > (tonumber(CFG.placeEvery) or 3) then
ui.placeCheck = now
ui.place()
end
if now - (ui.targetAt or 0) > (tonumber(CFG.targetPoll) or 0.25) then
ui.targetAt = now
ACTIVATION.drawTarget()
end
if not CFG.billboard then return end
local dt = now - (ui.turnAt or 0)
local every = held and (tonumber(CFG.holdEvery) or 0) or (tonumber(CFG.faceEvery) or 0.02)
if dt < (ui.still and (tonumber(CFG.faceIdle) or every) or every) then return end
ui.turnAt = now
local again = tonumber(CFG.seatRecheck) or 0
local due = ui.seatDue ~= nil and now >= ui.seatDue
if not ui.seatAt or due or (again > 0 and now - ui.seatAt > again) then
local first = not ui.seatAt
ui.seatAt = now
if due then ui.seatDue = nil end
if table.concat(ui.wantedViewers(), ",") ~= table.concat(ui.viewers, ",") then
if due or first then
ui.why = "seats"
refresh("seats")
return
end
if not ui.seatDue then ui.seatDue = now + ui.seatSlot() end
end
ui.facing = nil
end
if not ui.facing then
ui.facing = {}
for _, key in ipairs(ui.viewers) do ui.facing[key] = ui.facingPlayer(key) or false end
end
local a = CFG.faceSmooth > 0 and (1 - math.exp(-math.min(dt, math.max(every, 0.05)) / CFG.faceSmooth)) or 1
local step = math.max(tonumber(held and CFG.holdStep or CFG.faceStep) or 0.25, 0.01)
local okR, rot = pcall(function() return self.getRotation() end)
local own = okR and rot and tonumber(rot.y) or nil
local still = own ~= nil
local granted = nil
local function mayTurn()
if granted == nil then granted = held or ui.turnSlot() end
if not granted then still = false end
return granted
end
for _, key in ipairs(ui.viewers) do
local p = ui.facing[key]
local yaw = own and p and ui.yawFor(p, own)
local snap = yaw and ui.snaps(key)
if yaw and (snap or (ui.watcher(key) and not held)) then
local v = view(key)
local moving = v.aim ~= nil and math.abs(ui.wrapAngle(yaw - v.aim)) > 0.05
v.aim = yaw
if moving then
v.settle = now + (snap and (tonumber(CFG.snapSettle) or 0.15)
or (tonumber(CFG.watchSettle) or 0.3))
end
if moving or now < (v.settle or 0) then
still = false
elseif (not v.pushed or math.abs(ui.wrapAngle(yaw - v.pushed)) > (snap and (tonumber(CFG.snapStep) or 0) or 0.05))
and mayTurn() then
local left = ui.wrapAngle(yaw - v.yaw)
if snap or math.abs(left) <= (tonumber(CFG.watchStep) or 5) then v.yaw = yaw % 360
else v.yaw = (v.yaw + left * (tonumber(CFG.watchEase) or 0.6)) % 360 end
v.pushed = v.yaw
ui.turn(key, own)
still = false
end
elseif yaw then
local v = view(key)
local turn = ui.wrapAngle(yaw - v.yaw)
local moving = v.aim ~= nil and math.abs(ui.wrapAngle(yaw - v.aim)) > 0.05
v.aim = yaw
local close = math.abs(turn) < step
if close then v.yaw = yaw % 360 else v.yaw = (v.yaw + turn * a) % 360 end
local off = v.pushed and math.abs(ui.wrapAngle(v.yaw - v.pushed)) or 360
if (off >= step or (off > 0.05 and close and not moving)) and mayTurn() then
v.pushed = v.yaw
ui.turn(key, own)
end
if moving or math.abs(ui.wrapAngle(yaw - v.pushed)) > 0.05 then still = false end
end
end
ui.still = still
if granted == false then ui.turnAt = now - every end
end
function ui.turnSlot()
if MUNDA_HOST and MUNDA_HOST.turnSlot then return MUNDA_HOST.turnSlot() end
return true
end
function ui.buildTurn()
local step = tonumber(CFG.buildStagger) or 0
if step <= 0 then return 0 end
if MUNDA_HOST then return MUNDA_HOST.buildTurn(step) end
local okT, now = pcall(function() return Time.time end)
if not (okT and type(now) == "number") then return 0 end
local okG, nextAt = pcall(function() return Global.getVar("MUNDA_NEXT_BUILD") end)
if not okG then return 0 end
local at = math.max(now, tonumber(nextAt) or 0)
if not pcall(function() Global.setVar("MUNDA_NEXT_BUILD", at + step) end) then return 0 end
return at - now
end
function ui.snaps(key)
for _, c in ipairs(type(CFG.qualityFor) == "table" and CFG.qualityFor or {}) do
if c == key then return false end
end
for _, c in ipairs(type(CFG.performanceFor) == "table" and CFG.performanceFor or {}) do
if c == key then return true end
end
return CFG.performanceMode == true
end
function ui.seatsMoved(wait)
local at = os.clock() + math.max(tonumber(CFG.seatDelay) or 0.5, tonumber(wait) or 0) + ui.seatSlot()
ui.seatDue = math.max(ui.seatDue or 0, at)
end
function ui.seatSlot()
local step = tonumber(CFG.seatStagger) or 0
if step <= 0 then return 0 end
if MUNDA_HOST then return MUNDA_HOST.seatSlot() * step end
local okM, mine = pcall(function() return self.getGUID() end)
local ok, objs = pcall(function() return getObjectsWithTag(CFG.importTag) end)
local guids = {}
for _, obj in ipairs(ok and type(objs) == "table" and objs or {}) do
local okG, guid = pcall(function() return obj.getGUID() end)
if okG and type(guid) == "string" then guids[#guids + 1] = guid end
end
table.sort(guids)
for k, guid in ipairs(guids) do
if okM and guid == mine then return (k - 1) * step end
end
return #guids * step
end
function onPlayerChangeColor() ui.seatsMoved() end
function onPlayerConnect() ui.seatsMoved(CFG.joinDelay) end
function onPlayerDisconnect() ui.seatsMoved() end
end
do
local function viewerOf(id)
local k, rest = tostring(id or ""):match("^(%a+)_(.+)$")
if k and ui.view[k] then return k, rest end
return ui.viewers[1], id
end
local hinted = {}
local function watching(id)
local key = viewerOf(id)
if not ui.watcher(key) then return false end
local now = os.clock()
if now - (hinted[key] or -1e9) >= (tonumber(CFG.watchHint) or 5) then
hinted[key] = now
local msg = key == ui.SPECTATOR
and "Spectators only watch. To play, sit at a colour and put one of your gang's models in front of " ..
"your side panel of the Mundane Controller."
or "You are watching this game. To play, put one of your gang's models in front of your side panel " ..
"of the Mundane Controller."
pcall(function() broadcastToColor(CFG.infoPrefix .. msg, key, { 0.9, 0.8, 0.4 }) end)
end
return true
end
function onTriggerEnter(player, value, id)
if ui.spectating(player) then return end
local key; key, id = viewerOf(id)
local f = ui.flyoutOf(id, key)
if not f then return end
ui.cancelHide(key)
ui.showFlyout(f, key)
end
function onTriggerExit(player, value, id) if ui.spectating(player) then return end ui.requestHide((viewerOf(id))) end
function onTriggerClick(player, value, id)
if ui.spectating(player, true) then return end
if watching(id) then return end
local _; _, id = viewerOf(id)
local slot = tonumber(tostring(id or ""):match("^btnWeapon_(%d+)$"))
if slot and tostring(value) ~= "-2" and TRAIT_RULES.flammable(weaponAt(slot)) then
ACTIVATION.flame(slot)
return
end
if slot and tostring(value) ~= "-2" then
if TRAIT_RULES.switchRole(slot) then
for i = 1, weaponCount() do
local w = weaponAt(i)
for _, p in ipairs((w and w.profiles) or {}) do
if isMelee(p) then p.attacks = TRAIT_RULES.opening(w, p) end
end
end
TRAIT_RULES.drawWeapons()
ui.drawStats()
end
return
end
if id ~= "btnStatus" then return end
if tostring(value) == "-2" then
local short = (tonumber(fighter.readyMarks) or 0) < ACTIVATION.marks() and ACTIVATION.marks() > 1
setReady({ value = fighter.activation ~= "ready" or short, hand = true })
elseif fighter.activation == "ready" then
activate(player)
elseif fighter.activation == "active" then
completeActivation(player)
end
end
function onFlyoutEnter(player, value, id) if ui.spectating(player) then return end ui.cancelHide((viewerOf(id))) end
function onFlyoutExit(player, value, id) if ui.spectating(player) then return end ui.requestHide((viewerOf(id))) end
function onPickStatus(player, value, id)
if ui.spectating(player, true) then return end
if watching(id) then return end
local key; key, id = viewerOf(id)
local s = tostring(id or ""):match("^statusOpt_(.+)$")
if not (s and indexOf(STATUSES, s)) then return end
setStatus(s)
ui.showFlyout(nil, key)
end
function onNameClick(player, value, id)
if ui.spectating(player, true) then return end
local key = viewerOf(id)
if tostring(value) ~= "-2" then return end
if MPANEL and MPANEL.on then return end
ui.setCompact(key, not view(key).compact)
end
function onNameEnter(player, value, id)
if ui.spectating(player) then return end
local key = viewerOf(id)
local v = view(key)
v.nameToken, v.nameMoved = (v.nameToken or 0) + 1, nil
if v.nameHover then return end
v.nameHover = true
ui.drawArrows(key)
end
function onNameExit(player, value, id)
if ui.spectating(player) then return end
local key = viewerOf(id)
local v = view(key)
v.nameToken = (v.nameToken or 0) + 1
local token = v.nameToken
Wait.time(function()
if token ~= v.nameToken then return end
v.nameHover, v.nameMoved = nil, nil
ui.drawArrows(key)
end, v.nameMoved and CFG.tabLinger or CFG.popupLinger)
end
function onNameArrow(player, value, id)
if ui.spectating(player, true) then return end
if watching(id) then return end
local key, bare = viewerOf(id)
nudgeLift(bare == "nameUp" and 1 or -1)
view(key).nameMoved = true
end
function onChooseAction(player, value, id)
if ui.spectating(player, true) then return end
if watching(id) then return end
local _; _, id = viewerOf(id)
local prefix, n = tostring(id or ""):match("^(act_.+)_(%d+)$")
local P = PANELS[prefix or ""]
local a = P and P.list[tonumber(n)]
if a and tostring(value) == "-2" and (a.stimm or a.once) then ACTIVATION.rearm(a.key, player) return end
if not a or tostring(value) == "-2" then return end
if a.roll then
if a.roll == "nerve" then nerveCheck(player)
elseif a.roll == "agility" then agilityTest(nil, player)
elseif a.roll == "fall" then ACTIVATION.fallAsk(player)
elseif a.roll == "out" then setOutOfAction(true)
elseif a.roll == "recovery" then recoveryTest()
else ACTIVATION.stack(a.roll, player) end
return
end
useAction(a.key, player)
end
function onRevive(player, value, id) if ui.spectating(player, true) then return end if watching(id) then return end setOutOfAction(false) end
function onRecoveryValue(player, value, id)
if ui.spectating(player, true) then return end
if watching(id) then return end
if fighter.recovery then setRecoveryDice(fighter.recovery.dice + (tostring(value) == "-2" and -1 or 1)) end
end
function onRecoveryRoll(player, value, id) if ui.spectating(player, true) then return end if watching(id) then return end rollRecovery(player) end
function onRecoveryClose(player, value, id) if ui.spectating(player, true) then return end if watching(id) then return end closeRecovery() end
function onRecoveryOut(player, value, id)
if ui.spectating(player, true) then return end
if watching(id) then return end
local rec = fighter.recovery
if not rec then return end
if tostring(value) == "-2" then closeRecovery() return end
__nqs_mundane_bus.within("cause", { action = "Recovery" }, function()
setOutOfAction({ value = true, why = rec.foes and ('within 1" of ' .. rec.foes) or nil })
end)
end
function onDiceEnter(player, value, id) if ui.spectating(player) then return end ACTIVATION.rollEnter((viewerOf(id))) end
function onDiceExit(player, value, id) if ui.spectating(player) then return end ACTIVATION.rollLeave((viewerOf(id))) end
function onNerveValue(player, value, id)
if ui.spectating(player, true) then return end
if watching(id) then return end
local n = ACTIVATION.nerve
if n and n.value then setNerveValue(n.value + (tostring(value) == "-2" and -1 or 1)) end
end
function onNerveRoll(player, value, id) if ui.spectating(player, true) then return end if watching(id) then return end rollNerve(player) end
function onNerveClose(player, value, id) if ui.spectating(player, true) then return end if watching(id) then return end ACTIVATION.giveUp(player) end
function onNerveOk(player, value, id) if ui.spectating(player, true) then return end if watching(id) then return end ACTIVATION.fall(player) end
function onNerveGo(player, value, id) if ui.spectating(player, true) then return end if watching(id) then return end ACTIVATION.goOn(player) end
function onNerveCover(player, value, id)
if ui.spectating(player, true) then return end
if watching(id) then return end
local n = ACTIVATION.nerve
if n and n.cover then setNerveValue(n.value + (tostring(value) == "-2" and -1 or 1)) end
end
function onActionTab(player, value, id)
if ui.spectating(player, true) then return end
local key; key, id = viewerOf(id)
local t = tonumber(tostring(id or ""):match("TabBtn_(%d+)$"))
if not t then return end
local v = view(key)
v.actTab = t == 2 and "special" or nil
local f = ui.flyoutOf("btnActions", key)
if v.open == f then return end
ui.cancelHide(key)
ui.showFlyout(f, key)
ui.requestHide(key, CFG.tabLinger)
end
function onSkillEnter(player, value, id)
if ui.spectating(player) then return end
local key; key, id = viewerOf(id)
local i = idNum(id, "skillBtn")
if not i then return end
local v = view(key)
v.skillHover, v.barHover = i, true
SKILL.drawBar(key)
end
function onBarEnter(player, value, id)
if ui.spectating(player) then return end
local key = viewerOf(id)
view(key).barHover = true
ACTIVATION.rollEnter(key)
SKILL.drawBar(key)
end
function onBarExit(player, value, id)
if ui.spectating(player) then return end
local key = viewerOf(id)
local v = view(key)
v.barHover, v.skillHover, v.barInfo, v.barFlip = nil, nil, nil, nil
ACTIVATION.rollLeave(key)
SKILL.drawBar(key)
end
function onBarClick(player, value, id)
if ui.spectating(player, true) then return end
local key; key, id = viewerOf(id)
local v = view(key)
v.barHover = true
local it = idNum(id, "skillBtn") and SKILL.owned()[idNum(id, "skillBtn")]
if tostring(value) == "-2" and it and SKILL.rearmable(it) then
if ui.watcher(key) then return end
ACTIVATION.rearm(it.key, player)
elseif tostring(value) == "-2" then
v.barFlip = not v.barFlip or nil
elseif it and (it.burns or SKILL.maintainable(it) or SKILL.switchable(it)) and ui.watcher(key) then
return
elseif it and it.burns then
setBurnt(it.key)
elseif it and SKILL.switchable(it) and not SKILL.rearmable(it) then
ACTIVATION.switchItem(it, player)
elseif it and SKILL.maintainable(it) then
setMaintained({ key = it.key }, player)
elseif idNum(id, "skillBtn") then
v.barInfo = not v.barInfo or nil
v.skillHover = idNum(id, "skillBtn")
end
SKILL.drawBar(key)
end
function onSkillExit(player, value, id)
if ui.spectating(player) then return end
local key; key, id = viewerOf(id)
local v = view(key)
if v.skillHover ~= idNum(id, "skillBtn") then return end
v.skillHover = nil
SKILL.drawInfo(key)
end
function onInfoEnter(player, value, id)
if ui.spectating(player) then return end
local key; key, id = viewerOf(id)
local panel, mind = nil, nil
if tostring(id):match("^act_") then
ACTIVATION.hoverEnter(key, "actHover", id)
end
local i = idNum(id, "condBar")
if i then
panel = CONDITIONS[i] and "condInfo_" .. i
else
local prefix, n = tostring(id):match("^(.-)_(%d+)$")
panel = prefix and SKILL.entryInfo(prefix, tonumber(n))
mind = prefix and SKILL.mindStats(prefix, tonumber(n))
end
local v = view(key)
if mind then
local was = v.mindFrom
v.mindFrom, v.mindToken = id, (v.mindToken or 0) + 1
if not was then ui.drawStats(key) end
end
if not panel then return end
v.infoHover, v.infoFrom = panel, id
v.infoToken = (v.infoToken or 0) + 1
SKILL.drawInfo(key)
end
function onInfoExit(player, value, id)
if ui.spectating(player) then return end
local key; key, id = viewerOf(id)
local v = view(key)
ACTIVATION.hoverLeave(key, "actHover", id)
if v.mindFrom == id then
v.mindToken = (v.mindToken or 0) + 1
local token = v.mindToken
Wait.time(function()
if token ~= v.mindToken or v.mindFrom ~= id then return end
v.mindFrom = nil
ui.drawStats(key)
end, CFG.popupLinger)
end
if v.infoFrom ~= id then return end
v.infoToken = (v.infoToken or 0) + 1
local token = v.infoToken
Wait.time(function()
if token ~= v.infoToken or v.infoFrom ~= id then return end
v.infoHover, v.infoFrom = nil, nil
SKILL.drawInfo(key)
end, CFG.popupLinger)
end
function onToggleCondition(player, value, id)
if ui.spectating(player, true) then return end
if watching(id) then return end
local _; _, id = viewerOf(id)
local c = ((PANELS.cond or {}).list or CONDITIONS)[idNum(id, "cond") or 0]
if not c then return end
local n = conditionCount(c.key)
if tostring(value) == "-2" then
if c.stacks then setCondition(c.key, n + 1) end
return
end
setCondition(c.key, (c.stacks and n >= 2) and n - 1 or (n > 0 and 0 or 1))
end
function onClearCondition(player, value, id)
if ui.spectating(player, true) then return end
if watching(id) then return end
local _; _, id = viewerOf(id)
local c = CONDITIONS[idNum(id, "condBar") or 0]
if c then setCondition(c.key, conditionCount(c.key) - 1) end
end
function onClickHpSegment(player, value, id)
if ui.spectating(player, true) then return end
if watching(id) then return end
local _; _, id = viewerOf(id)
local i = idNum(id, "hpSeg")
if not i then return end
local cur = clamp(fighter.wounds.current, 0, fighter.wounds.max)
setWounds(i == cur and i - 1 or i)
end
function onHpEnter(player, value, id)
if ui.spectating(player) then return end
local key; key, id = viewerOf(id)
if not idNum(id, "hpSeg") then return end
view(key).hpHover = id
ui.drawHp(key)
end
function onHpExit(player, value, id)
if ui.spectating(player) then return end
local key; key, id = viewerOf(id)
local v = view(key)
if v.hpHover ~= id then return end
v.hpHover = nil
ui.drawHp(key)
end
function onProfileButton(player, value, id)
if ui.spectating(player, true) then return end
if watching(id) then return end
local _; _, id = viewerOf(id)
local tag, i, pi = tostring(id or ""):match("^(%a+)_(%d+)_(%d+)$")
i, pi = tonumber(i), tonumber(pi)
local w = i and weaponAt(i)
local p = w and w.profiles and w.profiles[pi]
if not p then return end
local right = tostring(value) == "-2"
local middle = tostring(value) == "-3"
local at = { weapon = i, profile = pi }
if tag == "patk" then
if middle then
if TRAIT_RULES.aiming[w] then
TRAIT_RULES.setAim(i, false)
fighter.aimedShot = nil
elseif TRAIT_RULES.mayAim(w, p) then TRAIT_RULES.setAim(i, true) end
elseif right then
if hasRapidFire(p) and not TRAIT_RULES.lightFight(p) then
at.mode = PROFILE_MODES[profileMode(p) % #PROFILE_MODES + 1].key
setProfileState(at)
end
else
rollAttack(at, player)
end
elseif tag == "pammo" then
if middle then
reloadWeapon(at, player)
else
at.ammo = TRAIT_RULES.ammoNext(w, p, right)
setProfileState(at)
end
elseif tag == "pcnt" then
if p.ammo == "spent" then
at.ammo = "fine"
else
at.attacks = meleeStep(p, not right) or "A+1"
end
setProfileState(at)
end
end
function TRAIT_RULES.lightSupport()
local R, want = TRAIT_RULES, {}
for _, key in ipairs(ui.viewers) do
local w = weaponAt(tonumber(view(key).hitHover) or 0)
local n = w and R.support[w]
for _, obj in ipairs(n and R.supportBy[w] or {}) do
want[obj] = rgbOf(n > 0 and COL.valueUp or COL.valueMod)
end
end
local was = R.lit or {}
for obj in pairs(was) do
if not want[obj] then pcall(function() obj.highlightOff() end) end
end
for obj, rgb in pairs(want) do
if not was[obj] then pcall(function() obj.highlightOn(rgb) end) end
end
R.lit = next(want) and want or nil
if next(was) and not R.lit then ACTIVATION.nerveLight(true) end
end
function onHitEnter(player, value, id)
if ui.spectating(player) then return end
local key; key, id = viewerOf(id)
local i, pi = tostring(id or ""):match("^phit_(%d+)_(%d+)$")
local w = weaponAt(tonumber(i) or 0)
local p = w and w.profiles and w.profiles[tonumber(pi)]
view(key).hitHover = p and isMelee(p) and tonumber(i) or nil
TRAIT_RULES.lightSupport()
end
function onHitExit(player, value, id)
if ui.spectating(player) then return end
local key = viewerOf(id)
view(key).hitHover = nil
TRAIT_RULES.lightSupport()
end
function onHitClick(player, value, id)
if ui.spectating(player, true) then return end
if watching(id) then return end
local _; _, id = viewerOf(id)
local kind, si, spi = tostring(id or ""):match("^p(%a+)_(%d+)_(%d+)$")
local i = tonumber(si)
local w = i and weaponAt(i)
if not w or not (kind == "hit" or kind == "wnd") then return end
local p = w.profiles and w.profiles[tonumber(spi) or 0]
local step = tostring(value) == "-2" and -1 or 1
if kind == "wnd" then
if p and not TRAIT_RULES.woundRolls(p) then return end
if tostring(value) == "-3" then
return TRAIT_RULES.setReroll(i, TRAIT_RULES.REROLL_NEXT[TRAIT_RULES.woundReroll[w] or "none"], true)
end
return setWeaponWound({ weapon = i, value = TRAIT_RULES.wound(w) + step })
end
if p and TRAIT_RULES.template(p) and not (TRAIT_RULES.wild(p) and tostring(value) == "-3") then return end
if p and TRAIT_RULES.independent(p) and tostring(value) ~= "-3" then return end
if tostring(value) == "-3" then
return TRAIT_RULES.setReroll(i, TRAIT_RULES.REROLL_NEXT[TRAIT_RULES.reroll[w] or "none"])
end
setWeaponHit({ weapon = i, value = TRAIT_RULES.hit(w) + step })
end
function onProfileStatClick(player, value, id)
if ui.spectating(player, true) then return end
if watching(id) then return end
local _; _, id = viewerOf(id)
local i, pi, ci = tostring(id or ""):match("^padj_(%d+)_(%d+)_(%d+)$")
local col = PROFILE_COLS[tonumber(ci) or 0]
local w = tonumber(i) and weaponAt(tonumber(i))
local p = w and w.profiles and w.profiles[tonumber(pi)]
if not (p and col) or tostring(value) == "-3" then return end
if not TRAIT_RULES.adjustable(p, col.key) then return end
setProfileStat({ weapon = tonumber(i), profile = tonumber(pi), key = col.key,
value = TRAIT_RULES.adjSteps(p, col.key) + (tostring(value) == "-2" and -1 or 1) })
end
function onChemClick(player, value, id)
if ui.spectating(player, true) then return end
if watching(id) then return end
if tostring(value) == "-2" or tostring(value) == "-3" then return end
local _; _, id = viewerOf(id)
local i, k = tostring(id or ""):match("^pchem_(%d+)_%d+_(%d+)$")
local w = tonumber(i) and weaponAt(tonumber(i))
local c = w and TRAIT_RULES.chems(w)[tonumber(k)]
if not c then return end
setChem({ weapon = tonumber(i), chem = c.key, value = not c.on })
end
function onReliableClick(player, value, id)
if ui.spectating(player, true) then return end
if watching(id) then return end
if tostring(value) == "-2" then return end
local _; _, id = viewerOf(id)
local i, pi = tostring(id or ""):match("^prelBtn_(%d+)_(%d+)$")
local w = tonumber(i) and weaponAt(tonumber(i))
local p = w and w.profiles and w.profiles[tonumber(pi)]
if not p then return end
setReliable({ weapon = tonumber(i), profile = tonumber(pi), value = p.reliableUsed == true })
end
function onProfileEnter(player, value, id)
if ui.spectating(player) then return end
local key; key, id = viewerOf(id)
local v, row = view(key), tostring(id or ""):match("(%d+_%d+)")
if tostring(id):match("^patk_") then ACTIVATION.hoverEnter(key, "costHover", row) end
if tostring(id):match("^pammo_") then ACTIVATION.hoverEnter(key, "costHover", "r" .. row) end
local i, pi = tostring(row):match("^(%d+)_(%d+)$")
local p = weaponAt(tonumber(i) or 0) and weaponAt(tonumber(i)).profiles[tonumber(pi)]
if p and TRAIT_RULES.combi(p) then
v.profHover = row
ui.redrawStats(key)
end
end
function onProfileExit(player, value, id)
if ui.spectating(player) then return end
local key; key, id = viewerOf(id)
local v, row = view(key), tostring(id or ""):match("(%d+_%d+)")
if tostring(id):match("^patk_") then ACTIVATION.hoverLeave(key, "costHover", row) end
if tostring(id):match("^pammo_") then ACTIVATION.hoverLeave(key, "costHover", "r" .. row) end
if v.profHover ~= row then return end
v.profHover = nil
ui.redrawStats(key)
end
local function statsLater(key, token, fn)
local v = view(key)
v[token] = (v[token] or 0) + 1
local mine = v[token]
Wait.time(function() if v[token] == mine then fn(v) end end, CFG.popupLinger)
end
local function statsHold(key, token)
local v = view(key)
v[token] = (v[token] or 0) + 1
end
local function leaveStats(key)
statsLater(key, "leaveToken", function(v)
v.statsHover, v.statCol, v.headHeld = false, nil, nil
for stat, p in pairs(pendingStats) do
if p.by == key then pendingStats[stat] = nil end
end
ui.drawStats()
end)
end
local function leaveColumn(key, i)
statsLater(key, "colToken", function(v)
if v.statCol ~= i then return end
v.statCol = nil
ui.drawStats(key)
end)
end
function onStatsEnter(player, value, id)
if ui.spectating(player) then return end
local key = viewerOf(id)
statsHold(key, "leaveToken")
local v = view(key)
if v.headHeld then return end
v.statsHover = true
ui.drawStats(key)
end
function onStatsHeadExit(player, value, id)
if ui.spectating(player) then return end
view((viewerOf(id))).headHeld = nil
end
function onStatsExit(player, value, id)
if ui.spectating(player) then return end
leaveStats(viewerOf(id))
end
local function statColumnOf(id)
local key, rest = viewerOf(id)
local i = tonumber(tostring(rest or ""):match("^stat%a+_(%d+)$"))
return key, i, i and (view(key).statsHover and STAT.hoverOrder() or CFG.statOrder)[i]
end
local function enterColumn(id)
local key, i = statColumnOf(id)
if not i then return end
statsHold(key, "leaveToken")
statsHold(key, "colToken")
view(key).statCol = i
ui.drawStats(key)
end
function onStatColEnter(player, value, id) if ui.spectating(player) then return end enterColumn(id) end
function onStatPlateEnter(player, value, id) if ui.spectating(player) then return end enterColumn(id) end
function onStatColExit(player, value, id)
if ui.spectating(player) then return end
local key, i = statColumnOf(id)
if i then leaveColumn(key, i) end
end
function onStatPlateExit(player, value, id)
if ui.spectating(player) then return end
local key, i = statColumnOf(id)
if not i then return end
leaveColumn(key, i)
leaveStats(key)
end
function onStatClick(player, value, id)
if ui.spectating(player, true) then return end
if watching(id) then return end
local key, _, stat = statColumnOf(id)
if not stat then return end
if tostring(value) == "-2" then nudgeStat(stat, 1, key) else rollStat(stat, player) end
end
function onStatSet(player, value, id)
if ui.spectating(player, true) then return end
if watching(id) then return end
local key, _, stat = statColumnOf(id)
if not stat then return end
view(key).headHeld = true
keepStat(stat)
end
end
local function validBase(t)
if type(t) ~= "table" then return nil end
local d = tonumber(t.diameter)
if not d or d <= 0 then return nil end
t.diameter, t.mm = d, tonumber(t.mm) or d * MODEL.MM_PER_INCH
local l = tonumber(t.length)
if t.shape ~= "oval" or not l or l < d then t.shape, l = "round", d end
t.length, t.width = l, d
t.axis = t.axis == "x" and "x" or "z"
return t
end
local engage = { token = 0, spot = nil, pending = false }
local function positionOf(obj)
local ok, p = pcall(function() return obj.getPosition() end)
if not ok or p == nil then return nil end
local x, y, z = tonumber(p.x or p[1]), tonumber(p.y or p[2]), tonumber(p.z or p[3])
return (x and y and z) and { x = x, y = y, z = z } or nil
end
local function isSelf(obj)
if obj == self then return true end
local ok, same = pcall(function() return obj.getGUID() == self.getGUID() end)
return ok and same == true
end
local function baseGap(a, b)
if a.fp or b.fp then return MODEL.footprintGap(a, b) end
return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2) - a.r - b.r
end
local currentBase, runEngagement
do
function currentBase()
local ok, desc = pcall(function() return self.getDescription() end)
local base = ok and MODEL.baseFromLine(self, desc, validBase(fighter.base))
if not base then
if not validBase(fighter.base) then fighter.base = MODEL.measureBase(self) end
base = fighter.base or MODEL.baseRecord(CFG.baseDefault, "default")
end
__nqs_mundane_bus.baseChanged(base)
return base
end
local OUTLINE_COLOR, OUTLINE_THICK, OUTLINE_LIFT = { 1, 0.85, 0.3 }, 0.04, 0.05
function ACTIVATION.drawOutline(base)
base = base or currentBase()
local function ours(line)
local c = type(line) == "table" and line.color
local t = type(line) == "table" and tonumber(line.thickness)
if type(c) ~= "table" or not t then return false end
for i, key in ipairs({ "r", "g", "b" }) do
if math.abs((tonumber(c[i] or c[key]) or -1) - OUTLINE_COLOR[i]) > 0.002 then return false end
end
return math.abs(t - OUTLINE_THICK) < 0.0005
end
local okG, existing = pcall(function() return self.getVectorLines() end)
local lines = {}
for _, line in ipairs(okG and type(existing) == "table" and existing or {}) do
if not ours(line) then lines[#lines + 1] = line end
end
if CFG.baseOutlines and type(base) == "table" then
local okS, sc = pcall(function() return self.getScale() end)
local function axis(k, i) return math.max(0.01, math.abs(okS and sc and tonumber(sc[k] or sc[i]) or 1)) end
local sx, sy, sz = axis("x", 1), axis("y", 2), axis("z", 3)
local A, B = (tonumber(base.length) or base.diameter) / 2, (tonumber(base.width) or base.diameter) / 2
if base.axis ~= "x" then A, B = B, A end
local pts = {}
for k = 0, 48 do
local t = k * math.pi / 24
pts[#pts + 1] = { A * math.cos(t) / sx, OUTLINE_LIFT / sy, B * math.sin(t) / sz }
end
lines[#lines + 1] = { points = pts, color = { OUTLINE_COLOR[1], OUTLINE_COLOR[2], OUTLINE_COLOR[3] },
thickness = OUTLINE_THICK, rotation = { 0, 0, 0 } }
end
pcall(function() self.setVectorLines(lines) end)
end
local gangOf = ui.gangOf
local function inReach(a, b, range)
return baseGap(a, b) <= (range or CFG.engageRange) + CFG.engageSlack
and math.abs(a.y - b.y) <= CFG.engageLevel + CFG.engageSlack
end
local ENGAGING = { active = true, suppressed = true, engaged = true }
local ENGAGEABLE = { active = true, suppressed = true }
local function friends(a, b)
if a.gang == b.gang then return true end
return a.team ~= nil and a.team == b.team
end
ACTIVATION.friends = friends
local function tableEntry(obj)
local gang, team = gangOf(obj)
local pos = gang and positionOf(obj)
if not pos then return nil end
local me, info = isSelf(obj), nil
if me then
info = engageInfo()
else
local ok, v = ACTIVATION.ask(obj, "engageInfo")
info = ok and type(v) == "table" and v or nil
if not info then
local okF, f = ACTIVATION.ask(obj, "getFighter")
if okF and type(f) == "table" and f.status then
local b = validBase(f.base) or MODEL.measureBase(obj) or MODEL.baseRecord(CFG.baseDefault, "default")
info = { name = f.name, status = f.status, diameter = b.diameter, rank = f.rank, old = true,
shape = b.shape, length = b.length, axis = b.axis }
end
end
end
if not (info and info.status) or info.out then return nil end
local d = tonumber(info.diameter) or CFG.baseDefault / MODEL.MM_PER_INCH
local fp = MODEL.footprintOf({ shape = info.shape, length = info.length, width = d, axis = info.axis },
MODEL.yawOf(obj))
return { obj = obj, self = me, old = info.old == true, gang = gang, team = team, name = tostring(info.name or "?"),
status = info.status, r = d / 2, fp = fp, x = pos.x, y = pos.y, z = pos.z,
rank = info.rank, cl = tonumber(info.cl), t = tonumber(info.t), s = tonumber(info.s),
i = tonumber(info.i),
activation = info.activation, master = info.master == true,
fearsome = info.fearsome == true, ironJaw = tonumber(info.ironJaw),
lieLow = info.lieLow == true, assist = tonumber(info.assist),
assistWith = info.assistWith and tostring(info.assistWith) or nil,
wyrd = info.wyrd == true, wil = tonumber(info.wil),
auras = type(info.auras) == "table" and info.auras or nil,
cacophony = info.cacophony and tostring(info.cacophony) or nil, void = tonumber(info.void),
visions = type(info.visions) == "table" and info.visions or nil,
immune = type(info.immune) == "table" and info.immune or nil, hanger = info.hanger == true,
refraction = type(info.refraction) == "table" and info.refraction or nil,
voidSoul = info.voidSoul and tostring(info.voidSoul) or nil,
small = type(info.small) == "table" and info.small or nil,
agilityMod = tonumber(info.agilityMod), agilityReroll = info.agilityReroll,
toxinWound = info.toxinWound and tostring(info.toxinWound) or nil,
ironStare = type(info.ironStare) == "table" and info.ironStare or nil,
dodger = info.dodger and tostring(info.dodger) or nil,
bodyguard = type(info.bodyguard) == "table" and info.bodyguard or nil,
vehicleAssist = tonumber(info.vehicleAssist),
vehicleAssistWith = info.vehicleAssistWith and tostring(info.vehicleAssistWith) or nil,
owner = info.owner and tostring(info.owner) or nil, leash = tonumber(info.leash),
gives = type(info.gives) == "table" and info.gives or nil,
trainer = type(info.trainer) == "table" and info.trainer or nil }
end
local function selfSpot()
local me = tableEntry(self)
if me then return me end
local pos = positionOf(self)
if not pos then return nil end
pos.r = currentBase().diameter / 2
return pos
end
function ACTIVATION.me()
local e = tableEntry(self)
if e or fighter.outOfAction then return e end
local info = engageInfo()
return { obj = self, self = true, name = tostring(info.name or "?"), status = info.status,
t = tonumber(info.t), s = tonumber(info.s), ironJaw = tonumber(info.ironJaw),
immune = type(info.immune) == "table" and info.immune or nil }
end
function ACTIVATION.picked(player, withSelf)
local p = ui.playerOf(player)
local ok, sel = __nqs_mundane_bus.selection(player)
if ok == nil then ok, sel = pcall(function() return p.getSelectedObjects() end) end
local out = {}
for _, obj in ipairs(ok and type(sel) == "table" and sel or {}) do
local okT, tags = pcall(function() return obj.getTags() end)
local tagged = false
for _, t in ipairs(okT and type(tags) == "table" and tags or {}) do tagged = tagged or t == CFG.importTag end
if tagged and (withSelf or not isSelf(obj)) then
local okO, gone = ACTIVATION.ask(obj, "isOutOfAction")
if not (okO and gone == true) then out[#out + 1] = obj end
end
end
return out
end
function ACTIVATION.targets(player, any, withSelf)
local mine, myTeam = gangOf(self)
local out, me = {}, { gang = mine, team = myTeam }
if not (mine or any) then return out end
for _, obj in ipairs(ACTIVATION.picked(player, withSelf)) do
local gang, team = gangOf(obj)
local foe = gang ~= nil and mine ~= nil and not friends({ gang = gang, team = team }, me)
if any or foe then
local e = isSelf(obj) and ACTIVATION.me() or tableEntry(obj)
if e then
if not (e.t and e.s) then
local okF, f = ACTIVATION.ask(obj, "getFighter")
local stats = okF and type(f) == "table" and type(f.stats) == "table" and f.stats or {}
e.t = e.t or tonumber(tostring(stats.T or ""):match("%d+"))
e.s = e.s or tonumber(tostring(stats.S or ""):match("%d+"))
end
e.foe = foe
out[#out + 1] = e
end
end
end
return out
end
function ACTIVATION.target(player, any)
local all = ACTIVATION.targets(player, any)
if #all < 2 then return all[1] end
local me = tableEntry(self)
if not me then return all[1] end
local best, gap = nil, nil
for _, e in ipairs(all) do
local g = baseGap(me, e)
if not gap or g < gap then best, gap = e, g end
end
return best
end
function ACTIVATION.blastTargets(player) return ACTIVATION.targets(player, true, true) end
function ACTIVATION.nearestFirst(list, of)
local me, keyed = selfSpot(), {}
for k, item in ipairs(list) do
local e = of and of(item) or item
local gap = e.self and -math.huge or (me and e.x and e.z and e.r and baseGap(me, e)) or math.huge
keyed[k] = { item = item, gap = gap, k = k }
end
table.sort(keyed, function(a, b)
if a.gap ~= b.gap then return a.gap < b.gap end
return a.k < b.k
end)
local out = {}
for k, v in ipairs(keyed) do out[k] = v.item end
return out
end
function ACTIVATION.drawTarget()
local blast = ACTIVATION.blasting()
local on = blast or (fighter.activation == "active" and not fighter.outOfAction)
if not on then
local shown = false
for _, key in ipairs(ui.viewers) do
if (view(key).targetSig or "") ~= "" then shown = true break end
end
if not shown then return end
end
for _, key in ipairs(ui.viewers) do
local v = view(key)
local objs = on and ACTIVATION.picked(key == "all" and ui.facingPlayer(key) or key, blast) or {}
local ids = {}
for k, o in ipairs(objs) do
local ok, g = pcall(function() return o.getGUID() end)
ids[k] = ok and tostring(g) or "?"
end
local sig = (blast and "blast:" or "") .. table.concat(ids, ",")
if sig ~= (v.targetSig or "") then
local wasMulti = v.targetMulti == true
v.targetSig, v.targetMulti = sig, not blast and #objs > 1 or nil
if blast then
v.target = { text = ACTIVATION.blastCount(#objs), ink = #objs > 0 and COL.valueUp or COL.valueMod }
elseif #objs == 0 then
v.target = nil
elseif #objs > 1 then
v.target = { text = string.format(CFG.targetMulti, #objs),
ink = TRAIT_RULES.spreadsAny() and COL.valueUp or COL.valueMod }
else
local e = tableEntry(objs[1])
local ok, nm = pcall(function() return objs[1].getName() end)
local name = e and e.name or (ok and nm ~= "" and nm) or "?"
v.target = { text = string.format(CFG.targetName, name), ink = COL.valueUp }
end
SKILL.drawBar(key)
if wasMulti ~= (v.targetMulti == true) then TRAIT_RULES.drawWeapons(key) end
end
end
end
function TRAIT_RULES.gapTo(player)
local aim = ACTIVATION.target(player, true)
local me = aim and tableEntry(self)
if not me then return nil end
return baseGap(me, aim), aim
end
function ACTIVATION.coverFor(w, p, aim)
local cover, band = ACTIVATION.coverBand(w, p, aim)
if not cover then return nil end
for _, a in ipairs(select(2, TRAIT_RULES.named(w))) do
local m = band == "short" and a.def.coverShort or band == "long" and a.def.coverLong or nil
if tonumber(m) then return math.max(0, cover + tonumber(m)), a.name end
end
return cover
end
function ACTIVATION.coverBand(w, p, aim)
if not (w and p and aim) or isMelee(p) then return nil end
local R = TRAIT_RULES
local function inches(key)
local t = R.parts(R.value(w, p, key))
if not t or t.dash or t.token then return nil end
return t.num
end
local sr, lr = inches("SR"), inches("LR")
if not (sr or lr) then return CFG.coverTemplate end
if not lr then return CFG.coverShort, "short" end
if not sr then return CFG.coverLong, "long" end
local me = tableEntry(self)
local gap = me and aim.x and aim.z and baseGap(me, aim)
if not gap then return CFG.coverShort, "short" end
local slack = CFG.engageSlack or 0
if aim.void and gap <= aim.void + slack then return CFG.coverLong, "long" end
if gap > sr + slack then return CFG.coverLong, "long" end
return CFG.coverShort, "short"
end
function ACTIVATION.inShort(w, p, aim)
local t = TRAIT_RULES.parts(TRAIT_RULES.value(w, p, "SR"))
if not (t and t.num) or t.dash or t.token then return false end
local me = tableEntry(self)
if not (me and aim and aim.x and aim.z) then return false end
return baseGap(me, aim) <= t.num + (CFG.engageSlack or 0)
end
function ACTIVATION.heal(a, player, rgb)
local MOD = rgbOf(COL.valueMod)
local obj = ACTIVATION.picked(player, true)[1]
if not obj then
chat(string.format("%s: %s -- nobody selected to heal", fighter.name, a.label), MOD)
return nil
end
local mine, e = isSelf(obj), nil
if mine then e = ACTIVATION.me() else e = tableEntry(obj) end
local me = tableEntry(self)
if not e or (not mine and me and not friends(e, me)) then
chat(string.format("%s: %s -- %s is no ally", fighter.name, a.label, e and e.name or "that"), MOD)
return nil
end
if e.status == "seriously_injured" then
chat(string.format("%s: %s -- %s is Seriously Injured, beyond healing", fighter.name, a.label, e.name), MOD)
return nil
end
local reach = type(a.healOn) ~= "table"
for _, k in ipairs(type(a.healOn) == "table" and a.healOn or {}) do reach = reach or k == e.status end
if not reach then
local st = STATUSES[indexOf(STATUSES, e.status) or 0]
chat(string.format("%s: %s -- %s is %s, beyond its reach", fighter.name, a.label, e.name,
st and st.label or tostring(e.status)), MOD)
return nil
end
local f = fighter
if not mine then
local ok, v = ACTIVATION.ask(obj, "getFighter")
f = ok and type(v) == "table" and v or nil
end
local w = f and type(f.wounds) == "table" and f.wounds or nil
local cur, max = w and tonumber(w.current), w and tonumber(w.max)
if not (cur and max) then return nil end
local n = math.min(math.max(0, max - cur), math.max(1, math.floor(tonumber(a.heal) or 1)))
if n <= 0 then
chat(string.format("%s: %s -- %s has no wound lost", fighter.name, a.label, e.name), MOD)
return nil
end
if mine then setWounds(cur + n) else ACTIVATION.ask(obj, "setWounds", cur + n) end
chat(string.format("%s heals %s -- %d wound%s back (%d/%d)", fighter.name, mine and "themselves" or e.name,
n, n == 1 and "" or "s", cur + n, max), rgb)
flash(obj, ACTIVATION.actionGlow(a.key, a.type))
return n
end
function ACTIVATION.everyone(o)
o = o or {}
local ok, objs = pcall(function() return getObjectsWithTag(o.tag or CFG.importTag) end)
local all, me = {}, nil
local reach, spots = nil, nil
if tonumber(o.within) then
local big = 0
for _, mm in ipairs(MODEL.BASE_SIZES) do big = math.max(big, tonumber(mm) or 0) end
for _, ov in ipairs(MODEL.OVAL_SIZES) do big = math.max(big, ov[1]) end
big = math.max(big / MODEL.MM_PER_INCH, tonumber(currentBase().length) or 0,
tonumber(currentBase().diameter) or 0)
local hops = tonumber(o.hops) or 1
reach = hops * (tonumber(o.within) + CFG.engageSlack + big) + 1
spots = { positionOf(self) }
for _, s in ipairs(o.spots or {}) do spots[#spots + 1] = s end
end
local function near(obj)
if not reach then return true end
local p = positionOf(obj)
if p then
for _, s in ipairs(spots) do
if (p.x - s.x) ^ 2 + (p.z - s.z) ^ 2 <= reach * reach then return true end
end
end
return isSelf(obj)
end
local slots = {}
for _, obj in ipairs(ok and type(objs) == "table" and objs or {}) do
if near(obj) then
local gang, team = nil, nil
if o.skip and not isSelf(obj) then gang, team = gangOf(obj) end
if gang and o.skip(gang, team) then
slots[#slots + 1] = { later = obj }
else
local e = tableEntry(obj)
if e then
slots[#slots + 1] = e
if e.self then me = e end
end
end
end
end
local function list()
local out = {}
for _, s in ipairs(slots) do
if s.obj then out[#out + 1] = s end
end
return out
end
local function rest()
for k, s in ipairs(slots) do
if s.later then slots[k] = tableEntry(s.later) or {} end
end
return list()
end
all = list()
return all, me, rest
end
local function foesOf(f, all)
local out = {}
if not ENGAGING[f.status] then return out end
for _, o in ipairs(all) do
if o ~= f and not friends(o, f) and ENGAGING[o.status] and inReach(f, o) then out[#out + 1] = o end
end
return out
end
function TRAIT_RULES.backstabNear(player)
local all, me = ACTIVATION.everyone()
if not me then
me = tableEntry(self)
if not me then return false end
all[#all + 1] = me
end
local foe = ACTIVATION.target(player)
if not foe then
local foes = foesOf(me, all)
foe = #foes == 1 and foes[1] or nil
end
if not (foe and ENGAGING[foe.status]) then return false end
for _, o in ipairs(all) do
if o ~= me and friends(o, me) and ENGAGING[o.status] and inReach(o, foe) then return true end
end
return false
end
function TRAIT_RULES.supportNear(player)
local all, me = ACTIVATION.everyone({ within = CFG.engageRange, hops = 3 })
if not me then
me = tableEntry(self)
if not me then return nil end
all[#all + 1] = me
end
local foes = foesOf(me, all)
local function counts(o) return o.master or #foesOf(o, all) == 1 end
if #foes >= 2 and #SKILL.with("master") == 0 then
local aim = ACTIVATION.target(player)
local function aimedAt(o)
if not aim then return false end
local ok, same = pcall(function() return aim.obj == o.obj or aim.obj.getGUID() == o.obj.getGUID() end)
return ok and same == true
end
local by = {}
for _, o in ipairs(foes) do
if not aimedAt(o) and counts(o) then by[#by + 1] = o.obj end
end
if #by > 0 then return -1, by end
elseif #foes == 1 then
local by = {}
for _, o in ipairs(all) do
if o ~= me and friends(o, me) and ENGAGING[o.status] and inReach(o, foes[1]) and counts(o) then
by[#by + 1] = o.obj
end
end
if #by > 0 then return 1, by end
end
return nil
end
function ACTIVATION.surroundings()
local reach = tonumber(CFG.recoveryRange) or CFG.engageRange
local all, me = ACTIVATION.everyone({ within = math.max(reach, CFG.engageRange), hops = 2 })
me = me or tableEntry(self)
local foes, helper = {}, nil
if not me then return { foes = foes } end
local function threat(a, b, range) return not friends(b, a) and ENGAGING[b.status] and inReach(a, b, range) end
for _, o in ipairs(all) do
if not o.self and threat(me, o, reach) then foes[#foes + 1] = o end
end
for _, o in ipairs(all) do
if not o.self and friends(o, me) and ENGAGING[o.status] and inReach(me, o, reach)
and (not helper or (o.assist or 0) > (helper.assist or 0)) then
local free = true
for _, e in ipairs(all) do if threat(o, e) then free = false break end end
if free then helper = o end
end
end
return { foes = foes, helper = helper }
end
function ACTIVATION.deadly()
local it = SKILL.with("deadlyBlows")[1]
local mine = it and statNumber("I")
if not mine then return nil end
local all, me = ACTIVATION.everyone({ within = CFG.engageRange, hops = 1 })
me = me or tableEntry(self)
if not me then return nil end
local foes = 0
for _, o in ipairs(all) do
if not o.self and not friends(o, me) and ENGAGING[o.status] and inReach(me, o, CFG.engageRange) then
if not (tonumber(o.i) and tonumber(o.i) < mine) then return nil end
foes = foes + 1
end
end
return foes > 0 and it.name or nil
end
function ACTIVATION.treat(player, rgb)
local me = tableEntry(self)
local best = nil
for _, obj in ipairs(me and ACTIVATION.picked(player) or {}) do
local o = tableEntry(obj)
if o and friends(o, me) and o.status == "seriously_injured" and inReach(me, o, tonumber(CFG.recoveryRange))
and (not best or baseGap(me, o) < baseGap(me, best)) then
best = o
end
end
if not best then return nil end
local ok, dice = ACTIVATION.ask(best.obj, "recoveryTest")
if not (ok and dice) then return nil end
chat(string.format("%s treats %s -- their Recovery Test is open", fighter.name, best.name), rgb)
flash(best.obj, ACTIVATION.actionGlow("treat_ally"))
return best
end
function ACTIVATION.groupOf(objs)
local me = tableEntry(self)
local near, far = {}, {}
for _, obj in ipairs(me and objs or {}) do
local o = tableEntry(obj)
if o and friends(o, me) and o.activation == "ready" then
local list = baseGap(me, o) <= (CFG.groupRange or 3) + CFG.engageSlack and near or far
list[#list + 1] = o
end
end
return near, far
end
function ACTIVATION.friendsWithin(range)
local all, me = ACTIVATION.everyone({ within = range })
me = me or tableEntry(self)
local out = {}
for _, o in ipairs(me and all or {}) do
if not o.self and friends(o, me) and baseGap(me, o) <= range + CFG.engageSlack then
out[#out + 1] = o
end
end
return out
end
function ACTIVATION.guardsOf(aim)
local rank = tostring(aim and aim.rank or ""):lower()
if rank == "" then return {} end
local all = ACTIVATION.everyone({ within = 6, spots = { { x = aim.x, y = aim.y, z = aim.z } } })
local out = {}
for _, o in ipairs(all or {}) do
local g = o.bodyguard
local ok = g and not o.self and o.obj ~= aim.obj and friends(o, aim) and o.status ~= "seriously_injured"
if ok then
ok = false
for _, r in ipairs(type(g.ranks) == "table" and g.ranks or {}) do ok = ok or tostring(r):lower() == rank end
end
if ok and baseGap(aim, o) <= (tonumber(g.range) or 2) + CFG.engageSlack then
out[#out + 1] = o
end
end
table.sort(out, function(p, q) return baseGap(aim, p) < baseGap(aim, q) end)
return out
end
function ACTIVATION.petScan()
local me = tableEntry(self)
if not me then return nil end
local function low(s) return trimText(tostring(s or "")):lower() end
local mine = ACTIVATION.ownerName()
local other = function(g) return g ~= me.gang end
local all = ACTIVATION.everyone(mine and { skip = other } or { tag = CFG.petTag, skip = other })
local boss = low(mine or me.name)
local owner, pets = nil, {}
for _, o in ipairs(all) do
if not o.self and o.gang == me.gang then
if o.owner and low(o.owner) == boss then
pets[#pets + 1] = o
elseif mine and low(o.name) == boss and not (owner and baseGap(me, owner) <= baseGap(me, o)) then
owner = o
end
end
end
local function within(pet, of)
return of ~= nil and pet.leash ~= nil and baseGap(of, pet) <= pet.leash + CFG.engageSlack
end
local at = mine and owner or (not mine and me) or nil
if owner then owner.near = within(me, owner) end
for _, p in ipairs(pets) do p.near = within(p, at) end
return { me = me, owner = owner, pets = pets }
end
function ACTIVATION.allWithin(range)
local me = selfSpot()
local out = {}
if not me then return out end
for _, o in ipairs((ACTIVATION.everyone({ within = range }))) do
if not o.self and baseGap(me, o) <= range + CFG.engageSlack then out[#out + 1] = o end
end
return out
end
function ACTIVATION.wholeWithin(range)
local all, me = ACTIVATION.everyone({ within = range })
me = me or tableEntry(self)
local out = {}
for _, o in ipairs(me and all or {}) do
if not o.self and friends(o, me) and baseGap(me, o) + 2 * (o.fp and o.fp.length / 2 or o.r) <= range + CFG.engageSlack then
out[#out + 1] = o
end
end
return out
end
function ACTIVATION.disrupters()
local range = tonumber(CFG.disruptRange) or 18
local all, me = ACTIVATION.everyone({ within = range })
me = me or tableEntry(self)
local near = {}
for _, o in ipairs(me and all or {}) do
if not o.self and not friends(o, me) and o.wyrd and o.wil and baseGap(me, o) <= range + CFG.engageSlack then
near[#near + 1] = o
end
end
return ACTIVATION.nearestFirst(near)
end
function ACTIVATION.sideOf(me, o, side)
if o.obj == me.obj or (o.self and me.self) then return false end
if side == "friends" then return friends(o, me) end
if side == "enemies" then return not friends(o, me) end
return true
end
function ACTIVATION.within(me, o, range)
range = tonumber(range)
return not range or baseGap(me, o) <= range + CFG.engageSlack
end
function ACTIVATION.aimFor(it, player)
local aim = ACTIVATION.target(player)
if not aim then return nil, "no enemy selected" end
local me = tableEntry(self)
aim.gap = me and baseGap(me, aim) or nil
local range = tonumber(it.target and it.target.range)
if range and aim.gap and aim.gap > range + CFG.engageSlack then
return nil, string.format('%s is %s" away -- out of range (%s")', aim.name,
string.format("%g", math.floor(aim.gap * 10 + 0.5) / 10), string.format("%g", range))
end
return aim
end
function ACTIVATION.areaHex(it)
local a, names = it.area, {}
local h = { label = it.name, by = fighter.name, mods = a.mods, oneAction = a.oneAction, turn = true }
local id = ACTIVATION.hexId(it.key)
if a.self and wyrdHex({ id = id, value = h }) then names[#names + 1] = { name = fighter.name } end
local all, me = ACTIVATION.everyone({ within = tonumber(a.range) })
me = me or tableEntry(self)
for _, o in ipairs(me and all or {}) do
if ACTIVATION.sideOf(me, o, a.side or "all") and ACTIVATION.within(me, o, a.range) then
local ok, took = ACTIVATION.ask(o.obj, "wyrdHex", { id = id, value = h })
if ok and took then
names[#names + 1] = { name = o.name }
flash(o.obj, rgbOf(COL.wyrdInk))
end
end
end
return names
end
local function pushAuras(auras, had)
local far = 0
for _, a in ipairs(auras or {}) do far = far and tonumber(a.range) and math.max(far, tonumber(a.range)) end
local all, me = ACTIVATION.everyone({ within = far or nil })
me = me or tableEntry(self)
local got, names = {}, {}
for _, a in ipairs((me and auras) or {}) do
for _, o in ipairs(all) do
local okG, guid = pcall(function() return o.obj.getGUID() end)
if okG and guid and ACTIVATION.sideOf(me, o, a.side) and ACTIVATION.within(me, o, a.range) then
local ok, took = ACTIVATION.ask(o.obj, "wyrdHex", { id = a.id, value = { label = a.label,
by = fighter.name, mods = a.mods, lend = a.lend, aura = true, gear = a.gear, once = a.once } })
if ok and took then got[guid], names[#names + 1] = a.id, { name = o.name } end
end
end
end
for guid, id in pairs(had or {}) do
if got[guid] ~= id then
local ok, obj = pcall(function() return getObjectFromGUID(guid) end)
if ok and obj then ACTIVATION.ask(obj, "wyrdHex", { id = id, value = false }) end
end
end
return next(got) and got or nil, names
end
function ACTIVATION.auraPush()
local w = fighter.wyrd
if type(w) ~= "table" then return {} end
local names = nil
w.hexed, names = pushAuras(ACTIVATION.auraOf(), w.hexed)
return names
end
function ACTIVATION.gearPush()
local names = nil
fighter.gearHexed, names = pushAuras(ACTIVATION.gearAuras(), fighter.gearHexed)
return names
end
function ACTIVATION.gearUnhex()
if not fighter.gearHexed then return end
ACTIVATION.unhex({ hexed = fighter.gearHexed })
fighter.gearHexed = nil
end
function ACTIVATION.auraPull()
local all, me = ACTIVATION.everyone({ tag = CFG.wyrdTag })
me = me or tableEntry(self)
if not me then return false end
local want = {}
for _, o in ipairs(all) do
for _, a in ipairs((not o.self and o.auras) or {}) do
if type(a) == "table" and a.id and ACTIVATION.sideOf(o, me, a.side)
and ACTIVATION.within(o, me, a.range) then
want[a.id] = { label = a.label, by = o.name, mods = a.mods, lend = a.lend, aura = true,
gear = a.gear, once = a.once }
end
end
end
local changed = false
for id, h in pairs(fighter.hexes or {}) do
if h.aura and not want[id] then fighter.hexes[id], changed = nil, true end
end
for id, h in pairs(want) do
if not RULES.same((fighter.hexes or {})[id], h) then
fighter.hexes = fighter.hexes or {}
fighter.hexes[id], changed = h, true
end
end
if fighter.hexes and next(fighter.hexes) == nil then fighter.hexes = nil end
if changed then ui.drawStats() end
return changed
end
function ACTIVATION.cacophony()
local all, me = ACTIVATION.everyone({ tag = CFG.wyrdTag })
me = me or tableEntry(self)
for _, o in ipairs(me and all or {}) do
if o.cacophony and not friends(o, me) then return o end
end
return nil
end
function ACTIVATION.visionsCheck()
local all, me = ACTIVATION.everyone({ tag = CFG.wyrdTag })
me = me or tableEntry(self)
for _, o in ipairs(me and all or {}) do
local v = o.visions
if type(v) == "table" and not friends(o, me) and ACTIVATION.within(o, me, tonumber(v.range) or 0) then
local key = tostring(v.condition or "insanity")
local i = indexOf(CONDITIONS, key)
if i and conditionCount(key) == 0 then
setCondition(key, true)
ACTIVATION.purple(string.format('%s ends their activation within %s" of %s -- %s (%s)', fighter.name,
tostring(v.range), o.name, CONDITIONS[i].label, tostring(v.label or "Maddening Visions")))
flash(self, rgbOf(COL.wyrdInk))
return key
end
end
end
return nil
end
function ACTIVATION.drawReach()
local want = nil
if CFG.preMeasure and not fighter.outOfAction then
for _, key in ipairs(ui.viewers) do
local prefix, n = tostring(view(key).actHover or ""):match("^(act_.+)_(%d+)$")
local P = PANELS[prefix or ""]
local a = P and P.list[tonumber(n)]
if not want and a and (a.key == "group_activation" or tonumber(a.distribute)) then want = a end
end
end
local was = ACTIVATION.reach
if (want and want.key) == (was and was.key) then return end
if was then
for _, obj in ipairs(was) do pcall(function() obj.highlightOff() end) end
ACTIVATION.reach = nil
ACTIVATION.nerveLight(true)
end
if not want then return end
local lit, rgb = { key = want.key }, ACTIVATION.actionGlow(want.key, want.type)
for _, o in ipairs(ACTIVATION.friendsWithin(tonumber(want.distribute) or CFG.groupRange or 3)) do
lit[#lit + 1] = o.obj
pcall(function() o.obj.highlightOn(rgb) end)
end
ACTIVATION.reach = lit
end
function ACTIVATION.sees(obj)
if not (Physics and Physics.cast) then return true end
local function box(o)
local ok, b = pcall(function() return o.getBounds() end)
if not (ok and type(b) == "table" and b.center and b.size) then return nil end
local c, sz = b.center, b.size
local x, y, z = tonumber(c.x or c[1]), tonumber(c.y or c[2]), tonumber(c.z or c[3])
local w, h, dd = tonumber(sz.x or sz[1]), tonumber(sz.y or sz[2]), tonumber(sz.z or sz[3])
if not (x and y and z and w and h and dd) then return nil end
return { x = x, y = y + h / 4, z = z, w = math.min(w, dd) }
end
local from, to = box(self), box(obj)
if not (from and to) then return true end
local function passes(o)
if o == nil or o == obj or isSelf(o) then return true end
local okG, same = pcall(function() return o.getGUID() == obj.getGUID() end)
if okG and same then return true end
local okT, tagged = pcall(function() return o.hasTag(CFG.importTag) end)
return okT and tagged == true
end
local dx, dz = to.x - from.x, to.z - from.z
local flat = math.sqrt(dx * dx + dz * dz)
local px, pz = 1, 0
if flat > 0 then px, pz = -dz / flat, dx / flat end
for k = 1, math.max(1, math.floor(CFG.nerveRays or 3)) do
local side = (k % 2 == 0 and 1 or -1) * math.floor(k / 2) * (CFG.nerveSpread or 0.35) * to.w
local ex, ey, ez = to.x + px * side - from.x, to.y - from.y, to.z + pz * side - from.z
local len = math.sqrt(ex * ex + ey * ey + ez * ez)
if len <= 0 then return true end
local ok, hits = pcall(function()
return Physics.cast({ origin = { x = from.x, y = from.y, z = from.z },
direction = { x = ex / len, y = ey / len, z = ez / len },
type = 1, max_distance = len, debug = false })
end)
local clear = true
for _, h in ipairs(ok and type(hits) == "table" and hits or {}) do
if not passes(h.hit_object) then clear = false break end
end
if clear then return true end
end
return false
end
function ACTIVATION.nerveSource()
local own = statNumber("Cl")
local best = { value = own, own = own }
local far = 0
for _, r in pairs(CFG.nerveRanges or {}) do far = math.max(far, tonumber(r) or 0) end
local all, me = ACTIVATION.everyone({ within = far })
me = me or tableEntry(self)
if not me then return best end
local lend = {}
for _, o in ipairs(all) do
local range = (CFG.nerveRanges or {})[tostring(o.rank or ""):lower()]
if not o.self and friends(o, me) and range and o.cl and (not own or o.cl > own)
and baseGap(me, o) <= range + CFG.engageSlack then
lend[#lend + 1] = o
end
end
table.sort(lend, function(a, b) return a.cl > b.cl end)
for _, o in ipairs(lend) do
if ACTIVATION.sees(o.obj) then
best.value, best.from = o.cl, o
break
end
end
return best
end
function ACTIVATION.shaken()
local list, tags = {}, ACTIVATION.tags()
if not CFG.nerveOutRange then return list end
for _, t in ipairs(CFG.nerveOutNone or {}) do if tags[t] then return list end end
local prospect = tostring(fighter.rank or ""):lower() == "prospect"
local all, me = ACTIVATION.everyone({ within = CFG.nerveOutRange })
me = me or tableEntry(self)
if not me then return list end
for _, o in ipairs(all) do
if not o.self and (CFG.nerveOutFoes or friends(o, me))
and (not prospect or tostring(o.rank or ""):lower() == "prospect")
and baseGap(me, o) <= CFG.nerveOutRange + CFG.engageSlack then
list[#list + 1] = o
end
end
return list
end
function ACTIVATION.finishOthers()
local ok, objs = pcall(function() return getObjectsWithTag(CFG.importTag) end)
for _, obj in ipairs(ok and type(objs) == "table" and objs or {}) do
if not isSelf(obj) then
local okI, info = ACTIVATION.ask(obj, "engageInfo")
if okI and type(info) == "table" and info.activation == "active" then
ACTIVATION.ask(obj, "completeActivation")
end
end
end
end
local function nameList(list)
local n = {}
for _, f in ipairs(list) do n[#n + 1] = f.name end
if #n <= 1 then return n[1] or "" end
return table.concat(n, ", ", 1, #n - 1) .. " and " .. n[#n]
end
ACTIVATION.nameList = nameList
local function setStatusOf(f, key)
f.status = key
local arg = f.old and key or { key = key, quiet = true }
if f.self then setStatus(arg)
else ACTIVATION.ask(f.obj, "setStatus", arg) end
end
function runEngagement()
local mine, myTeam = gangOf(self)
local myself = { gang = mine, team = myTeam }
local all, me, rest = ACTIVATION.everyone({ within = CFG.engageRange, hops = 2, spots = { engage.spot },
skip = function(gang, team) return mine == nil or friends({ gang = gang, team = team }, myself) end })
local extra = nil
if not me then
me = tableEntry(self)
local gang, team = gangOf(self)
local pos = positionOf(self)
if not me and fighter.outOfAction and gang and pos then
me = { obj = self, self = true, gang = gang, team = team, name = fighter.name, status = "out",
r = (tonumber(currentBase().diameter) or CFG.baseDefault / MODEL.MM_PER_INCH) / 2,
x = pos.x, y = pos.y, z = pos.z }
end
if not me then
engage.spot, engage.pending = positionOf(self), false
return 0
end
all[#all + 1] = me
extra = me
end
local was = engage.spot and { x = engage.spot.x, y = engage.spot.y, z = engage.spot.z, r = me.r, fp = me.fp }
local affected = nil
local function findAffected()
affected = { me }
for _, f in ipairs(all) do
if f ~= me and not friends(f, me) and (inReach(me, f) or (was and inReach(was, f))) then
affected[#affected + 1] = f
end
end
end
findAffected()
if #affected > 1 then
all = rest()
if extra then all[#all + 1] = extra end
findAffected()
end
engage.spot, engage.pending = { x = me.x, y = me.y, z = me.z }, false
local changed, engaged, freed, n = {}, {}, {}, 0
for _, f in ipairs(affected) do
local foes = #foesOf(f, all)
if foes > 0 and ENGAGEABLE[f.status] then
setStatusOf(f, "engaged"); changed[f] = true; engaged[#engaged + 1] = f; n = n + 1
elseif foes == 0 and f.status == "engaged" then
setStatusOf(f, "active"); changed[f] = true; freed[#freed + 1] = f; n = n + 1
end
end
if n == 0 then return 0 end
local ENG, ACT = rgbOf(statusDef("engaged").color), rgbOf(statusDef("active").color)
local lines, lit, named = {}, {}, {}
local function say(f, foes)
lines[#lines + 1] = { string.format("%s is now engaged with %s", f.name, nameList(foes)), ENG }
named[f], lit[#lit + 1] = true, { f, ENG }
for _, o in ipairs(foes) do
if not named[o] then named[o], lit[#lit + 1] = true, { o, ENG } end
end
end
local myFoes = foesOf(me, all)
local news = changed[me]
for _, o in ipairs(myFoes) do news = news or changed[o] end
if #myFoes > 0 and news then say(me, myFoes) end
for _, f in ipairs(engaged) do
if not named[f] then say(f, foesOf(f, all)) end
end
if #freed > 0 then
lines[#lines + 1] = { nameList(freed) .. (#freed > 1 and " are" or " is") .. " no longer engaged", ACT }
for _, f in ipairs(freed) do lit[#lit + 1] = { f, ACT } end
end
for _, l in ipairs(lines) do chat(l[1], l[2]) end
for _, l in ipairs(lit) do flash(l[1].obj, l[2]) end
return n
end
end
do
local WEAPON_ORDER = { gun = 1, heavy = 1, sidearm = 2, melee = 3, melee_heavy = 3, grenade = 3 }
local function sortWeapons(weapons, more)
local all = {}
for _, list in ipairs({ weapons or {}, more or {} }) do
local idx = {}
for k in pairs(list) do if type(k) == "number" then idx[#idx + 1] = k end end
table.sort(idx)
for _, k in ipairs(idx) do
if type(list[k]) == "table" then all[#all + 1] = list[k] end
end
end
local keyed = {}
for n, w in ipairs(all) do keyed[n] = { w = w, n = n, r = WEAPON_ORDER[weaponType(w)] or 3 } end
table.sort(keyed, function(a, b)
if a.r ~= b.r then return a.r < b.r end
return a.n < b.n
end)
local slots, rest = {}, {}
for n, k in ipairs(keyed) do
if n <= #LAY.weaponSpots then slots[#slots + 1] = k.w else rest[#rest + 1] = k.w end
end
return slots, rest
end
function SKILL.arm(f)
local want, order = {}, {}
for _, k in ipairs(SKILL.KINDS) do
for _, name in ipairs(f[k.field] or {}) do
local d = SKILL.def(name, k.kind)
local wyrd = d and d.type == "wyrd" and ACTIVATION.continuous({ cost = d.action })
if wyrd and not (type(f.wyrd) == "table" and f.wyrd.power == SKILL.key(name)) then
elseif d and type(d.weapon) == "table" and not want[SKILL.key(name)] then
want[SKILL.key(name)] = { weapon = d.weapon, kind = k.kind }
order[#order + 1] = SKILL.key(name)
end
end
end
local changed, all, have, named, hand = false, {}, {}, {}, nil
local hw = type(CFG.handWeapon) == "table" and SKILL.key(tostring(CFG.handWeapon.name or "")) or nil
for _, list in ipairs({ sortWeapons(f.weapons, f.moreWeapons) }) do
for _, w in ipairs(list) do
if w.hand then
hand = w
elseif hw and hw ~= "" and not w.from and SKILL.key(w.name or "") == hw then
changed = true
elseif w.from and not want[w.from] then
changed = true
else
all[#all + 1] = w
if w.from then have[w.from] = true end
named[SKILL.key(w.name or "")] = named[SKILL.key(w.name or "")] or w
w.needs = nil
end
end
end
for _, w in ipairs(all) do
if not w.from and w.sucker then
w.sucker = nil
for _, p in ipairs(w.profiles or {}) do p.sucker = nil end
end
end
local function sucker(w, key)
local d = SKILL.def(key, want[key].kind)
if not (d and d.sucker) then return end
w.sucker = true
for _, p in ipairs(w.profiles or {}) do p.sucker = true end
end
for _, key in ipairs(order) do
local give = want[key].weapon
local own = named[SKILL.key(give.name or "")]
if have[key] then
elseif own then
if want[key].kind == "skill" and not own.from then own.needs = key; sucker(own, key) end
else
local w = RULES.copy(give)
w.from, w.fromKind = key, want[key].kind
sucker(w, key)
local d = SKILL.def(key, want[key].kind)
w.fromWyrd = (d and d.type == "wyrd") or nil
all[#all + 1], changed = w, true
end
end
local give, mark = SKILL.hand(all)
if give and hand and hand.hand == mark then
all[#all + 1] = hand
elseif give then
local w = RULES.copy(give)
w.light, w.ignoreAA, w.hand = nil, nil, mark
all[#all + 1], changed = w, true
elseif hand then
changed = true
end
if changed then f.weapons, f.moreWeapons = sortWeapons(all) end
if changed and f == fighter then TRAIT_RULES.roles() end
return changed
end
function SKILL.hand(list)
local hw = CFG.handWeapon
if type(hw) ~= "table" or type(hw.profiles) ~= "table" then return nil end
for _, w in ipairs(list) do
for _, p in ipairs(w.profiles or {}) do
local melee = isMelee(p) and not p.sucker
and (not hw.ignoreAA or not TRAIT_RULES.number(p, TRAIT.additional))
if melee or (hw.light and hasTrait(p, TRAIT.light)) then
return nil
end
end
end
local mark = tostring(hw.name or "")
for _, p in ipairs(hw.profiles) do
for _, k in ipairs({ "SR", "LR", "S", "AP", "L", "D", "Am", "traits" }) do
mark = mark .. "|" .. tostring(type(p) == "table" and p[k] or "")
end
end
return hw, mark
end
function setFighter(data)
data = type(data) == "table" and data or {}
if ACTIVATION.nerve then ACTIVATION.nerveLight(false); ACTIVATION.nerve = nil end
ACTIVATION.roll = nil
local base = defaultFighter()
local f = {}
for k, v in pairs(base) do f[k] = v end
for k, v in pairs(data) do f[k] = v end
local stats = base.stats
if type(data.stats) == "table" then
for k, v in pairs(data.stats) do stats[k] = v end
end
f.stats = stats
local given = type(data.wounds) == "table" and data.wounds or nil
local maxW = math.max(1, math.floor(
tonumber(given and given.max) or tonumber(f.stats.W) or 1))
f.wounds = { max = maxW, current = clamp(given and given.current or maxW, 0, maxW) }
f.status = statusDef(f.status).key
f.conditions = type(f.conditions) == "table" and f.conditions or {}
f.statEdits = type(f.statEdits) == "table" and f.statEdits or {}
f.actionsLeft = clamp(math.floor(tonumber(f.actionsLeft) or 0), 0, 2)
f.usedActions = type(f.usedActions) == "table" and f.usedActions or {}
if f.activation ~= "ready" and f.activation ~= "active" then
f.activation = f.actionsLeft > 0 and "active" or nil
end
f.outOfAction = f.outOfAction == true
f.outCold = f.outOfAction and f.outCold == true or nil
f.startedSI = f.startedSI == true and f.activation == "active"
if type(f.recovery) == "table" then
f.recovery.dice = clamp(math.floor(tonumber(f.recovery.dice) or 1), 1, ACTIVATION.MAX_DICE)
local foes = f.recovery.foes
f.recovery.foes = type(foes) == "string" and foes ~= "" and foes or nil
else
f.recovery = nil
end
f.treated = f.status == "seriously_injured" and not f.outOfAction and (tonumber(f.treated) or 0) >= 1
and math.floor(tonumber(f.treated)) or nil
f.grouped = f.grouped == true and f.activation == "ready" and not f.outOfAction or nil
f.nextUp = f.nextUp == true and f.activation == "ready" and not f.outOfAction or nil
f.owner = type(f.owner) == "string" and trimText(f.owner) ~= "" and trimText(f.owner) or nil
f.petRound = type(f.petRound) == "table" and next(f.petRound) ~= nil and f.petRound or nil
local marks = math.floor(tonumber(f.readyMarks) or -1)
f.readyMarks = (f.activation == "ready" and marks >= 1 or f.activation == "active" and marks >= 0) and marks or nil
f.noReady = f.noReady == true and not f.outOfAction or nil
f.shots = f.activation == "active" and type(f.shots) == "table" and f.shots or nil
f.assaulted = f.activation == "active" and f.assaulted == true or nil
f.shotsPaid = f.activation == "active" and math.floor(tonumber(f.shotsPaid) or 0) > 0
and math.floor(tonumber(f.shotsPaid)) or nil
f.aimedShot = f.activation == "active" and f.aimedShot == true or nil
f.fight = f.activation == "active" and type(f.fight) == "table" and f.fight or nil
f.rolesChosen = f.rolesChosen == true or nil
f.freeStrike = f.activation == "active" and f.freeStrike == true or nil
f.usedOnce = type(f.usedOnce) == "table" and next(f.usedOnce) ~= nil and f.usedOnce or nil
f.boosted = type(f.boosted) == "table" and next(f.boosted) ~= nil and f.boosted or nil
f.stimms = type(f.stimms) == "table" and next(f.stimms) ~= nil and f.stimms or nil
f.danceReady = f.activation == "active" and f.danceReady == true or nil
f.chemSlug = type(f.chemSlug) == "table" and (f.chemSlug.state == "waiting" or f.chemSlug.state == "on")
and f.chemSlug or nil
f.switchedOff = type(f.switchedOff) == "table" and next(f.switchedOff) ~= nil and f.switchedOff or nil
f.timed = type(f.timed) == "table" and next(f.timed) ~= nil and f.timed or nil
f.burnt = type(f.burnt) == "table" and next(f.burnt) ~= nil and f.burnt or nil
f.hexes = type(f.hexes) == "table" and next(f.hexes) ~= nil and f.hexes or nil
if type(f.wyrd) == "table" then
f.wyrd.kept = nil
if f.activation ~= "active" then f.wyrd.cast, f.wyrd.held, f.wyrd.concentrate, f.wyrd.locked = nil, nil, nil, nil end
f.wyrd.power = type(f.wyrd.power) == "string" and f.wyrd.power or nil
if next(f.wyrd) == nil then f.wyrd = nil end
else
f.wyrd = nil
end
f.skills = SKILL.parse(f.skills)
f.wargear = SKILL.parse(f.wargear)
f.base = validBase(f.base)
f.height = tonumber(f.height) or MODEL.height(self)
f.lift = tonumber(f.lift) and tonumber(f.lift) ~= 0
and clamp(tonumber(f.lift), -CFG.liftMax, CFG.liftMax) or nil
f.toughness = nil
f.weapons, f.moreWeapons = sortWeapons(f.weapons, f.moreWeapons)
TRAIT_RULES.keepRoles(f, fighter)
SKILL.arm(f)
for _, w in pairs(f.weapons) do
for _, p in ipairs((type(w) == "table" and w.profiles) or {}) do
if p.jammed then p.ammo = "jam" elseif p.ammoOut then p.ammo = "out" end
p.jammed, p.ammoOut = nil, nil
end
end
fighter = f
TRAIT_RULES.roles()
ACTIVATION.fireShown = ACTIVATION.traitsNow()
ACTIVATION.gangNear = nil
refresh()
ACTIVATION.delaqueCheck()
ACTIVATION.petMark()
ACTIVATION.petCheck(true)
return true
end
function getFighter() return fighter end
function SKILL.switched()
local off, shape = SKILL.off(), SKILL.shape()
if off == SKILL.wasOff and shape == SKILL.wasShape then return end
local rebuild = shape ~= "" and shape ~= SKILL.builtShape and (SKILL.hasWyrd() or #SKILL.with("injured") > 0)
and ui.built
if off ~= SKILL.wasOff then ACTIVATION.trainerMoved() end
SKILL.wasOff, SKILL.wasShape = off, shape
if rebuild then return refresh() end
ui.drawStats()
SKILL.drawBar()
ui.drawConditionBar()
TRAIT_RULES.drawWeapons()
ui.drawActions()
ui.swapActions()
end
function ui.swapActions()
for _, k in ipairs(ui.viewers) do
local v = view(k)
local now = ui.flyoutOf("btnActions", k)
if ui.IS_ACTIONS[v.open or ""] and v.open ~= now then
ui.showFlyout(now, k, true)
ui.requestHide(k)
end
end
end
function setWounds(n)
fighter.wounds.current = clamp(n, 0, fighter.wounds.max)
ui.drawHp()
ui.drawStats()
for _, it in ipairs(SKILL.with("stimm")) do
if type(it.stimm) == "table" and it.stimm.wounds then ui.drawActions() break end
end
SKILL.switched()
onWoundsChanged(fighter.wounds.current, fighter.wounds.max)
return fighter.wounds.current
end
function applyDamage(n) return setWounds(fighter.wounds.current - (tonumber(n) or 1)) end
function healWounds(n) return setWounds(fighter.wounds.current + (tonumber(n) or 1)) end
function setStatus(key)
local quiet = false
if type(key) == "table" then key, quiet = key.key or key.value, key.quiet == true end
local def = statusDef(key)
local before = fighter.status
fighter.status = def.key
if def.key ~= "seriously_injured" then fighter.treated = nil end
if def.key == "seriously_injured" then ACTIVATION.wyrdDrop() end
ui.drawStatus()
TRAIT_RULES.drawWeapons()
ui.drawStats()
SKILL.switched()
ui.swapActions()
if ACTIVATION.gangRule("palaniteGang") then ui.drawActions() end
if def.key ~= "seriously_injured" and SKILL.builtStatus and SKILL.statusSig() ~= SKILL.builtStatus then refresh() end
if def.key ~= before and not quiet then
chat(string.format("%s is now %s", fighter.name, def.label), rgbOf(def.color))
flash(self, rgbOf(def.color))
end
if def.key == "seriously_injured" and before ~= def.key then checkEngagement() end
onStatusChanged(def.key, def.label)
if def.key ~= before then
__nqs_mundane_bus.send({
kind = "state_change", action = "status",
fighter = fighter and fighter.name or nil,
field = "status",
from = before,
to = def.key,
label = def.label,
})
end
return def.key
end
function highlight(v)
if type(v) ~= "table" then
v = rgbOf(v == nil and statusDef(fighter.status).color
or indexOf(STATUSES, v) and statusDef(v).color or v)
end
flash(self, v)
return true
end
function setReady(on)
local hand = false
if type(on) == "table" then on, hand = on.value, on.hand == true end
if on then ACTIVATION.turnOver(hand) end
if on then ACTIVATION.knockTurn = nil end
if on and not hand then fighter.petRound = nil end
if on and fighter.outOfAction then return false end
if on and not hand then ACTIVATION.comedown(nil, function() end, true) end
local marks = ACTIVATION.marks()
if on and fighter.noReady then
fighter.noReady = nil
if not hand then
marks = marks - 1
on = marks > 0
chat(on and string.format("%s gets only %d Ready marker%s this round (Flash)", fighter.name, marks,
marks == 1 and "" or "s")
or string.format("%s gets no Ready marker this round (Flash)", fighter.name), rgbOf(COL.valueMod))
end
end
if fighter.activation == "active" then
ACTIVATION.wyrdEnd()
ACTIVATION.backsEnd()
end
fighter.activation = on and "ready" or nil
fighter.readyMarks = on and ACTIVATION.marks() > 1 and marks or nil
fighter.actionsLeft, fighter.usedActions, fighter.startedSI, fighter.lostAction = 0, {}, false, nil
setGroupActivated(false)
setNextUp(false)
TRAIT_RULES.endVolleys()
TRAIT_RULES.endFight()
TRAIT_RULES.endShots()
ACTIVATION.endQuestion()
ACTIVATION.endFear()
ui.drawReady()
ui.drawActions()
onActionsChanged(fighter.actionsLeft)
return fighter.activation == "ready"
end
function ACTIVATION.marks()
local n, tags = 1, ACTIVATION.tags()
for tag, m in pairs(type(CFG.readyMarks) == "table" and CFG.readyMarks or {}) do
if tags[tostring(tag):lower()] then n = math.max(n, math.floor(tonumber(m) or 1)) end
end
return n
end
function ACTIVATION.loseMark(why)
return __nqs_mundane_bus.within("why", why, function()
local left = ACTIVATION.loseMarkNow()
__nqs_mundane_bus.readiness()
return left
end)
end
function ACTIVATION.loseMarkNow()
local marks = tonumber(fighter.readyMarks)
if fighter.activation == "ready" then
if marks and marks > 1 then
fighter.readyMarks = marks - 1
ui.drawReady()
return marks - 1
end
setReady(false)
return 0
end
if fighter.activation == "active" and marks and marks > 0 then
fighter.readyMarks = marks - 1
return marks - 1
end
return nil
end
function ACTIVATION.readyHalves()
if not (hasAsset("dice_half") and ACTIVATION.marks() > 1) then return false, false, false end
local left, act = tonumber(fighter.readyMarks) or 0, fighter.activation
return true, act == "ready" and left >= 2, (act == "ready" or act == "active") and left >= 1
end
function activate(player)
if fighter.outOfAction then return 0 end
local was = fighter.status
ACTIVATION.finishOthers()
__nqs_mundane_bus.send({ kind = "activation", state = "start",
group = fighter.grouped and __nqs_mundane_bus.card.group or nil, by = player })
__nqs_mundane_bus.card.group = nil
setGroupActivated(false)
setNextUp(false)
if fighter.readyMarks then fighter.readyMarks = math.max(0, fighter.readyMarks - 1) end
ACTIVATION.delaqueCheck()
ACTIVATION.wyrdStart()
local suppressed, frozen = fighter.status == "suppressed", ACTIVATION.frozen()
if suppressed then setStatus({ key = "active", quiet = true }) end
fighter.activation, fighter.startedSI = "active", fighter.status == "seriously_injured"
fighter.actionsLeft, fighter.usedActions = (suppressed or frozen) and 1 or 2, {}
fighter.lostAction = suppressed or nil
fighter.jumping, fighter.glys = nil, nil
if fighter.dodgeLimit == "waiting" then fighter.dodgeLimit = "on" else fighter.dodgeLimit = nil end
ACTIVATION.knockTurn = nil
TRAIT_RULES.endVolleys()
TRAIT_RULES.endFight()
TRAIT_RULES.endShots()
if not ACTIVATION.traitsCheck() then
ui.drawReady()
ui.drawActions()
end
local col = rgbOf(statusDef("active").color)
local slug = fighter.chemSlug
if type(slug) == "table" and slug.state == "waiting" then slug.state, slug.used = "on", nil end
chat(suppressed and string.format("%s activates -- no longer Suppressed, 1 action", fighter.name)
or string.format("%s activates", fighter.name), col)
if ACTIVATION.slugged() then
chat(string.format("%s - %s: the first action costs one less", fighter.name, tostring(slug.label or "Chem Slug")),
rgbOf(COL.valueUp))
ui.drawActions()
end
if suppressed then flash(self, col) end
if frozen then ACTIVATION.purple(string.format("%s is caught in %s -- 1 action", fighter.name, frozen)) end
local dodged, dodger = ACTIVATION.dodgeBlocks("shoot")
if dodged then
chat(string.format("%s - %s: only Move, Dash, Crawl or Retreat this activation", fighter.name, dodger.name),
rgbOf(COL.valueMod))
end
onActionsChanged(fighter.actionsLeft)
ACTIVATION.petActivated(was, function()
ACTIVATION.comedown(player, function()
if fighter.activation ~= "active" then return end
ACTIVATION.firstCheck(player, function()
if fighter.activation ~= "active" then return end
ACTIVATION.insane(player, function()
if fighter.activation ~= "active" then return end
ACTIVATION.boosterAsk(player, function()
if fighter.activation ~= "active" then return end
ACTIVATION.glysAsk(player, function()
if fighter.activation ~= "active" then return end
ACTIVATION.erratic(player, function()
if fighter.activation ~= "active" then return end
ACTIVATION.chemsAsk(player, function()
if fighter.activation ~= "active" then return end
if suppressed and not frozen and #SKILL.with("springUp") > 0 then ACTIVATION.spring(player) end
if #SKILL.with("unstoppable") > 0 then ACTIVATION.unstoppable(player) end
end)
end)
end)
end)
end)
end)
end)
end)
return fighter.actionsLeft
end
function ACTIVATION.unstoppable(player)
local max = tonumber(fighter.wounds.max) or 0
if (tonumber(fighter.wounds.current) or 0) >= max or not statNumber("Wil") then return end
ACTIVATION.rollTest("Wil", player, { why = "Unstoppable", done = function(test)
local now = tonumber(fighter.wounds.current) or 0
if not test.passed or fighter.outOfAction or now >= max then return end
setWounds(now + 1)
chat(string.format("%s is Unstoppable -- regains 1 wound (%d/%d)", fighter.name, now + 1, max),
rgbOf(COL.valueUp))
end })
end
function completeActivation(player)
if fighter.activation ~= "active" then return nil end
local recover = fighter.startedSI and fighter.status == "seriously_injured"
local again = (tonumber(fighter.readyMarks) or 0) > 0
ACTIVATION.wyrdEnd()
fighter.activation, fighter.actionsLeft, fighter.startedSI, fighter.lostAction = again and "ready" or nil, 0, false, nil
if not again then fighter.readyMarks = nil end
local jumped = fighter.jumping ~= nil or fighter.glys ~= nil
fighter.jumping, fighter.glys = nil, nil
if fighter.dodgeLimit == "on" then fighter.dodgeLimit = nil end
ACTIVATION.knockTurn = nil
TRAIT_RULES.endVolleys()
TRAIT_RULES.endFight()
TRAIT_RULES.endShots()
ACTIVATION.endQuestion()
ACTIVATION.endFear()
if not ACTIVATION.traitsCheck() then
if jumped then ui.drawStats() end
ui.drawReady()
ui.drawActions()
end
onActionsChanged(0)
chat(again and string.format("%s has completed their activation -- %d more this round", fighter.name, fighter.readyMarks)
or string.format("%s has completed their activation", fighter.name))
__nqs_mundane_bus.send({ kind = "activation", state = "end", by = player })
ACTIVATION.backsEnd()
ACTIVATION.visionsCheck()
ACTIVATION.timedEnd()
local near = recover and ACTIVATION.surroundings() or nil
if near and #near.foes > 0 then
__nqs_mundane_bus.within("cause", { action = "Recovery" }, function()
setOutOfAction({ value = true, why = 'within 1" of ' .. ACTIVATION.nameList(near.foes) })
end)
return "out"
end
local function rest()
local asked = ACTIVATION.stimmMoved(function()
if near and not fighter.outOfAction and fighter.status == "seriously_injured" then recoveryTest(near) end
end)
if recover and not asked then recoveryTest(near) end
end
if not ACTIVATION.slugEnd(rest) then rest() end
return recover and "recovery" or "done"
end
function getActivation()
return { activation = fighter.activation, actionsLeft = fighter.actionsLeft,
outOfAction = fighter.outOfAction == true, grouped = fighter.grouped == true,
nextUp = fighter.nextUp == true, readyMarks = fighter.readyMarks }
end
GR_SHOWN_STATS = true
function getShownStats()
local out = {}
for _, key in ipairs({ "M", "WS", "BS", "S", "T", "W", "I", "A", "Ld", "Cl", "Wil", "Int", "Sv" }) do
out[key] = statText(key, TRAIT_RULES.saveContext())
end
return JSON.encode(out)
end
function setGroupActivated(on)
if type(on) == "table" then
__nqs_mundane_bus.card.group = on.value == true and on.group or nil
on = on.value
end
on = on == true and fighter.activation == "ready" and not fighter.outOfAction
if on == (fighter.grouped == true) then return on end
fighter.grouped = on or nil
ui.drawName()
__nqs_mundane_bus.readiness()
ui.drawReady()
return on
end
function setNextUp(on)
if type(on) == "table" then on = on.value end
on = on == true and fighter.activation == "ready" and not fighter.outOfAction
if on == (fighter.nextUp == true) then return on end
fighter.nextUp = on or nil
ui.drawReady()
return on
end
function setOutOfAction(on)
local why, cold = nil, nil
if type(on) == "table" then on, why, cold = on.value, on.why, on.cold end
on = on == true
if on == (fighter.outOfAction == true) then return on end
if on and ACTIVATION.tenacious(why) then return false end
local shaken = on and ACTIVATION.shaken() or {}
fighter.outOfAction = on
fighter.outCold = on and cold == true or nil
if on then
fighter.recovery, fighter.activation, fighter.actionsLeft, fighter.startedSI = nil, nil, 0, false
fighter.treated, fighter.readyMarks, fighter.jumping, fighter.glys = nil, nil, nil, nil
ACTIVATION.wyrdDrop()
ACTIVATION.gearUnhex()
setGroupActivated(false)
setNextUp(false)
TRAIT_RULES.endShots()
if ACTIVATION.nerve then
ACTIVATION.nerveLight(false)
ACTIVATION.nerve = nil
end
ui.drawReady()
ui.drawActions()
end
ACTIVATION.draw()
ui.drawStats()
SKILL.drawBar()
SKILL.switched()
local col = rgbOf(statusDef("seriously_injured").color)
chat(on and string.format("%s %s%s", fighter.name, fighter.outCold and "is Out Cold" or "goes Out of Action",
why and (" -- " .. why) or "")
or string.format("%s is revived -- no longer Out of Action", fighter.name), col)
flash(self, col)
if on then
if #shaken > 0 then
chat(string.format("%s must take a Nerve Check", ACTIVATION.nameList(shaken)),
rgbOf(statusDef("suppressed").color))
end
for _, o in ipairs(shaken) do ACTIVATION.ask(o.obj, "nerveCheck") end
checkEngagement()
end
ACTIVATION.gangMoved()
ACTIVATION.petCheck(true)
ACTIVATION.tellController(not on)
__nqs_mundane_bus.readiness()
__nqs_mundane_bus.send({
kind = "state_change", action = "out_of_action",
fighter = fighter and fighter.name or nil,
field = "out_of_action",
from = not on,
to = on,
out_cold = fighter and fighter.outCold or nil,
why = why,
})
return on
end
function ACTIVATION.tellController(back)
local gang = ui.gangOf(self)
if not gang or gang == "" then gang = trimText(fighter.gang or "") end
local hard = not back and SKILL.with("ironHard")[1] or nil
local bottle = hard and type(hard.ironHard) == "table" and tonumber(hard.ironHard.bottle) or nil
for _, obj in ipairs(ACTIVATION.controllers()) do
ACTIVATION.ask(obj, "onFighterOut", { gang = gang, name = fighter.name, back = back or nil,
player = __nqs_mundane_bus.clickerColor(),
ironHard = bottle and { bottle = bottle, item = hard.name } or nil })
end
end
function setPlaying(t)
t = type(t) == "table" and t or {}
if t.all or type(t.colors) ~= "table" then ui.playing = nil return end
local set = {}
for _, c in ipairs(t.colors) do if type(c) == "string" then set[c] = true end end
ui.playing = set
end
function ui.fetchPlaying()
for _, obj in ipairs(ACTIVATION.controllers()) do
local okC, t = ACTIVATION.ask(obj, "getPlaying")
if okC and type(t) == "table" then setPlaying(t) return end
end
end
function useAction(key, player)
local scripted = __nqs_mundane_bus.scripted(key)
key, player = keyValue(key, player)
player = scripted or player
local a = ACTIONS[indexOf(ACTIONS, key) or 0] or SKILL.action(key)
if not a then return false end
if a.key == "reload" then return ACTIVATION.reload(player) end
if a.once and (fighter.usedOnce or {})[a.key] then
chat(string.format("%s has used %s already -- once a game", fighter.name, a.label), rgbOf(COL.valueMod))
return false
end
if a.activated and fighter.activation ~= "active" then
chat(string.format("%s can take %s only in their own activation", fighter.name, a.label), rgbOf(COL.valueMod))
return false
end
if a.boost and (fighter.boosted or {})[a.key] then
chat(string.format("%s - %s is on already", fighter.name, a.label), rgbOf(COL.valueMod))
return false
end
if type(a.stimm) == "table" and tonumber(a.stimm.wounds)
and (tonumber(fighter.wounds.current) or 0) >= (tonumber(fighter.wounds.max) or 0) then
chat(string.format("%s has no wound lost -- %s would do nothing", fighter.name, a.label), rgbOf(COL.valueMod))
return false
end
local arm = ACTIVATION.armBlocks(a.key)
if arm then
chat(arm, rgbOf(COL.valueMod))
return false
end
if not SKILL.inStatus(a) then
chat(string.format("%s can't take %s while %s", fighter.name, a.label, statusDef(fighter.status).label),
rgbOf(COL.valueMod))
return false
end
local refused = a.type == "wyrd" and ACTIVATION.wyrdRefuses(a)
if refused then
ACTIVATION.purple(refused)
return false
end
local several = ACTIVATION.aimsAt(a) == "one" and #ACTIVATION.picked(player, a.heal ~= nil)
if several and several > 1 then
chat(string.format("%s: %s takes one target -- %d fighters are selected", fighter.name, a.label, several),
rgbOf(COL.valueMod))
return false
end
if a.type == "wyrd" and a.kind == "skill" and ACTIVATION.voidAsk(a, player) then return false end
if a.key == "coup_de_grace" and ACTIVATION.loyalAsk(a, player) then return false end
if a.key == "recovery_test" then recoveryTest() end
local spending = fighter.actionsLeft > 0 and not a.always
local paid = SKILL.costOf(a)
local free = SKILL.firstFree(a.key)
if spending then
fighter.actionsLeft = math.max(0, fighter.actionsLeft - SKILL.cost(a))
fighter.usedActions[a.key] = true
if a.asAction then fighter.usedActions[a.asAction] = true end
local own = tostring(SKILL.ownCost(a) or ""):sub(1, 1)
if ACTIVATION.slugged() and (own == "D" or own == "S") then fighter.chemSlug.used = true end
if a.key == "shoot" or a.key == "braced_shot" or a.key == "aimed_shot" then
fighter.shotsPaid = (tonumber(fighter.shotsPaid) or 0) + 1
end
end
if free and paid == "F" then SKILL.useUp(free) end
local strike = a.key == "fight" or a.key == "coup_de_grace"
if strike then fighter.freeStrike = nil end
if a.key == "fight" and fighter.activation == "active" then fighter.danceReady = true end
if (a.key == "engage" or a.key == "charge") and fighter.activation == "active" then fighter.freeStrike = true end
if a.key == "charge" or strike then TRAIT_RULES.drawWeapons() end
if a.key == "charge" then ui.drawStats() end
if a.key == "aimed_shot" and fighter.activation == "active" then fighter.aimedShot = true end
local left = not spending and ""
or fighter.actionsLeft == 0 and ", no actions left"
or string.format(", %d action%s left", fighter.actionsLeft, fighter.actionsLeft == 1 and "" or "s")
local rgb = a.type == "wyrd" and rgbOf(COL.wyrdInk)
or rgbOf(mixColor(ACTION_TYPES[a.type or ""] or "#E6E6E6ff", "#FFFFFFff", 0.55))
local head = string.format("%s: %s (%s)", fighter.name, a.label, paid or "")
local moving = (a.distance or a.lines) and a or ACTIVATION.bracedMove(a)
if moving then ACTIVATION.moveBy(moving, player, rgb, head)
elseif not a.stimm then chat(head .. left, rgb) end
if a.escape then ACTIVATION.escape(a, player) end
if a.key == "treat_ally" then ACTIVATION.treat(player, rgb)
elseif a.key == "group_activation" then groupActivation(player)
elseif a.key == "coup_de_grace" then ACTIVATION.coup(player)
elseif a.key == "concentrate" and a.type == "wyrd" then ACTIVATION.concentrate()
elseif (a.key == "maintain_control_s" or a.key == "maintain_control_f") and a.type == "wyrd" then
ACTIVATION.maintain(a, player)
elseif a.type == "wyrd" and a.kind == "skill" then ACTIVATION.cast(a, player) end
if a.distribute then ACTIVATION.distribute(a, player) end
if a.check then ACTIVATION.checked(a, player, rgb)
elseif a.heal then ACTIVATION.heal(a, player, rgb) end
if a.burst then ACTIVATION.burst(a, player) end
if a.restrain then ACTIVATION.restrain(a, player, rgb) end
if a.enrage then ACTIVATION.enrage(a, player, rgb) end
if a.regen then ACTIVATION.regenerate(a, player) end
ACTIVATION.pulseWeapons(a.key)
if a.once then
fighter.usedOnce = fighter.usedOnce or {}
fighter.usedOnce[a.key] = true
if a.spends then
SKILL.drawBurnt()
ui.drawStats()
end
end
if a.boost then ACTIVATION.boost(a, rgb) end
if a.stimm then ACTIVATION.stimm(a, rgb, (paid or "") .. left) end
if a.chemSlug then ACTIVATION.chemSlug(a, player, rgb) end
if a.shockwave then ACTIVATION.shockwave(a, player) end
if a.flex then ACTIVATION.flex(a, player) end
TRAIT_RULES.dropAims()
TRAIT_RULES.drawGlows()
ui.drawReady()
ui.drawActions()
onActionsChanged(fighter.actionsLeft)
onActionChosen(player, a.key)
return true
end
function cycleStatus()
local i = indexOf(STATUSES, fighter.status) or 1
return setStatus(STATUSES[i % #STATUSES + 1].key)
end
function getBase() return currentBase() end
function getFootprint()
local b, pos = currentBase(), positionOf(self)
if not pos then return nil end
local fp = MODEL.footprintOf(b, MODEL.yawOf(self))
local yaw = 0
if fp then yaw = math.deg((math.atan2 or math.atan)(fp.uz, fp.ux)) % 180 end
return { shape = b.shape, length = b.length, width = b.width, yaw = yaw, x = pos.x, z = pos.z }
end
function setBase(v)
local len, axis
if type(v) == "table" then
len, axis = tonumber(v.length), v.axis
if v.mm == nil and v.value == nil and tonumber(v.diameter) then
v = tonumber(v.diameter) * MODEL.MM_PER_INCH
else
v = v.mm or v.value
end
end
local mm = tonumber(v)
if not mm and v ~= nil then
local _line
mm, _line, len = MODEL.baseLine("Base: " .. tostring(v))
end
if mm and mm > 0 then
fighter.base = MODEL.baseRecord(mm, "manual", nil, nil, nil, len, axis or (len and MODEL.axisOf(self)))
else
fighter.base = MODEL.measureBase(self)
end
return currentBase()
end
function getHeight()
local h = tonumber(fighter.height)
if not h then return nil end
local ok, s = pcall(function() return self.getScale() end)
local sy = math.abs(ok and s and tonumber(s.y or s[2]) or 1)
return { height = h * sy, units = h }
end
function setHeight(v)
if type(v) == "table" then v = v.height or v.value end
local ok, s = pcall(function() return self.getScale() end)
local sy = math.max(0.01, math.abs(ok and s and tonumber(s.y or s[2]) or 1))
fighter.height = tonumber(v) and tonumber(v) / sy or MODEL.height(self)
refresh()
return getHeight()
end
function getLift() return tonumber(fighter.lift) or 0 end
function setLift(v)
if type(v) == "table" then v = v.value or v.lift end
local max = tonumber(CFG.liftMax) or 5
local n = math.floor(clamp(tonumber(v) or 0, -max, max) * 1000 + 0.5) / 1000
fighter.lift = n ~= 0 and n or nil
if ui.built then ui.place() end
return getLift()
end
function nudgeLift(steps)
if type(steps) == "table" then steps = steps.value end
return setLift(getLift() + (tonumber(steps) or 1) * (tonumber(CFG.liftStep) or 0.1))
end
function baseToBase(other)
if type(other) == "string" then
local ok, o = pcall(function() return getObjectFromGUID(other) end)
other = ok and o or nil
end
local a, b = positionOf(self), other and positionOf(other)
if not (a and b) then return nil end
local ob = nil
if isSelf(other) then ob = currentBase() else
local ok, v = ACTIVATION.ask(other, "getBase")
ob = (ok and validBase(v)) or MODEL.measureBase(other) or MODEL.baseRecord(CFG.baseDefault, "default")
end
local mine = currentBase()
a.r, b.r = mine.diameter / 2, ob.diameter / 2
a.fp, b.fp = MODEL.footprintOf(mine, MODEL.yawOf(self)), MODEL.footprintOf(validBase(ob), MODEL.yawOf(other))
return baseGap(a, b)
end
function engageInfo()
local will = 0
for _, it in ipairs(SKILL.with("ironWill")) do will = will + math.max(0, math.floor(tonumber(it.ironWill) or 0)) end
local assist, kits = 0, {}
for _, it in ipairs(SKILL.with("assist")) do
local n = math.max(0, math.floor(tonumber(it.assist) or 0))
if n > 0 then assist, kits[#kits + 1] = assist + n, it.name end
end
local wil = ACTIVATION.wyrdCan() and statNumber("Wil") or nil
local cacophony, void = ACTIVATION.liveField("rerollHits"), ACTIVATION.liveField("void")
local immune = ACTIVATION.immunity()
local cloak, soul = SKILL.with("refraction")[1], SKILL.with("voidSoul")[1]
local small, iron = SKILL.with("smallTarget")[1], SKILL.with("bottleReroll")[1]
local stare, dodger = SKILL.ready("ironStare"), SKILL.ready("bulletDodger")
local guard, mech = SKILL.with("bodyguard")[1], SKILL.with("vehicleAssist")[1]
local agMod, agRr = ACTIVATION.agilityMod(), ACTIVATION.agilityReroll()
local base = currentBase()
return { name = fighter.name, status = fighter.status, diameter = base.diameter,
shape = base.shape, length = base.length, axis = base.axis,
ironWill = will > 0 and will or nil, wyrd = wil and true or nil, wil = wil,
assist = assist > 0 and assist or nil, assistWith = assist > 0 and table.concat(kits, ", ") or nil,
out = fighter.outOfAction == true or nil, activation = fighter.activation,
rank = fighter.rank, cl = statNumber("Cl"), ld = statNumber("Ld"),
t = statNumber("T"), s = statNumber("S"), i = statNumber("I"), loner = ACTIVATION.tags().loner or nil,
master = #SKILL.with("master") > 0 or nil,
fearsome = ACTIVATION.isFearsome() or nil,
ironJaw = ACTIVATION.jaw(),
lieLow = #SKILL.with("lieLow") > 0 or nil,
refraction = cloak and type(cloak.refraction) == "table" and { moved = cloak.refraction.moved,
still = cloak.refraction.still, name = cloak.name } or nil,
voidSoul = soul and soul.name or nil,
small = small and tonumber(small.smallTarget) and { hit = tonumber(small.smallTarget), name = small.name }
or nil,
bottleReroll = iron and iron.name or nil,
agilityMod = agMod ~= 0 and agMod or nil, agilityReroll = agRr,
auras = ACTIVATION.allAuras(), cacophony = cacophony and cacophony.name or nil,
void = void and tonumber(void.void) or nil,
visions = ACTIVATION.wyrdCan() and type(fighter.wyrd) == "table" and fighter.wyrd.visions or nil,
immune = next(immune) and immune or nil, hanger = ACTIVATION.noGangRule() or nil,
toxinWound = SKILL.with("toxinWound")[1] and SKILL.with("toxinWound")[1].name or nil,
ironStare = stare and { stat = tostring(stare.ironStare), name = stare.name } or nil,
dodger = dodger and dodger.name or nil,
bodyguard = guard and type(guard.bodyguard) == "table" and { range = guard.bodyguard.range,
ranks = guard.bodyguard.ranks, name = guard.name } or nil,
vehicleAssist = mech and tonumber(mech.vehicleAssist) or nil, vehicleAssistWith = mech and mech.name or nil,
owner = ACTIVATION.ownerName(), leash = ACTIVATION.leash(), gives = ACTIVATION.petGives(),
trainer = ACTIVATION.trainer() }
end
function ACTIVATION.aimsAt(a)
if a.targets == "one" or a.targets == "several" then return a.targets end
if a.key == "group_activation" then return "several" end
if a.key == "treat_ally" or a.key == "coup_de_grace" or a.heal or a.restrain then return "one" end
local it = a.type == "wyrd" and a.kind == "skill" and ACTIVATION.item(a.key)
if it and it.target then return "one" end
return nil
end
function isOutOfAction() return fighter.outOfAction == true end
function ACTIVATION.immunity()
local out = {}
for _, it in ipairs(SKILL.with("immune")) do
for _, k in ipairs(type(it.immune) == "table" and it.immune or { it.immune }) do
local key = tostring(k):lower()
out[key] = out[key] or it.name
end
end
return out
end
function checkEngagement()
if not CFG.autoEngage then return 0 end
return runEngagement()
end
function getSkills()
local out = {}
for i, name in ipairs(fighter.skills or {}) do out[i] = name end
return out
end
function setSkills(v)
fighter.skills = SKILL.parse(v)
SKILL.arm(fighter)
refresh()
return getSkills()
end
function addSkill(name)
local list = getSkills()
list[#list + 1] = type(name) == "table" and name.value or name
return setSkills(list)
end
function removeSkill(name)
local key, list = SKILL.key(type(name) == "table" and name.value or name), {}
for _, s in ipairs(getSkills()) do
if SKILL.key(s) ~= key then list[#list + 1] = s end
end
return setSkills(list)
end
function getWargear()
local out = {}
for i, name in ipairs(fighter.wargear or {}) do out[i] = name end
return out
end
function setWargear(v)
fighter.wargear = SKILL.parse(v)
SKILL.arm(fighter)
refresh()
return getWargear()
end
function addWargear(name)
local list = getWargear()
list[#list + 1] = type(name) == "table" and name.value or name
return setWargear(list)
end
function removeWargear(name)
local key, list = SKILL.key(type(name) == "table" and name.value or name), {}
for _, s in ipairs(getWargear()) do
if SKILL.key(s) ~= key then list[#list + 1] = s end
end
return setWargear(list)
end
function clearConditions()
local n = 0
for _, c in ipairs(CONDITIONS) do
local keeps = c.key == "maintaining_power" and type(fighter.wyrd) == "table" and fighter.wyrd.power
if conditionCount(c.key) > 0 and not keeps then
n = n + 1
setCondition(c.key, 0)
end
end
return n
end
function ui.drawCondToggle(key)
for i, c in ipairs(PANELS.cond.list) do
if c.key == key then return ui.drawToggle("cond", i) end
end
end
function setCondition(key, n)
key, n = keyValue(key, n)
local i = indexOf(CONDITIONS, key)
if not i then return nil end
if n == true then n = 1 elseif n == false or n == nil then n = 0 end
n = math.max(0, math.floor(tonumber(n) or 0))
if not CONDITIONS[i].stacks then n = math.min(n, 1) end
local proof = n > 0 and ACTIVATION.immunity()[tostring(key):lower()]
if proof then
chat(string.format("%s has a %s -- never %s", fighter.name, proof, CONDITIONS[i].label), rgbOf(COL.valueMod))
ui.drawCondToggle(key)
return conditionCount(key)
end
local before = conditionCount(key)
fighter.conditions[key] = n > 0 and n or nil
ui.drawCondToggle(key)
ui.drawConditionBar()
ui.drawStats()
if key == "maintaining_power" and n == 0 and before > 0 and type(fighter.wyrd) == "table" and fighter.wyrd.power then
ACTIVATION.wyrdExpire(" -- Maintaining Power taken off")
ACTIVATION.wyrdDraw()
end
if n ~= before then onConditionChanged(key, n, before) end
if n ~= before then
__nqs_mundane_bus.send({
kind = "state_change", action = "condition",
fighter = fighter and fighter.name or nil,
field = "condition",
key = tostring(key),
label = CONDITIONS[i] and CONDITIONS[i].label or nil,
from = before,
to = n,
stacks = (CONDITIONS[i] and CONDITIONS[i].stacks) and true or false,
})
end
return n
end
function setWeapon(index, weapon)
index, weapon = keyValue(index, weapon)
index = tonumber(index)
if not index or not LAY.weaponSpots[index] then return false end
fighter.weapons[index] = weapon
TRAIT_RULES.roles()
refresh()
return true
end
function setProfileState(t)
if type(t) ~= "table" then return nil end
local i, pi = tonumber(t.weapon), tonumber(t.profile)
local w = i and weaponAt(i)
local p = w and w.profiles and pi and w.profiles[pi]
if not p then return nil end
if t.mode ~= nil and indexOf(PROFILE_MODES, t.mode) then p.mode = t.mode end
if t.ammo ~= nil then
local was, volley = TRAIT_RULES.ammoState(w, p), TRAIT_RULES.volley[w]
p.ammo = AMMO_LOOK[t.ammo] and t.ammo ~= "fine" and t.ammo or nil
for _, q in ipairs(w.profiles) do
if q ~= p and p.ammo == "combi" and TRAIT_RULES.combi(q) and not profileDown(q) then
q.ammo = "combi"
elseif q ~= p and p.ammo ~= "combi" and was == "combi" and q.ammo == "combi"
and not (volley and profileDown(p)) then
q.ammo = nil
end
end
if volley and was == "combi" and p.ammo == nil then TRAIT_RULES.volley[w] = nil end
end
if t.attacks ~= nil then
local step = TRAIT_RULES.step(p, t.attacks)
p.attacks = step ~= "charge" and step or nil
end
for k = 1, #w.profiles do ui.drawProfile(i, k) end
TRAIT_RULES.drawGlows()
ui.drawStats()
onProfileChanged(i, pi, p)
return p
end
function setWeaponHit(t)
if type(t) ~= "table" then return nil end
local i = tonumber(t.weapon)
local w = i and weaponAt(i)
if not w then return nil end
w.hit = TRAIT_RULES.hit({ hit = t.value })
if w.hit == 0 then w.hit = nil end
for k = 1, #(w.profiles or {}) do ui.drawProfile(i, k) end
return TRAIT_RULES.hit(w)
end
function setWeaponWound(t)
if type(t) ~= "table" then return nil end
local i = tonumber(t.weapon)
local w = i and weaponAt(i)
if not w then return nil end
w.wound = TRAIT_RULES.wound({ wound = t.value })
if w.wound == 0 then w.wound = nil end
for k = 1, #(w.profiles or {}) do ui.drawProfile(i, k) end
return TRAIT_RULES.wound(w)
end
function setProfileStat(t)
if type(t) ~= "table" then return nil end
local i, pi = tonumber(t.weapon), tonumber(t.profile)
local w = i and weaponAt(i)
local p = w and w.profiles and pi and w.profiles[pi]
if not (p and TRAIT_RULES.adjustable(p, t.key)) then return nil end
local R, key = TRAIT_RULES, t.key
local want, now = math.floor(tonumber(t.value) or 0), R.adjSteps(p, key)
while want ~= now do
local nxt = now + (want > now and 1 or -1)
if R.adjust(key, p[key], nxt) == R.adjust(key, p[key], now) then break end
now = nxt
end
p.adj = p.adj or {}
p.adj[key] = now ~= 0 and now or nil
if next(p.adj) == nil then p.adj = nil end
for k = 1, #w.profiles do ui.drawProfile(i, k) end
onProfileChanged(i, pi, p)
return now
end
function setReliable(t)
if type(t) ~= "table" then return nil end
local i, pi = tonumber(t.weapon), tonumber(t.profile)
local w = i and weaponAt(i)
local p = w and w.profiles and pi and w.profiles[pi]
if not (p and TRAIT_RULES.reliable(p)) then return nil end
p.reliableUsed = t.value == false or nil
ui.drawProfile(i, pi)
onProfileChanged(i, pi, p)
return not p.reliableUsed
end
function setChem(t)
if type(t) ~= "table" then return nil end
local i = tonumber(t.weapon)
local w = i and weaponAt(i)
if not w then return nil end
local want, c = SKILL.key(tostring(t.chem or "")), nil
for _, x in ipairs(TRAIT_RULES.chems(w)) do
if x.key == want then c = x end
end
if not c then return nil end
local on = t.value
if on == nil then on = not c.on end
on = on == true
w.chems = type(w.chems) == "table" and w.chems or {}
w.chems[c.key] = on or nil
if next(w.chems) == nil then w.chems = nil end
for k = 1, #(w.profiles or {}) do ui.drawProfile(i, k) end
chat(string.format("%s's %s: %s %s (set by hand)", fighter.name, TRAIT_RULES.name(w), c.name,
on and "switched on" or "switched off"), rgbOf(on and COL.valueUp or COL.valueMod))
onProfileChanged(i, 1, w.profiles and w.profiles[1])
return on
end
function ACTIVATION.readyReliables()
local n = 0
for i = 1, weaponCount() do
local w = weaponAt(i)
for pi, p in ipairs((w and w.profiles) or {}) do
if p.reliableUsed then
n, p.reliableUsed = n + 1, nil
ui.drawProfile(i, pi)
end
end
end
return n
end
function resetReliable()
local n = ACTIVATION.readyReliables()
setUsedOnce(nil, false)
fighter.chemSlug = nil
for i = 1, weaponCount() do
local w = weaponAt(i)
for pi, p in ipairs((w and w.profiles) or {}) do
if TRAIT_RULES.lanceBomb(p) and p.ammo == "spent" then setProfileState({ weapon = i, profile = pi, ammo = "fine" }) end
end
end
if fighter.burnt then
fighter.burnt = nil
SKILL.drawBurnt()
ui.drawStats()
end
if fighter.wyrd then
ACTIVATION.unhex(fighter.wyrd)
fighter.wyrd = nil
ACTIVATION.wyrdDraw()
end
if fighter.hexes then
fighter.hexes = nil
ui.drawStats()
end
return n
end
function resetFighter()
local src = ACTIVATION.imported
if type(src) ~= "table" then return false end
if fighter.wyrd then ACTIVATION.unhex(fighter.wyrd) end
ACTIVATION.gearUnhex()
local data = RULES.copy(src)
data.base, data.height, data.lift = fighter.base, fighter.height, fighter.lift
setFighter(data)
ACTIVATION.powerMark()
if CFG.autoEngage then checkEngagement() end
return true
end
function setUsedOnce(key, used)
key, used = keyValue(key, used)
used = used == true
local boosted = fighter.boosted
if key == nil then
fighter.usedOnce = nil
if not used then fighter.boosted, fighter.stimms = nil, nil end
else
fighter.usedOnce = fighter.usedOnce or {}
fighter.usedOnce[tostring(key)] = used or nil
if not used and boosted then boosted[tostring(key)] = nil end
if not used and fighter.stimms then
fighter.stimms[tostring(key)] = nil
if next(fighter.stimms) == nil then fighter.stimms = nil end
end
end
TRAIT_RULES.drawWeapons()
if boosted and not used then ui.drawStats() end
SKILL.drawBurnt()
ui.drawStats()
ui.drawActions()
return used
end
function setBurnt(key, burnt)
key, burnt = keyValue(key, burnt)
local it, k = nil, SKILL.key(tostring(key or ""))
for _, o in ipairs(SKILL.owned()) do
if o.burns and o.key == k then it = o end
end
if not it then return nil end
local was = (fighter.burnt or {})[it.key] == true
if burnt == nil then burnt = not was end
burnt = burnt == true
if burnt ~= was then
fighter.burnt = fighter.burnt or {}
fighter.burnt[it.key] = burnt or nil
if next(fighter.burnt) == nil then fighter.burnt = nil end
SKILL.drawBurnt()
ui.drawStats()
local words = it.bioBooster and { "is used up", "is ready again" } or { "is burnt out", "works again" }
chat(string.format("%s's %s %s (set by hand)", fighter.name, it.name, words[burnt and 1 or 2]),
rgbOf(burnt and COL.valueMod or COL.valueUp))
end
return burnt
end
function attackWith(t, player)
if type(t) ~= "table" then return nil end
player = __nqs_mundane_bus.scripted(t) or player
local i, pi = tonumber(t.weapon), tonumber(t.profile)
local w = i and weaponAt(i)
local p = w and w.profiles and pi and w.profiles[pi]
if not p or profileDown(p) or not TRAIT_RULES.usable(p, w) then return nil end
local melee = isMelee(p)
local hit, _, support = TRAIT_RULES.shownHit(w, p)
local attack = {
weapon = i, profile = pi, name = TRAIT_RULES.name(w), stats = p, melee = melee,
mode = melee and PROFILE_MODES[1].key or PROFILE_MODES[profileMode(p)].key,
attacks = melee and meleeAttacks(p) or nil,
combi = TRAIT_RULES.ammoState(w, p) == "combi" or nil,
additional = TRAIT_RULES.ammoState(w, p) == "extra" and TRAIT_RULES.extraShots(p) or nil,
backstab = (TRAIT_RULES.stabbing[w] and TRAIT_RULES.backstab(p)) or nil,
hit = hit,
support = support == 1 and "assist" or support == -1 and "interference" or nil,
marksman = (TRAIT_RULES.longShot[p] and TRAIT_RULES.marksman(p)) and true or nil,
aimed = (TRAIT_RULES.aiming[w] and TRAIT_RULES.canAim(p)) or nil,
stat = TRAIT_RULES.hitStat(p),
reroll = TRAIT_RULES.reroll[w],
woundReroll = TRAIT_RULES.woundReroll[w],
wound = TRAIT_RULES.wound(w),
}
if melee and TRAIT_RULES.perfect(w) and not TRAIT_RULES.aa(p) then
attack.perfect, attack.attacks = TRAIT_RULES.perfectWS(), 1
elseif melee and TRAIT_RULES.knockout(w) and not TRAIT_RULES.aa(p) then
attack.knockout, attack.attacks = TRAIT_RULES.knockoutNeed(), 1
end
attack.independent = TRAIT_RULES.independent(p)
if attack.independent then attack.hit, attack.marksman, attack.aimed = 0, nil, nil end
attack.action, attack.cost, attack.free = TRAIT_RULES.attackAction(w, p)
onWeaponAttack(player, attack)
return attack
end
function setStat(key, value)
key, value = keyValue(key, value)
local was = fighter.stats[key]
fighter.stats[key] = value
fighter.statEdits[key] = nil
pendingStats[key] = nil
refresh()
__nqs_mundane_bus.statChanged("statline", key, was, value)
return true
end
local function steppedStat(key, dir)
local base = statBase(key)
if not base then return nil end
local lo, hi = STAT.range(key)
local n = STAT.clamp(key, base) + dir
if n > hi then n = lo elseif n < lo then n = hi end
return n
end
function nudgeStat(key, dir, by)
local n = steppedStat(key, dir)
if not n then return nil end
pendingStats[key] = n ~= statKept(key) and { n = n, by = by } or nil
ui.drawStats()
return n
end
function keepStat(key)
local was = statKept(key)
local n = statBase(key)
pendingStats[key] = nil
if n then
n = STAT.clamp(key, n)
fighter.statEdits[key] = n ~= statOriginal(key) and n or nil
end
ui.drawStats()
__nqs_mundane_bus.statChanged("stat", key, was, statKept(key))
return n
end
function stepStat(key)
local n = steppedStat(key, 1)
if not n then return nil end
local was = statKept(key)
pendingStats[key] = nil
fighter.statEdits[key] = n ~= statOriginal(key) and n or nil
ui.drawStats()
__nqs_mundane_bus.statChanged("stat", key, was, statKept(key))
return n
end
end
local colorOf, announce, throwDice
do
function colorOf(player)
if type(player) == "string" then return player ~= "" and player or nil end
if player == nil then return nil end
local ok, c = pcall(function() return player.color end)
return ok and type(c) == "string" and c ~= "" and c or nil
end
function announce(msg, color)
chat(msg, color and stringColorToRGB and stringColorToRGB(color) or nil)
end
local function blocksDice(o)
if o == nil or o == self then return false end
if o.type == "Surface" or o.tag == "Surface" then return false end
local ok, locked = pcall(function() return o.getLock() end)
return not (ok and locked)
end
local function diceSpot(color)
if not (Physics and Physics.cast) then return nil end
local ok, b = pcall(function() return self.getBounds() end)
if not ok or not b then return nil end
local c, sz = b.center, b.size
local floor = c.y - sz.y / 2
local r = math.max(sz.x, sz.z) / 2 + CFG.diceGap + CFG.diceArea / 2
local start = 0
local p = color and ui.playerOf(color)
local okH, hand = pcall(function() return p.getHandTransform() end)
if okH and hand and hand.position then
start = math.deg((math.atan2 or math.atan)(hand.position.z - c.z, hand.position.x - c.x))
end
local h = 3
for k = 0, 11 do
local step = math.floor((k + 1) / 2) * (k % 2 == 1 and 1 or -1)
local a = math.rad(start + step * 30)
local x, z = c.x + r * math.cos(a), c.z + r * math.sin(a)
local hits = Physics.cast({ origin = { x, floor + 0.2 + h / 2, z }, direction = { 0, 1, 0 },
type = 3, size = { CFG.diceArea, h, CFG.diceArea }, max_distance = 0 }) or {}
local clear = true
for _, hit in ipairs(hits) do
if blocksDice(hit.hit_object) then clear = false break end
end
if clear then return { x = x, z = z }, floor end
end
return nil
end
function ACTIVATION.tumble(o, spin, push)
local function turn() return (math.random() * 0.5 + 0.5) * (spin or 12) * (math.random() < 0.5 and -1 or 1) end
local av = { turn(), turn(), turn() }
local a, v = math.random() * 2 * math.pi, (math.random() * 0.5 + 0.5) * (push or 0)
local function go()
pcall(function()
if o.isDestroyed and o.isDestroyed() then return end
o.setAngularVelocity(av)
if v > 0 then
local ok, now = pcall(function() return o.getVelocity() end)
local fall = ok and type(now) == "table" and tonumber(now.y or now[2]) or 0
o.setVelocity({ v * math.cos(a), fall, v * math.sin(a) })
end
end)
end
go()
if Wait and Wait.frames then Wait.frames(go, 2) end
return go
end
ACTIVATION.FALL, ACTIVATION.KICK = 0.3, 10
function ACTIVATION.fallen(d)
local o = d.obj
if o == nil or (o.isDestroyed and o.isDestroyed()) then return true end
if o.spawning or not d.kick then return false end
if not d.fell then
local ok, p = pcall(function() return o.getPosition() end)
local x, y, z = ok and p and tonumber(p.x or p[1]), ok and p and tonumber(p.y or p[2]),
ok and p and tonumber(p.z or p[3])
local f = d.from
if not (x and y and z and f) then
d.fell = true
elseif (x - f.x) ^ 2 + (y - f.y) ^ 2 + (z - f.z) ^ 2 >= ACTIVATION.FALL ^ 2 then
d.fell = true
d.kick()
return false
else
d.waited = (d.waited or 0) + 1
if d.waited % ACTIVATION.KICK == 0 then d.kick() end
return false
end
end
return o.resting == true
end
function ACTIVATION.digitalFaces(n)
local faces = {}
for i = 1, n do faces[i] = math.random(1, 6) end
return faces
end
ACTIVATION.throws = { n = 0 }
function ACTIVATION.viaController(n, color, done, kind, label)
local objs = ACTIVATION.controllers()
local okG, guid = pcall(function() return self.getGUID() end)
if not (okG and guid) then return false end
local T = ACTIVATION.throws
local kinds = type(kind) == "table" and kind or nil
for _, obj in ipairs(objs) do
T.n = T.n + 1
local token = T.n
T[token] = done
local okC, took = ACTIVATION.ask(obj, "throwDice", { n = n, kind = kinds and kinds[1] or kind or "d6",
kinds = kinds, color = color, label = label, from = guid, token = token })
if okC and took == true then
Wait.time(function()
local fn = T[token]
if fn then T[token] = nil; fn(ACTIVATION.digitalFaces(n), true) end
end, CFG.diceWait)
return true
end
T[token] = nil
end
return false
end
function onDiceThrown(t)
local T = ACTIVATION.throws
local fn = type(t) == "table" and T[t.token]
if not fn then return false end
T[t.token] = nil
local faces = {}
for i, f in ipairs(t.faces or {}) do faces[i] = clamp(math.floor(tonumber(f) or 1), 1, 6) end
fn(faces, t.digital == true)
return true
end
function throwDice(n, color, done, kind, label)
if ACTIVATION.viaController(n, color, done, kind, label) then return end
local function digital() done(ACTIVATION.digitalFaces(n), true) end
local spot, floor = diceSpot(color)
if not (spot and spawnObject and Wait and Wait.condition) then return digital() end
local dice = {}
for i = 1, n do
local dx = (i - (n + 1) / 2) * 1.2
local d = { from = { x = spot.x + dx, y = floor + 1.5, z = spot.z } }
dice[i] = d
d.obj = spawnObject({
type = "Die_6", position = { d.from.x, d.from.y, d.from.z },
rotation = { math.random(0, 359), math.random(0, 359), math.random(0, 359) },
callback_function = function(o)
if color and stringColorToRGB then o.setColorTint(stringColorToRGB(color)) end
o.addTag("gang-roster-roll")
d.kick = ACTIVATION.tumble(o, CFG.diceSpin, CFG.dicePush)
end,
})
end
local function settled()
local all = true
for _, d in ipairs(dice) do
local ok, down = pcall(ACTIVATION.fallen, d)
if not (ok and down) then all = false end
end
return all
end
local function clear()
Wait.time(function()
for _, d in ipairs(dice) do
local o = d.obj
if o and not (o.isDestroyed and o.isDestroyed()) then o.destruct() end
end
end, CFG.diceKeep)
end
Wait.condition(function()
local faces = {}
for i, d in ipairs(dice) do
local ok, v = pcall(function() return d.obj.getValue() end)
faces[i] = ok and tonumber(v) or math.random(1, 6)
end
clear()
done(faces, false)
end, settled, 10, function() clear() digital() end)
end
function ACTIVATION.checkInk(test)
if test.target == nil then return nil end
return test.passed and COL.valueUp or COL.valueMod
end
function ACTIVATION.injuryText(faces, k)
local R, each = ACTIVATION.INJURY, {}
for i, f in ipairs(faces) do each[i] = R[ACTIVATION.INJURY_DICE[f] or "serious"].short end
if #each < 2 then return R[ACTIVATION.INJURY_DICE[faces[1]] or k or "serious"].label end
return table.concat(each, ", ") .. " = " .. R[k].label
end
function ACTIVATION.say(what, each, total, o)
o = o or {}
local body = tostring(total) .. (o.unit or "")
if #each > 1 then body = table.concat(each, " + ") .. " = " .. body end
local msg = string.format("%s - %s: %s%s%s", fighter.name, what, body, o.more or "",
o.digital and " (rolled digitally)" or "")
if o.ink then chat(msg, rgbOf(o.ink)) else announce(msg, o.color) end
end
function rollStat(key, player)
key, player = keyValue(key, player)
return ACTIVATION.rollTest(key, player)
end
function ACTIVATION.rollTest(key, player, o)
o = o or {}
local roll = key == "Inv" and STAT_ROLLS.Sv or STAT_ROLLS[key]
local target = key == "Inv" and STAT.inv() or statNumber(key, key == "Sv" and TRAIT_RULES.saveContext() or nil)
if not target then return nil end
local own, suffix = target, ""
for _, m in ipairs(roll and o.mods or {}) do
target = target + m
suffix = suffix .. string.format(" %s %d", m < 0 and "-" or "+", math.abs(m))
end
local test = {
stat = key, dice = roll and roll.dice or 1, target = roll and target or nil,
under = roll and roll.under or nil,
}
test.text = roll and string.format("%s test: %dD6, %d or %s", key, roll.dice, target,
roll.under and "under" or "over") or string.format("%s roll: 1D6", key)
local label = o.label or "Check"
local title = test.target and string.format("%s: %s (%d%s)%s", label, STAT.NAMES[key] or key, own,
test.under and "" or "+", suffix)
or key .. " Roll"
local color = colorOf(player)
local rr = nil
for _, it in ipairs(test.target and not o.noReroll and SKILL.with("testReroll") or {}) do
for _, k in ipairs(type(it.testReroll) == "table" and it.testReroll or {}) do
if k == key then rr = rr or it end
end
end
if test.target and not o.noReroll and not rr then rr = o.reroll end
local sensor = test.target and roll and ACTIVATION.sensor(key) or nil
if sensor and sensor.dice > test.dice then test.dice, test.sensor = sensor.dice, sensor end
local function read(faces, digital, first)
if test.sensor and #faces > 1 then
local at = 1
for i, f in ipairs(faces) do
if (test.sensor.drop == "highest" and f > faces[at]) or (test.sensor.drop ~= "highest" and f < faces[at]) then
at = i
end
end
local kept = {}
for i, f in ipairs(faces) do if i ~= at then kept[#kept + 1] = f end end
test.dropped, faces = faces[at], kept
end
local total = 0
for _, f in ipairs(faces) do total = total + f end
test.faces, test.total, test.digital = faces, total, digital
if test.target then test.passed = statTestPasses(test, total) end
if o.natural and test.target and #faces == 2 then
test.natural = total == 2 and 2 or total == 12 and 12 or nil
if test.natural then test.passed = test.natural == 2 end
end
if not test.passed and rr and not first and not test.natural then
if rr.spend then rr.spend() end
local again = string.format("%s: %s (%d%s)", label, key, test.target, test.under and "" or "+")
ACTIVATION.say(again, faces, total, { ink = COL.valueMod, color = color, digital = digital,
more = string.format(" -- failed, re-rolled (%s)", rr.name) })
local held = { title = title, kind = "d6", faces = faces, hl = COL.valueMod }
ACTIVATION.showDice(held)
return ACTIVATION.later(held, function()
ACTIVATION.rolling(title)
throwDice(test.dice, color, function(faces2, digital2)
test.rerolled = total
read(faces2, digital or digital2, total)
end, "d6", title)
end)
end
local whys = o.why and ", " .. o.why or ""
if test.sensor then
whys = whys .. string.format(", %s: %dD6, %d dropped", test.sensor.name, test.sensor.dice, test.dropped or 0)
end
if first then whys = whys .. string.format(", %s re-rolled %d", rr.name, first) end
ACTIVATION.say(test.target and string.format("%s: %s (%d%s%s)", label, key, test.target, test.under and "" or "+",
whys)
or key .. " Roll", faces, total,
{ ink = o.ink or ACTIVATION.checkInk(test), color = color, digital = digital })
local hl = key == "Inv" and test.passed and COL.diceInv or ACTIVATION.checkInk(test)
ACTIVATION.showDice{ title = test.natural and "Perils of the Warp!" or title, kind = "d6", faces = faces,
hl = hl, sum = not test.target and ("∑" .. total) or nil }
onStatRoll(player, test)
__nqs_mundane_bus.try(function()
local names = { Cl = "Cool", Ld = "Leadership", Wil = "Willpower", Int = "Intelligence",
S = "Strength", T = "Toughness", I = "Initiative", Sv = "Save",
Inv = "Invulnerable save", M = "Movement", A = "Attacks" }
local out = { total = test.total }
if test.target ~= nil then out.passed, out.natural = test.passed and true or false, test.natural end
test.busLabel = (names[key] or key) .. (test.target == nil and " roll" or " check")
__nqs_mundane_bus.test(test.busLabel, faces, "D6", {
direction = test.target and (test.under and "lte" or "gte") or nil,
stat = key, target = test.target, modifiers = roll and o.mods and #o.mods > 0 and o.mods or nil,
outcome = out, why = o.why, by = color or player,
})
end)
if o.done then
local shown = ACTIVATION.roll
__nqs_mundane_bus.within("cause", { roll = test.busLabel }, function() o.done(test, shown) end)
end
end
ACTIVATION.rolling(title)
throwDice(test.dice, color, function(faces, digital) read(faces, digital) end, "d6", title)
return test
end
function ACTIVATION.rollName(kind, n)
if kind == "firepower" or kind == "injury" then
local name = kind == "firepower" and "Firepower Dice" or "Injury Dice"
return n > 1 and string.format("%d %s", n, name) or name
end
return n > 1 and string.format("Roll %dD6", n) or "Roll D6"
end
function ACTIVATION.stack(kind, player)
local s = ACTIVATION.stacking
if s and s.kind ~= kind then
ACTIVATION.stacking = nil
ACTIVATION.throwStack(s)
s = nil
end
if s then
s.n, s.player = math.min(ACTIVATION.MAX_DICE, s.n + 1), player
else
s = { kind = kind, n = 1, player = player, token = 0 }
ACTIVATION.stacking = s
end
s.token = s.token + 1
local t = s.token
ACTIVATION.rolling(ACTIVATION.rollName(kind, s.n))
Wait.time(function()
if ACTIVATION.stacking == s and s.token == t then
ACTIVATION.stacking = nil
ACTIVATION.throwStack(s)
end
end, CFG.diceJoin)
end
function ACTIVATION.throwStack(s)
if s.kind == "firepower" then rollFirepower(s.n, s.player)
elseif s.kind == "injury" then rollInjuries(s.n, s.player)
else rollDice(s.n, s.player) end
end
function ACTIVATION.count(n, player)
if type(n) == "table" then
if n.color and player == nil then return 1, n end
n = n.value or n.n
end
return math.max(1, math.min(ACTIVATION.MAX_DICE, math.floor(tonumber(n) or 1))), player
end
function rollDice(n, player)
n, player = ACTIVATION.count(n, player)
local color = colorOf(player)
local title = ACTIVATION.rollName("d6", n)
ACTIVATION.rolling(title)
throwDice(n, color, function(faces, digital)
local total = 0
for _, f in ipairs(faces) do total = total + f end
ACTIVATION.say(string.format("Roll %dD6", n), faces, total, { color = color, digital = digital })
ACTIVATION.showDice{ title = title, kind = "d6", faces = faces, sum = "∑" .. total }
__nqs_mundane_bus.send({
kind = "roll", action = "d6 roll",
fighter = fighter and fighter.name or nil,
dice = __nqs_mundane_bus.diceArray(faces, "D6"),
outcome = { total = total },
by = color or player,
})
end, "d6", title)
return true
end
function rollFirepower(n, player)
n, player = ACTIVATION.count(n, player)
local color = colorOf(player)
local title = ACTIVATION.rollName("firepower", n)
ACTIVATION.rolling(title)
throwDice(n, color, function(faces, digital)
local hits, ammo, each, checks = 0, false, {}, 0
for i, f in ipairs(faces) do
local fp = ACTIVATION.FIREPOWER[f] or ACTIVATION.FIREPOWER[1]
hits, ammo = hits + fp.hits, ammo or fp.ammo == true
if fp.ammo then checks = checks + 1 end
each[i] = tostring(fp.hits)
end
ACTIVATION.say(string.format("Roll %dx Firepower", n), each, hits,
{ unit = hits == 1 and " Hit" or " Hits", color = color, digital = digital,
more = checks > 0 and string.format(", %d Ammo check%s", checks, checks == 1 and "" or "s") or nil })
ACTIVATION.showDice{ title = title, kind = "firepower", faces = faces, sumInk = hits > 0 and COL.valueUp or COL.valueMod,
sum = "∑" .. hits, ammoState = ACTIVATION.ammoState(checks) }
onFirepowerRolled(player, { face = faces[1], faces = faces, hits = hits, ammo = ammo })
__nqs_mundane_bus.send({
kind = "roll", action = "firepower",
fighter = fighter and fighter.name or nil,
dice = __nqs_mundane_bus.diceArray(faces, "FIREPOWER"),
outcome = { hits = hits, ammo_checks = checks, ammo_fired = ammo and true or false },
by = color or player,
})
end, "firepower", title)
return true
end
function rollInjuries(n, player)
n, player = ACTIVATION.count(n, player)
local color = colorOf(player)
local title = ACTIVATION.rollName("injury", n)
ACTIVATION.rolling(title)
throwDice(n, color, function(faces, digital)
local R, results, count = ACTIVATION.INJURY, {}, {}
for i, f in ipairs(faces) do
local k = ACTIVATION.INJURY_DICE[f] or "serious"
results[i], count[k] = k, (count[k] or 0) + 1
end
local worst, best = nil, nil
for _, k in ipairs({ "out", "serious", "injured" }) do worst = worst or (count[k] and k) end
for _, k in ipairs({ "injured", "serious", "out" }) do best = best or (count[k] and k) end
ACTIVATION.say("Roll Injuries", {}, ACTIVATION.injuryText(faces, best),
{ color = color, digital = digital })
ACTIVATION.showDice{ title = title, kind = "injury", faces = faces, result = worst, best = best }
if count.out == #faces and not fighter.outOfAction then
setOutOfAction{ value = true, why = "every Injury dice Out of Action" }
end
onInjuriesRolled(player, results, faces)
do
__nqs_mundane_bus.send({
kind = "roll", action = "injury roll",
fighter = fighter and fighter.name or nil,
dice = __nqs_mundane_bus.diceArray(faces, "INJURY"),
outcome = {
out = count.out or 0,
serious = count.serious or 0,
injured = count.injured or 0,
worst = worst,
best = best,
out_of_action = (count.out == #faces) and true or false,
},
by = color or player,
})
end
end, "injury", title)
return true
end
end
function ACTIVATION.sayAttack(verb, what, body, ink, digital, why)
chat(string.format("%s - %s - %s: %s%s%s", fighter.name, verb, what, body,
digital and " (rolled digitally)" or "",
type(why) == "table" and #why > 0 and " || (" .. table.concat(why, ", ") .. ")" or ""), rgbOf(ink))
end
ACTIVATION.seqs, ACTIVATION.seqCount, ACTIVATION.SEQ_INK = {}, 0, { 1, 1, 1 }
function ACTIVATION.attackHeader(verb, aims, player)
local named = {}
for _, a in ipairs(aims or {}) do
if a and a.name then
local gang = trimText(a.gang or "")
named[#named + 1] = { name = gang ~= "" and string.format("%s [%s]", a.name, gang) or a.name }
end
end
local text = string.format("%s - %s%s", fighter.name, verb, #named > 0 and " vs " .. ACTIVATION.nameList(named) or "")
local c = colorOf(player)
ACTIVATION.seqCount = ACTIVATION.seqCount + 1
if #named == 0 or (CFG.seqRule or "") == "" then
announce(text, c)
ACTIVATION.seqs[ACTIVATION.seqCount] = { pending = 1, at = os.time(), told = {}, quiet = true }
return ACTIVATION.seqCount
end
ACTIVATION.line(string.format("%s %s%s %s", CFG.seqRule, ui.gangPrefix(), text, CFG.seqRule), ACTIVATION.SEQ_INK)
ACTIVATION.seqs[ACTIVATION.seqCount] = { pending = 1, at = os.time(), told = {} }
return ACTIVATION.seqCount
end
function ACTIVATION.line(msg, rgb)
if printToAll then pcall(printToAll, msg, rgb or { 0.9, 0.9, 0.9 }) else print(msg) end
end
ACTIVATION.targeted = {}
function ACTIVATION.seqRole()
local now, stale = os.time(), tonumber(CFG.seqStale) or 120
local s = ACTIVATION.seqs[ACTIVATION.seqCount]
if s and not s.quiet and now - (s.at or now) <= stale then return "A" end
for k, at in pairs(ACTIVATION.targeted) do
if now - at <= stale then return "T" else ACTIVATION.targeted[k] = nil end
end
return nil
end
function ACTIVATION.seqJoin(t)
if type(t) == "table" and t.seq and t.from then
ACTIVATION.targeted[tostring(t.from) .. ":" .. tostring(t.seq)] = os.time()
__nqs_mundane_bus.card.attack = __nqs_mundane_bus.attackId(t.seq, t.from)
__nqs_mundane_bus.card.attackAt = os.time()
end
end
function ACTIVATION.onClose(token, fn)
local s = token and ACTIVATION.seqs[token]
if not s then return fn() end
s.finally = s.finally or {}
s.finally[#s.finally + 1] = fn
end
function ACTIVATION.seqTell(token, obj)
local s = token and ACTIVATION.seqs[token]
if not (s and obj) then return end
local ok, guid = pcall(function() return obj.getGUID() end)
if ok and guid then s.told[guid] = obj end
end
function ACTIVATION.seqWait(token, obj)
local s = token and ACTIVATION.seqs[token]
ACTIVATION.seqTell(token, obj)
if not (s and obj and ACTIVATION.has(obj, "attackOver")) then return false end
s.pending = s.pending + 1
return true
end
function ACTIVATION.seqDone(token)
local s = token and ACTIVATION.seqs[token]
if not s then return end
s.pending = s.pending - 1
if s.pending > 0 then
if s.next and s.pending == 1 then
local go = s.next
s.next = nil
go()
end
return
end
if s.finally and #s.finally > 0 then
s.pending = 1
return table.remove(s.finally, 1)()
end
ACTIVATION.seqs[token] = nil
if not s.quiet then ACTIVATION.line(CFG.seqRule, ACTIVATION.SEQ_INK) end
local ok, me = pcall(function() return self.getGUID() end)
for _, obj in pairs(s.told) do
ACTIVATION.ask(obj, "seqClosed", { from = ok and me or nil, seq = token })
end
local back = ACTIVATION.back
if back and back.state == "striking" and back.token == token then
ACTIVATION.later(ACTIVATION.roll, function()
if ACTIVATION.back == back then ACTIVATION.backDone() end
end)
end
end
function ACTIVATION.seqEnd(t)
local src = type(t) == "table" and (t.chemFrom or t) or nil
if src and type(src.chems) == "table" and not src.chemsDone then
src.chemsDone = true
if ACTIVATION.chemAfter(src, function() ACTIVATION.seqEnd(t) end) then return end
end
if type(t) == "table" and t.after and not t.afterDone then
t.afterDone = true
ACTIVATION.later(ACTIVATION.roll, t.after)
end
if type(t) ~= "table" or not (t.seq and t.from) or t.seqEnded then return end
t.seqEnded = true
if __nqs_mundane_bus.card.attack == __nqs_mundane_bus.attackId(t.seq, t.from) then
__nqs_mundane_bus.card.attack = nil
end
local ok, obj = pcall(function() return getObjectFromGUID(t.from) end)
if ok and obj then ACTIVATION.ask(obj, "attackOver", { token = t.seq }) end
end
function ACTIVATION.attackVerb(a)
if a.melee and fighter.activation ~= "active" then return "FIGHTING BACK" end
local e = ACTIONS[indexOf(ACTIONS, a.action) or 0]
return (e and e.label or "Attack"):upper()
.. (a.free == "gunfighter" and " (Gunfighter)" or a.free == "assault" and " (Assault)"
or a.free == "dance" and " (Let's Dance)" or a.free == "independent" and " (Independent)" or "")
end
function ACTIVATION.spendAttack(a)
if a.action == "fight" and fighter.activation == "active" and fighter.freeStrike then
fighter.freeStrike, fighter.usedActions.fight = nil, true
ui.drawActions()
return 0
end
if a.action ~= "fight" and a.cost == nil and fighter.activation == "active"
and (tonumber(fighter.shotsPaid) or 0) > 0 then
fighter.shotsPaid = fighter.shotsPaid > 1 and fighter.shotsPaid - 1 or nil
return 0
end
local cost = ACTIVATION.attackCost(a.weapon, a.profile)
if cost <= 0 then return 0 end
fighter.actionsLeft = math.max(0, fighter.actionsLeft - cost)
fighter.usedActions[a.action] = true
ui.drawReady()
ui.drawActions()
onActionsChanged(fighter.actionsLeft)
return cost
end
function rollAttack(t, player)
player = __nqs_mundane_bus.scripted(t) or player
if ACTIVATION.noTarget(t, player) then return nil end
if ACTIVATION.tooMany(t, player) then return nil end
if ACTIVATION.lyingLow(t, player) then return nil end
return ACTIVATION.beforeShot(t, player)
end
function ACTIVATION.beforeShot(t, player)
if ACTIVATION.stareCheck(t, player) then return nil end
if ACTIVATION.dodgerAsk(t, player) then return nil end
if ACTIVATION.shotAsk(t, player) then return nil end
if ACTIVATION.cloaked(t, player) then return nil end
return ACTIVATION.strike(t, player)
end
function ACTIVATION.shotOf(t)
local i, pi = type(t) == "table" and tonumber(t.weapon), type(t) == "table" and tonumber(t.profile)
local w = i and weaponAt(i)
local p = w and w.profiles and pi and w.profiles[pi]
if not p or isMelee(p) or TRAIT_RULES.template(p) or profileDown(p) or not TRAIT_RULES.usable(p, w) then
return nil
end
if TRAIT_RULES.hitStat(p) == "WS" or TRAIT_RULES.held(w, p) then return nil end
return w, p
end
function ACTIVATION.withFlag(t, k, v)
local go = {}
for key, val in pairs(t) do go[key] = val end
go[k] = v
return go
end
function ACTIVATION.stareCheck(t, player)
if type(t) ~= "table" or t.stared or not ACTIVATION.shotOf(t) then return false end
local aim = ACTIVATION.target(player, true)
local st = aim and aim.foe and type(aim.ironStare) == "table" and aim.ironStare
if not st then return false end
local name = tostring(st.name or "Iron Stare")
if ACTIVATION.roll and not ACTIVATION.roll.rolling then ACTIVATION.hideDice() end
local test = ACTIVATION.rollTest(tostring(st.stat or "Cl"), player, { why = string.format("%s's %s", aim.name, name),
done = function(res, roll)
if res.passed then
chat(string.format("%s meets %s's %s", fighter.name, aim.name, name), rgbOf(COL.valueUp))
return ACTIVATION.later(roll, function() ACTIVATION.beforeShot(ACTIVATION.withFlag(t, "stared", true), player) end)
end
ACTIVATION.wasted(t, player, string.format("%s falters under %s's %s -- the attack is wasted", fighter.name,
aim.name, name))
end })
if not test then return false end
return true
end
function ACTIVATION.wasted(t, player, why)
local attack = attackWith(t, player)
if not attack then return nil end
ACTIVATION.spendAttack(attack)
TRAIT_RULES.shotFired(weaponAt(attack.weapon), attack.stats, attack)
TRAIT_RULES.drawWeapons()
chat(why, rgbOf(COL.valueMod))
return attack
end
function ACTIVATION.dodgerAsk(t, player)
if type(t) ~= "table" or t.dodged or not ACTIVATION.shotOf(t) then return false end
local aim = ACTIVATION.target(player, true)
if not (aim and aim.foe and aim.dodger) then return false end
local w = weaponAt(tonumber(t.weapon))
ACTIVATION.askOther(aim.obj, { kind = "dodger", by = fighter.name, weapon = TRAIT_RULES.name(w) },
function(yes)
local go = ACTIVATION.withFlag(t, "dodged", true)
go.dodger = yes and tostring(aim.dodger) or nil
ACTIVATION.beforeShot(go, player)
end)
return true
end
function ACTIVATION.shotAsk(t, player)
if type(t) ~= "table" or t.shotAsked then return false end
local w, p = ACTIVATION.shotOf(t)
if not p then return false end
local rapid = PROFILE_MODES[profileMode(p)].key == "rapid_fire" and TRAIT_RULES.rapidFire(p)
local it, title, field = nil, nil, nil
if rapid then
it, title, field = SKILL.ready("bulletLord"), CFG.lordAsk, "lord"
elseif not (hasRapidFire(p) or TRAIT_RULES.blast(p) or TRAIT_RULES.template(p)) then
it, title, field = SKILL.ready("oneShot"), CFG.oneShotAsk, "oneShot"
end
if not it then return false end
if ACTIVATION.roll and not ACTIVATION.roll.rolling then ACTIVATION.hideDice() end
ACTIVATION.openCheck({ test = "question", yes = true, title = title, item = it.name, ink = rgbOf(COL.valueUp),
done = function(yes, _, who)
local go = ACTIVATION.withFlag(t, "shotAsked", true)
if yes then
go[field] = it.key
SKILL.useUp(it)
end
ACTIVATION.beforeShot(go, who or player)
end })
return true
end
ACTIVATION.asking, ACTIVATION.askCount = {}, 0
function ACTIVATION.askOther(obj, req, answer)
ACTIVATION.askCount = ACTIVATION.askCount + 1
local id = ACTIVATION.askCount
local okG, me = pcall(function() return self.getGUID() end)
req.id, req.from = id, okG and me or nil
ACTIVATION.asking[id] = answer
local ok, res = ACTIVATION.ask(obj, "askFighter", req)
if not (ok and res) and ACTIVATION.asking[id] then
ACTIVATION.asking[id] = nil
answer(false, {})
end
end
function fighterAnswer(t)
local id = type(t) == "table" and tonumber(t.id)
local f = id and ACTIVATION.asking[id]
if not f then return false end
ACTIVATION.asking[id] = nil
f(t.yes == true, t)
return true
end
ACTIVATION.ASKED = {
dodger = {
title = function() return CFG.dodgerAsk end,
can = function() return SKILL.ready("bulletDodger") end,
yes = function(t, it)
SKILL.useUp(it)
fighter.dodgeLimit = "waiting"
chat(string.format("%s dodges %s's %s -- %s: the hit re-rolled; next activation Move, Dash, Crawl or Retreat only",
fighter.name, tostring(t.by or "?"), tostring(t.weapon or "shot"), it.name), rgbOf(COL.valueUp))
end },
guard = {
title = function() return CFG.guardAsk end,
can = function() return SKILL.with("bodyguard")[1] end,
yes = function(t, it)
chat(string.format("%s takes %s's hit for %s -- %s", fighter.name, tostring(t.by or "?"),
tostring(t.target or "?"), it.name), rgbOf(COL.valueUp))
end },
}
function askFighter(t)
local kind = type(t) == "table" and ACTIVATION.ASKED[t.kind]
if not kind or fighter.outOfAction then return false end
local it = kind.can()
if not it then return false end
local okO, obj = pcall(function() return t.from and getObjectFromGUID(t.from) end)
obj = okO and obj or nil
if ACTIVATION.roll and not ACTIVATION.roll.rolling then ACTIVATION.hideDice() end
ACTIVATION.openCheck({ test = "question", yes = true, keep = true, title = kind.title(), item = it.name, obj = obj,
ink = rgbOf(COL.valueMod),
done = function(yes)
if yes then kind.yes(t, it) end
local okG, me = pcall(function() return self.getGUID() end)
if obj then
ACTIVATION.ask(obj, "fighterAnswer", { id = t.id, yes = yes and true or false, guid = okG and me or nil })
end
end })
return true
end
function ACTIVATION.guardFirst(attack, aim, go)
if not (attack and aim) or attack.melee or aim.self then return go(nil) end
local guards = ACTIVATION.guardsOf(aim)
local k = 0
local function nextOne()
k = k + 1
local g = guards[k]
if not g then return go(nil) end
ACTIVATION.askOther(g.obj, { kind = "guard", by = fighter.name, weapon = attack.name, target = aim.name },
function(yes)
if not yes then return nextOne() end
go(g)
end)
end
nextOne()
end
function ACTIVATION.cloaked(t, player)
if type(t) ~= "table" or t.refraction then return false end
local i, pi = tonumber(t.weapon), tonumber(t.profile)
local w = i and weaponAt(i)
local p = w and w.profiles and pi and w.profiles[pi]
if not p or isMelee(p) or TRAIT_RULES.template(p) or profileDown(p) or not TRAIT_RULES.usable(p, w) then
return false
end
if TRAIT_RULES.hitStat(p) == "WS" then return false end
local aim = ACTIVATION.target(player, true)
local rf = aim and type(aim.refraction) == "table" and aim.refraction
if not rf then return false end
if ACTIVATION.roll and not ACTIVATION.roll.rolling then ACTIVATION.hideDice() end
ACTIVATION.openCheck({ test = "question", yes = true, title = CFG.cloakAsk, item = tostring(rf.name or "Refraction Cloak"),
obj = aim.obj, ink = rgbOf(COL.valueMod),
done = function(moved, _, who)
local go = {}
for k, v in pairs(t) do go[k] = v end
go.refraction = math.floor(tonumber(moved and rf.moved or rf.still) or 0)
go.cloak = string.format("%s, %s", tostring(rf.name or "Refraction Cloak"), moved and "moved" or "still")
ACTIVATION.strike(go, who or player)
end })
return true
end
function ACTIVATION.lyingLow(t, player)
local i, pi = type(t) == "table" and tonumber(t.weapon), type(t) == "table" and tonumber(t.profile)
local w = i and weaponAt(i)
local p = w and w.profiles and pi and w.profiles[pi]
if not p or isMelee(p) or profileDown(p) or not TRAIT_RULES.usable(p, w) or TRAIT_RULES.held(w, p) then
return false
end
local aim = ACTIVATION.target(player, true)
if not (aim and aim.lieLow and aim.status == "suppressed") then return false end
if ACTIVATION.inShort(w, p, aim) then return false end
chat(string.format("%s is lying low -- %s can't target them with a ranged attack", aim.name, fighter.name),
rgbOf(COL.valueMod))
if ACTIVATION.roll and not ACTIVATION.roll.rolling then ACTIVATION.hideDice() end
ACTIVATION.openCheck({ test = "question", title = "Enemy has Lie Low", obj = aim.obj, ink = rgbOf(COL.valueMod),
done = function(yes, _, who)
if yes then ACTIVATION.beforeShot(t, who or player) end
end })
return true
end
function ACTIVATION.noTarget(t, player)
if type(t) ~= "table" or #ACTIVATION.targets(player, true) > 0 then return false end
if ACTIVATION.back and ACTIVATION.back.state == "armed" then return false end
chat(string.format("%s - no target selected: select an enemy before the attack is rolled", fighter.name),
rgbOf(COL.valueMod))
return true
end
function ACTIVATION.tooMany(t, player)
local i, pi = type(t) == "table" and tonumber(t.weapon), type(t) == "table" and tonumber(t.profile)
local w = i and weaponAt(i)
local p = w and w.profiles and pi and w.profiles[pi]
if not p or TRAIT_RULES.spreads(p) then return false end
return #ACTIVATION.targets(player, true) > 1
end
function ACTIVATION.strike(t, player)
local R = TRAIT_RULES
local slot = type(t) == "table" and tonumber(t.weapon) or nil
if slot and weaponAt(slot) then R.measure(slot, player, CFG.preMeasure) end
local attack = attackWith(t, player)
if slot and weaponAt(slot) and not CFG.preMeasure then R.measure(slot, nil) end
if not attack then return nil end
local verb = ACTIVATION.attackVerb(attack)
if type(t) == "table" then
attack.dodger, attack.lord, attack.oneShot = t.dodger, t.lord, t.oneShot
local it = nil
for _, o in ipairs((t.lord or t.oneShot) and SKILL.owned() or {}) do
if o.key == (t.lord or t.oneShot) then it = o end
end
attack.shotBy = it and it.name or nil
if t.oneShot then attack.oneShot = it and tonumber(it.oneShot) or 6 end
if t.lord then attack.lord = it and tonumber(it.bulletLord) or 3 end
end
ACTIVATION.spendAttack(attack)
local w, p = weaponAt(attack.weapon), attack.stats
R.fought(w, p)
if R.fightsWith(p) then R.drawWeapons() end
local aim = ACTIVATION.target(player, true)
local template = not attack.melee and R.template(p)
local aims = template and not R.closeTemplate(p) and ACTIVATION.targets(player, true) or { aim }
if template and attack.mode == "rapid_fire" then aims = ACTIVATION.nearestFirst(aims) end
local plans = {}
for k, a in ipairs(aims) do plans[k] = not R.noWound(p) and ACTIVATION.woundPlan(w, p, a) or nil end
local fight = fighter.activation == "active" and R.hitStat(p) == "WS"
local deadly = R.hitStat(p) == "WS" and ACTIVATION.deadly() or nil
for _, plan in pairs(plans) do plan.fight, plan.deadly, plan.knockout = fight or nil, deadly, attack.knockout end
local back = ACTIVATION.back
if back and back.state == "armed" then
back.state, back.weapon = "striking", w
end
attack.target = (plans[1] and plans[1].target) or (R.noWound(p) and aims[1] and aims[1].name) or nil
if not attack.melee and not template and not attack.independent and aim and aim.status == "seriously_injured" then
attack.hit, attack.prone = (attack.hit or 0) - 1, true
end
if type(t) == "table" and tonumber(t.refraction) and not attack.melee and not template and not attack.independent then
attack.hit, attack.cloak = (attack.hit or 0) + tonumber(t.refraction), t.cloak
end
local small = aim and type(aim.small) == "table" and tonumber(aim.small.hit) or nil
if small and not attack.melee and not template and not attack.independent and R.hitStat(p) ~= "WS" then
attack.hit, attack.small = (attack.hit or 0) + small, tostring(aim.small.name or "Small Target")
end
if template then
attack.targets = {}
for k, a in ipairs(aims) do attack.targets[k] = a.name end
end
if fighter.activation == "active" then __nqs_mundane_bus.try(function()
local names = {}
for k, a in ipairs(aims) do if a and a.name then names[#names + 1] = tostring(a.name) end end
local pr = type(w) == "table" and type(w.profiles) == "table" and w.profiles[tonumber(attack.profile) or 0]
__nqs_mundane_bus.action(player, attack.action or (attack.melee and "fight" or "shoot"), {
weapon = tostring(R.name(w) or attack.name or "Weapon"),
profile = type(pr) == "table" and pr.name and tostring(pr.name)
or attack.profile ~= nil and tostring(attack.profile) or nil,
mode = attack.mode == "rapid_fire" and "rapid_fire" or "single",
aimed = attack.aimed and true or nil, targets = #names > 0 and names or nil,
}, names[1], attack.free and true or nil)
end) end
attack.seq = ACTIVATION.attackHeader(verb, aims, player)
if back and back.state == "striking" and not back.token then back.token = attack.seq end
local cac = not attack.melee and ACTIVATION.cacophony() or nil
attack.cacophony = cac and { name = cac.name, power = cac.cacophony } or nil
if attack.combi then
R.fire(w, p, true)
for k = 1, #w.profiles do ui.drawProfile(attack.weapon, k) end
end
R.shotFired(w, p, attack)
ACTIVATION.fearFirst(attack.melee and aim and aim.foe and aim or nil, player, function()
ACTIVATION.attackDice(attack, verb, { aims = aims, plans = plans }, player)
end)
return attack
end
function ACTIVATION.hitOnly(kind)
local n, why = nil, nil
for _, c in ipairs(CONDITIONS) do
local v = type(c.hitOnly) == "table" and tonumber(c.hitOnly[kind]) or nil
if v and conditionCount(c.key) > 0 and v > (n or 0) then n, why = v, c.label end
end
return n, why
end
function ACTIVATION.hitRead(attack)
local only, why = ACTIVATION.hitOnly(attack.melee and "melee" or "ranged")
local mod = (only or attack.independent) and 0 or (attack.hit or 0)
local h = { mod = mod, only = only, why = why, shock = TRAIT_RULES.shock(attack.stats),
knock = TRAIT_RULES.knockback(attack.stats, weaponAt(attack.weapon)) }
local base = attack.independent or attack.perfect
or statNumber(attack.stat or (attack.melee and "WS" or "BS"))
h.need = only or ((base or 7) - mod)
h.shown = clamp(h.need, 2, 6)
function h.hits(f) return f ~= 1 and (f == 6 or f >= h.need) end
local function reaches(f, n)
if not (n and h.hits(f)) then return false end
return f + ((CFG.shockNatural or only) and 0 or mod) >= n
end
function h.shocked(f) return reaches(f, h.shock) end
function h.knocked(f) return reaches(f, h.knock) end
return h
end
function ACTIVATION.hitHead(attack, h, template)
local key = attack.stat or (attack.melee and "WS" or "BS")
if h.only then return string.format("%s natural %d+", key, h.only) end
local n = attack.independent or attack.perfect or statNumber(key)
local head = n and string.format("%s%d+", key, n) or key .. "-"
if template or h.mod == 0 then return head end
return head, string.format("%+d to Hit", h.mod), h.mod > 0 and COL.valueUp or COL.valueMod
end
function ACTIVATION.hitWhy(attack, h)
local R, w = TRAIT_RULES, weaponAt(attack.weapon)
local out = {}
if h.only then
out[1] = h.why
elseif attack.independent then
out[1] = "Independent"
else
if attack.perfect then out[#out + 1] = "Perfect Strike"
else STAT.why(attack.stat or (attack.melee and "WS" or "BS"), nil, out) end
local own = w and R.hit(w) or 0
if own ~= 0 then out[#out + 1] = string.format("Hit %+d set by hand", own) end
if attack.combi then out[#out + 1] = "Combi" end
if attack.aimed then
local n, by = w and R.aimHit(w) or 1, nil
if n > 1 then
for _, it in ipairs(SKILL.with("aimed")) do if (tonumber(it.aimed) or 0) >= n then by = by or it.name end end
for _, a in ipairs(w and select(2, R.named(w)) or {}) do
if (tonumber(a.def.aimed) or 0) >= n then by = by or a.name end
end
end
out[#out + 1] = by and "Aimed (" .. by .. ")" or "Aimed"
end
if attack.support == "assist" then out[#out + 1] = "Assist"
elseif attack.support then out[#out + 1] = "Interference" end
if attack.marksman then out[#out + 1] = "Marksman" end
if attack.prone then out[#out + 1] = "Target S. Inj." end
if attack.cloak then out[#out + 1] = tostring(attack.cloak) end
if attack.small then out[#out + 1] = tostring(attack.small) end
local _, gear = ACTIVATION.jumping()
if gear and R.jumpHit(attack.stats, w) ~= 0 then out[#out + 1] = gear.name end
local _, stimm = R.stimmHit()
if stimm then out[#out + 1] = stimm.name end
end
local rr = R.rerollSaid("hit", attack.reroll, attack.rerolls ~= nil)
if rr then out[#out + 1] = rr end
if attack.oneShot and attack.shotBy then out[#out + 1] = attack.shotBy .. ": a natural " .. attack.oneShot end
if attack.dodgeRerolled then
out[#out + 1] = string.format("%s: re-rolled %d", tostring(attack.dodger), attack.dodgeRerolled)
end
if attack.cacRerolled and attack.cacophony then
out[#out + 1] = string.format("%s's %s: re-rolled %d", attack.cacophony.name, attack.cacophony.power,
attack.cacRerolled)
end
return out
end
function ACTIVATION.attackDice(attack, verb, aimed, player)
local R, w, p = TRAIT_RULES, weaponAt(attack.weapon), attack.stats
local UP, MOD = COL.valueUp, COL.valueMod
local aims, plans = aimed.aims or {}, aimed.plans or {}
local h = ACTIVATION.hitRead(attack)
local shown, hits = h.shown, h.hits
local template = not attack.melee and R.template(p)
local wild = template and R.wild(p)
local blast = not attack.melee and not template and R.blast(p)
local kinds, rf, ammoNeed = {}, nil, nil
if attack.melee then
for k = 1, clamp(math.floor(tonumber(attack.attacks) or 1), 1, ACTIVATION.MAX_SHOWN) do kinds[k] = "d6" end
else
if not template or wild then kinds[1] = "d6" end
rf = attack.mode == "rapid_fire" and not R.closeTemplate(p) and R.rapidFire(p) or nil
for _ = 1, rf or 0 do kinds[#kinds + 1] = "firepower" end
ammoNeed = R.ammoNeed(p)
if ammoNeed then kinds[#kinds + 1] = "d6" end
end
local shownKinds = kinds
if wild then
shownKinds = {}
for i, k in ipairs(kinds) do shownKinds[i] = k end
shownKinds[1] = "unstable"
end
local fp0 = (template and not wild) and 0 or 1
local name = R.name(w)
local head, mod, modInk = ACTIVATION.hitHead(attack, h, template)
local single = not attack.melee and R.lightFight(p)
local count = attack.melee and " x" .. #kinds or rf and " RF" .. rf or single and " x1" or ""
local title = name .. count .. " (" .. head .. ")" .. (template and " - Template" or "")
.. (wild and " - Unstable" or "")
local tags = {}
if attack.melee then tags[#tags + 1] = "x" .. #kinds elseif single then tags[#tags + 1] = "x1" end
if rf then tags[#tags + 1] = "RF" .. rf end
if template then tags[#tags + 1] = "Template" end
local what = name .. (#tags > 0 and " (" .. table.concat(tags, ", ") .. ")" or "")
local lead = head .. (mod and " w. " .. mod or "") .. ": "
local VERB = "HIT ROLLS"
local color = colorOf(player)
attack.bus = { kinds = kinds, ammo = ammoNeed and #kinds or nil, ammoNeed = ammoNeed, weapon = name,
need = h and h.need or nil }
local function landed(faces, digital)
local hls, fx = {}, {}
local kb = false
local why = template and {} or ACTIVATION.hitWhy(attack, h)
if wild then why[1] = R.rerollSaid("hit", attack.reroll, attack.rerolls ~= nil) end
local function kbWhy()
if kb then why[#why + 1] = "Knockback" end
end
local roll = { title = title, mod = mod, modInk = modInk, kinds = shownKinds, faces = faces, hls = hls }
local res = { attack = attack, faces = faces, need = shown, digital = digital }
local dice, struck = {}, {}
local function turned()
local me = ACTIVATION.me()
local plan = me and not R.noWound(p) and ACTIVATION.woundPlan(w, p, me) or nil
if plan then plan.cover, plan.fight, plan.area, plan.reroll = nil, nil, nil, nil end
aims, plans = { me }, { plan }
end
local melee1 = false
for _, f in ipairs(attack.melee and faces or {}) do melee1 = melee1 or f == 1 end
if melee1 and TRAIT_RULES.unstable(p) then
turned()
local read = {}
for i, f in ipairs(faces) do hls[i], read[i] = f == 1 and COL.diceOut or MOD, tostring(f) end
dice[1], struck[1] = { plan = 1 }, aims[1]
res.hits, res.unstable, roll.sum, roll.sumInk = 1, 1, "∑1", COL.diceOut
if R.noWoundWhy(p) then why[#why + 1] = R.noWoundWhy(p) end
ACTIVATION.sayAttack(VERB, what, string.format("%s%s = Unstable: ∑1 Hit on %s", lead, table.concat(read, ", "),
fighter.name), COL.diceOut, digital, why)
elseif attack.melee then
local n, read, sh = 0, {}, 0
for i, f in ipairs(faces) do
local ok, s, k = hits(f), h.shocked(f), h.knocked(f)
hls[i], read[i], n = ok and UP or MOD, tostring(f), n + (ok and 1 or 0)
fx[i] = ACTIVATION.effects({ shock = s, knock = k })
if s then sh = sh + 1 end
kb = kb or k
if ok then dice[#dice + 1] = { plan = 1, auto = s or nil } end
end
res.hits, roll.sum, roll.sumInk = n, "∑" .. n, n > 0 and UP or MOD
res.shock = sh > 0 and sh or nil
if n > 0 and aims[1] then struck[1] = aims[1] end
if sh > 0 then why[#why + 1] = "Shock: " .. sh end
local bomb = n > 0 and R.lanceBomb(p) and attack.profile
if bomb then why[#why + 1] = "Lance-bomb spent" end
kbWhy()
ACTIVATION.sayAttack(VERB, what, string.format("%s%s = %s", lead, table.concat(read, ", "),
n > 0 and string.format("∑%d Hit%s", n, n == 1 and "" or "s") or "Miss"),
n > 0 and UP or MOD, digital, why)
if bomb then setProfileState({ weapon = attack.weapon, profile = bomb, ammo = "spent" }) end
else
local parts, hit, sh, precise = {}, true, false, false
local unstable = (not template or wild) and (faces[1] or 1) == 1 and TRAIT_RULES.unstable(p)
if unstable then turned() end
local checks, fpHits, each = {}, 0, {}
local lordDie = nil
if attack.lord and rf then
local low = nil
for i = fp0 + 1, fp0 + rf do
local fp = ACTIVATION.FIREPOWER[faces[i] or 1] or ACTIVATION.FIREPOWER[1]
if not low or fp.hits < low.hits then low = { i = i, hits = fp.hits } end
end
for f = 6, 1, -1 do
if low and (ACTIVATION.FIREPOWER[f] or {}).hits == attack.lord then faces[low.i], lordDie = f, low.i break end
end
if lordDie then why[#why + 1] = string.format("%s: FP %d", tostring(attack.shotBy), attack.lord) end
end
for i = fp0 + 1, fp0 + (rf or 0) do
local fp = ACTIVATION.FIREPOWER[faces[i] or 1] or ACTIVATION.FIREPOWER[1]
fpHits, each[#each + 1] = fpHits + fp.hits, tostring(fp.hits)
if fp.ammo or i == lordDie then checks[#checks + 1] = i end
end
local fpText = rf and "FP " .. table.concat(each, " + ") or nil
local function hitsText(k) return string.format("∑%d Hit%s", k, k == 1 and "" or "s") end
local own = unstable and (CFG.unstableAll and rf and math.max(1, fpHits) or 1) or 0
if not template then
local f1 = faces[1] or 1
hit, sh, kb = hits(f1), h.shocked(f1), not blast and h.knocked(f1)
hls[1] = unstable and COL.diceOut or hit and UP or MOD
parts[1] = string.format("%s%d%s = %s", lead, f1, fpText and ", " .. fpText or "",
unstable and string.format("Unstable: %s on %s", hitsText(own), fighter.name)
or not hit and "Miss" or rf and hitsText(fpHits) or "Hit")
if sh then why[#why + 1] = "Shock" end
precise = hit and f1 == 6 and not R.blast(p) and not hasRapidFire(p)
and #SKILL.with("precise") > 0
if precise then why[#why + 1] = "Precision Shot" end
fx[1] = ACTIVATION.effects({ shock = sh, knock = kb, precise = precise })
kbWhy()
elseif rf then
local rest = {}
for k = 2, #aims do rest[#rest + 1] = aims[k] end
parts[1] = fpText .. " = " .. hitsText(fpHits) .. (aims[1] and " on " .. aims[1].name or ", no enemy selected")
.. (#rest > 0 and ", 1 Hit on " .. ACTIVATION.nameList(rest) or "")
else
parts[1] = #aims > 0 and ACTIVATION.nameList(aims) .. " hit" or "no enemy selected"
end
if wild then
local f1 = faces[1] or 1
hls[1] = unstable and COL.diceOut or nil
parts[1] = unstable and string.format("Unstable %d%s = Unstable: %s on %s", f1,
fpText and ", " .. fpText or "", hitsText(own), fighter.name)
or string.format("Unstable %d, %s", f1, parts[1])
end
if rf then
if #checks > 0 then parts[#parts + 1] = #checks .. "x AM" end
local all = hit and fpHits + (template and math.max(0, #aims - 1) or 0) or 0
roll.sum, roll.sumInk = "∑" .. all, hit and UP or MOD
elseif template then
if #aims > 0 then roll.sum, roll.sumInk = "∑" .. #aims, UP end
else
roll.sum, roll.sumInk = hit and "∑1" or "∑0", hit and UP or MOD
end
if unstable then roll.sum, roll.sumInk = "∑" .. own, COL.diceOut end
if ammoNeed then
local ai = #kinds
roll.ammoDie, roll.ammoGoal = ai, ammoNeed .. "+"
local f = faces[ai] or 1
hls[ai] = f >= ammoNeed and UP or MOD
parts[#parts + 1] = string.format("Ammo (%d+): %d", ammoNeed, f)
if f < ammoNeed then checks[#checks + 1] = ai end
end
local spare = nil
if #checks > 0 and R.reliableReady(p) then
spare, p.reliableUsed = table.remove(checks, 1), true
if kinds[spare] == "firepower" then roll.spare = spare else hls[spare] = COL.ammoSpared end
why[#why + 1] = "Reliable"
end
local state = ACTIVATION.ammoState(#checks, R.limited(p))
if state then parts[#parts + 1] = state:upper() end
roll.ammoState = state
if unstable then
for _ = 1, own do dice[#dice + 1] = { plan = 1 } end
if aims[1] then struck[1] = aims[1] end
hit = false
elseif template then
if rf then
for _ = 1, aims[1] and fpHits or 0 do dice[#dice + 1] = { plan = 1 } end
for k = 2, #aims do dice[#dice + 1] = { plan = k } end
else
for k = 1, #aims do dice[#dice + 1] = { plan = k } end
end
for k, a in ipairs(aims) do struck[k] = a end
hit = #aims > 0
elseif hit then
for k = 1, rf and fpHits or 1 do
local auto = sh and (k == 1 or not CFG.rapidOneHit)
dice[#dice + 1] = { plan = 1, auto = auto or nil, precise = precise or nil }
end
if aims[1] then struck[1] = aims[1] end
end
if (hit or unstable) and R.noWoundWhy(p) then why[#why + 1] = R.noWoundWhy(p) end
res.hit, res.hits = hit, #dice
res.shock, res.precise = sh or nil, precise or nil
res.ammo, res.spared, res.state = #checks, spare ~= nil, state
res.unstable = unstable and own or nil
ACTIVATION.sayAttack(VERB, what, table.concat(parts, ", "), unstable and COL.diceOut or hit and UP or MOD,
digital, why)
if state then setProfileState({ weapon = attack.weapon, profile = attack.profile, ammo = state })
elseif spare then ui.drawProfile(attack.weapon, attack.profile) end
end
roll.tags = next(fx) and fx or nil
if #faces > 0 then ACTIVATION.showDice(roll) else roll = nil end
res.target, res.targets = attack.target, attack.targets
if res.unstable then res.target, res.targets = fighter.name, nil end
res.knockback = kb or nil
local blasted = blast and not res.unstable
if blasted then
res.blast, res.targets = true, nil
struck, dice = {}, {}
end
local spread = nil
if template and not res.unstable then
local per = {}
for _, d in ipairs(dice) do per[d.plan] = (per[d.plan] or 0) + 1 end
spread = {}
for k, a in ipairs(aims) do spread[k] = { aim = a, hits = per[k] or 0 } end
struck, dice = {}, {}
end
local guarded = not attack.melee and not blasted and not spread and not res.unstable
and not hasTrait(p, TRAIT.smoke) and struck[1] and attack or nil
ACTIVATION.guardFirst(guarded, struck[1], function(g)
if g then
local was = plans[1]
local plan = was and ACTIVATION.woundPlan(w, p, g) or nil
if plan then plan.fight, plan.deadly, plan.knockout = was.fight, was.deadly, was.knockout end
struck[1], plans[1], res.target, attack.target = g, plan, g.name, g.name
end
onAttackRolled(player, res)
__nqs_mundane_bus.try(function()
local crit = false
for i, f in ipairs(faces) do
if f == 6 and kinds[i] == "d6" and i ~= (ammoNeed and #kinds) then crit = true end
end
if template then crit = false end
__nqs_mundane_bus.hitRoll(attack, faces, {
passed = (res.hit or (res.hits or 0) > 0) and true or false, hits = res.hits or 0,
shock = res.shock, knockback = kb and (tonumber(CFG.knockback) or 1) or nil, crit = crit or nil,
unstable = res.unstable and true or nil, precision = res.precise,
ammo = res.ammo, spared = res.spared or nil, state = res.state,
}, res.target, res.targets, player)
end)
if not attack.melee and not hasTrait(p, TRAIT.smoke) then
for _, a in ipairs(struck) do ACTIVATION.hitTarget(a, attack) end
end
local self1 = not res.unstable and not template and R.cursed(p)
and (attack.melee and melee1 or not attack.melee and (faces[1] or 0) == 1)
ACTIVATION.traitHits(struck, attack, player, self1)
local wound = {}
for _, d in ipairs(dice) do
local plan = plans[d.plan]
if plan then
wound[#wound + 1] = d
plan.hits = (plan.hits or 0) + 1
end
end
if R.drag(p) and struck[1] and not res.unstable and not blasted and not spread then
local aim1 = struck[1]
ACTIVATION.onClose(attack.seq, function() ACTIVATION.drag(attack, aim1, player) end)
end
local knock = kb and not R.blast(p) and struck[1] and ACTIVATION.knockFrom(attack) or nil
if knock and #wound > 0 and plans[1] then plans[1].knock = knock end
local seq = #wound > 0 and { plans = plans, dice = wound, blaze = R.blaze(p, w), weapon = name,
attackSeq = attack.seq } or nil
if res.unstable then
ACTIVATION.unstable(roll, seq and function() ACTIVATION.woundRoll(seq, player) end)
elseif seq then
ACTIVATION.woundAfter(roll, seq, player)
end
if knock and not (plans[1] and plans[1].knock) then
ACTIVATION.seqWait(attack.seq, struck[1].obj)
ACTIVATION.knockAfter(struck[1].obj, knock, roll)
end
if blasted then
return ACTIVATION.blast(attack, { roll = roll, hit = res.hit, face = faces[1] or 1,
shock = res.shock, rf = rf, color = color, what = what }, player)
end
if spread and #spread > 0 then
return ACTIVATION.later(roll, function() ACTIVATION.eachHit(attack, spread, { label = "Template" }, player) end)
end
if #wound == 0 then ACTIVATION.seqDone(attack.seq) end
end)
end
if #kinds == 0 then return landed({}, false) end
ACTIVATION.rolling(title, mod, modInk)
local function twin(faces, digital)
local f1 = faces[1] or 1
if not (rf and R.twin(p)) or (not template or wild) and not hits(f1)
or (wild or not template) and f1 == 1 and TRAIT_RULES.unstable(p) then
return landed(faces, digital)
end
local held = { title = title, mod = mod, modInk = modInk, kinds = shownKinds, faces = faces, hls = {} }
ACTIVATION.showDice(held)
ACTIVATION.later(held, function()
if ACTIVATION.roll and not ACTIVATION.roll.rolling then ACTIVATION.hideDice() end
ACTIVATION.openCheck({ test = "question", title = CFG.twinAsk, keep = true, yes = true,
done = function(yes, _, who)
if not yes then return landed(faces, digital) end
__nqs_mundane_bus.hitRoll(attack, faces, nil, attack.target, attack.targets, who or player,
"Twin-Linked")
ACTIVATION.rolling(title, mod, modInk)
local fk = {}
for k = 1, rf do fk[k] = "firepower" end
throwDice(rf, colorOf(who or player), function(again, digital2)
local all = {}
for i, f in ipairs(faces) do all[i] = f end
for k = 1, rf do all[fp0 + k] = again[k] or 1 end
ACTIVATION.sayAttack(VERB, what, "Firepower re-rolled", COL.value, digital2, { "Twin-Linked" })
landed(all, digital or digital2)
end, fk, title)
end })
end)
end
local function dodged(faces, digital)
if not (attack.dodger and not attack.melee and not template and not attack.rerolls and hits(faces[1] or 1)) then
return twin(faces, digital)
end
local first = faces[1]
chat(string.format("%s - %s - %s: %s%d = Hit -- re-rolled || (%s)", fighter.name, VERB, what, lead, first,
tostring(attack.dodger)), rgbOf(COL.valueMod))
local held = { title = title, mod = mod, modInk = modInk, kinds = kinds, faces = faces, hls = { COL.valueMod } }
ACTIVATION.showDice(held)
ACTIVATION.later(held, function()
ACTIVATION.rolling(title, mod, modInk)
throwDice(1, color, function(again, digital2)
local all = {}
for i, f in ipairs(faces) do all[i] = f end
all[1] = again[1] or 1
attack.dodgeRerolled = first
twin(all, digital or digital2)
end, "d6", title)
end)
end
local function thrown(faces, digital)
local cac = attack.cacophony
if not (cac and not attack.melee and not template and not attack.rerolls and hits(faces[1] or 1)) then
return dodged(faces, digital)
end
local first = faces[1]
ACTIVATION.purple(string.format("%s - %s - %s: %s%d = Hit -- re-rolled || (%s's %s)", fighter.name, VERB, what,
lead, first, cac.name, cac.power))
local held = { title = title, mod = mod, modInk = modInk, kinds = kinds, faces = faces, hls = { COL.wyrdInk } }
ACTIVATION.showDice(held)
__nqs_mundane_bus.hitRoll(attack, faces, nil, attack.target, attack.targets, player, cac.power)
ACTIVATION.later(held, function()
ACTIVATION.rolling(title, mod, modInk)
throwDice(1, color, function(again, digital2)
local all = {}
for i, f in ipairs(faces) do all[i] = f end
all[1] = again[1] or 1
attack.cacRerolled = first
twin(all, digital or digital2)
end, "d6", title)
end)
end
throwDice(#kinds, color, function(faces, digital)
if attack.oneShot and not attack.melee and not template and faces[1] then faces[1] = attack.oneShot end
ACTIVATION.rerollHits(attack, { title = title, mod = mod, modInk = modInk, kinds = shownKinds, what = what,
lead = wild and "Unstable " or lead, hits = wild and function(f) return f ~= 1 end or hits,
color = color, template = template and not wild }, faces, digital, thrown)
end, kinds, title)
end
function ACTIVATION.unstable(roll, go)
ACTIVATION.later(roll, function()
local banner = { title = roll and roll.title, mod = roll and roll.mod, modInk = roll and roll.modInk,
faces = {}, lines = { "Unstable!" }, linesInk = COL.diceOut }
ACTIVATION.showDice(banner)
ACTIVATION.later(banner, function()
if go then return go() end
if ACTIVATION.roll == banner and not next(ACTIVATION.rollHover) then ACTIVATION.hideDice() end
end, CFG.unstableShow or 1.5)
end)
end
function ACTIVATION.blast(attack, shot, player)
local smoke = TRAIT_RULES.smoke(attack.stats)
local function ask(title, ink)
if smoke then return ACTIVATION.smokeShow(attack, title, ink) end
if ACTIVATION.roll and not ACTIVATION.roll.rolling then ACTIVATION.hideDice() end
ACTIVATION.openCheck({ test = "question", title = title, titleInk = ink, keep = true, yes = true,
blast = { attack = attack, shot = shot },
done = function(yes, _, who)
ACTIVATION.drawTarget()
local by = __nqs_mundane_bus.selection(player) and player or who or player
if yes then return ACTIVATION.blastGo(attack, shot, by) end
ACTIVATION.sayAttack("BLAST", shot.what, "called off -- nobody hit", COL.valueMod)
ACTIVATION.seqDone(attack.seq)
end })
ACTIVATION.drawTarget()
end
if shot.hit and smoke then return ACTIVATION.seqDone(attack.seq) end
if shot.hit then return ACTIVATION.later(shot.roll, function() ask(CFG.blastHit) end) end
ACTIVATION.later(shot.roll, function()
local title = "Scatter Distance"
ACTIVATION.rolling(title)
throwDice(1, shot.color, function(faces, digital)
local f = faces[1] or 1
local misfire = shot.face == 1 and f == 1
local ink = misfire and COL.valueMod or COL.value
shot.scatter = { f = f, misfire = misfire or nil }
local roll = { title = title, kind = "d6", faces = { f }, sum = f .. '"', sumInk = ink }
ACTIVATION.showDice(roll)
ACTIVATION.sayAttack("SCATTER", shot.what, string.format('%d"%s', f,
misfire and " -- " .. tostring(CFG.blastMisfire) or ""), ink, digital)
ACTIVATION.later(roll, function()
if misfire then return ask(CFG.blastMisfire, COL.valueMod) end
ask(string.format(CFG.blastScatter, f))
end)
end, "d6", title)
end)
end
function ACTIVATION.smokeShow(attack, title, ink)
if ACTIVATION.roll and not ACTIVATION.roll.rolling then ACTIVATION.hideDice() end
local panel = { title = "Smoke", faces = {}, lead = title, leadInk = ink or COL.value }
ACTIVATION.showDice(panel)
Wait.time(function()
if ACTIVATION.roll == panel and not next(ACTIVATION.rollHover) then ACTIVATION.hideDice() end
end, tonumber(CFG.smokeShow) or 4.5)
ACTIVATION.seqDone(attack.seq)
end
function ACTIVATION.blastKnock(attack, list, player)
local n = TRAIT_RULES.knockback(attack.stats, weaponAt(attack.weapon)) or 6
local title = string.format("Knockback (%d+)", n)
local UP, MOD = COL.valueUp, COL.valueMod
ACTIVATION.rolling(title)
throwDice(#list, colorOf(player), function(faces, digital)
local hls, read, knocked, kinds = {}, {}, {}, {}
for i, f in ipairs(faces) do
local a = list[i].aim
local ok = f >= n
hls[i], read[i], kinds[i] = ok and UP or MOD, string.format("%s %d", a.name, f), "d6"
if ok then knocked[#knocked + 1] = a end
__nqs_mundane_bus.try(function()
local id = __nqs_mundane_bus.attackId(attack.seq)
__nqs_mundane_bus.test("Knockback", { f }, "D6", { direction = "gte", target = n,
weapon = attack.name and tostring(attack.name) or nil, target_fighter = a.name,
outcome = { passed = ok, knockback = ok and (tonumber(CFG.knockback) or 1) or nil },
attack_id = id, group = id, by = player })
end)
end
ACTIVATION.sayAttack("KNOCKBACK ROLLS", attack.name, table.concat(read, ", ") .. " = "
.. (#knocked > 0 and ACTIVATION.nameList(knocked) .. " knocked back" or "nobody knocked back"),
#knocked > 0 and UP or MOD, digital)
local roll = { title = title, kinds = kinds, faces = faces, hls = hls, sum = "∑" .. #knocked,
sumInk = #knocked > 0 and UP or MOD }
ACTIVATION.showDice(roll)
local knock = ACTIVATION.knockFrom(attack)
for _, a in ipairs(knocked) do
if ACTIVATION.seqWait(attack.seq, a.obj) then ACTIVATION.knockAfter(a.obj, knock, roll) end
end
ACTIVATION.seqDone(attack.seq)
end, "d6", title)
end
function ACTIVATION.drag(attack, aim, player)
local t = ACTIVATION.knockFrom(attack)
t.color = colorOf(player)
if ACTIVATION.has(aim.obj, "dragRoll") and ACTIVATION.seqWait(attack.seq, aim.obj) then
ACTIVATION.ask(aim.obj, "dragRoll", t)
end
ACTIVATION.seqDone(attack.seq)
end
function ACTIVATION.blastCount(n) return n == 1 and CFG.blastOne or string.format(CFG.blastCount, n) end
function ACTIVATION.blastGo(attack, shot, player)
local list = {}
for k, a in ipairs(ACTIVATION.blastTargets(player)) do list[k] = { aim = a, hits = 1 } end
if shot.scatter then __nqs_mundane_bus.try(function()
local id, hit = __nqs_mundane_bus.attackId(attack.seq), {}
for k, x in ipairs(list) do hit[k] = tostring(x.aim.name) end
__nqs_mundane_bus.send({ kind = "scatter", weapon = attack.name and tostring(attack.name) or nil,
dice = { { type = "D6", value = shot.scatter.f, face = tostring(shot.scatter.f), as = "distance" } },
distance = shot.scatter.f, misfire = shot.scatter.misfire, hit = #hit > 0 and hit or nil,
attack_id = id, group = id, by = player })
end) end
if #list == 0 then ACTIVATION.sayAttack("BLAST", shot.what, "nobody selected -- nobody hit", COL.valueMod) end
ACTIVATION.eachHit(attack, list, { label = "Blast", auto = shot.shock, rf = shot.rf }, player)
end
function ACTIVATION.burstHits(name, profile, list, player)
local p = { SR = "E", LR = "-", S = "-", AP = "-", L = "1", traits = "", bare = true }
for k, v in pairs(type(profile) == "table" and profile or {}) do p[k] = tostring(v) end
local aims = {}
for k, x in ipairs(list) do aims[k] = x.aim end
local attack = { w = { name = name, profiles = { p } }, stats = p, name = name }
attack.seq = ACTIVATION.attackHeader(tostring(name):upper(), aims, player)
ACTIVATION.eachHit(attack, list, { label = name, plain = true }, player)
return attack.seq
end
ACTIVATION.explodes = {}
function chemExplode(t)
if type(t) ~= "table" then return false end
local q = ACTIVATION.explodes
q[#q + 1] = t
if #q > 1 then return true end
local function ask()
local x = q[1]
if not x then return end
local p = { SR = "E", LR = "-", S = "-", AP = "-", L = "1", traits = "" }
for k, v in pairs(type(x.profile) == "table" and x.profile or {}) do p[k] = tostring(v) end
p.bare = true
local name = tostring(x.name or "Exploding")
local attack = { w = { name = name, profiles = { p } }, stats = p, name = name }
local shot = { what = name, color = x.color }
local function nextOne()
table.remove(q, 1)
if q[1] then ACTIVATION.later(ACTIVATION.roll, ask) end
end
if ACTIVATION.roll and not ACTIVATION.roll.rolling then ACTIVATION.hideDice() end
ACTIVATION.openCheck({ test = "question", title = CFG.explodeHit, keep = true, yes = true,
blast = { attack = attack, shot = shot },
done = function(yes, _, who)
ACTIVATION.drawTarget()
who = who or x.color
if not yes then
ACTIVATION.sayAttack("BLAST", name, "called off -- nobody hit", COL.valueMod)
return nextOne()
end
attack.seq = ACTIVATION.attackHeader(name:upper(), ACTIVATION.blastTargets(who), who)
ACTIVATION.onClose(attack.seq, function()
ACTIVATION.seqDone(attack.seq)
nextOne()
end)
ACTIVATION.blastGo(attack, shot, who)
end })
ACTIVATION.drawTarget()
end
ACTIVATION.onClose(t.seq, function()
ACTIVATION.seqDone(t.seq)
ACTIVATION.later(ACTIVATION.roll, ask)
end)
return true
end
function ACTIVATION.burst(a, player)
local b = type(a.burst) == "table" and a.burst or {}
local range = tonumber(b.range) or 3
local list = {}
for _, o in ipairs(ACTIVATION.allWithin(range)) do list[#list + 1] = { aim = o, hits = 1 } end
if #list == 0 then
chat(string.format('%s: %s -- nobody within %s"', fighter.name, a.label, string.format("%g", range)),
rgbOf(COL.valueMod))
return 0
end
ACTIVATION.burstHits(a.label, b.profile, list, player)
return #list
end
function ACTIVATION.toxicBlood(n, player)
local it = SKILL.with("toxicBlood")[1]
n = math.floor(tonumber(n) or 0)
if not it or n < 1 then return 0 end
local tb = type(it.toxicBlood) == "table" and it.toxicBlood or {}
local range = tonumber(tb.range) or 1
local around = ACTIVATION.nearestFirst(ACTIVATION.allWithin(range))
local tests = n == 1 and "an Agility test" or string.format("%d Agility tests", n)
if #around == 0 then
chat(string.format('%s\'s %s -- nobody within %s"', fighter.name, it.name, string.format("%g", range)),
rgbOf(COL.valueMod))
return 0
end
chat(string.format('%s\'s %s -- %s within %s" make%s %s', fighter.name, it.name, ACTIVATION.nameList(around),
string.format("%g", range), #around == 1 and "s" or "", tests), rgbOf(COL.valueMod))
local list, k = {}, 0
local function step()
k = k + 1
local o = around[k]
if not o then
if #list == 0 then
chat(string.format("%s's %s -- every test passed, nobody hit", fighter.name, it.name), rgbOf(COL.valueUp))
return
end
return ACTIVATION.later(ACTIVATION.roll, function() ACTIVATION.burstHits(it.name, tb.profile, list, player) end)
end
ACTIVATION.agilityFor(o, n, it.name, player, function(fails, roll)
if fails > 0 then list[#list + 1] = { aim = o, hits = fails } end
ACTIVATION.later(roll, step)
end)
end
step()
return #around
end
function ACTIVATION.agilityFor(o, n, why, player, done)
local need = clamp(math.floor(tonumber(CFG.agility) or 4), 2, 6)
local mod, how = math.floor(tonumber(o.agilityMod) or 0), o.agilityReroll
n = clamp(math.floor(tonumber(n) or 1), 1, ACTIVATION.MAX_SHOWN)
local title = string.format("%s: Agility Test (%d+)", tostring(o.name), math.max(1, need - mod))
local color = colorOf(player)
local kinds = {}
for i = 1, n do kinds[i] = "d6" end
local function read(faces, digital, rerolled)
local fails, hls, each = 0, {}, {}
for i, f in ipairs(faces) do
local ok = f + mod >= need
if not ok then fails = fails + 1 end
hls[i], each[i] = ok and COL.valueUp or COL.valueMod, tostring(f)
end
chat(string.format("%s - %s: %s - Agility Test (%d+%s%s): %s = %s%s", fighter.name, tostring(why), tostring(o.name),
need, mod ~= 0 and string.format(", %+d", mod) or "", rerolled and ", re-rolled " .. rerolled or "",
table.concat(each, ", "), fails == 0 and "passed" or string.format("%d failed", fails),
digital and " (rolled digitally)" or ""), rgbOf(fails == 0 and COL.valueUp or COL.valueMod))
ACTIVATION.showDice{ title = title, kinds = kinds, faces = faces, hls = hls,
sum = fails == 0 and "Passed" or "∑" .. fails, sumInk = fails == 0 and COL.valueUp or COL.valueMod }
__nqs_mundane_bus.try(function()
local okG, guid = pcall(function() return o.obj.getGUID() end)
__nqs_mundane_bus.test("Agility", faces, "D6", {
fighter = tostring(o.name), guid = okG and guid or nil, rolled_by = fighter.name,
direction = "gte", target = need, modifier = mod ~= 0 and mod or nil, why = tostring(why),
outcome = { passed = fails == 0, fails = fails }, reroll = rerolled and true or nil,
rerolled = rerolled, by = player,
})
end)
done(fails, ACTIVATION.roll)
end
ACTIVATION.rolling(title)
throwDice(n, color, function(faces, digital)
local idx = {}
for i, f in ipairs(faces) do
if (how == "ones" and f == 1) or (how == "all" and f + mod < need) then idx[#idx + 1] = i end
end
if #idx == 0 then return read(faces, digital) end
local hls = {}
for _, i in ipairs(idx) do hls[i] = COL.valueMod end
local held = { title = title, kinds = kinds, faces = faces, hls = hls }
ACTIVATION.showDice(held)
ACTIVATION.later(held, function()
ACTIVATION.rolling(title)
throwDice(#idx, color, function(again, digital2)
local all, was = {}, {}
for i, f in ipairs(faces) do all[i] = f end
for j, i in ipairs(idx) do was[j], all[i] = tostring(faces[i]), again[j] or 1 end
read(all, digital or digital2, table.concat(was, ", "))
end, "d6", title)
end)
end, "d6", title)
end
function ACTIVATION.eachHit(attack, list, o, player)
local R, w, p = TRAIT_RULES, attack.w or weaponAt(attack.weapon), attack.stats
list = ACTIVATION.nearestFirst(list, function(x) return x.aim end)
local k = 0
local step = nil
local function after(go)
local s = ACTIVATION.seqs[attack.seq]
local function onward() Wait.time(step, CFG.dicePause or CFG.diceShow) end
if not (go and s) then return onward() end
s.next = onward
if go(s) == false then s.next = nil; onward() end
end
function step()
k = k + 1
local a, hits = list[k] and list[k].aim, list[k] and math.floor(tonumber(list[k].hits) or 0)
if not a then
if o.rf then chat("Rapid Fire Blast Markers not included!", rgbOf(COL.valueMod)) end
if o.label == "Blast" and R.knockback(p, w) and #list > 0 then
return ACTIVATION.blastKnock(attack, list, player)
end
return ACTIVATION.seqDone(attack.seq)
end
local guarded = hits > 0 and not (hasTrait(p, TRAIT.smoke) or o.plain) and attack or nil
ACTIVATION.guardFirst(guarded, a, function(g)
if g then a = g end
ACTIVATION.hitOne(attack, a, hits, o, player, after)
end)
end
step()
end
function ACTIVATION.hitOne(attack, a, hits, o, player, after)
local R, w, p = TRAIT_RULES, attack.w or weaponAt(attack.weapon), attack.stats
ACTIVATION.line(string.format("%s %s vs %s %s", CFG.seqRule, o.label, a.name, CFG.seqRule), ACTIVATION.SEQ_INK)
if not (hasTrait(p, TRAIT.smoke) or o.plain) then ACTIVATION.hitTarget(a, attack) end
ACTIVATION.traitHits({ a }, attack, player)
local plan = hits > 0 and w and not R.noWound(p) and ACTIVATION.woundPlan(w, p, a) or nil
if not plan then return after(nil) end
plan.fight, plan.blaze, plan.hits, plan.auto = nil, R.blaze(p, w), hits, o.auto and hits or nil
plan.reroll, plan.mod = attack.woundReroll, attack.wound
if a.self then plan.reroll = nil end
local s = ACTIVATION.seqs[attack.seq]
if plan.reroll == "once" and s and s.rrUsed then plan.reroll = nil end
if a.self or o.plain then plan.cover, plan.coverBy = nil, nil end
plan.seq, plan.color = attack.seq, colorOf(player)
if a.self or ACTIVATION.has(a.obj, "blastWound") then
after(function()
if not ACTIVATION.seqWait(attack.seq, a.obj) then return false end
ACTIVATION.ask(a.obj, "blastWound", plan)
end)
else
after(function(s)
s.pending = s.pending + 1
local dice = {}
for j = 1, math.min(hits, ACTIVATION.MAX_SHOWN) do dice[j] = { plan = 1, auto = o.auto or nil } end
ACTIVATION.woundRoll({ plans = { plan }, dice = dice, blaze = plan.blaze,
weapon = plan.weapon, attackSeq = attack.seq }, player)
end)
end
end
function ACTIVATION.rerollPick(how, faces, fails, n, skip)
local idx = {}
for i = 1, math.min(n or #faces, #faces) do
local f = faces[i]
if not (skip and skip[i]) then
if how == "ones" and f == 1 then idx[#idx + 1] = i
elseif how == "once" and fails(f, i) then idx[#idx + 1] = i; break end
end
end
return idx
end
function ACTIVATION.rerollShow(o, go)
ACTIVATION.sayAttack(o.verb, o.what, string.format("%s%s -- %s", o.body, table.concat(o.read, ", "),
o.n == 1 and "re-rolled" or o.n .. " re-rolled"), COL.valueMod, o.digital, { o.label })
ACTIVATION.showDice(o.held)
ACTIVATION.later(o.held, function()
ACTIVATION.rolling(o.title, o.mod, o.modInk)
throwDice(o.n, o.color, go, "d6", o.title)
end)
end
function ACTIVATION.rerollHits(attack, o, faces, digital, go)
local how = attack.reroll
local idx = (how and not o.template)
and ACTIVATION.rerollPick(how, faces, function(f) return not o.hits(f) end, attack.melee and #faces or 1)
or {}
if #idx == 0 then return go(faces, digital) end
local read, hls = {}, {}
for _, i in ipairs(idx) do read[#read + 1], hls[i] = tostring(faces[i]), COL.valueMod end
__nqs_mundane_bus.hitRoll(attack, faces, nil, attack.target, attack.targets, o.color,
TRAIT_RULES.REROLL[how] or tostring(how))
ACTIVATION.rerollShow({ verb = "HIT ROLLS", what = o.what, body = o.lead, read = read,
label = TRAIT_RULES.rerollSaid("hit", how, true), digital = digital, n = #idx, color = o.color,
title = o.title, mod = o.mod, modInk = o.modInk,
held = { title = o.title, mod = o.mod, modInk = o.modInk, kinds = o.kinds, faces = faces, hls = hls } },
function(again, digital2)
local all = {}
for i, f in ipairs(faces) do all[i] = f end
for k, i in ipairs(idx) do
if k == 1 and not attack.melee then attack.rerolled = all[i] end
all[i] = again[k] or 1
end
attack.rerolls = #idx
go(all, digital or digital2)
end)
end
function ACTIVATION.traitHits(struck, attack, player, self1)
local p = attack.stats
local cursed, flashed = TRAIT_RULES.cursed(p), TRAIT_RULES.flash(p)
if cursed and self1 then
local seq = attack.seq
ACTIVATION.onClose(seq, function()
ACTIVATION.later(ACTIVATION.roll, function()
local okG, me = pcall(function() return self.getGUID() end)
traitHit({ by = fighter.name, weapon = attack.name, color = colorOf(player), cursed = true, own = true,
from = okG and me or nil, done = function() ACTIVATION.seqDone(seq) end })
end)
end)
end
if not (cursed or flashed) then return end
for _, a in ipairs(struck) do
ACTIVATION.seqTell(attack.seq, a.obj)
local okG, me = pcall(function() return self.getGUID() end)
local ok = ACTIVATION.ask(a.obj, "traitHit", { by = fighter.name, weapon = attack.name, color = colorOf(player),
cursed = cursed or nil, flash = flashed or nil, seq = attack.seq, from = okG and me or nil })
if not ok and flashed then ACTIVATION.ask(a.obj, "setCondition", { key = "blind", value = true }) end
end
end
ACTIVATION.fear = {}
function ACTIVATION.isFearsome()
return conditionCount("fearsome") > 0 or #SKILL.with("fearsome") > 0
end
function ACTIVATION.fearFirst(aim, player, go)
if not (aim and aim.fearsome) or fighter.activation ~= "active" or fighter.outOfAction
or ACTIVATION.isFearsome() or conditionCount("feared") > 0 or not statNumber("Wil") then
return go()
end
local ok, id = pcall(function() return aim.obj.getGUID() end)
id = ok and id or aim.name
local st = ACTIVATION.fear[id]
if st then
if st.done then return go() end
st.queue[#st.queue + 1] = go
return
end
local leader, own = ACTIVATION.outcastLeader("fearsome")
if leader then
ACTIVATION.fear[id] = { done = true, queue = {} }
chat(string.format("%s isn't afraid of %s -- %s", fighter.name, aim.name, ACTIVATION.outcastWhy(leader, own)),
rgbOf(COL.valueUp))
return go()
end
st = { queue = { go } }
ACTIVATION.fear[id] = st
local function finish()
st.done = true
local queue = st.queue
st.queue = {}
for _, f in ipairs(queue) do f() end
end
ACTIVATION.rollTest("Wil", player, { why = "Fearsome", done = function(test, roll)
if test.passed then
chat(string.format("%s stands up to %s", fighter.name, aim.name), rgbOf(COL.valueUp))
else
setCondition("feared", true)
chat(string.format("%s is Feared by %s -- WS %d+ until the end of their activation", fighter.name, aim.name,
statNumber("WS") or 6), rgbOf(COL.valueMod))
end
ACTIVATION.later(roll, finish)
end })
end
function ACTIVATION.endFear()
ACTIVATION.fear = {}
if conditionCount("feared") > 0 then setCondition("feared", false) end
end
function ACTIVATION.hitTarget(aim, attack)
if not aim then return end
ACTIVATION.seqTell(attack.seq, aim.obj)
local okG, me = pcall(function() return self.getGUID() end)
local ok = ACTIVATION.ask(aim.obj, "rangedHit", { by = fighter.name, weapon = attack.name,
seq = attack.seq, from = okG and me or nil })
if not ok and aim.status == "active" then
ACTIVATION.ask(aim.obj, "setStatus", "suppressed")
end
end
function ACTIVATION.knockFrom(attack)
local pos = positionOf(self)
local ok, guid = pcall(function() return self.getGUID() end)
if not ACTIVATION.knockTurn then
ACTIVATION.knockTurns = (ACTIVATION.knockTurns or 0) + 1
ACTIVATION.knockTurn = string.format("%s:%d:%d", tostring(ok and guid or "?"), os.time(), ACTIVATION.knockTurns)
end
return { from = ok and guid or nil, x = pos and pos.x, z = pos and pos.z, by = fighter.name, weapon = attack.name,
seq = attack.seq, once = ACTIVATION.knockTurn }
end
function ACTIVATION.knockAfter(obj, knock, roll)
ACTIVATION.later(roll, function() ACTIVATION.ask(obj, "knockback", knock) end)
end
function ACTIVATION.woundPlan(w, p, target)
if not (target and w and p) then return nil end
local plan = { weapon = TRAIT_RULES.name(w), target = target.name, t = target.t,
toxin = TRAIT_RULES.toxin(p) }
local okG, guid = pcall(function() return target.obj.getGUID() end)
local okS, mine = pcall(function() return self.getGUID() end)
plan.guid, plan.from, plan.by = okG and guid or nil, okS and mine or nil, fighter.name
plan.ap = TRAIT_RULES.apOf(w, p)
plan.cover, plan.coverBy = ACTIVATION.coverFor(w, p, target)
for k, v in pairs(TRAIT_RULES.hurts(w, p)) do plan[k] = v end
plan.noBlaze = target.immune and target.immune[TRAIT.blaze] or nil
plan.toxinWound = target.toxinWound
plan.area = (TRAIT_RULES.blast(p) or TRAIT_RULES.template(p)) or nil
plan.close = TRAIT_RULES.hitStat(p) == "WS"
plan.reroll = TRAIT_RULES.woundReroll[w]
plan.mod = TRAIT_RULES.wound(w)
plan.chems = TRAIT_RULES.chemPlan(w, p)
local less, savant = TRAIT_RULES.savantCover(w)
if less and plan.cover and target.foe then plan.coverLess, plan.coverLessBy = less, savant.name end
plan.friendlyBlast = (TRAIT_RULES.blast(p) and (target.self or target.foe == false)) or nil
if TRAIT_RULES.graviton(p) then
plan.graviton = true
return plan
end
if not plan.toxin then
plan.s = TRAIT_RULES.strength(w, p)
if not (plan.s and plan.t) then return nil end
local jaw = tonumber(target.ironJaw) or 0
if jaw > 0 and TRAIT_RULES.noAp(w, p)
and (isMelee(p) or (fighter.status == "engaged" and hasTrait(p, TRAIT.light))) then
plan.t, plan.jaw = plan.t + jaw, jaw
end
plan.why = ACTIVATION.strengthWhy(w, p)
end
return plan
end
function ACTIVATION.strengthWhy(w, p)
local R, out = TRAIT_RULES, {}
if R.stabbing[w] and R.stab(p) > 0 then out[#out + 1] = "Backstab" end
if R.blows(p) > 0 then
for _, it in ipairs(SKILL.with("meleeS")) do
for trait in pairs(it.meleeS) do
if TRAIT[trait] and hasTrait(p, TRAIT[trait]) then out[#out + 1] = it.name break end
end
end
end
if R.lance(p, w) > 0 then out[#out + 1] = "Lance" end
if R.bull(p, w) > 0 then out[#out + 1] = "Bull Charge" end
if R.goliath(p, w) > 0 then out[#out + 1] = tostring(CFG.goliathGang.type) end
local steps = R.adjSteps(p, "S")
if steps ~= 0 then out[#out + 1] = string.format("S %+d set by hand", steps) end
local t = R.parts(p.S or "-")
if t and t.token and t.token:upper() == "S" then STAT.why("S", nil, out) end
return out
end
function ACTIVATION.jaw()
local n = 0
for _, it in ipairs(SKILL.with("ironJaw")) do n = math.max(n, tonumber(it.ironJaw) or 0) end
return n > 0 and n or nil
end
function ACTIVATION.later(roll, go, wait)
if not roll then return go() end
Wait.time(function()
local function free()
local r = ACTIVATION.roll
return r == nil or r == roll or not (r.held or r.rolling)
end
if free() or not Wait.condition then return go() end
Wait.condition(go, free, CFG.diceWait, go)
end, wait or CFG.dicePause or CFG.diceShow)
end
function ACTIVATION.woundAfter(roll, seq, player)
ACTIVATION.later(roll, function() ACTIVATION.woundRoll(seq, player) end)
end
function ACTIVATION.woundNeed(s, t)
if s >= 2 * t then return 2 end
if s > t then return 3 end
if s == t then return 4 end
if 2 * s <= t then return 6 end
return 5
end
function ACTIVATION.planNeed(plan)
if tonumber(plan.knockout) then return clamp(tonumber(plan.knockout), 2, 6) end
local toxin = tonumber(plan.toxin)
local base = toxin or ACTIVATION.woundNeed(tonumber(plan.s), tonumber(plan.t))
return clamp(base - math.floor(tonumber(plan.mod) or 0), 2, 6)
end
function ACTIVATION.woundMod(list)
local n = math.floor(tonumber(list[1] and list[1].mod) or 0)
if n == 0 then return nil end
return string.format("%+d to Wound", n), n > 0 and COL.valueUp or COL.valueMod
end
function ACTIVATION.woundTitle(list, blazed)
local t, tox, seen = {}, nil, {}
for _, plan in ipairs(list) do
tox = tox or tonumber(plan.toxin)
local v = tonumber(plan.t)
if v and not seen[v] then seen[v], t[#t + 1] = true, "T" .. v end
end
local jaw = #list == 1 and not tox and tonumber(list[1].jaw)
local ko = list[1] and tonumber(list[1].knockout)
if ko then return string.format("Wound Roll: Knockout (%d+)", ko) .. (blazed and " (Blaze)" or "") end
local title = tox and string.format("Wound Roll vs Toxin (%d+)", tox)
or "Wound Roll vs " .. table.concat(t, ", ") .. (jaw and " (Iron Jaw)" or "")
return title .. (blazed and " (Blaze)" or "")
end
function ACTIVATION.woundRoll(seq, player)
seq.hurt, seq.conc = seq.hurt or {}, seq.conc or {}
local plans, dice = seq.plans or {}, {}
for i, d in ipairs(seq.dice or {}) do
if i <= ACTIVATION.MAX_SHOWN and plans[d.plan] then dice[#dice + 1] = d end
end
if #dice == 0 then ACTIVATION.partDone(seq) return nil end
local UP, MOD = COL.valueUp, COL.valueMod
local list, seen, aims = {}, {}, {}
for _, d in ipairs(dice) do
if not seen[d.plan] then
seen[d.plan], list[#list + 1] = true, plans[d.plan]
aims[#aims + 1] = { name = tostring(plans[d.plan].target or "?") }
end
end
if list[1].graviton then return ACTIVATION.gravityOut(seq, dice, player) end
local keys = {}
for k in pairs(plans) do keys[#keys + 1] = k end
table.sort(keys)
local title = ACTIVATION.woundTitle(list, seq.blazed)
local kinds, thrown = {}, 0
for i, d in ipairs(dice) do
kinds[i] = "d6"
if not d.auto then thrown = thrown + 1 end
end
local plan = list[1]
local function woundsOn(f, q) return f ~= 1 and (f == 6 or f >= ACTIVATION.planNeed(q)) end
local function weaponOf(q)
local wn = tostring(q.weapon or seq.weapon or "Weapon")
return seq.remote and q.by and tostring(q.by) .. "'s " .. wn or wn
end
local function sText(q)
local tx = tonumber(q.toxin)
return tx and string.format("Toxin (%d+)", tx) or "S" .. tostring(tonumber(q.s) or "-")
end
local function tText(q)
local tq, jq = tonumber(q.t), not tonumber(q.toxin) and tonumber(q.jaw) or nil
if not tq then return nil end
return jq and string.format("T%d+%d", tq - jq, jq) or "T" .. tq
end
local mod, modInk = ACTIVATION.woundMod(list)
local what = nil
if #list == 1 then
local tt = tText(plan)
what = string.format("%s %s%s = %d+", weaponOf(plan), sText(plan),
tt and " vs " .. tt or "", ACTIVATION.planNeed(plan))
else
local vs = {}
for _, q in ipairs(list) do
local tt = tText(q)
vs[#vs + 1] = string.format("%s%s = %d+", tostring(q.target or "?"), tt and " " .. tt or "",
ACTIVATION.planNeed(q))
end
what = string.format("%s %s vs %s", weaponOf(plan), sText(plan), table.concat(vs, ", "))
end
if mod then what = what .. " w. " .. mod end
local function landed(got, digital)
local faces, hls, fx, half, n, gen, per, j, sh = {}, {}, {}, {}, 0, {}, {}, 0, 0
local stopped = nil
local trig = {}
local rd, sd, cc, bd = 0, 0, 0, 0
for k, v in pairs(seq.per or {}) do per[k] = v end
for i, d in ipairs(dice) do
local f = nil
if d.auto then f = 6 else j = j + 1; f = got[j] or 1 end
local ok = d.auto or woundsOn(f, plans[d.plan])
local q = plans[d.plan]
local did = {}
if q.conc and f >= q.conc then
seq.conc[d.plan], cc = (seq.conc[d.plan] or 0) + 1, cc + 1
did.conc = true
end
if ok then
local h = { rend = q.rend ~= nil and f >= q.rend or nil,
shred = q.shred ~= nil and f >= q.shred or nil, precise = d.precise,
breach = q.breach ~= nil and f >= q.breach or nil }
seq.hurt[d.plan] = seq.hurt[d.plan] or {}
table.insert(seq.hurt[d.plan], h)
if h.rend then rd = rd + 1 end
if h.shred then sd = sd + 1 end
if h.breach then bd = bd + 1 end
did.rend, did.shred, did.breach = h.rend, h.shred, h.breach
end
local more = seq.blaze and not seq.blazed and f >= seq.blaze
if more and plans[d.plan].noBlaze then more, stopped = false, plans[d.plan] end
faces[i], hls[i] = f, ok and UP or MOD
if ok then n, per[d.plan] = n + 1, (per[d.plan] or 0) + 1 end
if d.auto then sh = sh + 1 end
if more then gen[#gen + 1] = d.plan end
did.blaze = more or nil
if next(did) or (ok and d.precise) then
trig[#trig + 1] = { die = i, rending = did.rend, breaching = did.breach, shred = did.shred,
concussive = did.conc, blaze = did.blaze, precision = ok and d.precise or nil }
end
fx[i] = ACTIVATION.effects(did)
half[i] = d.auto and "shock" or d.precise and "precise" or d.blazed and "blaze" or nil
end
local total = (seq.total or 0) + n
local jaw = #list == 1 and not tonumber(plan.toxin) and tonumber(plan.jaw) or nil
local function wounds(k) return string.format("∑%d Wound%s", k, k == 1 and "" or "s") end
local body = nil
if #list == 1 then
local sorted = {}
for i, f in ipairs(faces) do sorted[i] = f end
table.sort(sorted)
local read = {}
for i, f in ipairs(sorted) do read[i] = tostring(f) end
body = table.concat(read, ", ")
else
local read = {}
for i, f in ipairs(faces) do read[i] = string.format("%s %d", tostring(plans[dice[i].plan].target or "?"), f) end
body = table.concat(read, ", ")
end
body = body .. " = " .. (n > 0 and wounds(n) or "Failed to Wound")
if seq.blazed then
body = body .. " -- " .. wounds(total) .. " in all"
if #keys > 1 then
local each = {}
for i, k in ipairs(keys) do each[i] = string.format("%s %d", tostring(plans[k].target or "?"), per[k] or 0) end
body = body .. ": " .. table.concat(each, ", ")
end
end
local why = {}
for _, q in ipairs(list) do
for _, v in ipairs(q.why or {}) do
local has = false
for _, u in ipairs(why) do has = has or u == v end
if not has then why[#why + 1] = v end
end
end
if jaw then why[#why + 1] = "Iron Jaw" end
if sh > 0 then why[#why + 1] = string.format("Shock: %d automatic 6", sh) end
if #gen > 0 then
why[#why + 1] = string.format("Blaze (%d+): %d more Hit%s", seq.blaze, #gen, #gen == 1 and "" or "s")
end
if stopped then
why[#why + 1] = string.format("no Blaze on %s (%s)", tostring(stopped.target or "?"), tostring(stopped.noBlaze))
end
if rd > 0 then why[#why + 1] = "Rending: " .. rd end
if sd > 0 then why[#why + 1] = "Shred: " .. sd end
if bd > 0 then why[#why + 1] = "Breaching: " .. bd end
if cc > 0 then why[#why + 1] = "Concussive: " .. cc end
if seq.poisoned then why[#why + 1] = string.format("%s: %d re-rolled", seq.poisoned.name, seq.poisoned.n) end
if seq.adapted then why[#why + 1] = string.format("%s: %d re-rolled", seq.adapted.name, seq.adapted.n) end
local rr = TRAIT_RULES.rerollSaid("wound", plan.reroll, seq.rrMade)
if rr then why[#why + 1] = rr end
ACTIVATION.sayAttack(seq.blazed and "WOUND ROLLS (Blaze)" or "WOUND ROLLS", what, body, total > 0 and UP or MOD,
digital, why)
local roll = { title = title, mod = mod, modInk = modInk, kinds = kinds, faces = faces, hls = hls, tags = next(fx) and fx or nil,
half = next(half) and half or nil, sum = "∑" .. total, sumInk = total > 0 and UP or MOD }
if seq.shown then ACTIVATION.joinRolls(seq.shown, roll) end
seq.shown = roll
ACTIVATION.showDice(roll)
onWoundsRolled(player, { plan = plan, plans = list, faces = faces, need = ACTIVATION.planNeed(plan), wounds = n,
total = total, round = seq.blazed and 2 or 1, blaze = #gen, digital = digital })
__nqs_mundane_bus.try(function()
local targets, prec = nil, 0
if #list > 1 then
targets = {}
for k, q in ipairs(list) do targets[k] = tostring(q.target or "?") end
end
for _, x in ipairs(trig) do if x.precision then prec = prec + 1 end end
local rem = seq.remote
local id = rem and __nqs_mundane_bus.attackId(rem.seq, rem.from) or __nqs_mundane_bus.attackId(seq.attackSeq)
local wn = tostring(plan.weapon or seq.weapon or "Weapon")
__nqs_mundane_bus.send({
kind = "roll", action = "wound roll, " .. wn, label = seq.blazed and "Wound (Blaze)" or "Wound",
fighter = rem and plan.by and tostring(plan.by) or nil, guid = rem and rem.from or nil,
dice = __nqs_mundane_bus.diceArray(faces, "D6"),
direction = "gte", weapon = wn, target = ACTIVATION.planNeed(plan),
outcome = { passed = n > 0, wounds = n, rending = rd > 0 and rd or nil, breaching = bd > 0 and bd or nil,
shred = sd > 0 and sd or nil, concussive = cc > 0 and cc or nil,
blaze = #gen > 0 and #gen or nil, precision = prec > 0 and prec or nil,
shock = sh > 0 and sh or nil, triggers = #trig > 0 and trig or nil },
strength = plan.s, ap = plan.ap, lethality = plan.l,
target_fighter = tostring(plan.target or "?"), targets = targets,
blaze_round = seq.blazed and true or nil,
attack_id = id, group = id, by = player,
})
end)
if #gen > 0 then
ACTIVATION.later(roll, function() ACTIVATION.blazeRound(seq, gen, total, per, player) end)
else
ACTIVATION.toSaves(seq, per, player, roll)
end
end
if thrown == 0 then landed({}, false) return seq end
seq.poisoned = nil
local poison = not seq.remote and SKILL.with("toxinReroll")[1] or nil
local function again(got)
local low, out, j = poison and tonumber(poison.toxinReroll), {}, 0
for _, d in ipairs(dice) do
if not d.auto then
j = j + 1
if low and tonumber(plans[d.plan].toxin) and (got[j] or 1) <= low then out[#out + 1] = j end
end
end
return out
end
seq.rrMade = nil
local how = plan.reroll
local thrownPlan = {}
for _, d in ipairs(dice) do
if not d.auto then thrownPlan[#thrownPlan + 1] = plans[d.plan] end
end
local own = not seq.remote and seq.attackSeq and ACTIVATION.seqs[seq.attackSeq] or nil
local function redo(idx, got, digital, label, go)
local again, read, faces, hls, j = {}, {}, {}, {}, 0
for _, k in ipairs(idx) do again[k] = true end
for i, d in ipairs(dice) do
if d.auto then faces[i] = 6
else
j = j + 1
faces[i] = got[j] or 1
if again[j] then
hls[i] = COL.valueMod
read[#read + 1] = (#list > 1 and tostring(plans[d.plan].target or "?") .. " " or "") .. faces[i]
end
end
end
local held = { title = title, mod = mod, modInk = modInk, kinds = kinds, faces = faces, hls = hls }
if seq.shown then ACTIVATION.joinRolls(seq.shown, held) end
ACTIVATION.rerollShow({ verb = seq.blazed and "WOUND ROLLS (Blaze)" or "WOUND ROLLS", what = what, body = "",
read = read, label = label, digital = digital, n = #idx,
color = colorOf(player), title = title, mod = mod, modInk = modInk, held = held },
function(again2, digital2)
for k, i in ipairs(idx) do got[i] = again2[k] or 1 end
go(got, digital or digital2)
end)
end
seq.adapted = nil
local function forced(got, digital, skip)
local idx = {}
for j, f in ipairs(got) do
local q = thrownPlan[j]
if q and q.toxinWound and tonumber(q.toxin) and not (skip or {})[j] and woundsOn(f, q) then idx[#idx + 1] = j end
end
if #idx == 0 then return landed(got, digital) end
local name = tostring(thrownPlan[idx[1]].toxinWound)
seq.adapted = { name = name, n = #idx }
redo(idx, got, digital, name .. ": must re-roll", landed)
end
local function byHand(got, digital, skip)
if not how or (how == "once" and (seq.rrUsed or (own and own.rrUsed))) then return forced(got, digital, skip) end
local idx = ACTIVATION.rerollPick(how, got, function(f, j) return not woundsOn(f, thrownPlan[j]) end, nil, skip)
if #idx == 0 then return forced(got, digital, skip) end
seq.rrMade = true
if how == "once" then
seq.rrUsed = true
if own then own.rrUsed = true end
if seq.remote and seq.remote.from then
local ok, obj = pcall(function() return getObjectFromGUID(seq.remote.from) end)
if ok and obj then ACTIVATION.ask(obj, "rerollUsed", { token = seq.remote.seq }) end
end
end
local done = {}
for j in pairs(skip or {}) do done[j] = true end
for _, j in ipairs(idx) do done[j] = true end
redo(idx, got, digital, TRAIT_RULES.rerollSaid("wound", how, true), function(g, d) forced(g, d, done) end)
end
ACTIVATION.rolling(title, mod, modInk)
throwDice(thrown, colorOf(player), function(faces, digital)
local redo = again(faces)
if #redo == 0 then return byHand(faces, digital) end
seq.poisoned = { name = poison.name, n = #redo }
throwDice(#redo, colorOf(player), function(more, digital2)
local skip = {}
for k, j in ipairs(redo) do faces[j], skip[j] = more[k] or faces[j], true end
byHand(faces, digital or digital2, skip)
end, "d6", title)
end, "d6", title)
return seq
end
function ACTIVATION.blazeRound(seq, gen, total, per, player)
local again = { plans = seq.plans, blazed = true, total = total, per = per, weapon = seq.weapon, dice = {},
hurt = seq.hurt, conc = seq.conc, shown = seq.shown, attackSeq = seq.attackSeq,
remote = seq.remote, rrUsed = seq.rrUsed }
for _, k in ipairs(gen) do again.dice[#again.dice + 1] = { plan = k, blazed = true } end
return ACTIVATION.woundRoll(again, player)
end
function ACTIVATION.joinRolls(a, b)
local out = { faces = {}, kinds = {}, hls = {}, tags = {}, half = {} }
local skip = math.max(0, #(a.faces or {}) + #(b.faces or {}) - ACTIVATION.MAX_SHOWN)
for _, r in ipairs({ a, b }) do
for i, f in ipairs(r.faces or {}) do
if r ~= a or i > skip then
local k = #out.faces + 1
out.faces[k] = f
out.kinds[k] = r.kinds and r.kinds[i] or r.kind or "d6"
out.hls[k] = r.hls and r.hls[i] or r.hl
out.tags[k] = r.tags and r.tags[i] or nil
out.half[k] = r.half and r.half[i] or nil
end
end
end
b.faces, b.kinds, b.hls = out.faces, out.kinds, out.hls
b.tags, b.half = next(out.tags) and out.tags or nil, next(out.half) and out.half or nil
return b
end
function rerollUsed(t)
local s = ACTIVATION.seqs[tonumber(type(t) == "table" and t.token or t) or 0]
if s then s.rrUsed = true end
end
function rollWounds(plan, player)
if type(plan) ~= "table" then return nil end
local hits = clamp(math.floor(tonumber(plan.hits) or 0), 0, ACTIVATION.MAX_SHOWN)
local s, t, toxin = tonumber(plan.s), tonumber(plan.t), tonumber(plan.toxin)
if hits < 1 or not (toxin or (s and t)) then return nil end
local auto = clamp(math.floor(tonumber(plan.auto) or 0), 0, hits)
local dice = {}
for k = 1, hits do dice[k] = { plan = 1, auto = k <= auto or nil } end
ACTIVATION.woundRoll({ plans = { plan }, dice = dice, blaze = tonumber(plan.blaze), weapon = plan.weapon }, player)
return plan
end
function ACTIVATION.gravityOut(seq, dice, player)
local per = {}
for _, d in ipairs(dice) do per[d.plan] = (per[d.plan] or 0) + 1 end
for k, n in pairs(per) do
local plan = seq.plans[k]
local ok, obj = pcall(function() return plan.guid and getObjectFromGUID(plan.guid) end)
if ok and obj then
local t = {}
for key, v in pairs(plan) do t[key] = v end
t.hits, t.seq, t.color = n, seq.attackSeq, colorOf(player)
if ACTIVATION.seqWait(seq.attackSeq, obj) then ACTIVATION.ask(obj, "blastWound", t) end
end
end
ACTIVATION.partDone(seq)
return true
end
function blastWound(t)
if type(t) ~= "table" then return false end
local remote = { seq = t.seq, from = t.from }
if fighter.outOfAction then ACTIVATION.seqEnd(remote) return false end
ACTIVATION.seqJoin(remote)
if t.graviton then return ACTIVATION.gravityCheck(t, remote) end
local hits = clamp(math.floor(tonumber(t.hits) or 1), 1, ACTIVATION.MAX_SHOWN)
local auto = clamp(math.floor(tonumber(t.auto) or 0), 0, hits)
local dice = {}
for k = 1, hits do dice[k] = { plan = 1, auto = k <= auto or nil } end
return ACTIVATION.woundRoll({ plans = { t }, dice = dice, blaze = tonumber(t.blaze), weapon = t.weapon,
remote = remote }, t.color) ~= nil
end
function ACTIVATION.gravityCheck(t, remote)
local from = ACTIVATION.fromText(t)
local hits = clamp(math.floor(tonumber(t.hits) or 1), 1, ACTIVATION.MAX_SHOWN)
local function wounded(roll)
local list = {}
for i = 1, hits do list[i] = { ap = 0, l = t.l, dmg = t.dmg, graviton = true } end
ACTIVATION.later(roll, function()
takeSaves({ wounds = hits, list = list, ap = 0, l = t.l, dmg = t.dmg, seq = t.seq, from = t.from,
by = t.by, weapon = t.weapon, color = t.color, knockback = t.knock, area = t.area })
end)
end
local test = ACTIVATION.rollTest("S", t.color, { why = "Graviton Pulse", done = function(res, roll)
if res.passed then
chat(string.format("%s withstands %s", fighter.name, from), rgbOf(COL.valueUp))
ACTIVATION.later(roll, function() ACTIVATION.seqEnd(remote) end)
else
chat(string.format("%s is crushed by %s -- no armour save", fighter.name, from), rgbOf(COL.valueMod))
wounded(roll)
end
end })
if not test then wounded(nil) end
return true
end
function ACTIVATION.partDone(seq)
if seq.remote then return ACTIVATION.seqEnd(seq.remote) end
ACTIVATION.seqDone(seq.attackSeq)
end
function ACTIVATION.toSaves(seq, per, player, roll)
local plans, keys = seq.plans or {}, {}
local remote, sent = seq.remote, false
for k in pairs(plans) do keys[#keys + 1] = k end
table.sort(keys)
for _, k in ipairs(keys) do
local plan, n = plans[k], math.floor(tonumber((per or {})[k]) or 0)
local conc = (seq.conc or {})[k] or 0
local told = (n > 0 or conc > 0) and plan.guid
if plan.knock and plan.guid and not told then
local okK, aim = pcall(function() return getObjectFromGUID(plan.guid) end)
if okK and aim then
if not remote then ACTIVATION.seqWait(seq.attackSeq, aim) end
ACTIVATION.knockAfter(aim, plan.knock, roll)
end
end
if told then
local list = {}
for i, h in ipairs((seq.hurt or {})[k] or {}) do
list[i] = { ap = (tonumber(plan.ap) or 0) + (h.rend and 1 or 0),
l = (tonumber(plan.l) or 0) + (h.shred and 1 or 0), dmg = plan.dmg,
precise = h.precise, rend = h.rend, shred = h.shred, breach = h.breach }
end
local ok, obj = pcall(function() return getObjectFromGUID(plan.guid) end)
if ok and obj then
if not remote then ACTIVATION.seqWait(seq.attackSeq, obj) end
sent = true
ACTIVATION.ask(obj, "takeSaves", { wounds = n, list = list, ap = plan.ap, l = plan.l,
seq = remote and remote.seq or seq.attackSeq,
dmg = plan.dmg, cover = plan.cover, coverBy = plan.coverBy, gas = plan.gas, web = plan.web,
concussion = conc > 0 and conc or nil, radphage = (plan.rad and n > 0) or nil,
knockback = plan.knock, weapon = plan.weapon, by = plan.by, from = plan.from, area = plan.area,
close = plan.close, chems = plan.chems, deadly = plan.deadly,
coverLess = plan.coverLess, coverLessBy = plan.coverLessBy, friendlyBlast = plan.friendlyBlast,
fight = plan.fight, color = colorOf(player) })
end
end
end
if not remote then ACTIVATION.seqDone(seq.attackSeq)
elseif not sent then ACTIVATION.seqEnd(remote) end
end
function attackOver(t)
ACTIVATION.seqDone(tonumber(type(t) == "table" and t.token or t))
end
function seqClosed(t)
if type(t) ~= "table" then return end
ACTIVATION.targeted[tostring(t.from) .. ":" .. tostring(t.seq)] = nil
ACTIVATION.juggEnd(t)
ACTIVATION.toxicEnd(t)
end
ACTIVATION.toxic = {}
function ACTIVATION.toxicNote(t, n)
n = math.floor(tonumber(n) or 0)
if n < 1 or #SKILL.with("toxicBlood") == 0 then return end
local okS, mine = pcall(function() return self.getGUID() end)
local color = t.color
if t.seq and t.from and not (okS and t.from == mine) then
local id = tostring(t.from) .. ":" .. tostring(t.seq)
local x = ACTIVATION.toxic[id] or { n = 0, color = color }
x.n = x.n + n
ACTIVATION.toxic[id] = x
elseif t.seq and ACTIVATION.seqs[t.seq] then
local id = "own:" .. tostring(t.seq)
local x = ACTIVATION.toxic[id]
if not x then
x = { n = 0, color = color }
ACTIVATION.toxic[id] = x
ACTIVATION.onClose(t.seq, function()
ACTIVATION.toxic[id] = nil
ACTIVATION.seqDone(t.seq)
ACTIVATION.later(ACTIVATION.roll, function() ACTIVATION.toxicBlood(x.n, x.color) end)
end)
end
x.n = x.n + n
else
ACTIVATION.later(ACTIVATION.roll, function() ACTIVATION.toxicBlood(n, color) end)
end
end
function ACTIVATION.toxicEnd(t)
local id = tostring(t.from) .. ":" .. tostring(t.seq)
local x = ACTIVATION.toxic[id]
if not x then return end
ACTIVATION.toxic[id] = nil
ACTIVATION.later(ACTIVATION.roll, function() ACTIVATION.toxicBlood(x.n, x.color) end)
end
function takeSaves(t)
if type(t) ~= "table" or fighter.outOfAction then ACTIVATION.seqEnd(t) return false end
ACTIVATION.seqJoin(t)
ACTIVATION.petCheck(false)
local shown = ACTIVATION.roll and not ACTIVATION.roll.rolling and ACTIVATION.roll or nil
local from = ACTIVATION.fromText(t)
local function struck()
local conc = math.floor(tonumber(t.concussion) or 0)
if conc > 0 then
ACTIVATION.timedCondition("concussion", conc, nil, from, CFG.knockConcStack == false and 1 or nil)
end
if t.radphage then
local before = conditionCount("radphage")
if (setCondition("radphage", true) or 0) > before then
chat(string.format("%s gains Radphage from %s", fighter.name, from), rgbOf(COL.valueMod))
end
end
end
local n = clamp(math.floor(tonumber(t.wounds) or 0), 0, ACTIVATION.MAX_SHOWN)
local sv, none = ACTIVATION.saveOf(t)
local inv = ACTIVATION.invOf(t)
local cover = tonumber(t.cover)
local precise = n >= 1 and ACTIVATION.noArmour(t, 1) or nil
for i = 2, n do precise = precise and ACTIVATION.noArmour(t, i) and precise or nil end
if precise then sv, none, cover = nil, nil, nil end
local by = cover and t.coverBy and tostring(t.coverBy) or nil
local less, lessBy = 0, nil
if cover then less, lessBy = ACTIVATION.coverLess(t) end
if n >= 1 and cover and (cover > 0 or by or less > 0) and sv then
local ok, obj = pcall(function() return t.from and getObjectFromGUID(t.from) end)
local extra, extraBy = ACTIVATION.coverExtra()
local q = { test = "question", cover = true, keep = true, pair = true, value = 0,
coverBy = by, title = "Save: Cover Bonus", obj = ok and obj or nil, ink = rgbOf(COL.valueMod),
extra = extra > 0 and extra or nil, extraBy = extraBy, less = less > 0 and less or nil }
q.done = function(yes, _, who)
if not yes then
chat(string.format("%s - %s called off: no saves", fighter.name, from))
t.calledOff = true
ACTIVATION.seqEnd(t)
return
end
struck()
if q.extra and q.value > 0 then t.coverPlus = q.extraBy end
if q.less then t.coverMinus = lessBy end
ACTIVATION.rollSaves(t, q.value, who or t.color)
end
ACTIVATION.later(shown, function()
if ACTIVATION.roll and not ACTIVATION.roll.rolling then ACTIVATION.hideDice() end
ACTIVATION.openCheck(q)
end)
return "asked"
end
struck()
if n < 1 then
ACTIVATION.knockSelf(t)
return false
end
if not (sv or inv) or (none and not inv and not (cover and cover > 0)) then
chat(string.format("%s has no save against %s%s -- %d Wound%s go%s through", fighter.name, from,
precise and " (" .. precise .. ")" or "", n, n == 1 and "" or "s", n == 1 and "es" or ""), rgbOf(COL.valueMod))
local all = {}
for i = 1, n do all[i] = ACTIVATION.wound(t, i) end
onSavesRolled(t.color, { wounds = n, saved = 0, through = n, faces = {}, by = t.by, weapon = t.weapon })
ACTIVATION.damage(t, all, shown, t.color)
return 0
end
Wait.time(function() ACTIVATION.rollSaves(t, 0, t.color) end, CFG.dicePause or CFG.diceShow)
return true
end
function ACTIVATION.fromText(t)
return string.format("%s's %s", tostring(t.by or "?"), tostring(t.weapon or "weapon"))
end
function ACTIVATION.knockSelf(t, roll)
local kb = type(t) == "table" and t.knockback
if type(kb) ~= "table" then return ACTIVATION.seqEnd(t) end
kb.chemFrom = t
local function go() knockback(kb) end
if roll then return ACTIVATION.later(roll, go, CFG.diceShow) end
Wait.time(go, CFG.diceShow)
end
function ACTIVATION.wound(t, i)
return (type(t.list) == "table" and t.list[i]) or { ap = t.ap, l = t.l, dmg = t.dmg }
end
function ACTIVATION.noArmour(t, i)
local w = ACTIVATION.wound(t, i)
return w.precise and "Precision Shot" or w.breach and "Breaching" or w.graviton and "Graviton Pulse" or nil
end
function ACTIVATION.saveCtx(t)
local kind = t.close == true and "close" or t.close == false and "ranged" or nil
return TRAIT_RULES.saveContext(kind)
end
function ACTIVATION.saveOf(t)
if t.gas or t.web then return nil end
local sv = statNumber("Sv", ACTIVATION.saveCtx(t))
if sv then return sv end
return 7, true
end
function ACTIVATION.invOf(t)
local v, it = STAT.inv()
local function better(field)
for _, g in ipairs(SKILL.with(field)) do
local n = tonumber(g[field])
if n and not (v and v < n) then v, it = n, g end
end
end
if t.gas then better("gasInv") end
if t.close then better("meleeInv") end
local crew = t.friendlyBlast and ACTIVATION.gangRule("wreckingCrew")
local n = crew and tonumber(crew.blastInv)
if n and not (v and v <= n) then
local name = tostring(crew.type or "")
local at = name:find(":", 1, true)
v, it = n, { name = at and trimText(name:sub(at + 1)) or name }
end
return v, it
end
function ACTIVATION.coverLess(t)
local n, by = math.max(0, math.floor(tonumber(t.coverLess) or 0)), t.coverLessBy
for _, it in ipairs(SKILL.with("coverLess")) do
local v = math.floor(tonumber(it.coverLess) or 0)
if v > n then n, by = v, it.name end
end
return n, by and tostring(by) or nil
end
function ACTIVATION.apProof(name)
local low = " " .. tostring(name or ""):lower()
for _, it in ipairs(SKILL.with("noAp")) do
for _, word in ipairs(type(it.noAp) == "table" and it.noAp or { it.noAp }) do
if low:find("[^%a]" .. tostring(word):lower():gsub("%p", "%%%0")) then return it.name end
end
end
return nil
end
function ACTIVATION.rollSaves(t, cover, player)
if fighter.outOfAction then ACTIVATION.seqEnd(t) return nil end
local n = clamp(math.floor(tonumber(t.wounds) or 0), 0, ACTIVATION.MAX_SHOWN)
if n < 1 then ACTIVATION.seqEnd(t) return nil end
cover = tonumber(cover) or 0
local sv, none = ACTIVATION.saveOf(t)
local proof = ACTIVATION.apProof(t.weapon)
local function apOf(i) return proof and 0 or math.max(0, math.floor(tonumber(ACTIVATION.wound(t, i).ap) or 0)) end
local function precise(i) return ACTIVATION.noArmour(t, i) end
local function needOf(i) return sv and not precise(i) and sv + apOf(i) - cover or nil end
local function invFor(need)
local v, it = ACTIVATION.invOf(t)
if v and not (need and need <= v) then return v, it end
return nil
end
local function needText(k, inv) return string.format(inv and "Inv %d+" or "%d+", k) end
local parts, seen, v0 = {}, {}, nil
for i = 1, n do
local k = needOf(i)
local v = invFor(k)
if k and not seen[k] and not (none and cover <= 0 and v) then seen[k], parts[#parts + 1] = true, needText(k) end
v0 = v0 or v
end
if v0 then parts[#parts + 1] = needText(v0, true) end
local title = "Save Roll (" .. (#parts > 0 and table.concat(parts, ", ") or "no save") .. ")"
local UP, MOD = COL.valueUp, COL.valueMod
local function landed(faces, digital, charm)
local hls, read, saved, burnt, mixed, failed = {}, {}, 0, nil, false, {}
local first, half = nil, {}
for i, f in ipairs(faces) do
local need = needOf(i)
local wd = ACTIVATION.wound(t, i)
half[i] = wd.precise and "precise" or wd.breach and "breach" or wd.rend and "rend" or wd.shred and "shred" or nil
local v, it = invFor(need)
local k = v or need
local ok = k ~= nil and f > CFG.saveFails and f >= k
if ok then saved = saved + 1 else failed[#failed + 1] = ACTIVATION.wound(t, i) end
hls[i] = ok and (v and COL.diceInv or UP) or (f <= CFG.saveFails and COL.diceOut or MOD)
local mark = v and needText(v, true) or need and needText(need)
or precise(i) or "no save"
first = first or mark
mixed = mixed or mark ~= first
read[i] = { f = f, mark = mark }
if v and it.burns and f == 1 and not burnt then
burnt = it
fighter.burnt = fighter.burnt or {}
fighter.burnt[it.key] = true
read[i].mark = mark .. ", burns out"
mixed = true
end
end
local through = #faces - saved
local each = {}
for i, r in ipairs(read) do each[i] = mixed and string.format("%d (%s)", r.f, r.mark) or tostring(r.f) end
local ap = apOf(1)
local aps, needs, apText, seenAp = {}, {}, {}, {}
for i = 1, #faces do
aps[i], needs[i] = apOf(i), needOf(i)
if aps[i] > 0 and not seenAp[aps[i]] then seenAp[aps[i]], apText[#apText + 1] = true, tostring(aps[i]) end
end
local some, all = false, true
for i = 1, #faces do some, all = some or precise(i) or false, all and precise(i) or false end
local mods = {}
if not all then
if #apText > 0 and not proof then mods[#mods + 1] = "AP -" .. table.concat(apText, "/-") end
if cover > 0 then mods[#mods + 1] = "Cover +" .. cover end
end
local head = (not all and sv and not none) and string.format("Sv%d+", sv) or "no Sv"
local one = needOf(1)
if #mods > 0 then
head = head .. " w. " .. table.concat(mods, ", ") .. (one and not mixed and " = " .. needText(one) or "")
end
local invItem = select(2, ACTIVATION.invOf(t))
if v0 or burnt then head = head .. " / " .. needText(tonumber((burnt or {}).inv) or v0, true) end
local why = {}
if not all and sv and not none then STAT.why("Sv", ACTIVATION.saveCtx(t), why) end
if t.gas then why[#why + 1] = "Gas" elseif t.web then why[#why + 1] = "Web" end
local said = {}
for i = 1, #faces do
local r = precise(i)
if r and not said[r] then said[r], why[#why + 1] = true, r end
end
if proof and not all then why[#why + 1] = proof .. ": AP ignored" end
if charm then why[#why + 1] = charm end
if t.coverPlus and cover > 0 and not all then why[#why + 1] = tostring(t.coverPlus) end
if t.coverMinus and not all then why[#why + 1] = tostring(t.coverMinus) .. ": less cover" end
local by = burnt or (v0 and invItem)
if by then why[#why + 1] = by.name end
local byInv = not mixed and first and first:find("^Inv") and not all and sv and not none
local body = table.concat(each, ", ") .. (byInv and " (" .. first .. ")" or "")
.. " = " .. (through == 0 and "Saved" or string.format("∑%d Wound%s through", through, through == 1 and "" or "s"))
ACTIVATION.sayAttack("SAVE ROLLS", tostring(t.weapon or "Weapon") .. ": " .. head, body,
through == 0 and UP or MOD, digital, why)
if burnt then
chat(string.format("%s's %s burns out -- no invulnerable save for the rest of the battle",
fighter.name, burnt.name), rgbOf(MOD))
SKILL.drawBurnt()
ui.drawStats()
end
local kinds = {}
for i = 1, #faces do kinds[i] = "d6" end
ACTIVATION.showDice{ title = title, kinds = kinds, faces = faces, hls = hls, half = next(half) and half or nil,
sum = through == 0 and "Saved" or "∑" .. through, sumInk = through == 0 and UP or MOD }
local shown = ACTIVATION.roll
onSavesRolled(player, { wounds = #faces, saved = saved, through = through, faces = faces, need = needOf(1),
needs = needs, aps = aps,
inv = v0, cover = cover, ap = ap, burnt = burnt and burnt.name or nil,
precise = some or nil,
by = t.by, weapon = t.weapon, digital = digital })
__nqs_mundane_bus.try(function()
local sources, thru = {}, nil
if not all and sv and not none then STAT.why("Sv", ACTIVATION.saveCtx(t), sources) end
if cover > 0 and not all then sources[#sources + 1] = "Cover" end
if by and by.name then sources[#sources + 1] = tostring(by.name) end
if proof and not all then sources[#sources + 1] = tostring(proof) end
for k = 1, #faces do thru = thru or precise(k) end
local id = __nqs_mundane_bus.attackId(t.seq, t.from)
__nqs_mundane_bus.send({
kind = "roll", action = "save", label = "Save",
dice = __nqs_mundane_bus.diceArray(faces, "D6"),
direction = "gte",
weapon = tostring(t.weapon or "Weapon"),
target = needOf(1), needs = needs, aps = aps,
outcome = { passed = through == 0, saved = saved, through = through },
saved = saved, through = through, cover = cover, ap = ap,
inv = v0,
burnt = burnt and burnt.name or nil,
sources = #sources > 0 and sources or nil,
removed_by = thru, gas = t.gas and true or nil, web = t.web and true or nil,
attack_id = id, group = id,
attacker = t.by and tostring(t.by) or nil,
by = player,
})
end)
ACTIVATION.damage(t, failed, shown, player)
end
ACTIVATION.rolling(title)
throwDice(n, colorOf(player), function(faces, digital)
ACTIVATION.charmed(faces, function(i, f)
local need = needOf(i)
local k = invFor(need) or need
return k ~= nil and f > CFG.saveFails and f >= k
end, player, title, function(out, again, charm) landed(out, digital or again, charm) end)
end, "d6", title)
return true
end
function ACTIVATION.damage(t, failed, roll, player)
if fighter.outOfAction then return ACTIVATION.seqEnd(t) end
if #failed == 0 then return ACTIVATION.knockSelf(t, roll) end
if not (t.web or t.dodged or t.area) and #SKILL.with("dodge") > 0 and fighter.wounds.current > 0 then
return ACTIVATION.dodge(t, failed, roll, player)
end
local from = ACTIVATION.fromText(t)
if t.web then
if fighter.wounds.current > 0 then ACTIVATION.toxicNote(t, #failed) end
ACTIVATION.timedCondition("webbed", 1, "S", from)
onDamaged(player, { lost = 0, injury = 0, webbed = true, by = t.by, weapon = t.weapon })
return ACTIVATION.knockSelf(t, roll)
end
ACTIVATION.juggWounded(t)
local bio = ACTIVATION.bioBooster()
local lost, inj, was, boosted, pair = 0, 0, fighter.wounds.current, nil, false
local toxic = 0
local pools = {}
local scar, scarred = SKILL.with("scarTissue")[1], false
for _, w in ipairs(failed) do
local d = math.max(0, math.floor(tonumber(w.dmg) or 1))
local l = math.max(0, math.floor(tonumber(w.l) or 0))
local cut = scar and l > 1
if cut then l = math.max(1, l - math.max(0, math.floor(tonumber(scar.scarTissue) or 1))) end
local cur = fighter.wounds.current
if cur > 0 then
toxic = toxic + 1
local now = math.max(0, cur - d)
lost = lost + cur - now
if now ~= cur then setWounds(now) end
if now == 0 then
if bio and not boosted then
boosted = bio
local less = math.max(0, l - (tonumber(bio.bioBooster) or 1))
pair, l = l > 0 and less == 0, less
end
inj, scarred = inj + l, scarred or cut
if l > 0 then pools[#pools + 1] = l end
end
else
inj, scarred = inj + l, scarred or cut
if l > 0 then pools[#pools + 1] = l end
end
end
if boosted then
fighter.burnt = fighter.burnt or {}
fighter.burnt[boosted.key] = true
SKILL.drawBurnt()
end
local left = fighter.wounds.current
local msg = lost > 0
and string.format("%s loses %d wound%s to %s -- %d left", fighter.name, lost, lost == 1 and "" or "s", from, left)
or string.format("%s %s %s", fighter.name, was == 0 and "is already at 0 wounds --" or "loses no wounds to", from)
if scarred then
msg = msg .. string.format(", %s: Lethality %d less", scar.name, math.floor(tonumber(scar.scarTissue) or 1))
end
if boosted then
msg = msg .. string.format(", %s: Lethality %d less", boosted.name, tonumber(boosted.bioBooster) or 1)
.. (pair and " -- 2 Injury dice, the better kept" or "")
end
if inj > 0 then msg = msg .. string.format(", %d %sInjury dice", inj, pair and "more " or "") end
chat(msg, rgbOf(COL.valueMod))
ACTIVATION.toxicNote(t, toxic)
onDamaged(player, { lost = lost, wounds = left, injury = inj, bio = boosted and boosted.name or nil, by = t.by,
weapon = t.weapon })
if inj > 0 or pair then t.injured = true end
local function rest(r)
if inj < 1 then return ACTIVATION.knockSelf(t, r) end
ACTIVATION.later(r, function()
ACTIVATION.injure(inj, from, player, { weapon = t.weapon, done = function(r2) ACTIVATION.knockSelf(t, r2) end,
ended = function() ACTIVATION.seqEnd(t) end, back = t.fight and t or nil,
attack_id = __nqs_mundane_bus.attackId(t.seq, t.from),
pools = pools, first = pair and 2 or 1,
of = #pools + (pair and 1 or 0),
attack = t })
end)
end
if pair then
ACTIVATION.later(roll, function()
ACTIVATION.injure(2, from, player, { weapon = t.weapon, best = boosted.name, done = rest,
ended = function() ACTIVATION.seqEnd(t) end, back = t.fight and t or nil,
attack_id = __nqs_mundane_bus.attackId(t.seq, t.from),
pools = { 2 }, first = 1, of = #pools + 1,
attack = t })
end)
else
rest(roll)
end
end
function ACTIVATION.dodge(t, failed, roll, player)
local need = 7
for _, it in ipairs(SKILL.with("dodge")) do need = math.min(need, math.floor(tonumber(it.dodge) or 6)) end
local title = string.format("Dodge (%d+)", need)
ACTIVATION.later(roll, function()
if fighter.outOfAction then return ACTIVATION.seqEnd(t) end
ACTIVATION.rolling(title)
throwDice(#failed, colorOf(player), function(faces, digital)
local cur, hls, read, through, dodged = fighter.wounds.current, {}, {}, {}, 0
local id = __nqs_mundane_bus.attackId(t.seq, t.from)
for i, f in ipairs(faces) do
local w = failed[i]
read[i] = tostring(f)
local wasted = cur <= 0
if cur <= 0 then
hls[i], through[#through + 1] = COL.diceWasted, w
elseif f >= need then
hls[i], dodged = COL.valueUp, dodged + 1
else
hls[i], through[#through + 1] = COL.valueMod, w
cur = cur - math.max(0, math.floor(tonumber(w.dmg) or 1))
end
__nqs_mundane_bus.send({
kind = "roll", action = "dodge", label = "Dodge",
wound = i,
dice = __nqs_mundane_bus.diceArray({ f }, "D6"), direction = "gte", target = need,
weapon = t.weapon and tostring(t.weapon) or nil,
outcome = { passed = not wasted and f >= need, wasted = wasted or nil },
attack_id = id, group = id, attacker = t.by and tostring(t.by) or nil, by = player,
})
end
local UP, MOD = COL.valueUp, COL.valueMod
ACTIVATION.sayAttack("DODGE ROLLS", tostring(t.weapon or "Weapon"),
table.concat(read, ", ") .. " = " .. (dodged > 0 and string.format("%d Dodged", dodged) or "none Dodged"),
dodged > 0 and UP or MOD, digital)
local kinds = {}
for i = 1, #faces do kinds[i] = "d6" end
ACTIVATION.showDice{ title = title, kinds = kinds, faces = faces, hls = hls,
sum = dodged > 0 and "∑" .. dodged or "∑0", sumInk = dodged > 0 and UP or MOD }
t.dodged = true
ACTIVATION.damage(t, through, ACTIVATION.roll, player)
end, "d6", title)
end)
end
function ACTIVATION.bioBooster()
for _, it in ipairs(SKILL.with("bioBooster")) do
if not (fighter.burnt or {})[it.key] then return it end
end
return nil
end
function ACTIVATION.injure(n, from, player, o)
o = o or {}
local function ended() if o.ended then o.ended() end end
if fighter.outOfAction then return ended() end
n = clamp(math.floor(tonumber(n) or 0), 0, ACTIVATION.MAX_SHOWN)
if n < 1 then return ended() end
local color = colorOf(player)
local title = ACTIVATION.rollName("injury", n)
local read = nil
ACTIVATION.rolling(title)
throwDice(n, color, function(faces, digital)
local t = o.attack
local i = t and t.deadly and not t.deadlyDone and not o.best and ACTIVATION.deadlyPick(faces) or nil
if not i then return read(faces, digital) end
t.deadlyDone = true
throwDice(1, color, function(again, digital2)
local was = ACTIVATION.INJURY[ACTIVATION.INJURY_DICE[faces[i]] or "serious"].short
faces[i] = again[1]
chat(string.format("%s - %s: %s re-rolled -> %s", fighter.name, tostring(t.deadly), was,
ACTIVATION.INJURY[ACTIVATION.INJURY_DICE[again[1]] or "serious"].short), rgbOf(COL.diceInjured))
read(faces, digital or digital2)
end, "injury", title)
end, "injury", title)
function read(faces, digital)
local R, count = ACTIVATION.INJURY, {}
local hard, eased = SKILL.with("ironHard")[1], nil
for i, f in ipairs(faces) do
local k = ACTIVATION.INJURY_DICE[f] or "serious"
if hard and not eased and (k == "serious" or k == "out") then k, eased = "injured", R[k].short end
count[k] = (count[k] or 0) + 1
end
local worst = nil
local order = o.best and { "injured", "serious", "out" } or { "out", "serious", "injured" }
for _, k in ipairs(order) do worst = worst or (count[k] and k) end
local notes = {}
if o.best then notes[#notes + 1] = tostring(o.best) .. ": the better kept" end
if eased then notes[#notes + 1] = string.format("%s: %s counts as Inj", hard.name, eased) end
if not o.best and #faces > 1 then notes[#notes + 1] = "the attacker's pick: the worst for " .. fighter.name end
chat(string.format("%s - INJURY ROLLS - %s: %s%s%s", fighter.name, tostring(o.weapon or from),
ACTIVATION.injuryText(faces, worst), digital and " (rolled digitally)" or "",
#notes > 0 and " || (" .. table.concat(notes, ", ") .. ")" or ""), rgbOf(COL.diceInjured))
ACTIVATION.showDice{ title = title, kind = "injury", faces = faces, result = worst }
local shown = ACTIVATION.roll
__nqs_mundane_bus.try(function()
local id = o.attack_id
local pools = __nqs_mundane_bus.injuryPools(faces, o.pools,
function(f) return ACTIVATION.INJURY_DICE[f] end, o.best ~= nil)
local first, of = tonumber(o.first) or 1, tonumber(o.of) or #pools
if of < first + #pools - 1 then of = first + #pools - 1 end
for k, p in ipairs(pools) do
local dice = __nqs_mundane_bus.diceArray(p.faces, "INJURY")
if dice[p.used] then dice[p.used].used = true end
__nqs_mundane_bus.send({
kind = "roll",
action = o.weapon and ("injury roll, " .. tostring(o.weapon)) or "injury roll",
label = of > 1 and string.format("Injury, wound %d of %d", first + k - 1, of) or "Injury",
dice = dice,
weapon = o.weapon and tostring(o.weapon) or nil,
chooser = o.best and "victim" or id and "attacker" or "auto",
outcome = { result = p.result, applied = worst, out_of_action = (worst == "out") and true or false },
attack_id = id, group = id,
attacker = from and tostring(from) or nil,
by = color or player,
})
end
end)
if fighter.outOfAction then return ended() end
if worst == "out" and o.back then
ACTIVATION.fightBackAsk(o.back, "Injury dice from " .. from)
return ended()
elseif worst == "out" then
setOutOfAction{ value = true, why = "Injury dice from " .. from }
elseif worst == "serious" and fighter.status ~= "seriously_injured" then
setStatus("seriously_injured")
end
if o.done and not fighter.outOfAction then o.done(shown) else ended() end
end
end
function ACTIVATION.deadlyPick(faces)
local inj, ser = nil, nil
for i, f in ipairs(faces) do
local k = ACTIVATION.INJURY_DICE[f] or "serious"
if k == "out" then return nil end
if k == "injured" then inj = inj or i elseif k == "serious" then ser = ser or i end
end
return inj or (fighter.status == "seriously_injured" and ser) or nil
end
function ACTIVATION.chemAfter(t, go)
local c = type(t) == "table" and t.chems
if type(c) ~= "table" or t.calledOff then return false end
local from = ACTIVATION.fromText(t)
local b = ACTIVATION.back
local doomed = b and t.injured and t.from and b.from == t.from
if fighter.outOfAction or doomed then
if type(c.explode) == "table" and t.injured and t.from then
local ok, obj = pcall(function() return getObjectFromGUID(t.from) end)
local okS, mine = pcall(function() return self.getGUID() end)
local req = { seq = t.seq, profile = c.explode.profile, name = c.explode.name,
weapon = t.weapon, target = okS and mine or nil, color = t.color }
if ok and obj and fighter.outOfAction then ACTIVATION.ask(obj, "chemExplode", req)
elseif ok and obj then b.explode = { obj = obj, req = req } end
end
return false
end
local steps = {}
if type(c.injured) == "table" and t.injured then
steps[#steps + 1] = function(nxt)
local e = c.injured
ACTIVATION.rollTest(e.stat or "Wil", t.color, { why = e.name, done = function(test, roll)
if not test.passed and not fighter.outOfAction then
if (setCondition(e.condition, true) or 0) > 0 then
chat(string.format("%s gains %s from %s (%s)", fighter.name,
(CONDITIONS[indexOf(CONDITIONS, e.condition) or 0] or {}).label or tostring(e.condition), from, tostring(e.name)), rgbOf(COL.valueMod))
end
end
ACTIVATION.later(roll, nxt)
end })
end
end
local n = clamp(math.floor(tonumber(t.wounds) or 0), 0, ACTIVATION.MAX_SHOWN)
if type(c.wounded) == "table" and n > 0 then
steps[#steps + 1] = function(nxt) ACTIVATION.chemChecks(c.wounded, n, t, from, nxt) end
end
if #steps == 0 then return false end
local k = 0
local function step()
k = k + 1
if not steps[k] or fighter.outOfAction then return go() end
ACTIVATION.later(ACTIVATION.roll, function() steps[k](step) end)
end
step()
return true
end
function ACTIVATION.chemChecks(e, n, t, from, nxt)
local key = e.stat or "T"
local roll = STAT_ROLLS[key] or { dice = 1, under = true }
local target = statNumber(key)
if not target then return nxt() end
local per = math.max(1, roll.dice or 1)
local title = string.format("%s: %s (%d%s) x%d", tostring(e.name), STAT.NAMES[key] or key, target,
roll.under and "" or "+", n)
local rr = nil
for _, it in ipairs(SKILL.with("testReroll")) do
for _, k in ipairs(type(it.testReroll) == "table" and it.testReroll or {}) do if k == key then rr = rr or it end end
end
ACTIVATION.rolling(title)
local function landed(faces, digital, again)
local hls, read, failed, bad = {}, {}, 0, {}
for i = 1, n do
local sum = 0
for j = 1, per do sum = sum + (faces[(i - 1) * per + j] or 0) end
local ok = statTestPasses({ under = roll.under, target = target }, sum)
if not ok then failed, bad[#bad + 1] = failed + 1, i end
read[i] = tostring(sum)
for j = 1, per do hls[(i - 1) * per + j] = ok and COL.valueUp or COL.valueMod end
end
local kinds = {}
for i = 1, #faces do kinds[i] = "d6" end
if rr and not again and failed > 0 then
chat(string.format("%s - Check: %s (%d%s, %s) x%d: %s = %d failed, re-rolled (%s)%s", fighter.name, key, target,
roll.under and "" or "+", tostring(e.name), n, table.concat(read, ", "), failed, rr.name,
digital and " (rolled digitally)" or ""), rgbOf(COL.valueMod))
local held = { title = title, kinds = kinds, faces = faces, hls = hls }
ACTIVATION.showDice(held)
return ACTIVATION.later(held, function()
ACTIVATION.rolling(title)
throwDice(#bad * per, colorOf(t.color), function(more, digital2)
local now = {}
for i, f in ipairs(faces) do now[i] = f end
for k, i in ipairs(bad) do
for j = 1, per do now[(i - 1) * per + j] = more[(k - 1) * per + j] or now[(i - 1) * per + j] end
end
landed(now, digital or digital2, true)
end, "d6", title)
end)
end
chat(string.format("%s - Check: %s (%d%s, %s%s) x%d: %s = %s%s", fighter.name, key, target, roll.under and "" or "+",
tostring(e.name), again and ", " .. rr.name .. " re-rolled" or "", n, table.concat(read, ", "),
failed > 0 and (failed .. " failed") or "all passed",
digital and " (rolled digitally)" or ""), rgbOf(failed > 0 and COL.valueMod or COL.valueUp))
ACTIVATION.showDice{ title = title, kinds = kinds, faces = faces, hls = hls,
sum = failed > 0 and "✗" .. failed or "✓", sumInk = failed > 0 and COL.valueMod or COL.valueUp }
if failed > 0 and not fighter.outOfAction then
ACTIVATION.timedCondition(e.condition or "webbed", 1, "S", from .. " (" .. tostring(e.name) .. ")")
end
ACTIVATION.later(ACTIVATION.roll, nxt)
end
throwDice(n * per, colorOf(t.color), function(faces, digital) landed(faces, digital) end, "d6", title)
end
function ACTIVATION.timedCondition(key, n, test, from, cap)
local i = indexOf(CONDITIONS, key)
if not i then return 0 end
local label = CONDITIONS[i].label
local before = conditionCount(key)
local want = test and math.max(before, 1) or before + n
if cap and not test then want = math.max(before, math.min(want, cap)) end
local after = setCondition(key, want) or before
fighter.timed = fighter.timed or {}
if test then
if after < 1 then return 0 end
local has = false
for _, r in ipairs(fighter.timed) do has = has or (r.key == key and r.test ~= nil) end
if not has then table.insert(fighter.timed, { key = key, n = 1, test = test }) end
chat(string.format("%s is %s by %s -- no damage; a %s check at the end of their next activation frees them",
fighter.name, label, from, STAT.NAMES[test] or test), rgbOf(COL.valueMod))
else
local got = after - before
if got <= 0 and cap and after > 0 then
local has = false
for _, r in ipairs(fighter.timed) do has = has or (r.key == key and r.test == nil) end
if not has then table.insert(fighter.timed, { key = key, n = 1 }) end
chat(string.format("%s's %s is renewed by %s -- until the end of their next activation", fighter.name,
label, from), rgbOf(key == "concussion" and COL.diceConc or COL.valueMod))
return after
end
if got <= 0 then
if next(fighter.timed) == nil then fighter.timed = nil end
return 0
end
table.insert(fighter.timed, { key = key, n = got })
chat(string.format("%s gains %s%s from %s -- until the end of their next activation", fighter.name,
got > 1 and got .. "x " or "", label, from), rgbOf(key == "concussion" and COL.diceConc or COL.valueMod))
end
return after
end
function ACTIVATION.timedEnd(player)
local keep = {}
for _, r in ipairs(fighter.timed or {}) do
local i = indexOf(CONDITIONS, r.key)
local label = i and CONDITIONS[i].label or r.key
local has = conditionCount(r.key)
if r.test then
if has > 0 then
keep[#keep + 1] = r
ACTIVATION.rollTest(r.test, player, { why = label, done = function(test)
if not test.passed then
chat(string.format("%s stays %s", fighter.name, label), rgbOf(COL.valueMod))
return
end
for k, q in ipairs(fighter.timed or {}) do
if q == r then table.remove(fighter.timed, k) break end
end
if fighter.timed and next(fighter.timed) == nil then fighter.timed = nil end
setCondition(r.key, 0)
chat(string.format("%s breaks free -- no longer %s", fighter.name, label), rgbOf(COL.valueUp))
end })
end
elseif has > 0 then
setCondition(r.key, math.max(0, has - (tonumber(r.n) or 1)))
chat(string.format("%s's %s%s wears off", fighter.name, (tonumber(r.n) or 1) > 1 and r.n .. "x " or "", label),
rgbOf(COL.valueUp))
end
end
fighter.timed = next(keep) and keep or nil
end
function reloadWeapon(t, player)
if type(t) ~= "table" then return false end
local i, pi = tonumber(t.weapon), tonumber(t.profile)
local w = i and weaponAt(i)
local p = w and w.profiles and pi and w.profiles[pi]
if not p or TRAIT_RULES.ammoState(w, p) ~= "out" then return false end
local entry = ACTIONS[indexOf(ACTIONS, "reload") or 0]
if entry and fighter.activation == "active" and fighter.actionsLeft > 0 then
fighter.actionsLeft = math.max(0, fighter.actionsLeft - SKILL.cost(entry))
fighter.usedActions.reload = true
TRAIT_RULES.drawGlows()
ui.drawReady()
ui.drawActions()
onActionsChanged(fighter.actionsLeft)
end
local fast = #SKILL.with("fastReload") > 0
local list = fast and TRAIT_RULES.empties() or { { i = i, pi = pi, w = w, p = p } }
ACTIVATION.reloadNow(list, player, { say = function(names)
if fast then
ACTIVATION.sayAttack("RELOAD", "Fast Reload", ACTIVATION.nameList(names) .. " reloaded", COL.valueUp)
else
ACTIVATION.sayAttack("RELOAD", names[1].name, "reloaded", COL.valueUp)
end
end })
return true
end
function ACTIVATION.reloadNow(list, player, o)
o = o or {}
local R = TRAIT_RULES
local names, seen, scarce = {}, {}, {}
for _, e in ipairs(list) do
local need = R.scarce(e.p)
if need then
scarce[#scarce + 1] = { e = e, need = need }
else
setProfileState({ weapon = e.i, profile = e.pi, ammo = R.ammoNext(e.w, e.p, false) })
if not seen[e.w] then seen[e.w], names[#names + 1] = true, { name = TRAIT_RULES.name(e.w) } end
onReloadRolled(player, { weapon = e.i, profile = e.pi, reloaded = true })
do
local __wname = TRAIT_RULES.name(e.w)
__nqs_mundane_bus.send({
kind = "event", event = "reloaded",
fighter = fighter and fighter.name or nil,
weapon = __wname and tostring(__wname) or nil,
profile = e.pi,
scarce = false,
by = player,
})
end
end
end
if #names > 0 and o.say then o.say(names) end
if #scarce == 0 then return names, 0 end
local title = #scarce == 1 and TRAIT_RULES.name(scarce[1].e.w) .. " (Scarce)" or "Reload (Scarce)"
ACTIVATION.later(o.after, function()
ACTIVATION.rolling(title)
throwDice(#scarce, colorOf(player), function(faces, digital)
local hls, all = {}, true
for k, s in ipairs(scarce) do
local f, e = faces[k], s.e
local ok = f ~= nil and f >= s.need
hls[k], all = ok and COL.valueUp or COL.valueMod, all and ok
if f then
ACTIVATION.sayAttack("RELOAD", TRAIT_RULES.name(e.w), string.format("Scarce %d (%d+), %s", f, s.need,
ok and "reloaded" or "still OUT"), hls[k], digital)
if ok and R.ammoState(e.w, e.p) == "out" then
setProfileState({ weapon = e.i, profile = e.pi, ammo = R.ammoNext(e.w, e.p, false) })
end
onReloadRolled(player, { weapon = e.i, profile = e.pi, face = f, need = s.need, reloaded = ok,
digital = digital })
do
local __wname = TRAIT_RULES.name(e.w)
__nqs_mundane_bus.send({
kind = "roll",
action = __wname and ("ammo test, " .. tostring(__wname)) or "ammo test",
label = "Ammo", why = "Scarce",
fighter = fighter and fighter.name or nil,
dice = __nqs_mundane_bus.diceArray({ f }, "D6"),
direction = "gte",
weapon = __wname and tostring(__wname) or nil,
profile = e.pi,
target = s.need,
outcome = { passed = ok and true or false, reason = "scarce" },
by = player,
})
end
end
end
ACTIVATION.showDice{ title = title, kind = "d6", faces = faces, hls = hls, ammoDie = #scarce == 1 and 1 or nil,
ammoGoal = #scarce == 1 and scarce[1].need .. "+" or nil,
sum = all and "AM" or nil, sumInk = COL.valueUp, ammoState = not all and "out" or nil }
end, "d6", title)
end)
return names, #scarce
end
function ACTIVATION.reload(player)
local out = TRAIT_RULES.empties()
local one = out[1]
if one and (#out == 1 or #SKILL.with("fastReload") > 0) then
reloadWeapon({ weapon = one.i, profile = one.pi }, player)
onActionChosen(player, "reload")
return true
end
if one then
chat(string.format("%s has %d profiles out of ammo -- middle-click the OUT of the one to reload",
fighter.name, #out), rgbOf(COL.valueMod))
else
chat(string.format("%s has no weapon out of ammo -- nothing to reload", fighter.name), rgbOf(COL.valueMod))
end
return false
end
function ammoCheck(t)
t = type(t) == "table" and t or {}
if fighter.outOfAction or #TRAIT_RULES.empties() == 0 then return false end
local test = ACTIVATION.rollTest("Int", t.color, { why = "Distribute Ammo", done = function(test, roll)
local names = {}
if test.passed then
local out = TRAIT_RULES.empties()
if #out == 1 or (#out > 1 and #SKILL.with("fastReload") > 0) then
names = ACTIVATION.reloadNow(out, t.color, { after = roll, say = function(list)
chat(string.format("%s reloads %s%s", fighter.name, ACTIVATION.nameList(list),
t.by and t.by ~= fighter.name and " with " .. tostring(t.by) .. "'s ammo" or ""), rgbOf(COL.valueUp))
end })
elseif #out > 1 then
chat(string.format("%s may reload one of %d profiles that are out of ammo -- click the OUT of the one",
fighter.name, #out), rgbOf(COL.valueUp))
end
end
onAmmoChecked(test, names)
end })
return test ~= nil
end
function ACTIVATION.distribute(a, player)
local range = tonumber(a.distribute) or 0
local t = { by = fighter.name, color = colorOf(player) }
local names = {}
if ammoCheck(t) then names[1] = fighter.name end
for _, o in ipairs(ACTIVATION.friendsWithin(range)) do
local ok, took = ACTIVATION.ask(o.obj, "ammoCheck", t)
if ok and took then
names[#names + 1] = o.name
flash(o.obj, ACTIVATION.actionGlow(a.key, a.type))
end
end
return names
end
function recoveryTest(near)
if fighter.outOfAction then return nil end
near = type(near) == "table" and near.foes and near or ACTIVATION.surroundings()
local tend = fighter.usedActions.tend_wounds == true
local treated = tonumber(fighter.treated) or 0
local kit = near.helper and math.max(0, math.floor(tonumber(near.helper.assist) or 0)) or 0
local mech = near.helper and ACTIVATION.tags().vehicle and math.max(0, math.floor(tonumber(near.helper.vehicleAssist) or 0)) or 0
local with = {}
if kit > 0 then with[#with + 1] = near.helper.assistWith or "wargear" end
if mech > 0 then with[#with + 1] = near.helper.vehicleAssistWith or "wargear" end
fighter.recovery = { dice = math.min(ACTIVATION.MAX_DICE, 1 + (near.helper and 1 or 0) + kit + mech + (tend and 1 or 0) + treated),
helper = near.helper and near.helper.name or nil, tend = tend or nil,
kit = #with > 0 and table.concat(with, ", ") or nil,
treated = treated > 0 and treated or nil,
foes = #near.foes > 0 and ACTIVATION.nameList(near.foes) or nil }
ACTIVATION.draw()
return fighter.recovery.dice
end
function setTreated(on)
if type(on) == "table" then on = on.value end
local rec = fighter.recovery
if on == false then
if rec and rec.treated then
rec.dice, rec.treated = math.max(1, rec.dice - rec.treated), nil
ACTIVATION.draw()
end
fighter.treated = nil
return false
end
if fighter.outOfAction or fighter.status ~= "seriously_injured" then return false end
fighter.treated = (tonumber(fighter.treated) or 0) + 1
if rec and not rec.foes then
rec.dice, rec.treated = math.min(ACTIVATION.MAX_DICE, rec.dice + 1), (rec.treated or 0) + 1
ACTIVATION.draw()
end
return fighter.treated
end
function setRecoveryDice(n)
if not fighter.recovery then return nil end
if type(n) == "table" then n = n.value end
fighter.recovery.dice = clamp(math.floor(tonumber(n) or 1), 1, ACTIVATION.MAX_DICE)
ACTIVATION.draw()
return fighter.recovery.dice
end
function closeRecovery()
fighter.recovery = nil
ACTIVATION.draw()
return true
end
function rollRecovery(player)
local rec = fighter.recovery
if not rec or rec.foes or fighter.outOfAction then return nil end
closeRecovery()
fighter.treated = nil
local grit = SKILL.ready("trueGrit")
if grit then
SKILL.useUp(grit)
chat(string.format("%s - Recovery Test (%s): Inj", fighter.name, grit.name), rgbOf(COL.valueUp))
if fighter.status ~= "active" then setStatus("active") end
onRecoveryRolled(player, "injured", {})
return rec.dice
end
local color = colorOf(player)
ACTIVATION.rolling("Recovery Test")
local surv = SKILL.with("survivor")[1]
local function read(faces, digital, again)
local R, best, worst = ACTIVATION.INJURY, nil, nil
for i, f in ipairs(faces) do
local k = ACTIVATION.INJURY_DICE[f] or "serious"
if not best or R[k].rank > R[best].rank then best = k end
if not worst or R[k].rank < R[ACTIVATION.INJURY_DICE[faces[worst]] or "serious"].rank then worst = i end
end
local low = worst and (ACTIVATION.INJURY_DICE[faces[worst]] or "serious")
if surv and not again and low and low ~= "injured" then
local hls = {}
for i = 1, #faces do hls[i] = i == worst and COL.valueMod or nil end
ACTIVATION.say("Recovery Test", {}, ACTIVATION.injuryText(faces, best),
{ color = color, digital = digital,
more = string.format(" -- %s re-rolled (%s)", R[low].short, surv.name) })
local held = { title = "Recovery Test", kind = "injury", faces = faces, hls = hls }
ACTIVATION.showDice(held)
return ACTIVATION.later(held, function()
ACTIVATION.rolling("Recovery Test")
throwDice(1, color, function(f2, digital2)
local now = {}
for i, f in ipairs(faces) do now[i] = f end
now[worst] = f2[1] or now[worst]
read(now, digital or digital2, R[low].short)
end, "injury", "Recovery Test")
end)
end
local why = {}
if rec.helper then why[#why + 1] = rec.helper .. " assists" .. (rec.kit and " with " .. rec.kit or "") end
if rec.tend then why[#why + 1] = "Tend Wounds" end
if rec.treated then why[#why + 1] = rec.treated > 1 and ("Treat Ally x" .. rec.treated) or "Treat Ally" end
if again then why[#why + 1] = string.format("%s: %s re-rolled", surv.name, again) end
ACTIVATION.say("Recovery Test" .. (#why > 0 and (" (" .. table.concat(why, ", ") .. ")") or ""), {},
ACTIVATION.injuryText(faces, best), { color = color, digital = digital })
ACTIVATION.showDice{ title = "Recovery Test", kind = "injury", faces = faces, result = best }
__nqs_mundane_bus.try(function()
local pick = __nqs_mundane_bus.injuryPools(faces, nil, function(x) return ACTIVATION.INJURY_DICE[x] end, true)[1]
local dice = __nqs_mundane_bus.diceArray(faces, "INJURY")
if pick and dice[pick.used] then dice[pick.used].used = true end
__nqs_mundane_bus.test("Recovery", faces, "INJURY", {
dice = dice, sources = #why > 0 and why or nil, chooser = "auto",
composed = { dice = rec.dice, helper = rec.helper, kit = rec.kit, tend = rec.tend or nil,
treated = rec.treated },
outcome = { result = best }, by = color or player,
})
end)
__nqs_mundane_bus.within("cause", { roll = "Recovery" }, function()
if best == "out" then setOutOfAction(true)
elseif best == "injured" and fighter.status ~= "active" then setStatus("active") end
end)
onRecoveryRolled(player, best, faces)
end
throwDice(rec.dice, color, function(faces, digital) read(faces, digital) end, "injury", "Recovery Test")
return rec.dice
end
function nerveCheck(player)
if fighter.outOfAction then return nil end
ACTIVATION.nerveLight(false)
local src = ACTIVATION.nerveSource()
ACTIVATION.openCheck({ value = src.value, own = src.own, found = src.value,
from = src.from and src.from.name, obj = src.from and src.from.obj })
return src.value
end
function knockback(t)
t = type(t) == "table" and t or {}
if fighter.outOfAction then ACTIVATION.seqEnd(t) return false end
ACTIVATION.seqJoin(t)
if t.once then
ACTIVATION.knockedOnce = ACTIVATION.knockedOnce or {}
if CFG.knockConcStack == false and ACTIVATION.knockedOnce[t.once] then
chat(string.format("%s is not knocked back again by %s this activation", fighter.name, tostring(t.by or "?")),
rgbOf(COL.diceKnock))
ACTIVATION.seqEnd(t)
return false
end
ACTIVATION.knockedOnce[t.once] = true
end
local inches = tonumber(CFG.knockback) or 1
local d = (string.format("%.1f", inches):gsub("%.0$", ""))
local title = t.by and (tostring(t.by) .. " triggered Knockback") or "Knockback"
ACTIVATION.showDice{ title = title, faces = {}, leadInk = COL.diceKnock,
lead = string.format('%s Knockback: %s"', CFG.knockMark or "", d):gsub("^ ", "") }
chat(string.format('%s is knocked back %s" by %s', fighter.name, d, ACTIVATION.fromText(t)), rgbOf(COL.diceKnock))
flash(self, rgbOf(COL.diceKnock))
ACTIVATION.seqEnd(t)
return inches
end
function dragRoll(t)
t = type(t) == "table" and t or {}
if fighter.outOfAction then ACTIVATION.seqEnd(t) return false end
ACTIVATION.seqJoin(t)
ACTIVATION.later(ACTIVATION.roll, function()
local s = statNumber("S")
if fighter.outOfAction or not s then return ACTIVATION.seqEnd(t) end
local title = string.format("Drag (S%d, %s)", s, ACTIVATION.dieName(3))
local UP, MOD = COL.valueUp, COL.valueMod
ACTIVATION.rolling(title)
throwDice(2, t.color, function(faces, digital)
local f, fp = faces[1] or 1, faces[2] or 1
local ok = f >= s
local inches = ACTIVATION.dieValue(fp, 3)
ACTIVATION.sayAttack("DRAG", ACTIVATION.fromText(t),
ok and string.format('%d vs S%d, %d halved = dragged %d" towards %s', f, s, fp, inches, tostring(t.by or "?"))
or string.format("%d vs S%d = not dragged", f, s), ok and UP or MOD, digital)
local roll = { title = title, kinds = { "d6", "d6" }, faces = { f, fp }, hls = { ok and UP or MOD },
sum = ok and inches .. '"' or "-", sumInk = ok and UP or MOD }
if not ok then roll.kinds, roll.faces = { "d6" }, { f } end
ACTIVATION.showDice(roll)
__nqs_mundane_bus.try(function()
local id = __nqs_mundane_bus.attackId(t.seq, t.from)
local dice = { { type = "D6", value = f, face = tostring(f), as = "drag" },
{ type = "FIREPOWER", value = fp, face = __nqs_mundane_bus.faceOf("FIREPOWER", fp), as = "inches" } }
__nqs_mundane_bus.test("Drag", nil, nil, { dice = dice, direction = "gte", target = s,
weapon = t.weapon and tostring(t.weapon) or nil,
outcome = { passed = ok, inches = ok and inches or nil }, attack_id = id, group = id, by = t.color })
end)
if ok then flash(self, rgbOf(COL.diceKnock)) end
ACTIVATION.seqEnd(t)
end, { "d6", "d6" }, title)
end)
return true
end
function dragged(t)
t = type(t) == "table" and t or {}
if fighter.outOfAction then ACTIVATION.seqEnd(t) return false end
ACTIVATION.seqJoin(t)
local inches = math.max(1, math.floor(tonumber(t.inches) or 1))
ACTIVATION.showDice{ title = t.by and (tostring(t.by) .. " triggered Drag") or "Drag", faces = {},
leadInk = COL.diceKnock, lead = string.format('Dragged: %d"', inches) }
chat(string.format('%s is dragged %d" towards %s by %s', fighter.name, inches, tostring(t.by or "?"),
ACTIVATION.fromText(t)), rgbOf(COL.diceKnock))
flash(self, rgbOf(COL.diceKnock))
ACTIVATION.seqEnd(t)
return inches
end
ACTIVATION.jugg = {}
function rangedHit(t)
t = type(t) == "table" and t or {}
local stare = not fighter.outOfAction and SKILL.ready("ironStare")
if stare then
SKILL.useUp(stare)
chat(string.format("%s is hit -- %s no longer holds", fighter.name, stare.name), rgbOf(COL.valueMod))
end
if fighter.outOfAction or fighter.status ~= "active" then return false end
ACTIVATION.seqJoin(t)
if t.seq and t.from and #SKILL.with("juggernaut") > 0 then
local id = tostring(t.from) .. ":" .. tostring(t.seq)
ACTIVATION.jugg[id] = ACTIVATION.jugg[id] or { t = t }
return "waits"
end
return ACTIVATION.suppressHit(t)
end
function ACTIVATION.juggWounded(t)
local j = type(t) == "table" and ACTIVATION.jugg[tostring(t.from) .. ":" .. tostring(t.seq)]
if j then j.wounded = true end
end
function ACTIVATION.juggEnd(t)
local id = tostring(t.from) .. ":" .. tostring(t.seq)
local j = ACTIVATION.jugg[id]
if not j then return end
ACTIVATION.jugg[id] = nil
if fighter.outOfAction or fighter.status ~= "active" then return end
if j.wounded then return ACTIVATION.suppressHit(j.t) end
chat(string.format("%s shrugs off %s -- Juggernaut, no wound: not Suppressed", fighter.name,
j.t.by and (tostring(j.t.by) .. (j.t.weapon and ("'s " .. tostring(j.t.weapon)) or "")) or "the hit"),
rgbOf(COL.valueUp))
end
function ACTIVATION.suppressHit(t)
local what = t.by and (tostring(t.by) .. (t.weapon and ("'s " .. tostring(t.weapon)) or "")) or "a ranged attack"
if ACTIVATION.standsFirm(what) then return false end
local hit = string.format("%s is hit by %s", fighter.name, what)
local cl = #SKILL.with("steel") > 0 and statNumber("Cl") or nil
if not cl then
local rgb = rgbOf(statusDef("suppressed").color)
setStatus({ key = "suppressed", quiet = true })
chat(hit .. " -- Suppressed", rgb)
flash(self, rgb)
return "suppressed"
end
local n = ACTIVATION.nerve
while n and not n.steel do n = n.held end
if n then return "asked" end
chat(hit .. " -- Cool check for Nerves Of Steel, or Suppressed", rgbOf(statusDef("suppressed").color))
ACTIVATION.openCheck({ title = "Nerves Of Steel", value = cl, own = cl, found = cl, steel = true, keep = true,
done = function()
if not fighter.outOfAction and fighter.status == "active" then setStatus("suppressed") end
end })
return "asked"
end
function traitHit(t)
local function over() if type(t) == "table" and type(t.done) == "function" then t.done() end end
if type(t) ~= "table" or fighter.outOfAction then over() return false end
ACTIVATION.seqJoin(t)
local name = fighter.name
local hit = t.by and (tostring(t.by) .. (t.weapon and ("'s " .. tostring(t.weapon)) or "")) or "a weapon"
if t.own then hit = string.format("their own %s (a natural 1)", tostring(t.weapon or "weapon")) end
local MOD = rgbOf(COL.valueMod)
local function curse()
if not t.cursed or fighter.outOfAction then return over() end
local test = ACTIVATION.rollTest("Wil", t.color, { why = "Cursed", done = function(res, roll)
if res.passed then
chat(string.format("%s resists the curse of %s", name, hit), rgbOf(COL.valueUp))
else
setCondition("insanity", true)
chat(string.format("%s is cursed by %s -- Insanity", name, hit), MOD)
flash(self, MOD)
end
ACTIVATION.later(roll, over)
end })
if not test then
chat(string.format("%s has no Willpower to test -- the curse of %s does nothing", name, hit), MOD)
over()
end
end
local function blind()
setCondition("blind", true)
local left = ACTIVATION.loseMark("Flash")
if left then
chat(string.format("%s is blinded by %s -- Blind, and loses %s", name, hit,
left > 0 and string.format("a Ready marker (%d left)", left) or "their Ready marker"), MOD)
else
fighter.noReady = true
chat(string.format("%s is blinded by %s -- Blind, and gets no Ready marker next round", name, hit), MOD)
end
flash(self, MOD)
end
if t.flash then
local mods, why = {}, "Flash"
for _, it in ipairs(SKILL.with("flashMod")) do
local m = tonumber(it.flashMod)
if m and m ~= 0 then mods[#mods + 1], why = m, why .. ", " .. it.name end
end
local test = ACTIVATION.rollTest("I", t.color, { why = why, mods = mods, done = function(res, roll)
if res.passed then
chat(string.format("%s looks away from %s in time -- not Blind", name, hit), rgbOf(COL.valueUp))
else
blind()
end
if t.cursed then ACTIVATION.later(roll, curse) end
end })
if not test then
blind()
curse()
end
else
curse()
end
onTraitHit(t)
return true
end
function ACTIVATION.openCheck(n)
local was = ACTIVATION.nerve
ACTIVATION.nerveLight(false)
if was then n.held = was.keep and was or was.held end
ACTIVATION.nerve = n
ACTIVATION.nerveLight(true)
ACTIVATION.draw()
return n
end
function groupActivation(player)
player = __nqs_mundane_bus.scripted(player) or player
if fighter.outOfAction then return nil end
ACTIVATION.nerveLight(false)
local group, far = ACTIVATION.groupOf(ACTIVATION.picked(player))
for _, o in ipairs(far) do group[#group + 1] = o end
local ld, minus, objs = statNumber("Ld"), math.max(0, #group - 1), {}
for i, o in ipairs(group) do objs[i] = o.obj end
local value = ld and ld - minus or nil
ACTIVATION.openCheck({ stat = "Ld", title = "Group Activation", group = group, objs = objs, minus = minus,
value = value, own = ld, found = value, ink = ACTIVATION.actionGlow("group_activation") })
if #group == 0 then
chat(string.format("%s has no Ready friend selected to group activate", fighter.name), rgbOf(COL.valueMod))
end
return value
end
function ACTIVATION.nerveLight(on)
local n = ACTIVATION.nerve
for _, o in ipairs(n and (n.objs or { n.obj }) or {}) do
if on then pcall(function() o.highlightOn(n.ink or rgbOf(statusDef("active").color)) end)
else pcall(function() o.highlightOff() end) end
end
end
function setNerveValue(n)
local nv = ACTIVATION.nerve
if not nv then return nil end
if type(n) == "table" then n = n.value end
if nv.cover then
nv.value = clamp(math.floor(tonumber(n) or nv.value or 0), 0,
math.max(0, ACTIVATION.coverMax() + (nv.extra or 0) - (nv.less or 0)))
ACTIVATION.draw()
return nv.value
end
if nv.test == "question" then return nil end
n = math.floor(tonumber(n) or nv.value or 0)
if nv.test == "height" then
nv.value = clamp(n, 1, ACTIVATION.FALL_MAX)
else
nv.value = nv.group and clamp(n, 2, 12) or STAT.clamp("Cl", n)
nv.hand = nv.value ~= nv.found or nil
end
ACTIVATION.draw()
return nv.value
end
function closeNerve()
local n = ACTIVATION.nerve
ACTIVATION.nerveLight(false)
ACTIVATION.nerve = n and n.held or nil
ACTIVATION.nerveLight(true)
ACTIVATION.draw()
return true
end
function ACTIVATION.giveUp(player)
local n = ACTIVATION.nerve
if not n then return end
closeNerve()
if n.done then n.done(false, nil, player) end
end
function ACTIVATION.goOn(player)
local n = ACTIVATION.nerve
if not (n and n.test == "question") then return false end
closeNerve()
if n.done then n.done(true, nil, player) end
return true
end
function rollNerve(player)
local n = ACTIVATION.nerve
if not n or fighter.outOfAction then return nil end
if n.test == "height" then return ACTIVATION.fall(player) end
if n.test == "question" then ACTIVATION.goOn(player) return nil end
closeNerve()
if not n.value then return nil end
if n.group then return ACTIVATION.rollGroup(n, player) end
local test = { stat = "Cl", dice = 2, target = n.value, under = true, nerve = true, from = n.from,
steel = n.steel }
local color = colorOf(player)
local name = n.title or "Nerve Check"
local title = string.format("%s (%d)", name, n.value)
local leader, own = ACTIVATION.outcastLeader("nerve")
ACTIVATION.rolling(title)
throwDice(2, color, function(faces, digital)
local total = 0
for _, f in ipairs(faces) do total = total + f end
test.faces, test.total, test.digital = faces, total, digital
test.passed = statTestPasses(test, total)
if leader then test.passed, test.auto = true, leader end
local whose = n.hand and ", set by hand" or n.from and string.format(", %s's Cl", n.from) or ""
if leader then whose = whose .. ", passed: " .. ACTIVATION.outcastWhy(leader, own) end
ACTIVATION.say(string.format("%s (%d%s)", name, n.value, whose), faces, total,
{ ink = ACTIVATION.checkInk(test), color = color, digital = digital })
ACTIVATION.showDice{ title = title, kind = "d6", faces = faces, hl = ACTIVATION.checkInk(test) }
if not test.passed and not fighter.outOfAction and fighter.status == "active" then
if not ACTIVATION.standsFirm("the failed check") then setStatus("suppressed") end
elseif n.steel and test.passed then
chat(string.format("%s keeps their nerve -- not Suppressed", fighter.name), rgbOf(COL.valueUp))
end
onNerveRolled(player, test)
__nqs_mundane_bus.send({
kind = "roll",
action = "Cool check", label = "Cool check",
fighter = fighter and fighter.name or nil,
dice = __nqs_mundane_bus.diceArray(faces, "D6"),
direction = "lte",
stat = "Cl",
target = n.value,
outcome = { passed = test.passed and true or false, total = total,
auto = test.auto, nerve = true,
steel = n.steel and true or nil },
from = n.from,
why = n.title and tostring(n.title) ~= "Nerve Check" and tostring(n.title) or "Nerve Check",
by = color or player,
})
end, "d6", title)
return test
end
function ACTIVATION.rollGroup(n, player)
local test = { stat = "Ld", dice = 2, target = n.value, under = true, group = true }
local color = colorOf(player)
local title = string.format("Group Activation (%d)", n.value)
local how = n.hand and ", set by hand"
or n.minus > 0 and string.format(", -%d for %d fighters", n.minus, #n.group) or ""
local icon = SKILL.with("groupReroll")[1]
local function sum(faces)
local total = 0
for _, f in ipairs(faces) do total = total + f end
return total
end
local function read(faces, digital, first)
local total = sum(faces)
test.faces, test.total, test.digital, test.rerolled = faces, total, digital, first
test.passed = statTestPasses(test, total)
ACTIVATION.say(string.format("Group Activation (Ld %d%s%s)", n.value, how,
first and string.format(", %s re-rolled %d", icon.name, first) or ""), faces, total,
{ ink = ACTIVATION.checkInk(test), color = color, digital = digital })
ACTIVATION.showDice{ title = title, kind = "d6", faces = faces, hl = ACTIVATION.checkInk(test) }
local taken, far = {}, {}
if test.passed and not fighter.outOfAction then
local near = nil
near, far = ACTIVATION.groupOf(n.objs)
local names = { fighter.name }
for _, o in ipairs(near) do names[#names + 1] = tostring(o.name) end
for _, o in ipairs(near) do
local ok, on = ACTIVATION.ask(o.obj, "setGroupActivated", { value = true, by = fighter.name,
group = names })
if ok and on == true then taken[#taken + 1] = o end
end
end
if #taken > 0 then
chat(string.format("%s %s group activated by %s", ACTIVATION.nameList(taken),
#taken == 1 and "is" or "are", fighter.name), rgbOf(statusDef("active").color))
for _, o in ipairs(taken) do flash(o.obj, ACTIVATION.actionGlow("group_activation")) end
end
if #far > 0 then
chat(string.format('%s %s more than %g" from %s -- not group activated', ACTIVATION.nameList(far),
#far == 1 and "is" or "are", CFG.groupRange or 3, fighter.name), rgbOf(COL.valueMod))
end
test.activated = {}
for i, o in ipairs(taken) do test.activated[i] = o.name end
onGroupRolled(player, test)
__nqs_mundane_bus.send({
kind = "roll",
action = "Leadership check", label = "Leadership check",
fighter = fighter and fighter.name or nil,
dice = __nqs_mundane_bus.diceArray(faces, "D6"),
direction = "lte",
stat = "Ld",
target = n.value,
outcome = { passed = test.passed and true or false, total = test.total,
group_activation = true,
rerolled = test.rerolled,
activated = test.activated,
activated_count = #test.activated,
far_count = #far },
why = "Group Activation",
by = color or player,
})
end
ACTIVATION.rolling(title)
throwDice(2, color, function(faces, digital)
local total = sum(faces)
if not icon or statTestPasses(test, total) then return read(faces, digital) end
ACTIVATION.say(string.format("Group Activation (Ld %d%s)", n.value, how), faces, total,
{ ink = COL.valueMod, color = color, more = string.format(" -- re-rolled (%s)", icon.name) })
local held = { title = title, kind = "d6", faces = faces, hl = COL.valueMod }
ACTIVATION.showDice(held)
ACTIVATION.later(held, function()
if fighter.outOfAction then return end
ACTIVATION.rolling(title)
throwDice(2, color, function(again, digital2) read(again, digital or digital2, total) end, "d6", title)
end)
end, "d6", title)
return test
end
function ACTIVATION.gangParts(s)
local function trim(t) return t and (t:gsub("^%s+", ""):gsub("%s+$", "")) end
s = tostring(s or ""):lower()
local rest, brackets = s:match("^(.-)%s*%((.*)%)%s*$")
rest = rest or s
local name, variant = rest:match("^(.-):(.*)$")
name, variant = trim(name or rest), trim(variant)
if variant == "" then variant = nil end
return name, variant, trim(brackets)
end
function ACTIVATION.gangIs(g)
if type(g) ~= "table" then return false end
local memo = ui.memo and ui.memo.gangIs
if memo and memo[g] ~= nil then return memo[g] end
local is = ACTIVATION.gangOf(g)
if memo then memo[g] = is end
return is
end
function ACTIVATION.gangOf(g)
if ACTIVATION.noGangRule() then return false end
local name, variant = ACTIVATION.gangParts(fighter.gangType)
local wantName, wantVariant = ACTIVATION.gangParts(g.type)
if wantName == "" or name ~= wantName then return false end
if variant ~= wantVariant and not (variant and not wantVariant and ACTIVATION.gangVariant(g, variant)) then
return false
end
local mine = tostring(fighter.gangType or ""):lower()
local unless = g.unless
if type(unless) ~= "table" then unless = CFG.corrupted end
for _, u in ipairs(type(unless) == "table" and unless or {}) do
if mine:find(tostring(u):lower(), 1, true) then return false end
end
return true
end
function ACTIVATION.gangVariant(g, variant)
for _, v in ipairs(type(g.variants) == "table" and g.variants or {}) do
local names = { v.type }
for _, n in ipairs(type(v.aka) == "table" and v.aka or {}) do names[#names + 1] = n end
for _, n in ipairs(names) do
n = tostring(n)
if n ~= "" and select(1, ACTIVATION.gangParts(n)) == variant then return v, tostring(v.type or n) end
end
end
end
function ACTIVATION.gangMod(g)
if not ACTIVATION.gangIs(g) then return 0 end
return math.floor(tonumber(g.mod) or 0), tostring(g.type)
end
function ACTIVATION.noGangRule(f)
local memo, key = ui.memo and ui.memo.noGangRule, f or fighter
if memo and memo[key] ~= nil then return memo[key] end
local tags, none = ACTIVATION.tags(f), false
for _, t in ipairs(type(CFG.noGangRule) == "table" and CFG.noGangRule or {}) do
if tags[tostring(t):lower()] then none = true break end
end
if memo then memo[key] = none end
return none
end
function ACTIVATION.gangRule(key)
local g = CFG[key]
if ACTIVATION.gangIs(g) then return g end
return nil
end
function ACTIVATION.gangStat(key)
local n, why = 0, nil
local function add(g, mods)
local d = type(mods) == "table" and tonumber(mods[key]) or 0
if d ~= 0 then n, why = n + d, tostring(g.type) end
end
local g = ACTIVATION.gangNear and ACTIVATION.gangRule("delaqueGang")
if g then add(g, g.mods) end
g = ACTIVATION.charged() and ACTIVATION.gangRule("goliathGang")
if g then add(g, g.charge) end
return n, why
end
function ACTIVATION.delaqueCheck()
local g, on = ACTIVATION.gangRule("delaqueGang"), false
if g and not fighter.outOfAction then
local range, n = tonumber(g.range) or 0, 0
local all, me = ACTIVATION.everyone({ within = range })
for _, o in ipairs(me and all or {}) do
if not o.self and o.gang == me.gang and not o.hanger and ACTIVATION.within(me, o, range) then n = n + 1 end
end
on = n >= (tonumber(g.friends) or 1)
end
if on ~= (ACTIVATION.gangNear == true) then
ACTIVATION.gangNear = on or nil
ui.drawStats()
end
return on
end
function ACTIVATION.gangMoved(from)
ACTIVATION.delaqueCheck()
local g = ACTIVATION.gangRule("delaqueGang")
if not g then return end
local all = ACTIVATION.everyone({ within = tonumber(g.range) or 0, spots = from and { from } or nil })
local mine = ui.gangOf(self)
for _, o in ipairs(mine and all or {}) do
if not o.self and o.gang == mine then ACTIVATION.ask(o.obj, "checkGangRules") end
end
end
function checkGangRules() return ACTIVATION.delaqueCheck() end
function ACTIVATION.outcastLeader(what)
local g = ACTIVATION.gangRule("outcastGang")
if not (g and g[what]) then return nil end
if tostring(fighter.rank or ""):lower() == "leader" then return fighter.name, true end
local range = tonumber(g.range)
local all, me = ACTIVATION.everyone({ within = range })
for _, o in ipairs(me and all or {}) do
if not o.self and o.gang == me.gang and tostring(o.rank or ""):lower() == "leader" and not o.hanger
and ACTIVATION.within(me, o, range) then
return o.name
end
end
return nil
end
function ACTIVATION.outcastWhy(leader, own)
if own then return "Leader (Outcasts)" end
return string.format('Leader %s within %g" (Outcasts)', tostring(leader),
tonumber(type(CFG.outcastGang) == "table" and CFG.outcastGang.range) or 0)
end
function ACTIVATION.hasRule(name)
local want = SKILL.key(name)
for _, list in ipairs({ SKILL.parse(fighter.rules), fighter.skills or {}, fighter.wargear or {} }) do
for _, n in ipairs(list) do
if SKILL.key(tostring(n)) == want then return true end
end
end
return false
end
function ACTIVATION.extraArm()
local x = CFG.extraArm
if type(x) == "table" and x.rule and ACTIVATION.hasRule(x.rule) then return x end
return nil
end
function ACTIVATION.armBlocks(key)
if (key ~= "braced_shot" and key ~= "move" and key ~= "shoot") or fighter.activation ~= "active" then return nil end
local x = ACTIVATION.extraArm()
if not x then return nil end
local used, shots = fighter.usedActions or {}, {}
for _, s in ipairs(fighter.shots or {}) do shots[s] = true end
if key == "braced_shot" then
local before = used.move and "Move" or (used.shoot or shots.shoot) and "Shoot"
if before then
return string.format("%s can't take Braced Shot after a %s this activation (%s)", fighter.name, before, x.rule)
end
elseif used.braced_shot or shots.braced_shot then
return string.format("%s can't take %s after a Braced Shot this activation (%s)", fighter.name,
key == "move" and "Move" or "Shoot", x.rule)
end
return nil
end
function ACTIVATION.escher()
local g = CFG.escherGang
if not ACTIVATION.gangIs(g) then return nil end
local _, variant = ACTIVATION.gangParts(fighter.gangType)
if variant then return ACTIVATION.gangVariant(g, variant) end
return g, tostring(g.type)
end
ACTIVATION.AGILITY_RR = { ones = "RR1", all = "RR" }
ACTIVATION.AGILITY_BAR = { ones = "RR1", all = "RR failed" }
function ACTIVATION.agilityReroll()
local g, name = ACTIVATION.escher()
local how = g and g.agility
if how ~= "ones" and how ~= "all" then how, name = nil, nil end
if how == "all" then return how, name end
for _, it in ipairs(SKILL.with("agilityReroll")) do
local h = it.agilityReroll
if h == "all" then return h, it.name end
if h == "ones" and not how then how, name = h, it.name end
end
return how, name
end
function ACTIVATION.agilityMod()
local n, by = 0, {}
for _, it in ipairs(SKILL.with("agility")) do
local m = math.floor(tonumber(it.agility) or 0)
if m ~= 0 then n, by[#by + 1] = n + m, it.name end
end
for _, it in ipairs(SKILL.dosed()) do
local m = math.floor(tonumber(it.stimm.agility) or 0)
if m ~= 0 then n, by[#by + 1] = n + m, it.name end
end
return n, by
end
function ACTIVATION.agility(o, player)
if fighter.outOfAction then return nil end
o = o or {}
local need = clamp(math.floor(tonumber(CFG.agility) or 4), 2, 6)
local gear, by = ACTIVATION.agilityMod()
local mod = math.floor(tonumber(o.mod) or 0) + gear
local how, gang = ACTIVATION.agilityReroll()
if o.pass then how, gang = nil, nil end
local test = { need = need, mod = mod, why = o.why, gang = how and gang or nil, reroll = how }
local whys = {}
if o.why then whys[#whys + 1] = o.why end
for _, n in ipairs(by) do whys[#whys + 1] = n end
local why = #whys > 0 and ", " .. table.concat(whys, ", ") or ""
local title = o.pass and string.format("Agility Test (%s)", tostring(o.pass))
or string.format("Agility Test (%d+)", math.max(1, need - mod))
local firstTitle = how and string.format("%s - %s", title, ACTIVATION.AGILITY_BAR[how]) or title
local function read(f, digital, first)
test.face, test.total, test.digital, test.rerolled = f, f + mod, digital, first
test.passed = test.total >= need or o.pass ~= nil
local ink = test.passed and COL.valueUp or COL.valueMod
local body = mod == 0 and tostring(f)
or string.format("%d %s %d = %d", f, mod > 0 and "+" or "-", math.abs(mod), test.total)
if o.pass and test.total < need then body = body .. string.format(" -- passed (%s)", tostring(o.pass)) end
chat(string.format("%s - Agility Test (%d+%s%s): %s%s", fighter.name, need, why,
first and string.format(", %s re-rolled %d", gang, first) or "", body,
digital and " (rolled digitally)" or ""), rgbOf(ink))
ACTIVATION.showDice{ title = first and title or firstTitle, kind = "d6", faces = { f }, hl = ink }
__nqs_mundane_bus.try(function()
__nqs_mundane_bus.test("Agility", { f }, "D6", {
direction = "gte", target = need, modifier = mod ~= 0 and mod or nil,
modifiers = #by > 0 and by or nil, why = o.why, height = o.height,
outcome = { passed = test.passed and true or false, total = test.total,
auto = (o.pass and test.total < need) and tostring(o.pass) or nil },
reroll = first ~= nil or nil, reroll_why = first and gang or nil, by = player,
})
end)
__nqs_mundane_bus.within("cause", { roll = "Agility" }, function()
if o.done then o.done(test.passed, test, player) end
end)
onAgilityRolled(player, test)
end
ACTIVATION.later(o.after, function()
if fighter.outOfAction then return end
local color = colorOf(player)
ACTIVATION.rolling(firstTitle)
throwDice(1, color, function(faces, digital)
local f = faces[1] or 1
if not ((how == "ones" and f == 1) or (how == "all" and f + mod < need)) then return read(f, digital) end
chat(string.format("%s - Agility Test (%d+%s): %d -- re-rolled (%s)", fighter.name, need, why, f, gang),
rgbOf(COL.valueMod))
__nqs_mundane_bus.try(function()
__nqs_mundane_bus.test("Agility", { f }, "D6", {
direction = "gte", target = need, modifier = mod ~= 0 and mod or nil,
modifiers = #by > 0 and by or nil, why = o.why, height = o.height,
outcome = { rerolled = tostring(gang) }, by = player,
})
end)
local held = { title = firstTitle, kind = "d6", faces = { f }, hl = COL.valueMod }
ACTIVATION.showDice(held)
ACTIVATION.later(held, function()
if fighter.outOfAction then return end
ACTIVATION.rolling(title)
throwDice(1, color, function(again, digital2)
read(again[1] or 1, digital or digital2, f)
end, "d6", title)
end)
end, "d6", firstTitle)
end)
return test
end
function agilityTest(mod, player)
if type(mod) == "table" then mod = mod.value end
return ACTIVATION.agility({ mod = mod }, player)
end
function ACTIVATION.flying()
if ACTIVATION.tags().flying then return "Flying" end
local b, it = ACTIVATION.jumping()
if b and b.flying then return it.name end
return nil
end
function ACTIVATION.fallAsk(player)
if fighter.outOfAction then return nil end
local wings = SKILL.with("jumpDown")[1]
if wings then
if ACTIVATION.roll and not ACTIVATION.roll.rolling then ACTIVATION.hideDice() end
ACTIVATION.openCheck({ test = "question", yes = true, title = CFG.jumpDownAsk, item = wings.name,
done = function(yes)
ACTIVATION.wings = yes and wings.name or nil
fallingDown()
end })
return "asked"
end
return fallingDown()
end
function ACTIVATION.restrain(a, player, rgb)
local aim = ACTIVATION.target(player)
if not aim then
chat(string.format("%s: %s -- no enemy selected", fighter.name, a.label), rgbOf(COL.valueMod))
return nil
end
local r = type(a.restrain) == "table" and a.restrain or {}
local ok = ACTIVATION.ask(aim.obj, "restrained", { by = fighter.name, item = a.label, test = r.test,
fail = r.fail, freeBy = r.freeBy, color = colorOf(player) })
if not ok then
chat(string.format("%s: %s -- %s's card can't be restrained (too old)", fighter.name, a.label, aim.name),
rgbOf(COL.valueMod))
return nil
end
chat(string.format("%s tries to restrain %s", fighter.name, aim.name), rgb)
flash(aim.obj, ACTIVATION.actionGlow(a.key, a.type))
return aim.name
end
function ACTIVATION.enrage(a, player, rgb)
local e = type(a.enrage) == "table" and a.enrage or {}
local range = tonumber(e.range) or 6
local list = {}
for _, o in ipairs(ACTIVATION.wholeWithin(range)) do
if (not e.needReady or o.activation == "ready") and (not e.needStatus or o.status == e.needStatus) then
list[#list + 1] = o
end
end
if #list == 0 then
chat(string.format('%s: %s -- no Ready friend wholly within %s"', fighter.name, a.label,
string.format("%g", range)), rgbOf(COL.valueMod))
return {}
end
list = ACTIVATION.nearestFirst(list)
chat(string.format("%s enrages %s", fighter.name, ACTIVATION.nameList(list)), rgb)
local t = { by = fighter.name, item = a.label, dice = e.dice, stat = e.stat, color = colorOf(player),
needReady = e.needReady, needStatus = e.needStatus }
local names = {}
for k, o in ipairs(list) do
names[k] = o.name
local function go()
flash(o.obj, ACTIVATION.actionGlow(a.key, a.type))
ACTIVATION.ask(o.obj, "enraged", t)
end
if k == 1 then go() else Wait.time(go, (k - 1) * (tonumber(CFG.enrageGap) or 3)) end
end
return names
end
function restrained(t)
if type(t) ~= "table" or fighter.outOfAction then return false end
local why = string.format("%s by %s", tostring(t.item or "Restrain"), tostring(t.by or "an enemy"))
local function failed()
local key = t.fail and tostring(t.fail)
if not (key and indexOf(CONDITIONS, key)) then return end
if t.freeBy then
ACTIVATION.timedCondition(key, 1, tostring(t.freeBy),
string.format("%s's %s", tostring(t.by or "an enemy"), tostring(t.item or "Restrain")))
else
setCondition(key, true)
chat(string.format("%s gains %s (%s)", fighter.name, CONDITIONS[indexOf(CONDITIONS, key)].label, why),
rgbOf(COL.valueMod))
end
end
local test = tostring(t.test or "agility")
if test == "agility" then
return ACTIVATION.agility({ why = why, done = function(passed) if not passed then failed() end end }, t.color) ~= nil
end
return ACTIVATION.rollTest(test, t.color, { why = why,
done = function(res) if not res.passed then failed() end end }) ~= nil
end
function enraged(t)
if type(t) ~= "table" or fighter.outOfAction then return false end
if (t.needReady and fighter.activation ~= "ready") or (t.needStatus and fighter.status ~= t.needStatus) then
return false
end
local sides = clamp(math.floor(tonumber(t.dice) or 3), 1, 6)
local stat, item = tostring(t.stat or "M"), tostring(t.item or "Enrage")
local title = ACTIVATION.halvedTitle(item, sides)
ACTIVATION.rolling(title)
throwDice(1, t.color, function(faces, digital)
local f = faces[1] or 1
local n = ACTIVATION.dieValue(f, sides)
local inch = stat == "M" and '"' or ""
ACTIVATION.showDice{ title = title, kind = "d6", faces = { f }, sum = "+" .. n .. inch, sumInk = COL.valueUp }
wyrdHex({ id = "enrage", value = { label = item, by = t.by, mods = { [stat] = n }, turn = true, gear = true } })
chat(string.format("%s - %s: %d = +%d%s %s until the end of the round%s", fighter.name, title, f, n,
inch, stat, digital and " (rolled digitally)" or ""), rgbOf(COL.valueUp))
end, "d6", title)
return true
end
function ACTIVATION.checked(a, player, rgb)
local function go()
if a.heal then ACTIVATION.heal(a, player, rgb) end
end
local test = ACTIVATION.rollTest(tostring(a.check), player, { why = a.label, done = function(res, roll)
if res.passed then ACTIVATION.later(roll, go) end
end })
if not test then go() end
return test
end
function ACTIVATION.voidAsk(a, player)
if ACTIVATION.voidOk == a.key then
ACTIVATION.voidOk = nil
return false
end
if not ACTIVATION.aimsAt(a) then return false end
local soul = nil
for _, e in ipairs(ACTIVATION.targets(player, true)) do soul = soul or (e.voidSoul and e) end
if not soul then return false end
chat(string.format("%s has %s -- %s can't target them with %s", soul.name, soul.voidSoul, fighter.name, a.label),
rgbOf(COL.valueMod))
if ACTIVATION.roll and not ACTIVATION.roll.rolling then ACTIVATION.hideDice() end
ACTIVATION.openCheck({ test = "question", title = CFG.voidAsk, item = soul.voidSoul, obj = soul.obj,
ink = rgbOf(COL.valueMod),
done = function(yes, _, who)
if not yes then return end
ACTIVATION.voidOk = a.key
useAction(a.key, who or player)
ACTIVATION.voidOk = nil
end })
return true
end
function ACTIVATION.boost(a, rgb)
fighter.boosted = fighter.boosted or {}
fighter.boosted[a.key] = true
local parts = {}
for _, k in ipairs({ "M", "WS", "BS", "S", "T", "W", "I", "A", "Sv", "Ld", "Cl", "Wil", "Int" }) do
local n = tonumber(a.boost[k]) or 0
if n ~= 0 and k == "Sv" then parts[#parts + 1] = string.format("Sv %d %s", math.abs(n), n < 0 and "better" or "worse")
elseif n ~= 0 then parts[#parts + 1] = string.format("%+d %s", n, k) end
end
if a.standFirm then parts[#parts + 1] = "can't be Suppressed" end
ui.drawStats()
SKILL.drawBar()
chat(string.format("%s - %s: %s until %s", fighter.name, a.label, table.concat(parts, ", "),
a.round and "the end of the round" or "their next activation"), rgb)
return true
end
function ACTIVATION.stimm(a, rgb, how)
local st = type(a.stimm) == "table" and a.stimm or {}
fighter.stimms = fighter.stimms or {}
local parts = {}
local healed = 0
if tonumber(st.wounds) then
local max, cur = tonumber(fighter.wounds.max) or 0, tonumber(fighter.wounds.current) or 0
healed = math.min(math.max(0, max - cur), math.max(0, math.floor(tonumber(st.wounds))))
if healed > 0 then setWounds(cur + healed) end
parts[#parts + 1] = healed > 0 and string.format("regains %d wound%s (%d/%d)", healed, healed == 1 and "" or "s",
cur + healed, max) or "no wound lost to regain"
end
fighter.stimms[a.key] = true
local stats = ACTIVATION.modsText(st.mods)
if stats ~= "" then parts[#parts + 1] = stats end
local charge = ACTIVATION.modsText(st.charge)
if charge ~= "" then parts[#parts + 1] = charge .. " more on the Charge" end
if tonumber(st.hit) then parts[#parts + 1] = string.format("%+d to Hit", tonumber(st.hit)) end
if tonumber(st.agility) then parts[#parts + 1] = string.format("%+d to Agility tests", tonumber(st.agility)) end
if type(st.moved) == "table" then
parts[#parts + 1] = string.format('asked whether they moved %s" as each activation ends',
tostring(st.moved.inches or 3))
end
local lasting = (stats ~= "" or charge ~= "" or tonumber(st.hit) or tonumber(st.agility) or st.moved)
and " -- until the end of the battle" or ""
ui.drawStats()
ui.drawActions()
TRAIT_RULES.drawWeapons()
chat(string.format("%s - %s%s: %s%s", fighter.name, a.label or a.name, how and " (" .. how .. ")" or "",
table.concat(parts, ", "), lasting), rgb)
return true
end
function ACTIVATION.rearm(key, player)
local it = nil
for _, o in ipairs(SKILL.owned()) do
if o.key == key and (type(o.stimm) == "table" or type(o.firstCheck) == "table" or o.oneUse or o.firstFree
or (o.once and o.action)) then it = o end
end
if not (it and SKILL.rearmable(it)) then return false end
if not it.stimm then
fighter.usedOnce[it.key] = nil
if next(fighter.usedOnce) == nil then fighter.usedOnce = nil end
SKILL.drawBurnt()
ui.drawActions()
chat(string.format("%s - %s armed again%s (set by hand)", fighter.name, it.label or it.name,
type(it.firstCheck) == "table" and " -- checked as they next activate" or ""), rgbOf(COL.valueMod))
return true
end
if fighter.usedOnce then fighter.usedOnce[it.key] = nil end
if fighter.usedOnce and next(fighter.usedOnce) == nil then fighter.usedOnce = nil end
if fighter.stimms then fighter.stimms[it.key] = nil end
if fighter.stimms and next(fighter.stimms) == nil then fighter.stimms = nil end
ui.drawStats()
ui.drawActions()
TRAIT_RULES.drawWeapons()
chat(string.format("%s - %s ends -- ready to take again (set by hand)", fighter.name, it.label or it.name),
rgbOf(COL.valueMod))
return true
end
function ACTIVATION.stimmMoved(go)
local list = {}
for _, it in ipairs(SKILL.dosed()) do
if type(it.stimm.moved) == "table" then list[#list + 1] = it end
end
if #list == 0 or fighter.outOfAction then return false end
local k = 0
local function step()
k = k + 1
local it = list[k]
if not it or fighter.outOfAction then return go() end
local m = it.stimm.moved
local inches = string.format("%g", tonumber(m.inches) or 3)
if ACTIVATION.roll and not ACTIVATION.roll.rolling then ACTIVATION.hideDice() end
ACTIVATION.openCheck({ test = "question", yes = true, title = string.format(CFG.stimmMovedAsk, inches),
item = it.name, done = function(yes, _, who)
if yes then
chat(string.format('%s - %s: moved %s" -- no harm done', fighter.name, it.name, inches),
rgbOf(COL.valueUp))
return step()
end
chat(string.format('%s - %s: didn\'t move %s" -- an automatic hit', fighter.name, it.name, inches),
rgbOf(COL.valueMod))
local me = ACTIVATION.me()
if not me then return step() end
local seq = ACTIVATION.burstHits(it.name, m.profile, { { aim = me, hits = 1 } }, who)
ACTIVATION.onClose(seq, function()
ACTIVATION.seqDone(seq)
ACTIVATION.later(ACTIVATION.roll, step)
end)
end })
end
step()
return true
end
function ACTIVATION.jumping()
local key = fighter.jumping
if not key then return nil end
for _, it in ipairs(SKILL.items()) do
if it.key == key and type(it.booster) == "table" then return it.booster, it end
end
return nil
end
function ACTIVATION.boosterAsk(player, go)
local it = SKILL.with("booster")[1]
if not (it and type(it.booster) == "table" and fighter.activation == "active") then return go() end
if ACTIVATION.roll and not ACTIVATION.roll.rolling then ACTIVATION.hideDice() end
ACTIVATION.openCheck({ test = "question", yes = true, title = CFG.jumpAsk, item = it.name,
done = function(yes)
if yes and fighter.activation == "active" then
local b, parts = it.booster, {}
fighter.jumping = it.key
local stats = ACTIVATION.modsText(b.mods)
if stats ~= "" then parts[#parts + 1] = stats end
if b.flying then parts[#parts + 1] = "Flying" end
local c = type(b.charge) == "table" and b.charge or {}
local charge = {}
if tonumber(c.hit) then charge[#charge + 1] = string.format("%+d to hit", tonumber(c.hit)) end
if tonumber(c.S) then charge[#charge + 1] = string.format("%+d S", tonumber(c.S)) end
if #charge > 0 then parts[#parts + 1] = "on the charge " .. table.concat(charge, ", ") end
if b.unstable then parts[#parts + 1] = "grenades and Template weapons Unstable" end
chat(string.format("%s uses their %s: %s this activation", fighter.name, it.name,
table.concat(parts, "; ")), rgbOf(COL.valueUp))
if not ACTIVATION.traitsCheck() then
ui.drawStats()
TRAIT_RULES.drawWeapons()
end
end
go()
end })
end
function ACTIVATION.glysAsk(player, go)
local it = SKILL.with("glys")[1]
if not (it and type(it.glys) == "table" and fighter.activation == "active") then return go() end
if ACTIVATION.roll and not ACTIVATION.roll.rolling then ACTIVATION.hideDice() end
ACTIVATION.openCheck({ test = "question", yes = true, title = CFG.glysAsk, item = it.name,
done = function(yes, _, who)
if not (yes and fighter.activation == "active") then return go() end
local g, title = it.glys, ACTIVATION.halvedTitle(it.name, 3)
local stat = tostring(g.stat or "M")
ACTIVATION.rolling(title)
throwDice(1, colorOf(who or player), function(faces, digital)
local f = faces[1] or 1
local n = ACTIVATION.dieValue(f, 3)
local bad = f <= (tonumber(g.bad) or 0)
fighter.glys = { key = it.key, n = n }
ui.drawStats()
local ink = bad and COL.valueMod or COL.valueUp
ACTIVATION.showDice{ title = title, kind = "d6", faces = { f }, hl = ink, inline = true,
sum = string.format("%s %+d", stat, n), sumInk = ink }
chat(string.format("%s uses their %s (D6 halved: %d): %s %+d this activation%s%s", fighter.name, it.name,
f, stat, n, bad and " -- a natural 1, it bites back: a hit on them, Suppressed" or "",
digital and " (rolled digitally)" or ""), rgbOf(ink))
if not bad then return go() end
local p = type(g.profile) == "table" and g.profile or {}
local roll = ACTIVATION.roll
ACTIVATION.later(roll, function()
if fighter.status == "active" then setStatus({ key = "suppressed", quiet = true }) end
ACTIVATION.burstHits(it.name, p, { { aim = ACTIVATION.me(), hits = 1 } }, who or player)
go()
end)
end, "d6", title)
end })
end
function ACTIVATION.switchItem(it, player)
local on = not SKILL.inUse(it)
local UP, MOD = rgbOf(COL.valueUp), rgbOf(COL.valueMod)
if it.toggle then
fighter.switchedOff = fighter.switchedOff or {}
fighter.switchedOff[it.key] = (not on) or nil
if next(fighter.switchedOff) == nil then fighter.switchedOff = nil end
chat(string.format("%s's %s is %s (set by hand)", fighter.name, it.name, on and "on" or "off"), on and UP or MOD)
refresh()
return on
end
if type(it.stimm) == "table" then
if not on then return true end
if it.once then
fighter.usedOnce = fighter.usedOnce or {}
fighter.usedOnce[it.key] = true
end
ACTIVATION.stimm(it, UP, "set by hand")
elseif it.boost then
if on then
if it.once then
fighter.usedOnce = fighter.usedOnce or {}
fighter.usedOnce[it.key] = true
ui.drawActions()
end
ACTIVATION.boost({ key = it.key, label = (it.label or it.name) .. " (set by hand)", boost = it.boost,
round = it.round }, UP)
else
fighter.boosted[it.key] = nil
if next(fighter.boosted) == nil then fighter.boosted = nil end
chat(string.format("%s - %s ends (set by hand)", fighter.name, it.label or it.name), MOD)
ui.drawStats()
end
elseif type(it.booster) == "table" then
fighter.jumping = on and it.key or nil
chat(string.format(on and "%s uses their %s (set by hand)" or "%s's %s is off (set by hand)",
fighter.name, it.name), on and UP or MOD)
if not ACTIVATION.traitsCheck() then
ui.drawStats()
TRAIT_RULES.drawWeapons()
end
elseif type(it.chems) == "table" then
if on then return ACTIVATION.chems(it, player) ~= nil end
wyrdHex({ id = ACTIVATION.chemsId(it) })
chat(string.format("%s - %s wear off (set by hand)", fighter.name, it.name), MOD)
end
return on
end
function ACTIVATION.chemsId(it) return "chems_" .. tostring(it.key) end
function ACTIVATION.dieValue(f, sides)
return clamp(math.ceil((tonumber(f) or 1) * (sides or 6) / 6), 1, sides or 6)
end
function ACTIVATION.dieName(sides)
return sides == 3 and "D6 halved" or string.format("D%d", sides or 6)
end
function ACTIVATION.halvedTitle(name, sides)
return string.format("%s (%s)", name, ACTIVATION.dieName(sides))
end
function ACTIVATION.chems(it, player, go)
local c = type(it.chems) == "table" and it.chems or {}
local sides = clamp(math.floor(tonumber(c.dice) or 3), 1, 6)
local stat, low, set = tostring(c.stat or "A"), tonumber(c.low) or 0, tonumber(c.set) or 1
local title = ACTIVATION.halvedTitle(it.name, sides)
ACTIVATION.rolling(title)
throwDice(1, colorOf(player), function(faces, digital)
local f = faces[1] or 1
local n = ACTIVATION.dieValue(f, sides)
local bad = f <= low
local value = { label = it.name, by = fighter.name, round = true, gear = true }
if bad then value.base = { [stat] = set } else value.mods = { [stat] = n } end
wyrdHex({ id = ACTIVATION.chemsId(it), value = value })
local ink = bad and COL.valueMod or COL.valueUp
ACTIVATION.showDice{ title = title, kind = "d6", faces = { f }, hl = ink,
sum = bad and string.format("%s %d", stat, set) or "+" .. n, sumInk = ink }
chat(string.format("%s - %s: %s = %s until the end of the round%s", fighter.name, title,
bad and string.format("a natural %d", f) or tostring(f),
bad and string.format("%s %d", stat, set) or string.format("+%d %s", n, stat),
digital and " (rolled digitally)" or ""), rgbOf(ink))
if go then ACTIVATION.later(ACTIVATION.roll, go) end
end, "d6", title)
return nil
end
function ACTIVATION.chemsAsk(player, go)
local it = SKILL.with("chems")[1]
if not (it and fighter.activation == "active") or SKILL.inUse(it) then return go() end
if ACTIVATION.roll and not ACTIVATION.roll.rolling then ACTIVATION.hideDice() end
ACTIVATION.openCheck({ test = "question", yes = true, title = CFG.chemsAsk, item = it.name,
done = function(yes, _, who)
if yes and fighter.activation == "active" then return ACTIVATION.chems(it, who or player, go) end
go()
end })
end
function ACTIVATION.erratic(player, go)
local it = SKILL.with("erratic")[1]
if not (it and fighter.activation == "active") then return go() end
local e = type(it.erratic) == "table" and it.erratic or {}
local sides = clamp(math.floor(tonumber(e.dice) or 3), 1, 6)
local stat, base = tostring(e.stat or "M"), math.floor(tonumber(e.base) or 0)
local inch = stat == "M" and '"' or ""
local title = string.format("%s (%d%s + %s)", it.name, base, inch, ACTIVATION.dieName(sides))
ACTIVATION.rolling(title)
throwDice(1, colorOf(player), function(faces, digital)
local f = faces[1] or 1
local d = ACTIVATION.dieValue(f, sides)
local n = base + d
wyrdHex({ id = "erratic_" .. it.key, value = { label = it.name, by = fighter.name, base = { [stat] = n },
gear = true } })
ACTIVATION.showDice{ title = title, kind = "d6", faces = { f }, sum = string.format("%s %d%s", stat, n, inch) }
chat(string.format("%s - %s: %d = %s %d%s until their next activation%s", fighter.name, title, f, stat, n, inch,
digital and " (rolled digitally)" or ""))
ACTIVATION.later(ACTIVATION.roll, go)
end, "d6", title)
end
function ACTIVATION.regenerate(a, player)
local r = type(a.regen) == "table" and a.regen or {}
local need = clamp(math.floor(tonumber(r.roll) or 4), 2, 6)
local title = string.format("%s (%d+)", a.label, need)
ACTIVATION.rolling(title)
throwDice(1, colorOf(player), function(faces, digital)
local f = faces[1] or 1
local ok = f >= need and not fighter.outOfAction
local max, cur = tonumber(fighter.wounds.max) or 0, tonumber(fighter.wounds.current) or 0
local n = ok and math.min(math.max(0, max - cur), math.max(1, math.floor(tonumber(r.heal) or 1))) or 0
local ink = ok and COL.valueUp or COL.valueMod
ACTIVATION.showDice{ title = title, kind = "d6", faces = { f }, hl = ink,
sum = n > 0 and "+" .. n or nil, sumInk = ink }
if n > 0 then setWounds(cur + n) end
local what = not ok and "no wound regained"
or n == 0 and "no wound lost to regain"
or string.format("regains %d wound%s (%d/%d)", n, n == 1 and "" or "s", cur + n, max)
chat(string.format("%s - %s: %d -- %s%s", fighter.name, title, f, what, digital and " (rolled digitally)" or ""),
rgbOf(ink))
end, "d6", title)
end
function ACTIVATION.insane(player, go)
if conditionCount("insanity") <= 0 then return go() end
local title, color = "Insanity", colorOf(player)
ACTIVATION.rolling(title)
throwDice(1, color, function(faces, digital)
local f = faces[1] or 1
ACTIVATION.showDice{ title = title, kind = "d6", faces = { f } }
ACTIVATION.say(title, { tostring(f) }, f, { color = color, digital = digital })
__nqs_mundane_bus.test("Insanity", { f }, "D6", { outcome = { result = f }, by = color or player })
onInsanityRolled(player, { face = f, digital = digital })
ACTIVATION.later(ACTIVATION.roll, go)
end, "d6", title)
end
function ACTIVATION.comedown(player, go, round)
local was = fighter.boosted
if type(was) ~= "table" or next(was) == nil then return go() end
local due, ends = {}, {}
for _, a in ipairs(select(2, SKILL.split())) do
if was[a.key] and (a.round == true) == (round == true) then
ends[#ends + 1] = a
if type(a.reaction) == "table" then due[#due + 1] = a
else chat(string.format("%s - %s wears off", fighter.name, a.label)) end
end
end
for k in pairs(was) do
local found = false
for _, a in ipairs(select(2, SKILL.split())) do found = found or a.key == k end
if not found and not round then was[k] = nil end
end
for _, a in ipairs(ends) do was[a.key] = nil end
if next(was) == nil then fighter.boosted = nil end
if #ends == 0 then return go() end
ui.drawStats()
SKILL.drawBar()
ui.drawActions()
if #due == 0 then return go() end
local function limit(a) return clamp(math.floor(tonumber(a.reaction.roll) or 1), 1, 5) end
local function badOn(a, f)
local from = tonumber(a.reaction.from)
if from then return f >= from end
return f <= limit(a)
end
local function safe(a)
local from = tonumber(a.reaction.from)
if from then return from <= 2 and "never" or from == 3 and "1-2" or string.format("1-%d", from - 1) end
return string.format("%d+", limit(a) + 1)
end
local title = #due == 1 and string.format("%s (%s)", due[1].label, safe(due[1])) or "Bad Reactions"
ACTIVATION.rolling(title)
throwDice(#due, colorOf(player), function(faces, digital)
local hls, lost, bad1 = {}, 0, nil
for i, a in ipairs(due) do
local f = faces[i] or 1
local bad = badOn(a, f)
local had = math.max(0, (tonumber(fighter.wounds.current) or 0) - lost)
local wounds = bad and math.min(had, math.max(0, math.floor(tonumber(a.reaction.wounds) or 1))) or 0
hls[i] = bad and COL.valueMod or COL.valueUp
chat(string.format("%s - %s (%s): %d -- %s%s", fighter.name, a.label, safe(a), f,
not bad and "wears off, no harm done"
or had <= 0 and "a bad reaction, already at 0 wounds: Injury dice"
or string.format("a bad reaction, loses %d wound%s", wounds, wounds == 1 and "" or "s"),
digital and " (rolled digitally)" or ""), rgbOf(hls[i]))
lost = lost + wounds
if bad then
bad1 = bad1 or { label = a.label, n = 0 }
bad1.n = bad1.n + math.max(1, math.floor(tonumber(a.reaction.wounds) or 1))
end
onBoostEnded(player, { key = a.key, label = a.label, face = f, bad = bad, wounds = wounds, digital = digital })
__nqs_mundane_bus.try(function()
__nqs_mundane_bus.test(tostring(a.label), { f }, "D6", { why = "comedown", direction = "gte",
target = limit(a) + 1, outcome = { passed = not bad, bad = bad or nil, wounds = wounds },
by = player })
end)
end
ACTIVATION.showDice{ title = title, kind = "d6", faces = faces, hls = hls }
if bad1 and not fighter.outOfAction then
local failed = {}
for k = 1, bad1.n do failed[k] = { dmg = 1, l = 1 } end
return __nqs_mundane_bus.within("cause", { roll = tostring(bad1.label) }, function()
return ACTIVATION.damage({ by = fighter.name, weapon = bad1.label, dodged = true, after = go },
failed, ACTIVATION.roll, player)
end)
end
ACTIVATION.later(ACTIVATION.roll, go)
end, "d6", title)
end
function ACTIVATION.spring(player)
return ACTIVATION.agility({ why = "Spring Up", done = function(passed)
if not (passed and fighter.activation == "active" and fighter.lostAction) then return end
fighter.lostAction = nil
fighter.actionsLeft = math.min(2, fighter.actionsLeft + 1)
ui.drawReady()
ui.drawActions()
chat(string.format("%s springs up -- %d action%s left", fighter.name, fighter.actionsLeft,
fighter.actionsLeft == 1 and "" or "s"), rgbOf(statusDef("active").color))
onActionsChanged(fighter.actionsLeft)
end }, player)
end
function ACTIVATION.firstCheck(player, go)
local due = nil
for _, it in ipairs(SKILL.with("firstCheck")) do
if type(it.firstCheck) == "table" and not (fighter.usedOnce or {})[it.key] then due = due or it end
end
if not due then return go() end
fighter.usedOnce = fighter.usedOnce or {}
fighter.usedOnce[due.key] = true
SKILL.drawBurnt()
local c = due.firstCheck
local test = ACTIVATION.rollTest(tostring(c.stat or "Int"), player, { why = due.name, done = function(res, roll)
if not res.passed and c.condition and not fighter.outOfAction then
setCondition(c.condition, true)
local cd = CONDITIONS[indexOf(CONDITIONS, c.condition) or 0]
chat(string.format("%s fails their %s check -- %s", fighter.name, due.name, cd and cd.label or c.condition),
rgbOf(COL.valueMod))
end
ACTIVATION.later(roll, go)
end })
if not test then go() end
end
function ACTIVATION.standsFirm(what)
if fighter.outOfAction then return false end
for _, it in ipairs(SKILL.with("standFirm")) do
if (fighter.boosted or {})[it.key] then
chat(string.format("%s stands firm -- not Suppressed by %s (%s)", fighter.name, tostring(what or "it"),
it.label or it.name), rgbOf(COL.valueUp))
return true
end
end
return false
end
function ACTIVATION.chemSlug(a, player, rgb)
local MOD = rgbOf(COL.valueMod)
local e = ACTIVATION.targets(player, true, true)[1]
if not e then
chat(string.format("%s: %s -- nobody selected", fighter.name, a.label), MOD)
return false
end
if e.foe then
chat(string.format("%s: %s -- %s is no friend", fighter.name, a.label, e.name), MOD)
return false
end
local t = { by = fighter.name, label = a.label, roll = tonumber((a.chemSlug or {}).roll) or 3 }
local done = nil
if e.self then done = chemSlugged(t)
else
local ok, v = ACTIVATION.ask(e.obj, "chemSlugged", t)
done = ok and v == true
end
if not done then
chat(string.format("%s: %s -- %s can't take it", fighter.name, a.label, e.name), MOD)
return false
end
return true
end
function ACTIVATION.slugged()
local c = fighter.chemSlug
return type(c) == "table" and c.state == "on" and not c.used and fighter.activation == "active"
end
function ACTIVATION.slugEnd(go)
local c = fighter.chemSlug
if not (type(c) == "table" and c.state == "on") then return false end
fighter.chemSlug = nil
if fighter.outOfAction then return false end
local low = clamp(math.floor(tonumber(c.roll) or 3), 1, 5)
local label = tostring(c.label or "Chem Slug")
local title = string.format("%s (%d+)", label, low + 1)
ACTIVATION.rolling(title)
throwDice(1, nil, function(faces, digital)
local f = faces[1] or 1
local bad = f <= low
ACTIVATION.showDice{ title = title, kind = "d6", faces = { f }, hl = bad and COL.valueMod or COL.valueUp }
chat(string.format("%s - %s (%d+): %d -- %s%s", fighter.name, label, low + 1, f,
bad and "a bad reaction, a hit that wounds, no save" or "wears off, no harm done",
digital and " (rolled digitally)" or ""), rgbOf(bad and COL.valueMod or COL.valueUp))
if bad and not fighter.outOfAction then
return ACTIVATION.damage({ by = c.by, weapon = label, dodged = true, after = go },
{ { dmg = 1, l = 1 } }, ACTIVATION.roll, nil)
end
ACTIVATION.later(ACTIVATION.roll, go)
end, "d6", title)
return true
end
function ACTIVATION.shockwave(a, player)
local sw = type(a.shockwave) == "table" and a.shockwave or {}
local range, need = tonumber(sw.range) or 6, tonumber(sw.need) or 6
local s = statNumber("S") or 0
local title = string.format("%s (D6 + S%d, %d+)", a.label, s, need)
local UP, MOD = COL.valueUp, COL.valueMod
ACTIVATION.rolling(title)
throwDice(1, colorOf(player), function(faces, digital)
local f = faces[1] or 1
local total = f + s
local ok = total >= need
ACTIVATION.showDice{ title = title, kind = "d6", faces = { f }, hl = ok and UP or MOD,
sum = "∑" .. total, sumInk = ok and UP or MOD }
local caught = {}
if ok then
for _, e in ipairs(ACTIVATION.allWithin(range)) do
if e.status == "active" then caught[#caught + 1] = e end
end
end
local what = not ok and "not enough, nobody Suppressed"
or #caught == 0 and string.format('nobody Active within %g"', range)
or ACTIVATION.nameList(caught) .. " Suppressed"
chat(string.format("%s - %s: %d + S%d = %d -- %s%s", fighter.name, a.label, f, s, total, what,
digital and " (rolled digitally)" or ""), rgbOf(ok and UP or MOD))
for _, e in ipairs(caught) do
ACTIVATION.ask(e.obj, "shockwaveHit", { by = fighter.name, label = a.label })
end
end, "d6", title)
return true
end
function ACTIVATION.flex(a, player)
local fx = type(a.flex) == "table" and a.flex or {}
local range = tonumber(fx.range) or 1
local list = ACTIVATION.allWithin(range)
if #list == 0 then
chat(string.format('%s: %s -- nobody within %g"', fighter.name, a.label, range), rgbOf(COL.valueMod))
return 0
end
for _, e in ipairs(list) do
ACTIVATION.ask(e.obj, "flexed", { by = fighter.name, label = a.label, stat = fx.stat or "S",
color = colorOf(player) })
end
return #list
end
function chemSlugged(t)
t = type(t) == "table" and t or {}
if fighter.outOfAction then return false end
local low = clamp(math.floor(tonumber(t.roll) or 3), 1, 5)
fighter.chemSlug = { state = "waiting", by = t.by and tostring(t.by) or nil, label = tostring(t.label or "Chem Slug"),
roll = low }
chat(string.format("%s is dosed by %s's %s -- their next activation's first action costs one less, "
.. "then a D6: 1-%d hurts", fighter.name, tostring(t.by or "?"), fighter.chemSlug.label, low), rgbOf(COL.valueUp))
flash(self, rgbOf(COL.valueUp))
return true
end
function shockwaveHit(t)
t = type(t) == "table" and t or {}
if fighter.outOfAction or fighter.status ~= "active" then return false end
local what = string.format("%s's %s", tostring(t.by or "?"), tostring(t.label or "Shockwave"))
if ACTIVATION.standsFirm(what) then return false end
local rgb = rgbOf(statusDef("suppressed").color)
setStatus({ key = "suppressed", quiet = true })
chat(string.format("%s is Suppressed by %s", fighter.name, what), rgb)
flash(self, rgb)
return true
end
function flexed(t)
t = type(t) == "table" and t or {}
if fighter.outOfAction then return false end
local what = string.format("%s's %s", tostring(t.by or "?"), tostring(t.label or "Flex"))
local test = ACTIVATION.rollTest(tostring(t.stat or "S"), t.color, { why = what, done = function(res, roll)
if res.passed or fighter.outOfAction then
if res.passed then chat(string.format("%s holds their ground against %s", fighter.name, what), rgbOf(COL.valueUp)) end
return
end
ACTIVATION.later(roll, function()
if fighter.outOfAction then return end
local title = ACTIVATION.halvedTitle("Pushed back", 3)
ACTIVATION.rolling(title)
throwDice(1, t.color, function(faces, digital)
local f = faces[1] or 1
local n = ACTIVATION.dieValue(f, 3)
ACTIVATION.showDice{ title = title, kind = "d6", faces = { f },
sum = n .. '"', sumInk = COL.diceKnock }
chat(string.format('%s is pushed back %d" (a %d halved) by %s%s', fighter.name, n, f, what,
digital and " (rolled digitally)" or ""), rgbOf(COL.diceKnock))
flash(self, rgbOf(COL.diceKnock))
end, "d6", title)
end)
end })
return test or false
end
function ACTIVATION.purple(msg) chat(msg, rgbOf(COL.wyrdInk)) end
function ACTIVATION.wyrdCan()
if fighter.outOfAction or fighter.status == "seriously_injured" then return false end
if fighter.category == "wyrd" then return true end
return SKILL.hasWyrd()
end
function ACTIVATION.wyrdState()
if type(fighter.wyrd) ~= "table" then fighter.wyrd = {} end
return fighter.wyrd
end
function ACTIVATION.wyrdMark()
local on = type(fighter.wyrd) == "table" and fighter.wyrd.power ~= nil
if (conditionCount("maintaining_power") > 0) ~= on and indexOf(CONDITIONS, "maintaining_power") then
setCondition("maintaining_power", on)
end
end
function ACTIVATION.wyrdDraw()
ACTIVATION.wyrdMark()
ACTIVATION.powerMark()
SKILL.drawWyrd()
ui.drawActions()
local fire = ACTIVATION.traitsNow()
if SKILL.arm(fighter) or fire ~= ACTIVATION.fireShown then
ACTIVATION.fireShown = fire
refresh()
return
end
ui.drawStats()
TRAIT_RULES.drawWeapons()
end
function ACTIVATION.traitsNow()
local b = ACTIVATION.jumping()
return table.concat({ ACTIVATION.fireOf() or "", ACTIVATION.mantleOn() or "",
(b and b.unstable) and "unstable" or "" }, "|")
end
function ACTIVATION.traitsCheck()
local now = ACTIVATION.traitsNow()
if now == ACTIVATION.fireShown then return false end
ACTIVATION.fireShown = now
refresh()
return true
end
function ACTIVATION.mantleOn()
if fighter.activation ~= "active" or fighter.outOfAction then return nil end
local it = SKILL.with("activeMelee")[1]
return it and tostring(it.activeMelee) or nil
end
function ACTIVATION.mantleTrait(p)
if not (p and isMelee(p)) then return nil end
local trait = ACTIVATION.mantleOn()
if not trait then return nil end
local word = trimText(trait:match("^([^%(]*)") or trait):lower()
if word ~= "" and ("," .. tostring(p.traits or "") .. ","):lower():find(",%s*" .. word:gsub("%p", "%%%0") .. "[%s,%(]") then
return nil
end
return trait
end
function ACTIVATION.powerOf(key)
for _, a in ipairs(select(2, SKILL.split())) do
if a.key == key and a.type == "wyrd" and a.kind == "skill" then return a end
end
end
function ACTIVATION.continuous(a) return tostring(a.cost or ""):upper():find("/C", 1, true) ~= nil end
function ACTIVATION.maintainable()
local w = fighter.wyrd
return type(w) == "table" and w.power and ACTIVATION.powerOf(w.power) or nil
end
function ACTIVATION.wyrdRefuses(a)
if not ACTIVATION.wyrdCan() then
return string.format("%s can't use Wyrd powers right now", fighter.name)
end
if a.key == "maintain_control_s" or a.key == "maintain_control_f" then
if not ACTIVATION.maintainable() then
return string.format("%s has no Continuous power in effect -- nothing to maintain", fighter.name)
elseif fighter.activation ~= "active" then
return string.format("%s can only maintain a power during their activation", fighter.name)
end
end
return nil
end
function ACTIVATION.wyrdExpire(how)
local w = fighter.wyrd
if type(w) ~= "table" or not w.power then return end
local a = ACTIVATION.powerOf(w.power)
ACTIVATION.unhex(w)
w.power, w.cast, w.held, w.flaming, w.choosing = nil, nil, nil, nil, nil
ACTIVATION.purple(string.format("%s's %s ends%s", fighter.name, a and a.label or "Wyrd power", how or ""))
end
function ACTIVATION.wyrdStart()
local w = fighter.wyrd
if type(w) ~= "table" then return end
w.cast, w.held, w.concentrate, w.locked = nil, nil, nil, nil
if next(w) == nil then fighter.wyrd = nil end
ACTIVATION.wyrdDraw()
end
function ACTIVATION.wyrdEnd()
ACTIVATION.disruptCancel("the activation is over")
local w = fighter.wyrd
if type(w) ~= "table" then return end
if w.power and not (w.held or (w.cast and CFG.powersLastNext)) then
ACTIVATION.wyrdExpire(" with their activation")
end
w.cast, w.held, w.concentrate, w.locked = nil, nil, nil, nil
if next(w) == nil then fighter.wyrd = nil end
ACTIVATION.wyrdDraw()
end
function ACTIVATION.wyrdDrop()
ACTIVATION.disruptCancel("they can't cast any more")
if type(fighter.wyrd) ~= "table" then return end
ACTIVATION.wyrdExpire()
fighter.wyrd = nil
ACTIVATION.wyrdDraw()
end
function getWyrd()
local w = fighter.wyrd or {}
return { power = w.power, cast = w.cast == true, held = w.held == true,
concentrate = w.concentrate == true, locked = w.locked == true,
flaming = w.flaming, choosing = w.choosing == true, visions = w.visions ~= nil,
hexes = RULES.copy(fighter.hexes or {}) }
end
function ACTIVATION.concentrate()
local w = ACTIVATION.wyrdState()
local mod = tonumber(CFG.concentrateMod) or 1
ACTIVATION.purple(w.concentrate
and string.format("%s is concentrating already (%+d)", fighter.name, mod)
or string.format("%s concentrates -- %+d to Willpower checks to manifest powers until their activation ends",
fighter.name, mod))
w.concentrate = true
end
function ACTIVATION.cast(a, player)
local color = colorOf(player)
local item, aim = ACTIVATION.item(a.key), nil
if item and item.target then
local why = nil
aim, why = ACTIVATION.aimFor(item, player)
if not aim then
ACTIVATION.purple(string.format("%s's %s: %s -- it will do nothing", fighter.name, a.label, why))
end
end
local function ended(r)
r.key, r.label, r.continuous = a.key, a.label, ACTIVATION.continuous(a)
onPowerCast(player, r)
end
local function attempt(disrupted)
local w = ACTIVATION.wyrdState()
local conc = w.concentrate and (tonumber(CFG.concentrateMod) or 1) or 0
local pen = disrupted and (tonumber(CFG.disruptMod) or -2) or 0
local why = a.label .. (disrupted and string.format(", disrupted %+d", pen) or "")
.. (conc ~= 0 and string.format(", Concentrate %+d", conc) or "")
local mods = {}
if pen ~= 0 then mods[#mods + 1] = pen end
if conc ~= 0 then mods[#mods + 1] = conc end
ACTIVATION.petCheck(false)
local test = ACTIVATION.rollTest("Wil", player, { why = why, mods = mods, natural = true, label = "Manifesting",
reroll = ACTIVATION.petReroll("castReroll", true),
ink = COL.wyrdInk, done = function(test, roll)
local ok, n = test.passed == true, test.natural
if fighter.outOfAction or fighter.status == "seriously_injured" then ok = false end
ACTIVATION.purple(string.format("%s %s %s%s", fighter.name, ok and "manifests" or "fails to manifest", a.label,
n and string.format(" (a natural %d)", n) or ""))
if n then ACTIVATION.purple(string.format("%s suffers Perils of the Warp!", fighter.name)) end
if ok and ACTIVATION.continuous(a) then
local st = ACTIVATION.wyrdState()
if st.power and st.power ~= a.key then ACTIVATION.wyrdExpire() end
st.power, st.cast, st.held = a.key, true, nil
ACTIVATION.wyrdDraw()
end
if ok then ACTIVATION.manifest(a, player, aim, roll) end
ended({ manifested = ok, natural = n, disrupted = disrupted or false, face = test.faces and test.total })
end })
if not test then
ACTIVATION.purple(string.format("%s has no Willpower to cast %s with", fighter.name, a.label))
ended({ manifested = false, disrupted = disrupted or false })
end
end
local foes = ACTIVATION.wyrdCan() and ACTIVATION.disrupters() or {}
if #foes == 0 then return attempt(false) end
local pending = ACTIVATION.disrupts
if not pending then pending = { n = 0 }; ACTIVATION.disrupts = pending end
pending.n = pending.n + 1
local token = pending.n
local okG, guid = pcall(function() return self.getGUID() end)
local d = { objs = {}, left = 0, cast = attempt, label = a.label }
function d.result(res)
local foeName = tostring(res.name or "an enemy Wyrd")
if res.passed and res.natural == 2 then
ACTIVATION.purple(string.format("%s disrupts %s's %s (a natural 2) -- it is not manifested",
foeName, fighter.name, a.label))
ended({ manifested = false, disrupted = true, disruptedBy = foeName, natural = nil })
elseif res.passed then
ACTIVATION.purple(string.format("%s disrupts %s's %s -- %s's Willpower check is at %+d", foeName,
fighter.name, a.label, fighter.name, tonumber(CFG.disruptMod) or -2))
attempt(true)
else
ACTIVATION.purple(string.format("%s fails to disrupt %s's %s", foeName, fighter.name, a.label))
attempt(false)
end
end
pending[token] = d
for _, foe in ipairs(foes) do
local asked, took = ACTIVATION.ask(foe.obj, "disruptAsk", { by = okG and guid or nil, token = token,
caster = fighter.name, power = a.label, color = color })
if asked and took then
d.objs[#d.objs + 1], d.left = foe.obj, d.left + 1
d.names = d.names or {}
d.names[#d.names + 1] = foe
flash(foe.obj, rgbOf(COL.wyrdInk))
end
end
if d.left == 0 then
pending[token] = nil
return attempt(false)
end
ACTIVATION.purple(string.format("%s casts %s -- %s may disrupt it", fighter.name, a.label, ACTIVATION.nameList(d.names)))
if ACTIVATION.roll and not ACTIVATION.roll.rolling then ACTIVATION.hideDice() end
ACTIVATION.openCheck({ test = "question", skip = true, title = CFG.disruptWait, item = a.label, disrupt = token,
done = function() ACTIVATION.disruptSkip(token) end })
end
function ACTIVATION.disruptOver(token)
local pending = ACTIVATION.disrupts
local d = pending and pending[token]
if not d then return nil end
pending[token] = nil
local n = ACTIVATION.nerve
if n and n.disrupt == token then closeNerve() end
return d
end
function ACTIVATION.disruptCloseAll(d, token, but)
local okG, guid = pcall(function() return self.getGUID() end)
for _, obj in ipairs(d.objs) do
local okO, g = pcall(function() return obj.getGUID() end)
if not (but and okO and g == but) then
ACTIVATION.ask(obj, "disruptClose", { by = okG and guid or nil, token = token })
end
end
end
function ACTIVATION.disruptSkip(token)
local d = ACTIVATION.disruptOver(token)
if not d then return false end
ACTIVATION.disruptCloseAll(d, token)
ACTIVATION.purple(string.format("%s skips the disruption of %s", fighter.name, d.label))
d.cast(false)
return true
end
function ACTIVATION.disruptCancel(why)
local n = 0
for token, d in pairs(ACTIVATION.disrupts or {}) do
if type(d) == "table" and ACTIVATION.disruptOver(token) then
ACTIVATION.disruptCloseAll(d, token)
ACTIVATION.purple(string.format("%s's %s is called off -- %s", fighter.name, d.label, tostring(why or "the activation is over")))
n = n + 1
end
end
return n
end
function disruptClaim(t)
local pending = ACTIVATION.disrupts
local d = type(t) == "table" and pending and pending[t.token]
if not d or d.claimed then return false end
d.claimed = tostring(t.name or "an enemy Wyrd")
ACTIVATION.disruptCloseAll(d, t.token, t.from)
ACTIVATION.purple(string.format("%s tries to disrupt %s's %s", d.claimed, fighter.name, d.label))
return true
end
function disruptDecline(t)
local pending = ACTIVATION.disrupts
local d = type(t) == "table" and pending and pending[t.token]
if not d or d.claimed then return false end
d.left = d.left - 1
if d.left > 0 then return true end
ACTIVATION.disruptOver(t.token)
ACTIVATION.purple(string.format("Nobody disrupts %s's %s", fighter.name, d.label))
d.cast(false)
return true
end
function disruptResult(t)
local d = type(t) == "table" and ACTIVATION.disruptOver(t.token)
if not d then return false end
d.result(t)
return true
end
function disruptCast(t)
if type(t) ~= "table" or not ACTIVATION.wyrdCan() or not statNumber("Wil") then return false end
return ACTIVATION.disruptRoll(t)
end
function disruptAsk(t)
if type(t) ~= "table" or not ACTIVATION.wyrdCan() or not statNumber("Wil") then return false end
local okO, caster = pcall(function() return t.by and getObjectFromGUID(t.by) end)
caster = okO and caster or nil
if ACTIVATION.roll and not ACTIVATION.roll.rolling then ACTIVATION.hideDice() end
ACTIVATION.openCheck({ test = "question", yes = true, title = CFG.disruptAsk, item = tostring(t.power or "Wyrd power"),
obj = caster, ink = rgbOf(COL.wyrdInk), disruptBy = t.by, disruptToken = t.token,
done = function(yes)
if not caster then return end
if not yes then return ACTIVATION.ask(caster, "disruptDecline", { token = t.token }) end
local okG, me = pcall(function() return self.getGUID() end)
local ok, mine = ACTIVATION.ask(caster, "disruptClaim", { token = t.token, name = fighter.name,
from = okG and me or nil })
if not (ok and mine) then
ACTIVATION.purple(string.format("%s is too late to disrupt %s's %s", fighter.name,
tostring(t.caster or "the caster"), tostring(t.power or "power")))
return
end
if not ACTIVATION.disruptRoll(t) then
ACTIVATION.ask(caster, "disruptResult", { token = t.token, name = fighter.name, passed = false })
end
end })
return true
end
function disruptClose(t)
local n = ACTIVATION.nerve
if not (type(t) == "table" and n and n.disruptToken == t.token and n.disruptBy == t.by) then return false end
closeNerve()
return true
end
function ACTIVATION.disruptRoll(t)
local title = tostring(t.power or "Wyrd power")
local test = ACTIVATION.rollTest("Wil", t.color, { why = title, natural = true, label = "Disrupt", ink = COL.wyrdInk,
done = function(test, roll)
if test.natural then
ACTIVATION.purple(string.format("%s suffers Perils of the Warp!", fighter.name))
end
ACTIVATION.later(roll, function()
local okO, caster = pcall(function() return t.by and getObjectFromGUID(t.by) end)
if okO and caster then
ACTIVATION.ask(caster, "disruptResult", { token = t.token, name = fighter.name,
passed = test.passed == true, natural = test.natural })
end
end)
end })
return test ~= nil
end
function ACTIVATION.maintain(a, player)
local w = ACTIVATION.wyrdState()
local power = ACTIVATION.maintainable()
if a.key == "maintain_control_f" then w.locked = true end
ACTIVATION.wyrdDraw()
if not power then return end
local mod = a.key == "maintain_control_s" and (tonumber(CFG.maintainMod) or 3) or 0
local test = ACTIVATION.rollTest("Wil", player, { mods = mod ~= 0 and { mod } or {}, ink = COL.wyrdInk, label = "Maintaining",
why = power.label .. ", Maintain Control" .. (mod ~= 0 and string.format(" %+d", mod) or ""),
done = function(test)
if fighter.wyrd ~= w or w.power ~= power.key or fighter.activation ~= "active" then return end
if test.passed then
w.held = true
ACTIVATION.purple(string.format("%s keeps control of %s until the end of their next activation", fighter.name, power.label))
else
ACTIVATION.purple(string.format("%s loses control of %s -- it ends with their activation", fighter.name, power.label))
end
ACTIVATION.wyrdDraw()
end })
if not test then
ACTIVATION.purple(string.format("%s has no Willpower to maintain %s with", fighter.name, power.label))
end
end
ACTIVATION.STATLINE = { "M", "WS", "BS", "S", "T", "W", "I", "A", "Sv", "Ld", "Cl", "Wil", "Int" }
function ACTIVATION.item(key)
for _, it in ipairs(SKILL.owned()) do
if it.key == key and it.kind == "skill" and it.type == "wyrd" then return it end
end
end
function ACTIVATION.liveField(field)
for _, it in ipairs(SKILL.with(field)) do
if SKILL.live(it) then return it end
end
end
function ACTIVATION.hexId(key)
local ok, g = pcall(function() return self.getGUID() end)
return tostring(ok and g or fighter.name) .. ":" .. tostring(key)
end
function ACTIVATION.modsText(mods)
local parts = {}
for _, k in ipairs(ACTIVATION.STATLINE) do
local n = tonumber((mods or {})[k]) or 0
if n ~= 0 then
parts[#parts + 1] = string.format("%+d %s", STAT.better(k, n) and math.abs(n) or -math.abs(n), k)
end
end
return table.concat(parts, ", ")
end
function ACTIVATION.auraOf()
local it = ACTIVATION.wyrdCan() and ACTIVATION.liveField("aura")
if not it then return nil end
local a, lend = it.aura, nil
for _, k in ipairs(type(a.lend) == "table" and a.lend or {}) do
local n = statNumber(k)
if n then lend = lend or {}; lend[k] = n end
end
return { { id = ACTIVATION.hexId(it.key), label = it.name, side = a.side or "friends",
range = tonumber(a.range), mods = a.mods, lend = lend } }
end
function ACTIVATION.gearAuras()
if fighter.outOfAction then return nil end
local out = nil
local ok, guid = pcall(function() return self.getGUID() end)
for _, it in ipairs(SKILL.with("aura")) do
if it.kind == "wargear" and type(it.aura) == "table" then
out = out or {}
out[#out + 1] = { id = "gear_" .. it.key .. (ok and guid and "_" .. tostring(guid) or ""), label = it.name,
side = it.aura.side or "friends", range = tonumber(it.aura.range), mods = it.aura.mods,
gear = true, once = "gear_" .. it.key }
end
end
return out
end
function ACTIVATION.allAuras()
local power, gear = ACTIVATION.auraOf(), ACTIVATION.gearAuras()
if not gear then return power end
for _, a in ipairs(power or {}) do gear[#gear + 1] = a end
return gear
end
function ACTIVATION.powerMark()
local wy = fighter.wyrd
local want = ACTIVATION.allAuras() ~= nil or ACTIVATION.liveField("rerollHits") ~= nil
or (ACTIVATION.wyrdCan() and type(wy) == "table" and wy.visions ~= nil)
local ok, has = pcall(function() return self.hasTag(CFG.wyrdTag) end)
if not ok or has == want then return end
pcall(function()
if want then self.addTag(CFG.wyrdTag) else self.removeTag(CFG.wyrdTag) end
end)
end
function ACTIVATION.flameTrait(w)
local wy = fighter.wyrd
if not (w and type(wy) == "table" and wy.flaming and w.name == wy.flaming) then return nil end
local it = ACTIVATION.liveField("flaming")
return it and tostring(it.flaming) or nil
end
function ACTIVATION.fireOf()
local wy, it = fighter.wyrd, ACTIVATION.liveField("flaming")
if not (it and type(wy) == "table" and wy.flaming) then return nil end
return tostring(wy.flaming) .. "|" .. tostring(it.flaming)
end
function ACTIVATION.flame(slot)
local w, wy, it = weaponAt(slot), fighter.wyrd, ACTIVATION.liveField("flaming")
if not (w and it and type(wy) == "table" and TRAIT_RULES.melee(w)) then return false end
wy.choosing, wy.flaming = nil, w.name
ACTIVATION.purple(string.format("%s's %s gains %s (%s)", fighter.name, TRAIT_RULES.name(w), it.flaming, it.name))
ACTIVATION.wyrdDraw()
return true
end
function ACTIVATION.unhex(w)
for guid, id in pairs((type(w) == "table" and w.hexed) or {}) do
local okS, me = pcall(function() return self.getGUID() end)
if okS and me == guid then
wyrdHex({ id = id, value = false })
else
local ok, obj = pcall(function() return getObjectFromGUID(guid) end)
if ok and obj then ACTIVATION.ask(obj, "wyrdHex", { id = id, value = false }) end
end
end
if type(w) == "table" then w.hexed = nil end
end
function ACTIVATION.manifest(a, player, aim, roll)
local it = ACTIVATION.item(a.key)
if not it then return end
local P, name, st = ACTIVATION.purple, fighter.name, ACTIVATION.wyrdState()
local parts = {}
local stats = ACTIVATION.modsText(it.maintained)
if stats ~= "" then parts[#parts + 1] = stats end
if tonumber(it.meleeL) then parts[#parts + 1] = string.format("%+d L to melee weapons", tonumber(it.meleeL)) end
if type(it.weapon) == "table" and ACTIVATION.continuous(a) then
parts[#parts + 1] = "equipped with " .. tostring(it.weapon.name or it.name)
end
if it.rerollHits then parts[#parts + 1] = "enemies re-roll their ranged hits" end
if tonumber(it.void) then parts[#parts + 1] = string.format('at Long range to enemies within %s"', it.void) end
if #parts > 0 then
P(string.format("%s's %s: %s%s", name, it.name, table.concat(parts, ", "),
ACTIVATION.continuous(a) and " while it lasts" or ""))
end
if it.flaming then
local melee = {}
for i = 1, weaponCount() do
if TRAIT_RULES.melee(weaponAt(i)) then melee[#melee + 1] = i end
end
if #melee == 0 then
P(string.format("%s has no melee weapon for %s", name, it.name))
elseif #melee == 1 then
ACTIVATION.flame(melee[1])
else
st.choosing = true
P(string.format("%s: click a melee weapon to give it %s (%s)", name, tostring(it.flaming), it.name))
TRAIT_RULES.drawGlows()
end
end
if type(it.aura) == "table" then
local au, names = it.aura, ACTIVATION.auraPush()
local who = (au.side == "enemies" and "enemies" or au.side == "all" and "fighters" or "friends")
.. (tonumber(au.range) and string.format(' within %s"', au.range) or "")
local what = {}
for _, k in ipairs(type(au.lend) == "table" and au.lend or {}) do
if statNumber(k) then what[#what + 1] = string.format("%s %d", k, statNumber(k)) end
end
local text = #what > 0 and string.format("%s may use %s's %s", who, name, table.concat(what, " and "))
or string.format("%s to %s", ACTIVATION.modsText(au.mods), who)
P(string.format("%s's %s: %s while it lasts%s", name, it.name, text,
#names > 0 and " -- " .. ACTIVATION.nameList(names) or ""))
end
if type(it.area) == "table" then
local ar, names = it.area, ACTIVATION.areaHex(it)
local text = ar.oneAction and "one action when activated this round"
or ACTIVATION.modsText(ar.mods) .. " until the end of the round"
P(string.format("%s's %s: %s -- %s", name, it.name, text,
#names > 0 and ACTIVATION.nameList(names)
or string.format('nobody within %s"', tostring(ar.range or "range"))))
end
if type(it.visions) == "table" then
local key = tostring(it.visions.condition or "insanity")
local c = CONDITIONS[indexOf(CONDITIONS, key) or 0]
st.visions = { range = tonumber(it.visions.range) or 3, condition = key, label = it.name }
P(string.format('%s\'s %s: an enemy ending their activation within %s" of %s gains %s this round', name, it.name,
tostring(st.visions.range), name, c and c.label or key))
end
if type(it.target) == "table" then ACTIVATION.hexTarget(it, aim, player, roll) end
ACTIVATION.powerMark()
end
function ACTIVATION.hexTarget(it, aim, player, roll)
local tg, P = it.target, ACTIVATION.purple
if not aim then return end
local purple = rgbOf(COL.wyrdInk)
local function go()
if type(tg.hit) == "table" then
local s = tonumber(tg.hit.S)
P(string.format("%s's %s hits %s (S%s, AP %s, L%s)", fighter.name, it.name, aim.name, tostring(tg.hit.S or "-"),
tonumber(tg.hit.AP) and tonumber(tg.hit.AP) ~= 0 and tostring(tg.hit.AP) or "-", tostring(tg.hit.L or "-")))
flash(aim.obj, purple)
if s and aim.t then
local okG, guid = pcall(function() return aim.obj.getGUID() end)
local okS, mine = pcall(function() return self.getGUID() end)
local ap = tonumber(tg.hit.AP)
rollWounds({ hits = 1, s = s, t = aim.t, weapon = it.name, target = aim.name, by = fighter.name,
guid = okG and guid or nil, from = okS and mine or nil,
ap = ap and ap < 0 and -ap or 0 }, player)
end
return
end
if type(tg.base) == "table" then
local st = ACTIVATION.wyrdState()
local live = st.power == it.key
if live then ACTIVATION.unhex(st) end
local id = ACTIVATION.hexId(it.key)
local ok, took = ACTIVATION.ask(aim.obj, "wyrdHex", { id = id,
value = { label = it.name, by = fighter.name, base = tg.base, turn = not live or nil } })
if not (ok and took) then return end
local okG, guid = pcall(function() return aim.obj.getGUID() end)
if live and okG and guid then st.hexed = { [guid] = id } end
local set = {}
for _, k in ipairs(ACTIVATION.STATLINE) do
local n = tonumber(tg.base[k])
if n then set[#set + 1] = string.format("%s %d%s", k, n, STAT_ROLLS[k] and not STAT_ROLLS[k].under and "+" or "") end
end
P(string.format("%s's %s: %s's %s before modifiers%s", fighter.name, it.name, aim.name, table.concat(set, " and "),
live and " while it lasts" or " until the end of the round"))
flash(aim.obj, purple)
return
end
local ok = ACTIVATION.ask(aim.obj, "wyrdTarget", { by = fighter.name, power = it.name, color = colorOf(player),
suppress = tg.suppress, test = tg.test, ifReady = tg.ifReady, needReady = tg.needReady, fail = tg.fail,
needStatus = tg.needStatus, out = tg.out })
if ok then flash(aim.obj, purple) end
end
if not tg.roll then return ACTIVATION.later(roll, go) end
ACTIVATION.later(roll, function()
local test = ACTIVATION.rollTest(tostring(tg.roll), player, { why = it.name .. " vs " .. aim.name, ink = COL.wyrdInk,
done = function(test, r)
if test.passed then return ACTIVATION.later(r, go) end
P(string.format("%s's %s misses %s", fighter.name, it.name, aim.name))
end })
if not test then P(string.format("%s has no %s for %s", fighter.name, tostring(tg.roll), it.name)) end
end)
end
function wyrdTarget(t)
if type(t) ~= "table" or fighter.outOfAction then return false end
local P, name = ACTIVATION.purple, fighter.name
local power, by = tostring(t.power or "a Wyrd power"), tostring(t.by or "an enemy Wyrd")
if t.needStatus and fighter.status ~= t.needStatus then
P(string.format("%s isn't %s -- %s does nothing", name, statusDef(t.needStatus).label, power))
return false
end
if t.out then
__nqs_mundane_bus.within("cause", { action = power }, function()
setOutOfAction({ value = true, why = string.format("%s by %s", power, by) })
end)
return true
end
if t.needReady and fighter.activation ~= "ready" then
P(string.format("%s isn't Ready -- %s does nothing", name, power))
return false
end
if t.suppress then
if fighter.status == "active" and ACTIVATION.standsFirm(string.format("%s's %s", by, power)) then
elseif fighter.status == "active" then
setStatus({ key = "suppressed", quiet = true })
P(string.format("%s is Suppressed by %s's %s", name, by, power))
else
P(string.format("%s isn't Active -- %s's %s doesn't Suppress them", name, by, power))
end
end
local test = t.test
if test and t.ifReady and fighter.activation ~= "ready" then test = nil end
if not test then return true end
local function failed()
if t.fail == "unready" then
local left = fighter.activation == "ready" and ACTIVATION.loseMark(tostring(power))
if left then
P(string.format("%s loses %s (%s)", name,
left > 0 and string.format("a Ready marker, %d left", left) or "their Ready marker", power))
end
elseif t.fail and indexOf(CONDITIONS, t.fail) then
setCondition(t.fail, true)
P(string.format("%s gains %s (%s)", name, CONDITIONS[indexOf(CONDITIONS, t.fail)].label, power))
end
end
if test == "nerve" then
P(string.format("%s must take a Nerve Check (%s)", name, power))
nerveCheck(t.color)
elseif test == "agility" then
ACTIVATION.agility({ why = power, done = function(passed) if not passed then failed() end end }, t.color)
elseif not ACTIVATION.rollTest(tostring(test), t.color, { why = power, ink = COL.wyrdInk,
done = function(res) if not res.passed then failed() end end }) then
P(string.format("%s has no %s to test -- %s does nothing", name, tostring(test), power))
end
return true
end
function wyrdHex(t)
if type(t) ~= "table" or t.id == nil then return false end
local id = tostring(t.id)
if type(t.value) ~= "table" then
if not (fighter.hexes and fighter.hexes[id]) then return false end
fighter.hexes[id] = nil
if next(fighter.hexes) == nil then fighter.hexes = nil end
else
if fighter.outOfAction then return false end
fighter.hexes = fighter.hexes or {}
fighter.hexes[id] = RULES.copy(t.value)
end
ui.drawStats()
return true
end
function ACTIVATION.turnOver(hand)
ACTIVATION.readyReliables()
local changed = false
for id, h in pairs(fighter.hexes or {}) do
if h.turn or (h.round and not hand) then fighter.hexes[id], changed = nil, true end
end
if fighter.hexes and next(fighter.hexes) == nil then fighter.hexes = nil end
local w = fighter.wyrd
if type(w) == "table" and w.visions then
w.visions = nil
if next(w) == nil then fighter.wyrd = nil end
ACTIVATION.powerMark()
end
if changed then ui.drawStats() end
end
function ACTIVATION.frozen()
for _, h in pairs(fighter.hexes or {}) do
if h.oneAction then return tostring(h.label or "a Wyrd power") end
end
return nil
end
function ACTIVATION.wyrdMoved()
if ACTIVATION.auraOf() then ACTIVATION.auraPush() end
if ACTIVATION.gearAuras() or fighter.gearHexed then ACTIVATION.gearPush() end
ACTIVATION.auraPull()
end
function setMaintained(t, player)
local key, on = t, player
if type(t) == "table" then key, on = t.key, t.value else player = nil end
local a = ACTIVATION.powerOf(tostring(key or ""))
if not (a and ACTIVATION.continuous(a)) then return nil end
local st = ACTIVATION.wyrdState()
if on == nil or type(on) ~= "boolean" then on = st.power ~= a.key end
if not on then
if st.power == a.key then
ACTIVATION.wyrdExpire(" (set by hand)")
ACTIVATION.wyrdDraw()
end
return false
end
if st.power == a.key then return true end
if not ACTIVATION.wyrdCan() then
ACTIVATION.purple(string.format("%s can't use Wyrd powers right now", fighter.name))
return false
end
if st.power then ACTIVATION.wyrdExpire() end
st.power, st.cast, st.held = a.key, fighter.activation == "active" or nil, nil
ACTIVATION.purple(string.format("%s maintains %s (set by hand)", fighter.name, a.label))
ACTIVATION.wyrdDraw()
ACTIVATION.manifest(a, player, nil, nil)
return true
end
function ACTIVATION.fightBackAsk(t, why)
local b = { from = t.from, by = t.by, why = why, state = "asking" }
ACTIVATION.back = b
local ok, obj = pcall(function() return t.from and getObjectFromGUID(t.from) end)
obj = ok and obj or nil
b.obj = obj
chat(string.format("%s is taken Out of Action by %s -- they may Fight Back first", fighter.name,
ACTIVATION.fromText(t)), rgbOf(COL.valueMod))
ACTIVATION.backQuestion(b, "Fight Back?",
"%s fights back -- one attack with a melee or Light weapon, then Out of Action")
local okG, me = pcall(function() return self.getGUID() end)
if obj and okG then ACTIVATION.ask(obj, "fightBackWait", { guid = me }) end
end
function ACTIVATION.backQuestion(b, title, said)
b.state = "asking"
ACTIVATION.openCheck({ test = "question", yes = true, keep = true, fightBack = true, title = title,
obj = b.obj, ink = rgbOf(COL.valueMod),
done = function(yes)
if ACTIVATION.back ~= b then return end
if not yes then return ACTIVATION.backOut() end
b.state = "armed"
chat(string.format(said, fighter.name), rgbOf(COL.valueMod))
TRAIT_RULES.drawGlows()
end })
TRAIT_RULES.drawGlows()
end
function ACTIVATION.extraWeapon(w)
for _, p in ipairs((type(w) == "table" and w.profiles) or {}) do
if (isMelee(p) or hasTrait(p, TRAIT.light)) and TRAIT_RULES.aa(p) then return true end
end
return false
end
function ACTIVATION.backDone()
local b = ACTIVATION.back
if not b then return false end
if not b.extra and not ACTIVATION.extraWeapon(b.weapon) then
for i = 1, weaponCount() do
local w = weaponAt(i)
if w and w ~= b.weapon and ACTIVATION.extraWeapon(w) then
b.extra, b.token, b.weapon = true, nil, nil
ACTIVATION.backQuestion(b, "Additional Attacks?",
"%s fights back with Additional Attacks -- then Out of Action")
return true
end
end
end
return ACTIVATION.backOut()
end
function ACTIVATION.backOut()
local b = ACTIVATION.back
if not b then return false end
ACTIVATION.back = nil
local n = ACTIVATION.nerve
if n and n.fightBack then closeNerve() end
setOutOfAction{ value = true, why = b.why }
if b.explode then ACTIVATION.ask(b.explode.obj, "chemExplode", b.explode.req) end
TRAIT_RULES.drawGlows()
return true
end
ACTIVATION.backs = {}
function fightBackWait(t)
local g = type(t) == "table" and t.guid or t
local ok, obj = pcall(function() return g and getObjectFromGUID(g) end)
if not (ok and obj) then return false end
ACTIVATION.backs[tostring(g)] = obj
return true
end
function ACTIVATION.backsEnd()
local all = ACTIVATION.backs
if not next(all) then return end
ACTIVATION.backs = {}
local ok, me = pcall(function() return self.getGUID() end)
for _, obj in pairs(all) do ACTIVATION.ask(obj, "fightBackEnd", { from = ok and me or nil }) end
end
function fightBackEnd(t)
local b = ACTIVATION.back
local from = type(t) == "table" and t.from or nil
if not b or (from and b.from and from ~= b.from) or b.state == "striking" then return false end
return ACTIVATION.backOut()
end
function getFightBack() return ACTIVATION.back and ACTIVATION.back.state or nil end
function ACTIVATION.endQuestion()
local n = ACTIVATION.nerve
if n and n.test == "question" and not n.cover and not n.fightBack and not n.blast then closeNerve() end
end
function fallingDown(height)
local wings = ACTIVATION.wings
ACTIVATION.wings = nil
if fighter.outOfAction then return nil end
if type(height) == "table" then height = height.value end
local h = clamp(math.floor(tonumber(height) or (CFG.fallLevels or {})[1] or 3), 1, ACTIVATION.FALL_MAX)
ACTIVATION.openCheck({ test = "height", title = "Falling Down", stat = "Height", value = h, wings = wings })
return h
end
function ACTIVATION.fall(player)
local n = ACTIVATION.nerve
if not (n and n.test == "height") or fighter.outOfAction then return nil end
closeNerve()
local height = n.value
ACTIVATION.agility({ why = "Falling Down", pass = n.wings, height = height, done = function(passed, test, who)
__nqs_mundane_bus.within("cause", { action = "Falling Down" }, function()
ACTIVATION.land(height, passed, test, who or player)
end)
end }, player)
return height
end
function ACTIVATION.land(height, passed, test, player)
if fighter.outOfAction then return end
local levels = type(CFG.fallLevels) == "table" and CFG.fallLevels or {}
local low, high = tonumber(levels[1]) or 3, tonumber(levels[2]) or 6
local feet = SKILL.with("fallLess")[1]
local less = feet and math.max(0, tonumber(feet.fallLess) or 0) or 0
local left = height - (passed and (tonumber(CFG.fallSave) or 3) or 0) - less
local level = left <= 0 and 0 or left < low and 1 or left <= high and 2 or 3
local catfall = #SKILL.with("catfall") > 0
local lowered = catfall and level > 1
if lowered then level = level - 1 end
local line = string.format('%s falls %g"', fighter.name, height)
if passed or less > 0 then line = line .. string.format(', counting as %g"', math.max(0, left)) end
if less > 0 then line = line .. string.format(' (%s -%g")', feet.name, less) end
if lowered then line = line .. ", a level less with Catfall" end
local chute = SKILL.with("noFall")[1]
local safe = ACTIVATION.flying() or (chute and chute.name) or nil
local fall = { height = height, counted = math.max(0, left), level = level, catfall = catfall,
passed = passed == true, safe = safe }
if level == 0 then
chat(line .. " -- no harm done", rgbOf(COL.valueUp))
onFallen(player, fall)
return
end
if safe then
chat(line .. string.format(" -- no harm (%s)", safe), rgbOf(COL.valueUp))
onFallen(player, fall)
if fighter.activation == "active" then completeActivation() end
return
end
if level >= 2 then
local had = tonumber(fighter.wounds.current) or 0
line = line .. (had > 0 and " -- loses 1 wound" or " -- already at 0 wounds")
chat(line, rgbOf(COL.valueMod))
if had > 0 then setWounds(had - 1) end
else
chat(line, rgbOf(COL.valueMod))
end
onFallen(player, fall)
if level >= 3 then
setOutOfAction({ value = true, why = string.format('a fall of more than %g"', high) })
elseif level == 2 and ui.hpOut() then
ACTIVATION.later(test and ACTIVATION.roll, function() ACTIVATION.fallInjury(catfall, player) end)
else
ACTIVATION.fallEnd(catfall, player)
end
end
function ACTIVATION.fallInjury(catfall, player)
if fighter.outOfAction then return end
local color = colorOf(player)
local title = ACTIVATION.rollName("injury", 1)
ACTIVATION.rolling(title)
throwDice(1, color, function(faces, digital)
local k = ACTIVATION.INJURY_DICE[faces[1]] or "serious"
local R = ACTIVATION.INJURY[k]
ACTIVATION.say("Falling Down (Injury dice)", {}, R.short, { color = color, digital = digital })
ACTIVATION.showDice{ title = title, kind = "injury", faces = faces, result = k }
__nqs_mundane_bus.try(function()
local dice = __nqs_mundane_bus.diceArray(faces, "INJURY")
if dice[1] then dice[1].used = true end
__nqs_mundane_bus.test("Injury", faces, "INJURY", { dice = dice, why = "Falling Down", chooser = "auto",
outcome = { result = k }, by = color or player })
end)
__nqs_mundane_bus.within("cause", { action = "Falling Down" }, function()
if fighter.outOfAction then return end
if k == "out" then
setOutOfAction({ value = true, why = "injured by the fall" })
return
end
if k == "serious" and fighter.status ~= "seriously_injured" then setStatus("seriously_injured") end
ACTIVATION.fallEnd(catfall, player)
end)
end, "injury", title)
end
function ACTIVATION.fallEnd(catfall, player)
if fighter.outOfAction then return end
local function over()
if not fighter.outOfAction and fighter.activation == "active" then completeActivation(player) end
end
local function down()
if fighter.outOfAction then return end
if fighter.status == "active" and not ACTIVATION.standsFirm("the fall") then setStatus("suppressed") end
over()
end
if not catfall or fighter.status ~= "active" then return down() end
ACTIVATION.agility({ why = "Catfall", after = ACTIVATION.roll, done = function(passed)
if not passed then return down() end
chat(string.format("%s lands on their feet -- not Suppressed", fighter.name), rgbOf(COL.valueUp))
over()
end }, player)
end
ACTIVATION.SHORT = { M = "Mov" }
function ACTIVATION.actionTitle(a, parts, short)
if a.distanceTitle then return a.distanceTitle end
local name = string.format("%s (%s)", a.label, SKILL.costOf(a) or "")
if not parts or #parts == 0 then return name end
local t = name .. " - " .. table.concat(parts, " + ")
if short and not SKILL.titleFits(t) then t = name .. " - " .. table.concat(short, " + ") end
return t
end
function ACTIVATION.bracedMove(a)
if a.key ~= "braced_shot" or #SKILL.with("biceps") == 0 then return nil end
local list = type(CFG.bicepsMove) == "table" and CFG.bicepsMove or { CFG.bicepsMove }
local best, most = nil, nil
for _, key in ipairs(list) do
local v = statNumber(tostring(key))
if v and (most == nil or v > most) then best, most = tostring(key), v end
end
if not best then return nil end
local b = {}
for k, v in pairs(a) do b[k] = v end
b.distance = { { best, 1 } }
if #list > 1 then
local name = STAT.NAMES[best] or best
b.distanceTitle = ACTIVATION.actionTitle(a, { "Best: " .. name }, { "Best: " .. name:sub(1, 3) })
end
return b
end
function ACTIVATION.moveBy(a, player, rgb, head)
if type(a.lines) == "table" and not a.distance then
ACTIVATION.showDice{ title = ACTIVATION.actionTitle(a), faces = {}, lines = a.lines }
chat(head .. " - " .. table.concat(a.lines, ", "), rgb)
return nil
end
local stats, full, short, total, dice, scaled = {}, {}, {}, 0, 0, false
local list = type(a.distance) == "table" and a.distance or {}
for _, d in ipairs(list) do
local what, times = tostring(d[1] or d.stat or ""), tonumber(d[2] or d.times) or 1
local x = times ~= 1 and string.format("%g x ", times) or ""
full[#full + 1] = x .. (STAT.NAMES[what] or what)
short[#short + 1] = x .. (ACTIVATION.SHORT[what] or what)
if what:upper() == "D6" then
dice = dice + math.max(0, math.floor(times))
else
local v = statNumber(what) or 0
total, scaled = total + times * v, scaled or times ~= 1
stats[#stats + 1] = string.format("%s%g%s", x, v, (what == "M" or #list == 1) and '"' or "")
end
end
local title = ACTIVATION.actionTitle(a, #list == 1 and full or short, short)
local function show(faces, digital)
local sum = total
for _, f in ipairs(faces) do sum = sum + f end
local lead = #stats > 0 and table.concat(stats, " + ") or nil
local result = nil
if #stats + #faces > 1 or scaled or #faces > 0 then
if #faces > 0 then lead, result = lead and lead .. " +", string.format('= %g"', sum)
else lead = string.format('%s = %g"', lead, sum) end
end
ACTIVATION.showDice{ title = title, kind = "d6", faces = faces, lead = lead, sum = result, inline = true }
chat(string.format('%s - %g"%s', head, sum, digital and " (rolled digitally)" or ""), rgb)
if #faces > 0 then
__nqs_mundane_bus.send({
kind = "roll",
action = tostring(a.key or "move"),
fighter = fighter and fighter.name or nil,
dice = __nqs_mundane_bus.diceArray(faces, "D6"),
direction = nil,
outcome = { inches = sum, base = total, dice_sum = sum - total },
label = a.label and tostring(a.label) or nil,
by = player,
})
end
return sum
end
if dice == 0 then return show({}) end
ACTIVATION.rolling(title)
throwDice(math.min(dice, ACTIVATION.MAX_SHOWN), colorOf(player), show, "d6", title)
return nil
end
function ACTIVATION.escape(a, player)
if fighter.outOfAction then return false end
local slip = SKILL.with("escapeCold")[1]
if slip then
chat(string.format("%s - %s: Out Cold (%s)", fighter.name, a.label, slip.name), rgbOf(COL.valueUp))
setOutOfAction{ value = true, why = a.label, cold = true }
return false
end
local need = tonumber(a.escape) or 3
local title = string.format("%s (%d+)", a.label, need)
ACTIVATION.rolling(title)
throwDice(1, colorOf(player), function(faces, digital)
local face = tonumber(faces[1]) or 1
local cold = face >= need
local ink = cold and COL.valueUp or COL.valueMod
ACTIVATION.showDice{ title = title, kind = "d6", faces = { face }, hl = ink, inline = true,
sum = cold and "Out Cold" or "Out of Action", sumInk = ink }
chat(string.format("%s - %s: %d (%d+)%s", fighter.name, a.label, face, need,
digital and " (rolled digitally)" or ""), rgbOf(ink))
__nqs_mundane_bus.test(tostring(a.label), { face }, "D6", { direction = "gte", target = need,
outcome = { passed = cold, result = cold and "out_cold" or "out_of_action" }, by = player })
__nqs_mundane_bus.within("cause", { roll = tostring(a.label) }, function()
setOutOfAction{ value = true, why = a.label, cold = cold }
end)
end, "d6", title)
return true
end
function ACTIVATION.coup(player, again)
if fighter.outOfAction then return false end
local aim = again and again.aim or ACTIVATION.target(player)
local s = statNumber("S") or 0
local mod, gang = ACTIVATION.gangMod(CFG.coupGang)
local what = again and "Coup de Grace (Cut-Throat)" or "Coup de Grace"
local tags = {}
if mod ~= 0 then tags[#tags + 1] = string.format("%+d", mod) end
if again then tags[#tags + 1] = "Cut-Throat" end
local title = "Coup de Grace" .. (#tags > 0 and " (" .. table.concat(tags, ", ") .. ")" or "")
local color = colorOf(player)
ACTIVATION.coupThrow({ title = title, s = s, mod = mod, color = color, done = function(f, mine, digital, roll)
local r = { face = f, s = s, mod = mod ~= 0 and mod or nil, total = mine, digital = digital,
rerolled = again ~= nil or nil }
local own = string.format("%d + %dS%s = %d", f, s,
mod ~= 0 and string.format(" %s %d %s", mod > 0 and "+" or "-", math.abs(mod), gang) or "", mine)
local duel = { player = player, aim = aim, r = r, own = own, what = what, color = color }
if not aim then
announce(string.format("%s - Coup de Grace: %s%s", fighter.name, own,
digital and " (rolled digitally)" or ""), color)
__nqs_mundane_bus.test("Coup de Grace", { f }, "D6", { strength = s, modifier = mod ~= 0 and mod or nil,
outcome = { total = mine }, by = color or player })
ACTIVATION.showDice(roll)
onCoupRolled(player, r)
elseif again then
local ink = mine >= again.foe.total and COL.valueUp or COL.valueMod
roll.hls, roll.sumInk = { ink }, ink
ACTIVATION.showDice(roll)
ACTIVATION.coupEnd(duel, again.foe)
else
ACTIVATION.showDice(roll)
ACTIVATION.later(roll, function() ACTIVATION.coupAsk(duel) end)
end
end })
return true
end
function ACTIVATION.coupThrow(o)
ACTIVATION.rolling(o.title)
throwDice(1, o.color, function(faces, digital)
local f = faces[1] or 1
local total = f + o.s + o.mod
local lead = string.format("%d Strength +", o.s)
if o.mod ~= 0 then
lead = string.format("%d Strength %s %d +", o.s, o.mod > 0 and "+" or "-", math.abs(o.mod))
end
o.done(f, total, digital, { title = o.title, kind = "d6", faces = { f }, sum = "∑" .. total, lead = lead })
end, "d6", o.title)
end
function ACTIVATION.coupAsk(duel)
if fighter.outOfAction then return end
local pending = ACTIVATION.coups
if not pending then pending = { n = 0 }; ACTIVATION.coups = pending end
pending.n = pending.n + 1
local token = pending.n
pending[token] = function(foe) ACTIVATION.coupEnd(duel, foe) end
local okG, guid = pcall(function() return self.getGUID() end)
local aim, warn = duel.aim, rgbOf(COL.valueMod)
local can = ACTIVATION.has(aim.obj, "coupDefend")
local asked, took = false, nil
if can then
asked, took = ACTIVATION.ask(aim.obj, "coupDefend", { by = okG and guid or nil, token = token,
attacker = fighter.name, total = duel.r.total, color = duel.color })
end
if not (asked and took) then
pending[token] = nil
chat(string.format(can and "%s's card couldn't roll -- its die is rolled on %s's card"
or "%s's card is out of date and can't roll for itself -- its die is rolled on %s's card"
.. " (cards are brought up to date by the Controller's next round, or by importing again)",
aim.name, fighter.name), warn)
return ACTIVATION.coupHere(duel)
end
Wait.time(function()
if not pending[token] then return end
pending[token] = nil
chat(string.format("%s's card didn't answer -- its die is rolled on %s's card", aim.name, fighter.name), warn)
ACTIVATION.coupHere(duel)
end, (tonumber(CFG.diceWait) or 45) + 15)
end
function ACTIVATION.coupHere(duel)
local aim, mine = duel.aim, duel.r.total
local s = tonumber(aim.s) or 0
ACTIVATION.coupThrow({ title = "Coup de Grace: " .. aim.name, s = s, mod = 0, color = duel.color,
done = function(f, theirs, digital, roll)
local ink = theirs > mine and COL.valueUp or COL.valueMod
roll.hls, roll.sumInk = { ink }, ink
ACTIVATION.showDice(roll)
ACTIVATION.coupEnd(duel, { face = f, s = s, total = theirs, digital = digital, roll = roll })
end })
end
function ACTIVATION.coupEnd(duel, foe)
local aim, r, player = duel.aim, duel.r, duel.player
local ff, foeS, theirs = tonumber(foe.face) or 1, tonumber(foe.s) or 0, tonumber(foe.total) or 0
r.target, r.foeFace, r.foeS, r.foeTotal, r.out = aim.name, ff, foeS, theirs, r.total >= theirs
local reroll = not r.out and not r.rerolled and #SKILL.with("cutThroat") > 0
local ink = r.out and COL.valueUp or COL.valueMod
chat(string.format("%s - %s vs %s: %s against %d + %dS = %d%s%s", fighter.name, duel.what, aim.name, duel.own,
ff, foeS, theirs, r.out and "" or reroll and " -- rolled again with Cut-Throat"
or string.format(" -- %s holds on", aim.name), (r.digital or foe.digital) and " (rolled digitally)" or ""),
rgbOf(ink))
__nqs_mundane_bus.try(function()
local okG, guid = pcall(function() return aim.obj.getGUID() end)
local dice = __nqs_mundane_bus.diceArray({ r.face, ff }, "D6")
if dice[1] and dice[2] then dice[1].as, dice[2].as = "attacker", "defender" end
__nqs_mundane_bus.test("Coup de Grace", nil, nil, {
dice = dice, strength = r.s, modifier = r.mod, target_fighter = aim.name, target_guid = okG and guid or nil,
target_strength = foeS, reroll = r.rerolled, reroll_why = r.rerolled and "Cut-Throat" or nil,
outcome = { passed = r.out, total = r.total, foe_total = theirs, out_of_action = r.out,
cut_throat = reroll or nil },
by = duel.player or duel.color,
})
end)
if r.out then
ACTIVATION.ask(aim.obj, "setOutOfAction", { value = true, why = "Coup de Grace by " .. fighter.name })
end
onCoupRolled(player, r)
if reroll then
local theirRoll = { face = ff, s = foeS, total = theirs, digital = foe.digital }
local function go() ACTIVATION.coup(player, { aim = aim, foe = theirRoll }) end
if foe.roll then ACTIVATION.later(foe.roll, go) else Wait.time(go, CFG.dicePause or CFG.diceShow) end
end
end
function coupDefend(t)
if type(t) ~= "table" or not tonumber(t.total) or fighter.outOfAction then return false end
local s, mine = statNumber("S") or 0, tonumber(t.total)
ACTIVATION.coupThrow({ title = "Coup de Grace by " .. tostring(t.attacker or "?"), s = s, mod = 0, color = t.color,
done = function(f, total, digital, roll)
local ink = total > mine and COL.valueUp or COL.valueMod
roll.hls, roll.sumInk = { ink }, ink
ACTIVATION.showDice(roll)
local okO, by = pcall(function() return t.by and getObjectFromGUID(t.by) end)
if okO and by then
ACTIVATION.ask(by, "coupResult", { token = t.token, face = f, s = s, total = total, digital = digital })
end
end })
return true
end
function coupResult(t)
local pending = ACTIVATION.coups
local f = type(t) == "table" and pending and pending[t.token]
if not f then return false end
pending[t.token] = nil
f(t)
return true
end
function statTestPasses(test, total)
if test.under then return total <= test.target end
return total >= test.target
end
function getLooks()
local t = {}
for _, k in ipairs(MODEL.LOOKS_KEYS) do t[k] = looks[k] end
return t
end
function setLooks(t)
applyLooks(t)
pcall(function() self.setGMNotes(MODEL.notesWithLooks(self.getGMNotes(), MODEL.formatLooks(getLooks()))) end)
if ui.built then refresh() end
return getLooks()
end
function reloadLooks()
local ok, notes = pcall(function() return self.getGMNotes() end)
applyLooks(ok and MODEL.parseLooks(notes) or nil)
if ui.built then refresh() end
return getLooks()
end
function clearLooks()
pcall(function() self.setGMNotes(MODEL.notesWithLooks(self.getGMNotes(), nil)) end)
return reloadLooks()
end
function setAsset(params)
if type(params) ~= "table" or not params.name then return false end
dynamicAssets[params.name] = params.url or ""
refresh()
return true
end
function showUI(flag)
ui.visible = (flag ~= false)
if ui.built then
setAttr("mundaRoot", "active", ui.visible)
ui.frontSync()
else
refresh()
end
return ui.visible
end
function toggleUI() return showUI(not ui.visible) end
function RULES.fetch()
for _, obj in ipairs(ACTIVATION.controllers()) do
local okC, t = ACTIVATION.ask(obj, "getRules")
if okC and type(t) == "table" then return t end
end
return nil
end
function loadRules()
local function rest()
local out = {}
for part in pairs(RULES.PARTS) do out[part] = RULES.copy(RULES[part]) end
for _, k in ipairs({ "performanceMode", "performanceFor", "qualityFor" }) do out.cfg[k] = nil end
return out
end
local before = rest()
if not RULES.use(RULES.fetch()) then return false end
if RULES.same(before, rest()) then return true end
SKILL.arm(fighter)
if ui.built then ui.why = "rules"; refresh() end
ACTIVATION.drawOutline()
return true
end
__nqs_mundane_bus.card = { setFighter = setFighter }
__nqs_mundane_bus.card.STATE = { hp = true, status = true, condition = true, out_of_action = true }
function __nqs_mundane_bus.try(fn, ...)
local ok, err = pcall(fn, ...)
if not ok and not __nqs_mundane_bus.card.failed then
__nqs_mundane_bus.card.failed = true
pcall(function() log("Mundane card: a bus publish failed, the game goes on: " .. tostring(err)) end)
end
end
function __nqs_mundane_bus.who(p)
if p == nil or p == "" or p == "nil" then return nil end
if type(p) == "table" and p.scripted then return p.by or p.color end
local ok, n = pcall(function()
local pl = p
if type(p) == "string" then
pl = nil
for _, q in ipairs(Player.getPlayers()) do if q.color == p then pl = q end end
if not pl then return p end
end
local s = pl.steam_name
if type(s) == "string" and s ~= "" then return s end
return pl.color
end)
if ok and type(n) == "string" and n ~= "" then return n end
return type(p) == "string" and p or nil
end
function __nqs_mundane_bus.clickerColor(clicker)
local c = __nqs_mundane_bus.card
return colorOf(clicker or c.by or c.last)
end
function __nqs_mundane_bus.send(ev)
local c = __nqs_mundane_bus.card
if ev.fighter == nil and fighter then ev.fighter = fighter.name end
local clicker = c.by or ev.by
if clicker ~= nil then c.last = clicker end
ev.by = __nqs_mundane_bus.who(clicker)
if ev.player == nil then ev.player = __nqs_mundane_bus.clickerColor(clicker) end
if ev.kind == "state_change" and c.STATE[ev.field or ""] and ev.attack_id == nil and ev.cause == nil
and not ev.replay then
if c.attack and os.time() - (c.attackAt or 0) <= (tonumber(CFG.seqStale) or 120) then
ev.attack_id = c.attack
elseif c.cause then ev.cause = c.cause end
end
__nqs_mundane_bus.emit(ev)
end
function __nqs_mundane_bus.test(label, faces, die, ev)
ev = ev or {}
ev.kind, ev.label = "roll", label
ev.action = ev.action or tostring(label):lower()
ev.dice = ev.dice or __nqs_mundane_bus.diceArray(faces or {}, die or "D6")
if type(ev.outcome) ~= "table" or next(ev.outcome) == nil then
local total = 0
for _, f in ipairs(faces or {}) do total = total + (tonumber(f) or 0) end
ev.outcome = { total = total }
end
__nqs_mundane_bus.send(ev)
end
function __nqs_mundane_bus.readiness(why)
if not fighter then return end
local c = __nqs_mundane_bus.card
local now = fighter.activation or "activated"
local key = now .. "|" .. tostring(fighter.grouped == true) .. "|" .. tostring(fighter.readyMarks)
if c.readyKey ~= nil and c.readyKey ~= key then
__nqs_mundane_bus.send({ kind = "state_change", action = "readiness", field = "readiness",
from = c.ready, to = now, grouped = fighter.grouped and true or nil,
ready_marks = tonumber(fighter.readyMarks), why = why or c.why })
end
c.readyKey, c.ready = key, now
end
__nqs_mundane_bus.card.ATTACKS = { fight = true, shoot = true, braced_shot = true, aimed_shot = true }
function __nqs_mundane_bus.action(player, key, params, target, free)
local a = ACTIONS[indexOf(ACTIONS, key) or 0] or SKILL.action(key)
if not params and __nqs_mundane_bus.card.ATTACKS[tostring(key)] then return end
local aims = a and not params and ACTIVATION.aimsAt(a)
if target == nil and aims then
local names = {}
for i, e in ipairs(ACTIVATION.targets(player, true, a.heal ~= nil)) do names[i] = tostring(e.name) end
if aims == "one" then target = names[1]
elseif #names > 0 then params = params or {}; params.targets = names end
end
if free == nil and a and not params then free = SKILL.cost(a) == 0 or nil end
__nqs_mundane_bus.send({ kind = "action", action = a and a.label and tostring(a.label) or tostring(key),
key = tostring(key), target = target, params = params, free = free, by = player })
end
function publishState()
local n = 0
local function put(ev)
ev.kind, ev.replay = "state_change", true
ev.action = ev.action or ev.field
__nqs_mundane_bus.send(ev)
n = n + 1
end
put({ field = "status", to = fighter.status })
put({ field = "hp", to = tonumber(fighter.wounds.current) or 0, max = tonumber(fighter.wounds.max) })
put({ field = "out_of_action", to = fighter.outOfAction == true, out_cold = fighter.outCold or nil })
for key, k in pairs(fighter.conditions or {}) do
local i = indexOf(CONDITIONS, key)
put({ field = "condition", key = tostring(key), to = tonumber(k) or 1,
label = i and CONDITIONS[i].label or nil })
end
put({ field = "readiness", to = fighter.activation or "activated", grouped = fighter.grouped and true or nil,
ready_marks = tonumber(fighter.readyMarks) })
put({ field = "actions_left", to = tonumber(fighter.actionsLeft) or 0, activation = fighter.activation })
for i = 1, 10 do
local w = weaponAt(i)
for k, p in ipairs(w and type(w.profiles) == "table" and w.profiles or {}) do
local st = (p.ammo == "out" or p.ammo == "jam" or p.ammo == "spent") and p.ammo or nil
if st or p.reliableUsed then
put({ field = "weapon", weapon = tostring(TRAIT_RULES.name(w) or w.name or i),
profile = tostring(p.name or k), to = st or "fine",
reliable_used = p.reliableUsed and true or nil })
end
end
end
for key, on in pairs(fighter.burnt or {}) do
if on then put({ field = "item", item = tostring(key), to = "burnt" }) end
end
for key, on in pairs(fighter.usedOnce or {}) do
if on then put({ field = "item", item = tostring(key), to = "used" }) end
end
return n
end
function __nqs_mundane_bus.scripted(t)
if type(t) ~= "table" or not (type(t.targets) == "table" or t.by ~= nil) then return nil end
return { targets = type(t.targets) == "table" and t.targets or {}, by = t.by ~= nil and tostring(t.by) or nil,
color = type(t.color) == "string" and t.color or nil, scripted = true }
end
function __nqs_mundane_bus.selection(player)
if type(player) ~= "table" or not player.scripted then return nil end
local out = {}
for _, g in ipairs(player.targets or {}) do
local ok, obj = pcall(function() return getObjectFromGUID(tostring(g)) end)
if ok and obj then out[#out + 1] = obj end
end
return true, out
end
function __nqs_mundane_bus.attackId(seq, from)
if seq == nil or seq == "" then return nil end
if from == nil or from == "" then
local ok, g = pcall(function() return self.getGUID() end)
from = ok and g or "?"
end
return tostring(from) .. ":" .. tostring(seq)
end
function __nqs_mundane_bus.within(field, v, fn)
local c = __nqs_mundane_bus.card
local was = c[field]
c[field] = v
local ok, r = pcall(fn)
c[field] = was
if not ok then error(r, 0) end
return r
end
function __nqs_mundane_bus.hitRoll(attack, faces, outcome, target, targets, by, why)
local b = attack.bus or {}
local id = __nqs_mundane_bus.attackId(attack.seq)
local names
if type(targets) == "table" and #targets > 0 then
names = {}
for i, n in ipairs(targets) do names[i] = tostring(n) end
end
__nqs_mundane_bus.send({
kind = "roll", action = "hit roll", label = "Hit",
dice = __nqs_mundane_bus.hitDice(faces, b.kinds or {}, b.ammo),
direction = "gte", weapon = b.weapon, target = b.need,
target_fighter = target ~= nil and tostring(target) or nil, targets = names,
outcome = outcome or { rerolled = why or "re-roll" },
reroll = b.reroll and true or nil, reroll_why = b.reroll,
attack_id = id, group = id, by = by,
})
if not outcome then b.reroll = why or "re-roll" return end
local f = b.ammo and faces[b.ammo]
if f and b.ammoNeed then
__nqs_mundane_bus.send({
kind = "roll", action = "ammo roll", label = "Ammo",
dice = { { type = "D6", value = f, face = tostring(f), as = "ammo" } },
direction = "gte", weapon = b.weapon, target = b.ammoNeed,
outcome = { passed = f >= b.ammoNeed, spared = outcome.spared, state = outcome.state },
attack_id = id, group = id, by = by,
})
end
end
function __nqs_mundane_bus.hitDice(faces, kinds, ammo)
local out = {}
for i, f in ipairs(faces) do
if i ~= ammo then
local fp = kinds[i] == "firepower"
out[#out + 1] = { type = fp and "FIREPOWER" or "D6", value = f,
face = fp and __nqs_mundane_bus.faceOf("FIREPOWER", f) or tostring(f),
as = fp and "firepower" or "hit" }
end
end
return out
end
function __nqs_mundane_bus.injuryPools(faces, sizes, kindOf, best)
local rank = best and { injured = 1, serious = 2, out = 3 } or { out = 1, serious = 2, injured = 3 }
local all, sum = {}, 0
for i, n in ipairs(sizes or {}) do all[i], sum = n, sum + n end
if sum < #faces then all[#all + 1] = #faces - sum end
local pools, at = {}, 1
for _, n in ipairs(all) do
if at > #faces then break end
local p = { faces = {} }
for _ = 1, n do
if at > #faces then break end
p.faces[#p.faces + 1] = faces[at]
at = at + 1
end
for i, f in ipairs(p.faces) do
local k = kindOf(f) or "serious"
if not p.used or rank[k] < rank[p.result] then p.used, p.result = i, k end
end
pools[#pools + 1] = p
end
return pools
end
for _, name in ipairs({ "send", "test", "hitRoll", "readiness", "action" }) do
local fn = __nqs_mundane_bus[name]
__nqs_mundane_bus[name] = function(...) __nqs_mundane_bus.try(fn, ...) end
end
function __nqs_mundane_bus.statChanged(field, key, from, to)
if field == "statline" then
from, to = from ~= nil and tostring(from) or nil, to ~= nil and tostring(to) or nil
end
if from == to then return end
__nqs_mundane_bus.send({
kind = "state_change", action = field,
fighter = fighter and fighter.name or nil,
field = field, key = tostring(key), from = from, to = to,
})
end
function __nqs_mundane_bus.baseChanged(base)
local card = __nqs_mundane_bus.card
if not card or type(base) ~= "table" then return end
local sig = string.format("%s|%.4f|%.4f|%s", tostring(base.shape), tonumber(base.length) or 0,
tonumber(base.width) or 0, tostring(base.axis))
local label = MODEL.baseLabel(base)
local was, wasLabel = card.baseSig, card.baseLabel
card.baseSig, card.baseLabel = sig, label
if was ~= sig and ACTIVATION.drawOutline then ACTIVATION.drawOutline(base) end
if was == nil or was == sig then return end
__nqs_mundane_bus.emit({
kind = "state_change", action = "base",
fighter = fighter and fighter.name or nil,
field = "base", from = wasLabel, to = label,
shape = base.shape, length = base.length, width = base.width, axis = base.axis,
})
end
function setFighter(data)
local done = __nqs_mundane_bus.card.setFighter(data)
__nqs_mundane_bus.card.baseSig = nil
__nqs_mundane_bus.card.hp = fighter.wounds.current
__nqs_mundane_bus.card.actionsLeft = fighter.actionsLeft
__nqs_mundane_bus.card.readyKey = nil
__nqs_mundane_bus.readiness()
return done
end
function ACTIVATION.ownerName(f)
f = f or fighter
local o = type(f.owner) == "string" and trimText(f.owner) or ""
if o == "" then
for part in (tostring(f.role or "") .. "•"):gmatch("(.-)•") do
local name = trimText(part):match("^[Oo][Ww][Nn][Ee][Rr]%s*:%s*(.-)$")
if name and trimText(name) ~= "" then o = trimText(name) end
end
end
return o ~= "" and o or nil
end
function ACTIVATION.leash()
local rules = fighter.rules
local memo = ACTIVATION.leashMemo
if memo and memo.rules == rules then return memo.n end
local n = nil
for _, r in ipairs(SKILL.parse(rules)) do
n = n or tonumber(tostring(r):lower():match("^%s*leash%s*range%s*%(?%s*(%d+%.?%d*)"))
end
ACTIVATION.leashMemo = { rules = rules, n = n }
return n
end
ACTIVATION.PET_GIFTS = { "sensorArray", "loyalProtector", "ownerInv", "castReroll", "saveReroll" }
function ACTIVATION.petGives()
if not ACTIVATION.ownerName() then return nil end
local out, off = nil, SKILL.off()
for _, it in ipairs(SKILL.items()) do
for _, k in ipairs(ACTIVATION.PET_GIFTS) do
if it[k] ~= nil and it[k] ~= false and not (out and out[k]) and STAT.works(it, off) then
out = out or {}
out[k] = { name = it.name, value = it[k] }
end
end
end
return out
end
function ACTIVATION.trainer()
local it = SKILL.with("beastTrainer")[1]
if not (it and type(it.beastTrainer) == "table") then return nil end
return { name = it.name, mods = it.beastTrainer }
end
function ACTIVATION.petMark()
if (CFG.petTag or "") == "" then return end
local want = ACTIVATION.ownerName() ~= nil
local ok, has = pcall(function() return self.hasTag(CFG.petTag) end)
if not ok or has == want then return end
pcall(function()
if want then self.addTag(CFG.petTag) else self.removeTag(CFG.petTag) end
end)
end
function ACTIVATION.readyColor()
if fighter.activation == "ready" and (fighter.nextUp or fighter.grouped) then return COL.readyNext or COL.ready end
return COL.ready
end
do
local function anyPets()
local ok, objs = pcall(function() return getObjectsWithTag(CFG.petTag) end)
return ok and type(objs) == "table" and #objs > 0
end
local function shown(l)
if not l then return "" end
local out = {}
local o = l.owner
if o and o.near and o.trainer then out[#out + 1] = "t" .. tostring(o.trainer.name) end
for _, p in ipairs(l.pets or {}) do
local g = p.near and type(p.gives) == "table" and p.gives.ownerInv
if g then out[#out + 1] = "i" .. tostring(g.value) end
end
return table.concat(out, ",")
end
function ACTIVATION.petCheck(tell)
local was, scan = ACTIVATION.leashed, nil
local pet = ACTIVATION.ownerName() ~= nil
if not fighter.outOfAction and (pet or anyPets()) then scan = ACTIVATION.petScan() end
local now = nil
if scan and (scan.owner or (not pet and #scan.pets > 0)) then
local o = scan.owner
now = { pets = {}, owner = o and { name = o.name, obj = o.obj, near = o.near == true, trainer = o.trainer } }
for _, p in ipairs(not pet and scan.pets or {}) do
now.pets[#now.pets + 1] = { name = p.name, obj = p.obj, near = p.near == true, gives = p.gives,
leash = p.leash }
end
end
ACTIVATION.leashed = now
if shown(was) ~= shown(now) then ui.drawStats() end
if tell then
local seen = {}
local function ask(obj)
local ok, g = pcall(function() return obj.getGUID() end)
local key = ok and g or obj
if obj and not seen[key] then
seen[key] = true
ACTIVATION.ask(obj, "checkPets")
end
end
for _, l in ipairs({ was or {}, now or {} }) do
if l.owner then ask(l.owner.obj) end
for _, p in ipairs(l.pets or {}) do ask(p.obj) end
end
end
return scan
end
end
function checkPets()
ACTIVATION.petCheck(false)
return ACTIVATION.leashed ~= nil
end
function ACTIVATION.trainerMoved()
local l = ACTIVATION.leashed
if not (l and #l.pets > 0) or ACTIVATION.ownerName() then return end
local has = false
for _, it in ipairs(SKILL.items()) do has = has or it.beastTrainer ~= nil end
if not has then return end
for _, p in ipairs(l.pets) do ACTIVATION.ask(p.obj, "checkPets") end
end
function ACTIVATION.petStat(key)
local o = ACTIVATION.leashed and ACTIVATION.leashed.owner
local t = o and o.near and type(o.trainer) == "table" and o.trainer or nil
local d = t and type(t.mods) == "table" and tonumber(t.mods[key]) or 0
if d ~= 0 then return d, string.format("%s (%s)", tostring(t.name), tostring(o.name)) end
return 0, nil
end
function ACTIVATION.petGift(field, anywhere)
local l = ACTIVATION.leashed
for _, p in ipairs(l and l.pets or {}) do
local g = type(p.gives) == "table" and p.gives[field] or nil
if g and (p.near or anywhere) then
return { name = string.format("%s (%s)", tostring(g.name), tostring(p.name)), value = g.value }
end
end
return nil
end
function ACTIVATION.petReroll(field, anywhere)
if (fighter.petRound or {})[field] then return nil end
local g = ACTIVATION.petGift(field, anywhere)
if not g then return nil end
return { name = g.name, spend = function()
fighter.petRound = fighter.petRound or {}
fighter.petRound[field] = true
end }
end
function ACTIVATION.sensor(key)
ACTIVATION.petCheck(false)
local g = ACTIVATION.petGift("sensorArray")
local v = g and type(g.value) == "table" and g.value or nil
if not (v and tostring(v.stat or "") == key) then return nil end
local dice = math.floor(tonumber(v.dice) or 0)
if dice < 2 then return nil end
return { dice = dice, drop = v.drop == "highest" and "highest" or "lowest", name = g.name }
end
function ACTIVATION.charmed(faces, saved, player, title, go)
local at = nil
for i, f in ipairs(faces) do
if not at and not saved(i, f) and saved(i, 6) then at = i end
end
local rr = at and ACTIVATION.petReroll("saveReroll") or nil
if not rr then return go(faces, false, nil) end
rr.spend()
ACTIVATION.rolling(title)
throwDice(1, colorOf(player), function(again, digital)
local out = {}
for i, f in ipairs(faces) do out[i] = f end
out[at] = again[1] or faces[at]
go(out, digital, string.format("%s: %d re-rolled", rr.name, faces[at]))
end, "d6", title)
end
function ACTIVATION.petActivated(was, go)
local scan = ACTIVATION.petCheck(false)
if not scan then return go() end
local group, marked = {}, {}
if scan.owner then group[#group + 1] = scan.owner end
for _, p in ipairs(scan.pets) do group[#group + 1] = p end
for _, o in ipairs(group) do
if o.activation == "ready" then
local ok, on = ACTIVATION.ask(o.obj, "setNextUp", { value = true, by = fighter.name })
if ok and on == true then marked[#marked + 1] = o end
end
end
if #marked > 0 then
chat(string.format("%s %s Ready to activate next, with %s", ACTIVATION.nameList(marked),
#marked == 1 and "is" or "are", fighter.name), rgbOf(COL.readyNext))
end
local owner, leash = scan.owner, ACTIVATION.leash()
if not (ACTIVATION.ownerName() and owner and leash) or owner.near then return go() end
local act = type(CFG.leashPanic) == "table" and CFG.leashPanic[was] or nil
local line = act and ("Panicked: " .. tostring(act)) or "Panicked"
local inches = string.format("%g", leash)
chat(string.format('%s is more than %s" from %s (Leash Range) -- %s', fighter.name, inches, owner.name, line),
rgbOf(COL.valueMod))
local roll = { title = string.format('Leash Range (%s")', inches), faces = {}, lines = { line }, linesInk = COL.valueMod }
ACTIVATION.showDice(roll)
flash(self, rgbOf(COL.valueMod))
ACTIVATION.later(roll, go)
end
function ACTIVATION.tenacious(why)
if fighter.activation ~= "ready" then return false end
local it = SKILL.with("tenacious")[1]
if not it then return false end
chat(string.format("%s is %s -- not Out of Action while it has its Ready marker%s; its gang's Bottle Check is due",
fighter.name, it.name, why and (" (" .. tostring(why) .. ")") or ""), rgbOf(COL.valueUp))
ACTIVATION.showDice({ title = it.name, faces = {}, lines = { it.name }, linesInk = COL.valueUp })
flash(self, rgbOf(COL.valueUp))
ACTIVATION.tellController()
return true
end
function loyalGuard()
if fighter.outOfAction then return nil end
ACTIVATION.petCheck(false)
local g = ACTIVATION.petGift("loyalProtector")
return g and g.name or nil
end
function ACTIVATION.loyalAsk(a, player)
if ACTIVATION.loyalOk == a.key then
ACTIVATION.loyalOk = nil
return false
end
local aim = ACTIVATION.target(player)
if not aim then return false end
local ok, pet = ACTIVATION.ask(aim.obj, "loyalGuard")
if not (ok and type(pet) == "string" and pet ~= "") then return false end
chat(string.format("%s is guarded by %s", aim.name, pet), rgbOf(COL.valueMod))
if ACTIVATION.roll and not ACTIVATION.roll.rolling then ACTIVATION.hideDice() end
ACTIVATION.openCheck({ test = "question", yes = true, title = CFG.loyalAsk, item = pet, obj = aim.obj,
ink = rgbOf(COL.valueMod),
done = function(yes, _, who)
if not yes then return end
ACTIVATION.loyalOk = a.key
useAction(a.key, who or player)
ACTIVATION.loyalOk = nil
end })
return true
end
function onStatusChanged(key, label)
end
function onActionChosen(player, key)
__nqs_mundane_bus.action(player, key)
end
function onActionsChanged(left)
local c, to = __nqs_mundane_bus.card, tonumber(left) or 0
if c.actionsLeft ~= nil and c.actionsLeft ~= to then
__nqs_mundane_bus.send({
kind = "state_change", action = "actions_left",
fighter = fighter and fighter.name or nil,
field = "actions_left", from = c.actionsLeft, to = to,
activation = fighter and fighter.activation or nil,
})
end
c.actionsLeft = to
__nqs_mundane_bus.readiness()
end
function onConditionChanged(key, count, before)
end
function onWoundsChanged(current, max)
local c, to = __nqs_mundane_bus.card, tonumber(current) or 0
if c.hp ~= nil and c.hp ~= to then
__nqs_mundane_bus.send({
kind = "state_change", action = "hp",
fighter = fighter and fighter.name or nil,
field = "hp", from = c.hp, to = to, max = tonumber(max),
})
end
c.hp = to
end
function onWeaponAttack(player, attack)
end
function onAttackRolled(player, r)
end
function onWoundsRolled(player, r)
end
function onSavesRolled(player, r)
end
function onDamaged(player, r)
end
function onTraitHit(t)
end
function onReloadRolled(player, r)
end
function onAmmoChecked(test, reloaded)
end
function onBoostEnded(player, r)
end
function onInsanityRolled(player, r)
end
function onProfileChanged(weapon, profile, p)
end
function onStatRoll(player, test)
end
function onRecoveryRolled(player, result, faces)
end
function onNerveRolled(player, test)
end
function onGroupRolled(player, test)
end
function onAgilityRolled(player, test)
end
function onFallen(player, fall)
end
function onPowerCast(player, r)
end
function onCoupRolled(player, r)
end
function onFirepowerRolled(player, fp)
end
function onInjuriesRolled(player, results, faces)
end
function checkLineOfSight(targetObject)
return nil
end
-- Panel mode (S8, feature/card-panels). When the table's Global script offers
-- the Mundane panel API (it sets MUNDANE_PANEL_API), the card registers with it.
-- If the host turns panel mode on, the full card leaves the model, which keeps
-- only its compact tag (name and wounds), and the host draws the fighter in its
-- own screen panels from getPanelState(). In panel mode every redraw marks the
-- card changed, at most once a frame, and the host pulls the state: its list
-- shows every fighter's wounds, not only the ones a panel shows.
-- Without a host none of this runs and the card is exactly as before.
-- A global table, not locals: this chunk is close to Lua's 200-local limit.
MPANEL = { on = false, shown = false, queued = false, registered = false }
-- A plain value the host can read with getVar before calling in: calling a
-- function a card does not have raises an error in the game's chat.
MUNDANE_PANEL_CARD = 1
function MPANEL.host()
local ok, v = pcall(function() return Global.getVar("MUNDANE_PANEL_API") end)
return ok and v ~= nil
end
function MPANEL.register()
if not (type(fighter) == "table" and fighter.name) or not MPANEL.host() then return end
local ok, on = pcall(function() return Global.call("mundaneRegister", { guid = self.getGUID() }) end)
MPANEL.registered = ok == true
if ok then setPanelMode({ on = on == true }) end
end
function MPANEL.deregister()
if not MPANEL.registered then return end
MPANEL.registered = false
pcall(function() Global.call("mundaneDeregister", { guid = self.getGUID() }) end)
end
function MPANEL.touch()
if not MPANEL.on or MPANEL.queued then return end
MPANEL.queued = true
Wait.frames(function()
MPANEL.queued = false
if MPANEL.on then
pcall(function() Global.call("mundanePanelChanged", { guid = self.getGUID() }) end)
end
end, 1)
end
-- obj.call passes its table as the single argument, so every entry point here
-- takes { on = ... } / { shown = ... } and also accepts a bare boolean.
function MPANEL.flag(args, field)
if type(args) == "table" then return args[field] == true or args[1] == true end
return args == true
end
function setPanelMode(args)
local on = MPANEL.flag(args, "on")
if MPANEL.on == on then return on end
MPANEL.on = on
MPANEL.apply()
MPANEL.touch()
return on
end
-- A view made after this is compact from the start (view()), and a build bakes
-- it in. A card already built is switched once its XML has loaded: setAttr on
-- elements still loading reaches nothing, and its cache would then skip them.
function MPANEL.apply()
if not ui.built then return end
local ok, loading = pcall(function() return self.UI.loading end)
if ok and loading then Wait.frames(MPANEL.apply, 5) return end
for _, k in ipairs(ui.viewers) do
if (view(k).compact == true) ~= MPANEL.on then ui.setCompact(k, MPANEL.on) end
end
ui.drawArrows()
end
function isPanelMode() return MPANEL.on end
-- The host calls this after its own load, so cards that loaded before it are
-- registered all the same.
function panelRegister() MPANEL.register() return MPANEL.registered end
function panelShown(args)
MPANEL.shown = MPANEL.flag(args, "shown")
if MPANEL.shown then
pcall(function() Global.call("mundanePanelChanged", { guid = self.getGUID() }) end)
end
return MPANEL.shown
end
-- Dice (S8-I3 item 4). The card shows a roll for CFG.diceShow seconds and clears
-- it, so the host keeps its own copy: every roll the card shows is turned into
-- display-ready data here (labels and inks as the card's own dice draw them)
-- and numbered, and the host shows it until this fighter's next roll.
MPANEL.rollSeq = 0
function MPANEL.dieOf(kind, v, hl, spared)
local f = ACTIVATION.face(kind, v, 10, hl, spared)
local label = f.num
if kind == "injury" then
label = ACTIVATION.STAND_IN[ACTIVATION.INJURY_DICE[clamp(math.floor(tonumber(v) or 1), 1, 6)] or "serious"]
or tostring(v)
end
if f.icon == "dice_ammo" or f.mark then label = (label or tostring(v)) .. "!" end
return { label = label or tostring(v), kind = kind, ink = f.numInk or f.iconInk or f.ink, fill = f.fill }
end
function MPANEL.rolled(r)
if not MPANEL.on or type(r) ~= "table" then return end
local ok, snap = pcall(function()
local s = { title = r.title and tostring(r.title) or nil, rolling = r.rolling == true or nil }
if not r.rolling then
s.dice = {}
for i, v in ipairs(r.faces or {}) do
if i > ACTIVATION.MAX_SHOWN then break end
local kind = (r.kinds and r.kinds[i]) or r.kind or "d6"
local d = MPANEL.dieOf(kind, v, r.hls and r.hls[i] or r.hl, r.spare)
local tags = {}
for _, k in ipairs(type(r.tags) == "table" and type(r.tags[i]) == "table" and r.tags[i] or {}) do
local e = ACTIVATION.effect(k)
tags[#tags + 1] = e and e.short or tostring(k)
end
if #tags > 0 then d.tags = table.concat(tags, " ") end
if type(r.half) == "table" and r.half[i] then d.half = true end
s.dice[#s.dice + 1] = d
end
if r.result then
s.sum, s.sumInk = ACTIVATION.STAND_IN[r.result] or tostring(r.result), ACTIVATION.injuryInk(r.result)
elseif r.sum then
s.sum, s.sumInk = tostring(r.sum), r.sumInk
end
if r.ammoState then s.ammo = tostring(r.ammoState):upper() end
if r.lead then s.lead, s.leadInk = tostring(r.lead), r.leadInk end
if type(r.lines) == "table" then
s.lines = {}
for k, l in ipairs(r.lines) do if k <= 2 then s.lines[k] = tostring(l) end end
end
end
return s
end)
if not ok then return end
MPANEL.rollSeq = MPANEL.rollSeq + 1
snap.seq = MPANEL.rollSeq
MPANEL.roll = snap
MPANEL.touch()
end
MPANEL.baseShowDice, MPANEL.baseRolling = ACTIVATION.showDice, ACTIVATION.rolling
function ACTIVATION.showDice(roll)
MPANEL.baseShowDice(roll)
MPANEL.rolled(roll)
end
function ACTIVATION.rolling(title, mod, modInk)
MPANEL.baseRolling(title, mod, modInk)
MPANEL.rolled(ACTIVATION.roll)
end
-- Prompts (S8-I3 item 3). The card's mid panel holds one question at a time:
-- Out of Action (Revive), Recovery, a Nerve or group test, a fall height, or a
-- yes/no question. It is exported with the buttons the card would show; each
-- button names the card's own handler and the click it stands for, and an
-- answer comes back through panelAction and that handler, guards included.
MPANEL.PROMPT = {
nerveGo = onNerveGo, nerveClose = onNerveClose, nerveOk = onNerveOk, nerveRoll = onNerveRoll,
nerveValue = onNerveValue, nerveCover = onNerveCover, recoveryRoll = onRecoveryRoll,
recoveryClose = onRecoveryClose, recoveryOut = onRecoveryOut, recoveryValue = onRecoveryValue,
revive = onRevive,
}
function MPANEL.prompt()
local function b(id, label, v) return { b = id, label = label, v = v or "-1" } end
if fighter.outOfAction then
return { kind = "out", title = ACTIVATION.outTitle(), ink = COL.diceOut, buttons = { b("revive", "Revive") } }
end
if ACTIVATION.isOpen() then
local rec = fighter.recovery
if ACTIVATION.doomed() then
return { kind = "recovery", title = "Recovery", sub = 'Within 1" of ' .. tostring(rec.foes),
buttons = { b("recoveryOut", "Out of Action"), b("recoveryOut", "Keep", "-2") } }
end
return { kind = "recovery", title = "Recovery", value = tostring(rec.dice) .. " dice",
buttons = { b("recoveryValue", "-", "-2"), b("recoveryValue", "+"), b("recoveryRoll", "Roll"),
b("recoveryClose", "X") } }
end
if not ACTIVATION.nerveOpen() then return nil end
local head, stat = ACTIVATION.nerveTexts()
local p = { kind = "nerve", title = head.text, ink = head.ink, sub = stat.text,
value = ACTIVATION.nerveValue(), valueInk = ACTIVATION.nerveInk() }
if ACTIVATION.questioning() then
p.kind, p.value, p.valueInk = "question", nil, nil
if ACTIVATION.asksPair() then
p.value = ACTIVATION.coverText()
p.buttons = { b("nerveCover", "-", "-2"), b("nerveCover", "+"), b("nerveGo", "Yes"), b("nerveClose", "X") }
elseif ACTIVATION.asksYes() then
p.buttons = { b("nerveGo", "Yes"), b("nerveClose", "X") }
elseif ACTIVATION.asksSkip() then
p.buttons = { b("nerveGo", CFG.disruptSkip or "Skip"), b("nerveClose", "X") }
else
p.buttons = { b("nerveGo", "Continue"), b("nerveClose", "X") }
end
elseif ACTIVATION.nerveAsks() then
p.kind = "height"
p.buttons = { b("nerveValue", "-", "-2"), b("nerveValue", "+"), b("nerveOk", "OK"), b("nerveClose", "X") }
else
p.buttons = { b("nerveValue", "-", "-2"), b("nerveValue", "+"), b("nerveRoll", "Roll"), b("nerveClose", "X") }
end
return p
end
-- The one way in from the host's view (S8-I3 item 1). One table, as obj.call
-- passes it: { kind, player = colour, ... }. Each kind ends in a function the
-- card's own UI already ends in.
function panelAction(args)
if type(args) ~= "table" then return false end
local kind, color = tostring(args.kind or ""), tostring(args.player or "")
local okP, player = pcall(function() return Player[color] end)
if not (okP and player) then return false end
local v = tostring(args.v or "-1")
if kind == "prompt" then
local fn = MPANEL.PROMPT[tostring(args.b or "")]
if not fn then return false end
fn(player, v, color .. "_" .. tostring(args.b))
return true
end
-- The status button: left activates a ready fighter or finishes an active one,
-- right toggles ready -- onTriggerClick on btnStatus, as the card's own button.
if kind == "status" then
onTriggerClick(player, v, color .. "_btnStatus")
return true
end
-- Who controls the fighter in the panels (decision 14): nil follows the gang's
-- place on the Controller, then side 1, side 2, neutral, ignored (left out of
-- the panels' lists, as for the save's sample fighters), and back. Only the
-- panels read it; the gang tag and Antares' gang logic are untouched.
if kind == "control" then
if ui.spectating(player, true) then return true end
local nextOf = { [1] = 2, [2] = "neutral", neutral = "ignored", ignored = nil }
if fighter.control == nil then fighter.control = 1 else fighter.control = nextOf[fighter.control] end
MPANEL.touch()
return true
end
-- Out of Action is one more status in the panel's menu: picking it puts the
-- fighter out, and picking any other status from there revives into it.
if kind == "setStatus" then
if ui.spectating(player, true) then return true end
if args.key == "out" then
if not fighter.outOfAction then setOutOfAction(true) end
return true
end
if fighter.outOfAction then setOutOfAction(false) end
onPickStatus(player, "-1", color .. "_statusOpt_" .. tostring(args.key or ""))
return true
end
-- A weapon's diamond: switch its role, or use a flamer's template.
if kind == "weapon" then
onTriggerClick(player, v, color .. "_btnWeapon_" .. tostring(tonumber(args.weapon) or 0))
return true
end
-- A weapon profile's controls (S8-I3 step 4). The card's popup does a set-up
-- when it opens (openedFlyout: attack count, Rapid Fire or ATK, combi or extra
-- ammo, aim, support) and resets aim, reroll and the measure when it closes.
-- The panel has no popup, so the card opens the weapon for this player before
-- the first control on it, and closes it again shortly after an attack -- what
-- a player does on the card: open, set up, ATK, leave. Without the open, an
-- attack fires with whatever count it had last (INT-1 run 4).
-- tag: patk (left attack, right Rapid Fire, middle aim), pammo (left/right
-- ammo state, middle reload), pcnt (attack count), phit (Hit +/-, middle
-- reroll), padj (a profile column +/-, col = its index), prelBtn (Reliable).
if kind == "profile" then
local tag, i, pi = tostring(args.tag or ""), tonumber(args.weapon), tonumber(args.profile)
local handler = ({ patk = onProfileButton, pammo = onProfileButton, pcnt = onProfileButton,
phit = onHitClick, padj = onProfileStatClick, prelBtn = onReliableClick })[tag]
if not (handler and i and pi and weaponAt(i)) then return false end
MPANEL.open = MPANEL.open or {}
if MPANEL.open[color] ~= i then
ui.showFlyout("pop_" .. i, color)
MPANEL.open[color] = i
end
local id = tag == "phit" and ("phit_" .. i .. "_" .. pi)
or tag == "padj" and ("padj_" .. i .. "_" .. pi .. "_" .. tostring(tonumber(args.col) or 0))
or tag == "prelBtn" and ("prelBtn_" .. i .. "_" .. pi)
or (tag .. "_" .. i .. "_" .. pi)
handler(player, v, color .. "_" .. id)
if tag == "patk" and v == "-1" then
Wait.time(function()
if MPANEL.open[color] == i then
MPANEL.open[color] = nil
ui.showFlyout(nil, color)
end
end, tonumber(CFG.panelAttackLinger) or 1.5)
end
return true
end
-- An action, by its panel and key. The index the card's own ids use is found
-- now, so a list that changed since the host drew it cannot misfire.
if kind == "action" then
local prefix, key = tostring(args.prefix or ""), tostring(args.key or "")
if prefix ~= ui.actionPanelOf(fighter.status) and prefix ~= SKILL.special() then return false end
local P = PANELS[prefix]
for k, a in ipairs(P and P.list or {}) do
if MPANEL.actionKey(a) == key then
onChooseAction(player, "-1", color .. "_" .. prefix .. "_" .. k)
return true
end
end
return false
end
return false
end
function MPANEL.actionKey(a) return a.key or ("roll:" .. tostring(a.roll)) end
-- The action lists the card would show: the current status's, and the Special
-- tab's (skills, wargear, Wyrd powers and the rolls), each entry with its label,
-- cost and dimming as the card draws them.
function MPANEL.actions()
local function list(prefix)
local P = prefix and PANELS[prefix]
if not P then return nil end
local out = {}
for _, a in ipairs(P.list or {}) do
-- The panel's own state function (actionState, which is local to an
-- earlier block and not visible here): on, label, type ink, dimmed.
local ok, _, label, ink, dim = pcall(P.state, a)
local okC, cost = pcall(SKILL.costOf, a)
out[#out + 1] = { key = MPANEL.actionKey(a), label = ok and tostring(label or a.label or a.key) or tostring(a.key),
dim = ok and dim == true or nil, ink = ok and type(ink) == "string" and ink or nil,
cost = okC and cost and tostring(cost) or nil }
end
return { prefix = prefix, list = out }
end
local okS, sp = pcall(SKILL.special)
return { status = list(ui.actionPanelOf(fighter.status)), special = okS and list(sp) or nil }
end
-- Everything the host's view shows, as the card itself would show it, encoded
-- here: another script cannot encode a table this script owns.
function getPanelState()
local f = type(fighter) == "table" and fighter or {}
local st = statusDef(f.status)
local s = {
v = 1, guid = self.getGUID(), name = f.name or "", rank = f.rank or "", type = f.ftype or "",
gang = f.gang or "", gangType = f.gangType or "", category = f.category or "",
wounds = { current = tonumber((f.wounds or {}).current) or 0, max = ui.hpMax() },
status = { key = st.key, label = st.label, short = st.short, color = st.color },
activation = f.activation, actionsLeft = f.actionsLeft, readyMarks = f.readyMarks,
outOfAction = f.outOfAction == true, stats = {}, conditions = {}, weapons = {},
skills = getSkills(), wargear = getWargear(), roll = MPANEL.roll,
}
local okPr, pr = pcall(MPANEL.prompt)
if okPr then s.prompt = pr end
local okA, acts = pcall(MPANEL.actions)
if okA then s.actions = acts end
local okPC, cols = pcall(function()
local out = {}
for ci, c in ipairs(PROFILE_COLS) do out[ci] = c.key end
return out
end)
s.profileCols = okPC and cols or { "Hit", "SR", "LR", "S", "AP", "L", "D", "Am" }
s.statuses = {}
for _, st2 in ipairs(STATUSES) do s.statuses[#s.statuses + 1] = { key = st2.key, short = st2.short, color = st2.color } end
s.statuses[#s.statuses + 1] = { key = "out", short = "OOA", color = "#FF4040" }
s.control = fighter.control
local keys, seen = {}, {}
for _, order in ipairs({ CFG.statOrder, STAT.hoverOrder() }) do
for _, key in ipairs(order) do
if not seen[key] then seen[key], keys[#keys + 1] = true, key end
end
end
for _, key in ipairs(keys) do
local ok, text, color = pcall(function()
if key == "Inv" then return STAT.inv() .. "+", COL.value end
return statText(key, nil), statColor(key, nil)
end)
s.stats[#s.stats + 1] = { key = key, text = ok and tostring(text) or "-", color = ok and color or nil }
end
for _, c in ipairs(CONDITIONS) do
local ok, n = pcall(conditionCount, c.key)
if ok and (tonumber(n) or 0) > 0 then
s.conditions[#s.conditions + 1] = { key = c.key, label = c.label or c.key, n = tonumber(n) }
end
end
for i = 1, weaponCount() do
local w = weaponAt(i)
if w then
local profiles = {}
for _, p in ipairs(w.profiles or {}) do
local out = {}
for k, v in pairs(p) do
if type(v) == "string" or type(v) == "number" or type(v) == "boolean" then out[k] = v end
end
profiles[#profiles + 1] = out
end
local R = TRAIT_RULES
for pi, p in ipairs(w.profiles or {}) do
local out = profiles[pi]
if out then
local okA, st = pcall(R.ammoState, w, p)
out.ammoState = okA and st or nil
local okR, rel = pcall(R.reliable, p)
out.reliable = okR and rel or nil
out.reliableUsed = p.reliableUsed == true or nil
-- The profile's lower cell as the card shows it: a melee profile's attack
-- count (A+1, x2, ...; pcnt steps it) or a ranged profile's ammo (AM, OUT, ...).
local okV, pv = pcall(ui.profileView, i, pi, p)
if okV and type(pv) == "table" and pv.second then
out.second, out.melee = tostring(pv.second.text or ""), pv.melee == true or nil
end
end
end
local okH, hit = pcall(R.hit, w)
local okL, role = pcall(R.roleLabel, w)
local okG, glow = pcall(R.glow, w)
s.weapons[#s.weapons + 1] = { index = i, name = w.name or "", profiles = profiles,
hit = okH and hit or nil, role = okL and role or nil, glow = okG and glow or nil,
aiming = R.aiming and R.aiming[w] == true or nil, reroll = R.reroll and R.reroll[w] or nil }
end
end
return JSON.encode(s)
end
-- No onDestroy deregister: a Global.call made while the table is being torn
-- down (loading another save) raises an error in chat that pcall cannot catch.
-- The host notices a card that has gone. mundaneDeregister stays for a card
-- that leaves panel mode on purpose.
function onSave()
return JSON.encode({
fighter = fighter,
visible = ui.visible,
importId = ui.importId,
attackCount = ACTIVATION.seqCount,
})
end
function onLoad(savedState)
local restored = nil
if savedState and savedState ~= "" then
local ok, data = pcall(function() return JSON.decode(savedState) end)
if ok and type(data) == "table" then restored = data end
end
if restored and restored.visible ~= nil then ui.visible = restored.visible end
if restored and tonumber(restored.attackCount) then ACTIVATION.seqCount = tonumber(restored.attackCount) end
local fresh = type(IMPORTED) == "table" and IMPORTED.fighter
and not (restored and restored.importId == IMPORTED.id)
local data = fresh and IMPORTED.fighter or (restored and restored.fighter)
ui.importId = fresh and IMPORTED.id or (restored and restored.importId)
ACTIVATION.imported = type(IMPORTED) == "table" and type(IMPORTED.fighter) == "table"
and RULES.copy(IMPORTED.fighter) or nil
local okN, notes = pcall(function() return self.getGMNotes() end)
applyLooks(okN and MODEL.parseLooks(notes) or nil)
local wait = ui.buildTurn()
if wait > 0 then ui.hold = true end
Wait.frames(function()
RULES.use(RULES.fetch())
ui.fetchPlaying()
setFighter(data)
currentBase()
engage.spot = positionOf(self)
ACTIVATION.powerMark()
MPANEL.register()
end, 1)
if wait > 0 then
Wait.time(function()
ui.hold = nil
if ui.holdPending then ui.holdPending = nil; refresh() end
end, wait)
end
end
function onHolderLost(key)
for k, L in pairs(ui.layers) do
if ui.layerKey(k) == key then
L.obj = nil
ui.layerShow(k, nil)
ui.layers[k] = nil
return
end
end
for k, F in pairs(ui.fronts) do
if ui.frontKey(k) == key then
F.obj = nil
ui.frontShow(k, {})
ui.fronts[k] = nil
ui.frontSync(k)
return
end
end
if ui.surfaces then ui.surfaces[key] = nil end
ui.heldYaw[key] = nil
ui.why = "holder"
Wait.frames(function() refresh("seats") end, 1)
end
function onPickUp(playerColor)
if not engage.pending then engage.spot = positionOf(self) or engage.spot end
end
function onDrop(playerColor)
if ui.built then ui.place() end
engage.token, engage.pending = engage.token + 1, true
local token, frames, from = engage.token, 0, engage.spot
local function go()
if token ~= engage.token then return end
local okH, held = pcall(function() return self.held_by_color end)
if okH and held then return end
if CFG.autoEngage then checkEngagement() end
ACTIVATION.wyrdMoved()
ACTIVATION.gangMoved(from)
ACTIVATION.petCheck(true)
end
Wait.condition(go, function()
frames = frames + 1
if token ~= engage.token then return true end
local ok, still = pcall(function() return self.resting end)
return frames > 2 and (not ok or still == true)
end, CFG.engageSettle, go)
end
end
local CONTROLLER_NAME = "Mundane Controller"
local VERSION = "?"
local TEAM_TAG = "Mundane Team_"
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
local RULES = {}
if __nqs_mundane_bus ~= nil then __nqs_mundane_bus.rules = RULES end
RULES.actionTypes = {
movement = "actMovement",
close = "actClose",
shooting = "actShooting",
utility = "actUtility",
wyrd = "actWyrd",
}
RULES.actions = {
{ key = "move", label = "Move", cost = "S", type = "movement", desc = "",
distance = { { "M", 1 } } },
{ key = "dash", label = "Dash", cost = "D", type = "movement", desc = "",
distance = { { "M", 1 }, { "I", 1 } } },
{ key = "engage", label = "Engage", cost = "S", type = "close", desc = "",
distance = { { "D6", 1 } } },
{ key = "charge", label = "Charge", cost = "D", type = "close", desc = "",
distance = { { "M", 1 }, { "D6", 1 } } },
{ key = "coup_de_grace", label = "Coup de Grace", cost = "S", type = "close", desc = "" },
{ key = "interact", label = "Interact", cost = "S", type = "utility", desc = "" },
{ key = "shoot", label = "Shoot", cost = "S", type = "shooting", desc = "" },
{ key = "braced_shot", label = "Braced Shot", cost = "D", type = "shooting", desc = "" },
{ key = "aimed_shot", label = "Aimed Shot", cost = "D", type = "shooting", desc = "" },
{ key = "reload", label = "Reload", cost = "S", type = "shooting", desc = "" },
{ key = "treat_ally", label = "Treat Ally", cost = "S", type = "utility", desc = "" },
{ key = "group_activation", label = "Group Activation", cost = "S", type = "utility", desc = "" },
{ key = "fight", label = "Fight", cost = "D", type = "close", desc = "" },
{ key = "retreat", label = "Retreat", cost = "D", type = "movement", desc = "",
distance = { { "I", 1 } } },
{ key = "crawl", label = "Crawl", cost = "D", type = "movement", desc = "",
distance = { { "S", 1 } } },
{ key = "desperate_escape", label = "Desperate Escape", cost = "D", type = "movement", desc = "",
escape = 3 },
{ key = "tend_wounds", label = "Tend Wounds", cost = "D", type = "utility", desc = "" },
{ key = "recovery_test", label = "Recovery Test", cost = "RT", type = "utility", always = true, desc = "" },
{ key = "maintain_control_f", label = "Maintain Control", cost = "F", type = "wyrd", wyrd = true, desc = "" },
{ key = "maintain_control_s", label = "Maintain Control", cost = "S", type = "wyrd", wyrd = true, desc = "" },
{ key = "concentrate", label = "Concentrate", cost = "S", type = "wyrd", wyrd = true, desc = "" },
}
RULES.statusActions = {
active = {
left = { "move", "dash", "engage", "charge", "coup_de_grace", "interact" },
right = { "shoot", "braced_shot", "aimed_shot", "reload", "treat_ally", "group_activation" },
},
suppressed = {
left = { "move", "engage", "coup_de_grace", "interact" },
right = { "shoot", "reload", "treat_ally", "group_activation" },
},
engaged = {
right = { "fight", "retreat" },
},
seriously_injured = {
right = { "crawl", "desperate_escape", "tend_wounds", "recovery_test" },
},
}
RULES.conditions = {
{ key = "intoxicated", label = "Intoxicated", short = "ITX", desc = "" },
{ key = "radphage", label = "Radphage", short = "RAD", desc = "",
mods = { T = -1 } },
{ key = "concussion", label = "Concussion", short = "CON", desc = "", stacks = true,
mods = { I = -1 } },
{ key = "shackled", label = "Shackled", short = "SHK", desc = "" },
{ key = "webbed", label = "Webbed", short = "WEB", desc = "" },
{ key = "insanity", label = "Insanity", short = "INS", desc = "" },
{ key = "blind", label = "Blind", short = "BLD", desc = "",
set = { WS = 6 }, hitOnly = { melee = 6 } },
{ key = "feared", label = "Feared", short = "FEA", desc = "",
set = { WS = 6 } },
{ key = "maintaining_power", label = "Maintaining Power", short = "PWR", desc = "" },
{ key = "special", label = "Special", short = "SPC", desc = "" },
{ key = "frenzy", label = "Frenzy", short = "FRZ", desc = "", auto = true,
mods = { A = 1 } },
{ key = "fearsome", label = "Fearsome", short = "FSM", desc = "", auto = true },
}
RULES.skills = {
{ name = "Counter-Attack", desc = "", counterAttack = true },
{ name = "Inspiring", desc = "", costs = { group_activation = "F" } },
{ name = "Juggernaut", desc = "", juggernaut = true },
{ name = "Fast Reload", desc = "", fastReload = true },
{ name = "Iron Will", desc = "", ironWill = 1 },
{ name = "Medicate", desc = "", action = "S", type = "utility", label = "Heal Ally", heal = 1,
statuses = { "active", "suppressed" } },
{ name = "Munitioneer", desc = "", action = "S", type = "utility",
label = "Distribute Ammo", distribute = 6, statuses = { "active", "suppressed" } },
{ name = "Catfall", desc = "", catfall = true },
{ name = "Dodge", desc = "", dodge = 6 },
{ name = "Spring Up", desc = "", springUp = true },
{ name = "Sprint", desc = "", action = "D", type = "movement", statuses = { "active" },
distance = { { "M", 1 }, { "I", 2 } } },
{ name = "Bull Charge", desc = "", bullCharge = true },
{ name = "Bulging Biceps", desc = "", biceps = true },
{ name = "Berserker", desc = "", condition = "frenzy" },
{ name = "Combat Master", desc = "", master = true },
{ name = "Headbutt", desc = "", weapon = { name = "Headbutt", profiles = {
{ SR = "E", LR = "-", S = "S+1", AP = "-", L = "1", traits = "Additional Attack (1), Melee" } } } },
{ name = "Heavy Blows", desc = "", meleeS = { heavy = 1 } },
{ name = "Rain Of Blows", desc = "", rainOfBlows = true },
{ name = "Two-Weapon Fighter", desc = "", secondary = 2 },
{ name = "Fearsome", desc = "", condition = "fearsome" },
{ name = "Iron Jaw", desc = "", ironJaw = 2 },
{ name = "Nerves Of Steel", desc = "", steel = true },
{ name = "Unstoppable", desc = "", unstoppable = true },
{ name = "Backstab", desc = "", backstab = true },
{ name = "Cut-Throat", desc = "", cutThroat = true },
{ name = "Lie Low", desc = "", lieLow = true },
{ name = "Fast Shot", desc = "", shoots = 2 },
{ name = "Gunfighter", desc = "", gunfighter = true },
{ name = "Hip-Shooting", desc = "", hipShooting = true },
{ name = "Marksman", desc = "", marksman = 1 },
{ name = "Sharpshooter", desc = "", aimed = 2 },
{ name = "Precision Shot", desc = "", precise = true },
{ name = "Acrobatic", desc = "" },
{ name = "Deadly Blows", desc = "", deadlyBlows = true },
{ name = "Let's Dance", desc = "", aka = { "Let´s Dance", "Lets Dance" }, letsDance = true },
{ name = "Lightning Reflexes", desc = "", meleeInv = 5, costs = { retreat = "F" } },
{ name = "Perfect Strike", desc = "", perfectStrike = 2 },
{ name = "Somersault", desc = "", action = "D", type = "movement", statuses = { "active" },
lines = { 'Move -> visible Point in 6"' } },
{ name = "Fists Of Steel", desc = "" },
{ name = "Ground Pound", desc = "", action = "D", type = "close", label = "Shockwave",
statuses = { "active" }, shockwave = { range = 6, need = 6 } },
{ name = "Immovable Object", desc = "", action = "D", type = "utility", label = "Stand Firm",
boost = { Sv = -2 }, standFirm = true },
{ name = "Tireless Worker", desc = "" },
{ name = "Unleash The Beast", desc = "", action = "D", type = "close", label = "Flex",
statuses = { "engaged" }, flex = { range = 1, stat = "S" } },
{ name = "Unstoppable Force", desc = "", chargeKnock = 4 },
{ name = "Bring It On!", desc = "", aka = { "Bring It On" } },
{ name = "Demolitionist", desc = "" },
{ name = "Shotgun Savant", desc = "", shotgun = { name = "shotgun", trait = "Reliable", coverLess = 1 } },
{ name = "Strong Arm", desc = "", grenadeRange = 3 },
{ name = "Sucker Punch", desc = "", sucker = true, weapon = { name = "Sucker Punch", profiles = {
{ SR = "E", LR = "-", S = "S", AP = "-", L = "1", traits = "Melee" } } } },
{ name = "Bodyguard", desc = "", bodyguard = { range = 2, ranks = { "leader", "champion" } } },
{ name = "Beast Trainer", desc = "", beastTrainer = { A = 1 } },
{ name = "Bigman", desc = "", aka = { "Big Man" }, legendary = true, coverLess = 1 },
{ name = "Bullet Dodger", desc = "", legendary = true, oneUse = true,
bulletDodger = { actions = { "move", "dash", "crawl", "retreat" } } },
{ name = "Bullet Lord", desc = "", legendary = true, oneUse = true, bulletLord = 3 },
{ name = "Chancer", desc = "", legendary = true },
{ name = "Iron Hard", desc = "", legendary = true, ironHard = { bottle = -2 } },
{ name = "Iron Stare", desc = "", legendary = true, oneUse = true, ironStare = "Cl" },
{ name = "Knockout", desc = "", aka = { "Knock Out", "Knock-Out" }, legendary = true, knockout = 2 },
{ name = "One Shot", desc = "", aka = { "One-Shot" }, legendary = true, oneUse = true, oneShot = 6 },
{ name = "Slippery Scummer", desc = "", legendary = true, firstFree = "retreat", escapeCold = true },
{ name = "Too Pretty For Primus", desc = "", legendary = true },
{ name = "True Grit", desc = "", legendary = true, oneUse = true, trueGrit = true },
{ name = "Force Blast", desc = "", action = "F/C", type = "wyrd",
weapon = { name = "Force Blast", profiles = {
{ SR = '8"', LR = '12"', S = "2", AP = "-1", L = "1", traits = "Knockback (3+)" } } } },
{ name = "Flaming Weapon", desc = "", action = "F/C", type = "wyrd", flaming = "Blaze (5+)" },
{ name = "Freeze Time", desc = "", action = "D", type = "wyrd",
area = { range = 12, side = "all", oneAction = true } },
{ name = "Weapon Jinx", desc = "", action = "S", type = "wyrd" },
{ name = "Terrify", desc = "", action = "D", type = "wyrd",
target = { range = 18, suppress = true, test = "Cl", ifReady = true, fail = "unready" } },
{ name = "Quickening", desc = "", action = "S/C", type = "wyrd",
maintained = { M = 3, I = 2 }, overLimit = true },
{ name = "Hypnosis", desc = "", action = "S", type = "wyrd" },
{ name = "Unbreakable Will", desc = "", action = "F/C", type = "wyrd",
aura = { range = 9, side = "friends", lend = { "Wil", "Cl" } } },
{ name = "Zealot", desc = "", action = "S/C", type = "wyrd" },
{ name = "Mind Control", desc = "", action = "S", type = "wyrd" },
{ name = "Assail", desc = "", action = "S", type = "wyrd",
target = { roll = "BS", suppress = true } },
{ name = "Force Wave", desc = "", action = "S", type = "wyrd" },
{ name = "Catalyst", desc = "", action = "F/C", type = "wyrd" },
{ name = "Hypnotic Gaze", desc = "", action = "D", type = "wyrd",
target = { range = 9, needReady = true, test = "agility", fail = "unready" } },
{ name = "The Horror", desc = "", action = "S", type = "wyrd",
target = { range = 12, test = "nerve" } },
{ name = "Leech Essence", desc = "", action = "S", type = "wyrd",
target = { range = 12, hit = { S = 3, AP = -1, L = 1 } } },
{ name = "Paroxysm", desc = "", action = "S/C", type = "wyrd",
target = { range = 9, base = { BS = 6, WS = 6 } } },
{ name = "Aura Of Despair", desc = "", action = "F/C", type = "wyrd",
aura = { side = "enemies", mods = { Cl = -1 } } },
{ name = "Hallucinations", desc = "", action = "S", type = "wyrd",
target = { range = 12, test = "Wil", fail = "insanity" } },
{ name = "Crush", desc = "", action = "F", type = "wyrd" },
{ name = "Force Field", desc = "", action = "S/C", type = "wyrd" },
{ name = "Terrible Truths", desc = "", action = "S", type = "wyrd",
target = { range = 6, test = "Wil", fail = "insanity" } },
{ name = "Psychotic Lure", desc = "", action = "S", type = "wyrd" },
{ name = "Deceitful Thoughts", desc = "", action = "D", type = "wyrd",
target = { range = 6, test = "Wil" } },
{ name = "Cacophony Of Silence", desc = "", action = "S/C", type = "wyrd", rerollHits = true },
{ name = "A Perfect Void", desc = "", action = "F/C", type = "wyrd", void = 10 },
{ name = "Eternal Slumber", desc = "", action = "S", type = "wyrd",
target = { range = 3, needStatus = "seriously_injured", out = true } },
{ name = "Scouring", desc = "", action = "F/C", type = "wyrd",
weapon = { name = "Scouring", profiles = {
{ SR = "T", LR = "-", S = "2", AP = "-", L = "1", traits = "Blaze (5+), Template" } } } },
{ name = "Levitation", desc = "", action = "F/C", type = "wyrd", maintained = { M = 3 } },
{ name = "Warp Strength", desc = "", action = "F/C", type = "wyrd", maintained = { S = 2 }, meleeL = 1 },
{ name = "Warp Shield", desc = "", action = "S", type = "wyrd",
area = { range = 3, side = "friends", self = true, mods = { Sv = -1 } } },
{ name = "Maddening Visions", desc = "", action = "S", type = "wyrd",
visions = { range = 3, condition = "insanity" } },
}
RULES.wargear = {
{ name = "Bio-Booster", desc = "", aka = { "Bio Booster", "Biobooster" },
bioBooster = 1, burns = true },
{ name = "Bomb Delivery Rats", desc = "" },
{ name = "Cult Icon", desc = "", groupReroll = true },
{ name = "Carapace Armour - Heavy", desc = "", aka = { "Heavy Carapace Armour", "Heavy Carapace", "Carapace Armour (Heavy)" },
agility = -1 },
{ name = "Chaos Familiar", desc = "" },
{ name = "Dirt Bike", desc = "" },
{ name = "Drop Rig", desc = "", action = "S", type = "utility", label = "Descend",
lines = { '3" horizontally', '12" vertically' } },
{ name = "Grapnel Launcher", desc = "", action = "D", type = "utility", label = "Grapnel",
lines = { '12" straight', "end on higher level" } },
{ name = "Grav Chute", desc = "", noFall = true },
{ name = "Hazard Suit", desc = "", immune = { "blaze", "radphage" } },
{ name = "Medicae Kit", desc = "", assist = 1 },
{ name = "Mesh Armour", desc = "", aka = { "Mesh Armor" },
mods = { Sv = -1 }, when = "engaged" },
{ name = "Reflec Shroud", desc = "", noAp = { "Las", "Plasma", "Melta" } },
{ name = "Photo-Goggles", desc = "", aka = { "Photo Goggles" }, flashMod = -2 },
{ name = "Refractor Field", desc = "", aka = { "Refractor Shield" }, inv = 5, burns = true },
{ name = "Respirator", desc = "", gasInv = 5 },
{ name = "Stimm-Slug Stash", desc = "", aka = { "Stim-Slug Stash" },
action = "F", type = "utility", label = "Stimm-Slug", once = true,
boost = { M = 2, S = 2, T = 2 }, reaction = { roll = 1, wounds = 1 } },
{ name = "Seven-Pointed Breastplate", desc = "" },
{ name = "Conduit Of Ozostium", desc = "", wyrdPower = "Force Blast" },
{ name = "Gloves Of Ozostium", desc = "", wyrdPower = "Flaming Weapon" },
{ name = "Seven-Pointed Talisman", desc = "", mods = { Cl = 1 },
aura = { range = 6, side = "all", mods = { Cl = 1 } } },
{ name = "Void Soul", desc = "", voidSoul = true },
{ name = "Extra Appendage", desc = "" },
{ name = "Horrific Appearance", desc = "", condition = "fearsome" },
{ name = "Massive Claws", desc = "" },
{ name = "Needle Spines", desc = "", mods = { Sv = -1 }, when = "engaged",
action = "S", type = "utility", label = "Fire Spines", once = true, spends = true,
statuses = { "active", "suppressed" },
burst = { range = 3, profile = { S = "-", AP = "-", L = "1", traits = "Toxin (3+)" } } },
{ name = "Tentacles", desc = "", agilityReroll = "all" },
{ name = "Toxic Blood", desc = "",
toxicBlood = { range = 1, profile = { S = "-", AP = "-", L = "1", traits = "Toxin (3+)" } } },
{ name = "Wing Membranes", desc = "", jumpDown = true },
{ name = "Exo Suit", desc = "", aka = { "Exo-Suit" }, immune = { "blaze", "radphage" } },
{ name = "Book Of The Redemption", desc = "" },
{ name = "Pyromantic Mantle", desc = "", activeMelee = "Blaze (5+)" },
{ name = "Psychomancer's Harness", desc = "", aka = { "Psychomancers Harness" } },
{ name = "Jump Booster", desc = "", aka = { "Jump-Booster" },
booster = { mods = { M = 3 }, flying = true, charge = { hit = 1, S = 1 }, unstable = true } },
{ name = "Augurspex", desc = "" },
{ name = "Refraction Cloak", desc = "", refraction = { moved = -1, still = -2 } },
{ name = "Servo-Medicae", desc = "", aka = { "Servo Medicae", "Servo-Medicate", "Servo Medicate" },
action = "F", type = "utility", label = "Auto-Medicate", check = "Int", heal = 1,
statuses = { "active" }, healOn = { "active", "suppressed" } },
{ name = "Vox Array", desc = "", costs = { group_activation = "F" } },
{ name = "Magnacles", desc = "", action = "D", type = "close", label = "Restrain",
statuses = { "engaged" }, restrain = { test = "agility", fail = "webbed", freeBy = "S" } },
{ name = "Orrus Hunting Rig", desc = "", tierInv = { 6, 5, 4 } },
{ name = "Sovereign Hunting Rig", desc = "", tierInv = { 6, 5 } },
{ name = "Yeld Hunting Rig", desc = "", tierCover = { tier = 2, bonus = 1 } },
{ name = "Corpse Grinder Cult Icon", desc = "", action = "S", type = "utility", label = "Enrage",
statuses = { "active" },
enrage = { range = 6, dice = 3, stat = "M", needReady = true, needStatus = "active" } },
{ name = "Blood Rush", desc = "", action = "S", type = "utility", label = "Stimm: Blood Rush",
once = true, statuses = { "active" }, asAction = "interact", stimm = { wounds = 1 } },
{ name = "Grace", desc = "", action = "S", type = "utility", label = "Stimm: Grace",
once = true, statuses = { "active" }, asAction = "interact",
stimm = { mods = { I = 1 }, agility = 1,
moved = { inches = 3, profile = { S = "2", AP = "-2", L = "1", traits = "" } } } },
{ name = "Hyper", desc = "", action = "S", type = "utility", label = "Stimm: Hyper",
once = true, statuses = { "active" }, asAction = "interact",
stimm = { mods = { M = 2 }, charge = { M = 1 }, hit = -1 } },
{ name = "Auto-Chem", desc = "", aka = { "Auto Chem", "Autochem" }, stimmCost = "F" },
{ name = "Multi-Harness", desc = "", aka = { "Multi Harness" }, lightTrait = "Reliable" },
{ name = "Adaptive Biology", desc = "", testReroll = { "S", "T" }, toxinWound = true },
{ name = "Adaptive Mind", desc = "" },
{ name = "Data-Slug Overlay", desc = "", aka = { "Data Slug Overlay" },
firstCheck = { stat = "Int", condition = "insanity" } },
{ name = "Iron Flesh", desc = "" },
{ name = "Overdeveloped Musculature", desc = "" },
{ name = "Over-Engineered", desc = "", aka = { "Over Engineered" } },
{ name = "Redundant Organs", desc = "" },
{ name = "Scar Tissue", desc = "", scarTissue = 1 },
{ name = "Stimm Implant", desc = "", aka = { "Stim Implant" },
action = "F", type = "utility", label = "Stimm Implant", activated = true,
boost = { S = 2 }, round = true, reaction = { from = 4, wounds = 1 } },
{ name = "Survivor", desc = "", survivor = true },
{ name = "Chem Slugger", desc = "", aka = { "Chem-Slugger" },
action = "S", type = "utility", label = "Chem Slug", statuses = { "active" }, chemSlug = { roll = 3 } },
{ name = "Medi Skull", desc = "", aka = { "Medi-Skull", "Mediskull" }, toggle = true,
costs = { treat_ally = "F", medicate = "F" }, injured = { "medicate" } },
{ name = "Bottle Of Wild Snake", desc = "", aka = { "Bottle of Wildsnake", "Wild Snake" },
action = "S", type = "utility", label = "Interact: Wild Snake", once = true,
statuses = { "active", "suppressed" }, asAction = "interact",
stimm = { mods = { Cl = 1, Wil = -1 }, chem = false } },
{ name = "Guard Mastiff", desc = "" },
{ name = "Mechanic Kit", desc = "", aka = { "Mechanic's Kit", "Mechanics Kit" }, vehicleAssist = 1 },
{ name = "Glys Injector", desc = "", aka = { "Glys-Injector" },
glys = { stat = "M", bad = 1, profile = { S = "4", AP = "-", L = "1", traits = "" } } },
{ name = "Gun Harness", desc = "" },
{ name = "Smoke Launcher", desc = "", aka = { "Smoke Launchers" },
action = "S", type = "utility", label = "Launch Smoke", once = true, statuses = { "active", "suppressed" } },
{ name = "Wheel Scythes", desc = "", aka = { "Wheel Scythe" }, chargeMods = { A = 1 } },
}
RULES.abilities = {
{ name = "Frenzied", desc = "", condition = "frenzy" },
{ name = "Fear Inducing", desc = "", condition = "fearsome" },
{ name = "Precognition", desc = "", inv = 4, invTag = { tag = "caryatid prime", inv = 3 } },
{ name = "Poison Blood", desc = "", toxinReroll = 1 },
{ name = "Regenerate", desc = "", action = "S", type = "utility", statuses = { "active" },
regen = { roll = 4, heal = 1 } },
{ name = "Lands On Their Feet", desc = "", aka = { "Lands On Its Feet" }, fallLess = 3 },
{ name = "Combat Chems Stash", desc = "", aka = { "Combat Chem Stash" },
chems = { dice = 3, stat = "A", low = 1, set = 1 } },
{ name = "Rule Of Iron", desc = "", bottleReroll = true },
{ name = "Erratic Movement", desc = "", erratic = { stat = "M", base = 3, dice = 3 } },
{ name = "Ambush Predator", desc = "", action = "D", type = "utility", label = "Fade", statuses = { "active" } },
{ name = "Small Target", desc = "", smallTarget = -1 },
{ name = "Ashwing Lure", desc = "", action = "S", type = "utility", label = "Deploy Lure",
statuses = { "active" } },
{ name = "Bodyguard", desc = "", bodyguard = { range = 2, ranks = { "leader", "champion" } } },
{ name = "Sensor Array", desc = "", sensorArray = { stat = "Int", dice = 3, drop = "highest" } },
{ name = "Loyal Protector", desc = "", loyalProtector = true },
{ name = "Tenacious", desc = "", tenacious = true },
{ name = "Omen Of Fortune", desc = "", ownerInv = 4 },
{ name = "Psychic Manifestation", desc = "", castReroll = true },
{ name = "Charmed Companion", desc = "", saveReroll = true },
{ name = "Target Paint", desc = "" },
{ name = "Spare Mount", desc = "" },
}
RULES.accessories = {
{ name = "Focusing Crystal" },
{ name = "Hotshot Las Pack" },
{ name = "Infra-Sight" },
{ name = "Las-Projector", coverShort = -1 },
{ name = "Mono-Sight", aimed = 2 },
{ name = "Suspensors" },
{ name = "Telescopic Sight", coverLong = -1 },
{ name = "Hallucinogen", chem = "gas", injured = { stat = "Wil", condition = "insanity" } },
{ name = "Lifting", chem = "gas" },
{ name = "Pyrophoric", chem = "gas", trait = "Blaze (5+)" },
{ name = "Exploding", chem = "poison", explode = { S = "-", AP = "-", L = "1", traits = "Gas, Toxin" } },
{ name = "Irradiating", chem = "poison", trait = "Rad-Phage" },
{ name = "Paralysing", chem = "poison", aka = { "Paralyzing" }, wounded = { stat = "T", condition = "webbed" } },
}
RULES.statRolls = {
I = { dice = 1, under = true },
T = { dice = 1, under = true },
S = { dice = 1, under = true },
Ld = { dice = 2, under = true },
Wil = { dice = 2, under = true },
Int = { dice = 2, under = true },
Cl = { dice = 2, under = true },
BS = { dice = 1, under = false },
WS = { dice = 1, under = false },
Sv = { dice = 1, under = false },
}
RULES.limits = {
M = { 1, 12 },
WS = { 2, 6 }, BS = { 2, 6 }, Sv = { 3, 6 },
S = { 1, 10 }, T = { 1, 10 }, I = { 1, 10 }, A = { 1, 10 },
Ld = { 4, 10 }, Cl = { 4, 10 }, Wil = { 4, 10 }, Int = { 4, 10 },
default = { 1, 10 },
}
RULES.traits = {
melee = "melee",
smoke = "smoke",
unstable = "unstable",
unwieldy = "unwieldy",
light = "light",
rapidFire = "rapid fire%s*%(%s*%d%+?%s*%)",
paired = "paired",
additional = "additional attacks?",
backstab = "backstab",
combi = "combi",
limited = "limited",
singleShot = "single shot",
shield = "shield",
parry = "parry",
reliable = "reliable",
ammo = "ammo",
scarce = "scarce",
heavy = "heavy",
assault = "assault",
independent = "independent",
toxin = "toxin",
shock = "shock",
knockback = "knockback",
blast = "blast[^,]*",
cursed = "cursed",
flash = "flash",
graviton = "graviton pulse",
lance = "lance",
driveBy = "drive[%s%-]?by",
lanceBomb = "lance%-bomb",
template = "template",
drag = "drag",
twinLinked = "twin%-linked",
blaze = "blaze",
damage = "damage",
rending = "rending",
breaching = "breaching",
shred = "shred",
concussive = "concussive",
gas = "gas",
web = "web",
radphage = "rad%-?phage",
}
RULES.injuryDice = { "injured", "injured", "serious", "serious", "serious", "out" }
RULES.injury = {
out = { label = "Out of Action", rank = 1, short = "OOA" },
serious = { label = "Serious Injury", rank = 2, short = "S. Inj" },
injured = { label = "Injury", rank = 3, short = "Inj" },
}
RULES.firepower = { { hits = 1, ammo = true }, { hits = 1 }, { hits = 1 }, { hits = 2 }, { hits = 2 }, { hits = 3 } }
RULES.cfg = {
engageRange = 0.2,
recoveryRange = 1,
nerveRanges = { leader = 12, champion = 6 },
nerveOutRange = 3,
nerveOutNone = { "pet" },
nerveOutFoes = false,
groupRange = 3,
leashPanic = { active = "Dash", suppressed = "Move", seriously_injured = "Crawl", engaged = "Retreat" },
independentBS = 4,
preMeasure = false,
baseOutlines = false,
agility = 4,
escherGang = { type = "House Escher", agility = "ones",
unless = { "Chaos Corrupted", "Genestealer Corrupted", "Genestealer Infected",
"Malstrain Corrupted" },
variants = { { type = "Wyld Hunt", agility = "all" },
{ type = "Chymist Cult", toxinShred = 6 } } },
coupGang = { type = "Genestealer Cults", mod = 1 },
corrupted = { "Chaos Corrupted", "Genestealer Corrupted", "Genestealer Infected", "Malstrain Corrupted" },
noGangRule = { "hanger-on" },
delaqueGang = { type = "House Delaque", range = 3, friends = 2, mods = { Ld = 1, Wil = 1 } },
goliathGang = { type = "House Goliath", charge = { S = 1 } },
wreckingCrew = { type = "House Orlock: Wrecking Crew", blastInv = 5 },
palaniteGang = { type = "Palanite Enforcers", costs = { group_activation = "F" }, status = "active" },
outcastGang = { type = "Outcasts", range = 6, nerve = true, fearsome = true },
readyMarks = { spyrer = 2, ["caryatid prime"] = 2 },
extraArm = { rule = "Extra Arm", cost = "S" },
fixedMove = { "mounted" },
mountedHeavy = { "mounted" },
bicepsMove = { "I" },
fallSave = 3,
fallLevels = { 3, 6 },
disruptRange = 18,
disruptMod = -2,
concentrateMod = 1,
maintainMod = 3,
powersLastNext = false,
shockNatural = false,
knockConcStack = true,
knockback = 1,
rapidOneHit = false,
unstableAll = true,
saveFails = 2,
weaponInv = { { name = "Mirror Shield", tierInv = { false, 6, 6, 5 } } },
coverShort = 1,
coverLong = 2,
coverTemplate = 1,
dicePause = 3,
performanceMode = false,
performanceFor = {},
qualityFor = {},
handWeapon = { light = true, name = "Hand Weapon", profiles = {
{ SR = "E", LR = "-", S = "S", AP = "-", L = "1", traits = "Melee" } } },
}
RULES.PARTS = {
actionTypes = "map", actions = "key", statusActions = "map", conditions = "key",
skills = "name", wargear = "name", statRolls = "map", limits = "map",
traits = "map", injury = "map", injuryDice = "list", firepower = "list",
cfg = "values", accessories = "name", abilities = "name",
}
function RULES.copy(v)
if type(v) ~= "table" then return v end
local t = {}
for k, x in pairs(v) do t[k] = RULES.copy(x) end
return t
end
function RULES.same(a, b)
if type(a) ~= "table" or type(b) ~= "table" then return a == b end
for k, v in pairs(a) do if not RULES.same(v, b[k]) then return false end end
for k in pairs(b) do if a[k] == nil then return false end end
return true
end
function RULES.isList(t) return t[1] ~= nil or next(t) == nil end
function RULES.lay(into, over)
for k, v in pairs(over) do
if v == false then into[k] = nil else into[k] = RULES.copy(v) end
end
return into
end
function RULES.id(kind, e)
if type(e) ~= "table" then return nil end
if kind == "name" then return e.name ~= nil and tostring(e.name):lower() or nil end
return e.key
end
function RULES.merge(over)
local out = RULES.copy(RULES.DEFAULT)
if type(over) ~= "table" then return out end
for part, kind in pairs(RULES.PARTS) do
local o, t = over[part], out[part]
if type(o) ~= "table" then
elseif kind == "list" then
out[part] = RULES.copy(o)
elseif kind == "map" or kind == "values" then
for k, v in pairs(o) do
if kind == "values" and t[k] == nil then
elseif v == false and kind == "map" then
t[k] = nil
elseif type(v) == "table" and type(t[k]) == "table" and not RULES.isList(v)
and not RULES.isList(t[k]) then
RULES.lay(t[k], v)
else
t[k] = RULES.copy(v)
end
end
else
for _, e in ipairs(o) do
local id = RULES.id(kind, e)
local at = nil
for i, x in ipairs(id ~= nil and t or {}) do
if RULES.id(kind, x) == id then at = i break end
end
if id == nil then
elseif e.disabled then
if at then table.remove(t, at) end
else
local entry = RULES.lay((at and not e.replace) and t[at] or {}, e)
entry.replace, entry.disabled = nil, nil
t[at or #t + 1] = entry
end
end
end
end
return out
end
RULES.followers = {}
function RULES.follow(fn)
RULES.followers[#RULES.followers + 1] = fn
fn()
end
function RULES.use(over)
local merged, changed = RULES.merge(over), false
for part in pairs(RULES.PARTS) do
local live = RULES[part]
if not RULES.same(live, merged[part]) then
for k in pairs(live) do live[k] = nil end
for k, v in pairs(merged[part]) do live[k] = v end
changed = true
end
end
if changed then
for _, fn in ipairs(RULES.followers) do fn() end
end
return changed
end
RULES.DEFAULT = {}
for part in pairs(RULES.PARTS) do RULES.DEFAULT[part] = RULES.copy(RULES[part]) end
local DICE = {
URL = { d6 = "https://steamusercontent-a.akamaihd.net/ugc/14438694407390139777/F5A3307604C00D6896ACC7B82B6735BD024137EA/", firepower = "https://steamusercontent-a.akamaihd.net/ugc/14511214079636238699/82E750A272596F79249868C7DD4611B69FF6D099/", injury = "https://steamusercontent-a.akamaihd.net/ugc/14681495304683522636/208E2C4C0EF8613F91ACC93C75BDDF1493D6926E/" },
PLAIN = "Die_6",
BELOW = 150, DROP = 4, SPIN = 18, PUSH = 3, STEP = 1.4, SCALE = 1,
SORT = "thrown", TURN = { d6 = 0, firepower = 180, injury = 180 },
APART = 4,
JOIN = 1, NEXT = 1.5, WAIT = 12, MAX = 20,
FALL = 0.3, KICK = 10,
TAG = "Mundane Dice",
NAMES = { d6 = "D6", firepower = "Firepower Dice", injury = "Injury Dice" },
CHART = { firepower = RULES.firepower, injury = RULES.injuryDice },
}
local PANEL = { scale = "0.65 0.65 0.65" }
local STAND = { ANGLE = 30, EDGE = 0.1, UP = 0.08 }
local TEXT_DETAIL = 0.625
local DIE_ICON = "https://steamusercontent-a.akamaihd.net/ugc/12001738551517573707/F2E806437431BEE65DD78832C9C5A286D327A301/"
local ART = {
EDGE = "https://steamusercontent-a.akamaihd.net/ugc/13432909356284909624/B129FFCF81BACF983676DFEE7F7E71473280818C/",
FRAME = "https://steamusercontent-a.akamaihd.net/ugc/14782607483565015523/5A66DA23DFB6BD38FFD1692D8E5F435717D1134D/",
GEAR = "https://steamusercontent-a.akamaihd.net/ugc/15954717134150489158/6BDE2A9CBC8AAB39A1F736EC3D0FE7F48135CB60/",
GLOW = "https://steamusercontent-a.akamaihd.net/ugc/10558683540636189568/3D8BEC2610F94004B0610B97A0918B132C8CC70F/",
EDGE_ART = 2, FRAME_SIZE = 1.25,
}
local LOOK = {
GOLD = "#D6AC5E",
FILL = "#141312",
TEXT = "#ECE6D8",
DIM = "#AAA08C",
NOTE = "#D4CAB2",
HEAD = "#FFD696",
NUMBER = "#FFC46E",
GLOW = "#FFAA3C8C",
DIAMOND = "#2C2F31|#3A3E41|#232527|#2C2F31",
RULE = "#D6AC5EA0",
RULE_TEXT = "#ECE6D88C",
SEP = "#D6AC5E5A",
LINE = 3, ACCENT = 6, THIN = 1.5, EDGE = 2,
HOVER = "#00000000|#FFFFFF14|#FFFFFF26|#00000000",
}
LOOK.BUTTONS = {
plain = { fill = "#18191A", line = LOOK.GOLD, ink = LOOK.TEXT },
gold = { fill = LOOK.GOLD, line = LOOK.GOLD, ink = "#181614" },
red = { fill = "#461210", line = "#E65040", ink = "#FFE2D6" },
dim = { fill = "#18191A", line = "#8A7143", ink = LOOK.DIM },
}
local DEPLOY = {
SIZES = { 36, 48 },
MESH = {
{ apart = 12 },
{ apart = 9 },
{ apart = 6 },
{ "https://steamusercontent-a.akamaihd.net/ugc/10092366485938643157/EC4AE7C3A22A7992247C69CB6DACFEDC84E9D9D1/" },
{ [36] = "https://steamusercontent-a.akamaihd.net/ugc/11206213002289756367/4DF70CBC090DC00C5E9D858DECDC1596D1AC6DC7/", [48] = "https://steamusercontent-a.akamaihd.net/ugc/14901986283498053462/860B9F2091FEC5F9F208A65E4283AE2E44B59C26/" },
{ [36] = "https://steamusercontent-a.akamaihd.net/ugc/13098037441717208909/3DC8C380D146624771AFEFDDAAFECB2BF927589D/", [48] = "https://steamusercontent-a.akamaihd.net/ugc/14622491162696696273/939F03CD3519AB9EB6CE1AC54A7D3473C80C4343/" },
},
ZONE = "https://steamusercontent-a.akamaihd.net/ugc/17711522206232040145/473C795DE47225D6B3AE455CD0DAE400D1BF1AD7/",
BASE = 36,
COLLIDER = "https://steamusercontent-a.akamaihd.net/ugc/9590185350319248742/E1ACACACB191CDC4F0211AC33E42B34B043DBD19/",
TINT = { r = 0x81 / 255, g = 0, b = 1, a = 100 / 255 },
MATERIAL = 3,
TURN = 90, STEP = 0.5,
TAG = "Mundane Deployment",
turn = 0, tall = 1,
objs = {},
}
local HOMEBREW = {
SETS = {
{ id = "slow_dice", off = "Fast Dice Speed", name = "Slow Dice Speed", gameplay = true,
offDesc = "A roll that follows another (the Wound roll after the Hit roll, the saves after it) waits 3 s.",
desc = "A roll that follows another (the Wound roll after the Hit roll, the saves after it) waits 4.5 s.",
rules = { cfg = { dicePause = 4.5 } } },
{ id = "pre_measure", off = "No Pre-Measuring", name = "Allow Pre-Measuring", gameplay = true,
offDesc = "Nothing shows who is in range before an action is taken: distances are judged by eye.",
desc = "The cursor on Group Activation or Distribute Ammo highlights friendly fighters within range.",
rules = { cfg = { preMeasure = true } } },
{ id = "all_play", off = "Players on the Scoreboard play", name = "All Players play", gameplay = true,
offDesc = "Once two players' gangs are on the side panels, only they play: everyone else seated only watches.",
desc = "Every seated player plays, whoever is on the side panels: for games of three or more gangs.",
rules = nil },
{ id = "performance", off = "Quality Mode", name = "Performance Mode", gameplay = true,
offDesc = "The UI Card dynamically rotates with the camera.",
desc = "The UI Card updates once after rotating the camera.",
perPlayer = { on = "performanceFor", off = "qualityFor" },
rules = { cfg = { performanceMode = true } } },
{ id = "base_outlines", off = "Hide base outlines", name = "Show base outlines", gameplay = true,
offDesc = "Bases are not drawn: contact and 1\" gaps are judged by eye, or with the card's own checks.",
desc = "Each fighter's base is drawn as a thin ring on its model, round or oval, so both players can see contact.",
rules = { cfg = { baseOutlines = true } } },
{ id = "long_powers", off = "RAW Continuous Powers", name = "Long Continuous Powers",
offDesc = "A Continuous Power lasts until the end of the Wyrd's activation (if not Maintain Control (S)).",
desc = "A Continuous Power lasts until the end of the Wyrd's next activation.",
rules = { cfg = { powersLastNext = true } } },
{ id = "shock_natural", off = "Modified Shock/Knockback", name = "Natural Shock/Knockback",
offDesc = "The Hit roll's modifiers count for Shock (X+) and Knockback (X+): (6+) with +1 to hit triggers on a 5.",
desc = "Only the die counts for Shock (X+) and Knockback (X+): (6+) triggers on a natural 6 alone.",
rules = { cfg = { shockNatural = true } } },
{ id = "single_knock", off = "Stacking Knockback/Concussive", name = "Single Knockback/Concussive",
offDesc = "Knockback and Concussive effects can accumulate.",
desc = "Knockback and Concussive effects are capped at one instance.",
rules = { cfg = { knockConcStack = false } } },
{ id = "rapid_one_hit", off = "Rapid Fire has Hit-Rolls", name = "Rapid Fire has 1 Hit-Roll",
offDesc = "A Shock hit at Rapid Fire makes every hit's Wound roll an automatic 6.",
desc = "A Shock hit at Rapid Fire makes only the first hit's Wound roll an automatic 6.",
rules = { cfg = { rapidOneHit = true } } },
{ id = "unstable_one", off = "Unstable: Rapid Fire", name = "Unstable: One Hit",
offDesc = "A natural 1 on an Unstable weapon's Hit roll: every hit the Firepower dice show goes to the shooter.",
desc = "A natural 1 on an Unstable weapon's Hit roll: 1 hit on the shooter.",
rules = { cfg = { unstableAll = false } } },
{ id = "hand_heavy", off = "Hand Weapon (no melee / no light)", name = "Heavy Hand Weapon (melee)",
offDesc = "A fighter with neither a Melee nor a Light weapon fights with a Hand Weapon (E, S, AP -, L 1, Melee).",
desc = "No Melee weapon (Light / AA weapons don't count): a Hand Weapon (E, S, AP -, L 1, Heavy, Melee, DriveBy).",
rules = { cfg = { handWeapon = { light = false, ignoreAA = true, profiles = {
{ SR = "E", LR = "-", S = "S", AP = "-", L = "1", traits = "Heavy, Melee, DriveBy" } } } } } },
{ id = "biceps_move", off = "Biceps: Initiative",
offDesc = "Bulging Biceps: a Braced Shot moves up to the fighter's Initiative in inches.",
choices = {
{ name = "Biceps: Strength", desc = "Bulging Biceps: a Braced Shot moves up to the fighter's Strength in inches.",
rules = { cfg = { bicepsMove = { "S" } } } },
{ name = "Best of Ini / Str",
desc = "Bulging Biceps: a Braced Shot moves up to the fighter's best of Initiative or Strength in inches.",
rules = { cfg = { bicepsMove = { "I", "S" } } } },
} },
},
on = {},
pick = {},
page = false,
colours = {},
scope = "me",
you = nil,
ROW = 94,
HEAD = 84, FOOT = 80, ACCENT = 46, SUB = 40, SUB_FONT = 22, DIV_UP = 24,
TITLE = 50, TITLE_FONT = 30, BACK = { -150, 24, -46, 64 }, BACK_FONT = 18,
RADIO_W = 316, RADIO_H = 38, RADIO_GAP = 14, RADIO_FONT = 19,
DESC = 62, DESC_W = 640, DESC_H = 40, DESC_FONT = 17, SEP_UP = 8, SEP_W = 620,
APPLY_W = 520, APPLY_H = 48, APPLY_UP = 24, APPLY_FONT = 22,
SCOPE_W = 220, SCOPE_H = 32, SCOPE_FONT = 17,
}
local PANEL_W, PANEL_H = 1480, 714
local LAYOUT = {
SIDES = { { 10, 70, 500, 642 }, { 980, 70, 1470, 642 } },
MID = { 554, 10, 926, 642 },
SIDE_CUT = { 40, 40, 40, 40 }, SIDE_ACCENT = 46,
MID_CUT = { 56, 56, 20, 20 }, MID_ACCENT = 40,
LINKS = { 210, 470 }, LINK_DOT = 7,
RAIL = { 656, 704 }, RAIL_GAP = 8, RAIL_CUT = 16, RAIL_FONT = 18, FEEDBACK_W = 44, MARK = "✉", MARK_FONT = 24, MARK_DETAIL = 2,
SIDE = {
NAME = 44, NAME_W = 380, NAME_H = 64, NAME_FONT = 32, NAME_MIN = 14,
NAME_RULE = 78, RULE_W = 300,
VP_HEAD = 118, VP = 218, VP_FONT = 150, VP_HIT = { 90, 300 }, HEAD_FONT = 24,
HINT = 200, HINT_GAP = 44, HINT_FONT = 30,
VP_RULE = 308,
ROLE = { -95, 328, 95, 366 }, ROLE_CUT = 10, ROLE_FONT = 22,
BOTTLE = 424, HEAD_W = 240,
DICE = 496, LD_X = -112, LD_FONT = 30, VAL_X = -32, ROLL_X = 58,
PLATE = { -170, 396, 170, 552 }, PLATE_CUT = 14,
SPLIT = {
X = 116, GANG = 406, GANG_W = 150, GANG_FONT = 16,
XBTN = { 76, 394, 100, 418 }, XFONT = 16,
HEAD = 434, HEAD_FONT = 20, HEAD_W = 190,
DICE = 500, R = 30, LD_X = -78, LD_FONT = 24, VAL_X = -16, VAL_FONT = 26, ROLL_X = 58,
PLATE = { -104, 388, 104, 546 }, RULE = { 396, 538 },
},
},
ROUND = {
INFO_H = 30, INFO_CUT = 14, INFO_GAP = 8, INFO_FONT = 17,
CAPTION = 94, CAPTION_FONT = 46, RULE_IN = 32, RULE_GAP = 92,
GEAR = 342, GEAR_SIZE = 320, GLOW_SIZE = 260, RING = 116, FONT = 222, DROP = 6, HIT = 240,
END = { -100, 542, 100, 590 }, END_CUT = 12, END_FONT = 24,
NOTE = 616, NOTE_W = 320, NOTE_H = 46, NOTE_FONT = 21,
},
}
function STAND.point(x, y, up)
local k = (tonumber(tostring(PANEL.scale):match("[%d.]+")) or 1) / 100
local a = math.rad(STAND.ANGLE)
local along = (y + PANEL_H / 2) * k
up = up or 0
return -x * k, STAND.EDGE + along * math.sin(a) + up * math.cos(a), -along * math.cos(a) + up * math.sin(a)
end
function STAND.place()
local x, y, z = STAND.point(0, 0, STAND.UP)
PANEL.position = string.format("%.6g %.6g %.6g", x * 100, z * 100, -y * 100)
PANEL.rotation = string.format("%g 0 180", STAND.ANGLE)
end
STAND.place()
local turn = 0
local vp, vpNames = { 0, 0 }, { "Player 1", "Player 2" }
local TEAM = {
gangs = { {}, {} },
NAMES = { "Alpha", "Omega" },
shown = {},
tagged = {},
dropper = {},
drops = 0,
told = nil,
hover = { token = 0 },
LINGER = 0.6,
}
local SHAPE = {
parts = {},
CUT = { 12, 0, 12, 0 },
MIN = 9,
}
function SHAPE.at(x, y)
return string.format('offsetXY="%g %g"', x - PANEL_W / 2, PANEL_H / 2 - y)
end
function SHAPE.line(a, b, w, color, e0, e1, id)
local dx, dy = b[1] - a[1], b[2] - a[2]
local len = math.sqrt(dx * dx + dy * dy)
if len < 1e-6 then return "" end
e0, e1 = e0 or 0, e1 or 0
local x = (a[1] + b[1]) / 2 + dx / len * (e1 - e0) / 2
local y = (a[2] + b[2]) / 2 + dy / len * (e1 - e0) / 2
local deg = math.deg((math.atan2 or math.atan)(-dy, dx))
if deg > 90 then deg = deg - 180 elseif deg <= -90 then deg = deg + 180 end
local art = ART.EDGE ~= ""
return string.format('<%s%s %s width="%g" height="%g"%s%s color="%s" raycastTarget="false" />',
art and "Image" or "Panel", id and (' id="' .. id .. '"') or "", SHAPE.at(x, y), len + e0 + e1,
art and w * ART.EDGE_ART or w, math.abs(deg) > 1e-6 and string.format(' rotation="0 0 %g"', deg) or "",
art and ' image="mundaneEdge"' or "", color)
end
function SHAPE.lines(pts, w, color, closed, id)
local n = #pts
local function past(i)
if not closed and (i == 1 or i == n) then return 0 end
local p, q, r = pts[(i - 2) % n + 1], pts[i], pts[i % n + 1]
local ax, ay, bx, by = q[1] - p[1], q[2] - p[2], r[1] - q[1], r[2] - q[2]
local cos = (ax * bx + ay * by) / math.max(1e-9, math.sqrt((ax * ax + ay * ay) * (bx * bx + by * by)))
local turn = math.min(math.acos(math.max(-1, math.min(1, cos))), math.rad(120))
return w / 2 * math.tan(turn / 2) + 0.1 * w
end
local out = {}
for i = 1, closed and n or n - 1 do
local j = i % n + 1
out[#out + 1] = SHAPE.line(pts[i], pts[j], w, color, past(i), past(j), id and (id .. "Line_" .. (#out + 1)))
end
return table.concat(out), #out
end
function SHAPE.path(box, cut)
local x0, y0, x1, y1 = box[1], box[2], box[3], box[4]
local tl, tr, br, bl = cut[1], cut[2], cut[3], cut[4]
local pts = {}
for _, p in ipairs({ { x0 + tl, y0 }, { x1 - tr, y0 }, { x1, y0 + tr }, { x1, y1 - br },
{ x1 - br, y1 }, { x0 + bl, y1 }, { x0, y1 - bl }, { x0, y0 + tl } }) do
local last = pts[#pts]
if not (last and last[1] == p[1] and last[2] == p[2]) then pts[#pts + 1] = p end
end
if pts[1][1] == pts[#pts][1] and pts[1][2] == pts[#pts][2] then pts[#pts] = nil end
return pts
end
function SHAPE.fill(box, cut, color, id)
local x0, y0, x1, y1 = box[1], box[2], box[3], box[4]
local top, bottom = math.max(cut[1], cut[2]), math.max(cut[3], cut[4])
local out = {}
local function piece(at, w, h, turned)
out[#out + 1] = string.format('<Panel%s %s width="%g" height="%g"%s color="%s" />',
id and string.format(' id="%sFill_%d"', id, #out + 1) or "", at, w, h,
turned and ' rotation="0 0 45"' or "", color)
end
local function rect(a, b, c, d)
if c - a > 0 and d - b > 0 then piece(SHAPE.at((a + c) / 2, (b + d) / 2), c - a, d - b) end
end
rect(x0, y0 + math.max(0, top - 0.5), x1, y1 - math.max(0, bottom - 0.5))
rect(x0 + cut[1], y0, x1 - cut[2], y0 + top)
rect(x0 + cut[4], y1 - bottom, x1 - cut[3], y1)
for k, c in ipairs(cut) do
if c > 0 then
local x = (k == 1 or k == 4) and x0 + c or x1 - c
local y = k <= 2 and y0 + c or y1 - c
piece(SHAPE.at(x, y), c * math.sqrt(2), c * math.sqrt(2), true)
end
end
return table.concat(out), #out
end
SHAPE.CORNERS = {
function(b) return b[1], b[2], 0, 1, 1, 0 end,
function(b) return b[3], b[2], -1, 0, 0, 1 end,
function(b) return b[3], b[4], 0, -1, -1, 0 end,
function(b) return b[1], b[4], 1, 0, 0, -1 end,
}
function SHAPE.accents(box, cut, which, len)
local out = {}
for _, k in ipairs(which) do
local px, py, ux, uy, vx, vy = SHAPE.CORNERS[k](box)
local c = cut[k]
out[#out + 1] = SHAPE.lines({ { px + (c + len) * ux, py + (c + len) * uy }, { px + c * ux, py + c * uy },
{ px + c * vx, py + c * vy }, { px + (c + len) * vx, py + (c + len) * vy } }, LOOK.ACCENT, LOOK.GOLD, false)
end
return table.concat(out)
end
function SHAPE.shape(box, cut, look, w, id)
local fill, fills = SHAPE.fill(box, cut, look.fill, id)
local line, lines = "", 0
if w then line, lines = SHAPE.lines(SHAPE.path(box, cut), w, look.line, true, id) end
if id then SHAPE.parts[id] = { fills = fills, lines = lines, fill = look.fill, line = look.line } end
return fill .. line
end
function SHAPE.panel(box, cut, which, len)
return SHAPE.shape(box, cut, { fill = LOOK.FILL, line = LOOK.GOLD }, LOOK.LINE) ..
SHAPE.accents(box, cut, which, len)
end
function SHAPE.dot(x, y, r, color)
return string.format('<Panel %s width="%g" height="%g" rotation="0 0 45" color="%s" />',
SHAPE.at(x, y), r * math.sqrt(2), r * math.sqrt(2), color)
end
SHAPE.EM = {}
for chars, em in pairs({ [" ijlI.,|'"] = 0.278, ["ft():-!;[]/"] = 0.333, r = 0.389, ['"'] = 0.474, z = 0.5,
["acekpsvxy0123456789J"] = 0.556, ["+"] = 0.584, ["bdghnopquFLTZ?"] = 0.611,
["EPSVXY"] = 0.667, ["ABCDHKNRU&"] = 0.722, ["wGOQ"] = 0.778, M = 0.833, ["m%"] = 0.889,
W = 0.944, ["@"] = 0.975 }) do
for c in chars:gmatch(".") do SHAPE.EM[c] = em end
end
SHAPE.SIGNS = { { "︎", "" }, { "✉", "G" }, { "●", "n" }, { "○", "n" }, { "°", "r" }, { "▲", "W" }, { "▼", "W" },
{ "◄", "W" }, { "►", "W" } }
function SHAPE.width(s, size)
s = tostring(s or "")
for _, sign in ipairs(SHAPE.SIGNS) do s = s:gsub(sign[1], sign[2]) end
local n = 0
for c in s:gmatch(".") do n = n + (SHAPE.EM[c] or 0.611) end
return n * (size or 1)
end
function SHAPE.fit(text, w, h, max, min)
min = min or SHAPE.MIN
local lines = nil
for size = max, min, -1 do
lines = {}
for given in (tostring(text or "") .. "\n"):gmatch("([^\n]*)\n") do
local first = #lines + 1
for word in given:gmatch("%S+") do
local cur = #lines >= first and lines[#lines]
if cur and SHAPE.width(cur .. " " .. word, size) <= w then lines[#lines] = cur .. " " .. word
else lines[#lines + 1] = word end
end
end
local fits = #lines * size * 1.2 <= h
for _, l in ipairs(lines) do fits = fits and SHAPE.width(l, size) <= w end
if fits then return table.concat(lines, "\n"), size end
end
return table.concat(lines, "\n"), min
end
function SHAPE.fitLine(text, w, max, min)
local em = SHAPE.width(text)
if em <= 0 then return text, max end
return text, math.max(min or SHAPE.MIN, math.min(max, math.floor(w / em)))
end
function SHAPE.esc(s)
return (tostring(s or ""):gsub("&", "and"):gsub("[<>]", ""))
end
function SHAPE.font(size, detail)
local fs = math.max(1, math.floor(size * (detail or TEXT_DETAIL) + 0.5))
return fs, size / fs
end
function SHAPE.sized(size, w, h, detail)
local fs, sc = SHAPE.font(size, detail)
return string.format('width="%.6g" height="%.6g" fontSize="%d" scale="%.9g %.9g 1"', w / sc, h / sc, fs, sc, sc)
end
function SHAPE.size(id, size)
local fs, sc = SHAPE.font(size)
self.UI.setAttribute(id, "fontSize", string.format("%d", fs))
self.UI.setAttribute(id, "scale", string.format("%.9g %.9g 1", sc, sc))
end
function SHAPE.text(x, y, w, h, text, size, ink, id, extra, detail, bare)
return string.format('<Text%s%s %s %s fontStyle="Bold" alignment="MiddleCenter"%s color="%s" raycastTarget="false">%s</Text>',
id and (' id="' .. id .. '"') or "", extra or "", SHAPE.at(x, y), SHAPE.sized(size, w, h, detail),
bare and "" or ' horizontalOverflow="Overflow" verticalOverflow="Overflow"', ink, SHAPE.esc(text))
end
function SHAPE.hit(id, fn, x, y, w, h)
return string.format('<Button id="%s" %s width="%g" height="%g" colors="%s" onMouseUp="%s" />',
id, SHAPE.at(x, y), w, h, LOOK.HOVER, fn)
end
function SHAPE.button(t)
local b = t.box
local x, y, w, h = (b[1] + b[3]) / 2, (b[2] + b[4]) / 2, b[3] - b[1], b[4] - b[2]
local look = type(t.look) == "table" and t.look or LOOK.BUTTONS[t.look or "plain"]
local text, size = t.label or "", t.size
if t.fit ~= false then text, size = SHAPE.fitLine(text, w - 16, t.size) end
local out = SHAPE.shape(b, t.cut or SHAPE.CUT, look, t.line ~= false and LOOK.EDGE or nil, t.id)
if t.id then
local p = SHAPE.parts[t.id]
p.box, p.txt, p.w, p.h, p.size, p.fit = b, t.txt, w - 16, h - 4, t.size, t.fit ~= false
end
return out .. SHAPE.text(x, y, w - 8, h, text, size, look.ink, t.txt, nil, t.detail, t.bare) ..
(t.fn and SHAPE.hit(t.btn, t.fn, x, y, w, h) or "")
end
function SHAPE.paint(id, look, text)
local p = SHAPE.parts[id]
if not p then return end
look = type(look) == "table" and look or LOOK.BUTTONS[look] or {}
if text and p.txt then
local shown, size = text, p.size
if p.fit then shown, size = SHAPE.fitLine(text, p.w, p.size) end
setLabel(p.txt, shown)
SHAPE.size(p.txt, size)
end
if look.fill and look.fill ~= p.fill then
for k = 1, p.fills do self.UI.setAttribute(id .. "Fill_" .. k, "color", look.fill) end
p.fill = look.fill
end
if look.line and look.line ~= p.line then
for k = 1, p.lines do self.UI.setAttribute(id .. "Line_" .. k, "color", look.line) end
p.line = look.line
end
if look.ink and p.txt then self.UI.setAttribute(p.txt, "color", look.ink) end
end
local RESET = {
LABEL = "Reset Fighters",
ASK = "Click again to reset",
WAIT = 4,
ASKING = "red",
asking = false, token = 0,
}
local SETUP = {
ROWS = {
{ label = "Map Size", map = true },
{ label = "Roll for Deployment", key = "deployment", say = "Deployment", deploy = true, cycle = true,
results = { "Sniping Range", "Face Off", "Stand Off", "Ambush", "Free for All", "Chance Encounter" } },
{ label = "Roll for Objective", key = "objective", say = "Objective", cycle = true,
results = { "King of the Hive", "Turf War", "Tunnel Clash", "Object Lesson", "Flank 'em", "Burn Them Out" } },
{ label = "Roll for Crews", key = "crews", say = "Crew", cycle = true,
results = { "Hybrid (3 + D3) - Reinforcements (5) - D3 per Round", "Custom (10)", "Hybrid (3 + 4)",
"Attacker: Hybrid (4 + 4)  ||  Defender: Custom (3) - Reinforcements (7) - D3 per Round",
"Custom (5)", "Hybrid (D3 + 5)" },
button = { [1] = "Hybrid (3 + D3)\nReinforcements (5) - D3 per Round",
[4] = "Attacker: Hybrid (4 + 4)\nDefender: Custom (3) - Reinforcements (7) - D3 per Round" } },
{ label = "Determine Attacker | Defender", key = "sides", rollOff = true },
{ label = "Choose Crews" },
{ label = "Gang Tactics" },
{ label = "Deployment (Defender starts)" },
{ label = "Start Game", start = true },
},
attacker = 1,
map = 36,
rolled = {},
rolling = {},
HEAD = 48, HEAD_FONT = 30,
TOP = 76, BOTTOM = 18, INSET = 26, GAP = 7, CUT = 12,
FONT = 18, START_FONT = 22,
TOOL_W = 34, TOOL_GAP = 6, TOOL_CUT = 6, TOOL_FONT = 13, ARROW_FONT = 10,
CYCLE_W = 26, CYCLE_GAP = 5, CYCLE_FONT = 14,
ATTACKER = "#E0B830", DEFENDER = "#2BB3AD",
SAY = { 1, 0.85, 0.4 },
}
function SETUP.place(k)
local col, n, row = LAYOUT.MID, #SETUP.ROWS, SETUP.ROWS[k]
local x0, x1 = col[1] + SETUP.INSET, col[3] - SETUP.INSET
local h = (col[4] - SETUP.BOTTOM - SETUP.TOP - (n - 1) * SETUP.GAP) / n
local y0 = SETUP.TOP + (k - 1) * (h + SETUP.GAP)
if not (row.deploy or row.cycle) then return { x0, y0, x1, y0 + h } end
local tools = {}
if row.cycle then
local cw, g = SETUP.CYCLE_W, SETUP.CYCLE_GAP
tools.prev = { x0, y0, x0 + cw, y0 + h }
tools.next = { x1 - cw, y0, x1, y0 + h }
x0, x1 = x0 + cw + g, x1 - cw - g
end
if row.deploy then
local tw, g = SETUP.TOOL_W, SETUP.TOOL_GAP
tools.turn = { x1 - 2 * tw - g, y0, x1 - tw - g, y0 + h }
tools.up = { x1 - tw, y0, x1, y0 + h / 2 - 2 }
tools.down = { x1 - tw, y0 + h / 2 + 2, x1, y0 + h }
x1 = x1 - 2 * (tw + g)
end
return { x0, y0, x1, y0 + h }, tools
end
function SETUP.side(n)
local team = TEAM.of(n)
if team then return "Team " .. team end
local name = trim(tostring(vpNames[n] or ""))
return name ~= "" and name or ("Player " .. n)
end
function SETUP.reminder()
for _, row in ipairs(SETUP.ROWS) do
local text = row.key == "crews" and row.results[SETUP.rolled.crews or 0]
if text then
local out = {}
for part in (text .. "||"):gmatch("(.-)||") do
local limit, each = part:match("(Reinforcements %(%d+%)) %- (%S+) per Round")
if each then
local who = trim(part):match("^(%a+):")
out[#out + 1] = (who and who .. ": " or "") .. limit .. " - " .. each
end
end
return #out > 0 and table.concat(out, ", ") or nil
end
end
end
function SETUP.view(k)
local row = SETUP.ROWS[k]
local text = row.label
local face = row.key and SETUP.rolled[row.key]
if row.map then text = string.format('Map Size: %d" x %d"', SETUP.map, SETUP.map)
elseif SETUP.rolling[k] then text = "Rolling..."
elseif face and row.rollOff then text = SETUP.side(face) .. " chooses"
elseif face then text = row.say .. ": " .. (row.button and row.button[face] or row.results[face])
elseif row.start then text = text:upper()
end
local b = SETUP.place(k)
return SHAPE.fit(text, b[3] - b[1] - 16, b[4] - b[2] - 4, row.start and SETUP.START_FONT or SETUP.FONT)
end
function SETUP.note()
local R, text = LAYOUT.ROUND, SETUP.reminder()
local fitted, size = SHAPE.fit(text or "", R.NOTE_W, R.NOTE_H, R.NOTE_FONT)
return fitted, size, text ~= nil
end
function SETUP.xml()
local col = LAYOUT.MID
local out = { string.format('<Panel id="setupPanel" active="%s" width="%d" height="%d" color="#00000000">',
tostring(turn < 1), PANEL_W, PANEL_H),
SHAPE.text((col[1] + col[3]) / 2, SETUP.HEAD, col[3] - col[1] - 80, SETUP.HEAD_FONT * 1.4, "GAME SETUP",
SETUP.HEAD_FONT, LOOK.HEAD) }
local c = SETUP.CUT
local cut, square = { c, 0, c, 0 }, { 0, 0, 0, 0 }
local arrow = { fill = LOOK.BUTTONS.plain.fill, line = LOOK.GOLD, ink = LOOK.GOLD }
for k, row in ipairs(SETUP.ROWS) do
local box, tools = SETUP.place(k)
local text, size = SETUP.view(k)
out[#out + 1] = SHAPE.button({ box = box, cut = row.cycle and square or cut, look = row.start and "gold" or "plain", label = text,
size = size, fit = false, fn = row.start and "onAdvanceTurn" or "onSetup",
btn = "setupBtn_" .. k, txt = "setupTxt_" .. k })
if tools and tools.prev then
out[#out + 1] = SHAPE.button({ box = tools.prev, cut = { c, 0, 0, 0 }, look = arrow, label = "◄",
size = SETUP.CYCLE_FONT, fit = false, fn = "onSetupCycle", btn = "setupPrev_" .. k })
out[#out + 1] = SHAPE.button({ box = tools.next, cut = { 0, 0, c, 0 }, look = arrow, label = "►",
size = SETUP.CYCLE_FONT, fit = false, fn = "onSetupCycle", btn = "setupNext_" .. k })
end
if tools and tools.turn then
out[#out + 1] = SHAPE.button({ box = tools.turn, cut = { SETUP.TOOL_CUT, 0, SETUP.TOOL_CUT, 0 }, label = "90°",
size = SETUP.TOOL_FONT, fit = false, fn = "onDeployTool", btn = "deployTurn" })
out[#out + 1] = SHAPE.button({ box = tools.up, cut = square, label = "▲", size = SETUP.ARROW_FONT,
fit = false, fn = "onDeployTool", btn = "deployUp" })
out[#out + 1] = SHAPE.button({ box = tools.down, cut = square, label = "▼", size = SETUP.ARROW_FONT,
fit = false, fn = "onDeployTool", btn = "deployDown" })
end
end
out[#out + 1] = "</Panel>"
return table.concat(out, "\n")
end
function SETUP.draw(k)
local text, size = SETUP.view(k)
SHAPE.size("setupTxt_" .. k, size)
setLabel("setupTxt_" .. k, text)
end
function SETUP.drawAll()
for k in ipairs(SETUP.ROWS) do SETUP.draw(k) end
end
function SETUP.role(n)
if n == SETUP.attacker then return "Attacker", SETUP.ATTACKER end
return "Defender", SETUP.DEFENDER
end
function SETUP.swap()
SETUP.attacker = 3 - SETUP.attacker
for n = 1, 2 do
local word, fill = SETUP.role(n)
SHAPE.paint("vpRole_" .. n, { fill = fill }, word:upper())
end
printToAll(string.format("%sAttacker: %s -- Defender: %s", CHAT_PREFIX, SETUP.side(SETUP.attacker),
SETUP.side(3 - SETUP.attacker)), SETUP.SAY)
end
function DEPLOY.find()
local out = {}
for _, o in ipairs(DEPLOY.objs or {}) do
if not (o.isDestroyed and o.isDestroyed()) then out[#out + 1] = o end
end
if #out > 0 then return out end
local ok, list = pcall(function() return getObjectsWithTag(DEPLOY.TAG) end)
DEPLOY.objs = ok and type(list) == "table" and list or {}
return DEPLOY.objs
end
function DEPLOY.remove()
local any = false
local ok, list = pcall(function() return getObjectsWithTag(DEPLOY.TAG) end)
for _, o in ipairs(ok and type(list) == "table" and list or {}) do
any = true
pcall(function() o.destruct() end)
end
for _, o in ipairs(DEPLOY.objs or {}) do
pcall(function() if not o.isDestroyed() then any = true; o.destruct() end end)
end
DEPLOY.objs = {}
return any
end
function DEPLOY.model(face)
local mesh = DEPLOY.MESH[face] or {}
if mesh.apart then return DEPLOY.ZONE, DEPLOY.COLLIDER, SETUP.map / DEPLOY.BASE, mesh.apart end
if mesh[1] == nil then return mesh[SETUP.map] or "", DEPLOY.COLLIDER, 1 end
return mesh[1], DEPLOY.COLLIDER, 1
end
function DEPLOY.turned(x, z, yaw)
local a = math.rad(yaw)
return x * math.cos(a) + z * math.sin(a), -x * math.sin(a) + z * math.cos(a)
end
function DEPLOY.spawn(face, name)
DEPLOY.remove()
local url, collider, stretch, apart = DEPLOY.model(face)
if url == "" or not spawnObject then
printToAll(string.format('%sNo deployment model for %s on a %d" x %d" map yet.', CHAT_PREFIX, name or "?",
SETUP.map, SETUP.map), { 0.7, 0.7, 0.7 })
return {}
end
local spots = apart and { { apart, 0 }, { -apart, 180 } } or { { 0, 0 } }
for _, spot in ipairs(spots) do
local x, z = DEPLOY.turned(0, spot[1], DEPLOY.turn)
local ok, o = pcall(spawnObject, {
type = "Custom_Model",
position = { x, 0, z },
rotation = { 0, (DEPLOY.turn + spot[2]) % 360, 0 },
scale = { stretch, DEPLOY.tall, 1 },
sound = false,
callback_function = function(obj)
pcall(function()
obj.setLock(true)
obj.setName("Deployment: " .. (name or ""))
obj.setColorTint(DEPLOY.TINT)
end)
end,
})
if ok and o then
pcall(function()
o.setCustomObject({ mesh = url, collider = collider, type = 0, material = DEPLOY.MATERIAL, cast_shadows = false })
end)
pcall(function() o.setLock(true) end)
pcall(function() o.addTag(DEPLOY.TAG) end)
DEPLOY.objs[#DEPLOY.objs + 1] = o
end
end
return DEPLOY.objs
end
function DEPLOY.again()
for _, row in ipairs(SETUP.ROWS) do
local face = row.deploy and SETUP.rolled[row.key]
if face then return DEPLOY.spawn(face, row.results[face]) end
end
return {}
end
function SETUP.rollOff(k, color)
SETUP.rolling[k] = true
SETUP.draw(k)
DICE.request({ kinds = { "d6", "d6" }, apart = DICE.APART, inOrder = true, color = color,
done = function(faces, digital)
local how = digital and " (rolled digitally)" or ""
if faces[1] == faces[2] then
DICE.announce(string.format("%sRoll-off: %s and %s both roll %d -- rolled again%s", CHAT_PREFIX,
SETUP.side(1), SETUP.side(2), faces[1], how), SETUP.SAY)
return SETUP.rollOff(k, color)
end
local win = faces[1] > faces[2] and 1 or 2
local was = SETUP.rolled[SETUP.ROWS[k].key]
SETUP.rolling[k] = nil
SETUP.rolled[SETUP.ROWS[k].key] = win
SETUP.draw(k)
DICE.announce(string.format("%s%s chooses%s", CHAT_PREFIX, SETUP.side(win), how), SETUP.SAY)
if was ~= win then SETUP.busAttacker(color) end
end })
end
local BOTTLE = {
due = {},
hand = {},
seen = {},
R = 38,
ICON = 0.78,
FONT = 32,
HAND = "#F0C060",
UP = "#6EE07A",
HARD = "#F2D24B",
HINT = "[ NO NAME SET ]",
HOW = { "Move a scribed Model", "beneath this panel to", "set the Gangname" },
ZONE = 140,
}
function BOTTLE.diamond(id, n, x, y, label, fn, ink, r, font)
r = r or BOTTLE.R
local side = r * math.sqrt(2)
local frame = nil
if ART.FRAME ~= "" then
frame = string.format('<Image %s width="%g" height="%g" rotation="0 0 45" image="mundaneFrame" color="%s"' ..
' raycastTarget="false" />', SHAPE.at(x, y), side * ART.FRAME_SIZE, side * ART.FRAME_SIZE, LOOK.GOLD)
else
frame = (SHAPE.lines({ { x, y - r }, { x + r, y }, { x, y + r }, { x - r, y } }, LOOK.EDGE, LOOK.GOLD, true))
end
return string.format('<Button id="%s_%s" %s width="%g" height="%g" rotation="0 0 45" colors="%s" onMouseUp="%s" />',
id, tostring(n), SHAPE.at(x, y), side, side, LOOK.DIAMOND, fn) ..
frame .. SHAPE.text(x, y, side, side, label, font or BOTTLE.FONT, ink or LOOK.TEXT, id .. "Txt_" .. tostring(n))
end
function BOTTLE.nameView(n)
local S = LAYOUT.SIDE
local team = TEAM.of(n)
local text = team and ("Team " .. team) or BOTTLE.named(n) and trim(tostring(vpNames[n])):upper()
or BOTTLE.HINT
local size = math.floor(math.min(S.NAME_FONT, (S.NAME_W - 24) / math.max(0.01, SHAPE.width(text))))
return text, math.max(S.NAME_MIN, size)
end
local function group(id, on, inner)
return string.format('<Panel id="%s" active="%s" width="%d" height="%d" color="#00000000">\n%s\n</Panel>',
id, tostring(on), PANEL_W, PANEL_H, inner)
end
local function halfXml(n, h, gang)
local S, P = LAYOUT.SIDE, LAYOUT.SIDE.SPLIT
local box = LAYOUT.SIDES[n]
local hx, top = (box[1] + box[3]) / 2 + (h == 1 and -P.X or P.X), box[2]
local sfx = n .. "_" .. h
local slot = { gang = gang or "", sfx = sfx }
local v, will = BOTTLE.valueOf(slot)
local name = trim(tostring(gang or "")):upper()
local _, gsize = SHAPE.fitLine(name, P.GANG_W, P.GANG_FONT)
local dy = top + P.DICE
local roll = BOTTLE.diamond("bottleRoll", sfx, hx + P.ROLL_X, dy, DIE_ICON == "" and "D" or "", "onBottleRoll",
nil, P.R, P.VAL_FONT)
if DIE_ICON ~= "" then
local s = P.R * math.sqrt(2) * BOTTLE.ICON
roll = roll .. string.format('<Image id="bottleRollIcon_%s" %s width="%g" height="%g" image="mundaneDie"' ..
' raycastTarget="false" />', sfx, SHAPE.at(hx + P.ROLL_X, dy), s, s)
end
local pc = S.PLATE_CUT
local plate = { hx + P.PLATE[1], top + P.PLATE[2], hx + P.PLATE[3], top + P.PLATE[4] }
local xb = { hx + P.XBTN[1], top + P.XBTN[2], hx + P.XBTN[3], top + P.XBTN[4] }
local xml = table.concat({
string.format('<Button id="teamArea_%s" %s width="%g" height="%g" colors="#00000000|#00000000|#00000000|#00000000" />',
sfx, SHAPE.at((plate[1] + plate[3]) / 2, (plate[2] + plate[4]) / 2), plate[3] - plate[1], plate[4] - plate[2]),
group("bottle_" .. sfx, BOTTLE.litOf(gang), SHAPE.shape(plate, { pc, pc, pc, pc }, LOOK.BUTTONS.red, LOOK.EDGE)),
SHAPE.text(hx, top + P.GANG, P.GANG_W, P.GANG_FONT * 1.4, name, gsize, LOOK.TEXT, "bottleGang_" .. sfx),
SHAPE.text(hx, top + P.HEAD, P.HEAD_W, P.HEAD_FONT * 1.4, "BOTTLE CHECK", P.HEAD_FONT, LOOK.TEXT),
SHAPE.hit("bottleHead_" .. sfx, "onBottleHead", hx, top + P.HEAD, P.HEAD_W, P.HEAD_FONT * 1.4),
SHAPE.text(hx + P.LD_X, dy, 50, P.LD_FONT * 1.3, "Ld", P.LD_FONT, LOOK.TEXT),
BOTTLE.diamond("bottleVal", sfx, hx + P.VAL_X, dy, v and tostring(v) or "-", "onBottleValue",
BOTTLE.ink(sfx, will), P.R, P.VAL_FONT),
roll,
group("teamXg_" .. sfx, false, SHAPE.button({ box = xb, cut = { 6, 0, 6, 0 }, look = "red", label = "X",
size = P.XFONT, fit = false, fn = "onTeamRemove", btn = "teamX_" .. sfx })),
}, "\n")
return (xml:gsub('(<Button id="[%w_]-_' .. sfx .. '")', '%1 onMouseEnter="onTeamEnter" onMouseExit="onTeamExit"'))
end
local function sideXml(n)
local S, box = LAYOUT.SIDE, LAYOUT.SIDES[n]
local cx, top = (box[1] + box[3]) / 2, box[2]
local function rule(dy, color)
return (SHAPE.lines({ { cx - S.RULE_W / 2, top + dy }, { cx + S.RULE_W / 2, top + dy } }, LOOK.THIN, color))
end
local function across(b) return { cx + b[1], top + b[2], cx + b[3], top + b[4] } end
local named = BOTTLE.named(n)
local name, size = BOTTLE.nameView(n)
local word, fill = SETUP.role(n)
local v, will = BOTTLE.value(n)
local slots, team = BOTTLE.slots(n)
local L = TEAM.gangs[n] or {}
local P = S.SPLIT
local hintW = box[3] - box[1] - 60
local rx, dy = cx + S.ROLL_X, top + S.DICE
local roll = BOTTLE.diamond("bottleRoll", n, rx, dy, DIE_ICON == "" and "D" or "", "onBottleRoll")
if DIE_ICON ~= "" then
local s = BOTTLE.R * math.sqrt(2) * BOTTLE.ICON
roll = roll .. string.format('<Image id="bottleRollIcon_%d" %s width="%g" height="%g" image="mundaneDie"' ..
' raycastTarget="false" />', n, SHAPE.at(rx, dy), s, s)
end
local c, pc = S.ROLE_CUT, S.PLATE_CUT
return table.concat({
SHAPE.panel(box, LAYOUT.SIDE_CUT, { 1, 2, 3, 4 }, LAYOUT.SIDE_ACCENT),
string.format('<InputField id="vpName_%d" %s %s fontStyle="Bold"' ..
' characterLimit="40" textAlignment="MiddleCenter" textColor="%s" colors="#00000000|#FFFFFF0D|#FFFFFF14|#00000000"' ..
' text="%s" onEndEdit="onVpName" />', n, SHAPE.at(cx, top + S.NAME), SHAPE.sized(size, S.NAME_W, S.NAME_H),
LOOK.TEXT, xmlEsc(name)),
rule(S.NAME_RULE, LOOK.RULE),
group("vpShow_" .. n, named,
SHAPE.text(cx, top + S.VP_HEAD, S.RULE_W, S.HEAD_FONT * 1.4, "VICTORY POINTS", S.HEAD_FONT, LOOK.TEXT) ..
SHAPE.text(cx, top + S.VP, S.RULE_W, S.VP_FONT * 1.2, tostring(vp[n]), S.VP_FONT, LOOK.TEXT, "vpText_" .. n) ..
SHAPE.hit("vpBtn_" .. n, "onVp", cx, top + (S.VP_HIT[1] + S.VP_HIT[2]) / 2, S.RULE_W, S.VP_HIT[2] - S.VP_HIT[1])),
group("vpHint_" .. n, not named,
SHAPE.text(cx, top + S.HINT - S.HINT_GAP, hintW, S.HINT_FONT * 1.3, BOTTLE.HOW[1], S.HINT_FONT, LOOK.DIM) ..
SHAPE.text(cx, top + S.HINT, hintW, S.HINT_FONT * 1.3, BOTTLE.HOW[2], S.HINT_FONT, LOOK.DIM) ..
SHAPE.text(cx, top + S.HINT + S.HINT_GAP, hintW, S.HINT_FONT * 1.3, BOTTLE.HOW[3], S.HINT_FONT, LOOK.DIM)),
rule(S.VP_RULE, LOOK.RULE_TEXT),
SHAPE.button({ box = across(S.ROLE), cut = { c, c, c, c }, look = { fill = fill, ink = LOOK.BUTTONS.gold.ink },
line = false, label = word:upper(), size = S.ROLE_FONT, fn = "onSwapRoles", btn = "vpRoleBtn_" .. n,
id = "vpRole_" .. n, txt = "vpRoleTxt_" .. n }),
group("bottleOne_" .. n, not team, table.concat({
group("bottle_" .. n, BOTTLE.lit(n), SHAPE.shape(across(S.PLATE), { pc, pc, pc, pc }, LOOK.BUTTONS.red, LOOK.EDGE)),
SHAPE.text(cx, top + S.BOTTLE, S.HEAD_W, S.HEAD_FONT * 1.4, "BOTTLE CHECK", S.HEAD_FONT, LOOK.TEXT),
SHAPE.hit("bottleHead_" .. n, "onBottleHead", cx, top + S.BOTTLE, S.HEAD_W, S.HEAD_FONT * 1.4),
SHAPE.text(cx + S.LD_X, dy, 60, S.LD_FONT * 1.3, "Ld", S.LD_FONT, LOOK.TEXT),
BOTTLE.diamond("bottleVal", n, cx + S.VAL_X, dy, v and tostring(v) or "-", "onBottleValue",
BOTTLE.ink(tostring(n), will)),
roll,
}, "\n")),
group("bottleTwo_" .. n, team ~= nil, table.concat({
(SHAPE.lines({ { cx, top + P.RULE[1] }, { cx, top + P.RULE[2] } }, LOOK.THIN, LOOK.RULE)),
halfXml(n, 1, team and slots[1].gang or (L[1] and L[1].gang)),
halfXml(n, 2, team and slots[2].gang or (L[2] and L[2].gang)),
}, "\n")),
}, "\n")
end
local function roundView()
local R, text = LAYOUT.ROUND, tostring(turn)
local half = math.sqrt((SHAPE.width(text) / 2) ^ 2 + 0.36 ^ 2)
return text, math.floor(math.min(R.FONT, R.RING * 0.92 / half))
end
local function columnXml()
local R, col = LAYOUT.ROUND, LAYOUT.MID
local cx, gy = (col[1] + col[3]) / 2, R.GEAR
local number, size = roundView()
local note, noteSize, noteOn = SETUP.note()
local iy = col[2] + R.INFO_GAP
local ix = LAYOUT.MID_CUT[1] + R.INFO_GAP * (math.sqrt(2) - 1) - R.INFO_CUT
local out = {
SHAPE.panel(col, LAYOUT.MID_CUT, { 1, 2 }, LAYOUT.MID_ACCENT),
string.format('<Panel id="turnView" active="%s" width="%d" height="%d" color="#00000000">',
tostring(turn >= 1), PANEL_W, PANEL_H),
SHAPE.button({ box = { col[1] + ix, iy, col[3] - ix, iy + R.INFO_H }, cut = { R.INFO_CUT, R.INFO_CUT, 0, 0 },
look = FEEDBACK.showing() == "info" and "plain" or "dim", label = "Supported Mechanics", size = R.INFO_FONT,
fn = "onInfo", btn = "infoBtn", id = "info", txt = "infoTxt" }),
SHAPE.text(cx, R.CAPTION, 2 * R.RULE_GAP, R.CAPTION_FONT * 1.3, "ROUND", R.CAPTION_FONT, LOOK.HEAD, "turnCaption"),
(SHAPE.lines({ { col[1] + R.RULE_IN, R.CAPTION }, { cx - R.RULE_GAP, R.CAPTION } }, LOOK.THIN, LOOK.GOLD)),
(SHAPE.lines({ { cx + R.RULE_GAP, R.CAPTION }, { col[3] - R.RULE_IN, R.CAPTION } }, LOOK.THIN, LOOK.GOLD)),
}
if ART.GLOW ~= "" then
out[#out + 1] = string.format('<Image %s width="%g" height="%g" image="mundaneGlow" color="%s" raycastTarget="false" />',
SHAPE.at(cx, gy), R.GLOW_SIZE, R.GLOW_SIZE, LOOK.GLOW)
end
if ART.GEAR ~= "" then
out[#out + 1] = string.format('<Image %s width="%g" height="%g" image="mundaneGear" color="%s" raycastTarget="false" />',
SHAPE.at(cx, gy), R.GEAR_SIZE, R.GEAR_SIZE, LOOK.GOLD)
end
out[#out + 1] = SHAPE.text(cx, gy - R.DROP, 2 * R.RING + 60, R.FONT * 1.25, number, size, LOOK.NUMBER, "turnText")
out[#out + 1] = SHAPE.hit("turnBack", "onAdvanceTurn", cx, gy, R.HIT, R.HIT)
out[#out + 1] = SHAPE.button({ box = { cx + R.END[1], R.END[2], cx + R.END[3], R.END[4] },
cut = { R.END_CUT, 0, R.END_CUT, 0 }, look = "red", label = "END ROUND", size = R.END_FONT,
fn = "onAdvanceTurn", btn = "turnBtn", txt = "endRoundTxt" })
out[#out + 1] = SHAPE.text(cx, R.NOTE, R.NOTE_W, R.NOTE_H, note, noteSize, LOOK.NOTE, "roundNote",
' active="' .. tostring(noteOn) .. '"')
out[#out + 1] = "</Panel>"
out[#out + 1] = SETUP.xml()
return table.concat(out, "\n")
end
local function linksXml()
local L, out = LAYOUT, {}
for _, y in ipairs(L.LINKS) do
for _, span in ipairs({ { L.SIDES[1][3], L.MID[1] }, { L.MID[3], L.SIDES[2][1] } }) do
out[#out + 1] = (SHAPE.lines({ { span[1], y }, { span[2], y } }, LOOK.LINE, LOOK.GOLD))
out[#out + 1] = SHAPE.dot((span[1] + span[2]) / 2, y, L.LINK_DOT, LOOK.GOLD)
end
end
return table.concat(out, "\n")
end
local function railXml(x0, x1, list)
local L, n, fixed, shared = LAYOUT, #list, 0, 0
for _, b in ipairs(list) do
if b.w then fixed = fixed + b.w else shared = shared + 1 end
end
local w = (x1 - x0 - (n - 1) * L.RAIL_GAP - fixed) / math.max(1, shared)
local out, x = {}, x0
for k, b in ipairs(list) do
local bw = b.w or w
b.box = { x, L.RAIL[1], x + bw, L.RAIL[2] }
b.cut = { 0, 0, k == n and L.RAIL_CUT or 0, k == 1 and L.RAIL_CUT or 0 }
b.size = b.size or L.RAIL_FONT
out[#out + 1] = SHAPE.button(b)
x = x + bw + L.RAIL_GAP
end
return table.concat(out, "\n")
end
local function railsXml()
local L, out = LAYOUT, {}
for n, side in ipairs(L.SIDES) do
out[#out + 1] = railXml(side[1], side[3], {
{ label = "Roll Dice", fn = "onRollDiceBtn", btn = "rollDiceBtn_" .. n },
{ label = "Roll Firepower", fn = "onRollFirepowerBtn", btn = "rollFirepowerBtn_" .. n },
{ label = "Roll Injuries", fn = "onRollInjuriesBtn", btn = "rollInjuriesBtn_" .. n } })
end
out[#out + 1] = railXml(L.MID[1], L.MID[3], {
{ label = RESET.asking and RESET.ASK or RESET.LABEL, look = RESET.asking and RESET.ASKING or "plain",
fn = "onResetFighters", btn = "resetFighters", id = "resetFighters", txt = "resetFightersTxt" },
{ label = L.MARK, size = L.MARK_FONT, fit = false, w = L.FEEDBACK_W, detail = L.MARK_DETAIL, bare = true,
look = FEEDBACK.showing() == "feedback" and "gold" or "plain", fn = "onFeedback", btn = "feedbackBtn", id = "feedback",
txt = "feedbackMark" },
{ label = HOMEBREW.button(), fn = "onHomebrewOpen", btn = "homebrewBtn", id = "homebrewBtn",
txt = "homebrewBtnTxt" } })
local fb = SHAPE.parts.feedback
out[#out + 1] = SHAPE.text((fb.box[1] + fb.box[3]) / 2, (fb.box[2] + fb.box[4]) / 2, L.FEEDBACK_W,
L.RAIL[2] - L.RAIL[1], "", L.RAIL_FONT, fb.fill == LOOK.GOLD and LOOK.BUTTONS.gold.ink or LOOK.TEXT, "feedbackText")
return table.concat(out, "\n")
end
local function playXml()
return group("playSection", not HOMEBREW.page,
table.concat({ sideXml(1), sideXml(2), columnXml(), linksXml(), railsXml() }, "\n"))
end
local function hbText(s)
return (tostring(s or ""):gsub("&", "and"):gsub("[<>]", ""))
end
local function hbLook(set, k)
local opts, at = HOMEBREW.opts(set), HOMEBREW.k(HOMEBREW.pick[set.id])
local chosen = at == k
local desc = (opts[at] or opts[1]).desc or ""
if set.perPlayer then
local who = HOMEBREW.target()
desc = desc .. (who and (" (" .. who .. " only)") or " (everyone)")
end
return chosen and "gold" or "plain", (chosen and "● " or "○ ") .. hbText((opts[k] or {}).name),
hbText(desc)
end
local function hbScopeLook(k)
local chosen = (HOMEBREW.scope == "all") == (k == 2)
return chosen and "gold" or "plain", (chosen and "● " or "○ ") .. (k == 1 and "Just me" or "Everyone")
end
function HOMEBREW.box()
local L = LAYOUT
return { L.SIDES[1][1], L.MID[2], L.SIDES[2][3], L.RAIL[2] }
end
function HOMEBREW.outline()
local L, b = LAYOUT, HOMEBREW.box()
local top, sc, mc, rc = L.SIDES[1][2], L.SIDE_CUT[1], L.MID_CUT[1], L.RAIL_CUT
local rise = top - b[2]
local sx0, sx1 = L.MID[1] + mc - rise, L.MID[3] - mc + rise
return {
{ b[1], top + sc }, { b[1] + sc, top }, { sx0, top }, { L.MID[1] + mc, b[2] },
{ L.MID[3] - mc, b[2] }, { sx1, top }, { b[3] - sc, top }, { b[3], top + sc },
{ b[3], b[4] - rc }, { b[3] - rc, b[4] }, { b[1] + rc, b[4] }, { b[1], b[4] - rc },
}, sc, rc, sx0, sx1
end
function HOMEBREW.columns()
local cols = { {}, {} }
for i, set in ipairs(HOMEBREW.SETS) do
local col = cols[set.gameplay and 1 or 2]
col[#col + 1] = i
end
return cols
end
function HOMEBREW.rows(col, n)
local rows = 0
for k, i in ipairs(col) do
if n and k == n then return rows end
rows = rows + (HOMEBREW.SETS[i].perPlayer and 2 or 1)
end
return rows
end
function HOMEBREW.step()
local H, box, cols = HOMEBREW, HOMEBREW.box(), HOMEBREW.columns()
return (box[4] - H.FOOT - LAYOUT.SIDES[1][2] - H.HEAD) / math.max(1, HOMEBREW.rows(cols[1]), HOMEBREW.rows(cols[2]))
end
function HOMEBREW.scale()
local H = HOMEBREW
local s = math.min(1, HOMEBREW.step() / H.ROW)
return s, { RADIO_H = H.RADIO_H * s, DESC = H.DESC * s, DESC_H = H.DESC_H * s, SEP_UP = H.SEP_UP * s,
SCOPE_H = H.SCOPE_H * s }
end
function HOMEBREW.slot(mx, k, n)
local H = HOMEBREW
local span = 2 * H.RADIO_W + H.RADIO_GAP
local w = (span - (n - 1) * H.RADIO_GAP) / n
return mx - span / 2 + (k - 1) * (w + H.RADIO_GAP), w
end
function HOMEBREW.shapeXml()
local L, H, b = LAYOUT, HOMEBREW, HOMEBREW.box()
local pts, sc, rc, sx0, sx1 = HOMEBREW.outline()
local top, len = L.SIDES[1][2], L.MID_ACCENT
local rise = top - b[2]
local body, cut = { b[1], top, b[3], b[4] }, { sc, sc, rc, rc }
local fill = SHAPE.fill(body, cut, LOOK.FILL) ..
SHAPE.fill({ sx0, b[2], sx1, top + 1 }, { rise, rise, 0, 0 }, LOOK.FILL)
local line = SHAPE.lines(pts, LOOK.LINE, LOOK.GOLD, true)
local accents = SHAPE.accents(body, cut, { 1, 2, 3, 4 }, H.ACCENT)
for _, c in ipairs({ { sx0, -1 }, { sx1, 1 } }) do
local x, way = c[1], c[2]
accents = accents .. SHAPE.lines({ { x + way * len, top }, { x, top }, { x - way * rise, b[2] },
{ x - way * (rise + len), b[2] } }, LOOK.ACCENT, LOOK.GOLD, false)
end
return fill .. line .. accents
end
function HOMEBREW.desc(i)
local H = HOMEBREW
local _, _, desc = hbLook(H.SETS[i], 1)
local _, sz = HOMEBREW.scale()
return SHAPE.fit(desc, H.DESC_W - 8, sz.DESC_H, H.DESC_FONT)
end
local function homebrewXml()
local H, box = HOMEBREW, HOMEBREW.box()
local x0, y0, x1, y1 = box[1], box[2], box[3], box[4]
local cx, step, top = (x0 + x1) / 2, HOMEBREW.step(), LAYOUT.SIDES[1][2]
local _, sz = HOMEBREW.scale()
local _, _, _, sx0, sx1 = HOMEBREW.outline()
local room = sx1 - sx0 - 2 * (top - y0 - H.TITLE + H.TITLE_FONT * 0.4) - 4 * LOOK.LINE
local title = "SETTINGS"
local _, size = SHAPE.fitLine(title, room, H.TITLE_FONT)
local out = {
HOMEBREW.shapeXml(),
SHAPE.text(cx, y0 + H.TITLE, room, H.TITLE_FONT * 1.4, title, size, LOOK.HEAD),
SHAPE.button({ box = { x1 + H.BACK[1], top + H.BACK[2], x1 + H.BACK[3], top + H.BACK[4] }, label = "BACK",
size = H.BACK_FONT, fn = "onHomebrewBack", btn = "homebrewBack" }),
(SHAPE.lines({ { cx, top + H.DIV_UP }, { cx, y1 - H.FOOT } }, LOOK.THIN, LOOK.SEP)),
}
for c, col in ipairs(HOMEBREW.columns()) do
local mx = x0 + (c - 0.5) * (x1 - x0) / 2
out[#out + 1] = SHAPE.text(mx, top + H.SUB, H.DESC_W, H.SUB_FONT * 1.4, c == 1 and "GAMEPLAY / PERFORMANCE" or "HOMEBREW RULES",
H.SUB_FONT, LOOK.HEAD)
for n, i in ipairs(col) do
local set, y = H.SETS[i], top + H.HEAD + HOMEBREW.rows(col, n) * step
local count = #HOMEBREW.opts(set)
for k = 1, count do
local look, label = hbLook(set, k)
local bx, bw = HOMEBREW.slot(mx, k, count)
local id = string.format("hbOpt_%d_%d", i, k)
out[#out + 1] = SHAPE.button({ box = { bx, y, bx + bw, y + sz.RADIO_H }, look = look, label = label,
size = H.RADIO_FONT, fn = "onHomebrewOption", btn = id, id = id, txt = id .. "Txt" })
end
local desc, dsize = HOMEBREW.desc(i)
out[#out + 1] = SHAPE.text(mx, y + sz.DESC, H.DESC_W, sz.DESC_H, desc, dsize, LOOK.DIM, "hbDesc_" .. i)
local span = set.perPlayer and 2 or 1
if set.perPlayer then
for k = 1, 2 do
local look, label = hbScopeLook(k)
local bx = k == 1 and mx - H.RADIO_GAP / 2 - H.SCOPE_W or mx + H.RADIO_GAP / 2
local id = "hbScope_" .. k
out[#out + 1] = SHAPE.button({ box = { bx, y + step, bx + H.SCOPE_W, y + step + sz.SCOPE_H }, look = look,
label = label, size = H.SCOPE_FONT, fn = "onHomebrewScope", btn = id, id = id, txt = id .. "Txt" })
end
end
if n < #col then
out[#out + 1] = (SHAPE.lines({ { mx - H.SEP_W / 2, y + span * step - sz.SEP_UP },
{ mx + H.SEP_W / 2, y + span * step - sz.SEP_UP } }, LOOK.THIN, LOOK.SEP))
end
end
end
out[#out + 1] = SHAPE.button({ box = { cx - H.APPLY_W / 2, y1 - H.APPLY_UP - H.APPLY_H, cx + H.APPLY_W / 2,
y1 - H.APPLY_UP }, look = HOMEBREW.applyLook(), label = "APPLY SETTINGS", size = H.APPLY_FONT,
fn = "onHomebrewApply", btn = "homebrewApply", id = "homebrewApply", txt = "homebrewApplyTxt" })
return group("homebrewPage", H.page, table.concat(out, "\n"))
end
local function panelXml()
SHAPE.parts = {}
return string.format([[
<Defaults>
  <Panel rectAlignment="MiddleCenter"/>
  <Image rectAlignment="MiddleCenter"/>
  <Text rectAlignment="MiddleCenter"/>
  <Button rectAlignment="MiddleCenter"/>
  <InputField rectAlignment="MiddleCenter"/>
</Defaults>
<Panel id="controllerPanel" position="%s" rotation="%s" scale="%s" width="%d" height="%d" color="#00000000">
%s
%s
</Panel>]], PANEL.position, PANEL.rotation, PANEL.scale, PANEL_W, PANEL_H, playXml(), homebrewXml())
end
local function panelAssets()
local out = {}
for _, a in ipairs({ { "mundaneEdge", ART.EDGE }, { "mundaneFrame", ART.FRAME }, { "mundaneGear", ART.GEAR },
{ "mundaneGlow", ART.GLOW }, { "mundaneDie", DIE_ICON } }) do
if a[2] ~= "" then out[#out + 1] = { name = a[1], url = a[2] } end
end
return out
end
function onVp(player, value, id)
if TEAM.refuse(player) then return end
local n = tonumber(tostring(id or ""):match("^vpBtn_(%d)$"))
if not (n and vp[n]) or not BOTTLE.named(n) then return end
local was = vp[n]
vp[n] = math.max(0, vp[n] + (tostring(value) == "-2" and -1 or 1))
setLabel("vpText_" .. n, tostring(vp[n]))
if vp[n] ~= was then SETUP.busVp(n, was, player and player.color or nil) end
end
function onVpName(player, value, id)
local n = tonumber(tostring(id or ""):match("^vpName_(%d)$"))
if not (n and vpNames[n]) then return end
if TEAM.refuse(player) then BOTTLE.drawSide(n) return end
local name = trim(tostring(value or ""))
local shown = BOTTLE.nameView(n)
if name ~= BOTTLE.HINT and name:lower() ~= shown:lower() and name:lower() ~= trim(tostring(vpNames[n])):lower() then
vpNames[n] = name
TEAM.gangs[n] = {}
BOTTLE.forget(n)
TEAM.apply(true)
SETUP.busGang(n, player and player.color or nil)
end
BOTTLE.drawSide(n)
SETUP.drawAll()
end
function BOTTLE.key(name) return trim(tostring(name or "")):lower() end
function BOTTLE.gangName(obj)
local tag = gangOf(obj)
if not tag then return nil end
for _, pre in ipairs({ GANG_TAG, OLD_TAGS[1], OLD_TAGS[2] }) do
if tag:sub(1, #pre) == pre then return tag:sub(#pre + 1) end
end
return tag
end
function BOTTLE.fighters(name)
local key, out = BOTTLE.key(name), {}
if key == "" then return out end
for _, obj in ipairs(getAllObjects()) do
if IMPORT_TAG ~= "" and obj.hasTag(IMPORT_TAG) and BOTTLE.key(BOTTLE.gangName(obj)) == key then
local ok, info = callIfHas(obj, "engageInfo")
info = ok and type(info) == "table" and info or {}
local ld, gone = tonumber(info.ld), info.out
if not ld then
local okF, f = callIfHas(obj, "getFighter")
if okF and type(f) == "table" then
ld = tonumber(tostring((f.stats or {}).Ld or ""):match("%d+"))
gone = gone or f.outOfAction
end
end
if not gone and (ld or info.name) then
out[#out + 1] = { name = info.name or obj.getName(), ld = ld, loner = info.loner == true,
will = tonumber(info.ironWill) or 0,
reroll = info.bottleReroll and tostring(info.bottleReroll) or nil }
end
end
end
return out
end
function BOTTLE.best(list)
local all, will = true, 0
for _, f in ipairs(list) do
if not f.loner then all = false end
will = will + (f.will or 0)
end
local best, who = nil, nil
for _, f in ipairs(list) do
if f.ld and (all or not f.loner) and (not best or f.ld > best) then best, who = f.ld, f.name end
end
return best, who, will
end
function BOTTLE.target(name)
local best, who, will = BOTTLE.best(BOTTLE.fighters(name))
if not best then return nil, 0, nil end
local target = math.min(12, best + will)
will = target - best
who = who and (who .. "'s Ld") or "Ld"
if will > 0 then who = string.format("%s %d +%d Iron Will", who, best, will) end
local hard = BOTTLE.hard and tonumber(BOTTLE.hard.bottle)
if hard then
if will == 0 then who = string.format("%s %d", who, best) end
target = math.max(2, target + hard)
who = string.format("%s %+d %s (%s)", who, hard, tostring(BOTTLE.hard.item or "Iron Hard"),
tostring(BOTTLE.hard.name or "?"))
end
return target, will, who
end
BOTTLE.hard = nil
function BOTTLE.slots(n)
local team = TEAM.of(n)
if team then
local L = TEAM.gangs[n]
return { { gang = L[1].gang, sfx = n .. "_1" }, { gang = L[2].gang, sfx = n .. "_2" } }, team
end
return { { gang = vpNames[n], sfx = tostring(n) } }
end
function BOTTLE.slotOf(id)
local n, h = tostring(id or ""):match("_(%d)_(%d)$")
if not n then n = tostring(id or ""):match("_(%d)$") end
n = tonumber(n)
if not n or not vpNames[n] then return nil end
if h then
local list = BOTTLE.slots(n)
return n, #list == 2 and list[tonumber(h)] or nil
end
return n, { gang = vpNames[n], sfx = tostring(n) }
end
function BOTTLE.forget(n)
for _, k in ipairs({ tostring(n), n .. "_1", n .. "_2" }) do BOTTLE.hand[k] = nil end
end
function BOTTLE.valueOf(s)
if BOTTLE.hand[s.sfx] then return BOTTLE.hand[s.sfx], 0 end
local target, will = BOTTLE.target(s.gang)
return target, will
end
function BOTTLE.value(n) return BOTTLE.valueOf({ gang = vpNames[n], sfx = tostring(n) }) end
function BOTTLE.ink(sfx, will)
if BOTTLE.hand[tostring(sfx)] then return BOTTLE.HAND end
if BOTTLE.hard then return BOTTLE.HARD end
return (will or 0) > 0 and BOTTLE.UP or LOOK.TEXT
end
function BOTTLE.litOf(gang)
local key = BOTTLE.key(gang)
return key ~= "" and BOTTLE.due[key] == "due"
end
function BOTTLE.lit(n) return BOTTLE.litOf(vpNames[n]) end
function BOTTLE.named(n)
local key = BOTTLE.key(vpNames[n])
return key ~= "" and key ~= ("player " .. n)
end
function BOTTLE.drawSlot(s)
self.UI.setAttribute("bottle_" .. s.sfx, "active", tostring(BOTTLE.litOf(s.gang)))
local v, will = BOTTLE.valueOf(s)
setLabel("bottleValTxt_" .. s.sfx, v and tostring(v) or "-")
self.UI.setAttribute("bottleValTxt_" .. s.sfx, "color", BOTTLE.ink(s.sfx, will))
end
function BOTTLE.draw(n)
for _, s in ipairs(BOTTLE.slots(n)) do BOTTLE.drawSlot(s) end
end
function BOTTLE.drawSide(n)
local text, size = BOTTLE.nameView(n)
self.UI.setAttribute("vpName_" .. n, "text", text)
local S = LAYOUT.SIDE
for a, v in SHAPE.sized(size, S.NAME_W, S.NAME_H):gmatch('(%w+)="([^"]*)"') do
self.UI.setAttribute("vpName_" .. n, a, v)
end
self.UI.setAttribute("vpShow_" .. n, "active", tostring(BOTTLE.named(n)))
self.UI.setAttribute("vpHint_" .. n, "active", tostring(not BOTTLE.named(n)))
local slots, team = BOTTLE.slots(n)
self.UI.setAttribute("bottleOne_" .. n, "active", tostring(team == nil))
self.UI.setAttribute("bottleTwo_" .. n, "active", tostring(team ~= nil))
if team then
for _, sl in ipairs(slots) do
local name = trim(tostring(sl.gang or "")):upper()
local _, size = SHAPE.fitLine(name, S.SPLIT.GANG_W, S.SPLIT.GANG_FONT)
SHAPE.size("bottleGang_" .. sl.sfx, size)
setLabel("bottleGang_" .. sl.sfx, name)
end
end
BOTTLE.draw(n)
end
function BOTTLE.newTurn()
BOTTLE.due, BOTTLE.hand, BOTTLE.hard = {}, {}, nil
for n = 1, 2 do BOTTLE.draw(n) end
end
function BOTTLE.spot(n)
local k = (tonumber(tostring(PANEL.scale):match("[%d.]+")) or 1) / 100
local b = LAYOUT.SIDES[n] or LAYOUT.SIDES[1]
local x, _, z = STAND.point((b[1] + b[3]) / 2 - PANEL_W / 2, -PANEL_H / 2)
local d = BOTTLE.ZONE * k
return x, z + d / 2, (b[3] - b[1]) * k, d
end
function BOTTLE.modelsOn(n)
local out = {}
if not (Physics and Physics.cast and self.positionToWorld) then return out end
local x, z, w, d = BOTTLE.spot(n)
local p = self.positionToWorld({ x, 0, z })
local okS, sc = pcall(function() return self.getScale() end)
sc = okS and type(sc) == "table" and sc or {}
local okR, rot = pcall(function() return self.getRotation() end)
local hits = Physics.cast({ origin = { p.x, p.y + 1.5, p.z }, direction = { 0, 1, 0 }, type = 3,
size = { w * (sc.x or 1), 3, d * (sc.z or 1) }, orientation = okR and rot or nil, max_distance = 0 }) or {}
for _, hit in ipairs(hits) do
local o = hit.hit_object
if o and o ~= self and BOTTLE.gangName(o) then out[#out + 1] = o end
end
return out
end
function BOTTLE.tick()
if HOMEBREW.page then return end
for n = 1, 2 do
local now, fresh = {}, {}
for _, o in ipairs(BOTTLE.modelsOn(n)) do
now[o] = true
if not (BOTTLE.seen[n] or {})[o] then fresh[#fresh + 1] = o end
end
BOTTLE.seen[n] = now
local function drop(o)
local ok, guid = pcall(function() return o.getGUID() end)
return ok and TEAM.dropper[guid] or nil
end
table.sort(fresh, function(a, b) return ((drop(a) or {}).at or 0) < ((drop(b) or {}).at or 0) end)
for _, o in ipairs(fresh) do
local g = BOTTLE.gangName(o)
local color = (drop(o) or {}).color
local before, otherTeam = TEAM.of(n), TEAM.of(3 - n)
local wasName = { trim(tostring(vpNames[1] or "")), trim(tostring(vpNames[2] or "")) }
local moved, joined, bumped = TEAM.placed(n, g, color)
BOTTLE.forget(n)
local team = TEAM.of(n)
TEAM.shown[n] = team
BOTTLE.drawSide(n)
TEAM.shown[3 - n] = TEAM.of(3 - n)
BOTTLE.drawSide(3 - n)
SETUP.drawAll()
pcall(function() o.highlightOn({ 0.9, 0.8, 0.4 }, 1) end)
if moved and otherTeam then TEAM.say(moved, "leaving", otherTeam) end
if bumped and before then TEAM.say(bumped, "leaving", before) end
if team then
if joined then TEAM.say(joined, "joining", team) end
else
printToAll(string.format("%s%s play on the %s.", CHAT_PREFIX, g, n == 1 and "left" or "right"),
{ 0.9, 0.8, 0.4 })
end
TEAM.apply(true)
for m = 1, 2 do
if trim(tostring(vpNames[m] or "")) ~= wasName[m] then SETUP.busGang(m, color) end
end
end
end
end
BOTTLE.POLL, BOTTLE.soonToken = 2, 0
function BOTTLE.soon()
BOTTLE.soonToken = BOTTLE.soonToken + 1
local token = BOTTLE.soonToken
Wait.time(function() if token == BOTTLE.soonToken then BOTTLE.tick() end end, 0.5)
end
function onObjectDrop(color, obj)
local ok, guid = pcall(function() return obj.getGUID() end)
if ok and guid then
TEAM.drops = TEAM.drops + 1
TEAM.dropper[guid] = { color = color, at = TEAM.drops }
end
BOTTLE.soon()
end
function onObjectPickUp() BOTTLE.soon() end
function onObjectDestroy() BOTTLE.soon() end
function TEAM.who(color)
if type(color) ~= "string" or color == "" or color == "Grey" then return nil end
local ok, p = pcall(function() return Player[color] end)
if not (ok and p) then return nil end
local okS, steam = pcall(function() return p.steam_id end)
return { steam = okS and steam or nil, color = color }
end
function TEAM.same(a, b)
if a.steam and b.steam then return a.steam == b.steam end
return a.color ~= nil and a.color == b.color
end
function TEAM.here(e)
if not (e.steam or e.color) then return false end
local ok, players = pcall(function() return Player.getPlayers() end)
for _, p in ipairs(ok and type(players) == "table" and players or {}) do
local okP, steam, color = pcall(function() return p.steam_id, p.color end)
if okP and (e.steam and steam and tostring(steam) == tostring(e.steam) or not e.steam and color == e.color) then
return true
end
end
return false
end
function TEAM.of(n)
local L = TEAM.gangs[n] or {}
local a, b = L[1], L[2]
if not (a and b and (a.steam or a.color) and (b.steam or b.color)) or TEAM.same(a, b) then return nil end
return TEAM.NAMES[n]
end
function TEAM.leave(m, who, key)
local L, out, went = TEAM.gangs[m] or {}, {}, nil
for _, e in ipairs(L) do
if (who and (who.steam or who.color) and TEAM.same(e, who)) or BOTTLE.key(e.gang) == key then went = went or e
else out[#out + 1] = e end
end
if not went then return nil end
TEAM.gangs[m] = out
vpNames[m] = out[1] and out[1].gang or ("Player " .. m)
BOTTLE.forget(m)
return went
end
function TEAM.placed(n, gang, color)
local key = BOTTLE.key(gang)
local who = nil
for m = 1, 2 do
for _, e in ipairs(TEAM.gangs[m] or {}) do
if BOTTLE.key(e.gang) == key and (e.steam or e.color) then who = { steam = e.steam, color = e.color } end
end
end
who = who or TEAM.who(color)
local new = { gang = gang, steam = who and who.steam, color = who and who.color }
local L = TEAM.gangs[n] or {}
if #L == 0 and BOTTLE.named(n) then L = { { gang = vpNames[n] } } end
TEAM.gangs[n] = L
for _, e in ipairs(L) do
if BOTTLE.key(e.gang) == key then
if who and not (e.steam or e.color) then e.steam, e.color = new.steam, new.color end
return nil
end
end
if who then
for i, e in ipairs(L) do
if TEAM.same(e, new) then
L[i] = new
if i == 1 then vpNames[n] = gang end
return TEAM.leave(3 - n, nil, key)
end
end
end
local moved = TEAM.leave(3 - n, nil, key)
local mate = who and L[1] and TEAM.here(L[1]) and L[1]
if mate then
local bumped = L[2]
TEAM.gangs[n] = { mate, new }
vpNames[n] = mate.gang
return moved, new, bumped
end
TEAM.gangs[n] = { new }
vpNames[n] = gang
return moved
end
function TEAM.colorOf(e)
if not e then return nil end
if e.steam then
local ok, players = pcall(function() return Player.getPlayers() end)
for _, p in ipairs(ok and type(players) == "table" and players or {}) do
local okP, steam, color = pcall(function() return p.steam_id, p.color end)
if okP and steam and tostring(steam) == tostring(e.steam) and type(color) == "string" and color ~= "Grey" then
return color
end
end
end
return e.color
end
function TEAM.say(e, verb, team)
local color = TEAM.colorOf(e)
local who = color and ("Player " .. color) or trim(tostring(e and e.gang or "?"))
local rgb = { 0.9, 0.8, 0.4 }
if color and stringColorToRGB then
local ok, c = pcall(stringColorToRGB, color)
if ok and type(c) == "table" then rgb = { c.r or c[1], c.g or c[2], c.b or c[3] } end
end
printToAll(string.format("%s%s %s Team %s.", CHAT_PREFIX, who, verb, team), rgb)
end
function TEAM.tag()
local want, touch = {}, {}
for n = 1, 2 do
local team = TEAM.of(n)
for _, e in ipairs(team and TEAM.gangs[n] or {}) do want[BOTTLE.key(e.gang)] = team end
end
for k in pairs(want) do touch[k] = true end
for k in pairs(TEAM.tagged) do touch[k] = true end
if next(touch) == nil then return end
local ok, objs = pcall(function() return getObjectsWithTag(IMPORT_TAG) end)
for _, obj in ipairs(ok and type(objs) == "table" and objs or {}) do
local key = BOTTLE.key(BOTTLE.gangName(obj))
if touch[key] then
local tag = want[key] and (TEAM_TAG .. want[key]) or nil
local okT, tags = pcall(function() return obj.getTags() end)
for _, t in ipairs(okT and type(tags) == "table" and tags or {}) do
if type(t) == "string" and t:sub(1, #TEAM_TAG) == TEAM_TAG and t ~= tag then
pcall(function() obj.removeTag(t) end)
end
end
if tag then pcall(function() if not obj.hasTag(tag) then obj.addTag(tag) end end) end
end
end
TEAM.tagged = want
end
function TEAM.apply(quiet)
for n = 1, 2 do
local team, was = TEAM.of(n), TEAM.shown[n]
if team ~= was then
TEAM.shown[n] = team
BOTTLE.drawSide(n)
SETUP.drawAll()
local side = n == 1 and "left" or "right"
if quiet then
elseif team then
printToAll(string.format("%s%s and %s play on the %s as Team %s.", CHAT_PREFIX, TEAM.gangs[n][1].gang,
TEAM.gangs[n][2].gang, side, team), { 0.9, 0.8, 0.4 })
else
printToAll(string.format("%sTeam %s no longer plays on the %s: %s play it alone.", CHAT_PREFIX, was, side,
trim(tostring(vpNames[n]))), { 0.9, 0.8, 0.4 })
end
end
end
TEAM.tag()
TEAM.tellCards()
end
function onTeamEnter(player, value, id)
local n, h = tostring(id or ""):match("_(%d)_(%d)$")
if not (n and TEAM.of(tonumber(n))) or TEAM.watcher(player) then return end
local sfx = n .. "_" .. h
TEAM.hover.token = TEAM.hover.token + 1
if TEAM.hover.shown == sfx then return end
TEAM.hideX()
TEAM.hover.shown = sfx
self.UI.setAttribute("teamXg_" .. sfx, "active", "true")
end
function onTeamExit(player, value, id)
TEAM.hover.token = TEAM.hover.token + 1
local token = TEAM.hover.token
Wait.time(function() if token == TEAM.hover.token then TEAM.hideX() end end, TEAM.LINGER)
end
function TEAM.hideX()
if not TEAM.hover.shown then return end
self.UI.setAttribute("teamXg_" .. TEAM.hover.shown, "active", "false")
TEAM.hover.shown = nil
end
function onTeamRemove(player, value, id)
if TEAM.refuse(player) then return end
if tostring(value) == "-2" or tostring(value) == "-3" then return end
local n, h = tostring(id or ""):match("_(%d)_(%d)$")
n, h = tonumber(n), tonumber(h)
if not (n and h and TEAM.of(n)) then return end
local team, L = TEAM.of(n), TEAM.gangs[n]
local gone = table.remove(L, h)
vpNames[n] = L[1].gang
BOTTLE.forget(n)
TEAM.hideX()
TEAM.say(gone, "leaving", team)
TEAM.apply(true)
end
function TEAM.playing()
if HOMEBREW.on.all_play then return nil end
local steams, colors, sides, people = {}, {}, 0, 0
for n = 1, 2 do
local known = false
for _, e in ipairs(TEAM.gangs[n] or {}) do
local k = e.steam and ("s" .. tostring(e.steam)) or e.color and ("c" .. e.color)
if k then
if not (steams[k] or colors[k]) then people = people + 1 end
if e.steam then steams[k] = true else colors[k] = true end
known = true
end
end
if known then sides = sides + 1 end
end
if sides < 2 or people < 2 then return nil end
local set = {}
for k in pairs(colors) do set[k:sub(2)] = true end
local ok, players = pcall(function() return Player.getPlayers() end)
for _, p in ipairs(ok and type(players) == "table" and players or {}) do
local okP, steam, color = pcall(function() return p.steam_id, p.color end)
if okP and type(color) == "string" and color ~= "Grey" and steam and steams["s" .. tostring(steam)] then
set[color] = true
end
end
local list = {}
for c in pairs(set) do list[#list + 1] = c end
table.sort(list)
return list
end
function TEAM.playingMsg()
local list = TEAM.playing()
return list and { colors = list } or { all = true }
end
function getPlaying() return TEAM.playingMsg() end
-- Which gangs play on which side, and who plays them: for a host that shows a
-- player their own fighters apart from the other side's (S8). JSON-encoded here,
-- since another script cannot encode a table this one owns. Gang names are the
-- BOTTLE.key form (trimmed, lower case) of the card's "Mundane Gang_" tag.
function getSides()
local sides = {}
for n = 1, 2 do
local gangs, colors, seen = {}, {}, {}
for _, e in ipairs(TEAM.gangs[n] or {}) do
if e.gang then gangs[#gangs + 1] = BOTTLE.key(e.gang) end
local c = TEAM.colorOf(e)
if c and not seen[c] then seen[c], colors[#colors + 1] = true, c end
end
sides[n] = { gangs = gangs, colors = colors }
end
return JSON.encode({ sides = sides })
end
function TEAM.seated()
local ok, players = pcall(function() return Player.getPlayers() end)
for _, p in ipairs(ok and type(players) == "table" and players or {}) do
local okP, color, seated = pcall(function() return p.color, p.seated end)
if okP and seated and type(color) == "string" and color ~= "Grey" then return true end
end
return false
end
function TEAM.watcher(player)
if player == nil then return false end
local ok, color = pcall(function() return player.color end)
if not ok or type(color) ~= "string" or color == "" then return false end
if color == "Grey" then return TEAM.seated() end
local list = TEAM.playing()
if not list then return false end
for _, c in ipairs(list) do if c == color then return false end end
return true
end
TEAM.hinted, TEAM.HINT_EVERY = {}, 5
function TEAM.refuse(player)
if not TEAM.watcher(player) then return false end
local color = player.color
local now = os.clock()
if now - (TEAM.hinted[color] or -1e9) >= TEAM.HINT_EVERY then
TEAM.hinted[color] = now
local msg = color == "Grey" and "Spectators only watch. To play, sit at a colour and put one of your gang's " ..
"models in front of your side panel of the Mundane Controller."
or "You are watching this game. To play, put one of your gang's models in front of your side panel " ..
"of the Mundane Controller."
pcall(function() broadcastToColor(CHAT_PREFIX .. msg, color, { 0.9, 0.8, 0.4 }) end)
end
return true
end
function TEAM.tellCards(force)
local msg = TEAM.playingMsg()
local sig = msg.all and "all" or table.concat(msg.colors, ",")
if sig == TEAM.told and not force then return nil end
TEAM.told = sig
local told = 0
local ok, objs = pcall(function() return getObjectsWithTag(IMPORT_TAG) end)
for _, obj in ipairs(ok and type(objs) == "table" and objs or {}) do
if callIfHas(obj, "setPlaying", msg) then told = told + 1 end
end
return told
end
local function seatsMoved() Wait.time(function() TEAM.tellCards() end, 0.5) end
function onPlayerChangeColor() seatsMoved() end
function onPlayerConnect() seatsMoved() end
function onPlayerDisconnect() seatsMoved() end
function BOTTLE.throw(n, color, done)
DICE.request({ kinds = { "d6", "d6" }, color = color, done = done })
end
DICE.lanes = {}
DICE.ORDER = { d6 = 1, firepower = 2, injury = 3 }
function DICE.lane(key)
key = LAYOUT.SIDES[key] and key or "main"
local l = DICE.lanes[key]
if not l then
l = { key = key, queue = {}, shown = {}, joinToken = 0 }
DICE.lanes[key] = l
end
return l
end
function DICE.request(req)
local l = DICE.lane(req.lane)
if l.busy or #l.queue > 0 then l.queue[#l.queue + 1] = req else DICE.start(req) end
end
function DICE.line(lane)
if not self.positionToWorld then return nil end
local k = (tonumber(tostring(PANEL.scale):match("[%d.]+")) or 1) / 100
local b = LAYOUT.SIDES[lane]
local x, _, z = STAND.point(b and (b[1] + b[3]) / 2 - PANEL_W / 2 or 0, -PANEL_H / 2)
z = z + DICE.BELOW * k
local ox = STAND.point(0, 0)
local rx = STAND.point(100, 0)
local ok, a, b = pcall(function()
return self.positionToWorld({ x, 0, z }), self.positionToWorld({ x + rx - ox, 0, z })
end)
if not (ok and a and b) then return nil end
local ax, ay, az = a.x or a[1], a.y or a[2], a.z or a[3]
local dx, dz = (b.x or b[1]) - ax, (b.z or b[3]) - az
local len = math.sqrt(dx * dx + dz * dz)
if len < 1e-6 then dx, dz, len = 1, 0, 1 end
return { x = ax, y = ay, z = az }, { x = dx / len, z = dz / len }
end
function DICE.start(req)
local l = DICE.lane(req.lane)
DICE.clear(l)
l.busy, req.dice = req, {}
req.mid, req.dir = DICE.line(req.lane)
local real = req.mid ~= nil and spawnObject ~= nil and Wait ~= nil and Wait.condition ~= nil
for _, kind in ipairs(req.kinds) do
if real then DICE.spawn(req, kind) else req.dice[#req.dice + 1] = { kind = kind } end
end
if not real then return DICE.finish(req) end
Wait.condition(function() DICE.finish(req) end, function() return req.finished or DICE.settled(req) end,
DICE.WAIT, function() DICE.finish(req) end)
end
function DICE.spawn(req, kind)
local i = #req.dice + 1
local k = i - 1
local off = (k % 2 == 1 and 1 or -1) * math.ceil(k / 2) * DICE.STEP + (math.random() - 0.5) * 0.3
if req.apart then off = (k - (#req.kinds - 1) / 2) * req.apart end
local m, d, url, s = req.mid, req.dir, DICE.URL[kind] or "", DICE.SCALE
local entry = { kind = kind, from = { x = m.x + d.x * off, y = m.y + DICE.DROP, z = m.z + d.z * off } }
req.dice[i] = entry
local ok, o = pcall(spawnObject, {
type = url ~= "" and "Custom_Dice" or DICE.PLAIN,
position = { entry.from.x, entry.from.y, entry.from.z },
rotation = { math.random(0, 359), math.random(0, 359), math.random(0, 359) },
scale = { s, s, s },
callback_function = function(obj)
pcall(function()
obj.setName(DICE.NAMES[kind] or "D6")
obj.addTag(DICE.TAG)
obj.addTag("gang-roster-roll")
if url == "" and req.color and stringColorToRGB then
local c = stringColorToRGB(req.color)
obj.setColorTint({ 0.45 + 0.55 * c.r, 0.45 + 0.55 * c.g, 0.45 + 0.55 * c.b })
end
local function turn() return (math.random() * 0.5 + 0.5) * DICE.SPIN * (math.random() < 0.5 and -1 or 1) end
local av = { turn(), turn(), turn() }
local a, v = math.random() * 2 * math.pi, (math.random() * 0.5 + 0.5) * DICE.PUSH
local function go()
pcall(function()
if obj.isDestroyed and obj.isDestroyed() then return end
obj.setAngularVelocity(av)
if v > 0 then
local ok, now = pcall(function() return obj.getVelocity() end)
local fall = ok and type(now) == "table" and tonumber(now.y or now[2]) or 0
obj.setVelocity({ v * math.cos(a), fall, v * math.sin(a) })
end
end)
end
entry.kick = go
go()
if Wait and Wait.frames then Wait.frames(go, 2) end
end)
end,
})
if ok and o and url ~= "" then pcall(function() o.setCustomObject({ image = url, type = 1 }) end) end
entry.obj = ok and o or nil
end
function DICE.settled(req)
local all = true
for _, d in ipairs(req.dice) do
if d.obj then
local ok, down = pcall(function()
if d.obj.isDestroyed() then return true end
if d.obj.spawning or not d.kick then return false end
if not d.fell then
local p = d.obj.getPosition()
local x, y, z = tonumber(p.x or p[1]), tonumber(p.y or p[2]), tonumber(p.z or p[3])
local f = d.from
if (x - f.x) ^ 2 + (y - f.y) ^ 2 + (z - f.z) ^ 2 < DICE.FALL ^ 2 then
d.waited = (d.waited or 0) + 1
if d.waited % DICE.KICK == 0 then d.kick() end
return false
end
d.fell = true
d.kick()
return false
end
return d.obj.resting == true
end)
if not (ok and down) then all = false end
end
end
return all
end
function DICE.finish(req)
if req.finished then return end
req.finished = true
local list = {}
for i, d in ipairs(req.dice) do
local face = nil
if d.obj then
local ok, v = pcall(function() return d.obj.getValue() end)
face = ok and tonumber(v) or nil
end
d.face, d.digital, d.at = face or math.random(1, 6), face == nil, i
list[i] = d
end
local thrown = {}
for i, d in ipairs(list) do thrown[i] = d end
if DICE.SORT ~= "thrown" and not req.inOrder then
table.sort(list, function(a, b)
local ka, kb = DICE.ORDER[a.kind] or 9, DICE.ORDER[b.kind] or 9
if ka ~= kb then return ka < kb end
if a.face ~= b.face then
if DICE.SORT == "down" then return a.face > b.face end
return a.face < b.face
end
return a.at < b.at
end)
end
DICE.lineUp(req, list)
local l = DICE.lane(req.lane)
l.shown, l.busy = list, nil
DICE.deliver(req, thrown)
DICE.next(l)
end
function DICE.lineUp(req, list)
if not req.mid then return end
local low = nil
for _, d in ipairs(list) do
local ok, p = pcall(function() return d.obj.getPosition() end)
local y = ok and p and tonumber(p.y or p[2])
if y then low = math.min(low or y, y) end
end
local okR, r = pcall(function() return self.getRotation() end)
local yaw = (okR and r and tonumber(r.y or r[2])) or 0
local n, m, dir = #list, req.mid, req.dir
for i, d in ipairs(list) do
if d.obj then
local off = (i - (n + 1) / 2) * (req.apart or DICE.STEP)
pcall(function()
d.obj.setPositionSmooth({ m.x + dir.x * off, low or m.y + 1, m.z + dir.z * off }, false, true)
local rot = DICE.faceUp(d.obj, d.face, yaw + (DICE.TURN[d.kind] or 0))
if rot then d.obj.setRotationSmooth(rot, false, true) end
end)
end
end
Wait.time(function()
for _, d in ipairs(list) do
if d.obj then pcall(function() if not d.obj.isDestroyed() then d.obj.setLock(true) end end) end
end
end, 1.5)
end
function DICE.faceUp(o, face, yaw)
local ok, rv = pcall(function() return o.getRotationValues() end)
for _, r in ipairs(ok and type(rv) == "table" and rv or {}) do
local rot = r.rotation
if rot and tostring(r.value) == tostring(face) then
return { rot.x or rot[1] or 0, ((rot.y or rot[2] or 0) + yaw) % 360, rot.z or rot[3] or 0 }
end
end
end
function DICE.deliver(req, list)
local faces, digital = {}, false
for i, d in ipairs(list) do faces[i], digital = d.face, digital or d.digital end
if req.done then req.done(faces, digital, list) end
if req.from then
local ok, o = pcall(getObjectFromGUID, req.from)
if ok and o then
callIfHas(o, "onDiceThrown", { token = req.token, faces = faces, digital = digital })
end
end
if req.own then
DICE.say(req, list, digital)
DICE.bus(req, list, digital)
end
end
DICE.armed = false
DICE.held = nil
DICE.KINDS = { d6 = { "D6", "D6" }, firepower = { "Firepower", "FIREPOWER" }, injury = { "Injury", "INJURY" } }
function DICE.busSend(event, t)
event.seq = __nqs_mundane_bus.nextSeq()
event.t = t
__nqs_mundane_bus.publish(JSON.encode(event))
end
function DICE.busPlain(p)
local gang = LAYOUT.SIDES[p.lane] and SETUP.side(p.lane) or nil
DICE.busSend({ kind = "roll", label = "D6", gang = gang, side = p.lane,
dice = __nqs_mundane_bus.diceArray({ p.face }, "D6"), digital = p.digital or nil, player = p.color }, p.t)
end
function DICE.pairEnd(rearm)
local p = DICE.held
DICE.held = nil
DICE.armed = rearm and true or false
if p then DICE.busPlain(p) end
end
function DICE.bus(req, list, digital)
local t = Time.time
if #list == 1 and list[1].kind == "d6" and LAYOUT.SIDES[req.lane] then
local me = { lane = req.lane, face = list[1].face, color = req.color, t = t, digital = digital }
local other = DICE.held
if not DICE.armed then
DICE.busPlain(me)
return
end
if not other then DICE.held = me; return end
if other.lane == me.lane then
DICE.pairEnd(false)
DICE.busPlain(me)
return
end
DICE.held = nil
local a, b = (me.lane == 1) and me or other, (me.lane == 1) and other or me
local win = a.face ~= b.face and (a.face > b.face and 1 or 2) or nil
DICE.armed = (win == nil)
DICE.busSend({ kind = "roll", label = "Priority",
dice = __nqs_mundane_bus.diceArray({ a.face, b.face }, "D6"),
sides = { SETUP.side(1), SETUP.side(2) },
priority = win and { side = win, gang = SETUP.side(win) } or nil,
outcome = win and { winner = win } or { tie = true },
digital = (a.digital or b.digital) and true or nil,
player = req.color }, t)
return
end
DICE.pairEnd(false)
for _, kind in ipairs({ "d6", "firepower", "injury" }) do
local faces, best = {}, nil
for _, d in ipairs(list) do if d.kind == kind then faces[#faces + 1] = d.face end end
if #faces > 0 then
local outcome
if kind == "firepower" then
local hits, ammo = 0, false
for _, f in ipairs(faces) do
local c = DICE.CHART.firepower[f] or DICE.CHART.firepower[1]
hits, ammo = hits + c.hits, ammo or c.ammo == true
end
outcome = { hits = hits, ammo_checks = ammo or nil }
elseif kind == "injury" then
local results = {}
for i, f in ipairs(faces) do results[i] = DICE.CHART.injury[f] or "serious" end
outcome = { results = results }
end
DICE.busSend({ kind = "roll", label = DICE.KINDS[kind][1],
gang = LAYOUT.SIDES[req.lane] and SETUP.side(req.lane) or nil, side = req.lane,
dice = __nqs_mundane_bus.diceArray(faces, DICE.KINDS[kind][2]), outcome = outcome,
digital = digital or nil, player = req.color }, t)
end
end
end
function DICE.announce(msg, rgb)
if broadcastToAll then broadcastToAll(msg, rgb) else printToAll(msg, rgb) end
end
RULES.follow(function()
DICE.INJURY, DICE.LABEL, DICE.RANK = {}, {}, {}
for k, r in pairs(RULES.injury) do
DICE.INJURY[k], DICE.LABEL[k], DICE.RANK[k] = r.short or r.label, r.label or r.short, r.rank or 0
end
end)
function DICE.say(req, list, digital)
local d6, fp, inj, total, hits, ammo, best = {}, {}, {}, 0, 0, false, nil
for _, d in ipairs(list) do
if d.kind == "firepower" then
local f = DICE.CHART.firepower[d.face] or DICE.CHART.firepower[1]
fp[#fp + 1] = string.format("%d hit%s%s", f.hits, f.hits == 1 and "" or "s", f.ammo and " + Ammo" or "")
hits, ammo = hits + f.hits, ammo or f.ammo == true
elseif d.kind == "injury" then
local k = DICE.CHART.injury[d.face] or "serious"
inj[#inj + 1] = DICE.INJURY[k]
if not best or (DICE.RANK[k] or 0) > (DICE.RANK[best] or 0) then best = k end
else
d6[#d6 + 1], total = tostring(d.face), total + d.face
end
end
local parts = {}
if #d6 == 1 then parts[#parts + 1] = "a D6: " .. d6[1]
elseif #d6 > 1 then parts[#parts + 1] = string.format("%dD6: %s = %d", #d6, table.concat(d6, " + "), total) end
if #fp == 1 then
parts[#parts + 1] = "the Firepower dice: " .. fp[1]:gsub(" %+ Ammo$", " + Ammo check")
elseif #fp > 1 then
parts[#parts + 1] = string.format("%d Firepower dice: %s = %d hits%s", #fp, table.concat(fp, ", "), hits,
ammo and " -- Ammo check" or "")
end
if #inj > 0 then
parts[#parts + 1] = "Injury dice: " .. (#inj > 1 and table.concat(inj, ", ") .. " = " or "") .. DICE.LABEL[best]
end
local rgb = { 0.9, 0.9, 0.9 }
if req.color and stringColorToRGB then
local ok, c = pcall(stringColorToRGB, req.color)
if ok and c then rgb = c end
end
local who = CHAT_PREFIX .. (req.color or "Someone")
if LAYOUT.SIDES[req.lane] then who = "[" .. SETUP.side(req.lane) .. "]" end
DICE.announce(string.format("%s rolls %s%s", who, table.concat(parts, "; "),
digital and " (rolled digitally)" or ""), rgb)
end
function DICE.clear(l)
for _, d in ipairs(l.shown) do
if d.obj then pcall(function() if not d.obj.isDestroyed() then d.obj.destruct() end end) end
end
l.shown = {}
local keep = {}
for _, o in pairs(DICE.lanes) do
for _, d in ipairs(o.shown) do if d.obj then keep[d.obj] = true end end
for _, d in ipairs(o.busy and o.busy.dice or {}) do if d.obj then keep[d.obj] = true end end
end
pcall(function()
for _, o in ipairs(getObjectsWithTag(DICE.TAG)) do if not keep[o] then o.destruct() end end
end)
end
function DICE.next(l)
if #l.queue == 0 then return end
local function go()
if l.busy or #l.queue == 0 then return end
DICE.start(table.remove(l.queue, 1))
end
if l.shown[1] and l.shown[1].obj then Wait.time(go, DICE.NEXT) else go() end
end
function DICE.click(kind, player, lane)
local color = player and player.color or nil
local l = DICE.lane(lane)
local req = l.open
if req and req.color ~= color then
l.open = nil
DICE.request(req)
req = nil
end
if req then
if #req.kinds < DICE.MAX then req.kinds[#req.kinds + 1] = kind end
else
req = { kinds = { kind }, color = color, own = true, lane = lane }
l.open = req
end
l.joinToken = l.joinToken + 1
local t = l.joinToken
Wait.time(function()
if l.joinToken == t and l.open == req then
l.open = nil
DICE.request(req)
end
end, DICE.JOIN)
end
function throwDice(t)
t = type(t) == "table" and t or {}
local kind = DICE.ORDER[t.kind] and t.kind or "d6"
local kinds = {}
if type(t.kinds) == "table" and #t.kinds > 0 then
for i = 1, math.min(DICE.MAX, #t.kinds) do kinds[i] = DICE.ORDER[t.kinds[i]] and t.kinds[i] or "d6" end
end
for i = #kinds + 1, math.max(1, math.min(DICE.MAX, math.floor(tonumber(t.n) or 1))) do kinds[i] = kind end
DICE.request({ kinds = kinds, color = t.color, label = t.label, from = t.from, token = t.token })
return true
end
function DICE.side(id) return tonumber(tostring(id or ""):match("_(%d+)$")) end
function onRollDiceBtn(player, value, id) if TEAM.refuse(player) then return end DICE.click("d6", player, DICE.side(id)) end
function onRollFirepowerBtn(player, value, id) if TEAM.refuse(player) then return end DICE.click("firepower", player, DICE.side(id)) end
function onRollInjuriesBtn(player, value, id) if TEAM.refuse(player) then return end DICE.click("injury", player, DICE.side(id)) end
function onFighterOut(t)
t = type(t) == "table" and t or {}
local hard = not t.back and type(t.ironHard) == "table" and tonumber(t.ironHard.bottle) or nil
local who = trim(tostring(t.gang or "")):lower() .. "/" .. tostring(t.name or "?")
local h = BOTTLE.hard
if hard and not (h and type(h.by) == "table" and h.by[who]) then
local name, item = tostring(t.name or "?"), tostring(t.ironHard.item or "Iron Hard")
if h then
h.bottle = (tonumber(h.bottle) or 0) + hard
h.name = tostring(h.name or "?") .. ", " .. name
h.by = type(h.by) == "table" and h.by or {}
else
h = { bottle = hard, item = item, name = name, by = {} }
BOTTLE.hard = h
end
h.by[who] = true
for n = 1, 2 do BOTTLE.draw(n) end
printToAll(string.format("%s%s is Out of Action -- %s: every Bottle Check this round is at %+d", CHAT_PREFIX,
name, item, h.bottle), { 0.95, 0.82, 0.29 })
end
local gang = trim(tostring(t.gang or ""))
local key = BOTTLE.key(gang)
if key == "" then return end
local due = not t.back and not BOTTLE.due[key]
if due then BOTTLE.due[key] = "due" end
local shown = false
for n = 1, 2 do
for _, sl in ipairs(BOTTLE.slots(n)) do
if BOTTLE.key(sl.gang) == key then shown = true; BOTTLE.drawSlot(sl) end
end
end
if not due then return end
__nqs_mundane_bus.emit({ kind = "state_change", field = "bottle_due", gang = gang, from = false, to = true,
cause = { action = "fighter_out", fighter = tostring(t.name or "") },
player = t.player and tostring(t.player) or nil })
printToAll(string.format("[%s] %s is Out of Action: %s must take a Bottle Check this round.%s", gang,
tostring(t.name or "A fighter"), gang,
shown and "" or " Put one of its models on the table in front of a side panel of the Mundane Controller."), { 1, 0.55, 0.2 })
end
function onBottleHead(player, value, id)
if TEAM.refuse(player) then return end
local n, sl = BOTTLE.slotOf(id)
if not n or tostring(value) == "-2" or tostring(value) == "-3" then return end
if not (sl and BOTTLE.named(n)) then
broadcastToAll(string.format("%sBottle Check: no gang on the %s yet -- put one of your gang's models on your " ..
"side panel of the Mundane Controller.", CHAT_PREFIX, n == 1 and "left" or "right"), { 1, 0.55, 0.2 })
return
end
local key = BOTTLE.key(sl.gang)
local on = BOTTLE.due[key] ~= "due"
BOTTLE.due[key] = on and "due" or nil
for m = 1, 2 do
for _, other in ipairs(BOTTLE.slots(m)) do
if BOTTLE.key(other.gang) == key then BOTTLE.drawSlot(other) end
end
end
printToAll(string.format("%sBottle Check for %s %s (set by hand)", CHAT_PREFIX, sl.gang,
on and "to take this round" or "no longer to take"), { 1, 0.55, 0.2 })
__nqs_mundane_bus.emit({ kind = "state_change", field = "bottle_due", gang = trim(tostring(vpNames[n])), side = n,
from = not on, to = on, why = "by hand", player = player and player.color or nil })
return on
end
function onBottleValue(player, value, id)
if TEAM.refuse(player) then return end
local n, sl = BOTTLE.slotOf(id)
if not sl then return end
local v = BOTTLE.valueOf(sl) or 7
BOTTLE.hand[sl.sfx] = math.max(2, math.min(12, v + (tostring(value) == "-2" and -1 or 1)))
BOTTLE.drawSlot(sl)
if BOTTLE.hand[sl.sfx] ~= v then
__nqs_mundane_bus.emit({ kind = "state_change", field = "leadership", gang = trim(tostring(sl.gang or SETUP.side(n))),
side = n, from = v, to = BOTTLE.hand[sl.sfx], why = "by hand", player = player and player.color or nil })
end
end
function onBottleRoll(player, value, id)
if TEAM.refuse(player) then return end
local n, sl = BOTTLE.slotOf(id)
if not n then return end
if not (sl and BOTTLE.named(n)) then
broadcastToAll(string.format("%sBottle Check: no gang on the %s yet -- put one of your gang's models on your " ..
"side panel of the Mundane Controller.", CHAT_PREFIX, n == 1 and "left" or "right"), { 1, 0.55, 0.2 })
return
end
local gang = sl.gang
local target, who = BOTTLE.hand[sl.sfx], "set by hand"
if not target then
local _ = nil
target, _, who = BOTTLE.target(gang)
end
local key = BOTTLE.key(gang)
if BOTTLE.due[key] == "due" then BOTTLE.due[key] = "done" end
BOTTLE.drawSlot(sl)
local color = player and player.color or nil
local iron = nil
for _, f in ipairs(target and BOTTLE.fighters(gang) or {}) do iron = iron or (f.reroll and f) end
local function read(faces, digital, again)
local total = faces[1] + faces[2]
local verdict = nil
local head = again and string.format("Bottle Check (2D6, re-rolled: %s)", again) or "Bottle Check (2D6)"
if not target then
verdict = "no Ld to test against (set one on the Ld diamond)"
elseif total <= target then
verdict = string.format("needs %d or less%s: PASS -- the gang holds its nerve",
target, who and (" (" .. who .. ")") or "")
elseif iron and not again then
DICE.announce(string.format("[%s] %s: %d + %d = %d, needs %d or less: FAIL -- re-rolled (%s's %s)%s",
gang, head, faces[1], faces[2], total, target, iron.name, iron.reroll,
digital and " (rolled digitally)" or ""), { 1, 0.55, 0.2 })
return BOTTLE.throw(n, color, function(f2, d2)
read(f2, d2, string.format("%s, %s", iron.reroll, tostring(total)))
end)
else
verdict = string.format("needs %d or less%s: FAIL%s -- %s of %s must leave the battlefield",
target, who and (" (" .. who .. ")") or "", total == 12 and " (a natural 12)" or "",
total == 12 and "2 models" or "1 model", gang)
end
DICE.announce(string.format("[%s] %s: %d + %d = %d, %s%s", gang, head, faces[1], faces[2], total,
verdict, digital and " (rolled digitally)" or ""),
(target and total <= target) and { 0.3, 1, 0.4 } or { 1, 0.35, 0.3 })
__nqs_mundane_bus.emit({
kind = "roll", action = "bottle check",
gang = gang,
dice = __nqs_mundane_bus.diceArray({ faces[1], faces[2] }, "D6"),
direction = target and "lte" or nil,
target = target,
outcome = {
passed = target and (total <= target) or nil,
total = total,
natural_12 = (total == 12) and true or nil,
models_leaving = (target and total > target) and (total == 12 and 2 or 1) or nil,
},
player = color,
})
end
BOTTLE.throw(n, color, function(faces, digital) read(faces, digital) end)
end
local function everyFighter(fn, arg)
local skip, updated = {}, 0
local ok, importers = pcall(function() return getObjectsWithTag(IMPORTER_TAG) end)
for _, imp in ipairs(ok and type(importers) == "table" and importers or {}) do
local okU, list = callIfHas(imp, "upgradeCards")
for _, guid in ipairs(okU and type(list) == "table" and list or {}) do
if not skip[guid] then skip[guid], updated = true, updated + 1 end
end
end
local done = 0
for _, obj in ipairs(getAllObjects()) do
if IMPORT_TAG ~= "" and obj.hasTag(IMPORT_TAG) and not skip[obj.getGUID()] then
if callIfHas(obj, fn, arg) then done = done + 1 end
end
end
return done, updated
end
local function updatedNote(n)
return n > 0 and string.format(" (%d older card(s) brought up to date first -- press again for them)", n) or ""
end
local function drawTurn()
self.UI.setAttribute("setupPanel", "active", tostring(turn < 1))
self.UI.setAttribute("turnView", "active", tostring(turn >= 1))
local number, size = roundView()
setLabel("turnText", number)
SHAPE.size("turnText", size)
local text, noteSize, on = SETUP.note()
self.UI.setAttribute("roundNote", "active", tostring(on))
SHAPE.size("roundNote", noteSize)
setLabel("roundNote", text)
end
function onAdvanceTurn(player, value, id)
if TEAM.refuse(player) then return end
if tostring(id) == "turnBack" and tostring(value) ~= "-2" then return end
if tostring(value) == "-2" then
local was = turn
if turn > 0 then BOTTLE.newTurn() end
turn = math.max(0, turn - 1)
drawTurn()
if was == 1 then DEPLOY.again() end
DICE.pairEnd(false)
if turn ~= was then SETUP.busRound(was, player and player.color or nil) end
return
end
turn = turn + 1
drawTurn()
BOTTLE.newTurn()
local n, up = everyFighter("setReady", true)
if turn == 1 then
everyFighter("resetReliable")
DEPLOY.remove()
end
printToAll(string.format("%sRound %d: %d fighter(s) readied%s.", CHAT_PREFIX, turn, n, updatedNote(up)),
{ 0.3, 1, 0.4 })
if turn == 1 then SETUP.busStart(player and player.color or nil) end
DICE.pairEnd(true)
__nqs_mundane_bus.emit({
kind = "state_change", action = "ready_all", field = "ready_all",
round = turn, n = n,
player = player and player.color or nil,
})
end
function onSetup(player, value, id)
if TEAM.refuse(player) then return end
local k = tonumber(tostring(id or ""):match("^setupBtn_(%d+)$"))
local row = k and SETUP.ROWS[k]
if row and row.deploy and tostring(value) == "-2" then
if not DEPLOY.remove() then DEPLOY.again() end
return
end
if row and row.map then
SETUP.nextMap(k)
return SETUP.busMap(player and player.color or nil)
end
if not row or tostring(value) ~= "-1" or SETUP.rolling[k] then return end
if row.rollOff then return SETUP.rollOff(k, player and player.color or nil) end
if not row.results then return end
SETUP.rolling[k] = true
SETUP.draw(k)
DICE.request({ kinds = { "d6" }, color = player and player.color or nil, done = function(faces, digital)
local was = SETUP.rolled[row.key]
SETUP.rolling[k] = nil
SETUP.rolled[row.key] = faces[1]
SETUP.draw(k)
DICE.announce(string.format("%s%s: %s%s", CHAT_PREFIX, row.say, row.results[faces[1]],
digital and " (rolled digitally)" or ""), SETUP.SAY)
if row.deploy then DEPLOY.spawn(faces[1], row.results[faces[1]]) end
if was ~= faces[1] then SETUP.busRow(k, player and player.color or nil) end
end })
end
function onSetupCycle(player, value, id)
if TEAM.refuse(player) then return end
local dir, k = tostring(id or ""):match("^setup(%a+)_(%d+)$")
k = tonumber(k)
local row = k and SETUP.ROWS[k]
if not (row and row.cycle and row.results) or SETUP.rolling[k] then return end
local n, face = #row.results, SETUP.rolled[row.key]
if dir == "Next" then face = face and face % n + 1 or 1
elseif dir == "Prev" then face = face and (face - 2) % n + 1 or n
else return end
SETUP.rolled[row.key] = face
SETUP.draw(k)
if row.deploy then DEPLOY.spawn(face, row.results[face]) end
end
function SETUP.nextMap(k)
local i = 1
for n, size in ipairs(DEPLOY.SIZES) do if size == SETUP.map then i = n end end
SETUP.map = DEPLOY.SIZES[i % #DEPLOY.SIZES + 1]
SETUP.draw(k)
if #DEPLOY.find() > 0 then DEPLOY.again() end
end
function onDeployTool(player, value, id)
if TEAM.refuse(player) then return end
id = tostring(id or "")
local by = 0
if id == "deployTurn" then DEPLOY.turn, by = (DEPLOY.turn + DEPLOY.TURN) % 360, DEPLOY.TURN
elseif id == "deployUp" then DEPLOY.tall = DEPLOY.tall + DEPLOY.STEP
elseif id == "deployDown" then DEPLOY.tall = math.max(DEPLOY.STEP, DEPLOY.tall - DEPLOY.STEP)
else return end
for _, o in ipairs(DEPLOY.find()) do
pcall(function()
if by ~= 0 then
local p, r = o.getPosition(), o.getRotation()
local x, z = DEPLOY.turned(p.x or p[1] or 0, p.z or p[3] or 0, by)
o.setPosition({ x, p.y or p[2] or 0, z })
o.setRotation({ 0, ((r.y or r[2] or 0) + by) % 360, 0 })
end
local sc = o.getScale()
o.setScale({ sc.x or sc[1] or 1, DEPLOY.tall, sc.z or sc[3] or 1 })
end)
end
end
function onSwapRoles(player, value, id)
if TEAM.refuse(player) then return end
if tostring(value) == "-1" then
SETUP.swap()
SETUP.busAttacker(player and player.color or nil)
end
end
function SETUP.busRow(k, color, replay)
local row = SETUP.ROWS[k]
local face = row and row.results and SETUP.rolled[row.key]
if not face then return end
__nqs_mundane_bus.emit({ kind = "setup", field = row.key, to = row.results[face], face = face,
player = color, replay = replay })
end
function SETUP.busMap(color, replay)
__nqs_mundane_bus.emit({ kind = "setup", field = "map", to = SETUP.map, player = color, replay = replay })
end
function SETUP.busAttacker(color, replay)
__nqs_mundane_bus.emit({ kind = "setup", field = "attacker", to = SETUP.attacker,
gang = SETUP.side(SETUP.attacker), player = color, replay = replay })
end
function SETUP.busGang(n, color, replay)
__nqs_mundane_bus.emit({ kind = "setup", field = "gang", side = n, to = trim(tostring(vpNames[n] or "")),
player = color, replay = replay })
end
function SETUP.busVp(n, was, color, replay)
__nqs_mundane_bus.emit({ kind = "state_change", field = "vp", side = n, from = was, to = vp[n],
player = color, replay = replay })
end
function SETUP.busStart(color, replay)
__nqs_mundane_bus.emit({ kind = "setup", field = "start", round = 1, player = color, replay = replay })
end
function SETUP.busRound(was, color)
__nqs_mundane_bus.emit({ kind = "state_change", field = "round", from = was, to = turn, player = color })
end
function publishState()
Wait.frames(function()
for k in ipairs(SETUP.ROWS) do SETUP.busRow(k, nil, true) end
SETUP.busMap(nil, true)
if SETUP.rolled.sides or SETUP.attacker ~= 1 then SETUP.busAttacker(nil, true) end
for n = 1, 2 do if BOTTLE.named(n) then SETUP.busGang(n, nil, true) end end
for n = 1, 2 do SETUP.busVp(n, nil, nil, true) end
if turn >= 1 then
SETUP.busStart(nil, true)
__nqs_mundane_bus.emit({ kind = "state_change", action = "ready_all", field = "ready_all",
round = turn, replay = true })
end
end, 1)
end
function RESET.draw()
SHAPE.paint("resetFighters", RESET.asking and RESET.ASKING or "plain", RESET.asking and RESET.ASK or RESET.LABEL)
end
function onResetFighters(player, value, id)
if TEAM.refuse(player) then return end
if tostring(value) ~= "-1" then return end
RESET.token = RESET.token + 1
if not RESET.asking then
RESET.asking = true
RESET.draw()
local token = RESET.token
Wait.time(function()
if token == RESET.token and RESET.asking then RESET.asking = false; RESET.draw() end
end, RESET.WAIT)
return
end
RESET.asking = false
RESET.draw()
local n, up = everyFighter("resetFighter")
printToAll(string.format("%s%d fighter(s) reset to how they were imported%s.", CHAT_PREFIX, n, updatedNote(up)),
{ 1, 0.7, 0.2 })
end
function onClearConditions(player, value, id)
if TEAM.refuse(player) then return end
local n, up = everyFighter("clearConditions")
printToAll(string.format("%sConditions cleared on %d fighter(s)%s.", CHAT_PREFIX, n, updatedNote(up)),
{ 1, 0.7, 0.2 })
end
RULES.custom, RULES.active = {}, {}
function RULES.stack(a, b)
local out = RULES.copy(type(a) == "table" and a or {})
if type(b) ~= "table" then return out end
for part, kind in pairs(RULES.PARTS) do
local o, t = b[part], out[part]
if type(o) ~= "table" then
elseif type(t) ~= "table" or kind == "list" then
out[part] = RULES.copy(o)
elseif kind == "map" or kind == "values" then
local d = RULES.DEFAULT[part]
for k, v in pairs(o) do
local was = t[k]
if type(v) == "table" and type(was) == "table" and not RULES.isList(v) and not RULES.isList(was) then
for f, x in pairs(v) do t[k][f] = RULES.copy(x) end
else
t[k] = RULES.copy(v)
if type(v) == "table" and not RULES.isList(v) and type(d[k]) == "table"
and not RULES.isList(d[k]) and (was == false or (type(was) == "table" and RULES.isList(was))) then
for f in pairs(d[k]) do if v[f] == nil then t[k][f] = false end end
end
end
end
else
for _, e in ipairs(o) do t[#t + 1] = RULES.copy(e) end
end
end
return out
end
function HOMEBREW.overrides()
local out = RULES.copy(RULES.custom)
for _, set in ipairs(HOMEBREW.SETS) do
local opt = HOMEBREW.on[set.id] and HOMEBREW.opts(set)[HOMEBREW.k(HOMEBREW.on[set.id])]
if opt then out = RULES.stack(out, opt.rules) end
end
for _, set in ipairs(HOMEBREW.SETS) do
local own = set.perPlayer and HOMEBREW.colours[set.id]
if own and next(own) then
local yes, no = {}, {}
for colour, v in pairs(own) do
local list = v and yes or no
list[#list + 1] = colour
end
table.sort(yes); table.sort(no)
out = RULES.stack(out, { cfg = { [set.perPlayer.on] = yes, [set.perPlayer.off] = no } })
end
end
return out
end
RULES.STAGGER = 1
function RULES.push(gap)
gap = tonumber(gap) or 0
local cards = {}
for _, obj in ipairs(getAllObjects()) do
if IMPORT_TAG ~= "" and obj.hasTag(IMPORT_TAG) and hasFunction(obj, "loadRules") then cards[#cards + 1] = obj end
end
for k, obj in ipairs(cards) do
if gap <= 0 or k == 1 then
callIfHas(obj, "loadRules")
else
Wait.time(function()
local ok, gone = pcall(function() return obj.isDestroyed() end)
if not (ok and gone) then callIfHas(obj, "loadRules") end
end, (k - 1) * gap)
end
end
return #cards
end
function RULES.sansTurning(over)
local out = RULES.copy(over or {})
if type(out.cfg) == "table" then
for _, k in ipairs({ "performanceMode", "performanceFor", "qualityFor" }) do out.cfg[k] = nil end
if next(out.cfg) == nil then out.cfg = nil end
end
return out
end
function RULES.refresh()
local now = HOMEBREW.overrides()
if RULES.same(now, RULES.active) then return false, 0 end
local turning = RULES.same(RULES.sansTurning(now), RULES.sansTurning(RULES.active))
RULES.active = now
RULES.use(now)
return true, RULES.push(not turning and RULES.STAGGER or 0)
end
function getRules()
return RULES.copy(RULES.active)
end
function setRules(t)
RULES.custom = RULES.copy(type(t) == "table" and t or {})
local changed, n = RULES.refresh()
if changed then
printToAll(string.format("%sRules changed: %s -- %d fighter(s) told.", CHAT_PREFIX,
next(RULES.active) and "the table's own" or "the rules as written", n), { 1, 0.7, 0.2 })
end
return changed
end
function HOMEBREW.find(id)
for i, set in ipairs(HOMEBREW.SETS) do
if set.id == id then return i, set end
end
end
function HOMEBREW.opts(set)
local out = { { name = set.off, desc = set.offDesc } }
if type(set.choices) == "table" then
for _, c in ipairs(set.choices) do out[#out + 1] = c end
else
out[2] = { name = set.name, desc = set.desc, rules = set.rules }
end
return out
end
function HOMEBREW.k(v)
if v == true then return 2 end
return tonumber(v) or 1
end
function HOMEBREW.v(k)
k = tonumber(k) or 1
if k == 2 then return true end
return k > 2 and k or nil
end
function HOMEBREW.button()
local n = #HOMEBREW.list()
return n > 0 and string.format("Settings (%d on)", n) or "Settings"
end
function HOMEBREW.target()
return HOMEBREW.scope == "me" and HOMEBREW.you or nil
end
function HOMEBREW.chosen(set, colour)
local own = colour and HOMEBREW.colours[set.id]
if own and own[colour] ~= nil then return own[colour] == true end
return HOMEBREW.on[set.id] == true
end
function HOMEBREW.changed()
for _, set in ipairs(HOMEBREW.SETS) do
local want = HOMEBREW.pick[set.id] == true
if set.perPlayer then
local who = HOMEBREW.target()
if who then
if want ~= HOMEBREW.chosen(set, who) then return true end
elseif want ~= (HOMEBREW.on[set.id] == true) or next(HOMEBREW.colours[set.id] or {}) then
return true
end
elseif HOMEBREW.k(HOMEBREW.pick[set.id]) ~= HOMEBREW.k(HOMEBREW.on[set.id]) then return true end
end
return false
end
function HOMEBREW.applyLook()
return HOMEBREW.changed() and "gold" or "plain"
end
function HOMEBREW.draw(i)
local set = HOMEBREW.SETS[i]
for k = 1, math.max(2, #HOMEBREW.opts(set)) do
local look, label = hbLook(set, k)
SHAPE.paint(string.format("hbOpt_%d_%d", i, k), look, label)
if set.perPlayer and k <= 2 then
local sl, slabel = hbScopeLook(k)
SHAPE.paint("hbScope_" .. k, sl, slabel)
end
end
local desc, size = HOMEBREW.desc(i)
setLabel("hbDesc_" .. i, desc)
SHAPE.size("hbDesc_" .. i, size)
SHAPE.paint("homebrewApply", HOMEBREW.applyLook())
end
function HOMEBREW.show(on)
HOMEBREW.page = on == true
HOMEBREW.pick, HOMEBREW.scope = {}, "me"
for id, v in pairs(HOMEBREW.on) do HOMEBREW.pick[id] = v end
for _, set in ipairs(HOMEBREW.SETS) do
if set.perPlayer then HOMEBREW.pick[set.id] = HOMEBREW.chosen(set, HOMEBREW.you) or nil end
end
for i in ipairs(HOMEBREW.SETS) do HOMEBREW.draw(i) end
self.UI.setAttribute("playSection", "active", tostring(not HOMEBREW.page))
self.UI.setAttribute("homebrewPage", "active", tostring(HOMEBREW.page))
SHAPE.paint("homebrewBtn", "plain", HOMEBREW.button())
end
function HOMEBREW.refresh()
local changed, told = RULES.refresh()
local moved = TEAM.tellCards()
if moved then return true, math.max(told, moved) end
return changed, told
end
function HOMEBREW.say(what, changed, told)
printToAll(string.format("%sHomebrew: %s -- %s.", CHAT_PREFIX, what,
changed and string.format("%d fighter(s) told", told) or "no change to the rules"), { 1, 0.7, 0.2 })
end
function HOMEBREW.apply()
local what = {}
for _, set in ipairs(HOMEBREW.SETS) do
local want = HOMEBREW.pick[set.id] == true
local who = set.perPlayer and HOMEBREW.target()
if who then
if want ~= HOMEBREW.chosen(set, who) then
local own = HOMEBREW.colours[set.id] or {}
if want == (HOMEBREW.on[set.id] == true) then own[who] = nil else own[who] = want end
HOMEBREW.colours[set.id] = next(own) and own or nil
what[#what + 1] = hbText((want and set.name or set.off) .. " for " .. who)
end
elseif set.perPlayer then
if want ~= (HOMEBREW.on[set.id] == true) or HOMEBREW.colours[set.id] then
HOMEBREW.on[set.id] = want or nil
HOMEBREW.colours[set.id] = nil
what[#what + 1] = hbText((want and set.name or set.off) .. " for everyone")
end
else
local k = HOMEBREW.k(HOMEBREW.pick[set.id])
if k ~= HOMEBREW.k(HOMEBREW.on[set.id]) then
HOMEBREW.on[set.id] = HOMEBREW.v(k)
what[#what + 1] = hbText((HOMEBREW.opts(set)[k] or {}).name)
end
end
end
HOMEBREW.show(false)
if #what == 0 then return false end
local changed, told = HOMEBREW.refresh()
HOMEBREW.say(table.concat(what, ", "), changed, told)
return true
end
function HOMEBREW.switch(id, on)
local i, set = HOMEBREW.find(id)
if not i then return false end
if on == nil then on = not HOMEBREW.on[id] end
local k = on == true and 2 or tonumber(on) or 1
local opt = k == math.floor(k) and HOMEBREW.opts(set)[k]
if not opt or k == HOMEBREW.k(HOMEBREW.on[id]) then return false end
HOMEBREW.on[id] = HOMEBREW.v(k)
HOMEBREW.pick[id] = HOMEBREW.on[id]
HOMEBREW.draw(i)
SHAPE.paint("homebrewBtn", "plain", HOMEBREW.button())
local changed, told = HOMEBREW.refresh()
HOMEBREW.say(hbText(opt.name), changed, told)
return true
end
function HOMEBREW.further()
local out = {}
for _, set in ipairs(HOMEBREW.SETS) do
local k = HOMEBREW.k(HOMEBREW.on[set.id])
if k > 2 then out[set.id] = k end
end
return out
end
function HOMEBREW.list()
local out = {}
for _, set in ipairs(HOMEBREW.SETS) do
if HOMEBREW.on[set.id] then out[#out + 1] = set.id end
end
return out
end
function HOMEBREW.defaults()
local out = {}
for _, set in ipairs(HOMEBREW.SETS) do
if set.defaultOn then out[#out + 1] = set.id end
end
return out
end
function HOMEBREW.takeDefaults(had)
local seen = {}
for _, id in ipairs(type(had) == "table" and had or {}) do seen[id] = true end
for _, set in ipairs(HOMEBREW.SETS) do
if set.defaultOn and not seen[set.id] and not HOMEBREW.on[set.id] then HOMEBREW.on[set.id] = true end
end
end
function HOMEBREW.at(player)
local ok, colour = pcall(function() return player.color end)
if ok and type(colour) == "string" and colour ~= "" then HOMEBREW.you = colour end
end
function onHomebrewOpen(player, value, id)
if TEAM.refuse(player) then return end
HOMEBREW.at(player)
HOMEBREW.show(true)
end
function onHomebrewBack(player, value, id) if TEAM.refuse(player) then return end HOMEBREW.show(false) end
function onHomebrewOption(player, value, id)
if TEAM.refuse(player) then return end
local i, k = tostring(id or ""):match("^hbOpt_(%d+)_(%d+)$")
i, k = tonumber(i), tonumber(k)
local set = i and HOMEBREW.SETS[i]
if not set or not HOMEBREW.opts(set)[k] then return end
HOMEBREW.at(player)
HOMEBREW.pick[set.id] = HOMEBREW.v(k)
HOMEBREW.draw(i)
end
function onHomebrewScope(player, value, id)
if TEAM.refuse(player) then return end
local k = tostring(id or ""):match("^hbScope_([12])$")
if not k then return end
HOMEBREW.at(player)
HOMEBREW.scope = k == "2" and "all" or "me"
for i, set in ipairs(HOMEBREW.SETS) do
if set.perPlayer then HOMEBREW.draw(i) end
end
end
function onHomebrewApply(player, value, id)
if TEAM.refuse(player) then return end
HOMEBREW.at(player)
HOMEBREW.apply()
end
function onFeedback(player, value, id)
FEEDBACK.open(PANEL, PANEL_H)
end
function onInfo(player, value, id)
if FEEDBACK.INFO_URL == "" then
return printToAll(CHAT_PREFIX .. "No instructions page yet.", { 0.8, 0.8, 0.8 })
end
FEEDBACK.open(PANEL, PANEL_H, "info")
end
FEEDBACK.BEYOND = 6.5
function FEEDBACK.spot()
local x, _, z = STAND.point(0, PANEL_H / 2)
local dx0, _, dz0 = STAND.point(0, PANEL_H / 2 - 100)
local ok, a, b = pcall(function()
return self.positionToWorld({ x, 0, z }), self.positionToWorld({ dx0, 0, dz0 })
end)
if not (ok and a and b) then return nil end
local ax, ay, az = a.x or a[1], a.y or a[2], a.z or a[3]
local dx, dz = (b.x or b[1]) - ax, (b.z or b[3]) - az
local len = math.sqrt(dx * dx + dz * dz)
if len < 1e-6 then dx, dz, len = 0, 1, 1 end
dx, dz = dx / len, dz / len
return { ax - dx * FEEDBACK.BEYOND, ay + FEEDBACK.LIFT, az - dz * FEEDBACK.BEYOND },
{ FEEDBACK.TILT, math.deg((math.atan2 or math.atan)(dx, dz)) + FEEDBACK.TURN, 0 }
end
function FEEDBACK.draw(on)
local look = (on == true or on == "feedback") and "gold" or "plain"
pcall(function()
SHAPE.paint("feedback", look)
self.UI.setAttribute("feedbackText", "color", LOOK.BUTTONS[look].ink)
SHAPE.paint("info", on == "info" and "plain" or "dim")
end)
end
function getHomebrew()
local out = {}
for _, set in ipairs(HOMEBREW.SETS) do
local names = {}
for k, opt in ipairs(HOMEBREW.opts(set)) do names[k] = opt.name end
out[#out + 1] = { id = set.id, name = names[2], off = set.off, on = HOMEBREW.on[set.id] ~= nil,
choice = HOMEBREW.k(HOMEBREW.on[set.id]), choices = names }
end
return out
end
function setHomebrew(t)
t = type(t) == "table" and t or {}
local on = t.value
if on ~= nil and type(on) ~= "number" then on = on == true end
return HOMEBREW.switch(t.id, on)
end
function onSave()
return JSON.encode({ version = VERSION, turn = turn, vp = vp, vpNames = vpNames, bottle = BOTTLE.due,
bottleHard = BOTTLE.hard, rules = RULES.custom,
teams = { gangs = TEAM.gangs, tagged = TEAM.tagged },
homebrew = HOMEBREW.list(), homebrewChoices = HOMEBREW.further(), homebrewColours = HOMEBREW.colours,
homebrewDefaults = HOMEBREW.defaults(),
setup = { attacker = SETUP.attacker, rolled = SETUP.rolled, map = SETUP.map,
deployTurn = DEPLOY.turn, deployTall = DEPLOY.tall } })
end
function onLoad(saved)
if Updater_stateVersion then
local _ = nil
_, VERSION = Updater_stateVersion(saved)
end
local ok, data = pcall(function() return JSON.decode(saved or "") end)
if ok and type(data) == "table" then
turn = tonumber(data.turn) or turn
for i = 1, 2 do
vp[i] = tonumber((data.vp or {})[i]) or vp[i]
vpNames[i] = (data.vpNames or {})[i] or vpNames[i]
end
if type(data.bottle) == "table" then BOTTLE.due = data.bottle end
if type(data.bottleHard) == "table" then BOTTLE.hard = data.bottleHard end
local teams = type(data.teams) == "table" and data.teams or {}
for i = 1, 2 do
local L = {}
for _, e in ipairs(type(teams.gangs) == "table" and type(teams.gangs[i]) == "table" and teams.gangs[i] or {}) do
if type(e) == "table" and type(e.gang) == "string" and #L < 2 then
L[#L + 1] = { gang = e.gang, steam = e.steam, color = e.color }
end
end
TEAM.gangs[i] = L
end
if type(teams.tagged) == "table" then TEAM.tagged = teams.tagged end
if type(data.rules) == "table" then RULES.custom = data.rules end
if type(data.setup) == "table" then
SETUP.attacker = data.setup.attacker == 2 and 2 or 1
for _, size in ipairs(DEPLOY.SIZES) do
if tonumber(data.setup.map) == size then SETUP.map = size end
end
DEPLOY.turn = tonumber(data.setup.deployTurn) or DEPLOY.turn
DEPLOY.tall = math.max(DEPLOY.STEP, tonumber(data.setup.deployTall) or DEPLOY.tall)
SETUP.rolled = {}
for _, row in ipairs(SETUP.ROWS) do
local face = row.key and tonumber((data.setup.rolled or {})[row.key])
if face and (row.rollOff and (face == 1 or face == 2) or row.results and row.results[face]) then
SETUP.rolled[row.key] = face
end
end
end
if type(data.homebrew) == "table" then
HOMEBREW.on = {}
local further = type(data.homebrewChoices) == "table" and data.homebrewChoices or {}
for _, id in ipairs(data.homebrew) do
local _, set = HOMEBREW.find(id)
if set then
local k = tonumber(further[id])
HOMEBREW.on[id] = k and k == math.floor(k) and k > 2 and HOMEBREW.opts(set)[k] and k or true
end
end
end
HOMEBREW.colours = {}
for id, own in pairs(type(data.homebrewColours) == "table" and data.homebrewColours or {}) do
local _, set = HOMEBREW.find(id)
if set and set.perPlayer and type(own) == "table" then
local keep = {}
for colour, v in pairs(own) do
if type(colour) == "string" and type(v) == "boolean" then keep[colour] = v end
end
HOMEBREW.colours[id] = next(keep) and keep or nil
end
end
end
HOMEBREW.takeDefaults(ok and type(data) == "table" and data.homebrewDefaults or nil)
RULES.active = HOMEBREW.overrides()
RULES.use(RULES.active)
HOMEBREW.page, HOMEBREW.pick = false, {}
for id, v in pairs(HOMEBREW.on) do HOMEBREW.pick[id] = v end
pcall(function() if not self.hasTag(CONTROLLER_TAG) then self.addTag(CONTROLLER_TAG) end end)
TEAM.shown = { TEAM.of(1), TEAM.of(2) }
self.UI.setXml(panelXml(), panelAssets())
TEAM.tag()
if TEAM.playingMsg().all then TEAM.told = "all" else TEAM.tellCards(true) end
Wait.time(BOTTLE.tick, BOTTLE.POLL, -1)
if next(RULES.active) then Wait.frames(function() RULES.push(RULES.STAGGER) end, 2) end
end
do
ENGINE = {
cards = {},
byKey = {},
count = 0,
started = false,
waiting = {},
left = {},
order = {},
turn = 0,
SAVE_EVERY = 0.5,
MAX_ERRORS = 5,
}
MUNDA_ENGINE = 1
local BASE_NAMES = {
"assert", "error", "getmetatable", "ipairs", "next", "pairs", "pcall", "print", "rawequal", "rawget",
"rawlen", "rawset", "select", "setmetatable", "tonumber", "tostring", "type", "unpack", "xpcall",
"coroutine", "math", "os", "string", "table", "bit32",
"Global", "JSON", "Physics", "Player", "Time", "Turns", "Hands", "Notes", "Lighting", "Info", "Color", "Vector",
"broadcastToAll", "broadcastToColor", "printToAll", "printToColor", "log", "logStyle",
"getAllObjects", "getObjects", "getObjectFromGUID", "getObjectsWithTag", "getObjectsWithAnyTags",
"getObjectsWithAllTags", "spawnObject", "spawnObjectData", "spawnObjectJSON", "destroyObject",
"stringColorToRGB", "getSeatedPlayers",
}
local BASE = {}
for _, k in ipairs(BASE_NAMES) do
local v = _G[k]
if v ~= nil then BASE[k] = v end
end
local FAN = { "onPlayerChangeColor", "onPlayerConnect", "onPlayerDisconnect" }
function ENGINE.copy(v, depth)
if type(v) ~= "table" then return v end
depth = depth or 0
if depth > 40 then return nil end
local t = {}
for k, x in pairs(v) do t[ENGINE.copy(k, depth + 1)] = ENGINE.copy(x, depth + 1) end
return t
end
function ENGINE.fail(card, where, err)
card.errors = (card.errors or 0) + 1
if card.errors > ENGINE.MAX_ERRORS then return end
local name = card.name
if not name then
local ok, n = pcall(function() return card.obj.getName() end)
name = ok and n ~= "" and n or card.guid
end
print(string.format("Mundane card %s (%s), %s: %s%s", tostring(name), card.guid, where, tostring(err),
card.errors == ENGINE.MAX_ERRORS and " (further errors of this card not shown)" or ""))
end
function ENGINE.run(card, where, fn, ...)
if card.gone or type(fn) ~= "function" then return false end
local ok, a, b, c = pcall(fn, ...)
if not ok then ENGINE.fail(card, where, a) return false end
return true, a, b, c
end
local function cardWait(card)
local W = {}
function W.time(fn, seconds, repetitions)
local id = nil
id = Wait.time(function()
if card.gone then
if id and repetitions and repetitions ~= 1 then pcall(Wait.stop, id) end
return
end
ENGINE.run(card, "Wait.time", fn)
end, seconds, repetitions)
return id
end
function W.frames(fn, frames)
return Wait.frames(function() ENGINE.run(card, "Wait.frames", fn) end, frames)
end
function W.condition(fn, cond, timeout, onTimeout)
local function test()
if card.gone then return true end
local ok, done = pcall(cond)
if not ok then ENGINE.fail(card, "Wait.condition", done) return true end
return done
end
return Wait.condition(function() ENGINE.run(card, "Wait.condition", fn) end, test, timeout,
onTimeout and function() ENGINE.run(card, "Wait.condition", onTimeout) end or nil)
end
W.stop = Wait.stop
W.stopAll = function() end
return W
end
local function newEnv(card, imported)
local env = {}
for k, v in pairs(BASE) do env[k] = v end
env._G = env
env.self = card.obj
env.Wait = cardWait(card)
env.MUNDA_HOST = {
key = card.key,
guid = self.getGUID(),
imported = imported,
handler = function(name) return self.getGUID() .. "/" .. ENGINE.handler(card, name) end,
runs = function(obj) return ENGINE.cardOf(obj) ~= nil end,
isHost = function(obj) return ENGINE.isHost(obj) end,
hostHas = function(fn) return type(_G[fn]) == "function" end,
hostCall = function(fn, arg) return ENGINE.hostCall(fn, arg) end,
buildTurn = function(step) return ENGINE.buildTurn(step) end,
seatSlot = function() return ENGINE.seatSlot(card) end,
turnSlot = function() return ENGINE.turnSlot() end,
holders = function(keys) return ENGINE.holders(card, keys) end,
keepHolders = function(keys) ENGINE.keepHolders(card, keys) end,
ask = function(obj, fn, arg) return ENGINE.ask(obj, fn, arg) end,
has = function(obj, fn) return ENGINE.has(obj, fn) end,
}
return env
end
function ENGINE.handler(card, name)
local global = card.handlers[name]
if global then return global end
global = card.key .. "_" .. name
card.handlers[name] = global
_G[global] = function(player, value, id)
if card.gone then return end
ENGINE.run(card, name, card.env[name], player, value, id)
end
return global
end
function ENGINE.cardOf(obj)
if obj == nil then return nil end
local ok, guid = pcall(function() return obj.getGUID() end)
local card = ok and ENGINE.cards[guid] or nil
if card and not card.gone then return card end
return nil
end
function ENGINE.has(obj, fn)
local card = ENGINE.cardOf(obj)
return card ~= nil and type(card.env[fn]) == "function"
end
function ENGINE.ask(obj, fn, arg)
local card = ENGINE.cardOf(obj)
if not card then return false, nil end
local ok, result = ENGINE.run(card, fn, card.env[fn], ENGINE.copy(arg))
return ok, result
end
function ENGINE.isHost(obj)
local ok, guid = pcall(function() return obj.getGUID() end)
return ok and guid == self.getGUID()
end
function ENGINE.hostCall(fn, arg)
local f = _G[fn]
if type(f) ~= "function" then return false, nil end
local ok, result = pcall(f, ENGINE.copy(arg))
if not ok then
print(string.format("Mundane Controller, %s (asked by a card): %s", tostring(fn), tostring(result)))
return false, nil
end
return true, ENGINE.copy(result)
end
function ENGINE.buildTurn(step)
local ok, now = pcall(function() return Time.time end)
if not (ok and type(now) == "number") then return 0 end
local at = math.max(now, ENGINE.nextBuild or 0)
ENGINE.nextBuild = at + step
return at - now
end
function ENGINE.seatSlot(card)
if not ENGINE.slots then
local guids = {}
for guid in pairs(ENGINE.cards) do guids[#guids + 1] = guid end
table.sort(guids)
ENGINE.slots = {}
for k, guid in ipairs(guids) do ENGINE.slots[guid] = k - 1 end
end
return ENGINE.slots[card.guid] or 0
end
ENGINE.TURNS = 2
ENGINE.frame, ENGINE.turned, ENGINE.turns = 0, -1, 0
function ENGINE.turnSlot()
if ENGINE.turned ~= ENGINE.frame then
ENGINE.turned, ENGINE.turns = ENGINE.frame, 0
end
if ENGINE.turns >= ENGINE.TURNS then return false end
ENGINE.turns = ENGINE.turns + 1
return true
end
ENGINE.HOLDER_TAG = "Mundane Holder"
ENGINE.holderOf = {}
local function spawnHolder(card, key)
local h = {}
card.holders[key] = h
local okP, pos = pcall(function() return card.obj.getPosition() end)
spawnObject({ type = "ScriptingTrigger", sound = false,
position = okP and pos or { 0, 0, 0 }, rotation = { 0, 0, 0 }, scale = { 1, 1, 1 },
callback_function = function(o)
if card.gone or card.holders == nil or card.holders[key] ~= h then
pcall(function() o.destruct() end)
return
end
pcall(function() o.addTag(ENGINE.HOLDER_TAG) end)
pcall(function() o.setName(ENGINE.HOLDER_TAG) end)
pcall(function() o.getComponent("BoxCollider").set("enabled", false) end)
h.obj = o
ENGINE.holderOf[o.getGUID()] = { card = card, key = key }
end })
end
local function destroyHolder(o)
if o == nil then return end
pcall(function()
ENGINE.holderOf[o.getGUID()] = nil
o.destruct()
end)
end
function ENGINE.holders(card, keys)
card.holders = card.holders or {}
local all, ready = {}, true
for _, key in ipairs(keys) do
local h = card.holders[key]
if h == nil then spawnHolder(card, key) ready = false
elseif h.obj == nil then ready = false
else all[key] = h.obj end
end
return ready and all or nil
end
function ENGINE.keepHolders(card, keys)
local keep = {}
for _, key in ipairs(keys) do keep[key] = true end
for key, h in pairs(card.holders or {}) do
if not keep[key] then
card.holders[key] = nil
destroyHolder(h.obj)
end
end
end
local function dropHolders(card)
local hs = card.holders
card.holders = nil
for _, h in pairs(hs or {}) do destroyHolder(h.obj) end
end
function ENGINE.adopt(obj, state, imported, token)
local okG, guid = pcall(function() return obj.getGUID() end)
if not okG or not guid then return nil end
local had = ENGINE.cards[guid]
if had and not had.gone then
if had.token == token then return had end
ENGINE.left[guid] = ENGINE.state(had)
ENGINE.drop(guid)
end
if type(MUNDA_CARD) ~= "function" then return nil end
if ENGINE.left[guid] then state, ENGINE.left[guid] = ENGINE.left[guid], nil end
ENGINE.count = ENGINE.count + 1
local card = { guid = guid, obj = obj, key = "mc" .. ENGINE.count, handlers = {}, token = token,
saved = type(state) == "string" and state or "" }
card.env = newEnv(card, ENGINE.copy(imported))
if type(imported) == "table" and type(imported.fighter) == "table" then
card.name = imported.fighter.name
end
ENGINE.cards[guid], ENGINE.byKey[card.key] = card, card
ENGINE.order[#ENGINE.order + 1] = guid
ENGINE.slots = nil
local ok = ENGINE.run(card, "loading", MUNDA_CARD, card.env)
if ok then ok = ENGINE.run(card, "onLoad", card.env.onLoad, card.saved) end
if not ok then ENGINE.drop(guid) return nil end
return card
end
function ENGINE.drop(guid)
local card = ENGINE.cards[guid]
if not card then return end
card.gone = true
dropHolders(card)
for _, global in pairs(card.handlers) do _G[global] = nil end
ENGINE.cards[guid], ENGINE.byKey[card.key] = nil, nil
ENGINE.slots = nil
for i, g in ipairs(ENGINE.order) do
if g == guid then table.remove(ENGINE.order, i) break end
end
end
function ENGINE.state(card)
local ok, s = ENGINE.run(card, "onSave", card.env.onSave)
if ok and type(s) == "string" then card.saved = s end
return card.saved
end
function ENGINE.store(card)
local s = ENGINE.state(card)
if s ~= card.stored then
local ok = pcall(function() card.obj.script_state = s end)
if ok then card.stored = s end
end
end
function ENGINE.saveTick()
local n = #ENGINE.order
if n == 0 then return end
ENGINE.turn = ENGINE.turn % n + 1
local card = ENGINE.cards[ENGINE.order[ENGINE.turn]]
if not card then return end
local okA, alive = pcall(function() return card.obj ~= nil end)
if not (okA and alive) then ENGINE.drop(card.guid) return end
ENGINE.store(card)
end
local function thinModels()
local found = {}
for _, o in ipairs(getAllObjects()) do
local ok, thin = pcall(function() return o.getVar("MUNDA_THIN") end)
if ok and thin then found[#found + 1] = o end
end
return found
end
function ENGINE.start()
if ENGINE.started then return end
ENGINE.started = true
for _, o in ipairs(getObjectsWithTag(ENGINE.HOLDER_TAG)) do destroyHolder(o) end
for _, o in ipairs(thinModels()) do
local okS, state = pcall(function() return o.script_state end)
local okI, info = pcall(function() return o.call("mundaThin") end)
info = okI and type(info) == "table" and info or {}
ENGINE.adopt(o, okS and state or "", info.imported, info.token)
end
for _, hello in pairs(ENGINE.waiting) do ENGINE.greet(hello) end
ENGINE.waiting = {}
Wait.time(ENGINE.saveTick, ENGINE.SAVE_EVERY, -1)
Wait.time(ENGINE.oldCards, 3)
end
function ENGINE.oldCards()
local n = 0
for _, o in ipairs(getObjectsWithTag(IMPORT_TAG)) do
local okS, stamp = pcall(function() return o.getVar("MUNDA_STAMP") end)
local okT, thin = pcall(function() return o.getVar("MUNDA_THIN") end)
if okS and stamp ~= nil and not (okT and thin) then n = n + 1 end
end
if n > 0 then
printToAll(CHAT_PREFIX .. string.format("%d fighter(s) still carry a card of their own: press Convert Cards "
.. "on the Mundane Importer (Start Game and End Round convert them too).", n), { 1, 0.7, 0.2 })
end
return n
end
local function sender(t)
local o = getObjectFromGUID(t.guid)
if o == nil or t.token == nil then return o end
local ok, token = pcall(function() return o.getVar("MUNDA_TOKEN") end)
if ok and token == t.token then return o end
return nil
end
function ENGINE.greet(t)
local o = sender(t)
if o then return ENGINE.adopt(o, t.state, t.imported, t.token) ~= nil end
local function go(n)
n = n or getObjectFromGUID(t.guid)
if n then ENGINE.adopt(n, t.state, t.imported, t.token) end
end
Wait.condition(function() go(sender(t)) end, function() return sender(t) ~= nil end, 5, function() go(nil) end)
return true
end
function mundaHello(t)
if type(t) ~= "table" or type(t.guid) ~= "string" then return false end
if not ENGINE.started then
ENGINE.waiting[t.guid] = t
return true
end
return ENGINE.greet(t)
end
function mundaSave(guid)
local card = ENGINE.cards[guid]
if not card or card.gone then return nil end
local s = ENGINE.state(card)
card.stored = s
return s
end
function mundaCall(t)
if type(t) ~= "table" then return nil end
local card = ENGINE.cards[t.guid]
if not card or card.gone then return t.has and false or nil end
if t.has then return type(card.env[t.fn]) == "function" end
local ok, result = ENGINE.run(card, tostring(t.fn), card.env[t.fn], t.arg)
return ok and ENGINE.copy(result) or nil
end
local own = {
update = update, onLoad = onLoad, onObjectDrop = onObjectDrop, onObjectPickUp = onObjectPickUp,
onObjectDestroy = onObjectDestroy, onDestroy = onDestroy,
}
for _, name in ipairs(FAN) do own[name] = _G[name] end
function onLoad(saved)
if own.onLoad then own.onLoad(saved) end
ENGINE.start()
end
function update()
if own.update then own.update() end
ENGINE.frame = ENGINE.frame + 1
local order = ENGINE.order
local n = #order
if n == 0 then return end
local first = (ENGINE.frame * ENGINE.TURNS) % n
for i = 1, n do
local card = ENGINE.cards[order[(first + i - 1) % n + 1]]
local f = card and card.env.update
if f and not card.gone then ENGINE.run(card, "update", f) end
end
end
function onObjectDrop(color, obj)
if own.onObjectDrop then own.onObjectDrop(color, obj) end
local card = ENGINE.cardOf(obj)
if card then ENGINE.run(card, "onDrop", card.env.onDrop, color) end
end
function onObjectPickUp(color, obj)
if own.onObjectPickUp then own.onObjectPickUp(color, obj) end
local card = ENGINE.cardOf(obj)
if card then
ENGINE.run(card, "onPickUp", card.env.onPickUp, color)
ENGINE.store(card)
end
end
function onObjectDestroy(obj)
if own.onObjectDestroy then own.onObjectDestroy(obj) end
local card = ENGINE.cardOf(obj)
if card and card.obj == obj then
ENGINE.run(card, "onDestroy", card.env.onDestroy)
ENGINE.left[card.guid] = ENGINE.state(card)
ENGINE.drop(card.guid)
return
end
local okG, guid = pcall(function() return obj.getGUID() end)
local held = okG and ENGINE.holderOf[guid]
if held then
ENGINE.holderOf[guid] = nil
local c = held.card
local h = c.holders and c.holders[held.key]
if h and h.obj == obj then c.holders[held.key] = nil end
if not c.gone then ENGINE.run(c, "onHolderLost", c.env.onHolderLost, held.key) end
end
end
function onDestroy()
if own.onDestroy then own.onDestroy() end
for _, card in pairs(ENGINE.cards) do dropHolders(card) end
end
for _, name in ipairs(FAN) do
_G[name] = function(...)
if own[name] then own[name](...) end
for _, card in pairs(ENGINE.cards) do
local f = card.env[name]
if f and not card.gone then ENGINE.run(card, name, f, ...) end
end
end
end
end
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
local TOOL_ID        = "mundane-controller"
local TOOL_VERSION   = "4.2.0"                 -- bumped with manifest.json
local TOOL_SIGNATURE = "TTS-SELFUPDATE:mundane-controller"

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
