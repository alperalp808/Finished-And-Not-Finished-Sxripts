--[[
	ADA KAMPI HARITASI (DENIZ ORTASINDA ACIK ALAN)  |  LocalScript
	StarterPlayer > StarterPlayerScripts icine LocalScript olarak koyun; oyuna girince harita sizin istemcinizde kurulur.

	  - Duzensiz (yamuk) bir ada: kumsal + cim, kuzeydoguda kademeli (ust uste dikdortgen) kayalardan dag ve
	    icinde magara; adanin ortasinda buyuk kamp alani: dev kamp atesi, ahsap uzun yemek masali kameriye,
	    kutuk kulubeler, cadirlar, buyuk kamp otobusu, iskele, patikalar, dev agaclar, calilar, otlar, cicekler.
	  - Saklanma yerleri: kapaklari kapali, icinden gecilerek girilen yerler (istem yok).
	  - Kurallar: parcalar ic ice gecmez, havada parca yok, yazi / sembol yok.
	Etiketler: IslandMapRoot (kok), IslandDoor (kapilar)
]]

local CONFIG = {
	Origin = Vector3.new(-6000, 100, 6000), -- ada zemininin (cim ust yuzu) merkezi
	Lights = true,
	YieldEvery = 900,
	ParentTo = workspace,
	TeleportToLobby = true,   -- (LocalScript) kurulunca karakteri haritaya isinla
	PreviewLighting = true,   -- (LocalScript) onizlemede orman atmosferini uygula
	-- BEYAZ PARILTI (ozel doku): Sparkle_Glint_512.png'yi Roblox'a yukleyip "rbxassetid://..." olarak yazin.
	-- Bos birakilirsa Roblox'un yerlesik parilti dokusu kullanilir. Flipbook dokusunu yuklediyseniz SparkleFlipbook = true.
	SparkleTexture = "",
	SparkleFlipbook = false,
	Sparkles = true,
}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local CollectionService = game:GetService("CollectionService")

local V = Vector3.new
local CF = CFrame.new
local ANG = CFrame.Angles
local PI = math.pi
local RAD = math.rad

-- ------------------------------------------------------------ malzemeler (plastik yok)
local function MAT(name, fallback)
	local ok, v = pcall(function() return Enum.Material[name] end)
	if ok and v then return v end
	return Enum.Material[fallback]
end
local M = {
	Wood = Enum.Material.Wood, Planks = Enum.Material.WoodPlanks, Marble = Enum.Material.Marble,
	Granite = Enum.Material.Granite, Slate = Enum.Material.Slate, Concrete = Enum.Material.Concrete,
	Brick = Enum.Material.Brick, Fabric = Enum.Material.Fabric, Metal = Enum.Material.Metal,
	Diamond = Enum.Material.DiamondPlate, Glass = Enum.Material.Glass, Neon = Enum.Material.Neon,
	Foil = Enum.Material.Foil, Grass = Enum.Material.Grass, Corroded = Enum.Material.CorrodedMetal,
	Pebble = Enum.Material.Pebble, Cobble = Enum.Material.Cobblestone, Sand = Enum.Material.Sand,
	Ice = Enum.Material.Ice, ForceField = Enum.Material.ForceField,
	Carpet = MAT("Carpet", "Fabric"), Tile = MAT("CeramicTiles", "Marble"), Leather = MAT("Leather", "Fabric"),
	Plaster = MAT("Plaster", "Concrete"), Rubber = MAT("Rubber", "Fabric"), Cardboard = MAT("Cardboard", "Wood"),
	Asphalt = MAT("Asphalt", "Slate"), Pavement = MAT("Pavement", "Concrete"), Limestone = MAT("Limestone", "Concrete"),
	Sandstone = MAT("Sandstone", "Concrete"), Basalt = MAT("Basalt", "Slate"), LeafyGrass = MAT("LeafyGrass", "Grass"),
	Ground = MAT("Ground", "Grass"), Rock = MAT("Rock", "Slate"),
}

local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local C = {
	-- duvar boyalari (belirgin, alisilmadik tonlar)
	terracotta = rgb(181, 84, 58), teal = rgb(31, 95, 99), sage = rgb(143, 163, 130), mustard = rgb(214, 160, 52),
	burgundy = rgb(110, 38, 51), bottle = rgb(47, 74, 58), ochre = rgb(150, 122, 56), coral = rgb(224, 122, 106),
	cobalt = rgb(45, 78, 154), plum = rgb(92, 52, 96), petrol = rgb(24, 70, 82), salmon = rgb(232, 150, 120),
	lilac = rgb(168, 140, 190), mint = rgb(150, 206, 180), indigo = rgb(62, 74, 120), rust = rgb(160, 72, 34),
	-- zemin / yapi
	charcoal = rgb(43, 47, 54), terrazzo = rgb(184, 174, 156), oak = rgb(176, 132, 84), walnut = rgb(92, 60, 40),
	concrete = rgb(125, 127, 122), cream = rgb(236, 226, 206), tileW = rgb(242, 230, 216), tileM = rgb(216, 222, 230),
	ceil = rgb(232, 230, 222), brick = rgb(122, 58, 44), cladding = rgb(70, 74, 80), anthracite = rgb(48, 50, 54),
	-- genel
	white = rgb(240, 238, 232), offwhite = rgb(222, 218, 208), black = rgb(24, 24, 26), dark = rgb(46, 48, 52),
	gray = rgb(116, 118, 122), lgray = rgb(176, 178, 180), alu = rgb(176, 180, 186), chrome = rgb(206, 210, 216),
	brass = rgb(196, 156, 76), copper = rgb(176, 104, 66), gold = rgb(212, 172, 60),
	wood = rgb(128, 88, 56), woodD = rgb(70, 46, 30), woodL = rgb(196, 160, 116), cherry = rgb(140, 62, 44),
	glass = rgb(170, 204, 216), glassG = rgb(150, 196, 170), screen = rgb(16, 22, 34), screenOn = rgb(40, 120, 170),
	paper = rgb(246, 244, 236), kraft = rgb(170, 128, 82), cork = rgb(176, 136, 90),
	red = rgb(178, 40, 36), orange = rgb(222, 112, 40), yellow = rgb(236, 192, 48), green = rgb(52, 140, 76),
	blue = rgb(40, 96, 176), purple = rgb(110, 60, 150), pink = rgb(220, 110, 150), cyan = rgb(40, 170, 190),
	leaf = rgb(52, 104, 48), leaf2 = rgb(86, 138, 60), leaf3 = rgb(36, 82, 44), soil = rgb(60, 44, 32),
	water = rgb(120, 186, 226), coffee = rgb(70, 40, 22), tea = rgb(170, 70, 30), skin = rgb(200, 160, 130),
	-- soluk / soguk tonlar (v2)
	ice = rgb(214, 222, 226), frost = rgb(230, 234, 236), mist = rgb(196, 200, 200), paleBlue = rgb(196, 208, 218),
	sageP = rgb(188, 198, 190), tealP = rgb(168, 192, 192), lavP = rgb(196, 196, 208), seaP = rgb(160, 180, 188),
	duskP = rgb(174, 176, 190), coolGray = rgb(168, 172, 176), steel = rgb(140, 152, 162), slate = rgb(96, 108, 120),
	deep = rgb(56, 64, 74), navyP = rgb(76, 90, 110), mossP = rgb(122, 136, 122), oakP = rgb(170, 156, 136),
	ashW = rgb(148, 140, 130), carpetB = rgb(98, 110, 124), carpetG = rgb(118, 122, 128), concL = rgb(156, 158, 156),
	tileB = rgb(178, 196, 210), tileL = rgb(196, 192, 208), tileWh = rgb(232, 234, 234), facade = rgb(178, 180, 178),
	facadeD = rgb(120, 124, 126), denim = rgb(84, 102, 126), dustyR = rgb(150, 118, 118), olive = rgb(116, 122, 96),
	porcelain = rgb(242, 244, 244), winDark = rgb(40, 52, 64), winLit = rgb(236, 220, 176),
}


local O = CF(CONFIG.Origin)
local NLIGHT = 0
-- ------------------------------------------------------------ parca olusturma
local MAP = Instance.new("Model")
MAP.Name = "IslandMap"
local cur = MAP
local made = 0

local function zone(name, parent)
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent or MAP
	cur = f
	return f
end

local SHAPES = { Cyl = Enum.PartType.Cylinder, Ball = Enum.PartType.Ball }
-- size: Vector3, cf: harita merkezine gore (yerel) CFrame
local function mk(size, cf, col, mat, o, parent)
	o = o or {}
	local p
	if o.shape == "Wedge" then
		p = Instance.new("WedgePart")
	elseif o.shape == "Corner" then
		p = Instance.new("CornerWedgePart")
	else
		p = Instance.new("Part")
		if SHAPES[o.shape] then p.Shape = SHAPES[o.shape] end
	end
	p.Size = size
	p.CFrame = O * cf
	p.Color = col or C.white
	p.Material = mat or M.Concrete
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if o.nc then p.CanCollide = false; p.CanTouch = false end
	if o.nq then p.CanQuery = false end
	if o.tr then p.Transparency = o.tr end
	if o.ref then p.Reflectance = o.ref end
	if o.noshadow or (size.X < .4 and size.Y < .4 and size.Z < .4) then p.CastShadow = false end
	if o.name then p.Name = o.name end
	p.Parent = parent or cur
	made = made + 1
	if made % CONFIG.YieldEvery == 0 then task.wait() end
	return p
end

-- kutu: cf cercevesinde min/max koordinatlarla (iki kutu ancak yuzeyleri ortak olursa temas eder)
local function B(par, cf, x0, x1, y0, y1, z0, z1, col, mat, o)
	return mk(V(x1 - x0, y1 - y0, z1 - z0), cf * CF((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), col, mat, o, par)
end
-- silindir: eksen "x" / "y" / "z"; (cx, cy, cz) eksenin baslangic noktasi, len eksen boyunca uzunluk, d cap
local CYLROT = { x = CF(), y = ANG(0, 0, PI / 2), z = ANG(0, PI / 2, 0) }
local function CY(par, cf, axis, cx, cy, cz, len, d, col, mat, o)
	o = o or {}
	o.shape = "Cyl"
	local c
	if axis == "x" then c = CF(cx + len / 2, cy, cz)
	elseif axis == "y" then c = CF(cx, cy + len / 2, cz)
	else c = CF(cx, cy, cz + len / 2) end
	return mk(V(len, d, d), cf * c * CYLROT[axis], col, mat, o, par)
end
-- kure (merkez + cap)
local function BALL(par, cf, x, y, z, d, col, mat, o)
	o = o or {}
	o.shape = "Ball"
	return mk(V(d, d, d), cf * CF(x, y, z), col, mat, o, par)
end
-- egik kutu (merkez, boyut, ek donus)
local function BR(par, cf, x, y, z, sx, sy, sz, rot, col, mat, o)
	return mk(V(sx, sy, sz), cf * CF(x, y, z) * rot, col, mat, o, par)
end

-- pah kirilmis (sekizgen) dikey prizma: 1 orta kutu + 2 yan serit + 4 kama (kenarlar ic ice gecmez)
local function CHB(par, cf, x0, x1, y0, y1, z0, z1, c, col, mat, o)
	c = math.min(c, (x1 - x0) / 2 - .002, (z1 - z0) / 2 - .002)
	local function oo() local t = {} if o then for k2, v in pairs(o) do t[k2] = v end end return t end
	B(par, cf, x0 + c, x1 - c, y0, y1, z0, z1, col, mat, oo())
	B(par, cf, x0, x0 + c, y0, y1, z0 + c, z1 - c, col, mat, oo())
	B(par, cf, x1 - c, x1, y0, y1, z0 + c, z1 - c, col, mat, oo())
	local ym = (y0 + y1) / 2
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			local px = ((sx < 0) and x0 or x1) - sx * c
			local pz = ((sz < 0) and z0 or z1) - sz * c
			local t = oo(); t.shape = "Wedge"
			mk(V(y1 - y0, c, c), cf * CFrame.fromMatrix(V(px + sx * c / 2, ym, pz + sz * c / 2), V(0, sx * sz, 0), V(sx, 0, 0), V(0, 0, -sz)), col, mat, t, par)
		end
	end
end
-- dik ucgen kama: dik kose (x0, y0) duzleminde (cf'nin XY duzlemi), kalinlik z0..z1; dx, dy yon isaretleri
local function TRI(par, cf, x0, y0, w, h, z0, z1, col, mat, o)
	-- dik kose (x0,y0); yatay kenar x0 -> x0 + w, dikey kenar y0 -> y0 + h (w, h isaretli olabilir)
	local sx, sy = (w >= 0) and 1 or -1, (h >= 0) and 1 or -1
	local t = {} if o then for k2, v in pairs(o) do t[k2] = v end end
	t.shape = "Wedge"
	-- kama yerel: dik kose (-Y, +Z). Yerel +Y -> dunya (0, sy, 0) yonu; yerel -Z -> (sx, 0, 0)
	local vY = V(0, sy, 0)
	local vZ = V(-sx, 0, 0)
	local vX = vY:Cross(vZ)
	local ah, aw = math.abs(h), math.abs(w)
	local cx, cy = x0 + w / 2, y0 + h / 2
	return mk(V(z1 - z0, ah, aw), cf * CFrame.fromMatrix(V(cx, cy, (z0 + z1) / 2), vX, vY, vZ), col, mat, t, par)
end

local function model(name, parent)
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent or cur
	return m
end

-- zemin uzerinde yerlesim: x, z (harita), yaw derece. Objeler -Z yonune "bakar".
local function at(x, z, yaw, y)
	return CF(x, y or 0, z) * ANG(0, RAD(yaw or 0), 0)
end

local function tag(inst, name) CollectionService:AddTag(inst, name) end

-- =====================================================================================================
-- YARDIMCILAR: deterministik rastgele (Studio ile ayni sonuc), ada paleti, yatay ucgen prizma (2 kama),
-- cokgen islemleri, yonlu kutu (OBB) carpisma kaydi, 1 studluk doluluk izgarasi
-- =====================================================================================================
CAVESHELL = {}
local function lcg(seed)
	local s = (seed or 1) % 2147483647
	if s <= 0 then s = s + 2147483646 end
	return function(a, b)
		s = (s * 16807) % 2147483647
		local u = (s - 1) / 2147483646
		if a == nil then return u end
		return a + (b - a) * u
	end
end
-- uzun hesap dongulerinde ara ara bekle (betik zaman asimina ugramasin)
local YC = 0
local function breathe(n)
	YC = YC + (n or 1)
	if YC >= 30000 then YC = 0; task.wait() end
end
local function irand(r, a, b) return math.min(b, a + math.floor(r() * (b - a + 1))) end

-- ada paleti (orman yesilleri, kabuk, kaya, kum)
local I = {
	grass = rgb(84, 140, 58), grassD = rgb(64, 118, 46), grassL = rgb(110, 162, 70),
	sand = rgb(218, 196, 150), sandW = rgb(196, 174, 130), sandD = rgb(176, 154, 112),
	sea = rgb(40, 120, 140), seaD = rgb(20, 60, 78), seabed = rgb(150, 136, 104),
	dirt = rgb(128, 98, 66), dirtL = rgb(150, 118, 82), dirtD = rgb(104, 78, 52), gravel = rgb(140, 132, 118),
	rockA = rgb(122, 120, 116), rockB = rgb(104, 102, 98), rockC = rgb(138, 134, 126), rockD = rgb(88, 86, 84), rockM = rgb(96, 108, 84),
	bark = rgb(84, 58, 40), barkD = rgb(66, 46, 32), barkL = rgb(104, 74, 50),
	leaf = { rgb(46, 116, 62), rgb(38, 102, 54), rgb(58, 132, 70), rgb(34, 92, 48), rgb(70, 142, 76) },
	pine = { rgb(30, 84, 52), rgb(26, 74, 46), rgb(38, 96, 58), rgb(22, 66, 42) },
	log = rgb(136, 96, 62), logD = rgb(112, 78, 50), logL = rgb(158, 116, 76), chink = rgb(196, 182, 156),
	plank = rgb(150, 110, 72), plankD = rgb(118, 84, 54), roof = rgb(128, 80, 54), roofD = rgb(104, 64, 44),
	stone = rgb(128, 124, 118), stoneD = rgb(100, 96, 92), canvas = rgb(206, 192, 158), canvasG = rgb(104, 118, 82),
	canvasO = rgb(184, 112, 62), canvasB = rgb(70, 96, 118), iron = rgb(46, 46, 50), ironL = rgb(84, 84, 90),
	glow = rgb(255, 196, 120), fire = rgb(255, 140, 40), fireY = rgb(255, 210, 90), ember = rgb(220, 70, 30),
	busY = rgb(214, 170, 60), busG = rgb(70, 98, 72), busC = rgb(232, 224, 200), tire = rgb(34, 34, 36),
	glass = rgb(176, 204, 214),
}

-- yatay ucgen (a, b, c: Vector2 x,z) -> y0..y1 kalinlikta iki dik ucgen kama; yuzeyler yalnizca temas eder
local function triPrism(par, a, b, c, y0, y1, col, mat, o)
	local pts = { a, b, c }
	-- en uzun kenar ab olacak sekilde sirala
	local best, bi = -1, 1
	for i = 1, 3 do
		local p, q = pts[i], pts[i % 3 + 1]
		local L = (q - p).Magnitude
		if L > best then best, bi = L, i end
	end
	local A, Bp, Cp = pts[bi], pts[bi % 3 + 1], pts[(bi + 1) % 3 + 1]
	local ab = Bp - A
	local t = (Cp - A):Dot(ab) / ab:Dot(ab)
	local D = A + ab * t
	local h = (Cp - D).Magnitude
	if h < 1e-3 then return end
	local ym = (y0 + y1) / 2
	for _, E in ipairs({ A, Bp }) do
		local leg = (E - D).Magnitude
		if leg > 1e-3 then
			local uE = (E - D) / leg
			local uC = (Cp - D) / h
			local Y3 = V(uC.X, 0, uC.Y)
			local Z3 = V(-uE.X, 0, -uE.Y)
			local X3 = Y3:Cross(Z3)
			local ctr = D + (E - D) / 2 + (Cp - D) / 2
			local oo = {} if o then for k2, v in pairs(o) do oo[k2] = v end end
			oo.shape = "Wedge"
			mk(V(y1 - y0, h, leg), CFrame.fromMatrix(V(ctr.X, ym, ctr.Y), X3, Y3, Z3), col, mat, oo, par)
		end
	end
end

-- cokgen yardimcilari (Vector2 listesi)
local function polyArea(P)
	local s = 0
	for i = 1, #P do local p, q = P[i], P[i % #P + 1]; s = s + (p.X * q.Y - q.X * p.Y) end
	return s / 2
end
local function pointInPoly(P, x, z)
	local inside = false
	local j = #P
	for i = 1, #P do
		local a, b = P[i], P[j]
		if ((a.Y > z) ~= (b.Y > z)) and (x < (b.X - a.X) * (z - a.Y) / (b.Y - a.Y) + a.X) then inside = not inside end
		j = i
	end
	return inside
end
local function distToPoly(P, x, z)
	local best = 1e9
	local p0 = Vector2.new(x, z)
	for i = 1, #P do
		local a, b = P[i], P[i % #P + 1]
		local ab = b - a
		local t = math.clamp((p0 - a):Dot(ab) / ab:Dot(ab), 0, 1)
		local d = (p0 - (a + ab * t)).Magnitude
		if d < best then best = d end
	end
	return best
end
-- kulak kirpma ucgenleme (saat yonu tersine cokgen)
local function triangulate(P)
	local idx = {}
	for i = 1, #P do idx[i] = i end
	local tris = {}
	local function cross(o, a, b) return (a.X - o.X) * (b.Y - o.Y) - (a.Y - o.Y) * (b.X - o.X) end
	local guard = 0
	while #idx > 3 and guard < 5000 do
		guard = guard + 1
		local found = false
		for i = 1, #idx do
			local ia, ib, ic = idx[(i - 2) % #idx + 1], idx[i], idx[i % #idx + 1]
			local a, b, c = P[ia], P[ib], P[ic]
			if cross(a, b, c) > 1e-6 then
				local ok = true
				for _, j in ipairs(idx) do
					if j ~= ia and j ~= ib and j ~= ic then
						local p = P[j]
						if cross(a, b, p) >= 0 and cross(b, c, p) >= 0 and cross(c, a, p) >= 0 then ok = false break end
					end
				end
				if ok then
					table.insert(tris, { a, b, c })
					table.remove(idx, i)
					found = true
					break
				end
			end
		end
		if not found then break end
	end
	if #idx == 3 then table.insert(tris, { P[idx[1]], P[idx[2]], P[idx[3]] }) end
	return tris
end
-- ice dogru oteleme (saat yonu tersine cokgen; d > 0 iceri)
local function insetPoly(P, d)
	local out = {}
	local n = #P
	for i = 1, n do
		local a, b, c = P[(i - 2) % n + 1], P[i], P[i % n + 1]
		local e1, e2 = (b - a).Unit, (c - b).Unit
		local n1, n2 = Vector2.new(-e1.Y, e1.X), Vector2.new(-e2.Y, e2.X) -- CCW icin sol = ic
		local m = n1 + n2
		local k = d / math.max(.3, (1 + n1:Dot(n2)) / 2 * 2) * 2
		out[i] = b + m.Unit * (d / math.max(.35, math.sqrt((1 + n1:Dot(n2)) / 2)))
	end
	return out
end

-- yonlu kutu kaydi (SAT) + uzamsal izgara: bitkiler / dallar / yapraklar ic ice girmeden yerlesir
local function obbOf(cf, size)
	return { c = cf.Position, u = { cf.RightVector, cf.UpVector, -cf.LookVector }, e = { size.X / 2, size.Y / 2, size.Z / 2 }, r = size.Magnitude / 2 }
end
local function obbPen(A, Bb)
	local T = Bb.c - A.c
	local best = 1e9
	local function test(L)
		local m = L.Magnitude
		if m < 1e-5 then return true end
		L = L / m
		local ra = A.e[1] * math.abs(A.u[1]:Dot(L)) + A.e[2] * math.abs(A.u[2]:Dot(L)) + A.e[3] * math.abs(A.u[3]:Dot(L))
		local rb = Bb.e[1] * math.abs(Bb.u[1]:Dot(L)) + Bb.e[2] * math.abs(Bb.u[2]:Dot(L)) + Bb.e[3] * math.abs(Bb.u[3]:Dot(L))
		local p = ra + rb - math.abs(T:Dot(L))
		if p < best then best = p end
		return p > 0
	end
	for i = 1, 3 do if not test(A.u[i]) then return best end end
	for i = 1, 3 do if not test(Bb.u[i]) then return best end end
	for i = 1, 3 do for j = 1, 3 do if not test(A.u[i]:Cross(Bb.u[j])) then return best end end end
	return best
end
local function newReg(cell)
	local R = { cell = cell or 4, g = {} }
	local function key(ix, iy, iz) return ix * 73856093 + iy * 19349663 + iz * 83492791 end
	function R.cells(o, fn)
		local c, r, s = o.c, o.r, R.cell
		for ix = math.floor((c.X - r) / s), math.floor((c.X + r) / s) do
			for iy = math.floor((c.Y - r) / s), math.floor((c.Y + r) / s) do
				for iz = math.floor((c.Z - r) / s), math.floor((c.Z + r) / s) do
					if fn(key(ix, iy, iz)) then return true end
				end
			end
		end
		return false
	end
	function R.free(o, tol)
		local seen = {}
		return not R.cells(o, function(k)
			local l = R.g[k]
			if l then
				for _, q in ipairs(l) do
					if not seen[q] then
						seen[q] = true
						if (q.c - o.c).Magnitude < q.r + o.r and obbPen(o, q) > (tol or .0005) then return true end
					end
				end
			end
			return false
		end)
	end
	function R.add(o)
		R.cells(o, function(k)
			local l = R.g[k]
			if not l then l = {}; R.g[k] = l end
			table.insert(l, o)
			return false
		end)
	end
	return R
end

local GREG = newReg(4)
local function regBox(cf, size) GREG.add(obbOf(cf, size)) end

-- 1 studluk doluluk izgarasi (bitki / patika / yerlesim icin): 0 bos, >0 dolu
local GX0, GZ0, GX1, GZ1 = -250, -235, 250, 235
local GW, GHt = GX1 - GX0, GZ1 - GZ0
local OCC = {}
local function gidx(ix, iz) return iz * GW + ix end
local function occAt(x, z)
	local ix, iz = math.floor(x - GX0), math.floor(z - GZ0)
	if ix < 0 or iz < 0 or ix >= GW or iz >= GHt then return 9 end
	return OCC[gidx(ix, iz)] or 0
end
local function occSet(x, z, v)
	local ix, iz = math.floor(x - GX0), math.floor(z - GZ0)
	if ix < 0 or iz < 0 or ix >= GW or iz >= GHt then return end
	local k = gidx(ix, iz)
	if (OCC[k] or 0) < v then OCC[k] = v end
end
-- dondurulmus dikdortgeni izgaraya isle (cx, cz merkez, w x d, yaw derece, pad)
local function occRect(cx, cz, w, d, yaw, v, pad)
	pad = pad or 0
	local a = RAD(yaw or 0)
	local ca, sa = math.cos(a), math.sin(a)
	local hw, hd = w / 2 + pad, d / 2 + pad
	local R = math.sqrt(hw * hw + hd * hd)
	for x = math.floor(cx - R), math.ceil(cx + R) do
		for z = math.floor(cz - R), math.ceil(cz + R) do
			local dx, dz = x + .5 - cx, z + .5 - cz
			-- yerel: x' = dx*cos + dz*(-sin)?  Roblox yaw: yerel X -> (cos, 0, -sin), yerel Z -> (sin, 0, cos)
			local lx = dx * ca - dz * sa
			local lz = dx * sa + dz * ca
			if math.abs(lx) <= hw and math.abs(lz) <= hd then occSet(x + .5, z + .5, v) end
		end
	end
end
local function occCircle(cx, cz, r, v)
	occSet(cx, cz, v)
	for x = math.floor(cx - r), math.ceil(cx + r) do
		for z = math.floor(cz - r), math.ceil(cz + r) do
			local dx, dz = x + .5 - cx, z + .5 - cz
			if dx * dx + dz * dz <= r * r then occSet(x + .5, z + .5, v) end
		end
	end
end
local function occFreeCircle(cx, cz, r, maxv)
	for x = math.floor(cx - r), math.ceil(cx + r) do
		for z = math.floor(cz - r), math.ceil(cz + r) do
			local dx, dz = x + .5 - cx, z + .5 - cz
			if dx * dx + dz * dz <= r * r and occAt(x + .5, z + .5) > (maxv or 0) then return false end
		end
	end
	return true
end

local function addLight(part, face, range, bright, col, angle)
	if not CONFIG.Lights or not part then return end
	local l
	if face then
		l = Instance.new("SurfaceLight")
		l.Face = face
		l.Angle = angle or 120
	else
		l = Instance.new("PointLight")
	end
	l.Range = range or 14
	l.Brightness = bright or .8
	l.Color = col or Color3.fromRGB(255, 220, 170)
	l.Shadows = false
	l.Parent = part
	NLIGHT = NLIGHT + 1
	return l
end

-- kare tabanli piramit: 4 kose kamasi (CornerWedgePart, tepe yerel (+X, +Y, -Z) kosesinde). cf: taban merkezi,
-- ax/az: yari taban, h: yukseklik. Sivri tepe tam (0, h, 0) noktasinda bulusur.
local CWQ = { { 1, 1, PI / 2, true }, { 1, -1, PI, false }, { -1, -1, -PI / 2, true }, { -1, 1, 0, false } }
local function cwPyramid(par, cf, ax, az, h, col, mat, o)
	local parts = {}
	for _, q in ipairs(CWQ) do
		local t = {} if o then for k2, v in pairs(o) do t[k2] = v end end
		t.shape = "Corner"
		local size = q[4] and V(az, h, ax) or V(ax, h, az)
		table.insert(parts, mk(size, cf * CF(q[1] * ax / 2, h / 2, q[2] * az / 2) * ANG(0, q[3], 0), col, mat, t, par))
	end
	return parts
end

-- =====================================================================================================
-- ARAZI: deniz (su yuzeyi + sig kiyi rafi + deniz tabani), yamuk ada (kumsal + cim, ucgen kama prizmalar),
-- ust uste dikdortgenlerden kademeli dag / tepeler (voksel izgara, acgozlu birlestirme) ve dagin icinde magara
-- =====================================================================================================
local TER = Instance.new("Folder")
TER.Name = "Terrain"
TER.Parent = MAP
cur = TER

-- deterministik deger gurultusu
local function hash2(ix, iz, seed)
	local n = (ix * 374761393 + iz * 668265263 + (seed or 0) * 982451653) % 2147483647
	n = (n * 1103515245 + 12345) % 2147483648
	return (n % 100000) / 100000
end
local function vnoise(x, z, seed)
	local ix, iz = math.floor(x), math.floor(z)
	local fx, fz = x - ix, z - iz
	local function sm(t) return t * t * (3 - 2 * t) end
	local a, b = hash2(ix, iz, seed), hash2(ix + 1, iz, seed)
	local c, d = hash2(ix, iz + 1, seed), hash2(ix + 1, iz + 1, seed)
	local u, v = sm(fx), sm(fz)
	return (a + (b - a) * u) + ((c + (d - c) * u) - (a + (b - a) * u)) * v
end

-- ---------------------------------------------------------------- ada sekli (saat yonu tersine; guney genis, kuzey dar)
local V2 = Vector2.new
local OUTER = {
	V2(-205, -200), V2(-120, -214), V2(-20, -221), V2(80, -212), V2(170, -196), V2(221, -150),
	V2(234, -60), V2(228, 40), V2(206, 120), V2(170, 184), V2(100, 209), V2(20, 217), V2(-60, 205),
	V2(-130, 178), V2(-176, 120), V2(-201, 40), V2(-224, -60), V2(-231, -140),
}
local GRASS = insetPoly(OUTER, 13)
local SHELF = insetPoly(OUTER, -34)

-- ---------------------------------------------------------------- deniz
do
	local sea = model("Sea", TER)
	for _, q in ipairs({ { -700, -700 }, { 700, -700 }, { -700, 700 }, { 700, 700 } }) do
		local w = B(sea, CF(), q[1] - 700, q[1] + 700, -1.45, -1.25, q[2] - 700, q[2] + 700, I.sea, M.Glass,
			{ nc = true, nq = true, tr = .32, ref = .08, name = "Water", noshadow = true })
		w:SetAttribute("Unbreakable", true)
		B(sea, CF(), q[1] - 700, q[1] + 700, -24, -22, q[2] - 700, q[2] + 700, I.seaD, M.Sand, { name = "Seabed", noshadow = true })
	end
	-- sig kiyi rafi (su altinda acik renk kum): adanin cevresinde
	for _, t in ipairs(triangulate(SHELF)) do triPrism(sea, t[1], t[2], t[3], -7.5, -6.5, I.seabed, M.Sand, { noshadow = true }) end
end

-- ---------------------------------------------------------------- ada zemini: kumsal (dis) + cim (ic, kumun ustunde)
do
	local gm = model("Ground", TER)
	for _, t in ipairs(triangulate(OUTER)) do triPrism(gm, t[1], t[2], t[3], -1.25, -.4, I.sand, M.Sand, { name = "Beach" }) end
end

-- ---------------------------------------------------------------- ENGEBELI CIM ARAZI (Delaunay ucgen ag, 3B kama ciftleri)
-- duz alanlar (yapilar bunlarin ustune oturur): { ad, x, z, ic yaricap (tam duz), dis yaricap (gecis) }
local function segDist(px, pz, ax, az, bx, bz)
	local abx, abz = bx - ax, bz - az
	local t = math.clamp(((px - ax) * abx + (pz - az) * abz) / (abx * abx + abz * abz), 0, 1)
	local dx, dz = px - (ax + abx * t), pz - (az + abz * t)
	return math.sqrt(dx * dx + dz * dz)
end
local FLATS = {
	{ "camp", -10, -25, 36, 48 }, { "tents", -115, -105, 42, 53 }, { "pav", 50, -40, 34, 46, "camp" },
	{ "cab1", -95, 30, 30, 42 }, { "cab2", -120, 95, 27, 39 }, { "cab3", -55, 118, 31, 43 }, { "cab4", 10, 100, 29, 41 },
	{ "out1", -75, 72, 9, 18 }, { "cave", 106, 98, 40, 50 }, { "caveM", 70, 88, 12, 22, "cave" }, { "caveA", 146, 108, 8, 16, "cave" },
	{ "look", -150, 66, 8, 16 }, { "depot", 15, -168, 12, 21 }, { "picnic", 156, -48, 11, 18 },
}
-- kulubeler (x, z, yaw): on yuzleri patikaya bakar
local CABINS = { { -95, 30, -55 }, { -120, 95, -45 }, { -55, 118, -15 }, { 10, 100, 10 } }
-- kulube olculeri (genislik, derinlik): hepsi farkli
local CABSZ = { { 30, 22 }, { 26, 18 }, { 32, 22 }, { 28, 20 } }
local function cabinFront(i, d)
	local c = CABINS[i]
	local a = math.rad(c[3])
	return { c[1] - math.sin(a) * d, c[2] - math.cos(a) * d }
end
-- PATIKALAR: kontrol noktalari (genislik, noktalar...). Gercek iz bunlarin etrafinda zikzak cizer.
local PATHS = {
	{ 6, { 13, -160 }, { 9, -148 }, { 4, -132 }, { -2, -104 }, { -6, -80 }, { -8, -62 } },
	{ 5, { -36, -10 }, { -58, 4 }, cabinFront(1, CABSZ[1][2] / 2 + 16), cabinFront(1, CABSZ[1][2] / 2 + 8.6) },
	{ 4.5, { -60, 6 }, { -66, 26 }, { -72, 46 }, { -90, 66 }, cabinFront(2, CABSZ[2][2] / 2 + 16), cabinFront(2, CABSZ[2][2] / 2 + 8.6) },
	{ 3.4, { -72, 46 }, { -76, 58 }, { -75, 64 } },
	{ 5, { -32, 8 }, { -40, 34 }, { -45, 60 }, cabinFront(3, CABSZ[3][2] / 2 + 16), cabinFront(3, CABSZ[3][2] / 2 + 8.6) },
	{ 5, { -2, 10 }, { 1, 32 }, { 4, 55 }, cabinFront(4, CABSZ[4][2] / 2 + 16), cabinFront(4, CABSZ[4][2] / 2 + 8.6) },
	{ 4.5, cabinFront(3, CABSZ[3][2] / 2 + 16), { -32, 92 }, { -14, 86 }, cabinFront(4, CABSZ[4][2] / 2 + 16) },
	{ 5, { -38, -50 }, { -60, -68 }, { -80, -84 }, { -91, -90 } },
	{ 5, { 16, -4 }, { 30, 18 }, { 44, 36 }, { 52, 50 }, { 54, 66 }, { 54, 78 }, { 58.5, 84.2 }, { 63.0, 85.7 } },
	{ 3.4, { -90, 66 }, { -118, 64 }, { -134, 63 }, { -145, 66 } },
}
-- kampa bagli patikalarin uclarini acikligin icine uzat (bosluk kalmasin)
do
	local CX, CZ = -10, -25
	local function inward(p, atStart)
		local q = atStart and p[2] or p[#p]
		local dx, dz = q[1] - CX, q[2] - CZ
		local dd = math.sqrt(dx * dx + dz * dz)
		if dd < 40 then
			local np = { CX + dx / dd * 23, CZ + dz / dd * 23 }
			if atStart then table.insert(p, 2, np) else table.insert(p, np) end
		end
	end
	for _, p in ipairs(PATHS) do
		inward(p, true)
		inward(p, false)
	end
end
local function pathDist(x, z)
	local best = 1e9
	for _, p in ipairs(PATHS) do
		for i = 2, #p - 1 do best = math.min(best, segDist(x, z, p[i][1], p[i][2], p[i + 1][1], p[i + 1][2])) end
	end
	return best
end
local FLAT = {}
-- sirtlar (dev tepecik + kaya duvarlari): haritayi bolgelere ayirir, aralarinda gecitler
local RIDGES = {
	{ { -228, -22 }, { -185, -38 }, { -150, -50 }, { -128, -58 } },
	{ { -78, -150 }, { -52, -172 }, { -22, -190 } },
	{ { 44, -92 }, { 90, -84 }, { 138, -98 }, { 186, -112 }, { 214, -126 } },
	{ { 112, 24 }, { 150, -2 }, { 196, -22 }, { 226, -30 } },
	{ { -12, 168 }, { -52, 186 }, { -96, 176 }, { -138, 150 } },
	{ { -168, 40 }, { -186, 82 }, { -168, 116 } },
	{ { -40, 62 }, { -10, 50 }, { 25, 58 }, { 48, 48 }, { 80, 30 }, { 100, 10 } },
	{ { -190, -100 }, { -176, -150 }, { -150, -178 } },
}
local function ridgeDist(x, z)
	local best = 1e9
	for _, r in ipairs(RIDGES) do
		for i = 1, #r - 1 do best = math.min(best, segDist(x, z, r[i][1], r[i][2], r[i + 1][1], r[i + 1][2])) end
	end
	return best
end
local function sstep(a, b, x) local t = math.clamp((x - a) / (b - a), 0, 1) return t * t * (3 - 2 * t) end
local function Hraw(x, z)
	local d = distToPoly(GRASS, x, z)
	if not pointInPoly(GRASS, x, z) then return 0 end
	local ramp = sstep(0, 38, d)
	local n = (vnoise(x / 58, z / 58, 1) - .5) * 15 + (vnoise(x / 23, z / 23, 2) - .5) * 5 + (vnoise(x / 9, z / 9, 5) - .5) * .9
	local h = 4.5 + n
	local rd = ridgeDist(x, z)
	local pd = pathDist(x, z)
	h = h + 12 * math.exp(-(rd / 20) ^ 2) * (1 - .7 * math.exp(-(pd / 12) ^ 2))
	local md = math.sqrt(((x - 135) / 86) ^ 2 + ((z - 118) / 72) ^ 2)
	if md < 1 then h = h + 9 * (1 - md * md) end
	return math.max(.3, h) * ramp
end
for _, f in ipairs(FLATS) do
	local h = f[6] and FLAT[f[6]].h or (math.floor(Hraw(f[2], f[3]) * 2 + .5) / 2)
	FLAT[f[1]] = { x = f[2], z = f[3], r0 = f[4], r1 = f[5], h = h }
end
local function H(x, z)
	local h = Hraw(x, z)
	-- duz alanlar: etkisi zayiftan gucluye uygulanir (ic yaricap icindeki alan tam duz kalir; komsu gecisler bozmaz)
	local ws = {}
	for _, fl in ipairs(FLATS) do
		local f = FLAT[fl[1]]
		local d = math.sqrt((x - f.x) ^ 2 + (z - f.z) ^ 2)
		if d < f.r1 then table.insert(ws, { 1 - sstep(f.r0, f.r1, d), f.h }) end
	end
	table.sort(ws, function(a, b) if a[1] ~= b[1] then return a[1] < b[1] end return a[2] < b[2] end)
	for _, q in ipairs(ws) do h = h + (q[2] - h) * q[1] end
	if not pointInPoly(GRASS, x, z) then return -.35 end
	local d = distToPoly(GRASS, x, z)
	h = h - .35 * (1 - sstep(0, 8, d))
	return h
end

-- ucgen ag: sinir noktalari + ic izgara -> Bowyer-Watson
local MESH = {}
do
	local STEP = 9
	local pts = {}
	local n = #GRASS
	for i = 1, n do
		local a, b = GRASS[i], GRASS[i % n + 1]
		local L = (b - a).Magnitude
		local k = math.max(1, math.floor(L / STEP + .5))
		for j = 0, k - 1 do table.insert(pts, a + (b - a) * (j / k)) end
	end
	local IN = insetPoly(GRASS, STEP * .55)
	local fj = lcg(777)
	for _, fl in ipairs(FLATS) do
		local f = FLAT[fl[1]]
		for _, rr in ipairs({ f.r0, f.r0 + (f.r1 - f.r0) * .5, f.r0 * .55 }) do
			local k = math.floor(2 * PI * rr / STEP)
			for j = 0, k - 1 do
				local a = j / k * 2 * PI
				local r2 = rr - fj(.05, .45)
				local p = Vector2.new(f.x + math.cos(a + fj(-.02, .02)) * r2, f.z + math.sin(a + fj(-.02, .02)) * r2)
				if pointInPoly(IN, p.X, p.Y) then table.insert(pts, p) end
			end
		end
	end
	-- cok yakin noktalari ele
	local jr = lcg(4242)
	for x = -250, 250, STEP do
		breathe(60)
		for z = -240, 240, STEP do
			local px, pz = x + jr(-2.2, 2.2), z + jr(-2.2, 2.2)
			if pointInPoly(IN, px, pz) then table.insert(pts, Vector2.new(px, pz)) end
		end
	end
	-- duz alan sinirlarina ek nokta halkalari (gecis temiz olsun)
	local keep, grid = {}, {}
	for _, p in ipairs(pts) do
		local gx, gz = math.floor(p.X / 4), math.floor(p.Y / 4)
		local ok = true
		for dx = -1, 1 do for dz = -1, 1 do
			local l = grid[(gx + dx) * 1000 + (gz + dz)]
			if l then for _, q in ipairs(l) do if (q - p).Magnitude < 4.2 then ok = false end end end
		end end
		if ok then
			table.insert(keep, p)
			local kk = gx * 1000 + gz
			grid[kk] = grid[kk] or {}
			table.insert(grid[kk], p)
		end
	end
	pts = keep
	local P = { Vector2.new(-3000, -3000), Vector2.new(3000, -3000), Vector2.new(0, 3000) }
	local tris = {}
	local function circ(a, b, c)
		local ax, ay, bx, by, cx, cy = P[a].X, P[a].Y, P[b].X, P[b].Y, P[c].X, P[c].Y
		local d = 2 * (ax * (by - cy) + bx * (cy - ay) + cx * (ay - by))
		local ux = ((ax * ax + ay * ay) * (by - cy) + (bx * bx + by * by) * (cy - ay) + (cx * cx + cy * cy) * (ay - by)) / d
		local uy = ((ax * ax + ay * ay) * (cx - bx) + (bx * bx + by * by) * (ax - cx) + (cx * cx + cy * cy) * (bx - ax)) / d
		return { a, b, c, ux, uy, (ax - ux) ^ 2 + (ay - uy) ^ 2 }
	end
	table.insert(tris, circ(1, 2, 3))
	for _, p in ipairs(pts) do
		breathe(#tris)
		table.insert(P, p)
		local pi = #P
		local bad, keepT = {}, {}
		for _, t in ipairs(tris) do
			if (p.X - t[4]) ^ 2 + (p.Y - t[5]) ^ 2 < t[6] then table.insert(bad, t) else table.insert(keepT, t) end
		end
		local ecount = {}
		local function ek(a, b) if a < b then return a * 100000 + b end return b * 100000 + a end
		for _, t in ipairs(bad) do
			for _, e in ipairs({ { t[1], t[2] }, { t[2], t[3] }, { t[3], t[1] } }) do
				local k = ek(e[1], e[2])
				ecount[k] = (ecount[k] or 0) + 1
			end
		end
		tris = keepT
		for _, t in ipairs(bad) do
			for _, e in ipairs({ { t[1], t[2] }, { t[2], t[3] }, { t[3], t[1] } }) do
				if ecount[ek(e[1], e[2])] == 1 then table.insert(tris, circ(e[1], e[2], pi)) end
			end
		end
	end
	local HP = {}
	for i = 4, #P do HP[i] = H(P[i].X, P[i].Y) end
	-- yumusatma: iki tur komsu ortalamasi (duz alanlarin ic bolgesi ve kiyi siniri sabit)
	do
		local nb = {}
		for _, t in ipairs(tris) do
			if t[1] > 3 and t[2] > 3 and t[3] > 3 then
				for _, e in ipairs({ { t[1], t[2] }, { t[2], t[3] }, { t[3], t[1] } }) do
					nb[e[1]] = nb[e[1]] or {}
					nb[e[1]][e[2]] = true
					nb[e[2]] = nb[e[2]] or {}
					nb[e[2]][e[1]] = true
				end
			end
		end
		local IN2 = insetPoly(GRASS, 6)
		local fixed = {}
		for i = 4, #P do
			local p = P[i]
			local fx = not pointInPoly(IN2, p.X, p.Y)
			for _, f in pairs(FLAT) do
				if (p.X - f.x) ^ 2 + (p.Y - f.z) ^ 2 < (f.r0 + .3 * (f.r1 - f.r0)) ^ 2 then fx = true end
			end
			fixed[i] = fx
		end
		for it = 1, 2 do
			local nh = {}
			for i = 4, #P do
				if not fixed[i] and nb[i] then
					local sum, n = 0, 0
					for j in pairs(nb[i]) do sum = sum + HP[j]; n = n + 1 end
					nh[i] = HP[i] * .45 + (sum / n) * .55
				end
			end
			for i, v in pairs(nh) do HP[i] = v end
		end
	end
	for _, t in ipairs(tris) do
		if t[1] > 3 and t[2] > 3 and t[3] > 3 then
			local a, b, c = P[t[1]], P[t[2]], P[t[3]]
			local cx, cz = (a.X + b.X + c.X) / 3, (a.Y + b.Y + c.Y) / 3
			if pointInPoly(GRASS, cx, cz) then
				table.insert(MESH, { V(a.X, HP[t[1]], a.Y), V(b.X, HP[t[2]], b.Y), V(c.X, HP[t[3]], c.Y) })
			end
		end
	end
end
-- 3B ucgen -> iki kama; kalinlik yuzeyin altina dogru (normal boyunca)
local function tri3(par, a, b, c, th, col, mat, o)
	local ab, ac, bc = b - a, c - a, c - b
	local abd, acd, bcd = ab:Dot(ab), ac:Dot(ac), bc:Dot(bc)
	if abd > acd and abd > bcd then c, a = a, c
	elseif acd > bcd and acd > abd then a, b = b, a end
	ab, ac, bc = b - a, c - a, c - b
	local right = ac:Cross(ab)
	if right.Magnitude < 1e-6 then return end
	right = right.Unit
	local up = bc:Cross(right).Unit
	local back = bc.Unit
	local height = math.abs(ab:Dot(up))
	local nUp = (right.Y >= 0) and right or -right
	local off = -nUp * (th / 2)
	local function oo() local t = {} if o then for k2, v in pairs(o) do t[k2] = v end end t.shape = "Wedge" return t end
	local l1, l2 = math.abs(ab:Dot(back)), math.abs(ac:Dot(back))
	if l1 > .01 and height > .01 then mk(V(th, height, l1), CFrame.fromMatrix((a + b) / 2 + off, right, up, back), col, mat, oo(), par) end
	if l2 > .01 and height > .01 then mk(V(th, height, l2), CFrame.fromMatrix((a + c) / 2 + off, -right, up, -back), col, mat, oo(), par) end
end
local TRIB = {}
do
	local gm = model("Hills", TER)
	local GC = { I.grass, I.grassD, I.grassL, rgb(92, 146, 62), rgb(76, 132, 54) }
	for i, t in ipairs(MESH) do
		breathe(4)
		local cx, cz = (t[1].X + t[2].X + t[3].X) / 3, (t[1].Z + t[2].Z + t[3].Z) / 3
		local nv = vnoise(cx / 30, cz / 30, 9)
		local col = GC[math.clamp(math.floor(nv * 5) + 1, 1, 5)]
		tri3(gm, t[1], t[2], t[3], 1.2, col, M.Grass, { name = "Ground" })
		-- arama izgarasi
		local x0, x1 = math.min(t[1].X, t[2].X, t[3].X), math.max(t[1].X, t[2].X, t[3].X)
		local z0, z1 = math.min(t[1].Z, t[2].Z, t[3].Z), math.max(t[1].Z, t[2].Z, t[3].Z)
		for gx = math.floor(x0 / 10), math.floor(x1 / 10) do
			for gz = math.floor(z0 / 10), math.floor(z1 / 10) do
				local k = gx * 1000 + gz
				TRIB[k] = TRIB[k] or {}
				table.insert(TRIB[k], i)
			end
		end
	end
end
-- ag yuzeyinin gercek yuksekligi (ucgen icinde dogrusal); ag disinda (kumsal) -0.4
local function groundY(x, z)
	local l = TRIB[math.floor(x / 10) * 1000 + math.floor(z / 10)]
	if l then
		for _, i in ipairs(l) do
			local t = MESH[i]
			local a, b, c = t[1], t[2], t[3]
			local d = (b.Z - c.Z) * (a.X - c.X) + (c.X - b.X) * (a.Z - c.Z)
			local w1 = ((b.Z - c.Z) * (x - c.X) + (c.X - b.X) * (z - c.Z)) / d
			local w2 = ((c.Z - a.Z) * (x - c.X) + (a.X - c.X) * (z - c.Z)) / d
			local w3 = 1 - w1 - w2
			if w1 >= -1e-6 and w2 >= -1e-6 and w3 >= -1e-6 then return w1 * a.Y + w2 * b.Y + w3 * c.Y end
		end
	end
	return -.4
end
-- ayak izinin en dusuk / en yuksek zemini
local function groundMin(x, z, r)
	local m = groundY(x, z)
	for _, o in ipairs({ { r, 0 }, { -r, 0 }, { 0, r }, { 0, -r }, { r * .7, r * .7 }, { -r * .7, r * .7 }, { r * .7, -r * .7 }, { -r * .7, -r * .7 } }) do
		m = math.min(m, groundY(x + o[1], z + o[2]))
	end
	return m
end
local function flatY(name) return FLAT[name].h end

-- =====================================================================================================
-- DEV KAYALAR: sirt duvarlari (haritayi bolgelere ayirir), kaya dagi (iri, egik, birbirine gecmis kutleler),
-- dagin icinde magara (bos hacim korunur; duvar + tavan kaya levhalari), daginik kaya kumeleri
-- (yalnizca kaya / tepe / magara parcalari birbirine gecebilir)
-- =====================================================================================================
local ROCKF = Instance.new("Folder")
ROCKF.Name = "Rocks"
ROCKF.Parent = TER
local RCOL = { I.rockA, I.rockB, I.rockC, I.rockD, rgb(116, 112, 104), rgb(130, 126, 118), rgb(98, 96, 92) }
local RMAT = { M.Slate, M.Rock, M.Slate, M.Basalt, M.Rock }
local rrk = lcg(31337)
local function rpick(t) return t[irand(rrk, 1, #t)] end
-- kirik kenarli (pahli) kaya kutlesi: govde + ust duz yuz + 4 egik kenar kamasi + 4 kose kamasi (tepe icte).
-- Yuzeyler yalniz temas eder; ust yuz istege bagli yosunlu. Sonuc: kup degil, asinmis dogal kaya silueti.
local ROCKLIST = {}
local function facetRock(par, cf, size, col, mat, o)
	o = o or {}
	local sx, sy, sz = size.X, size.Y, size.Z
	local c = math.clamp(o.c or math.min(sx, sz) * .2, .05, math.min(sx, sz) / 2 - .03)
	local ch = math.min(o.ch or c * .8, sy * .45)
	local tc = o.moss or col
	local tm = o.moss and M.Grass or mat
	local nm = o.name
	local body = mk(V(sx, sy - ch, sz), cf * CF(0, -ch / 2, 0), col, mat, { name = nm }, par)
	local yt = sy / 2 - ch / 2
	if sx - 2 * c > .02 and sz - 2 * c > .02 then mk(V(sx - 2 * c, ch, sz - 2 * c), cf * CF(0, yt, 0), tc, tm, { name = nm }, par) end
	local up = V(0, 1, 0)
	for _, d in ipairs({ V(1, 0, 0), V(-1, 0, 0), V(0, 0, 1), V(0, 0, -1) }) do
		local alongX = d.X ~= 0
		local L = alongX and (sz - 2 * c) or (sx - 2 * c)
		if L > .02 then
			local Zw = -d
			local Xw = up:Cross(Zw)
			local ctr = d * ((alongX and sx or sz) / 2 - c / 2) + up * yt
			mk(V(L, ch, c), cf * CFrame.fromMatrix(ctr, Xw, up, Zw), col, mat, { shape = "Wedge", name = nm }, par)
		end
	end
	for _, q in ipairs(CWQ) do
		mk(V(c, ch, c), cf * CF(q[1] * (sx / 2 - c / 2), yt, q[2] * (sz / 2 - c / 2)) * ANG(0, q[3], 0), col, mat, { shape = "Corner", name = nm }, par)
	end
	if not o.noguard then table.insert(ROCKLIST, { cf = cf, size = size }) end
	return body
end
local GIN6 = insetPoly(GRASS, 6)
-- duz alanlara (yapilar) ve patikalara kaya koyma
local function clearOK(x, z, rad, allowCave)
	for name, f in pairs(FLAT) do
		if not (allowCave and name:sub(1, 4) == "cave") then
			local d = math.sqrt((x - f.x) ^ 2 + (z - f.z) ^ 2)
			if d < f.r0 + rad + 3 then return false end
		end
	end
	return pathDist(x, z) > rad + 5
end
-- egik kaya kutlesi: taban (x, z) zemine gomulu; donuk; ust yuzune istege bagli yosun ortusu
local function rock(par, x, z, sx, sy, sz, yaw, tx, tz, sink, moss, col)
	local gy = groundMin(x, z, math.max(sx, sz) * .35)
	local cf = CF(x, gy - (sink or 2) + sy / 2, z) * ANG(0, yaw, 0) * ANG(tx or 0, 0, tz or 0)
	local p
	if par and par.Name == "Plants" then
		-- kucuk kaya: ust uste binmis 2-3 egik dikdortgen blok (pah / kama yok, kup gibi de durmaz)
		local c0 = col or rpick(RCOL)
		p = mk(V(sx, sy, sz), cf, c0, rpick(RMAT), nil, par)
		local nb = irand(rrk, 1, 2)
		for k = 1, nb do
			local f = rrk(.45, .7)
			local c2 = cf * CF(rrk(-.25, .25) * sx, sy * (.5 - f * .35), rrk(-.25, .25) * sz) * ANG(rrk(-.35, .35), rrk(0, 6.28), rrk(-.35, .35))
			mk(V(sx * f * rrk(.8, 1.1), sy * f, sz * f * rrk(.8, 1.1)), c2, c0:Lerp(rpick(RCOL), .5), rpick(RMAT), nil, par)
		end
		if moss then mk(V(sx * .6, .25, sz * .55), cf * CF(rrk(-.1, .1) * sx, sy / 2 + .125, rrk(-.1, .1) * sz), (rrk() < .5) and I.rockM or rgb(84, 118, 58), M.Grass, nil, par) end
	else
		p = facetRock(par, cf, V(sx, sy, sz), col or rpick(RCOL), rpick(RMAT), { c = math.min(sx, sz) * rrk(.14, .26), ch = math.min(sx, sz) * rrk(.1, .2), moss = moss and ((rrk() < .5) and I.rockM or rgb(84, 118, 58)) or nil })
	end
	GREG.add(obbOf(cf, V(sx, sy, sz)))
	occCircle(x, z, math.max(sx, sz) * .76, 5)
	return cf, p
end

-- ---------------------------------------------------------------- magara bos hacimleri (kaya buraya giremez)
local CFL = flatY("cave")
local CM = Vector2.new(64, 86)
local CJ = Vector2.new(116, 98)
local cdir = (CJ - CM).Unit
local cyaw = math.atan2(-cdir.X, -cdir.Y) + PI       -- yerel -Z ters: yerel +Z = cdir
local CLen = (CJ - CM).Magnitude
local VOIDS = {
	{ cf = CF((CM.X + CJ.X) / 2, CFL + 6, (CM.Y + CJ.Y) / 2) * ANG(0, math.atan2(cdir.X, cdir.Y), 0), size = V(13, 12, CLen + 2) },
	{ cf = CF(127, CFL + 8, 104), size = V(30, 16, 26) },
	{ cf = CF(146, CFL + 5.5, 108), size = V(10, 11, 9) },
}
local VOB = {}
for _, v in ipairs(VOIDS) do table.insert(VOB, obbOf(v.cf, v.size + V(1, 1, 1))) end
local function hitsVoid(cf, size)
	local o = obbOf(cf, size)
	for _, v in ipairs(VOB) do
		if (v.c - o.c).Magnitude < v.r + o.r and obbPen(o, v) > 0 then return true end
	end
	return false
end
local function rockSafe(par, x, z, sx, sy, sz, yaw, tx, tz, sink, moss, col)
	local gy = groundMin(x, z, math.max(sx, sz) * .35)
	local cf = CF(x, gy - (sink or 2) + sy / 2, z) * ANG(0, yaw, 0) * ANG(tx or 0, 0, tz or 0)
	if hitsVoid(cf, V(sx, sy, sz)) then return nil end
	return rock(par, x, z, sx, sy, sz, yaw, tx, tz, sink, moss, col)
end
-- yerlestirilmis kaya (cf verilir): magara astari icin
local function rockAt(par, cf, size, col)
	local p = facetRock(par, cf, size, col or rpick(RCOL), rpick(RMAT), { c = math.min(size.X, size.Z) * rrk(.12, .22), ch = math.min(size.X, size.Z) * rrk(.08, .16) })
	GREG.add(obbOf(cf, size))
	return p
end
-- bosluga giren kayayi dilimle: uzun yatay eksen boyunca ~2 studluk sutunlar, her sutunda bosluga girmeyen
-- dikey parcalar birlestirilir (ust kisim kemer gibi kalir)
local function rockCut(par, cf, size, col)
	if not hitsVoid(cf, size) then
		if CAVESHELL_ON then table.insert(CAVESHELL, { cf, size }) end
		return rockAt(par, cf, size, col)
	end
	col = col or rpick(RCOL)
	local alongX = size.X >= size.Z
	local L = alongX and size.X or size.Z
	local nc = math.max(1, math.floor(L / 2))
	local cw = L / nc
	local nv = math.max(1, math.floor(size.Y / 1.5))
	local ch = size.Y / nv
	for i = 0, nc - 1 do
		local o = -L / 2 + (i + .5) * cw
		local j = 0
		while j < nv do
			local function cellCF(a, b)
				local yc = -size.Y / 2 + (a + b) / 2 * ch
				return alongX and (cf * CF(o, yc, 0)) or (cf * CF(0, yc, o))
			end
			local function cellSz(n) return alongX and V(cw, n * ch, size.Z) or V(size.X, n * ch, cw) end
			if not hitsVoid(cellCF(j, j + 1), cellSz(1) - V(.02, .02, .02)) then
				local k = j + 1
				while k < nv and not hitsVoid(cellCF(k, k + 1), cellSz(1) - V(.02, .02, .02)) do k = k + 1 end
				local c2, s2 = cellCF(j, k), cellSz(k - j)
				mk(s2, c2, col, M.Slate, nil, par)
				GREG.add(obbOf(c2, s2))
				table.insert(ROCKLIST, { cf = c2, size = s2 })
				if CAVESHELL_ON then table.insert(CAVESHELL, { c2, s2 }) end
				j = k
			else
				j = j + 1
			end
		end
	end
end

-- ---------------------------------------------------------------- MAGARA ASTARI: koridor ve oda duvarlari + tavan levhalari
do
	local cv = model("CaveShell", ROCKF)
	local yawC = math.atan2(cdir.X, cdir.Y)
	local function along(t, lat, y)
		local p = CM + cdir * t + Vector2.new(cdir.Y, -cdir.X) * lat
		return p.X, y, p.Y
	end
	-- koridor yan duvarlari
	CAVESHELL_ON = true
	local t = -2
	local kseg = 0
	while t < CLen + 4 do
		local L = rrk(6.5, 9.5)
		kseg = kseg + 1
		-- ardisik parcalarin ic yuzleri farkli duzlemde (bindirme bolgesinde z-titreme olmasin)
		local zoff = (kseg % 3) * .32
		for _, sd in ipairs({ -1, 1 }) do
			local th = rrk(6, 9)
			local hh = rrk(15, 21)
			local x, y, z = along(t + L / 2, sd * (6.5 + .5 + zoff + th / 2), CFL - 2 + hh / 2)
			local cf = CF(x, y, z) * ANG(0, yawC + rrk(-.05, .05), 0) * ANG(0, 0, sd * rrk(0, .06))
			if hitsVoid(cf, V(th, hh, L)) then cf = CF(x, y, z) * ANG(0, yawC, 0) end
			rockCut(cv, cf, V(th, hh, L))
		end
		-- tavan: agizdan itibaren kesintisiz (bindirmeli levhalar; duvarlarin ustune oturur)
		do
			local th = rrk(5, 8)
			local x, y, z = along(t + L / 2, 0, CFL + 12 + .5 + zoff + th / 2)
			local cf = CF(x, y, z) * ANG(0, yawC + rrk(-.05, .05), 0) * ANG(rrk(-.03, .03), 0, rrk(-.04, .04))
			local sz = V(13 + 2 * 8 + rrk(0, 4), th, L + 2)
			if hitsVoid(cf, sz) then cf = CF(x, y + 1.5, z) * ANG(0, yawC, 0) end
			rockCut(cv, cf, sz)
			-- tavanin ustu: dagin cizgisine uyan iri ortu kayalari (koridor ustunde cukur kalmasin)
			local cover = math.clamp(t / 6, .35, 1)
			for _, lat in ipairs({ -6, 5.5 }) do
				local cx2, _, cz2 = along(t + L / 2 + rrk(-1.5, 1.5), lat + rrk(-1.5, 1.5), 0)
				local hh = rrk(8, 18) * cover + 3
				local w2, d2 = rrk(9, 14), L + rrk(1, 3)
				local cf2 = CF(cx2, CFL + 12.5 + th + hh / 2 - .8, cz2) * ANG(0, yawC + rrk(-.25, .25), 0) * ANG(rrk(-.08, .08), 0, rrk(-.1, .1))
				if not hitsVoid(cf2, V(w2, hh, d2)) then rockAt(cv, cf2, V(w2, hh, d2)) end
			end
		end
		t = t + L - .5
	end
	CAVESHELL_ON = false
	-- oda: dort duvar + tavan izgarasi
	local cx, cz, W2, D2, HH = 127, 104, 15, 13, 16
	for _, sd in ipairs({ -1, 1 }) do
		local z = -D2
		local kk = 0
		while z < D2 do
			local L = rrk(7, 10)
			local th = rrk(7, 10)
			local hh = rrk(20, 26)
			kk = kk + 1
			rockCut(cv, CF(cx + sd * (W2 + .5 + (kk % 3) * .32 + th / 2), CFL - 2 + hh / 2, cz + z + L / 2), V(th, hh, L))
			z = z + L - .4
		end
		local x = -W2 - 9
		while x < W2 + 9 do
			local L = rrk(7, 10)
			local th = rrk(7, 10)
			local hh = rrk(20, 26)
			kk = kk + 1
			local cf = CF(cx + x + L / 2, CFL - 2 + hh / 2, cz + sd * (D2 + .5 + (kk % 3) * .32 + th / 2))
			rockCut(cv, cf, V(L, hh, th))
			x = x + L - .4
		end
	end
		-- oda tavani: 2x2 bindirmeli kalin levha (bosluk birakmaz) + ustte iri ortu kayalari
		for _, gx in ipairs({ -1, 1 }) do
			for _, gz in ipairs({ -1, 1 }) do
				local th = rrk(6, 8)
				local sz = V(W2 + 4 + 2.5, th, D2 + 4 + 2.5)
				local lift = ((gx + 1) + (gz + 1) / 2) * .22
				local cf = CF(cx + gx * (W2 + 4) / 2, CFL + HH + .5 + lift + th / 2, cz + gz * (D2 + 4) / 2) * ANG(rrk(-.02, .02), rrk(-.03, .03), rrk(-.02, .02))
				if hitsVoid(cf, sz) then cf = CF(cx + gx * (W2 + 4) / 2, CFL + HH + 1.5 + lift + th / 2, cz + gz * (D2 + 4) / 2) end
				rockCut(cv, cf, sz)
				local hh = rrk(9, 16)
				local cf2 = CF(cx + gx * rrk(5, 11), CFL + HH + .5 + th + hh / 2 - .8, cz + gz * rrk(4, 9)) * ANG(rrk(-.08, .08), rrk(0, 6.28), rrk(-.08, .08))
				rockAt(cv, cf2, V(rrk(11, 16), hh, rrk(10, 15)))
			end
		end
	-- girinti
	for i, q in ipairs({ { 147, 101, 12, 4 }, { 147, 115, 12, 4 }, { 153.5, 108, 4, 17.3 } }) do
		local hh = 16 + i * .61
		rockCut(cv, CF(q[1], CFL - 2 + hh / 2, q[2]), V(q[3], hh, q[4]))
	end
	rockCut(cv, CF(148.8, CFL + 11.5 + 3, 108), V(11.4, 6, 17.2))
end

-- ---------------------------------------------------------------- KAYA DAGI (iri, egik, birbirine gecmis kutleler)
do
	local mt = model("RockMountain", ROCKF)
	local MX, MZ, RX, RZ = 135, 118, 74, 62
	local placed = 0
	for i = 1, 520 do
		breathe(200)
		if placed >= 175 then break end
		local a = rrk(0, 2 * PI)
		local rr = math.sqrt(rrk()) * .98
		local x, z = MX + math.cos(a) * RX * rr, MZ + math.sin(a) * RZ * rr
		local sx, sz = rrk(12, 26), rrk(12, 24)
		if pointInPoly(GIN6, x, z) and clearOK(x, z, math.max(sx, sz) * .7, true) then
			local top = 7 + 56 * (1 - rr ^ 1.35)
			local sy = top * rrk(.6, 1.0) + 4
			if rockSafe(mt, x, z, sx, sy, sz, rrk(0, 6.28), rrk(-.16, .16), rrk(-.16, .16), 3, rrk() < .45) then placed = placed + 1 end
		end
	end
	-- zirve kutleleri
	for i = 1, 6 do
		local a = i * 1.05
		rockSafe(mt, MX + math.cos(a) * 7, MZ + math.sin(a) * 6, rrk(9, 14), rrk(58, 66), rrk(9, 14), rrk(0, 6.28), rrk(-.12, .12), rrk(-.12, .12), 3, false)
	end
end

-- ---------------------------------------------------------------- SIRT DUVARLARI (dev tepeciklerin ustunde kaya taclari)
do
	local rg = model("RidgeRocks", ROCKF)
	for _, r in ipairs(RIDGES) do
		for i = 1, #r - 1 do
			local a, b = Vector2.new(r[i][1], r[i][2]), Vector2.new(r[i + 1][1], r[i + 1][2])
			local L = (b - a).Magnitude
			local dir = (b - a).Unit
			local yaw = math.atan2(dir.X, dir.Y)
			local t = 0
			while t < L do
				local p = a + dir * t + Vector2.new(dir.Y, -dir.X) * rrk(-3, 3)
				local n = irand(rrk, 2, 3)
				for k = 1, n do
					local q = p + Vector2.new(rrk(-4, 4), rrk(-4, 4))
					local tall = (rrk() < .45) and rrk(22, 34) or rrk(10, 20)
					local sx, sz = rrk(9, 18), rrk(8, 15)
					if pointInPoly(GIN6, q.X, q.Y) and clearOK(q.X, q.Y, math.max(sx, sz) * .7) then
						rock(rg, q.X, q.Y, sx, tall, sz, yaw + rrk(-.4, .4), rrk(-.2, .2), rrk(-.2, .2), 2.5, rrk() < .5)
					end
				end
				t = t + rrk(8, 10.5)
			end
		end
	end
end

-- ---------------------------------------------------------------- daginik kaya kumeleri (2-4 egik kutle)
local function boulderCluster(par, x, z, s)
	local n = irand(rrk, 2, 4)
	for k = 1, n do
		local q = Vector2.new(x + rrk(-2.5, 2.5) * s, z + rrk(-2.5, 2.5) * s)
		if k == 1 or clearOK(q.X, q.Y, 4 * s) then rock(par, q.X, q.Y, rrk(2.5, 6) * s, rrk(2, 5.5) * s, rrk(2.5, 5.5) * s, rrk(0, 6.28), rrk(-.3, .3), rrk(-.3, .3), .8 * s, rrk() < .4) end
	end
end

-- magara tabani: bosluklarin altindaki cim ucgenleri kaya/toprak rengine boyanir
do
	local gm = TER:FindFirstChild("Hills")
	if gm then
		for _, p in ipairs(gm:GetChildren()) do
			local pos = O:PointToObjectSpace(p.Position)
			for vi, v in ipairs(VOIDS) do
				local lp = v.cf:PointToObjectSpace(V(pos.X, v.cf.Position.Y, pos.Z))
				if math.abs(lp.X) < v.size.X / 2 + 2.5 and math.abs(lp.Z) < v.size.Z / 2 + 2.5 then
					p.Color = (vnoise(pos.X / 6, pos.Z / 6, 91) > .5) and rgb(92, 88, 82) or rgb(104, 98, 90)
					p.Material = M.Slate
					break
				end
			end
		end
	end
end

-- =====================================================================================================
-- SINIR KAYA HALKASI: adanin cevresini saran dev, katmanli kaya yarlari (oyun alaninin disinda).
-- Her istasyon: genis taban kutlesi + geri cekilmis ust kademe(ler) + yer yer sivri doruk / egik plaka,
-- yatay tabaka cikintilari (renk bantlari), yosunlu taclar, eteginde kirik kaya parcalari (talus).
-- Butun kutleler disa dogru yaslanir (ic yuz yukari dogru geri cekilir); ic yuz RINGPOLY cizgisinin disinda kalir.
-- =====================================================================================================
local RINGPOLY = insetPoly(OUTER, 24)       -- oyun alaninin dis siniri (gorunmez duvarin ic yuzu bu cizgi)
local CLIFFTOPS = {}                         -- yar tepelerinde cam icin uygun duz yuzler (05'te kullanilir)
do
	local BND = model("BoundaryCliffs", ROCKF)
	local brk = lcg(60606)
	local CCOL = { rgb(118, 114, 106), rgb(104, 100, 94), rgb(132, 126, 116), rgb(96, 94, 90), rgb(124, 120, 110), rgb(140, 134, 122), rgb(110, 106, 98) }
	local BAND = { rgb(150, 142, 126), rgb(86, 82, 78), rgb(164, 152, 132), rgb(120, 108, 92) }
	local CMAT = { M.Slate, M.Rock, M.Slate, M.Basalt, M.Rock, M.Limestone }
	local MOSS = { I.rockM, rgb(84, 118, 58), rgb(70, 104, 54), rgb(96, 124, 70) }
	local function pk(t) return t[irand(brk, 1, #t)] end
	-- cevre uzunlugu boyunca istasyonlar
	local n = #RINGPOLY
	local segs, total = {}, 0
	for i = 1, n do
		local a, b = RINGPOLY[i], RINGPOLY[i % n + 1]
		local L = (b - a).Magnitude
		table.insert(segs, { a = a, b = b, L = L, s0 = total })
		total = total + L
	end
	local function at(s)
		s = s % total
		for _, g in ipairs(segs) do
			if s <= g.s0 + g.L then
				local t = (s - g.s0) / g.L
				return g.a:Lerp(g.b, t), (g.b - g.a).Unit
			end
		end
		return segs[1].a, (segs[1].b - segs[1].a).Unit
	end
	local function nearFlatOrPath(x, z, rad)
		for _, f in pairs(FLAT) do
			if math.sqrt((x - f.x) ^ 2 + (z - f.z) ^ 2) < f.r0 + rad then return true end
		end
		return pathDist(x, z) < rad + 3.5
	end
	-- istasyon cercevesi: X = -teget, Y = yukari, Z = disa dogru normal (orijin: sinir cizgisi, zemin)
	local function frame(p, t)
		local out = V(t.Y, 0, -t.X)
		return CFrame.fromMatrix(V(p.X, 0, p.Y), V(-t.X, 0, -t.Y), V(0, 1, 0), out)
	end
	-- yerel ayak izinin en dusuk zemini (kumsal dahil)
	local function lowGround(F, x0, x1, z0, z1)
		local m = 1e9
		for _, q in ipairs({ { x0, z0 }, { x1, z0 }, { x0, z1 }, { x1, z1 }, { (x0 + x1) / 2, (z0 + z1) / 2 }, { (x0 + x1) / 2, z0 }, { (x0 + x1) / 2, z1 } }) do
			local w = F * V(q[1], 0, q[2])
			m = math.min(m, groundY(w.X, w.Z))
		end
		return m
	end
	-- YATAY TABAKALI YAR: her istasyonda ust uste yigilmis, yatayda uzun dev dikdortgen kaya bloklari
	-- (yalniz kutu; ucgen / silindir / kure yok). Her kat bir oncekine gore disa dogru geri cekilir ve yanlara kayar;
	-- bloklar hafifce farkli yaw ve kotta (yuzeyler cakisip titremez). Ic yuz her zaman sinir cizgisinin disinda.
	local function slab(F, x, zIn, L, d, yb, h, yawJ, col, mat, name)
		zIn = zIn + (L / 2) * math.abs(math.sin(yawJ)) + (d / 2) * (1 - math.cos(yawJ)) + .2
		local cf = F * CF(x, yb + h / 2, zIn + d / 2) * ANG(0, yawJ, 0)
		mk(V(L, h, d), cf, col, mat, { name = name or "CliffRock" }, BND)
		GREG.add(obbOf(cf, V(L, h, d)))
		table.insert(ROCKLIST, { cf = cf, size = V(L, h, d) })
		return cf
	end
	local s = brk(0, 10)
	local nSt = 0
	while s < total do
		breathe(200)
		local p, t = at(s)
		local F = frame(p, t)
		local g = groundY(p.X, p.Y)
		local L0 = brk(40, 58)
		local D0 = brk(16, 21)
		local gmin = lowGround(F, -L0 / 2, L0 / 2, 1.5, 1.5 + D0)
		local y = gmin - 2.5
		local target = g + brk(44, 66)
		local zIn, xo = 1.5, brk(-4, 4)
		local L, D = L0, D0
		local k = 0
		local lastCf, lastL, lastD, lastH
		while y < target - 2 and k < 7 do
			k = k + 1
			local h = (k == 1) and (g - y + brk(8, 12)) or brk(6.5, 12.5)
			h = math.min(h, target - y + 1)
			local yaw = brk(-.07, .07)
			local col = pk(CCOL)
			local cf = slab(F, xo, zIn, L, D, y, h, yaw, col, pk({ M.Slate, M.Rock, M.Basalt, M.Slate, M.Limestone }))
			-- kat bandi (ic yuzde ince, farkli tonda cikinti): yerden 13 stud yukarida
			if k >= 2 and brk() < .55 and y - g > 12 then
				local bl = L * brk(.4, .8)
				mk(V(bl, brk(.6, 1.1), 2.2), cf * CF(brk(-L * .15, L * .15), -h / 2 + .5, -D / 2 + .9 - brk(.4, .9)), pk(BAND), pk({ M.Slate, M.Sandstone, M.Rock }), { name = "Strata" }, BND)
			end
			lastCf, lastL, lastD, lastH = cf, L, D, h
			y = y + h
			-- sonraki kat: disa geri cekil, kisal, yana kay
			zIn = zIn + brk(.8, 3.2)
			L = math.max(16, L * brk(.72, .95))
			D = math.max(8, D - brk(.5, 2.5))
			xo = xo + brk(-5, 5)
		end
		-- en ust katta yosun ortusu (ince kutu, ustune oturur)
		if lastCf and brk() < .5 then
			mk(V(lastL * brk(.55, .85), .35, lastD * brk(.55, .8)), lastCf * CF(brk(-lastL * .1, lastL * .1), lastH / 2 + .175, brk(-.5, .5)), pk(MOSS), M.Grass, { name = "CliffMoss" }, BND)
		end
		-- istasyonlar arasi alt omuz (uzun alcak blok, derzleri kapatir)
		if brk() < .6 then
			local sd = (brk() < .5) and -1 or 1
			local lw = brk(18, 28)
			local gm2 = lowGround(F, sd * L0 / 2 - lw / 2, sd * L0 / 2 + lw / 2, 1.5, 15)
			slab(F, sd * (L0 / 2 + brk(-2, 4)), 1.5 + brk(.3, 1.5), lw, brk(11, 15), gm2 - 2.5, (g - gm2) + 2.5 + brk(12, 22), brk(-.1, .1), pk(CCOL), pk({ M.Slate, M.Rock }))
		end
		-- etekte talus (kucuk dikdortgen parcalar)
		for kk = 1, irand(brk, 2, 5) do
			local lx, lz = brk(-L0 * .45, L0 * .45), brk(-3.2, 1.2)
			local w = F * V(lx, 0, lz)
			local sz = brk(.7, 2.3)
			if not nearFlatOrPath(w.X, w.Z, sz + 1) then
				local gy = groundMin(w.X, w.Z, sz * .5)
				mk(V(sz * brk(1, 1.6), sz * brk(.55, .9), sz), CF(w.X, gy + sz * .18, w.Z) * ANG(brk(-.4, .4), brk(0, 6.28), brk(-.4, .4)), pk(CCOL), pk({ M.Slate, M.Rock }), { name = "Scree" }, BND)
				occCircle(w.X, w.Z, sz + .4, 5)
			end
		end
		nSt = nSt + 1
		s = s + L0 * brk(.5, .62)
	end
	-- halka bandi: yar eteginden 6 stud iceriye kadar bitki / obje yok
	local IN6 = insetPoly(OUTER, 30)
	for ix = 0, GW - 1, 1 do
		breathe(GHt * 3)
		for iz = 0, GHt - 1, 1 do
			local x, z = GX0 + ix + .5, GZ0 + iz + .5
			if not pointInPoly(IN6, x, z) then occSet(x, z, 5) end
		end
	end
	print("[Ada] sinir yar istasyonu", nSt)
end

-- =====================================================================================================
local OBJ = {}
local OBJCOUNT = {}

local function makeKit(m, cf, small, s, flags)
	flags = flags or {}
	local function oo(o)
		local t = {}
		if o then for k2, v in pairs(o) do t[k2] = v end end
		if small or flags.nc then t.nc = true end
		return t
	end
	local k = { m = m, cf = cf, s = s, flags = flags }
	function k.b(x0, x1, y0, y1, z0, z1, col, mat, o) return B(m, cf, x0 * s, x1 * s, y0 * s, y1 * s, z0 * s, z1 * s, col, mat, oo(o)) end
	function k.chb(x0, x1, y0, y1, z0, z1, c, col, mat, o) return CHB(m, cf, x0 * s, x1 * s, y0 * s, y1 * s, z0 * s, z1 * s, c * s, col, mat, oo(o)) end
	function k.tri(x0, y0, w, h, z0, z1, col, mat, o) return TRI(m, cf, x0 * s, y0 * s, w * s, h * s, z0 * s, z1 * s, col, mat, oo(o)) end
	function k.cy(axis, x, y, z, len, d, col, mat, o) return CY(m, cf, axis, x * s, y * s, z * s, len * s, d * s, col, mat, oo(o)) end
	function k.ball(x, y, z, d, col, mat, o) return BALL(m, cf, x * s, y * s, z * s, d * s, col, mat, oo(o)) end
	function k.br(x, y, z, sx, sy, sz, rot, col, mat, o) return BR(m, cf, x * s, y * s, z * s, sx * s, sy * s, sz * s, rot or CF(), col, mat, oo(o)) end
	function k.wedge(x, y, z, sx, sy, sz, rot, col, mat, o)
		local t = oo(o); t.shape = "Wedge"
		return BR(m, cf, x * s, y * s, z * s, sx * s, sy * s, sz * s, rot or CF(), col, mat, t)
	end
	-- yatay daire uzerinde teget kutular (halka): n adet, ic yaricap ri, kalinlik t, yukseklik y0..y1
	function k.ring(cx, cz, ri, t, y0, y1, n, col, mat, o, a0)
		local half = ri * math.tan(PI / n) * .96
		for i = 0, n - 1 do
			local a = (a0 or 0) + i * 2 * PI / n
			local r = ri + t / 2
			BR(m, cf, (cx + math.sin(a) * r) * s, (y0 + y1) / 2 * s, (cz + math.cos(a) * r) * s, half * 2 * s, (y1 - y0) * s, t * s, ANG(0, a, 0), col, mat, oo(o))
		end
	end
	-- alt cerceve (olcekli konum, ayni donus)
	function k.at(f) return makeKit(m, cf * CF(f.Position * s) * (f - f.Position), small, s, flags) end
	return k
end
local function kit(name, cf, par, small, s)
	local m = model(name, par or cur)
	OBJCOUNT[name] = (OBJCOUNT[name] or 0) + 1
	return makeKit(m, cf, small, s or 1)
end
local function pick(t, i) return t[((i - 1) % #t) + 1] end

-- kare kesitli egik kutu yardimcisi: yerel cercevede (a -> b) dogrultusunda, genislik w, derinlik d
local function upFor(dir)
	local d = dir.Unit
	if math.abs(d.Y) > .98 then return V(1, 0, 0) end
	return V(0, 1, 0)
end

-- kuresel bitki carpisma kaydi (yapilarin zarflari da buraya islenir)

-- bitki kurucu: k = kit; tum koordinatlar kitin yerel cercevesinde; carpisma kuresel kayitta dunya cercevesinde
local function plantKit(k)
	local P = {}
	local base = k.cf
	local s = k.s or 1
	function P.put(cf, size, col, mat, force, o)
		local wcf = base * CF(cf.Position * s) * (cf - cf.Position)
		local ob = obbOf(wcf, size * s)
		if not force and not GREG.free(ob) then return false end
		GREG.add(ob)
		local p = cf.Position
		k.br(p.X, p.Y, p.Z, size.X, size.Y, size.Z, cf - cf.Position, col, mat, o)
		return true
	end
	-- sekizgen kesitli govde parcasi (eksen-hizali; kayit kare OBB ile)
	function P.putOct(cf, size, col, mat)
		local wcf = base * CF(cf.Position * s)
		GREG.add(obbOf(wcf, size * s))
		local p = cf.Position
		local hx, hy, hz = size.X / 2, size.Y / 2, size.Z / 2
		k.chb(p.X - hx, p.X + hx, p.Y - hy, p.Y + hy, p.Z - hz, p.Z + hz, hx * (2 - math.sqrt(2)), col, mat)
		return true
	end
	function P.test(cf, size)
		local wcf = base * CF(cf.Position * s) * (cf - cf.Position)
		return GREG.free(obbOf(wcf, size * s))
	end
	-- yan yuze baglama (ebeveyn ekseni: taban merkezi +Y boyunca; yari genislik phw; yuz 0..3; yukseklik y; yukselme derece)
	function P.side(par, phw, face, y, elev, twist)
		return par * ANG(0, face * PI / 2 + (twist or 0), 0) * CF(phw, y, 0) * ANG(0, 0, -(PI / 2 - RAD(elev)))
	end
	-- yatay yuzeyden cikis: nokta, yon, egim (dikeyden)
	function P.ground(x, y, z, yaw, tilt)
		return CF(x, y, z) * ANG(0, RAD(yaw), 0) * ANG(0, 0, RAD(tilt))
	end
	-- cerceve f'de kare kesitli cubuk (x 0..w, y 0..L, z +-w/2) -> cocuk ekseni (taban merkezi)
	function P.stick(f, L, w, col, mat, force)
		if not P.put(f * CF(w / 2, L / 2, 0), V(w, L, w), col, mat or M.Wood, force) then return nil end
		return f * CF(w / 2, 0, 0)
	end
	-- yaprak plakasi (kalinlik x 0..t, boy y 0..L, en z +-W/2)
	-- flip: asagi sarkan yaprak (yukselme < 0) -> kalinlik pivotun ust tarafinda (govdeye girmez)
	function P.leaf(f, L, W, t, col, mat, flip)
		return P.put(f * CF(flip and (-t / 2) or (t / 2), L / 2, 0), V(t, L, W), col, mat or M.Grass, nil, { nc = true })
	end
	-- dal boyunca spiral yapraklar
	function P.leafRun(axis, hw, y0, y1, step, L, W, t, elev, seed, pal)
		local face, n = seed or 0, 0
		local y = y0
		pal = pal or I.leaf
		while y <= y1 do
			local e = elev + ((n % 3) - 1) * 7
			P.leaf(P.side(axis, hw, face % 4, y, e), L, W, t, pal[((face + n) % #pal) + 1], nil, e < 0)
			face = face + 1
			n = n + 1
			y = y + step
		end
	end
	return P
end

-- V3 ortak yardimcilar: silindir/kesik uc/kabuk/temas/ip/tas
local WOODCUT = rgb(188, 148, 100)        -- kesik yuz
local WOODRING = rgb(170, 130, 86)       -- yillik halka (kesik yuzden biraz koyu)
local WOODPITH = rgb(168, 128, 84)
local BARKS = { rgb(84, 58, 40), rgb(72, 50, 34), rgb(96, 68, 46), rgb(66, 48, 36) }

-- iki nokta arasinda silindir (eksen A -> B); yerel X = eksen
local function cylCF(A, B)
	local mid = (A + B) / 2
	return CFrame.lookAt(mid, B) * ANG(0, PI / 2, 0)
end
local function cylAB(par, A, B, d, col, mat, o)
	local L = (B - A).Magnitude
	local t = { shape = "Cyl" }
	if o then for k2, v in pairs(o) do t[k2] = v end end
	return mk(V(L, d, d), cylCF(A, B), col, mat, t, par)
end
-- kesik uc: acik disk + iki ince halka + oz (disari dogru, ucun disinda)
local function endGrain(par, P, u, d, o)
	local t = o or {}
	local c1 = P + u * .03
	local f = CFrame.lookAt(c1, c1 + u) * ANG(0, PI / 2, 0)
	mk(V(.06, d - .1, d - .1), f, WOODCUT, M.Wood, { shape = "Cyl", nc = t.nc }, par)
	local c2 = P + u * .07
	local f2 = CFrame.lookAt(c2, c2 + u) * ANG(0, PI / 2, 0)
	mk(V(.02, (d - .1) * .66, (d - .1) * .66), f2, WOODRING, M.Wood, { shape = "Cyl", nc = t.nc }, par)
	local c3 = P + u * .09
	local f3 = CFrame.lookAt(c3, c3 + u) * ANG(0, PI / 2, 0)
	mk(V(.02, (d - .1) * .4, (d - .1) * .4), f3, WOODCUT, M.Wood, { shape = "Cyl", nc = t.nc }, par)
	local c4 = P + u * .11
	local f4 = CFrame.lookAt(c4, c4 + u) * ANG(0, PI / 2, 0)
	mk(V(.02, (d - .1) * .14, (d - .1) * .14), f4, WOODPITH, M.Wood, { shape = "Cyl", nc = t.nc }, par)
	-- radyal catlak (kesik yuzde, ozden kenara dogru ince koyu serit)
	if not t.nocrack then
		local cr = CFrame.lookAt(c4 + u * .005, c4 + u * 1.005) * CF(0, (d - .1) * .2, 0)
		mk(V(.06, (d - .1) * .26, .01), cr * CF(0, 0, 0), rgb(110, 80, 52), M.Wood, { nc = t.nc }, par)
	end
end
-- kabuk seritleri: silindir yuzeyine teget ince kutular (eksen boyunca)
local function barkStrips(par, A, B, d, n, r, col, angs)
	local u = (B - A).Unit
	local L = (B - A).Magnitude
	local base = CFrame.lookAt(A, B)
	for i = 1, n do
		local ang = angs and RAD(angs[i] + r(-5, 5)) or (((i - .5) / n) * 2 * PI + r(-.1, .1))
		local th = .1
		local sl = L * r(.35, .75)
		local t0 = r(.08, .92 - sl / L) * L
		local w = r(.22, .3)
		local off = CFrame.Angles(0, 0, ang) * CF(0, d / 2 + th / 2 + .012, 0)
		local c = base * CF(0, 0, -(t0 + sl / 2)) * off
		mk(V(w, th, sl), c, col or BARKS[irand(r, 1, #BARKS)], M.Wood, nil, par)
	end
end
-- yuzeye dik egimli parcanin (kutu) kose temasli konumu: bas yuzu duzleme degecek kadar ileri kaydir
-- P0: duzlemdeki baslangic, n: duzlem normali (disa), u: kutu ekseni, sx/sy: kesit yari boyutlari
local function touchShift(n, u, ex, ey, hx, hy)
	local den = u:Dot(n)
	if den < 1e-3 then return 0 end
	return (math.abs(ex:Dot(n)) * hx + math.abs(ey:Dot(n)) * hy) / den
end
-- ip: iki yuzey arasinda (na, nb: yuzey normalleri), kose temasli
local function ropeBetween(par, a, na, b, nb, r, col)
	local u = (b - a).Unit
	local function sh(n, dir)
		local c = math.clamp(dir:Dot(n), 1e-3, 1)
		return r * 1.42 * math.sqrt(1 - c * c) / c
	end
	local a2 = a + u * sh(na, u)
	local b2 = b - u * sh(nb, -u)
	local L = (b2 - a2).Magnitude
	return mk(V(r * 2, r * 2, L), CFrame.lookAt((a2 + b2) / 2, b2), col or rgb(206, 190, 150), M.Fabric, { nc = true }, par)
end

-- -------------------------------------------------------------------------------- DUZENSIZ TAS (2-3 parca: govde + egik kapak)
local function stoneLump(par, cf, w, h, d, r, cols)
	cols = cols or { I.rockA, I.rockB, I.rockC, rgb(116, 112, 106), rgb(132, 128, 120) }
	local mats = { M.Slate, M.Rock, M.Basalt }
	B(par, cf, -w / 2, w / 2, 0, h, -d / 2, d / 2, cols[irand(r, 1, #cols)], mats[irand(r, 1, #mats)])
	-- ust kapak: kucuk, donuk, govdenin icinde kalir
	local w2, d2 = w * r(.5, .75), d * r(.5, .75)
	local h2 = h * r(.25, .45)
	local cc = cf * CF(r(-.1, .1) * w, h, r(-.1, .1) * d) * ANG(0, r(-.35, .35), 0)
	B(par, cc, -w2 / 2, w2 / 2, 0, h2, -d2 / 2, d2 / 2, cols[irand(r, 1, #cols)], mats[irand(r, 1, #mats)])
	-- yan kama (egimli kirik yuz) bazen
	if r() < .5 then
		local hw = h * r(.4, .7)
		mk(V(w * .6, hw, d * .3), cf * CF(r(-.15, .15) * w, hw / 2, d / 2 + d * .15) * ANG(0, PI, 0), cols[irand(r, 1, #cols)], M.Slate, { shape = "Wedge" }, par)
	end
end


-- =====================================================================================================
-- YAPILAR: kapi, kutuk kulube, kanvas duvar cadiri, A cadir, tuvalet kulubesi
-- Yerel cerceve: y = 0 zemin, on yuz -Z
-- =====================================================================================================
local DOORS = {}
-- menteseli ahsap kapi: aciklik x -w/2..w/2, y 0..h, kapi duzlemi z = 0 (kalinlik t), sw = +1 -> +Z'ye acilir
local function leafDoor(par, cf, w, h, t, sw, col, static)
	-- static: acilmaz (istem yok), noclip kanat -> icinden gecilerek girilen saklanma kapisi
	local dm = model(static and "HideDoor" or "Door", par)
	if not static then
		tag(dm, "IslandDoor")
		dm:SetAttribute("DoorSound", "Wood")
	end
	local NC = static and { nc = true, name = "HideDoor" } or nil
	local g = .06
	local lw = w - 2 * g
	local hcf = cf * CF(-w / 2 + g, 0, 0)
	local lm = model("DoorLeaf", dm)
	local hp = mk(V(.1, .1, .1), hcf * CF(0, h / 2, 0), C.white, M.Metal, { nc = true, nq = true, tr = 1, name = "Hinge" }, lm)
	lm.PrimaryPart = hp
	lm:SetAttribute("Phi", -1.45 * sw)
	local y0, y1 = g, h - g
	local n = math.max(3, math.floor(lw / .9))
	local pw = lw / n
	for i = 0, n - 1 do
		B(lm, hcf, i * pw, (i + 1) * pw, y0, y1, -t / 2, t / 2, (i % 2 == 0) and (col or I.plank) or I.plankD, M.WoodPlanks, NC)
	end
	-- ic yuzde uc kusak + capraz destek tahtasi (z +t/2 ... ), dis yuzde demir mentese kayislari + halka kol
	local zi = sw * t / 2
	local zi0, zi1 = math.min(zi, zi + sw * .18), math.max(zi, zi + sw * .18)
	for _, yy in ipairs({ .25 * h, .5 * h, .78 * h }) do B(lm, hcf, .15, lw - .15, yy - .3, yy + .3, zi0, zi1, I.plankD, M.Wood, NC) end
	local zo = -sw * t / 2
	local zo0, zo1 = math.min(zo, zo - sw * .06), math.max(zo, zo - sw * .06)
	for _, yy in ipairs({ .2 * h, .8 * h }) do B(lm, hcf, 0, lw * .55, yy - .18, yy + .18, zo0, zo1, I.iron, M.Metal, NC) end
	local hx = lw - .6
	B(lm, hcf, hx - .2, hx + .2, h * .48 - .2, h * .48 + .2, zo0, zo1, I.iron, M.Metal, NC)
	local zh0, zh1 = math.min(zo - sw * .06, zo - sw * .2), math.max(zo - sw * .06, zo - sw * .2)
	B(lm, hcf, hx - .06, hx + .06, h * .48 - .45, h * .48 - .2, zh0, zh1, I.iron, M.Metal, NC)
	if static then return dm end
	mk(V(.3, .3, .3), cf * CF(0, h * .48, 0), C.white, M.Metal, { nc = true, nq = true, tr = 1, name = "DoorPrompt" }, dm)
	table.insert(DOORS, dm)
	return dm
end

-- yatay dikdortgeni aciklik listesiyle bol (a ekseni boyunca), her parca icin fn(a0, a1)
local function splitRun(a0, a1, y0, y1, opens, fn)
	local segs = { { a0, a1 } }
	for _, op in ipairs(opens) do
		if op[3] < y1 - 1e-4 and op[4] > y0 + 1e-4 then
			local out = {}
			for _, s in ipairs(segs) do
				if op[2] <= s[1] or op[1] >= s[2] then table.insert(out, s)
				else
					if op[1] > s[1] then table.insert(out, { s[1], op[1] }) end
					if op[2] < s[2] then table.insert(out, { op[2], s[2] }) end
				end
			end
			segs = out
		end
	end
	for _, s in ipairs(segs) do if s[2] - s[1] > .05 then fn(s[1], s[2]) end end
end

-- ahsap kiremit / kanvas sirasi: TRI kamanin egimli yuzu uzerine yatan seritler (cati sirti boyunca)
local function roofRows(par, cf, E, Hr, yb, z0, z1, rw, colA, colB, mat, th, topGap)
	local Ls0 = math.sqrt(E * E + Hr * Hr)
	local Ls = Ls0 - (topGap or 0)
	for _, sgn in ipairs({ -1, 1 }) do
		local s2 = Vector2.new(-sgn * E, Hr) / Ls0         -- saçaktan sirta
		local n2 = Vector2.new(sgn * Hr, E) / Ls0           -- disa dogru normal
		local nrow = math.ceil(Ls / rw - 1e-3)
		for j = 0, nrow - 1 do
			local t0, t1 = j * rw, math.min(Ls, (j + 1) * rw)
			local tk = (j % 2 == 0) and th or th * 1.35
			local pc = Vector2.new(sgn * E, yb) + s2 * ((t0 + t1) / 2) + n2 * (tk / 2)
			local Y3 = V(n2.X, n2.Y, 0)
			local X3 = V(0, 0, 1)
			local Z3 = X3:Cross(Y3)
			B(par, cf * CFrame.fromMatrix(V(pc.X, pc.Y, (z0 + z1) / 2), X3, Y3, Z3), -(z1 - z0) / 2, (z1 - z0) / 2, -tk / 2, tk / 2, -(t1 - t0) / 2, (t1 - t0) / 2,
				(j % 2 == 0) and colA or colB, mat)
		end
	end
end

-- -------------------------------------------------------------------------------- KUTUK KULUBE
-- o.w (x), o.d (z); kapi onde (-Z) ortada; yanlarda birer, onde iki, arkada iki pencere; arkada tas baca + ocak
function OBJ.LogCabin(cf, par, o)
	o = o or {}
	local m = model("LogCabin", par)
	local W, D = o.w or 22, o.d or 16
	local LG, NCo, OV = 1.1, 10, .9
	local FT = 1.0
	local R = LG / 2
	local T = LG
	local hw, hd = W / 2, D / 2
	local yb = FT + NCo * LG
	local PD = 6                            -- on veranda derinligi
	-- tas temel + veranda tabani + basamaklar
	B(m, cf, -hw - .3, hw + .3, 0, FT, -hd - .3, hd + .3, I.stone, M.Cobble)
	B(m, cf, -hw + .6, hw - .6, 0, FT - .3, -hd - PD, -hd - .3, I.stoneD, M.Cobble)
	local np = math.floor((PD - .3) / .9)
	for i = 0, np - 1 do
		local z1 = -hd - .3 - i * (PD - .3) / np
		B(m, cf, -hw + .6, hw - .6, FT - .3, FT, z1 - (PD - .3) / np + .02, z1, (i % 2 == 0) and I.plank or I.plankD, M.WoodPlanks)
	end
	B(m, cf, -2.6, 2.6, 0, FT / 2, -hd - PD - 1.8, -hd - PD, I.stoneD, M.Slate)
	B(m, cf, -2.6, 2.6, FT / 2, FT - .3, -hd - PD - .9, -hd - PD, I.stoneD, M.Slate)
	-- acikliklar
	local DW = 5
	local sill, wtop = FT + 4 * LG, FT + 7 * LG
	local dTop = FT + 8 * LG
	local OP = {
		front = { { -DW / 2, DW / 2, FT, dTop }, { -hw + 3.2, -hw + 6.2, sill, wtop }, { hw - 6.2, hw - 3.2, sill, wtop } },
		back = { { -hw + 3.2, -hw + 6.2, sill, wtop }, { hw - 6.2, hw - 3.2, sill, wtop } },
		left = { { -2, 2, sill, wtop } },
		right = { { -2, 2, sill, wtop } },
	}
	local cols = { I.log, I.logD, I.logL, rgb(146, 104, 66) }
	local endC = rgb(206, 170, 120)
	local function endDisc(px, py, pz, axis, sgn)
		-- kesik uc: yillik halkali kesik yuz (03b endGrain)
		local u = (axis == "x") and V(sgn, 0, 0) or V(0, 0, sgn)
		endGrain(m, cf * V(px, py, pz), cf:VectorToWorldSpace(u), LG)
	end
	local function logX(a0, a1, y, z, col, ends)
		CY(m, cf, "x", a0, y, z, a1 - a0, LG, col, M.Wood)
		if ends then endDisc(a0, y, z, "x", -1); endDisc(a1, y, z, "x", 1) end
	end
	local function logZ(a0, a1, y, x, col, ends)
		CY(m, cf, "z", x, y, a0, a1 - a0, LG, col, M.Wood)
		if ends then endDisc(x, y, a0, "z", -1); endDisc(x, y, a1, "z", 1) end
	end
	for k = 0, NCo - 1 do
		local y0, y1 = FT + k * LG, FT + (k + 1) * LG
		local yc = y0 + R
		local col = cols[k % 4 + 1]
		local long = (k % 2 == 0)
		-- on / arka (x boyunca)
		local fx0, fx1 = long and (-hw - OV) or (-hw + 2 * R), long and (hw + OV) or (hw - 2 * R)
		splitRun(fx0, fx1, y0, y1, OP.front, function(a, b2) logX(a, b2, yc, -hd + R, col, long and (a == fx0 or b2 == fx1) and false) end)
		splitRun(fx0, fx1, y0, y1, OP.back, function(a, b2) logX(a, b2, yc, hd - R, cols[(k + 1) % 4 + 1], false) end)
		if long then
			for _, sx in ipairs({ -1, 1 }) do
				endDisc(sx * (hw + OV), yc, -hd + R, "x", sx)
				endDisc(sx * (hw + OV), yc, hd - R, "x", sx)
			end
		end
		-- yanlar (z boyunca)
		local sz0, sz1 = (not long) and (-hd - OV) or (-hd + 2 * R), (not long) and (hd + OV) or (hd - 2 * R)
		for _, sx in ipairs({ -1, 1 }) do
			local xc = sx * (hw - R)
			splitRun(sz0, sz1, y0, y1, (sx < 0) and OP.left or OP.right, function(a, b2) logZ(a, b2, yc, xc, cols[(k + 2) % 4 + 1], false) end)
			if not long then endDisc(xc, yc, -hd - OV, "z", -1); endDisc(xc, yc, hd + OV, "z", 1) end
		end
	end
	-- doseme (ic, temelin ustunde)
	do
		local n = math.floor((D - 2 * T) / 1.2)
		local pw = (D - 2 * T) / n
		for i = 0, n - 1 do
			local z0 = -hd + T + i * pw
			B(m, cf, -hw + T, hw - T, FT, FT + .2, z0, z0 + pw, (i % 2 == 0) and I.plank or I.plankD, M.WoodPlanks)
		end
		B(m, cf, -DW / 2 + .3, DW / 2 - .3, FT, FT + .2, -hd, -hd + T, I.plankD, M.Wood)
	end
	-- kapi kasasi + kapi
	B(m, cf, -DW / 2, -DW / 2 + .3, FT, dTop - .3, -hd, -hd + T - .45, I.logD, M.Wood)
	B(m, cf, DW / 2 - .3, DW / 2, FT, dTop - .3, -hd, -hd + T - .45, I.logD, M.Wood)
	B(m, cf, -DW / 2, DW / 2, dTop - .3, dTop, -hd, -hd + T - .45, I.logD, M.Wood)
	leafDoor(m, cf * CF(0, FT + .2, -hd + T - .3), DW - .6, dTop - .3 - FT - .2, .3, 1)
	-- pencereler: kasa + cam + kayit + denizlik (+ on yuzde kepenkler)
	local function window(wcf, w, o2)
		local hh = wtop - sill
		B(m, wcf, -w / 2, -w / 2 + .2, sill, wtop, 0, T, I.logD, M.Wood)
		B(m, wcf, w / 2 - .2, w / 2, sill, wtop, 0, T, I.logD, M.Wood)
		B(m, wcf, -w / 2 + .2, w / 2 - .2, wtop - .2, wtop, 0, T, I.logD, M.Wood)
		B(m, wcf, -w / 2 + .2, w / 2 - .2, sill, sill + .2, -.35, T, I.plankD, M.Wood)
		B(m, wcf, -w / 2 + .2, w / 2 - .2, sill + .2, wtop - .2, T / 2 - .05, T / 2 + .05, I.glass, M.Glass, { tr = .45, ref = .1 })
		B(m, wcf, -.05, .05, sill + .2, wtop - .2, T / 2 - .12, T / 2 - .05, I.logD, M.Wood)
		B(m, wcf, -w / 2 + .2, -.05, sill + hh / 2 - .05, sill + hh / 2 + .05, T / 2 - .12, T / 2 - .05, I.logD, M.Wood)
		B(m, wcf, .05, w / 2 - .2, sill + hh / 2 - .05, sill + hh / 2 + .05, T / 2 - .12, T / 2 - .05, I.logD, M.Wood)
		local shut = rgb(54, 84, 62)
		for _, sx in ipairs({ -1, 1 }) do
			local xa = (sx < 0) and (-w / 2 - 1.5) or (w / 2)
			for k = 0, 2 do
				B(m, wcf, xa + k * .5 + .01, xa + (k + 1) * .5 - .01, sill - .1, wtop + .1, -.12, 0, (k % 2 == 0) and shut or shut:Lerp(Color3.new(0, 0, 0), .1), M.WoodPlanks)
			end
			for _, yy in ipairs({ sill + .3, wtop - .5 }) do B(m, wcf, xa + .05, xa + 1.45, yy, yy + .25, -.2, -.12, shut:Lerp(Color3.new(0, 0, 0), .2), M.Wood) end
			-- kepenk menteseleri
			for _, yy in ipairs({ sill + .35, wtop - .45 }) do
				local hx0 = (sx < 0) and (-w / 2 - .5) or (w / 2 + .05)
				B(m, wcf, hx0, hx0 + .45, yy, yy + .15, -.26, -.2, rgb(40, 40, 44), M.Metal)
			end
		end
		if o2 and o2.box then
			-- cicek saksisi kutusu (pencere altinda) + toprak + cicekler
			B(m, wcf, -w / 2 - .1, w / 2 + .1, sill - 1.1, sill - .45, -1.0, 0, rgb(110, 74, 46), M.WoodPlanks)
			B(m, wcf, -w / 2, w / 2, sill - .45, sill - .4, -.9, -.1, rgb(60, 44, 32), M.Ground)
			local fc = { rgb(220, 60, 70), rgb(250, 200, 60), rgb(240, 240, 240), rgb(200, 90, 200) }
			for k = 0, 5 do
				local fx = -w / 2 + .3 + k * (w - .6) / 5
				B(m, wcf, fx - .04, fx + .04, sill - .4, sill - .17, -.54, -.46, rgb(66, 128, 52), M.Grass)
				B(m, wcf, fx - .17, fx + .17, sill - .17, sill - .05, -.67, -.37, fc[(k % 4) + 1], M.Fabric)
			end
			-- iki demir braket
			for _, bx in ipairs({ -w / 2 + .3, w / 2 - .5 }) do B(m, wcf, bx, bx + .2, sill - 1.6, sill - 1.1, -.6, 0, rgb(40, 40, 44), M.Metal) end
		end
	end
	for _, xc in ipairs({ -hw + 4.7, hw - 4.7 }) do
		window(cf * CF(xc, 0, -hd), 3, { box = true })
		window(cf * CF(xc, 0, hd) * ANG(0, PI, 0), 3)
	end
	window(cf * CF(-hw, 0, 0) * ANG(0, PI / 2, 0), 4)
	window(cf * CF(hw, 0, 0) * ANG(0, -PI / 2, 0), 4)
	-- cati: iki dik ucgen kama (beşik cati) + ahsap kiremit siralari + saçak / alin tahtalari
	local E, Hr = hw + 1.6, (hw + 1.6) * .62
	local rz0, rz1 = -hd - PD - .4, hd
	-- veranda direkleri (kutuk) + korkuluk kutukleri + ust kiris
	local pz = -hd - PD + .9
	local yR1, yR2 = FT + .55, FT + 2.75          -- duvar kutuk merkez kotlari (k = 0 ve k = 2): uclar kutuge teget
	for _, sx in ipairs({ -1, 1 }) do
		local px = sx * (hw - 1.4)
		CY(m, cf, "y", px, FT, pz, yb - FT, .9, I.logD, M.Wood)
		-- yan korkuluk: direkten duvar yuzune (iki kat) + dikmeler
		for _, yy in ipairs({ yR1, yR2 }) do CY(m, cf, "z", px, yy, pz + .45, (-hd) - (pz + .45), .5, I.log, M.Wood) end
		for z = pz + 1.0, -hd - .5, .85 do CY(m, cf, "y", px, yR1 + .25, z, (yR2 - .25) - (yR1 + .25), .24, I.logL, M.Wood) end
		-- on korkuluk: direkten merdiven baba diregine
		local nx = sx * 3.0
		CY(m, cf, "y", nx, FT, pz, 3.6, .6, I.logD, M.Wood)
		CY(m, cf, "y", nx, FT + 3.6, pz, .12, .7, rgb(120, 84, 52), M.Wood)
		local xa, xb = math.min(px, nx) + .45, math.max(px, nx) - .45
		if sx < 0 then xa, xb = math.min(px, nx) + .45, math.max(px, nx) - .3 else xa, xb = math.min(px, nx) + .3, math.max(px, nx) - .45 end
		for _, yy in ipairs({ yR1, yR2 }) do CY(m, cf, "x", xa, yy, pz, xb - xa, .5, I.log, M.Wood) end
		for x = xa + .6, xb - .4, .85 do CY(m, cf, "y", x, yR1 + .25, pz, (yR2 - .25) - (yR1 + .25), .24, I.logL, M.Wood) end
	end
	TRI(m, cf, 0, yb, -E, Hr, rz0, rz1, I.roofD, M.WoodPlanks)
	TRI(m, cf, 0, yb, E, Hr, rz0, rz1, I.roofD, M.WoodPlanks)
	roofRows(m, cf, E, Hr, yb, rz0, rz1, 1.0, rgb(98, 66, 46), rgb(82, 54, 38), M.WoodPlanks, .14, .8)
	-- alin (barge) tahtalari + asik kutuk uclari (on ve arka beşik)
	do
		local Ls0 = math.sqrt(E * E + Hr * Hr)
		for _, zz in ipairs({ { rz0 - .25, rz0 }, { rz1, rz1 + .25 } }) do
			for _, sgn in ipairs({ -1, 1 }) do
				local Pe = Vector2.new(sgn * E, yb)
				local xe = (zz[1] > 0) and 1.9 or .7
				local Pt = Vector2.new(sgn * xe, yb + Hr * (1 - xe / E))
				local u = (Pt - Pe).Unit
				local nn = Vector2.new(sgn * Hr, E) / Ls0
				local bh = .5
				local c = (Pe + Pt) / 2 - nn * (bh / 2)
				local len = (Pt - Pe).Magnitude
				local Y3 = V(nn.X, nn.Y, 0)
				local Z3 = V(u.X, u.Y, 0) * -1
				local X3 = Y3:Cross(Z3)
				local f = cf * CFrame.fromMatrix(V(c.X, c.Y, 0), X3, Y3, Z3) * CFrame.fromMatrix(V(), V(0, 0, 1), V(0, 1, 0), V(-1, 0, 0))
				B(m, cf * CFrame.fromMatrix(V(c.X, c.Y, (zz[1] + zz[2]) / 2), X3, Y3, Z3), -(zz[2] - zz[1]) / 2, (zz[2] - zz[1]) / 2, -bh / 2, bh / 2, -len / 2, len / 2, rgb(70, 46, 32), M.Wood)
			end
		end
		for _, ex in ipairs({ -E * .55, -E * .2, E * .2, E * .55 }) do
			local ys = yb + Hr * (1 - math.abs(ex) / E)
			local yc = ys - .62 - .45 - .1
			if yc - .45 > yb + .05 then
				CY(m, cf, "z", ex, yc, rz0 - .9, .9, .9, I.logD, M.Wood)
				endGrain(m, cf * V(ex, yc, rz0 - .9), cf:VectorToWorldSpace(V(0, 0, -1)), .9, { nocrack = true })
			end
		end
	end
	CY(m, cf, "z", 0, yb + Hr + .45, rz0, rz1 - rz0, .9, I.logD, M.Wood)
	for _, sx in ipairs({ -1, 1 }) do
		B(m, cf, (sx < 0) and (-E - .2) or E, (sx < 0) and -E or (E + .2), yb - .6, yb, rz0, rz1, I.logD, M.Wood)
	end
	-- tas baca (arka, disarida) + ic ocak
	local bz = hd
	B(m, cf, -2.2, 2.2, 0, FT, bz + .3, bz + 3.4, I.stoneD, M.Cobble)
	B(m, cf, -2.0, 2.0, FT, yb - 2, bz, bz + 3.2, I.stone, M.Cobble)
	B(m, cf, -1.5, 1.5, yb - 2, yb + Hr + 2.5, bz, bz + 2.6, I.stone, M.Cobble)
	B(m, cf, -1.8, 1.8, yb + Hr + 2.5, yb + Hr + 3.0, bz - .3, bz + 2.9, I.stoneD, M.Slate)
	-- ic ocak: dar, alcak, tas cerceve + ahsap rafli; ic izgarada kucuk kutukler ve kucuk ates
	local fz = hd - T
	local stoneF = rgb(112, 106, 98)
	B(m, cf, -2.2, 2.2, FT + .2, FT + .4, fz - 1.6, fz, rgb(84, 80, 76), M.Slate)
	for _, sx in ipairs({ -1, 1 }) do
		B(m, cf, sx > 0 and 1.2 or -1.9, sx > 0 and 1.9 or -1.2, FT + .4, FT + 3.6, fz - 1.1, fz, stoneF, M.Cobble)
	end
	B(m, cf, -1.9, 1.9, FT + 3.6, FT + 4.2, fz - 1.1, fz, stoneF:Lerp(Color3.new(0, 0, 0), .1), M.Cobble)
	B(m, cf, -1.2, 1.2, FT + .4, FT + 3.6, fz - .3, fz, rgb(34, 30, 28), M.Slate)
	B(m, cf, -2.3, 2.3, FT + 4.2, FT + 4.6, fz - 1.3, fz, I.logD, M.Wood)
	-- izgara (dort cubuk + iki ayak) + kutukler + ates
	for _, x in ipairs({ -.8, .8 }) do B(m, cf, x - .06, x + .06, FT + .4, FT + .75, fz - 1.0, fz - .4, rgb(40, 40, 44), M.Metal) end
	for k = 0, 3 do
		local z = fz - .95 + k * .17
		B(m, cf, -.86, .86, FT + .75, FT + .82, z - .03, z + .03, rgb(40, 40, 44), M.Metal)
	end
	CY(m, cf, "x", -.7, FT + .82 + .2, fz - .75, 1.4, .4, I.barkD, M.Wood)
	CY(m, cf, "x", -.65, FT + .82 + .4 + .18, fz - .75, 1.3, .36, I.bark, M.Wood)
	local fs = B(m, cf, -.3, .3, FT + 1.2, FT + 1.5, fz - .7, fz - .5, I.fire, M.Neon, { tr = 1, nc = true, nq = true, noshadow = true, name = "FireSource" })
	local fi = Instance.new("Fire") fi.Size = 2.2 fi.Heat = 4 fi.Color = Color3.fromRGB(255, 130, 50) fi.SecondaryColor = Color3.fromRGB(255, 200, 90) fi.Parent = fs
	addLight(fs, nil, 14, .8, I.glow)
	return m, { W = W + 2 * OV, D = D + 2 * OV + 3.4, FT = FT, yb = yb, Hr = Hr }
end

-- -------------------------------------------------------------------------------- KANVAS DUVAR CADIRI (safari)
function OBJ.WallTent(cf, par, o)
	o = o or {}
	local m = model("WallTent", par)
	local W, D, WH = o.w or 16, o.d or 13, 7.2
	local hw, hd = W / 2, D / 2
	local cv = o.col or I.canvas
	local PF = .8
	-- ahsap platform: kirisler + doseme tahtalari
	for _, x in ipairs({ -hw + .3, 0, hw - 1.1 }) do B(m, cf, x - (x == 0 and .4 or 0), x + (x == 0 and .4 or .8), 0, PF - .2, -hd - .8, hd + .3, I.plankD, M.Wood) end
	local n = math.floor((D + 1.1) / 1.0)
	local pw = (D + 1.1) / n
	for i = 0, n - 1 do
		local z0 = -hd - .8 + i * pw
		B(m, cf, -hw - .3, hw + .3, PF - .2, PF, z0, z0 + pw, (i % 2 == 0) and I.plank or I.plankD, M.WoodPlanks)
	end
	local t = .15
	local DWd, DHt = 3.6, 6.4
	-- duvarlar (platformun ustunde)
	B(m, cf, -hw, -DWd / 2, PF, PF + WH, -hd, -hd + t, cv, M.Fabric)
	B(m, cf, DWd / 2, hw, PF, PF + WH, -hd, -hd + t, cv, M.Fabric)
	B(m, cf, -DWd / 2, DWd / 2, PF + DHt, PF + WH, -hd, -hd + t, cv, M.Fabric)
	B(m, cf, -hw, hw, PF, PF + WH, hd - t, hd, cv, M.Fabric)
	B(m, cf, -hw, -hw + t, PF, PF + WH, -hd + t, hd - t, cv, M.Fabric)
	B(m, cf, hw - t, hw, PF, PF + WH, -hd + t, hd - t, cv, M.Fabric)
	-- toplanmis kapi kanatlari (kapinin iki yaninda, dis yuzde)
	for _, sx in ipairs({ -1, 1 }) do
		local xa = (sx < 0) and (-DWd / 2 - 1.0) or (DWd / 2)
		B(m, cf, xa, xa + 1.0, PF + 1.2, PF + DHt, -hd - .5, -hd, cv:Lerp(Color3.new(0, 0, 0), .08), M.Fabric)
	end
	-- cati (iki kama) + kanvas seritleri
	local E, Hr = hw + .7, (hw + .7) * .55
	local yb = PF + WH
	TRI(m, cf, 0, yb, -E, Hr, -hd - .7, hd + .7, cv, M.Fabric)
	TRI(m, cf, 0, yb, E, Hr, -hd - .7, hd + .7, cv, M.Fabric)
	roofRows(m, cf, E, Hr, yb, -hd - .7, hd + .7, 2.4, cv, cv:Lerp(Color3.new(0, 0, 0), .07), M.Fabric, .08)
	-- ic: iki portatif yatak, sandik, katlanir masa, fener
	local yF = PF
	for _, x in ipairs({ -hw + 1.6, hw - 4.0 }) do
		for _, px in ipairs({ x, x + 2.25 }) do for _, pz in ipairs({ -1.6, 4.4 }) do B(m, cf, px, px + .15, yF, yF + 1.6, pz, pz + .15, I.ironL, M.Metal) end end
		B(m, cf, x, x + 2.4, yF + 1.6, yF + 1.9, -1.6, 4.55, I.canvasG, M.Fabric)
		B(m, cf, x + .2, x + 2.2, yF + 1.9, yF + 2.3, -1.4, 4.35, rgb(120, 46, 40), M.Fabric)
		B(m, cf, x + .4, x + 2.0, yF + 2.3, yF + 2.7, 3.2, 4.2, I.chink, M.Fabric)
	end
	B(m, cf, -1.2, 1.2, yF, yF + 1.8, hd - t - 1.6, hd - t, I.plankD, M.Wood)
	B(m, cf, -1.3, 1.3, yF + 1.8, yF + 2.0, hd - t - 1.7, hd - t, I.iron, M.Metal)
	local lt = B(m, cf, -.3, .3, yF + 2.0, yF + 2.7, hd - t - 1.2, hd - t - .6, I.glow, M.Neon)
	addLight(lt, nil, 12, .6, I.glow)
	return m, { W = W + .6, D = D + 1.4 }
end

-- -------------------------------------------------------------------------------- A CADIR
-- egimli kanvas paneller (yalnizca alt ic kenarda yere ve ustte sirt direginin yan yuzune degerler),
-- arka ucgen kapali; on: acik (toplu kanatlar) ya da kapali (gecilebilir kanat: saklanma yeri)
function OBJ.ATent(cf, par, o)
	o = o or {}
	local m = model(o.hide and "HideTent" or "Tent", par)
	local W, L, Hh = o.w or 8, o.l or 10, o.h or 6.6
	local cv = o.col or I.canvasO
	local cvD = cv:Lerp(Color3.new(0, 0, 0), .15)
	local hl = L / 2
	local pw, ph = .16, .32
	local th = .12
	-- zemin brandasi
	B(m, cf, -W / 2 + .2, W / 2 - .2, 0, .05, -hl, hl, cvD, M.Fabric)
	-- sirt diregi (uclarda ucgenlere temas) + iki dikme (on / arka ucgenlerin icinde degil: ortada)
	local Yp = Hh - ph / 2
	B(m, cf, -pw, pw, Hh - ph, Hh, -hl + th, hl - th, I.plankD, M.Wood)
	-- paneller
	for _, sx in ipairs({ -1, 1 }) do
		local Q0 = Vector2.new(sx * W / 2, 0)
		local Q1 = Vector2.new(sx * pw, Yp)
		local Lp = (Q1 - Q0).Magnitude
		local s2 = (Q1 - Q0) / Lp
		local n2 = Vector2.new(sx * s2.Y, -sx * s2.X)
		if n2.Y < 0 then n2 = -n2 end
		local ctr = (Q0 + Q1) / 2 + n2 * (th / 2)
		local X3, Y3 = V(n2.X, n2.Y, 0), V(s2.X, s2.Y, 0)
		local Z3 = X3:Cross(Y3)
		B(m, cf * CFrame.fromMatrix(V(ctr.X, ctr.Y, 0), X3, Y3, Z3), -th / 2, th / 2, -Lp / 2, Lp / 2, -hl, hl, cv, M.Fabric)
		-- kazik + gergi (panel alt dis kenarinda yere cakili tahta kazik)
		for _, zz in ipairs({ -hl + .6, hl - .6 }) do
			B(m, cf, sx * (W / 2 + .35) - .08, sx * (W / 2 + .35) + .08, 0, .7, zz - .08, zz + .08, I.plankD, M.Wood)
		end
	end
	-- uc ucgenler: hipotenus panel ic yuzu dogrusunda
	local function endTri(z0, z1, nc)
		for _, sx in ipairs({ -1, 1 }) do
			local Q0 = Vector2.new(sx * W / 2, 0)
			local Q1 = Vector2.new(sx * pw, Yp)
			local yAt0 = Q0.Y + (Q1.Y - Q0.Y) * (0 - Q0.X) / (Q1.X - Q0.X)
			TRI(m, cf, 0, .05, sx * (W / 2) * (1 - .05 / yAt0), yAt0 - .05, z0, z1, cvD, M.Fabric, nc and { nc = true, name = "HideFlap" } or nil)
		end
	end
	endTri(hl - th, hl, false)
	if o.hide then endTri(-hl, -hl + th, true)
	else
		for _, sx in ipairs({ -1, 1 }) do
			B(m, cf, sx * (W / 2 - .9) - .45, sx * (W / 2 - .9) + .45, 0, 1.2, -hl - .9, -hl, cvD, M.Fabric)
		end
	end
	-- ic: uyku tulumlari + sirt cantasi
	B(m, cf, -W / 2 + 1.2, -.4, .05, .45, -hl + 1.5, hl - 1.2, rgb(52, 84, 120), M.Fabric)
	B(m, cf, .4, W / 2 - 1.2, .05, .45, -hl + 1.5, hl - 1.2, rgb(120, 52, 46), M.Fabric)
	B(m, cf, -.7, .7, .05, 1.6, hl - th - 1.0, hl - th, rgb(70, 86, 58), M.Fabric)
	return m, { W = W + .8, D = L + 2 }
end

-- -------------------------------------------------------------------------------- TUVALET KULUBESI (saklanma)
function OBJ.Outhouse(cf, par, o)
	local m = model("Outhouse", par)
	local W, D, H = 5, 5, 8.4
	B(m, cf, -W / 2 - .2, W / 2 + .2, 0, .5, -D / 2 - .2, D / 2 + .2, I.stoneD, M.Slate)
	local t = .3
	for _, sx in ipairs({ -1, 1 }) do
		B(m, cf, (sx < 0) and (-W / 2) or (W / 2 - t), (sx < 0) and (-W / 2 + t) or (W / 2), .5, H, -D / 2, D / 2, I.plank, M.WoodPlanks)
	end
	B(m, cf, -W / 2 + t, W / 2 - t, .5, H, D / 2 - t, D / 2, I.plankD, M.WoodPlanks)
	B(m, cf, -W / 2 + t, W / 2 - t, 7.4, H, -D / 2, -D / 2 + t, I.plankD, M.WoodPlanks)
	-- gecilebilir kapi (istem yok): kapali gorunur, icinden girilir
	B(m, cf, -W / 2 + t, W / 2 - t, .5, 7.4, -D / 2, -D / 2 + .2, I.plank, M.WoodPlanks, { nc = true, name = "HideDoor" })
	B(m, cf, -.35, .35, 5.6, 6.3, -D / 2 - .06, -D / 2, I.plankD, M.Wood, { nc = true })
	B(m, cf, W / 2 - t - .7, W / 2 - t - .5, 3.2, 3.8, -D / 2 - .1, -D / 2, I.iron, M.Metal, { nc = true })
	-- egimli tek yon cati (kama)
	TRI(m, cf * ANG(0, PI / 2, 0), D / 2 + .5, H, -(D + 1), 1.2, -W / 2 - .5, W / 2 + .5, I.roofD, M.WoodPlanks)
	B(m, cf, -W / 2 + t, W / 2 - t, .5, 2.2, D / 2 - t - 2, D / 2 - t, I.plankD, M.Wood)
	return m, { W = W + 1.2, D = D + 1.2 }
end

-- -------------------------------------------------------------------------------- KULUBE ICI (LogCabin ile ayni cerceve; doseme y = 1.2)
-- ranza, saklanma dolabi (gecilebilir kapaklar), masa + iki bank, raf, sandik, hali, asili fener, iki sandalye
function OBJ.CabinInterior(cf, par, o)
	o = o or {}
	local m = model("CabinInterior", par)
	local Y = 1.2
	local wd, wdD = I.plank, I.plankD
	-- ranza (sol arka)
	local bx0, bx1, bz0, bz1 = -9.85, -5.85, -.6, 6.8
	for _, x in ipairs({ bx0, bx1 - .4 }) do
		for _, z in ipairs({ bz0, bz1 - .4 }) do B(m, cf, x, x + .4, Y, Y + 7.4, z, z + .4, wdD, M.Wood) end
	end
	for _, yy in ipairs({ Y + 1.0, Y + 4.4 }) do
		B(m, cf, bx0 + .4, bx1 - .4, yy, yy + .3, bz0, bz0 + .4, wdD, M.Wood)
		B(m, cf, bx0 + .4, bx1 - .4, yy, yy + .3, bz1 - .4, bz1, wdD, M.Wood)
		B(m, cf, bx0, bx0 + .4, yy, yy + .3, bz0 + .4, bz1 - .4, wdD, M.Wood)
		B(m, cf, bx1 - .4, bx1, yy, yy + .3, bz0 + .4, bz1 - .4, wdD, M.Wood)
		B(m, cf, bx0 + .4, bx1 - .4, yy + .1, yy + .3, bz0 + .4, bz1 - .4, wd, M.WoodPlanks)
		B(m, cf, bx0 + .5, bx1 - .5, yy + .3, yy + .8, bz0 + .5, bz1 - .5, rgb(226, 214, 190), M.Fabric)
		B(m, cf, bx0 + .5, bx1 - .5, yy + .8, yy + .95, bz0 + .5, bz1 - 2.2, (yy < Y + 2) and rgb(128, 46, 40) or rgb(52, 84, 120), M.Fabric)
		B(m, cf, bx0 + .9, bx1 - .9, yy + .8, yy + 1.2, bz1 - 1.9, bz1 - .8, rgb(240, 236, 226), M.Fabric)
	end
	B(m, cf, bx0 + .4, bx1 - .4, Y + 7.0, Y + 7.4, bz0, bz0 + .4, wdD, M.Wood)
	for _, yy in ipairs({ Y + 1.9, Y + 2.9, Y + 3.9, Y + 5.6, Y + 6.6 }) do B(m, cf, bx1 - .3, bx1, yy, yy + .15, bz0 + .4, bz0 + 1.4, wdD, M.Wood) end
	-- saklanma dolabi (sag arka; kapaklari gecilebilir, -X yonune bakar)
	local dx0, dx1, dz0, dz1 = 6.0, 9.85, 1.8, 6.8
	local DH2 = 7.6
	B(m, cf, dx0 + .1, dx1, Y, Y + .3, dz0, dz1, wdD, M.Wood)
	B(m, cf, dx0, dx1, Y + DH2 - .3, Y + DH2, dz0, dz1, wdD, M.Wood)
	B(m, cf, dx0, dx1, Y + .3, Y + DH2 - .3, dz0, dz0 + .25, wd, M.WoodPlanks)
	B(m, cf, dx0, dx1, Y + .3, Y + DH2 - .3, dz1 - .25, dz1, wd, M.WoodPlanks)
	B(m, cf, dx1 - .2, dx1, Y + .3, Y + DH2 - .3, dz0 + .25, dz1 - .25, wdD, M.Wood)
	local mz = (dz0 + dz1) / 2
	for _, q in ipairs({ { dz0 + .25, mz - .02 }, { mz + .02, dz1 - .25 } }) do
		B(m, cf, dx0, dx0 + .15, Y + .3, Y + DH2 - .3, q[1], q[2], wd, M.WoodPlanks, { nc = true, name = "HideDoor" })
		B(m, cf, dx0 - .1, dx0, Y + 3.4, Y + 4.4, (q[1] < mz) and (mz - .4) or (mz + .2), (q[1] < mz) and (mz - .2) or (mz + .4), I.iron, M.Metal, { nc = true })
	end
	B(m, cf, dx0 + .6, dx1 - .2, Y + DH2 - 1.4, Y + DH2 - 1.3, mz - .05, mz + .05, I.ironL, M.Metal, { nc = true })
	for i, c in ipairs({ rgb(120, 52, 40), rgb(70, 86, 58), rgb(52, 84, 110) }) do
		local x = dx0 + .7 + (i - 1) * 1.0
		B(m, cf, x, x + .7, Y + DH2 - 4.2, Y + DH2 - 1.4, mz - .7, mz + .7, c, M.Fabric, { nc = true })
	end
	-- masa + banklar (sag on)
	local tx0, tx1, tz0, tz1 = 3.6, 8.6, -4.6, -1.8
	for _, x in ipairs({ tx0 + .3, tx1 - .7 }) do for _, z in ipairs({ tz0 + .3, tz1 - .7 }) do B(m, cf, x, x + .4, Y, Y + 2.6, z, z + .4, wdD, M.Wood) end end
	B(m, cf, tx0, tx1, Y + 2.6, Y + 2.9, tz0, tz1, wd, M.WoodPlanks)
	for _, q in ipairs({ { tz0 - 1.3, tz0 - .3 }, { tz1 + .3, tz1 + 1.3 } }) do
		for _, x in ipairs({ tx0 + .4, tx1 - .8 }) do B(m, cf, x, x + .4, Y, Y + 1.5, q[1] + .2, q[2] - .2, wdD, M.Wood) end
		B(m, cf, tx0, tx1, Y + 1.5, Y + 1.8, q[1], q[2], wd, M.WoodPlanks)
	end
	B(m, cf, 4.4, 5.0, Y + 2.9, Y + 3.5, -3.6, -3.0, I.iron, M.Metal)
	B(m, cf, 6.2, 7.2, Y + 2.9, Y + 2.96, -3.8, -2.8, rgb(226, 222, 210), M.Marble)
	local lp = B(m, cf, 7.6, 8.1, Y + 2.9, Y + 3.7, -2.6, -2.1, I.glow, M.Neon)
	-- raf (sol on duvar) + kavanozlar / kitaplar
	for _, z in ipairs({ -6.4, -2.75 }) do B(m, cf, -9.85, -9.0, Y, Y + 7.2, z, z + .15, wdD, M.Wood) end
	for _, yy in ipairs({ Y + .3, Y + 3.4, Y + 5.0, Y + 6.6 }) do B(m, cf, -9.85, -9.0, yy, yy + .15, -6.25, -2.75, wdD, M.Wood) end
	local r = lcg(o.seed or 3)
	for _, yy in ipairs({ Y + 3.55, Y + 5.15 }) do
		local z = -6.15
		while z < -3.35 do
			local w = r(.3, .6)
			B(m, cf, -9.75, -9.15, yy, yy + r(.5, 1.0), z, z + w, ({ rgb(140, 60, 40), rgb(60, 90, 120), rgb(200, 180, 120), rgb(90, 110, 70) })[irand(r, 1, 4)], M.Fabric)
			z = z + w + .08
		end
	end
	-- sandik (ranzanin ayak ucunda), hali, sandalyeler
	B(m, cf, -9.5, -6.5, Y, Y + 1.6, -2.4, -1.0, wdD, M.Wood)
	B(m, cf, -9.6, -6.4, Y + 1.6, Y + 1.8, -2.5, -.9, I.iron, M.Metal)
	B(m, cf, -4.0, 2.6, Y, Y + .04, -1.6, 1.8, rgb(140, 60, 44), M.Fabric)
	for _, x in ipairs({ -4.6, 3.2 }) do
		for _, px in ipairs({ x, x + 1.3 }) do for _, pz in ipairs({ 2.0, 3.3 }) do B(m, cf, px, px + .2, Y, Y + 1.6, pz, pz + .2, wdD, M.Wood) end end
		B(m, cf, x, x + 1.5, Y + 1.6, Y + 1.8, 2.0, 3.5, wd, M.WoodPlanks)
		B(m, cf, x, x + 1.5, Y + 1.8, Y + 3.8, (x < 0) and 2.0 or 3.3, (x < 0) and 2.2 or 3.5, wd, M.WoodPlanks)
	end
	-- asili fener (cati alti duz tavana zincir)
	local yb = o.yb or 11.8
	B(m, cf, -.05, .05, yb - 2.2, yb, -.05, .05, I.iron, M.Metal)
	B(m, cf, -.45, .45, yb - 2.4, yb - 2.2, -.45, .45, I.iron, M.Metal)
	local g = B(m, cf, -.35, .35, yb - 3.4, yb - 2.4, -.35, .35, I.glow, M.Neon)
	B(m, cf, -.45, .45, yb - 3.6, yb - 3.4, -.45, .45, I.iron, M.Metal)
	addLight(g, nil, 22, .9, I.glow)
	return m
end

-- =====================================================================================================
-- KAMP OBJELERI: kamp otobusu, dev kamp atesi, kutuk banklar, kameriye + uzun yemek masasi, mangal, sandik,
-- fici, iskele + sandal, fener diregi, tabela (yazisiz), odun yigini, bayrak diregi, piknik masasi, kutuk + balta
-- =====================================================================================================
local function oct(par, cf, r, y0, y1, col, mat, o)
	CHB(par, cf, -r, r, y0, y1, -r, r, r * .586, col, mat, o)
end

-- -------------------------------------------------------------------------------- KAMP OTOBUSU (on -Z)
function OBJ.CampBus(cf, par, o)
	o = o or {}
	local m = model("CampBus", par)
	local cream, green, yel = I.busC, o.col or I.busG, I.busY
	local dark = rgb(40, 42, 44)
	local Z0, Z1, ZH = -19, 18.8, -14      -- arka uc, on (kaput onu), kabin onu
	-- tekerlekler (sekizgen) + jant + aks
	local R = 1.8
	for _, zw in ipairs({ -15.6, 11.5 }) do
		for _, sx in ipairs({ -1, 1 }) do
			local xc = sx * 3.65
			oct(m, cf * CF(xc, R, zw) * ANG(0, 0, PI / 2), R, -.6, .6, I.tire, M.Rubber)
			B(m, cf, (sx < 0) and -4.35 or 4.25, (sx < 0) and -4.25 or 4.35, R - .55, R + .55, zw - .55, zw + .55, C.chrome, M.Metal)
			B(m, cf, (sx < 0) and -3.05 or 2.75, (sx < 0) and -2.75 or 3.05, R - .2, R + .2, zw - .2, zw + .2, dark, M.Metal)
		end
	end
	-- sasi kirisleri
	for _, sx in ipairs({ -1, 1 }) do B(m, cf, (sx < 0) and -2.75 or 2.25, (sx < 0) and -2.25 or 2.75, 1.4, 3.9, -18.5, 18.5, dark, M.Metal) end
	-- kaput (motor) + camurluklar + izgara + farlar + tampon
	B(m, cf, -3.6, 3.6, 3.9, 7.6, -19, ZH, yel, M.Metal)
	B(m, cf, -3.3, 3.3, 7.6, 7.9, -18.6, ZH, yel, M.Metal)
	for _, sx in ipairs({ -1, 1 }) do
		B(m, cf, (sx < 0) and -4.3 or 3.6, (sx < 0) and -3.6 or 4.3, 3.9, 4.7, -17.8, ZH, yel, M.Metal)
	end
	B(m, cf, -2.1, 2.1, 4.3, 7.1, -19.12, -19, dark, M.Metal)
	for i = 0, 6 do B(m, cf, -2.0, 2.0, 4.45 + i * .38, 4.6 + i * .38, -19.2, -19.12, C.chrome, M.Metal) end
	for _, sx in ipairs({ -1, 1 }) do
		local hl = B(m, cf, (sx < 0) and -3.3 or 2.5, (sx < 0) and -2.5 or 3.3, 5.6, 6.4, -19.12, -19, rgb(255, 244, 214), M.Neon)
		if sx > 0 then addLight(hl, Enum.NormalId.Front, 26, .8, rgb(255, 240, 210), 70) end
	end
	B(m, cf, -4.3, 4.3, 3.3, 4.2, -19.7, -19, C.chrome, M.Metal)
	-- doseme + alt etekler (teker kemerleri disinda)
	B(m, cf, -4.25, 4.25, 3.9, 4.2, ZH, Z1, dark, M.Metal)
	for _, sx in ipairs({ -1, 1 }) do
		local x0, x1 = (sx < 0) and -4.25 or 4.05, (sx < 0) and -4.05 or 4.25
		B(m, cf, x0, x1, 2.2, 3.9, -13.4, 9.3, green, M.Metal)
		B(m, cf, x0, x1, 2.2, 3.9, 13.7, Z1, green, M.Metal)
	end
	-- yan duvarlar: alt panel, serit, pencere dikmeleri + cam, ust bant; sagda kapi boslugu
	local WT, WB, TOP = 7.0, 10.2, 11.6
	local DZ0, DZ1 = -13.6, -10.6
	for _, sx in ipairs({ -1, 1 }) do
		local x0, x1 = (sx < 0) and -4.25 or 4.0, (sx < 0) and -4.0 or 4.25
		local xo0, xo1 = (sx < 0) and -4.32 or 4.25, (sx < 0) and -4.25 or 4.32
		local function low(a, b2)
			B(m, cf, x0, x1, 4.2, WT, a, b2, green, M.Metal)
			B(m, cf, xo0, xo1, 6.5, 6.8, a, b2, yel, M.Metal)
		end
		if sx > 0 then low(DZ1, Z1) else low(ZH, Z1) end
		B(m, cf, x0, x1, WB, TOP, (sx > 0) and DZ1 or ZH, Z1, cream, M.Metal)
		if sx > 0 then
			B(m, cf, x0, x1, 4.2, TOP, ZH, DZ0, cream, M.Metal)
			B(m, cf, x0, x1, 10.6, TOP, DZ0, DZ1, cream, M.Metal)
		end
		local z = (sx > 0) and DZ1 or ZH
		local pw, ww = .6, 3.2
		while z + pw <= Z1 + 1e-3 do
			B(m, cf, x0, x1, WT, WB, z, z + pw, cream, M.Metal)
			local za = z + pw
			local zb = math.min(za + ww, Z1)
			if zb - za > .4 then
				local g = B(m, cf, x0 + .1, x1 - .1, WT, WB, za, zb, I.glass, M.Glass, { tr = .4, ref = .1 })
				g:SetAttribute("Unbreakable", true)
			end
			z = zb
			if zb >= Z1 - 1e-3 then break end
		end
	end
	-- on duvar (gosterge paneli + on cam) ve arka duvar (acil kapi + stop lambalari)
	B(m, cf, -4.0, 4.0, 4.2, 7.6, ZH, ZH + .25, cream, M.Metal)
	for _, x in ipairs({ -4.0, -.15, 3.55 }) do B(m, cf, x, x + ((x == -.15) and .3 or .45), 7.6, 11.0, ZH, ZH + .25, cream, M.Metal) end
	for _, q in ipairs({ { -3.55, -.15 }, { .15, 3.55 } }) do
		local g = B(m, cf, q[1], q[2], 7.6, 11.0, ZH + .08, ZH + .17, I.glass, M.Glass, { tr = .4, ref = .1 })
		g:SetAttribute("Unbreakable", true)
	end
	B(m, cf, -4.0, 4.0, 11.0, TOP, ZH, ZH + .25, cream, M.Metal)
	B(m, cf, -4.0, 4.0, 4.2, TOP, Z1 - .25, Z1, cream, M.Metal)
	B(m, cf, -1.8, 1.8, 5.0, 10.6, Z1, Z1 + .06, green, M.Metal)
	for _, sx in ipairs({ -1, 1 }) do
		B(m, cf, (sx < 0) and -3.8 or 3.0, (sx < 0) and -3.0 or 3.8, 5.2, 6.2, Z1, Z1 + .08, rgb(200, 30, 30), M.Neon)
	end
	B(m, cf, -4.3, 4.3, 3.3, 4.2, Z1, Z1 + .6, C.chrome, M.Metal)
	-- cati + bagaj rafi + cantalar
	B(m, cf, -4.25, 4.25, TOP, TOP + .4, ZH - .3, Z1 + .2, cream, M.Metal)
	for _, sx in ipairs({ -1, 1 }) do
		for _, z in ipairs({ -8, 0, 8 }) do B(m, cf, sx * 3.2 - .1, sx * 3.2 + .1, TOP + .4, TOP + 1.0, z - .1, z + .1, dark, M.Metal) end
		B(m, cf, sx * 3.2 - .12, sx * 3.2 + .12, TOP + 1.0, TOP + 1.2, -8.2, 8.2, dark, M.Metal)
	end
	B(m, cf, -2.2, 0, TOP + .4, TOP + 1.6, -6, -2.6, rgb(120, 52, 40), M.Fabric)
	B(m, cf, .3, 2.4, TOP + .4, TOP + 1.3, -1.2, 2.6, rgb(52, 84, 110), M.Fabric)
	B(m, cf, -1.6, 1.2, TOP + .4, TOP + 1.8, 4.0, 7.2, I.canvasG, M.Fabric)
	-- aynalar
	for _, sx in ipairs({ -1, 1 }) do
		B(m, cf, (sx < 0) and -5.2 or 4.25, (sx < 0) and -4.25 or 5.2, 9.0, 9.15, ZH + .3, ZH + .5, dark, M.Metal)
		B(m, cf, (sx < 0) and -5.5 or 5.2, (sx < 0) and -5.2 or 5.5, 8.2, 9.6, ZH + .2, ZH + .6, dark, M.Metal)
	end
	-- dis basamaklar (kapi onunde) + katlanmis kapi kanatlari
	B(m, cf, 4.32, 5.5, 0, 1.4, DZ0, DZ1, rgb(70, 72, 74), M.Diamond)
	B(m, cf, 4.32, 5.0, 1.4, 2.8, DZ0, DZ1, rgb(70, 72, 74), M.Diamond)
	for _, q in ipairs({ { DZ0, DZ0 + .4 }, { DZ1 - .4, DZ1 } }) do
		local g = B(m, cf, 3.7, 4.0, 4.2, 10.4, q[1], q[2], I.glass, M.Glass, { tr = .4 })
		g:SetAttribute("Unbreakable", true)
	end
	-- ic: gosterge paneli, direksiyon, sofor koltugu, koltuk siralari, arka bolme (perdeli saklanma)
	B(m, cf, -4.0, 2.0, 4.2, 6.4, ZH + .25, ZH + 1.1, dark, M.Metal)
	B(m, cf, -2.7, -2.3, 6.4, 7.0, ZH + .6, ZH + 1.1, dark, M.Metal)
	B(m, cf, -3.3, -1.7, 7.0, 7.2, ZH + .5, ZH + 1.2, dark, M.Rubber)
	B(m, cf, -3.4, -1.6, 4.2, 5.8, -11.6, -10.0, rgb(60, 48, 40), M.Leather)
	B(m, cf, -3.4, -1.6, 5.8, 8.2, -10.0, -9.6, rgb(60, 48, 40), M.Leather)
	local z = -8.4
	while z + 1.9 <= 15.2 do
		for _, sx in ipairs({ -1, 1 }) do
			local x0, x1 = (sx < 0) and -4.0 or 1.2, (sx < 0) and -1.2 or 4.0
			B(m, cf, x0, x1, 4.2, 5.0, z + .2, z + 1.6, dark, M.Metal)
			B(m, cf, x0, x1, 5.0, 5.6, z, z + 1.6, rgb(118, 46, 40), M.Leather)
			B(m, cf, x0, x1, 5.0, 8.0, z + 1.6, z + 1.95, rgb(118, 46, 40), M.Leather)
		end
		z = z + 3.15
	end
	B(m, cf, -4.0, 4.0, 4.2, TOP, 15.4, 15.55, rgb(96, 70, 52), M.Fabric, { nc = true, name = "HideCurtain" })
	B(m, cf, -3.8, -1.4, 4.2, 6.0, 16.2, 18.4, rgb(70, 86, 58), M.Fabric)
	B(m, cf, 1.2, 3.8, 4.2, 5.4, 16.6, 18.4, rgb(120, 52, 40), M.Fabric)
	local lt = B(m, cf, -.3, .3, TOP - .1, TOP, 0, .6, rgb(255, 236, 200), M.Neon)
	addLight(lt, nil, 14, .5, rgb(255, 236, 200))
	return m, { W = 11, D = 40 }
end

-- -------------------------------------------------------------------------------- DEV KAMP ATESI
function OBJ.Bonfire(cf, par, o)
	o = o or {}
	local k = kit("Bonfire", cf, par, false, o.s or 1)
	k.ring(0, 0, 6.5, 1.6, 0, 1.2, 16, I.stoneD, M.Slate)
	k.ring(0, 0, 6.7, 1.2, 1.2, 2.0, 16, I.stone, M.Cobble, nil, PI / 16)
	k.b(-4.5, 4.5, 0, .1, -4.5, 4.5, rgb(52, 46, 42), M.Slate)
	-- capraz kutuk kafes (6 kat)
	for j = 0, 5 do
		local y0 = .1 + j * 1.1
		local col = (j % 2 == 0) and I.barkD or I.bark
		if j % 2 == 0 then
			for _, z in ipairs({ -2.4, 2.4 }) do k.b(-3.6, 3.6, y0, y0 + 1.1, z - .55, z + .55, col, M.Wood) end
		else
			for _, x in ipairs({ -2.4, 2.4 }) do k.b(x - .55, x + .55, y0, y0 + 1.1, -3.6, 3.6, col, M.Wood) end
		end
	end
	-- korlar + alevler (kafesin icinde ve ustunde)
	k.b(-1.8, 1.8, .1, .45, -1.8, 1.8, I.ember, M.Neon)
	local f1 = k.b(-1.5, 1.5, .45, 3.9, -1.5, 1.5, I.fire, M.Neon, { tr = .08 })
	local f2 = k.b(-1.1, 1.1, 3.9, 6.9, -1.1, 1.1, rgb(255, 170, 60), M.Neon, { tr = .12 })
	local f3 = k.b(-.6, .6, 6.9, 9.6, -.6, .6, I.fireY, M.Neon, { tr = .2 })
	for _, q in ipairs({ { 1.1, 1.1, 1.4 }, { -1.5, 1.1, 1.0 }, { -1.5, -1.5, 1.2 }, { 1.1, -1.5, .8 } }) do
		k.b(q[1], q[1] + .4, 3.9, 3.9 + q[3], q[2], q[2] + .4, I.fireY, M.Neon, { tr = .15 })
	end
	for _, f in ipairs({ f1, f2 }) do
		local fi = Instance.new("Fire")
		fi.Size = (f == f1) and 20 or 13
		fi.Heat = 12
		fi.Color = Color3.fromRGB(255, 120, 40)
		fi.SecondaryColor = Color3.fromRGB(255, 200, 80)
		fi.Parent = f
	end
	addLight(f2, nil, 56, 2.6, rgb(255, 150, 70))
	addLight(f1, nil, 22, 1.4, rgb(255, 120, 50))
	if f3 then
		local pe = Instance.new("ParticleEmitter")
		pe.Rate = 6
		pe.Lifetime = NumberRange.new(1.5, 2.5)
		pe.Speed = NumberRange.new(4, 7)
		pe.SpreadAngle = Vector2.new(18, 18)
		pe.Size = NumberSequence.new(.25, 0)
		pe.LightEmission = 1
		pe.Color = ColorSequence.new(Color3.fromRGB(255, 170, 70))
		pe.Parent = f3
	end
	return k.m, { R = 8.2 }
end

-- -------------------------------------------------------------------------------- KUTUK BANK (kare kereste; oturan -Z'ye bakar)
function OBJ.LogBench(cf, par, o)
	o = o or {}
	local k = kit("LogBench", cf, par)
	local L = o.l or 7
	for _, x in ipairs({ -L / 2 + .8, L / 2 - .8 }) do k.b(x - .5, x + .5, 0, 1.0, -.6, .6, I.barkD, M.Wood) end
	k.b(-L / 2, L / 2, 1.0, 1.9, -.8, .8, I.log, M.Wood)
	k.b(-L / 2 + .2, L / 2 - .2, 1.9, 2.0, -.7, .7, I.logL, M.Wood)
	return k.m
end

-- -------------------------------------------------------------------------------- KAMERIYE + UZUN AHSAP YEMEK MASASI (sirt x boyunca)
function OBJ.Pavilion(cf, par, o)
	o = o or {}
	local m = model("DiningPavilion", par)
	local L, Wd, PH = o.l or 52, o.w or 16, 12
	local hl, hw = L / 2, Wd / 2
	local xs = {}
	local np = 7
	for i = 0, np - 1 do xs[#xs + 1] = -hl + .5 + i * (L - 1) / (np - 1) end
	for _, x in ipairs(xs) do
		for _, sz in ipairs({ -1, 1 }) do
			local z = sz * (hw - .5)
			B(m, cf, x - .8, x + .8, 0, .6, z - .8, z + .8, I.stoneD, M.Slate)
			B(m, cf, x - .5, x + .5, .6, PH, z - .5, z + .5, I.logD, M.Wood)
		end
		-- capraz bag kirisi (iki uzun kirisin arasinda)
		B(m, cf, x - .4, x + .4, PH, PH + 1.0, -hw + 1.0, hw - 1.0, I.log, M.Wood)
	end
	for _, sz in ipairs({ -1, 1 }) do
		local z = sz * (hw - .5)
		B(m, cf, -hl, hl, PH, PH + 1.0, z - .5, z + .5, I.log, M.Wood)
	end
	-- cati (sirt x boyunca)
	local cfr = cf * ANG(0, PI / 2, 0)
	local E, Hr = hw + 1.6, (hw + 1.6) * .5
	local yb = PH + 1.0
	TRI(m, cfr, 0, yb, -E, Hr, -hl - 1.2, hl + 1.2, I.roofD, M.WoodPlanks)
	TRI(m, cfr, 0, yb, E, Hr, -hl - 1.2, hl + 1.2, I.roofD, M.WoodPlanks)
	roofRows(m, cfr, E, Hr, yb, -hl - 1.2, hl + 1.2, 1.2, I.roof, I.roofD, M.WoodPlanks, .14)
	-- asili fenerler (bag kirislerinin altindan zincirle)
	for i, x in ipairs(xs) do
		if i > 1 and i < np then
			B(m, cf, x - .05, x + .05, PH - 2.6, PH, -.05, .05, I.iron, M.Metal)
			B(m, cf, x - .45, x + .45, PH - 2.8, PH - 2.6, -.45, .45, I.iron, M.Metal)
			local lt = B(m, cf, x - .35, x + .35, PH - 3.8, PH - 2.8, -.35, .35, I.glow, M.Neon)
			B(m, cf, x - .45, x + .45, PH - 4.0, PH - 3.8, -.45, .45, I.iron, M.Metal)
			if i % 2 == 0 then addLight(lt, nil, 18, .9, I.glow) end
		end
	end
	-- uzun masa: sehpa ayaklari + kusak + uc tahta ust
	local TL, TD, TY = L - 8, 4.6, 3.3
	local legX = {}
	for i = 0, 5 do legX[#legX + 1] = -TL / 2 + 1.2 + i * (TL - 2.4) / 5 end
	for _, x in ipairs(legX) do
		B(m, cf, x - .3, x + .3, 0, .3, -TD / 2 + .2, TD / 2 - .2, I.plankD, M.Wood)
		B(m, cf, x - .3, x + .3, .3, TY - .6, -.4, .4, I.plankD, M.Wood)
		B(m, cf, x - .3, x + .3, TY - .6, TY - .3, -TD / 2 + .3, TD / 2 - .3, I.plankD, M.Wood)
	end
	for i = 1, #legX - 1 do B(m, cf, legX[i] + .3, legX[i + 1] - .3, 1.2, 1.7, -.25, .25, I.plankD, M.Wood) end
	for j = 0, 2 do
		local z0 = -TD / 2 + j * TD / 3
		B(m, cf, -TL / 2, TL / 2, TY - .3, TY, z0 + .01, z0 + TD / 3 - .01, (j == 1) and I.plank or I.logL, M.WoodPlanks)
	end
	-- banklar (iki yanda)
	for _, sz in ipairs({ -1, 1 }) do
		local zc = sz * (TD / 2 + 1.5)
		for _, x in ipairs(legX) do B(m, cf, x - .3, x + .3, 0, 1.8, zc - .5, zc + .5, I.plankD, M.Wood) end
		B(m, cf, -TL / 2, TL / 2, 1.8, 2.1, zc - .7, zc + .7, I.plank, M.WoodPlanks)
	end
	-- sofra: tabaklar, bardaklar, ekmek, surahiler, mumlar
	local nset = math.floor(TL / 3.4)
	for i = 0, nset - 1 do
		local x = -TL / 2 + 1.7 + i * 3.4
		for _, sz in ipairs({ -1, 1 }) do
			local zc = sz * 1.5
			B(m, cf, x - .5, x + .5, TY, TY + .06, zc - .45, zc + .45, rgb(232, 228, 216), M.Marble)
			B(m, cf, x + .7, x + 1.0, TY, TY + .5, zc - .15 * sz - .15, zc - .15 * sz + .15, (i % 2 == 0) and I.plankD or C.chrome, M.Metal)
		end
		if i % 3 == 1 then
			B(m, cf, x - .8, x + .8, TY, TY + .45, -.35, .35, rgb(196, 146, 84), M.Sand)
		elseif i % 3 == 2 then
			B(m, cf, x - .25, x + .25, TY, TY + .9, -.25, .25, rgb(210, 200, 180), M.Marble)
			B(m, cf, x - .12, x + .12, TY + .9, TY + 1.1, -.12, .12, rgb(210, 200, 180), M.Marble)
		else
			B(m, cf, x - .1, x + .1, TY, TY + .6, -.1, .1, rgb(240, 232, 210), M.Marble)
			B(m, cf, x - .06, x + .06, TY + .6, TY + .7, -.06, .06, I.fireY, M.Neon)
		end
	end
	return m, { L = L + 2.4, W = Wd + 3.2 }
end

-- -------------------------------------------------------------------------------- MANGAL (tas)
function OBJ.Grill(cf, par)
	local k = kit("StoneGrill", cf, par)
	k.b(-3, 3, 0, 2.8, -1.4, 1.4, I.stone, M.Cobble)
	k.b(-3.1, 3.1, 2.8, 3.1, -1.5, 1.5, I.stoneD, M.Slate)
	k.b(-1.8, 1.8, 3.1, 3.6, -1.1, -.9, I.iron, M.Metal)
	k.b(-1.8, 1.8, 3.1, 3.6, .9, 1.1, I.iron, M.Metal)
	k.b(-1.8, -1.6, 3.1, 3.6, -.9, .9, I.iron, M.Metal)
	k.b(1.6, 1.8, 3.1, 3.6, -.9, .9, I.iron, M.Metal)
	k.b(-1.6, 1.6, 3.1, 3.2, -.9, .9, I.ember, M.Neon)
	for i = 0, 6 do k.b(-1.6, 1.6, 3.5, 3.6, -.85 + i * .27, -.77 + i * .27, I.ironL, M.Metal) end
	k.b(-3.0, -2.2, 3.1, 7.5, .6, 1.4, I.stoneD, M.Cobble)
	return k.m
end

-- -------------------------------------------------------------------------------- SANDIK + FICI
function OBJ.Crate(cf, par, o)
	o = o or {}
	local k = kit("Crate", cf, par)
	local s2 = (o.s or 2.4) / 2
	local e = .18
	k.b(-s2 + e, s2 - e, 0, 2 * s2, -s2 + e, s2 - e, I.plank, M.WoodPlanks)
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			k.b(sx * s2 - (sx > 0 and e or 0), sx * s2 + (sx < 0 and e or 0), 0, 2 * s2, sz * s2 - (sz > 0 and e or 0), sz * s2 + (sz < 0 and e or 0), I.plankD, M.Wood)
		end
		k.b(-s2 + e, s2 - e, 2 * s2 - e, 2 * s2, sx * (s2 - e / 2) - e / 2, sx * (s2 - e / 2) + e / 2, I.plankD, M.Wood)
		k.b(-s2 + e, s2 - e, 0, e, sx * (s2 - e / 2) - e / 2, sx * (s2 - e / 2) + e / 2, I.plankD, M.Wood)
	end
	return k.m
end
function OBJ.Barrel(cf, par, o)
	local k = kit("Barrel", cf, par)
	local secs = { { 0, .2, .82, I.iron }, { .2, 1.0, .9, I.barkL }, { 1.0, 1.2, .97, I.iron }, { 1.2, 2.2, 1.0, I.barkL }, { 2.2, 2.4, .97, I.iron }, { 2.4, 3.2, .9, I.barkL }, { 3.2, 3.4, .82, I.iron } }
	for _, s in ipairs(secs) do oct(k.m, cf, s[3], s[1], s[2], s[4], (s[4] == I.iron) and M.Metal or M.Wood) end
	return k.m
end

-- -------------------------------------------------------------------------------- FENER DIREGI / TABELA / ODUN YIGINI / BAYRAK / PIKNIK / KUTUK
function OBJ.LanternPost(cf, par, o)
	o = o or {}
	local k = kit("LanternPost", cf, par)
	k.b(-.7, .7, 0, .5, -.7, .7, I.stoneD, M.Slate)
	k.b(-.25, .25, .5, 7.5, -.25, .25, I.logD, M.Wood)
	k.b(-.25, .25, 7.5, 7.8, -.25, 1.6, I.logD, M.Wood)
	k.b(-.05, .05, 6.8, 7.5, 1.15, 1.25, I.iron, M.Metal)
	k.b(-.4, .4, 6.6, 6.8, .8, 1.6, I.iron, M.Metal)
	local g = k.b(-.32, .32, 5.6, 6.6, .88, 1.52, I.glow, M.Neon)
	k.b(-.4, .4, 5.4, 5.6, .8, 1.6, I.iron, M.Metal)
	if o.light then addLight(g, nil, 20, .9, I.glow) end
	return k.m
end
function OBJ.Signpost(cf, par)
	local k = kit("Signpost", cf, par)
	k.b(-.25, .25, 0, 7.5, -.25, .25, I.logD, M.Wood)
	k.b(.25, 3.6, 5.6, 6.6, -.12, .12, I.plank, M.WoodPlanks)
	k.b(-3.2, -.25, 4.2, 5.2, -.12, .12, I.plankD, M.WoodPlanks)
	k.b(.25, 2.8, 2.8, 3.7, -.12, .12, I.plank, M.WoodPlanks)
	return k.m
end
function OBJ.Woodpile(cf, par, o)
	o = o or {}
	local k = kit("Woodpile", cf, par)
	local L = o.l or 8
	k.b(-L / 2, L / 2, 0, .3, -1.4, 1.4, I.plankD, M.Wood)
	for _, x in ipairs({ -L / 2, L / 2 - .4 }) do k.b(x, x + .4, .3, 4.0, -1.4, 1.4, I.plankD, M.Wood) end
	local r = lcg(17)
	for row = 0, 4 do
		local y0 = .3 + row * .7
		local x = -L / 2 + .4
		while x + .7 <= L / 2 - .4 do
			local w = .7
			k.b(x, x + w - .02, y0, y0 + .7, -1.3 + r(0, .15), 1.3 - r(0, .15), (r() < .5) and I.bark or I.barkL, M.Wood)
			x = x + w
		end
	end
	k.b(-L / 2 - .4, L / 2 + .4, 4.0, 4.2, -1.8, 1.8, I.roofD, M.WoodPlanks)
	return k.m
end
function OBJ.Flagpole(cf, par)
	local k = kit("Flagpole", cf, par)
	k.b(-1.6, 1.6, 0, .6, -1.6, 1.6, I.stoneD, M.Slate)
	k.b(-1.1, 1.1, .6, 1.2, -1.1, 1.1, I.stone, M.Cobble)
	k.b(-.3, .3, 1.2, 14, -.3, .3, I.ironL, M.Metal)
	k.b(-.2, .2, 14, 28, -.2, .2, I.ironL, M.Metal)
	k.b(-.35, .35, 28, 28.5, -.35, .35, I.busY, M.Metal)
	local cols = { rgb(54, 98, 64), rgb(230, 222, 196), rgb(54, 98, 64) }
	for i, c in ipairs(cols) do
		local y1 = 27.6 - (i - 1) * 1.6
		k.b(.2, 7.2, y1 - 1.6, y1, -.04, .04, c, M.Fabric)
	end
	return k.m
end
function OBJ.PicnicTable(cf, par)
	local k = kit("PicnicTable", cf, par)
	for _, x in ipairs({ -2.6, 2.6 }) do
		k.b(x - .25, x + .25, 0, .3, -2.6, 2.6, I.plankD, M.Wood)
		k.b(x - .25, x + .25, .3, 1.4, -.3, .3, I.plankD, M.Wood)
		k.b(x - .25, x + .25, 1.7, 2.9, -.3, .3, I.plankD, M.Wood)
		k.b(x - .25, x + .25, 1.4, 1.7, -2.6, 2.6, I.plankD, M.Wood)
	end
	for j = 0, 2 do k.b(-3.4, 3.4, 2.9, 3.2, -1.2 + j * .8 + .01, -1.2 + j * .8 + .79, I.plank, M.WoodPlanks) end
	for _, sz in ipairs({ -1, 1 }) do k.b(-3.4, 3.4, 1.7, 2.0, sz * 2.0 - .5, sz * 2.0 + .5, I.plank, M.WoodPlanks) end
	return k.m
end
function OBJ.AxeStump(cf, par)
	local k = kit("AxeStump", cf, par)
	k.b(-1.4, 1.4, 0, 2.4, -1.4, 1.4, I.bark, M.Wood)
	k.b(-1.25, 1.25, 2.4, 2.5, -1.25, 1.25, rgb(204, 166, 116), M.Wood)
	for _, q in ipairs({ { 1.4, 2.2, -.6, .6 }, { -2.0, -1.4, -.5, .5 } }) do k.b(q[1], q[2], 0, .7, q[3], q[4], I.barkD, M.Wood) end
	-- balta: kafa kesik yuzun ustunde, sap egik (kafanin yan yuzune temas)
	k.b(-.15, .15, 2.5, 3.3, -.6, .5, rgb(90, 92, 98), M.Metal)
	k.br(.22 + 1.3 * math.cos(RAD(30)), 3.0 + 1.3 * math.sin(RAD(30)), 0, 2.6, .22, .22, ANG(0, 0, RAD(30)), rgb(170, 122, 72), M.Wood)
	return k.m
end

-- =====================================================================================================
-- BITKILER VE KAYALAR (lobi tarzi blok agaclar; her parca bagli oldugu yuzeye temas eder, top / silindir yok)
--   dev agac, ici bos dev agac (saklanma), cam (kozalakli), cali, ot obegi, cicek, egrelti, ust uste kaya kumesi
-- =====================================================================================================
local LEAFPAL = { rgb(52, 112, 52), rgb(64, 128, 58), rgb(44, 98, 48), rgb(78, 140, 64), rgb(58, 120, 46), rgb(38, 88, 44), rgb(90, 148, 70) }
local function trunkSegs(P, segs, col, force)
	local y = 0
	local axes = {}
	for i, sg in ipairs(segs) do
		local w, h = sg[1], sg[2]
		P.putOct(CF(0, y + h / 2, 0), V(w, h, w), (i % 2 == 0) and I.bark or I.barkD, M.Wood)
		axes[i] = { CF(0, y, 0), w / 2, h, y }
		y = y + h
	end
	return axes, y
end

-- -------------------------------------------------------------------------------- DEV AGAC
-- o.hollow: alt govde ici bos (on yuz gecilebilir kabuk) -> saklanma
function OBJ.GiantTree(cf, par, s, seed, o)
	o = o or {}
	local k = kit(o.hollow and "GiantTreeHollow" or "GiantTree", cf, par, false, s)
	local P = plantKit(k)
	local r = lcg(seed)
	local segs = { { 4.6, 9 }, { 4.0, 9 }, { 3.4, 8 }, { 2.8, 7 }, { 2.1, 6 } }
	if o.hollow then segs[1] = { 6.4, 9 } end
	-- once govdenin tamamini sina (bos degilse agaci hic kurma)
	local tot = 0
	for _, sg in ipairs(segs) do tot = tot + sg[2] end
	if not P.test(CF(0, tot / 2, 0), V(segs[1][1] + 6, tot, segs[1][1] + 6)) then k.m:Destroy() return nil end
	local axes, top
	if o.hollow then
		local w = segs[1][1] / 2
		local wt = 1.6
		P.put(CF(-w + wt / 2, 4.5, 0), V(wt, 9, 2 * w), I.barkD, M.Wood, true)
		P.put(CF(w - wt / 2, 4.5, 0), V(wt, 9, 2 * w), I.barkD, M.Wood, true)
		P.put(CF(0, 4.5, w - wt / 2), V(2 * w - 2 * wt, 9, wt), I.bark, M.Wood, true)
		P.put(CF(0, 4.5, -w + wt / 2), V(2 * w - 2 * wt, 9, wt), I.barkL, M.Wood, true, { nc = true, name = "HideBark" })
		local rest = {}
		for i = 2, #segs do rest[#rest + 1] = segs[i] end
		local a2
		local y = 9
		axes = { { CF(0, 0, 0), w, 9, 0 } }
		for i, sg in ipairs(rest) do
			P.put(CF(0, y + sg[2] / 2, 0), V(sg[1], sg[2], sg[1]), (i % 2 == 0) and I.barkD or I.bark, M.Wood, true)
			axes[#axes + 1] = { CF(0, y, 0), sg[1] / 2, sg[2], y }
			y = y + sg[2]
		end
		top = y
	else
		axes, top = trunkSegs(P, segs, nil, true)
	end
	-- kabuk sirtlari (alt iki parca)
	for i = 2, 3 do
		local ax = axes[i]
		for f = 0, 3 do
			if not (o.hollow and f == 1) then
				for _, off in ipairs({ -ax[2] * .2, ax[2] * .16 }) do
					local hh = ax[3] * r(.55, .9)
					local fr = ax[1] * ANG(0, f * PI / 2, 0)
					P.put(fr * CF(ax[2] + .12, hh / 2 + r(0, ax[3] - hh), off), V(.24, hh, .5), I.barkL, M.Wood)
				end
			end
		end
	end
	-- kokler: sekizgen taban yuzlerine tam oturan, kalinligi kademeyle azalan, yan kokcuklu kesintisiz payandalar
	-- (her kok parcasi bir oncekinin yuzune duz yuzeyle yaslanir; uclari zemine dalar)
	do
		local faces = {}
		if o.hollow then faces = { 2, 4, 6 } else
			for f = 0, 7 do if r() < .85 then table.insert(faces, f) end end
		end
		OBJ.FlareRoots(k.m, k.cf, axes[1][2] * s, math.min(4.6, axes[1][3] * .5) * s * r(.85, 1), faces, r, I.barkD, s * 2.2, { reg = true, ground = true })
	end
	-- dallar
	local nB = o.lite and 10 or 16
	for b = 1, nB do
		local hf = .38 + .58 * (b / nB)
		local yy = top * hf
		local si = 1
		for i, ax in ipairs(axes) do if yy >= ax[4] and yy < ax[4] + ax[3] then si = i end end
		local ax = axes[si]
		local ly = math.clamp(yy - ax[4], .6, ax[3] - 1.2)
		local L = (21 - 10 * hf) * r(.85, 1.15)
		local th = 1.0 - hf * .35
		local elev = r(14, 34)
		local br = P.stick(P.side(ax[1], ax[2], (b * 3 + seed) % 4, ly, elev), L, th, (b % 2 == 0) and I.bark or I.barkD, M.Wood)
		if br then
			-- yan dallar + yapraklar
			for ti, tp in ipairs({ .3, .48, .64, .8, .94 }) do
				local tl = r(4.5, 7.5)
				local tw = P.stick(P.side(br, th / 2, (b + ti) % 4, L * tp, r(20, 40)), tl, th * .5, I.barkL, M.Wood)
				if tw then P.leafRun(tw, th * .25, .5, tl - .4, .52, r(2.0, 2.6), r(1.8, 2.3), .3, r(4, 12), b + ti, LEAFPAL) end
			end
			P.leafRun(br, th / 2, L * .4, L - .3, .62, r(2.1, 2.7), r(1.9, 2.4), .32, r(6, 14), b, LEAFPAL)
		end
	end
	-- tepe: yukari dogru dallar
	local ax = axes[#axes]
	for f = 0, 3 do
		local bl = r(4, 6)
		local br = P.stick(P.side(ax[1], ax[2], f, ax[3] - 1.4, r(55, 70)), bl, .6, I.bark, M.Wood)
		if br then P.leafRun(br, .3, .6, bl - .4, .48, 2.2, 2.0, .3, 18, f, LEAFPAL) end
	end
	return k.m
end

-- -------------------------------------------------------------------------------- CAM (otel haritasindaki gibi: silindir govde + kamali konik katmanlar, 45 derece donuk)
-- her katman dort kama (firildak dizilim: her ceyrekte bir kama, disa dogru egimli) -> kamalar birbirine girmez
function OBJ.Conifer(cf, par, s, seed)
	local r = lcg(seed)
	local m = model("Pine", par)
	local layers = irand(r, 5, 7)
	local SP = 3.0 * s                      -- katman araligi = katman yuksekligi (kamalar ust uste oturur)
	local trunkH = 3.0 * s
	local totH = trunkH + layers * SP + 3.6 * s
	-- katmanlari onceden hesapla, her birini kayitla test et
	local TL = {}
	for k = 0, layers - 1 do
		local t = k / layers
		local w = (12.5 - t * 9.5) * s * r(.94, 1.04)
		local rot = (k % 2) * PI / 4 + RAD(r(-8, 8))
		local base = cf * CF(0, trunkH + k * SP, 0) * ANG(0, rot, 0)
		local ob = obbOf(base * CF(0, SP / 2, 0), V(w, SP, w))
		if not GREG.free(ob) then m:Destroy() return nil end
		TL[k] = { w = w, base = base, ob = ob }
	end
	if not GREG.free(obbOf(cf * CF(0, trunkH / 2, 0), V(2.4 * s, trunkH, 2.4 * s))) then m:Destroy() return nil end
	local capOB = obbOf(cf * CF(0, trunkH + layers * SP + 2.0 * s, 0), V(2.2 * s, 4.0 * s, 2.2 * s))
	if not GREG.free(capOB) then m:Destroy() return nil end
	mk(V(trunkH, 1.15 * s, 1.15 * s), cf * CF(0, trunkH / 2, 0) * ANG(0, 0, PI / 2), I.barkD, M.Wood, { shape = "Cyl" }, m)
	-- kok cikintilari (govde dibinde 4 kama, govdeye teget)
	for q = 0, 3 do
		local c = cf * ANG(0, q * PI / 2 + .4, 0) * CF(0, .45 * s, -(.575 + .45) * s)
		mk(V(.6 * s, .9 * s, .9 * s), c, I.bark, M.Wood, { shape = "Wedge" }, m)
	end
	local PALS = { { rgb(38, 82, 52), rgb(30, 70, 46), rgb(44, 92, 58), rgb(34, 76, 48) }, { rgb(46, 90, 50), rgb(36, 78, 42), rgb(54, 100, 58), rgb(40, 84, 46) }, { rgb(32, 74, 56), rgb(26, 64, 48), rgb(40, 86, 62), rgb(30, 70, 52) } }
	local pal = PALS[irand(r, 1, #PALS)]
	-- dal uclari (once hesaplanir, baska agaclarla carpisma kayit uzerinden sinanir; alt katmana degmeyecek yerler)
	local TIPS = {}
	for k = 1, layers - 2 do
		local w, base, low = TL[k].w, TL[k].base, TL[k - 1]
		for q = 0, 3 do
			local cq = base * ANG(0, q * PI / 2, 0)
			for _, fx in ipairs({ r(.16, .24), r(.5, .62) }) do
				local ext = r(.9, 1.6) * s
				local pwd = .5 * s
				local tk = .25 * s
				local x = fx * w / 2
				local z0, z1 = w / 2 - .5 * s, w / 2 + ext
				local pc = cq * CF(x, -tk / 2, (z0 + z1) / 2)
				local ok = true
				for _, cx in ipairs({ -pwd / 2, 0, pwd / 2 }) do for ci = 0, 6 do local cz = z0 + (z1 - z0) * ci / 6
					local lp = low.base:PointToObjectSpace(cq * V(x + cx, -tk, cz))
					for qq = 0, 3 do
						local a = -qq * PI / 2
						local lx = lp.X * math.cos(a) + lp.Z * math.sin(a)
						local lz = -lp.X * math.sin(a) + lp.Z * math.cos(a)
						if lx >= -.05 and lz >= -.05 and lx <= low.w / 2 + .05 and lz <= low.w / 2 + .05 then
							if lp.Y < SP * (1 - math.max(0, lz) / (low.w / 2)) + .05 then ok = false end
						end
					end
				end end
				local ob = obbOf(pc, V(pwd, tk, z1 - z0))
				if ok and GREG.free(ob) then table.insert(TIPS, { pc, V(pwd, tk, z1 - z0), ob, (k + q) % #pal + 1 }) end
			end
		end
	end
	for k = 0, layers - 1 do
		local w, base = TL[k].w, TL[k].base
		local g = pal[k % #pal + 1]
		for q = 0, 3 do
			local cq = base * ANG(0, q * PI / 2, 0)
			-- ceyrek kare: yuksek kenar merkez cizgisinde, egim disa
			mk(V(w / 2, SP, w / 2), cq * CF(w / 4, SP / 2, w / 4) * ANG(0, PI, 0), (q % 2 == 0) and g or g:Lerp(Color3.new(0, 0, 0), .08), M.LeafyGrass, { shape = "Wedge", nc = true }, m)
		end
		GREG.add(TL[k].ob)
	end
	GREG.add(obbOf(cf * CF(0, trunkH / 2, 0), V(2.4 * s, trunkH, 2.4 * s)))
	GREG.add(capOB)
	for _, tp in ipairs(TIPS) do
		mk(tp[2], tp[1], pal[tp[4]]:Lerp(Color3.new(0, 0, 0), .1), M.LeafyGrass, { nc = true }, m)
		GREG.add(tp[3])
	end
	local ty = trunkH + layers * SP
	mk(V(2.0 * s, 2.2 * s, 2.0 * s), cf * CF(0, ty + 1.1 * s, 0), pal[1], M.LeafyGrass, { nc = true }, m)
	mk(V(1.0 * s, 1.4 * s, 1.0 * s), cf * CF(0, ty + 2.9 * s, 0) * ANG(0, PI / 4, 0), pal[3], M.LeafyGrass, { nc = true }, m)
	return m
end

-- -------------------------------------------------------------------------------- CALI (orta kutu + yuzlerine temasli yan kutular + ust)
function OBJ.Bush(cf, par, s, seed)
	local k = kit("Bush", cf, par, true, s)
	local r = lcg(seed)
	local dark = { rgb(40, 90, 44), rgb(34, 80, 40), rgb(46, 98, 48) }
	local mid = { rgb(56, 112, 54), rgb(62, 120, 58), rgb(50, 106, 52) }
	local light = { rgb(80, 140, 66), rgb(92, 150, 72), rgb(74, 132, 62) }
	local w, h = r(1.9, 2.8), r(1.2, 1.8)
	local hw = w / 2
	-- alt govde (koyu)
	k.b(-hw, hw, 0, h, -hw, hw, dark[irand(r, 1, 3)], M.LeafyGrass)
	-- ust katman (acik, donuk, govdenin ustunde)
	local tw = w * r(.55, .75)
	local th = h * r(.45, .7)
	local c = ANG(0, r(.3, .9), 0) * CF(r(-.15, .15) * w, h + th / 2, r(-.15, .15) * w)
	k.br(c.X, c.Y, c.Z, tw, th, tw, c - c.Position, light[irand(r, 1, 3)], M.LeafyGrass)
	-- yan lob(lar) (orta ton)
	local n = irand(r, 1, 2)
	for f = 0, n - 1 do
		local lw = r(.7, 1.2)
		local sw = r(.5, .9) * hw
		local sh = h * r(.5, .85)
		local fr = ANG(0, (f * 2 + irand(r, 0, 1)) * PI / 2, 0)
		local off = r(-hw + sw, hw - sw)
		local cc = fr * CF(hw + lw / 2, sh / 2, off)
		k.br(cc.X, cc.Y, cc.Z, lw, sh, 2 * sw, fr, mid[irand(r, 1, 3)], M.LeafyGrass)
	end
	return k.m, (hw + 1.3) * s
end

-- -------------------------------------------------------------------------------- OT OBEGI (dik kama yapraklar, birbirine degmez)
function OBJ.Tuft(cf, par, seed, tall)
	local m = model("GrassTuft", par)
	local r = lcg(seed)
	local pos = { { -.32, -.32 }, { .32, -.32 }, { -.32, .32 }, { .32, .32 } }
	for i, p in ipairs(pos) do
		local hh = r(.9, 1.7) * (tall or 1)
		local yaw = r(0, PI)
		local t = {}
		t.shape = "Wedge"; t.nc = true
		mk(V(.08, hh, .46), cf * CF(p[1], hh / 2, p[2]) * ANG(0, yaw, 0), (i % 2 == 0) and I.grass or I.grassD, M.Grass, t, m)
	end
	return m
end

-- -------------------------------------------------------------------------------- CICEK (sap + orta + 4 kare yaprak + sap yapragi)
local FLOWER = { rgb(220, 50, 70), rgb(240, 190, 50), rgb(150, 80, 210), rgb(250, 130, 50), rgb(232, 232, 236), rgb(240, 110, 170), rgb(70, 120, 230) }
function OBJ.Flower(cf, par, col, hh, kind)
	local m = model("Flower", par)
	local nc = { nc = true }
	kind = kind or 1
	if kind == 4 then hh = math.max(hh, 1.6) end
	local stem, leafC = rgb(66, 128, 52), rgb(72, 134, 58)
	local light = col:Lerp(Color3.new(1, 1, 1), .25)
	local dark = col:Lerp(Color3.new(0, 0, 0), .18)
	B(m, cf, -.04, .04, 0, hh, -.04, .04, stem, M.Grass, nc)
	-- sap yapraklari: iki yanda, farkli yukseklik, hafif egik
	mk(V(.3, .04, .14), cf * CF(.19, hh * .3, 0) * ANG(0, 0, RAD(18)), leafC, M.Grass, nc, m)
	mk(V(.26, .04, .12), cf * CF(-.17, hh * .55, 0) * ANG(0, 0, RAD(-22)), leafC, M.Grass, nc, m)
	if kind == 1 then
		-- papatya tipi: orta + 8 yaprak (iki kat, 45 derece donuk)
		B(m, cf, -.09, .09, hh, hh + .14, -.09, .09, rgb(250, 206, 60), M.Fabric, nc)
		for q = 0, 3 do
			local fr = cf * ANG(0, q * PI / 2, 0)
			B(m, fr, .09, .32, hh + .04, hh + .08, -.07, .07, col, M.Fabric, nc)
			B(m, fr * ANG(0, PI / 4, 0), .135, .28, hh + .08, hh + .11, -.06, .06, light, M.Fabric, nc)
		end
	elseif kind == 2 then
		-- lale tipi: kase seklinde 4 dik yaprak + ici
		B(m, cf, -.07, .07, hh, hh + .08, -.07, .07, dark, M.Fabric, nc)
		for q = 0, 3 do
			local fr = cf * ANG(0, q * PI / 2, 0)
			mk(V(.05, .32, .13), fr * CF(.12, hh + .2, 0) * ANG(0, 0, RAD(-10)), (q % 2 == 0) and col or light, M.Fabric, nc, m)
		end
		B(m, cf, -.03, .03, hh + .08, hh + .24, -.03, .03, rgb(250, 220, 90), M.Fabric, nc)
	elseif kind == 4 then
		-- can cicegi: saptan uc yana kisa saplar, uclarinda sarkik canlar (govde + genis agiz)
		for q = 0, 2 do
			local fr = cf * ANG(0, .8 + q * 2.1, 0)
			local yy = hh * (.76 + q * .1)
			B(m, fr, .058, .26, yy - .025, yy + .025, -.025, .025, stem, M.Grass, nc)
			B(m, fr, .19, .33, yy - .21, yy - .025, -.07, .07, col, M.Fabric, nc)
			B(m, fr, .16, .36, yy - .25, yy - .21, -.1, .1, light, M.Fabric, nc)
		end
		B(m, cf, -.05, .05, hh, hh + .12, -.05, .05, col, M.Fabric, nc)
	else
		-- salkim tipi (lavanta / acisu): sap ustunde kuculen katlar
		for q = 0, 4 do
			local w = .13 - q * .018
			local y = hh + q * .11
			B(m, cf * ANG(0, q * .6, 0), -w, w, y, y + .11, -w, w, (q % 2 == 0) and col or dark, M.Fabric, nc)
		end
	end
	return m
end

-- -------------------------------------------------------------------------------- EGRELTI (iki katli kok + 8 yaprak)
function OBJ.Fern(cf, par, seed)
	local k = kit("Fern", cf, par, true)
	local P = plantKit(k)
	local r = lcg(seed)
	P.put(CF(0, .2, 0), V(.4, .4, .4), I.grassD, M.Grass, true, { nc = true })
	P.put(CF(0, .55, 0) * ANG(0, PI / 4, 0), V(.28, .3, .28), I.grassD, M.Grass, true, { nc = true })
	local a1 = CF(0, 0, 0)
	local a2 = CF(0, .4, 0) * ANG(0, PI / 4, 0)
	for f = 0, 3 do
		P.leaf(P.side(a1, .2, f, .15, r(18, 32)), r(1.6, 2.2), .55, .06, I.leaf[(f % #I.leaf) + 1])
		P.leaf(P.side(a2, .14, f, .15, r(40, 55)), r(1.2, 1.7), .45, .06, I.leaf[((f + 2) % #I.leaf) + 1])
	end
	return k.m
end

-- -------------------------------------------------------------------------------- UST USTE KAYA KUMESI (yaw donuk; alt yuz zeminde)
function OBJ.Rocks(cf, par, s, seed)
	local k = kit("RockPile", cf, par, false, s)
	local r = lcg(seed)
	local w, h, d = r(3, 5.5), r(1.6, 3.2), r(2.6, 4.6)
	local cA = { I.rockA, I.rockB, I.rockC, I.rockD }
	k.b(-w / 2, w / 2, 0, h, -d / 2, d / 2, cA[irand(r, 1, 4)], M.Slate)
	local w2, d2 = w * r(.45, .7), d * r(.45, .7)
	local ox, oz = r(-(w - w2) / 2, (w - w2) / 2), r(-(d - d2) / 2, (d - d2) / 2)
	local h2 = h * r(.5, .9)
	k.b(ox - w2 / 2, ox + w2 / 2, h, h + h2, oz - d2 / 2, oz + d2 / 2, cA[irand(r, 1, 4)], M.Rock)
	k.b(ox - w2 / 2 + .2, ox + w2 / 2 - .2, h + h2, h + h2 + .12, oz - d2 / 2 + .2, oz + d2 / 2 - .2, I.rockM, M.Grass)
	local sw, sh = r(1.2, 2.2), h * r(.4, .7)
	k.b(w / 2, w / 2 + sw, 0, sh, -d / 4, d / 4, cA[irand(r, 1, 4)], M.Slate)
	if r() < .6 then
		local s3 = r(.8, 1.5)
		k.b(-w / 2 - s3, -w / 2, 0, s3 * .8, d / 2 - s3 - .2, d / 2 - .2, cA[irand(r, 1, 4)], M.Rock)
	end
	return k.m, (math.max(w, d) / 2 + 2.5) * s
end

do -- kapsam (ust duzey yerel sinirini asmamak icin)
-- =====================================================================================================
-- V2 OBJELERI: silindir kutuklu dev kamp atesi, kutuk bank, baltali kesik kutuk, buyuk tekne, ayrintili
-- cicek / cadir ici / kristal kumesi / maden arabasi / mesale
-- =====================================================================================================
local function cyl(par, cf, axis, x, y, z, len, d, col, mat, o) return CY(par, cf, axis, x, y, z, len, d, col, mat, o) end

-- -------------------------------------------------------------------------------- DEV KAMP ATESI (gercek kutukler)
function OBJ.Bonfire(cf, par, o)
	o = o or {}
	local s = o.s or 1
	local m = model("Bonfire", par)
	local c = cf * CF(0, 0, 0)
	local r = lcg(77)
	local function S(v) return v * s end
	-- duzensiz tas halka: iki sira, farkli boy ve aci
	local n = 18
	for i = 0, n - 1 do
		local a = i / n * 2 * PI + r(-.05, .05)
		local rr = S(7.4)
		local w, hh, d = S(r(1.5, 1.9)), S(1.0), S(r(1.3, 1.7))
		B(m, c * ANG(0, a, 0) * CF(0, 0, rr), -w / 2, w / 2, 0, hh, -d / 2, d / 2, (i % 3 == 0) and I.stoneD or ((i % 3 == 1) and I.stone or I.rockC), M.Slate)
	end
	for i = 0, 11 do
		local a = (i + .5) / 12 * 2 * PI
		local w, hh = S(r(1.4, 1.9)), S(r(.6, .9))
		B(m, c * ANG(0, a, 0) * CF(0, S(1.0), S(7.4)), -w / 2, w / 2, 0, hh, -S(.55), S(.55), I.stone, M.Cobble)
	end
	-- kul yatagi + kor
	B(m, c, -S(4.4), S(4.4), 0, S(.12), -S(4.4), S(4.4), rgb(48, 42, 40), M.Slate)
	B(m, c, -S(3.6), S(3.6), S(.12), S(.2), -S(3.6), S(3.6), rgb(70, 50, 40), M.Slate)
	-- capraz kutuk kafes: silindir kutukler (her kat bir oncekinin ustune teget)
	local LD = S(1.2)
	local L = S(8.4)
	for j = 0, 5 do
		local yc = S(.2) + LD / 2 + j * LD
		local col = (j % 2 == 0) and I.barkD or I.bark
		for _, off in ipairs({ -S(2.6), S(2.6) }) do
			if j % 2 == 0 then
				cyl(m, c, "x", -L / 2, yc, off, L, LD, col, M.Wood)
				for _, ex in ipairs({ -L / 2 - S(.06), L / 2 }) do cyl(m, c, "x", ex, yc, off, S(.06), LD * .86, rgb(30, 24, 22), M.Slate) end
			else
				cyl(m, c, "z", off, yc, -L / 2, L, LD, col, M.Wood)
				for _, ez in ipairs({ -L / 2 - S(.06), L / 2 }) do cyl(m, c, "z", off, yc, ez, S(.06), LD * .86, rgb(30, 24, 22), M.Slate) end
			end
		end
	end
	-- kafesin icinde yanan kutukler (kafese degmez) + alevler
	for i = 0, 2 do
		cyl(m, c, "x", -S(1.6), S(.2) + S(.4), -S(.9) + i * S(.9), S(3.2), S(.8), rgb(40, 28, 22), M.Wood)
	end
	local f1 = B(m, c, -S(1.4), S(1.4), S(1.0), S(4.0), -S(1.4), S(1.4), I.fire, M.Neon, { tr = .1 })
	local f2 = B(m, c, -S(1.0), S(1.0), S(4.0), S(7.0), -S(1.0), S(1.0), rgb(255, 170, 60), M.Neon, { tr = .15 })
	local f3 = B(m, c, -S(.55), S(.55), S(7.0), S(9.8), -S(.55), S(.55), I.fireY, M.Neon, { tr = .22 })
	for _, q in ipairs({ { 0, -1.6 }, { 0, 1.6 } }) do
		B(m, c, S(q[1] - .25), S(q[1] + .25), S(.2), S(.32), S(q[2] - .25), S(q[2] + .25), I.ember, M.Neon)
	end
	for _, q in ipairs({ { 1.0, 1.0, 1.4 }, { -1.4, 1.0, 1.0 }, { -1.4, -1.4, 1.2 }, { 1.0, -1.4, .9 } }) do
		B(m, c, S(q[1]), S(q[1] + .4), S(4.0), S(4.0 + q[3]), S(q[2]), S(q[2] + .4), I.fireY, M.Neon, { tr = .15 })
	end
	for _, f in ipairs({ f1, f2 }) do
		local fi = Instance.new("Fire")
		fi.Size = (f == f1) and 22 or 14
		fi.Heat = 14
		fi.Color = Color3.fromRGB(255, 120, 40)
		fi.SecondaryColor = Color3.fromRGB(255, 200, 80)
		fi.Parent = f
	end
	addLight(f2, nil, 58, 2.6, rgb(255, 150, 70))
	addLight(f1, nil, 24, 1.4, rgb(255, 120, 50))
	local pe = Instance.new("ParticleEmitter")
	pe.Rate = 7
	pe.Lifetime = NumberRange.new(1.5, 2.6)
	pe.Speed = NumberRange.new(5, 8)
	pe.SpreadAngle = Vector2.new(20, 20)
	pe.Size = NumberSequence.new(.3, 0)
	pe.LightEmission = 1
	pe.Color = ColorSequence.new(Color3.fromRGB(255, 170, 70))
	pe.Parent = f3
	return m, { R = S(9) }
end

-- -------------------------------------------------------------------------------- KUTUK BANK (yatay kutuk + iki dik kutuk ayak)
function OBJ.LogBench(cf, par, o)
	o = o or {}
	local m = model("LogBench", par)
	local L = o.l or 7
	for _, x in ipairs({ -L / 2 + 1.0, L / 2 - 1.0 }) do
		cyl(m, cf, "y", x, 0, 0, .9, 1.3, I.barkD, M.Wood)
		cyl(m, cf, "y", x, .9, 0, .04, 1.1, rgb(196, 160, 112), M.Wood)
	end
	cyl(m, cf, "x", -L / 2, .94 + .7, 0, L, 1.4, I.log, M.Wood)
	cyl(m, cf, "x", -L / 2 - .05, .94 + .7, 0, .05, 1.2, rgb(206, 170, 120), M.Wood)
	cyl(m, cf, "x", L / 2, .94 + .7, 0, .05, 1.2, rgb(206, 170, 120), M.Wood)
	return m
end

-- -------------------------------------------------------------------------------- BALTALI KESIK KUTUK
function OBJ.AxeStump(cf, par)
	local m = model("AxeStump", par)
	cyl(m, cf, "y", 0, 0, 0, 2.4, 2.8, I.bark, M.Wood)
	cyl(m, cf, "y", 0, 2.4, 0, .04, 2.5, rgb(206, 168, 118), M.Wood)
	cyl(m, cf, "y", 0, 2.44, 0, .02, 1.7, rgb(184, 146, 98), M.Wood)
	cyl(m, cf, "y", 0, 2.46, 0, .02, .9, rgb(206, 168, 118), M.Wood)
	for q = 0, 4 do
		mk(V(.7, 1.0, 1.3), cf * ANG(0, q * 2 * PI / 5, 0) * CF(0, .5, -1.43 - .65) * ANG(0, PI, 0), I.barkD, M.Wood, { shape = "Wedge" }, m)
	end
	B(m, cf, -.15, .15, 2.48, 3.3, -.6, .5, rgb(90, 92, 98), M.Metal)
	mk(V(2.6, .24, .24), cf * CF(.22 + 1.3 * math.cos(RAD(30)), 3.0 + 1.3 * math.sin(RAD(30)), 0) * ANG(0, 0, RAD(30)), rgb(170, 122, 72), M.Wood, nil, m)
	-- yarilmis odunlar (yerde, yari silindir gorunumlu: kutuk + duz yuz)
	for i, q in ipairs({ { 3.7, -1.3, 20 }, { -3.5, 1.5, -35 } }) do
		local c2 = cf * CF(q[1], .39, q[2]) * ANG(0, RAD(q[3]), 0)
		mk(V(2.2, .8, .8), c2, I.bark, M.Wood, { shape = "Cyl" }, m)
	end
	return m
end

-- -------------------------------------------------------------------------------- A CADIR IC DETAYI (yastik, fermuar kapagi, fener, el feneri, kitap)
function OBJ.ATentDecor(cf, m, o)
	local W, L = o.w or 8, o.l or 10
	local hl = L / 2
	local nc = nil
	for _, sx in ipairs({ -1, 1 }) do
		local x0, x1 = (sx < 0) and (-W / 2 + 1.2) or .4, (sx < 0) and -.4 or (W / 2 - 1.2)
		-- yastik (bas ucu arkada)
		B(m, cf, x0 + .25, x1 - .25, .45, .78, hl - 2.4, hl - 1.5, rgb(226, 220, 206), M.Fabric)
		-- tulumun acik kapagi (ust katman, katlanmis)
		B(m, cf, x0, x1, .45, .55, -hl + 1.5, -hl + 2.6, (sx < 0) and rgb(70, 110, 150) or rgb(150, 70, 62), M.Fabric)
		-- fermuar seridi (yan kenar)
		B(m, cf, (sx < 0) and (x1 - .12) or x0, (sx < 0) and x1 or (x0 + .12), .45, .5, -hl + 2.6, hl - 2.6, rgb(40, 40, 44), M.Fabric)
	end
	-- fener (iki tulumun arasinda, arka tarafta)
	B(m, cf, -.25, .25, .05, .15, hl - 2.4, hl - 1.9, rgb(50, 50, 54), M.Metal)
	local g = B(m, cf, -.2, .2, .15, .55, hl - 2.35, hl - 1.95, I.glow, M.Neon, { tr = .1 })
	B(m, cf, -.25, .25, .55, .62, hl - 2.4, hl - 1.9, rgb(50, 50, 54), M.Metal)
	B(m, cf, -.03, .03, .62, .82, hl - 2.17, hl - 2.13, rgb(50, 50, 54), M.Metal)
	addLight(g, nil, 9, .5, rgb(255, 210, 150))
	-- el feneri + kitap (on tarafta, branda ustunde)
	CY(m, cf, "z", -.1, .05 + .14, -hl + 1.0, .7, .28, rgb(200, 60, 40), M.Plastic)
	B(m, cf, .3, .9, .05, .17, -hl + .4, -hl + 1.2, rgb(60, 90, 140), M.Fabric)
	B(m, cf, .35, .85, .17, .19, -hl + .45, -hl + 1.15, rgb(236, 230, 214), M.Fabric)
end

-- -------------------------------------------------------------------------------- KESIK AGAC KUTUGU (silindir govde + yillik halkalar + kok kamalari + yosun)
function OBJ.TreeStump(cf, par, s, seed)
	local r = lcg(seed)
	local m = model("TreeStump", par)
	local d = r(1.8, 2.8) * s
	local h = r(.9, 1.8) * s
	CY(m, cf, "y", 0, 0, 0, h, d, I.bark, M.Wood)
	CY(m, cf, "y", 0, h, 0, .04, d - .2, rgb(200, 162, 112), M.Wood)
	CY(m, cf, "y", 0, h + .04, 0, .02, (d - .2) * .62, rgb(176, 138, 92), M.Wood)
	CY(m, cf, "y", 0, h + .06, 0, .02, (d - .2) * .28, rgb(200, 162, 112), M.Wood)
	local n = irand(r, 3, 5)
	for q = 0, n - 1 do
		local a = q * 2 * PI / n + r(-.2, .2)
		local lw = r(.8, 1.3) * s
		mk(V(.5 * s, h * .6, lw), cf * ANG(0, a, 0) * CF(0, h * .3, -(d / 2 + .02 + lw / 2)) * ANG(0, PI, 0), I.barkD, M.Wood, { shape = "Wedge" }, m)
	end
	if r() < .6 then
		mk(V(d * .5, .12, d * .4), cf * CF(r(-.1, .1) * d, h + .08 + .06, r(-.1, .1) * d), I.rockM, M.Grass, nil, m)
	end
	return m, d / 2 + 1.4 * s
end

-- -------------------------------------------------------------------------------- DEVRILMIS KUTUK (egime gore yatik silindir, kesik uclar, dal kopuklari, yosun)
function OBJ.FallenLog(par, a, b, d, seed)
	local r = lcg(seed)
	local m = model("FallenLog", par)
	local dir = (b - a)
	local L = dir.Magnitude
	local u = dir.Unit
	local c = (a + b) / 2
	local base = CFrame.lookAt(c, b)                  -- yerel -Z = kutuk ekseni
	mk(V(L, d, d), base * ANG(0, PI / 2, 0), I.bark, M.Wood, { shape = "Cyl" }, m)
	for _, e in ipairs({ -1, 1 }) do
		mk(V(.05, d - .15, d - .15), base * CF(0, 0, e * (L / 2 + .025)) * ANG(0, PI / 2, 0), rgb(196, 158, 108), M.Wood, { shape = "Cyl" }, m)
	end
	-- dal kopuklari (yan yuzden disa)
	for k, t in ipairs({ -.3, .05, .32 }) do
		local sd = (k % 2 == 0) and 1 or -1
		local sl = r(.5, .9)
		mk(V(sl, .3, .3), base * CF(sd * (d / 2 + sl / 2), 0, t * L), I.barkD, M.Wood, nil, m)
	end
	-- ust yuzde yosun seridi
	mk(V(d * .45, .1, L * .55), base * CF(0, d / 2 + .05, r(-.15, .15) * L), I.rockM, M.Grass, nil, m)
	return m
end

-- -------------------------------------------------------------------------------- MANTAR OBEGI (sap + iki katli sapka, noclip)
function OBJ.Mushrooms(cf, par, seed)
	local r = lcg(seed)
	local m = model("Mushrooms", par)
	local nc = { nc = true }
	local caps = { rgb(190, 60, 46), rgb(176, 120, 70), rgb(220, 200, 160) }
	local n = irand(r, 2, 4)
	local used = {}
	for i = 1, n do
		local x, z = (i - (n + 1) / 2) * .75, r(-.3, .3)
		local h = r(.35, .8)
		local w = r(.35, .6)
		local col = caps[irand(r, 1, 3)]
		B(m, cf, x - .06, x + .06, 0, h, z - .06, z + .06, rgb(236, 228, 210), M.Fabric, nc)
		B(m, cf, x - w / 2, x + w / 2, h, h + .14, z - w / 2, z + w / 2, col, M.Fabric, nc)
		B(m, cf, x - w * .3, x + w * .3, h + .14, h + .24, z - w * .3, z + w * .3, col, M.Fabric, nc)
	end
	return m
end

-- -------------------------------------------------------------------------------- KULUBE EK DETAYLARI (lavabo dolabi, odun sepeti, ocak takimi, sapka askisi, botlar, raf susleri)
function OBJ.CabinExtras(cf, par, o)
	local m = model("CabinExtras", par)
	local Y = 1.2
	local wd, wdD = I.plank, I.plankD
	-- lavabo dolabi (sag duvar, pencerenin altinda)
	B(m, cf, 8.7, 9.85, Y, Y + 2.6, -.3, 1.6, wdD, M.Wood)
	B(m, cf, 8.5, 9.85, Y + 2.6, Y + 2.8, -.4, 1.7, wd, M.WoodPlanks)
	B(m, cf, 8.62, 8.7, Y + .3, Y + 2.3, -.2, .6, wd, M.WoodPlanks)
	B(m, cf, 8.62, 8.7, Y + .3, Y + 2.3, .7, 1.5, wd, M.WoodPlanks)
	B(m, cf, 8.56, 8.62, Y + 1.2, Y + 1.5, .45, .55, I.iron, M.Metal)
	B(m, cf, 8.56, 8.62, Y + 1.2, Y + 1.5, .75, .85, I.iron, M.Metal)
	-- emaye legen + surahi + havlu
	B(m, cf, 8.9, 9.7, Y + 2.8, Y + 2.95, .1, 1.1, rgb(226, 230, 232), M.Marble)
	B(m, cf, 8.9, 9.0, Y + 2.95, Y + 3.3, .1, 1.1, rgb(226, 230, 232), M.Marble)
	B(m, cf, 9.6, 9.7, Y + 2.95, Y + 3.3, .1, 1.1, rgb(226, 230, 232), M.Marble)
	B(m, cf, 9.0, 9.6, Y + 2.95, Y + 3.3, .1, .2, rgb(226, 230, 232), M.Marble)
	B(m, cf, 9.0, 9.6, Y + 2.95, Y + 3.3, 1.0, 1.1, rgb(226, 230, 232), M.Marble)
	B(m, cf, 9.1, 9.5, Y + 2.95, Y + 3.0, .2, 1.0, rgb(120, 170, 200), M.Glass, { tr = .3 })
	B(m, cf, 9.2, 9.6, Y + 2.8, Y + 3.6, 1.25, 1.6, rgb(200, 206, 210), M.Marble)
	B(m, cf, 8.52, 8.6, Y + 1.6, Y + 2.6, -.25, .1, rgb(236, 226, 200), M.Fabric)
	-- odun sepeti (ocagin sag yaninda) + icinde kutukler
	B(m, cf, 3.0, 4.2, Y, Y + .1, 4.6, 5.8, rgb(150, 112, 70), M.Wood)
	B(m, cf, 3.0, 4.2, Y + .1, Y + 1.0, 4.6, 4.7, rgb(150, 112, 70), M.Wood)
	B(m, cf, 3.0, 4.2, Y + .1, Y + 1.0, 5.7, 5.8, rgb(150, 112, 70), M.Wood)
	B(m, cf, 3.0, 3.1, Y + .1, Y + 1.0, 4.7, 5.7, rgb(150, 112, 70), M.Wood)
	B(m, cf, 4.1, 4.2, Y + .1, Y + 1.0, 4.7, 5.7, rgb(150, 112, 70), M.Wood)
	for i = 0, 1 do CY(m, cf, "z", 3.32 + i * .4, Y + .1 + .2, 4.75, .9, .4, (i % 2 == 0) and I.bark or I.barkL, M.Wood) end
	CY(m, cf, "z", 3.52, Y + .3 + .346, 4.75, .9, .4, I.barkD, M.Wood)
	-- ocak takimi (sol yanda: ayak + iki demir)
	B(m, cf, -3.5, -3.0, Y, Y + .1, 5.5, 6.0, I.iron, M.Metal)
	B(m, cf, -3.3, -3.2, Y + .1, Y + 2.8, 5.7, 5.8, I.iron, M.Metal)
	B(m, cf, -3.6, -2.9, Y + 2.8, Y + 2.9, 5.7, 5.8, I.iron, M.Metal)
	B(m, cf, -3.6, -3.55, Y + 1.0, Y + 2.8, 5.72, 5.78, rgb(60, 60, 64), M.Metal)
	B(m, cf, -2.95, -2.9, Y + 1.2, Y + 2.8, 5.72, 5.78, rgb(60, 60, 64), M.Metal)
	-- ocak rafi susleri: iki mum + kavanoz
	local fy = 1.0 + 4.6
	for _, x in ipairs({ -2.0, 1.8 }) do
		B(m, cf, x - .15, x + .15, fy, fy + .05, 6.0, 6.3, rgb(200, 170, 80), M.Metal)
		B(m, cf, x - .08, x + .08, fy + .05, fy + .6, 6.07, 6.23, rgb(240, 232, 210), M.Marble)
		B(m, cf, x - .03, x + .03, fy + .6, fy + .7, 6.12, 6.18, I.fireY, M.Neon)
	end
	B(m, cf, -.3, .3, fy, fy + .7, 5.9, 6.4, rgb(120, 160, 120), M.Glass, { tr = .35 })
	-- sapka askisi + sapka + mont (on duvar, kapinin solunda; kapi onu bos)
	B(m, cf, -5.2, -4.4, Y, Y + .15, -6.6, -5.8, wdD, M.Wood)
	B(m, cf, -4.9, -4.7, Y + .15, Y + 6.0, -6.3, -6.1, wdD, M.Wood)
	B(m, cf, -5.5, -4.9, Y + 5.4, Y + 5.55, -6.27, -6.13, wdD, M.Wood)
	B(m, cf, -4.7, -4.1, Y + 5.4, Y + 5.55, -6.27, -6.13, wdD, M.Wood)
	B(m, cf, -5.45, -4.95, Y + 3.2, Y + 5.4, -6.1, -5.7, rgb(110, 70, 46), M.Fabric)
	B(m, cf, -5.5, -4.9, Y + 6.0, Y + 6.08, -6.5, -5.9, rgb(70, 54, 40), M.Fabric)
	B(m, cf, -5.35, -5.05, Y + 6.08, Y + 6.4, -6.35, -6.05, rgb(70, 54, 40), M.Fabric)
	-- botlar (askinin yaninda)
	for i, x in ipairs({ -6.4, -5.8 }) do
		B(m, cf, x, x + .45, Y, Y + .3, -6.7, -5.7, rgb(60, 42, 30), M.Fabric)
		B(m, cf, x, x + .45, Y + .3, Y + 1.2, -6.7, -6.2, rgb(60, 42, 30), M.Fabric)
	end
	-- masada iki kupa + ekmek tahtasi
	B(m, cf, 5.2, 5.5, Y + 2.9, Y + 3.25, -2.6, -2.3, rgb(200, 80, 60), M.Marble)
	B(m, cf, 7.4, 7.7, Y + 2.9, Y + 3.25, -4.3, -4.0, rgb(60, 110, 160), M.Marble)
	B(m, cf, 5.6, 6.2, Y + 2.9, Y + 2.96, -4.4, -3.9, I.plankD, M.Wood)
	B(m, cf, 5.7, 6.1, Y + 2.96, Y + 3.2, -4.3, -4.0, rgb(196, 146, 84), M.Sand)
	return m
end

-- -------------------------------------------------------------------------------- CAMASIR IPI (iki direk + ip + asili havlu/tisortler, noclip)
function OBJ.Clothesline(cf, par, L)
	local m = model("Clothesline", par)
	for _, x in ipairs({ -L / 2, L / 2 }) do
		B(m, cf, x - .2, x + .2, 0, 6.2, -.2, .2, I.plankD, M.Wood)
		B(m, cf, x - .2, x + .2, 6.2, 6.4, -.9, .9, I.plankD, M.Wood)
	end
	for _, z in ipairs({ -.7, .7 }) do
		B(m, cf, -L / 2, L / 2, 6.12, 6.2, z - .04, z + .04, rgb(220, 214, 196), M.Fabric, { nc = true })
	end
	local cols = { rgb(200, 60, 50), rgb(60, 110, 170), rgb(236, 230, 214), rgb(90, 130, 80), rgb(230, 190, 60) }
	local x = -L / 2 + 1.2
	local i = 0
	while x < L / 2 - 2 do
		i = i + 1
		local w = (i % 2 == 0) and 1.6 or 2.2
		local h = (i % 2 == 0) and 2.6 or 1.8
		local z = (i % 3 == 0) and .7 or -.7
		B(m, cf, x, x + w, 6.12 - h, 6.12, z - .04, z + .04, cols[(i % #cols) + 1], M.Fabric, { nc = true })
		x = x + w + .5
	end
	return m
end

end

do -- kapsam (ust duzey yerel sinirini asmamak icin)
-- =====================================================================================================
-- V3 (A): YARDIMCILAR + KAMP ATESI (konik odun dizilimi, duzensiz tas halka) + YARIM KUTUK BANK +
-- KESIK KUTUK + BALTA + YARILMIS ODUN + DEVRIK KUTUK
-- =====================================================================================================
-- -------------------------------------------------------------------------------- KAMP ATESI: konik (cadir tipi) odun dizilimi
-- o.R: tas halka yaricapi, o.logs: uzun kutuk sayisi, o.d: kutuk capi, o.H: koni yuksekligi
function OBJ.Bonfire(cf, par, o)
	o = o or {}
	local m = model(o.name or "Campfire", par)
	local r = lcg(o.seed or 77)
	local R = o.R or 7.2
	local d = o.d or 1.5
	local H = o.H or 9
	local nL = o.logs or 6
	local rb = o.rb or (R - 2.6)
	-- kul yatagi (yuvarlak, iki kat) + korlar
	local ashD = (rb + d / 2 + .4) * 2
	CY(m, cf, "y", 0, 0, 0, .12, ashD, rgb(52, 46, 42), M.Slate)
	local top0 = .12
	CY(m, cf, "y", 0, top0, 0, .06, d * 1.2, rgb(36, 30, 28), M.Slate)
	-- merkez: dik tutusturma kutugu (uzun kutuklerin ust uclari buna yaslanir)
	local cd = d * .8
	local cH = H * .92
	CY(m, cf, "y", 0, top0 + .06, 0, cH, cd, BARKS[2], M.Wood)
	endGrain(m, cf * V(0, top0 + .06 + cH, 0), cf:VectorToWorldSpace(V(0, 1, 0)), cd, { nocrack = true })
	-- uzun kutukler: alt uc kul yataginda, ust uc merkez kutuga temas
	local function lean(ang, rB, hTop, rT, dd, col)
		local dir = V(math.cos(ang), 0, math.sin(ang))
		local Bp = cf * (dir * rB)
		local Tp = cf * (dir * rT + V(0, hTop, 0))
		local u = (Tp - Bp).Unit
		-- alt uc diskinin en alt noktasi zemine (kul ustu) degsin
		local lift = (dd / 2) * math.sqrt(math.max(0, 1 - u.Y * u.Y))
		local yb = (cf * V(0, top0, 0)).Y + lift
		Bp = V(Bp.X, yb, Bp.Z)
		Tp = Bp + u * ((Tp - Bp).Magnitude)
		cylAB(m, Bp, Tp, dd, col, M.Wood)
		endGrain(m, Tp, u, dd)
		barkStrips(m, Bp, Tp, dd, 3, r)
		return Bp, Tp
	end
	local a0 = r(0, 2 * PI)
	for i = 0, nL - 1 do
		local a = a0 + i * 2 * PI / nL
		-- ust uc: merkez kutuk yuzeyine yaklas (kose temasi icin kucuk pay)
		lean(a, rb, H * .78, cd / 2 + d / 2 + .05, d, BARKS[(i % #BARKS) + 1])
	end
	-- kisa ara kutukler: uzunlarin arasinda, daha alcakta biter
	for i = 0, nL - 1 do
		local a = a0 + (i + .5) * 2 * PI / nL
		lean(a, rb + .2, H * .42, rb * .62, d * .82, BARKS[((i + 2) % #BARKS) + 1])
	end
	-- korlar (kul ustunde kucuk parlak parcalar, kutuklere degmez)
	for i = 0, 5 do
		local a = a0 + (i + .25) * 2 * PI / 6
		local rr = rb * .58
		local w = r(.25, .45)
		B(m, cf * CF(math.cos(a) * rr, 0, math.sin(a) * rr) * ANG(0, r(0, 3), 0), -w, w, top0, top0 + .1, -w * .7, w * .7, (i % 2 == 0) and I.ember or rgb(255, 120, 40), M.Neon)
	end
	-- alev: gorunmez tasiyicilar (Fire + isik + kivilcim)
	local fp = B(m, cf, -.4, .4, top0 + 1.0, top0 + 1.8, -.4, .4, I.fire, M.Neon, { tr = 1, nc = true, nq = true, noshadow = true, name = "FireSource" })
	local fq = B(m, cf, -.3, .3, top0 + H * .5, top0 + H * .5 + .6, -.3, .3, I.fire, M.Neon, { tr = 1, nc = true, nq = true, noshadow = true, name = "FireSource" })
	for _, f in ipairs({ fp, fq }) do
		local fi = Instance.new("Fire")
		fi.Size = (f == fp) and (o.fire or 18) or (o.fire or 18) * .7
		fi.Heat = (f == fp) and 16 or 12
		fi.Color = Color3.fromRGB(255, 120, 40)
		fi.SecondaryColor = Color3.fromRGB(255, 196, 80)
		fi.Parent = f
	end
	addLight(fp, nil, o.light or 50, 2.4, rgb(255, 150, 70))
	local pe = Instance.new("ParticleEmitter")
	pe.Rate = 6
	pe.Lifetime = NumberRange.new(1.4, 2.4)
	pe.Speed = NumberRange.new(4, 7)
	pe.SpreadAngle = Vector2.new(22, 22)
	pe.Size = NumberSequence.new(.25, 0)
	pe.LightEmission = 1
	pe.Color = ColorSequence.new(Color3.fromRGB(255, 170, 70))
	pe.Parent = fq
	-- dev ates: kutukler / kul / korlar noclip -> koni icine girilip saklanilabilir (tas halka kati kalir)
	if o.noclip then
		for _, d2 in ipairs(m:GetDescendants()) do
			if d2:IsA("BasePart") then d2.CanCollide = false; d2.CanTouch = false end
		end
		m:SetAttribute("HideSpot", true)
	end
	-- tas halka: duzensiz boyut, yukseklik ve aci; iki renk ailesi
	local n = o.stones or 16
	for i = 0, n - 1 do
		local a = (i + r(-.12, .12)) / n * 2 * PI
		local chord = 2 * PI * (R - .9) / n
		local w = math.min(chord * .86, r(1.4, 2.0) * (o.ss or 1))
		local h = r(.8, 1.5) * (o.ss or 1)
		local dd = r(1.2, 1.7) * (o.ss or 1)
		local scf = cf * ANG(0, -a + PI / 2, 0) * CF(0, 0, -R) * ANG(0, r(-.1, .1), 0)
		stoneLump(m, scf, w, h, dd, r)
	end
	return m, { R = R + 1 }
end

-- -------------------------------------------------------------------------------- YARIM KUTUK BANK (boyuna yarilmis: duz kesik yuz yukari, kabuklu yuz asagi)
-- uzunluk yerel X boyunca; oturma yuksekligi ~2.0
function OBJ.LogBench(cf, par, o)
	o = o or {}
	local m = model("LogBench", par)
	local r = lcg(o.seed or 5)
	local L = o.l or 6.5
	local Rr = o.R or 1.2
	local c = Rr * .4
	local H = Rr * .85
	local t = .2
	local hl = o.leg or 1.0
	local fb = cf * ANG(0, PI / 2, 0)             -- yerel Z = bank boyu
	local bark = BARKS[irand(r, 1, #BARKS)]
	-- ayaklar: iki kisa kesik kutuk
	for _, z in ipairs({ -L / 2 + 1.1, L / 2 - 1.1 }) do
		local ld = 1.5
		CY(m, fb, "y", 0, 0, z, hl, ld, BARKS[irand(r, 1, #BARKS)], M.Wood)
		for q = 0, 3 do
			local ang = q * PI / 2 + .4
			local hh = hl * r(.6, .9)
			mk(V(.16, hh, .3), fb * CF(0, 0, z) * ANG(0, ang, 0) * CF(ld / 2 + .09, hh / 2, 0), bark, M.Wood, nil, m)
		end
	end
	local y0 = hl
	local yt = y0 + H
	-- govde: yamuk kesit (orta kutu + iki yan kama), kabuk rengi
	B(m, fb, -c, c, y0, yt - t, -L / 2, L / 2, bark, M.Wood)
	TRI(m, fb, c, yt - t, Rr - c, -(H - t), -L / 2, L / 2, bark, M.Wood)
	TRI(m, fb, -c, yt - t, -(Rr - c), -(H - t), -L / 2, L / 2, bark, M.Wood)
	-- ust kesik yuz (duz oturma yuzeyi, acik ahsap)
	B(m, fb, -Rr, Rr, yt - t, yt, -L / 2, L / 2, WOODCUT, M.Wood)
	-- uc yuzlerde lif plakasi (yamuk kesit) + halka cizgisi
	for _, e in ipairs({ -1, 1 }) do
		local z0, z1 = (e < 0) and (-L / 2 - .04) or (L / 2), (e < 0) and (-L / 2) or (L / 2 + .04)
		B(m, fb, -c, c, y0 + .04, yt - t, z0, z1, WOODCUT, M.Wood)
		TRI(m, fb, c, yt - t, Rr - c - .04, -(H - t - .04), z0, z1, WOODCUT, M.Wood)
		TRI(m, fb, -c, yt - t, -(Rr - c - .04), -(H - t - .04), z0, z1, WOODCUT, M.Wood)
		local zr0, zr1 = (e < 0) and (z0 - .02) or z1, (e < 0) and z0 or (z1 + .02)
		B(m, fb, -Rr * .55, Rr * .55, yt - t - .5, yt - t - .42, zr0, zr1, WOODRING, M.Wood)
		B(m, fb, -.07, .07, y0 + .25, yt - t - .55, zr0, zr1, WOODRING, M.Wood)
	end
	-- oturma yuzeyinde catlaklar ve bir budak
	for k = 1, 2 do
		local x = ((k == 1) and r(-.6, -.12) or r(.12, .6)) * Rr
		local cl = r(.3, .5) * L
		local cz = r(-.25, .25) * L
		B(m, fb, x - .03, x + .03, yt, yt + .015, cz - cl / 2, cz + cl / 2, rgb(140, 104, 66), M.Wood)
	end
	CY(m, fb, "y", .8 * Rr * ((r() < .5) and -1 or 1), yt, r(-.3, .3) * L, .015, .35, rgb(150, 110, 70), M.Wood)
	return m
end

-- -------------------------------------------------------------------------------- KESIK AGAC KUTUGU (sekizgen taban yakasi + silindir govde,
-- yillik halkalar, kabuk sirtlari; kokler sekizgen yuzlere tam oturan, kalinligi kademeyle azalan kesintisiz payandalar)
local function flareRoots(par, base, ri, hc, faces, r, col, sc, o)
	o = o or {}
	local fw = 2 * ri * math.tan(PI / 8) * .92
	local used = {}
	for _, k in ipairs(faces) do used[k % 8] = true end
	local function put(size, c, shape, cl)
		mk(size, c, cl or col, M.Wood, { shape = shape, name = o.name }, par)
		if o.reg then GREG.add(obbOf(c, size)) end
	end
	for _, k in ipairs(faces) do
		local Rf = base * ANG(0, k * PI / 4, 0) * CF(0, 0, -ri)
		local hA0 = math.min(hc * r(.8, .98), hc - .02)
		local hA1 = hA0 * r(.42, .55)
		local lA = r(1.0, 1.5) * sc
		local lB = r(.9, 1.5) * sc
		if o.ground then
			-- egimli zeminde: kokun tabani, izi boyunca en alcak zemin kotuna (gomulu kalmasin, havada da kalmasin)
			local gmin = 1e9
			for _, d in ipairs({ 0, lA * .5, lA, lA + lB * .6 }) do
				local w = Rf * V(0, 0, -d)
				gmin = math.min(gmin, groundY(w.X, w.Z))
			end
			local off = math.clamp(gmin - .3 - base.Position.Y, 0, hc * .45)
			Rf = Rf + V(0, off, 0)
		end
		local wA, wB = fw, fw * r(.55, .68)
		put(V(wA, hA1, lA), Rf * CF(0, hA1 / 2, -lA / 2))
		put(V(wA, hA0 - hA1, lA), Rf * CF(0, (hA0 + hA1) / 2, -lA / 2), "Wedge")
		put(V(wB, hA1, lB), Rf * CF(0, hA1 / 2, -lA - lB / 2), "Wedge", col:Lerp(Color3.new(0, 0, 0), .06))
		local sd = (r() < .5) and -1 or 1
		-- yan kokcuk yalniz komsu yuzde kok yoksa (bos acisal dilime dogru)
		if used[(k + 8 - sd) % 8] then sd = -sd end
		if r() < .7 and not used[(k + 8 - sd) % 8] and not used[(k + 8 - 2 * sd) % 8] then
			local zl = math.min(lA * .7, .9 * sc)
			local hr = hA1 * r(.7, .95)
			local ls = r(.6, 1.1) * sc
			put(V(zl, hr, ls), Rf * CF(sd * (wA / 2 + ls / 2), hr / 2, -lA / 2) * ANG(0, -sd * PI / 2, 0), "Wedge")
		end
	end
end
OBJ.FlareRoots = flareRoots
function OBJ.TreeStump(cf, par, s, seed, o)
	o = o or {}
	local r = lcg(seed)
	local m = model(o.name or "TreeStump", par)
	local d = (o.d or r(2.6, 3.4)) * s
	local h = (o.h or r(1.4, 2.2)) * s
	local ri = d / 2
	local hc = h * r(.36, .44)
	local bark = BARKS[irand(r, 1, #BARKS)]
	-- taban yakasi (sekizgen, govdeden hafif genis) + ust govde silindiri
	CHB(m, cf, -ri, ri, 0, hc, -ri, ri, ri * (2 - math.sqrt(2)), bark:Lerp(Color3.new(0, 0, 0), .08), M.Wood)
	CY(m, cf, "y", 0, hc, 0, h - hc, d, bark, M.Wood)
	-- kesik yuz + halkalar + oz + catlak
	CY(m, cf, "y", 0, h, 0, .05, d - .12, WOODCUT, M.Wood)
	CY(m, cf, "y", 0, h + .05, 0, .02, (d - .12) * .72, WOODRING, M.Wood)
	if o.axeTop then
		-- balta kutugu: ortada genis tek kotlu ust halka (balta kesigi tam merkeze oturur)
		CY(m, cf, "y", 0, h + .07, 0, .02, 1.36, WOODCUT, M.Wood)
	else
		CY(m, cf, "y", 0, h + .07, 0, .02, (d - .12) * .5, WOODCUT, M.Wood)
		CY(m, cf, "y", 0, h + .09, 0, .02, (d - .12) * .26, WOODRING, M.Wood)
		CY(m, cf, "y", 0, h + .11, 0, .02, (d - .12) * .08, WOODPITH, M.Wood)
	end
	local ca = r(0, 2 * PI)
	B(m, cf * ANG(0, ca, 0), (d - .12) * .37, (d - .12) * .48, h + .05, h + .062, -.025, .025, rgb(110, 80, 52), M.Wood)
	-- kabuk sirtlari: silindir bolumune teget dikey seritler
	local nr = 9
	for q = 0, nr - 1 do
		local a = q * 2 * PI / nr
		local hh = (h - hc) * r(.5, .92)
		mk(V(.3, hh, .16), cf * ANG(0, a, 0) * CF(0, hc + hh / 2 + r(0, h - hc - hh), -(d / 2 + .081)), BARKS[irand(r, 1, #BARKS)], M.Wood, nil, m)
	end
	-- kokler (sekizgen yuzlerden)
	local faces, used = {}, {}
	local nRt = irand(r, 4, 6)
	while #faces < nRt do
		local f = irand(r, 0, 7)
		if not used[f] then used[f] = true table.insert(faces, f) end
	end
	flareRoots(m, cf, ri, hc, faces, r, bark, s * (o.rootScale or 1))
	-- yosun lekesi (bazen, kesik yuzun kenarinda)
	if o.moss ~= false and r() < .5 then
		local a = ca + PI
		mk(V(d * .23, .02, d * .08), cf * ANG(0, a, 0) * CF(0, h + .06, -(d * .42)), I.rockM, M.Grass, nil, m)
	end
	return m, d / 2 + 2.6 * s, h + .05
end

-- -------------------------------------------------------------------------------- dikdortgen olmayan plaka: cf'nin XY duzleminde dışbukey cokgen,
-- kalinlik cf Z boyunca (merkezli). Ucgen yelpaze -> her ucgen iki dik ucgen kama (yuzeyler yalniz temas eder).
local function platePoly(par, cf, pts, t, col, mat, o)
	for i = 2, #pts - 1 do
		local tri = { pts[1], pts[i], pts[i + 1] }
		local best, bi = -1, 1
		for j = 1, 3 do
			local L = (tri[j % 3 + 1] - tri[j]).Magnitude
			if L > best then best, bi = L, j end
		end
		local A, Bp, Cp = tri[bi], tri[bi % 3 + 1], tri[(bi + 1) % 3 + 1]
		local ab = Bp - A
		local D = A + ab * ((Cp - A):Dot(ab) / ab:Dot(ab))
		local h = (Cp - D).Magnitude
		if h > 1e-3 then
			for _, E in ipairs({ A, Bp }) do
				local leg = (E - D).Magnitude
				if leg > 1e-3 then
					local uE, uC = (E - D) / leg, (Cp - D) / h
					local Y3, Z3 = V(uC.X, uC.Y, 0), V(-uE.X, -uE.Y, 0)
					local ctr = D + (E - D) / 2 + (Cp - D) / 2
					local oo = {} if o then for k2, v in pairs(o) do oo[k2] = v end end
					oo.shape = "Wedge"
					mk(V(t, h, leg), cf * CFrame.fromMatrix(V(ctr.X, ctr.Y, 0), Y3:Cross(Z3), Y3, Z3), col, mat, oo, par)
				end
			end
		end
	end
end
-- dışbukey cokgeni f(p) >= 0 yari duzlemine kirp
local function clipPoly(pts, f)
	local out = {}
	for i = 1, #pts do
		local a, b = pts[i], pts[i % #pts + 1]
		local fa, fb = f(a), f(b)
		if fa >= 0 then table.insert(out, a) end
		if (fa >= 0) ~= (fb >= 0) then table.insert(out, a + (b - a) * (fa / (fa - fb))) end
	end
	return out
end
local function isRect(pts)
	if #pts ~= 4 then return false end
	local xs, ys = {}, {}
	for _, p in ipairs(pts) do xs[string.format("%.4f", p.X)] = true; ys[string.format("%.4f", p.Y)] = true end
	local nx, ny = 0, 0
	for _ in pairs(xs) do nx = nx + 1 end
	for _ in pairs(ys) do ny = ny + 1 end
	return nx == 2 and ny == 2
end

-- -------------------------------------------------------------------------------- BALTA (gercek kesim baltasi oranlari: ~ 36" hickory sap, 3.5-4 lb bas)
-- yerel: sap +Y (topuz y=0 -> goz), agiz +X, kalinlik Z. cutY verilirse (dunya kotu) agiz o duzlemde kesilir:
-- kesilen kisim kutugun icinde kalir (gorunmez), gorunen kisim tam yuzeyde biter -> gercek saplanma gorunumu.
local AXW = { hick = rgb(196, 152, 102), hickD = rgb(166, 122, 78), knob = rgb(140, 98, 60), steel = rgb(64, 66, 72), steelD = rgb(48, 50, 56), bevel = rgb(200, 204, 210), poll = rgb(150, 152, 156), wedgeW = rgb(96, 70, 44) }
local function axeModel(par, cf, cutY, sc)
	local m = model("Axe", par)
	sc = sc or 1
	local function sB(x0, x1, y0, y1, z0, z1, col, mat, o) return B(m, cf, x0 * sc, x1 * sc, y0 * sc, y1 * sc, z0 * sc, z1 * sc, col, mat, o) end
	local function sCY(y, len, d, col, mat, z) return CY(m, cf, "y", 0, y * sc, (z or 0) * sc, len * sc, d * sc, col, mat) end
	-- SAP: topuz (sisik uc) + kavrama + karin + bogaz + omuz (goze dogru genisler); kesitler es eksenli silindirler
	local H = { { 0, .07, .31, AXW.knob }, { .07, .24, .28, AXW.hickD }, { .24, .42, .235, AXW.hick }, { .42, 1.3, .215, AXW.hick }, { 1.3, 2.05, .225, AXW.hick }, { 2.05, 2.5, .2, AXW.hick }, { 2.5, 2.64, .225, AXW.hickD } }
	for _, q in ipairs(H) do sCY(q[1], q[2] - q[1], q[3], q[4], M.Wood) end
	-- BAS: dudak (sapi saran alt cikinti) + goz + topuz + kademeli incelen yanaklar + parlak bileme agzi
	sB(-.11, .11, 2.64, 2.74, -.125, .125, AXW.steelD, M.Metal)
	sB(-.14, .14, 2.74, 3.16, -.15, .15, AXW.steel, M.Metal)
	sB(-.36, -.14, 2.76, 3.14, -.14, .14, AXW.steel, M.Metal)
	sB(-.38, -.36, 2.79, 3.11, -.115, .115, AXW.poll, M.Metal)
	sB(-.115, .115, 3.16, 3.19, -.12, .12, AXW.steelD, M.Metal)
	-- sapin ust ucu (gozden tasan) + agac kama izi + celik yuvarlak kama
	sCY(3.19, .05, .19, AXW.hick, M.Wood)
	sB(-.085, .085, 3.24, 3.255, -.012, .012, AXW.wedgeW, M.Wood)
	sCY(3.24, .015, .05, AXW.poll, M.Metal, .05)
	-- yanak / ag plakalari (yan profil XY; kalinlik Z)
	local PL = {
		{ { V2(.14, 2.73), V2(.30, 2.73), V2(.30, 3.17), V2(.14, 3.17) }, .22, AXW.steel },
		{ { V2(.30, 2.73), V2(.44, 2.68), V2(.44, 3.21), V2(.30, 3.17) }, .155, AXW.steel },
		{ { V2(.44, 2.68), V2(.56, 2.61), V2(.56, 3.27), V2(.44, 3.21) }, .095, AXW.steel },
		{ { V2(.56, 2.61), V2(.63, 2.58), V2(.63, 3.30), V2(.56, 3.27) }, .045, AXW.bevel },
	}
	local fcut
	if cutY then
		local a, b, y0 = cf.RightVector.Y, cf.UpVector.Y, cf.Position.Y
		fcut = function(p) return y0 + a * p.X + b * p.Y - cutY end
	end
	local cutPts = {}
	for _, pl in ipairs(PL) do
		local pts = {}
		for i, p in ipairs(pl[1]) do pts[i] = p * sc end
		if fcut then
			pts = clipPoly(pts, fcut)
			for _, p in ipairs(pts) do if math.abs(fcut(p)) < 1e-4 then table.insert(cutPts, p) end end
		end
		if #pts >= 3 then
			local o = { name = (pl[3] == AXW.bevel) and "AxeBevel" or "AxeHead" }
			if isRect(pts) then
				local x0, x1, y0, y1 = 1e9, -1e9, 1e9, -1e9
				for _, p in ipairs(pts) do x0, x1, y0, y1 = math.min(x0, p.X), math.max(x1, p.X), math.min(y0, p.Y), math.max(y1, p.Y) end
				B(m, cf, x0, x1, y0, y1, -pl[2] * sc / 2, pl[2] * sc / 2, pl[3], M.Metal, o)
			else
				platePoly(m, cf, pts, pl[2] * sc, pl[3], M.Metal, o)
			end
		end
	end
	for _, d in ipairs(m:GetChildren()) do if d.Name == "AxeBevel" then d.Reflectance = .18 end end
	-- uretici damgasi yerine: yanakta hafif cukur dikdortgen (yazi yok)
	for _, sz in ipairs({ -1, 1 }) do
		sB(.17, .27, 2.86, 3.02, sz > 0 and .11 or -.115, sz > 0 and .115 or -.11, AXW.steelD, M.Metal)
	end
	return m, cutPts
end

-- -------------------------------------------------------------------------------- BALTALI KUTUK (kutuk + saplanmis balta + kesik izi + talaslar + yarilmis odunlar)
function OBJ.AxeStump(cf, par)
	local m = model("AxeStump", par)
	local sm, rad, top = OBJ.TreeStump(cf, m, 1, 4242, { d = 2.8, h = 1.8, moss = false, name = "ChoppingBlock", rootScale = .6, axeTop = true })
	local cutTop = 1.8 + .09                    -- dis kesik yuz (tek kot halka bolgesi)
	local kerfT = .02
	-- poz: sap 30 derece yukari, yatay yonu u; agiz asagi (topuz yonune dogru egik). Kesik, kutuk kenarina yakin teget bir kiris.
	local e = RAD(24)
	local AS = 1.38
	local ang = RAD(-35)
	local Rr = 0                                 -- kesigin kutuk merkezine uzakligi (dis halka bolgesi)
	local u = V(math.cos(ang), 0, math.sin(ang))
	local radial = V(-u.Z, 0, u.X)
	local Yw = -u * math.cos(e) - V(0, 1, 0) * math.sin(e)
	local Zw = u:Cross(V(0, 1, 0)).Unit
	local Xw = Yw:Cross(Zw).Unit
	if Xw.Y > 0 then Zw = -Zw; Xw = -Xw end
	local Rot = CFrame.fromMatrix(V(), Xw, Yw, Zw)
	-- burnun (toe: x .63, y 3.30) kesik yuzeyin .26 altinda olmasi
	local toeL = V(.63, 3.30, 0) * AS
	local toeW = Rot * toeL
	local cutY = cutTop + kerfT
	local target = radial * Rr + V(0, cutY - .3, 0) - u * .34
	local acfLocal = CF(target - toeW) * Rot
	local acf = cf * acfLocal
	local _, cutPts = axeModel(m, acf, (cf * V(0, cutY, 0)).Y, AS)
	-- kesik izi (kerf): kesilen ag hattinin kutuk yuzeyindeki izdusumu; koyu ince serit
	if #cutPts >= 2 then
		local pa, pb, best = nil, nil, -1
		for i = 1, #cutPts do for j = i + 1, #cutPts do
			local d = (cutPts[i] - cutPts[j]).Magnitude
			if d > best then best, pa, pb = d, cutPts[i], cutPts[j] end
		end end
		local wa, wb = acf * V(pa.X, pa.Y, 0), acf * V(pb.X, pb.Y, 0)
		local la, lb = cf:PointToObjectSpace(wa), cf:PointToObjectSpace(wb)
		local mid = (la + lb) / 2
		local dir = V(lb.X - la.X, 0, lb.Z - la.Z)
		local L = dir.Magnitude + .14
		local kc = CFrame.lookAt(V(mid.X, cutTop + kerfT / 2, mid.Z), V(mid.X + dir.X, cutTop + kerfT / 2, mid.Z + dir.Z))
		mk(V(.36, kerfT, L), cf * kc, rgb(58, 40, 26), M.Wood, { name = "Kerf" }, m)
		-- kesikten yayilan ince catlak (kerfin ucundan disa)
		local ce = kc * CF(0, 0, -L / 2 - .06)
		mk(V(.035, .012, .12), cf * ce * CF(0, -kerfT / 2 + .006, 0), rgb(96, 70, 46), M.Wood, { name = "Crack" }, m)
	end
	-- talaslar (zeminde, yatik ince yongalar)
	local rc = lcg(4343)
	for k = 1, 9 do
		local a = -1.9 + k * .33 + rc(-.08, .08)
		local rr = rc(3.4, 3.9)
		local w, l = rc(.12, .22), rc(.3, .6)
		mk(V(w, .04, l), cf * CF(math.cos(a) * rr, .02, math.sin(a) * rr) * ANG(0, rc(0, PI), 0), (k % 3 == 0) and WOODRING or WOODCUT, M.Wood, { name = "WoodChip" }, m)
	end
	-- yarilmis odunlar (yarim kutuk kesitli) + bir yuvarlak kutuk
	local r = lcg(91)
	for i, q in ipairs({ { 4.6, -2.6, 20 }, { -4.4, 2.8, -35 }, { 3.6, 4.0, 70 } }) do
		local c2 = cf * CF(q[1], 0, q[2]) * ANG(0, RAD(q[3]), 0)
		local L, Rr2 = r(2.0, 2.6), r(.72, .88)
		local c = Rr2 * .4
		local Hh = Rr2 * .85
		local t = .12
		B(m, c2, -c, c, 0, Hh - t, -L / 2, L / 2, BARKS[irand(r, 1, 4)], M.Wood)
		TRI(m, c2, c, Hh - t, Rr2 - c, -(Hh - t), -L / 2, L / 2, BARKS[irand(r, 1, 4)], M.Wood)
		TRI(m, c2, -c, Hh - t, -(Rr2 - c), -(Hh - t), -L / 2, L / 2, BARKS[irand(r, 1, 4)], M.Wood)
		B(m, c2, -Rr2, Rr2, Hh - t, Hh, -L / 2, L / 2, WOODCUT, M.Wood)
	end
	local A0 = cf * V(-3.8, .55, -3.6)
	local B0 = cf * V(-1.8, .55, -4.6)
	cylAB(m, A0, B0, 1.1, BARKS[1], M.Wood)
	endGrain(m, A0, (A0 - B0).Unit, 1.1)
	endGrain(m, B0, (B0 - A0).Unit, 1.1)
	return m
end

-- -------------------------------------------------------------------------------- DEVRIK KUTUK (silindir + kabuk seritleri + kesik/kirik uclar + dal kopuklari + yosun)
function OBJ.FallenLog(par, a, b, d, seed)
	local r = lcg(seed)
	local m = model("FallenLog", par)
	local u = (b - a).Unit
	local L = (b - a).Magnitude
	cylAB(m, a, b, d, BARKS[irand(r, 1, #BARKS)], M.Wood)
	endGrain(m, b, u, d)
	-- kirik uc: kucuk kiymiklar (kama)
	local fa = CFrame.lookAt(a, a - u)
	for k = 0, 2 do
		local ang = k * 2.1 + r(-.3, .3)
		local hh = r(.4, .7)
		mk(V(.25, d * .28, hh), fa * CFrame.Angles(0, 0, k * 2.094 + r(-.2, .2)) * CF(0, d * .3, -hh / 2), WOODCUT, M.Wood, { shape = "Wedge" }, m)
	end
	barkStrips(m, a, b, d, 4, r, nil, { -40, 40, 150, 210 })
	-- dal kopuklari (yan, eksene dik; teget temas)
	local base = CFrame.lookAt(a, b)
	for k, t in ipairs({ .25, .55, .8 }) do
		local sd = (k % 2 == 0) and 1 or -1
		local sl = r(.5, .9)
		mk(V(sl, .32, .32), base * CF(sd * (d / 2 + sl / 2), 0, -t * L), BARKS[2], M.Wood, nil, m)
	end
	-- ust yuzde yosun seridi (teget)
	mk(V(d * .3, .1, L * .5), base * CF(0, d / 2 + .05, -L * r(.35, .6)), I.rockM, M.Grass, nil, m)
	return m
end


-- -------------------------------------------------------------------------------- ODUN YIGINI (iki kizak uzerinde piramit dizili silindir kutukler; on yuzde kesik uclar)
function OBJ.Woodpile(cf, par, o)
	o = o or {}
	local m = model("Woodpile", par)
	local r = lcg(o.seed or 61)
	local W = o.l or 8
	local d = 1.0
	local Ll = 2.6
	-- kizaklar
	for _, z in ipairs({ -Ll / 2 + .4, Ll / 2 - .4 }) do B(m, cf, -W / 2, W / 2, 0, .3, z - .2, z + .2, I.plankD, M.Wood) end
	local n0 = math.floor(W / d)
	local row = 0
	while n0 - row >= 2 and row < 3 do
		local n = n0 - row
		local y = .3 + d / 2 + row * d * .866
		for i = 0, n - 1 do
			local x = (i - (n - 1) / 2) * d
			local dd = d * r(.94, 1.0)
			local A = cf * V(x, y, -Ll / 2)
			local Bp = cf * V(x, y, Ll / 2 + r(-.15, .15))
			cylAB(m, A, Bp, dd, BARKS[irand(r, 1, #BARKS)], M.Wood)
			endGrain(m, A, (A - Bp).Unit, dd, { nocrack = (i % 2 == 1) })
		end
		row = row + 1
	end
	-- iki yanda dik destek kazigi
	for _, sx in ipairs({ -1, 1 }) do B(m, cf, sx * (W / 2) - (sx > 0 and 0 or .3), sx * (W / 2) + (sx > 0 and .3 or 0), 0, 2.8, -.2, .2, I.logD, M.Wood) end
	return m
end
end

do -- kapsam (ust duzey yerel sinirini asmamak icin)
-- =====================================================================================================
-- V3 (B): OUTDOOR FENER, YON TABELASI (simgeli), GAZ FENERI (magara), MADEN KASKI, KAZMA, RAY HATTI,
-- DEVRILMIS MADEN ARABASI, KRISTAL OLUSUMU, MAGARA GIRIS AHSAP CERCEVESI
-- =====================================================================================================
local IRON, IRONL, BRASS = rgb(46, 46, 50), rgb(84, 86, 92), rgb(168, 132, 70)
local GLASSC = rgb(250, 236, 200)
local WARM = rgb(255, 206, 140)

-- -------------------------------------------------------------------------------- KARE FENER (V5; yerel: alt merkez orijin; s olcek; toplam yukseklik tam 2.2*s)
-- kademeli taban + 4 kose dikmesi + cam paneller + ara kusak citalari + ust cerceve + kesik piramit cati (duz tepe, 4 kenar
-- kamasi + 4 kose kamasi: sivri ucgen hatasi yok) + saçak bandi + havalandirma bacasi + delikli tepe kapagi + asma halkasi;
-- icerde pirinc mumluk + mum + kucuk alev (isik)
local function truncPyr(par, cf, a, at, h, col, mat)
	-- cf: taban merkezi; a: taban yari genislik, at: tepe yari genislik
	local c = a - at
	if at > .005 then mk(V(2 * at, h, 2 * at), cf * CF(0, h / 2, 0), col, mat, nil, par) end
	local up = V(0, 1, 0)
	for _, d in ipairs({ V(1, 0, 0), V(-1, 0, 0), V(0, 0, 1), V(0, 0, -1) }) do
		local Zw = -d
		mk(V(2 * at, h, c), cf * CFrame.fromMatrix(d * (at + c / 2) + up * (h / 2), up:Cross(Zw), up, Zw), col, mat, { shape = "Wedge" }, par)
	end
	for _, q in ipairs(CWQ) do
		mk(V(c, h, c), cf * CF(q[1] * (at + c / 2), h / 2, q[2] * (at + c / 2)) * ANG(0, q[3], 0), col, mat, { shape = "Corner" }, par)
	end
end
OBJ.TruncPyr = truncPyr
local function lanternBox(par, cf, s, light, rng)
	local m = model("Lantern", par)
	local w = 1.0 * s
	local hw = w / 2
	local IR, IRD = IRON, rgb(34, 34, 38)
	-- taban: genis alt plaka + kademeli ikinci plaka
	B(m, cf, -hw - .08 * s, hw + .08 * s, 0, .06 * s, -hw - .08 * s, hw + .08 * s, IRD, M.Metal)
	B(m, cf, -hw - .02 * s, hw + .02 * s, .06 * s, .12 * s, -hw - .02 * s, hw + .02 * s, IR, M.Metal)
	local y0, y1 = .12 * s, 1.38 * s
	-- kose dikmeleri
	local cp = .09 * s
	for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
		B(m, cf, sx > 0 and hw - cp or -hw, sx > 0 and hw or -hw + cp, y0, y1, sz > 0 and hw - cp or -hw, sz > 0 and hw or -hw + cp, IR, M.Metal)
	end end
	-- camlar + her yuzde ara kusak (camin dis yuzune degen ince cita) + alt suslu bant
	local gt = .035 * s
	local ym = y0 + (y1 - y0) * .62
	for _, sz in ipairs({ -1, 1 }) do
		local zc = sz * (hw - cp / 2)
		B(m, cf, -hw + cp, hw - cp, y0, y1, zc - gt / 2, zc + gt / 2, GLASSC, M.Glass, { tr = .6, noshadow = true })
		local zo = zc + sz * gt / 2
		B(m, cf, -hw + cp, hw - cp, ym - .03 * s, ym + .03 * s, sz > 0 and zo or zo - .03 * s, sz > 0 and zo + .03 * s or zo, IR, M.Metal)
		B(m, cf, -hw + cp, hw - cp, y0, y0 + .12 * s, sz > 0 and zo or zo - .03 * s, sz > 0 and zo + .03 * s or zo, IR, M.Metal)
	end
	for _, sx in ipairs({ -1, 1 }) do
		local xc = sx * (hw - cp / 2)
		B(m, cf, xc - gt / 2, xc + gt / 2, y0, y1, -hw + cp, hw - cp, GLASSC, M.Glass, { tr = .6, noshadow = true })
		local xo = xc + sx * gt / 2
		B(m, cf, sx > 0 and xo or xo - .03 * s, sx > 0 and xo + .03 * s or xo, ym - .03 * s, ym + .03 * s, -hw + cp, hw - cp, IR, M.Metal)
		B(m, cf, sx > 0 and xo or xo - .03 * s, sx > 0 and xo + .03 * s or xo, y0, y0 + .12 * s, -hw + cp, hw - cp, IR, M.Metal)
	end
	-- ust cerceve + sacak bandi
	B(m, cf, -hw - .04 * s, hw + .04 * s, y1, y1 + .07 * s, -hw - .04 * s, hw + .04 * s, IR, M.Metal)
	B(m, cf, -hw - .12 * s, hw + .12 * s, y1 + .07 * s, y1 + .12 * s, -hw - .12 * s, hw + .12 * s, IRD, M.Metal)
	-- kesik piramit cati
	local yr = y1 + .12 * s
	local rh = .36 * s
	truncPyr(m, cf * CF(0, yr, 0), hw + .12 * s, .13 * s, rh, IR, M.Metal)
	-- havalandirma bacasi + tepe kapagi + asma halkasi (iki dik + ust cubuk)
	local yv = yr + rh
	B(m, cf, -.1 * s, .1 * s, yv, yv + .1 * s, -.1 * s, .1 * s, IRD, M.Metal)
	B(m, cf, -.14 * s, .14 * s, yv + .1 * s, yv + .14 * s, -.14 * s, .14 * s, IR, M.Metal)
	local yh = yv + .14 * s
	local top = 2.2 * s
	for _, sx in ipairs({ -1, 1 }) do B(m, cf, sx * .09 * s - .025 * s, sx * .09 * s + .025 * s, yh, top - .04 * s, -.025 * s, .025 * s, IR, M.Metal) end
	B(m, cf, -.115 * s, .115 * s, top - .04 * s, top, -.025 * s, .025 * s, IR, M.Metal)
	-- ic: pirinc mumluk (tabak + govde) + mum + alev
	CY(m, cf, "y", 0, .12 * s, 0, .04 * s, .44 * s, BRASS, M.Metal)
	CY(m, cf, "y", 0, .16 * s, 0, .14 * s, .24 * s, BRASS, M.Metal)
	CY(m, cf, "y", 0, .30 * s, 0, .42 * s, .17 * s, rgb(240, 232, 210), M.SmoothPlastic)
	local flame = CY(m, cf, "y", 0, .72 * s, 0, .16 * s, .08 * s, WARM, M.Neon)
	if light then addLight(flame, nil, 22 * s, 1.0, rgb(255, 196, 120)) end
	return top
end

-- -------------------------------------------------------------------------------- DIS MEKAN FENER DIREGI (V5): iki kademeli tas temel, civatali demir
-- ayak, sekizgen ahsap direk + demir bilezikler, kesik piramit tepe kapagi, iki destekli demir kol, kanca + iki zincir halkasi, fener
function OBJ.LanternPost(cf, par, o)
	o = o or {}
	local m = model("LanternPost", par)
	local H = o.h or 10.5
	local pw = .6
	B(m, cf, -.85, .85, 0, .35, -.85, .85, I.stoneD, M.Slate)
	B(m, cf, -.7, .7, .35, .6, -.7, .7, I.stone, M.Cobble)
	B(m, cf, -.5, .5, .6, .7, -.5, .5, IRON, M.Metal)
	for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
		CY(m, cf, "y", sx * .38, .7, sz * .38, .06, .1, IRONL, M.Metal)
	end end
	-- sekizgen direk (pahli kenarlar) + demir bilezikler (direge degen ayri kademeler)
	local segY = { .7, 1.6, H - .9, H }
	CHB(m, cf, -pw / 2, pw / 2, segY[1], segY[2] - .12, -pw / 2, pw / 2, pw * .29, I.logD, M.Wood)
	B(m, cf, -pw / 2 - .04, pw / 2 + .04, segY[2] - .12, segY[2], -pw / 2 - .04, pw / 2 + .04, IRON, M.Metal)
	CHB(m, cf, -pw / 2, pw / 2, segY[2], segY[3], -pw / 2, pw / 2, pw * .29, I.logD, M.Wood)
	B(m, cf, -pw / 2 - .04, pw / 2 + .04, segY[3], segY[3] + .12, -pw / 2 - .04, pw / 2 + .04, IRON, M.Metal)
	CHB(m, cf, -pw / 2, pw / 2, segY[3] + .12, H, -pw / 2, pw / 2, pw * .29, I.logD, M.Wood)
	B(m, cf, -pw / 2 - .07, pw / 2 + .07, H, H + .1, -pw / 2 - .07, pw / 2 + .07, IRON, M.Metal)
	OBJ.TruncPyr(m, cf * CF(0, H + .1, 0), pw / 2 + .07, .08, .3, IRON, M.Metal)
	-- demir kol (+Z) + iki capraz destek
	local L = 2.5
	B(m, cf, -.09, .09, H - .62, H - .42, pw / 2, pw / 2 + L, IRON, M.Metal)
	B(m, cf, -.05, .05, H - .42, H - .3, pw / 2 + L - .14, pw / 2 + L, IRON, M.Metal)
	local a = cf * V(0, H - 2.0, pw / 2)
	local b = cf * V(0, H - .62, pw / 2 + 1.6)
	ropeBetween(m, a, cf.LookVector * -1, b, V(0, -1, 0), .06, IRON).Material = M.Metal
	local a2 = cf * V(0, H - 1.3, pw / 2)
	local b2 = cf * V(0, H - .62, pw / 2 + .8)
	ropeBetween(m, a2, cf.LookVector * -1, b2, V(0, -1, 0), .05, IRON).Material = M.Metal
	-- kanca + iki zincir halkasi (dik acili, ust uste degen)
	local hx = pw / 2 + L - .3
	B(m, cf, -.05, .05, H - .92, H - .62, hx - .05, hx + .05, IRON, M.Metal)
	B(m, cf, -.07, .07, H - 1.12, H - .92, hx - .02, hx + .02, IRON, M.Metal)
	B(m, cf, -.02, .02, H - 1.32, H - 1.12, hx - .07, hx + .07, IRON, M.Metal)
	local s = o.s or 1
	local topY = 2.2 * s
	lanternBox(m, cf * CF(0, H - 1.32 - topY, hx), s, o.light)
	return m
end

-- -------------------------------------------------------------------------------- MADEN GAZ FENERI (yuvarlak: taban, cam silindir, kafes, sapka, sap)
local function gasLantern(par, cf, s, light)
	local m = model("GasLantern", par)
	CY(m, cf, "y", 0, 0, 0, .14 * s, .9 * s, IRON, M.Metal)
	CY(m, cf, "y", 0, .14 * s, 0, .18 * s, .62 * s, BRASS, M.Metal)
	-- cam silindir + ic alev
	local gl = CY(m, cf, "y", 0, .32 * s, 0, .8 * s, .52 * s, rgb(255, 214, 150), M.Glass, { tr = .3, noshadow = true })
	-- kafes cubuklari (camin disinda, teget)
	for q = 0, 3 do
		local a = q * PI / 2 + PI / 4
		B(m, cf * ANG(0, a, 0), -.03 * s, .03 * s, .32 * s, 1.12 * s, .26 * s, .32 * s, IRON, M.Metal)
	end
	CY(m, cf, "y", 0, 1.12 * s, 0, .1 * s, .78 * s, IRON, M.Metal)
	CY(m, cf, "y", 0, 1.22 * s, 0, .22 * s, .5 * s, IRON, M.Metal)
	CY(m, cf, "y", 0, 1.44 * s, 0, .1 * s, .22 * s, IRON, M.Metal)
	-- tasima sapi (yay): iki dik + ust cubuk
	for _, sx in ipairs({ -1, 1 }) do B(m, cf, sx * .39 * s - .025 * s, sx * .39 * s + .025 * s, 1.22 * s, 1.75 * s, -.025 * s, .025 * s, IRON, M.Metal) end
	B(m, cf, -.415 * s, .415 * s, 1.75 * s, 1.8 * s, -.025 * s, .025 * s, IRON, M.Metal)
	-- sicak cam (ic alev isigi cam govdeden)
	if light then addLight(gl, nil, 26, 1.1, rgb(255, 180, 100)) end
	return m, 1.8 * s
end
OBJ.GasLantern = gasLantern
OBJ.LanternBox = lanternBox

-- -------------------------------------------------------------------------------- YON TABELASI (uzun yuvarlak direk, oklu levhalar, simgeler, demir baglanti)
local SIGNC = {
	tents = { rgb(46, 104, 64), rgb(236, 226, 196) },
	cabins = { rgb(120, 74, 42), rgb(240, 222, 180) },
	food = { rgb(170, 52, 40), rgb(250, 232, 196) },
	dock = { rgb(36, 84, 136), rgb(226, 236, 244) },
	cave = { rgb(70, 70, 74), rgb(230, 222, 200) },
	camp = { rgb(196, 120, 36), rgb(60, 40, 24) },
}
-- simge: levha yuzunde (yerel: x saga, y yukari, levha yuzu +Z), merkez (0,0), boyut ~0.6
local function icon(par, f, kind, col, z0, z1)
	local function tri(x0, y0, w, h, c) TRI(par, f, x0, y0, w, h, z0, z1, c or col, M.SmoothPlastic) end
	local function bx(x0, x1, y0, y1, c) B(par, f, x0, x1, y0, y1, z0, z1, c or col, M.SmoothPlastic) end
	if kind == "tents" then
		tri(0, -.3, .34, .5) tri(0, -.3, -.34, .5)
		bx(.38, .62, -.3, -.26)
	elseif kind == "cabins" then
		bx(-.26, .26, -.3, .02)
		tri(0, .02, .34, .26) tri(0, .02, -.34, .26)
		bx(.22, .3, .12, .3)
	elseif kind == "food" then
		CY(par, f, "z", 0, 0, z0, z1 - z0, .44, col, M.SmoothPlastic)
		bx(-.46, -.4, -.3, .3) bx(.4, .46, -.3, .3)
	elseif kind == "dock" then
		bx(-.3, .3, -.3, -.16)
		tri(.3, -.16, .14, -0.0001 + .0)
		bx(-.03, .03, -.16, .3)
		tri(.03, -.1, .26, .36)
	elseif kind == "cave" then
		bx(-.32, -.18, -.3, .1) bx(.18, .32, -.3, .1)
		bx(-.32, .32, .1, .24)
		tri(.32, .1, .12, .14) tri(-.32, .1, -.12, .14)
	elseif kind == "camp" then
		tri(0, -.3, .2, .56) tri(0, -.3, -.2, .56)
		bx(-.32, .32, -.36, -.3)
	end
end
function OBJ.Signpost(cf, par, dirs)
	local m = model("DirectionSign", par)
	local Hp = 11
	local pd = .8
	-- tas temel halkasi + direk + tepe sapkasi
	B(m, cf, -1.0, 1.0, 0, .45, -1.0, 1.0, I.stoneD, M.Cobble)
	CY(m, cf, "y", 0, .45, 0, Hp - .45, pd, I.logD, M.Wood)
	CY(m, cf, "y", 0, Hp, 0, .12, pd + .25, IRON, M.Metal)
	for q = 0, 3 do
		local fr = cf * ANG(0, q * PI / 2, 0)
		mk(V(.53, .5, .53), fr * CF(.265, Hp + .12 + .25, .265) * ANG(0, PI, 0), rgb(120, 40, 30), M.Wood, { shape = "Wedge" }, m)
	end
	-- levhalar
	dirs = dirs or {}
	local y = Hp - 1.3
	for i, d in ipairs(dirs) do
		local c = SIGNC[d.kind] or SIGNC.camp
		local fr = cf * ANG(0, RAD(d.yaw) + PI / 2, 0)     -- levha yerel +X = gidis yonu
		local L, Hb, T = 4.4, 1.05, .2
		local x0 = pd / 2
		B(m, fr, x0, x0 + L, y - Hb / 2, y + Hb / 2, -T / 2, T / 2, c[1], M.WoodPlanks)
		-- ok ucu (iki kama)
		TRI(m, fr, x0 + L, y, .7, Hb / 2, -T / 2, T / 2, c[1], M.WoodPlanks)
		TRI(m, fr, x0 + L, y, .7, -Hb / 2, -T / 2, T / 2, c[1], M.WoodPlanks)
		-- iki yuzde acik renk kenar seritleri + simge
		for _, sz in ipairs({ -1, 1 }) do
			local za, zb = (sz > 0) and T / 2 or (-T / 2 - .03), (sz > 0) and (T / 2 + .03) or (-T / 2)
			B(m, fr, x0 + .25, x0 + L - .1, y + Hb / 2 - .14, y + Hb / 2 - .08, za, zb, c[2], M.SmoothPlastic)
			B(m, fr, x0 + .25, x0 + L - .1, y - Hb / 2 + .08, y - Hb / 2 + .14, za, zb, c[2], M.SmoothPlastic)
			-- ok govdesi cizgisi + simge (ucuna yakin)
			B(m, fr, x0 + .9, x0 + L - 1.3, y - .05, y + .05, za, zb, c[2], M.SmoothPlastic)
			icon(m, fr * CF(x0 + L - .75, y, 0), d.kind, c[2], za, zb)
			-- demir baglanti plakasi + iki civata
			local zp0, zp1 = (sz > 0) and T / 2 or (-T / 2 - .05), (sz > 0) and (T / 2 + .05) or (-T / 2)
			B(m, fr, x0, x0 + .2, y - Hb / 2 + .05, y + Hb / 2 - .05, zp0, zp1, IRON, M.Metal)
			for _, yy in ipairs({ -.25, .25 }) do
				CY(m, fr, "z", x0 + .1, y + yy, (sz > 0) and zp1 or (zp0 - .03), .03, .1, IRONL, M.Metal)
			end
		end
		y = y - 1.45
	end
	return m
end

-- -------------------------------------------------------------------------------- MADEN KASKI (kubbe: kademeli silindirler, siperlik, kafa lambasi)
function OBJ.MinerHelmet(cf, par)
	local m = model("MinerHelmet", par)
	local col = rgb(214, 170, 52)
	CY(m, cf, "y", 0, 0, 0, .08, 1.5, col, M.SmoothPlastic)                -- siperlik
	CY(m, cf, "y", 0, .08, 0, .3, 1.16, col, M.SmoothPlastic)
	CY(m, cf, "y", 0, .38, 0, .22, 1.0, col, M.SmoothPlastic)
	CY(m, cf, "y", 0, .6, 0, .14, .76, col, M.SmoothPlastic)
	CY(m, cf, "y", 0, .74, 0, .08, .44, col, M.SmoothPlastic)
	-- ortadaki sirt (ust uste kubbe boyunca)
	B(m, cf, -.06, .06, .82, .86, -.2, .2, col:Lerp(Color3.new(0, 0, 0), .15), M.SmoothPlastic)
	-- lamba: on yuzde braket + govde + mercek
	B(m, cf, -.1, .1, .2, .5, -.58 - .06, -.58, IRON, M.Metal)
	CY(m, cf, "z", 0, .35, -.58 - .06 - .32, .32, .3, IRON, M.Metal)
	local lens = CY(m, cf, "z", 0, .35, -.58 - .06 - .32 - .04, .04, .24, rgb(255, 244, 210), M.Neon)
	return m
end

-- -------------------------------------------------------------------------------- KAZMA (kayaya saplanmis; uc kayanin icinde)
function OBJ.Pickaxe(cf, par)
	local m = model("Pickaxe", par)
	-- yerel: sap +Y, bas sapin ucunda, iki uc +-X
	CY(m, cf, "y", 0, 0, 0, .2, .38, rgb(140, 96, 56), M.Wood)
	CY(m, cf, "y", 0, .2, 0, 3.4, .32, rgb(176, 128, 76), M.Wood)
	B(m, cf, -.22, .22, 3.6, 4.0, -.2, .2, IRON, M.Metal)
	-- iki kol: koni yerine kama + kutu
	for _, sx in ipairs({ -1, 1 }) do
		B(m, cf, sx > 0 and .22 or -.8, sx > 0 and .8 or -.22, 3.66, 3.94, -.13, .13, IRON, M.Metal)
		local tipc = cf * CF(sx * (.8 + .45), 3.8, 0) * ANG(0, sx > 0 and -PI / 2 or PI / 2, 0)
		mk(V(.26, .28, .9), tipc, IRONL, M.Metal, { shape = "Wedge" }, m)
	end
	return m
end

-- -------------------------------------------------------------------------------- KRISTAL OLUSUMU (kalin cok yuzlu prizmalar: yari saydam cam govde + ic renkli cekirdek)
function OBJ.CrystalFormation(cf, par, s, pal, seed, n)
	local m = model("CrystalFormation", par)
	local r = lcg(seed)
	n = n or irand(r, 4, 7)
	-- taban kayasi
	B(m, cf, -1.8 * s, 1.8 * s, -.2, .5 * s, -1.5 * s, 1.5 * s, I.rockD, M.Slate)
	local first
	for k = 1, n do
		local a = r(0, 2 * PI)
		local rr = (k == 1) and 0 or r(.5, 1.3) * s
		local hgt = ((k == 1) and r(5, 7) or r(2.2, 4.8)) * s
		local w = ((k == 1) and 1.5 or r(.8, 1.2)) * s
		local tilt = (k == 1) and r(.15, .3) or r(.35, .75)
		local base = cf * CF(math.cos(a) * rr, .3 * s, math.sin(a) * rr) * ANG(0, -a, 0) * ANG(0, 0, -tilt) * ANG(0, r(0, 1.5), 0)
		local col = pal[(k % #pal) + 1]
		-- sekizgen gorunum: kare govde + 45 derece donuk ikinci govde (ic ice, magarada izinli)
		local g1 = mk(V(w, hgt, w), base * CF(0, hgt / 2, 0), col, M.Glass, { tr = .35 }, m)
		mk(V(w * .82, hgt * .98, w * .82), base * CF(0, hgt * .49, 0) * ANG(0, PI / 4, 0), col, M.Glass, { tr = .35 }, m)
		-- ic cekirdek (parlak, ince)
		mk(V(w * .35, hgt * .8, w * .35), base * CF(0, hgt * .42, 0), pal[1]:Lerp(Color3.new(1, 1, 1), .35), M.Neon, { tr = .25 }, m)
		-- piramit uc (4 kama)
		local ph = w * 1.2
		for q = 0, 3 do
			mk(V(w / 2, ph, w / 2), base * CF(0, hgt, 0) * ANG(0, q * PI / 2, 0) * CF(w / 4, ph / 2, w / 4) * ANG(0, PI, 0), col, M.Glass, { tr = .3, shape = "Wedge" }, m)
		end
		first = first or g1
	end
	addLight(first, nil, 22, 1.1, pal[2])
	-- yerde kirik parcalar
	for k = 1, 5 do
		local a = r(0, 2 * PI)
		local rr = r(2.2, 3.4) * s
		local w = r(.25, .45) * s
		mk(V(w, w * 2.2, w), cf * CF(math.cos(a) * rr, -w * .4, math.sin(a) * rr) * ANG(r(-.6, .6), r(0, 3), r(-.6, .6)), pal[1], M.Glass, { tr = .3 }, m)
	end
	return m
end

-- -------------------------------------------------------------------------------- RAY HATTI (bir dogru parca boyunca): traversler + iki ray (taban + govde + mantar) + civiler
function OBJ.RailRun(par, A, Bp, y, gauge)
	local m = model("MineRail", par)
	gauge = gauge or 2.6
	local dir = (Bp - A)
	local L = dir.Magnitude
	local f = CFrame.lookAt(V(A.X, y, A.Y), V(Bp.X, y, Bp.Y))          -- yerel -Z = hat yonu
	local sw, sh, sd = gauge + 1.6, .22, .6
	local n = math.floor(L / 1.5)
	for i = 0, n do
		local z = -(i / n) * L
		B(m, f, -sw / 2, sw / 2, 0, sh, z - sd / 2, z + sd / 2, (i % 2 == 0) and rgb(92, 66, 44) or rgb(80, 58, 40), M.WoodPlanks)
	end
	for _, sx in ipairs({ -1, 1 }) do
		local x = sx * gauge / 2
		B(m, f, x - .17, x + .17, sh, sh + .06, -L - sd / 2, sd / 2, IRON, M.Metal)
		B(m, f, x - .05, x + .05, sh + .06, sh + .26, -L - sd / 2, sd / 2, IRON, M.Metal)
		B(m, f, x - .1, x + .1, sh + .26, sh + .36, -L - sd / 2, sd / 2, IRONL, M.Metal)
		for i = 0, n do
			local z = -(i / n) * L
			for _, ox in ipairs({ -.26, .26 }) do
				B(m, f, x + ox - .05, x + ox + .05, sh, sh + .1, z - .05, z + .05, IRONL, M.Metal)
			end
		end
	end
	return m
end

-- -------------------------------------------------------------------------------- DEVRILMIS MADEN ARABASI (yan yatmis: govde + demir kusaklar + dingiller + tekerlekler)
function OBJ.OverturnedCart(cf, par)
	local m = model("MineCartOverturned", par)
	-- arabanin kendi cercevesi (dik iken): x boy, y yukari, z en. Devrik: +Z yere (yan yatmis), 90 derece x ekseni etrafinda
	local W, Hh, Dd = 4.0, 2.4, 2.8
	local c = cf * CF(0, Dd / 2, 0) * ANG(PI / 2, 0, 0)
	local hw, hd = W / 2, Dd / 2
	local body, band = rgb(104, 82, 62), rgb(58, 56, 56)
	local t = .2
	-- tabani + duvarlar (ust acik)
	B(m, c, -hw, hw, 0, t, -hd, hd, body, M.Metal)
	for _, sx in ipairs({ -1, 1 }) do B(m, c, sx > 0 and hw - t or -hw, sx > 0 and hw or -hw + t, t, Hh, -hd, hd, body, M.Metal) end
	for _, sz in ipairs({ -1, 1 }) do B(m, c, -hw + t, hw - t, t, Hh, sz > 0 and hd - t or -hd, sz > 0 and hd or -hd + t, body, M.Metal) end
	-- dis demir kusaklar (yan yuzlerde)
	for _, x in ipairs({ -hw + .5, 0, hw - .5 }) do
		for _, sz in ipairs({ -1, 1 }) do
			B(m, c, x - .12, x + .12, t, Hh, sz > 0 and hd or -hd - .06, sz > 0 and hd + .06 or -hd, band, M.Metal)
		end
	end
	-- ust kenar dudak
	for _, sz in ipairs({ -1, 1 }) do B(m, c, -hw, hw, Hh, Hh + .12, sz > 0 and hd - t - .06 or -hd, sz > 0 and hd or -hd + t + .06, band, M.Metal) end
	-- alt sasi + dingiller + tekerlekler (tabanin altinda)
	for _, x in ipairs({ -hw + .8, hw - .8 }) do
		B(m, c, x - .2, x + .2, -.3, 0, -hd + .2, hd - .2, band, M.Metal)
		CY(m, c, "z", x, -.45, -hd - .3, Dd + .6, .18, IRONL, M.Metal)
		for _, sz in ipairs({ -1, 1 }) do
			local z0 = sz > 0 and (hd + .3 - .02) or (-hd - .3 - .28 + .02)
			CY(m, c, "z", x, -.45, sz > 0 and (hd + .3) or (-hd - .3 - .3), .3, 1.1, rgb(40, 40, 44), M.Metal)
			CY(m, c, "z", x, -.45, sz > 0 and (hd + .6) or (-hd - .3 - .38), .08, .5, IRONL, M.Metal)
		end
	end
	return m
end

-- -------------------------------------------------------------------------------- 2B DIK UCGEN KAMA (fr'nin XY duzleminde, derinlik z)
-- R: dik kose, P ve Q: iki dik kenarin uclari (Vector2). Kama: yerel +Y -> Q-R, yerel -Z -> P-R.
function OBJ.Wedge2D(par, fr, R, P, Q, z0, z1, col, mat, o)
	local q, pp = Q - R, P - R
	local Y3 = V(q.X, q.Y, 0).Unit
	local Z3 = V(-pp.X, -pp.Y, 0).Unit
	local X3 = Y3:Cross(Z3)
	local c = R + q / 2 + pp / 2
	local t = { shape = "Wedge" }
	if o then for k2, v in pairs(o) do t[k2] = v end end
	return mk(V(z1 - z0, q.Magnitude, pp.Magnitude), fr * CFrame.fromMatrix(V(c.X, c.Y, (z0 + z1) / 2), X3, Y3, Z3), col, mat, t, par)
end
-- -------------------------------------------------------------------------------- DIZ PAYANDASI (45 derece; uclari dikme yuzune ve kiris altina tam oturacak sekilde kesik)
-- fr: XY duzlemi; dikme yuzu x = Px, kiris alti y = Cy; sx: oda yonu (+1: x > Px). L: eksen boyu, bw: kalinlik, dep: derinlik (z +-dep/2)
function OBJ.KneeBrace(par, fr, Px, Cy, sx, L, bw, dep, col, o)
	o = o or {}
	local r2 = math.sqrt(2)
	local s1 = L / r2 - bw / r2
	local P1 = Vector2.new(Px, Cy - s1)
	local P2 = Vector2.new(Px, Cy - s1 - bw * r2)
	local C1 = Vector2.new(Px + sx * s1, Cy)
	local C2 = Vector2.new(Px + sx * (s1 + bw * r2), Cy)
	local n = Vector2.new(sx, -1) / r2                      -- eksene dik (kosiden uzaga)
	local ax = Vector2.new(sx, 1) / r2                       -- eksen (dikmeden kirise)
	local P1b, C1b = P1 + n * bw, C1 + n * bw
	local c = (P1 + C1b) / 2
	local len = (C1 - P1).Magnitude
	mk(V(len, bw, dep), fr * CFrame.fromMatrix(V(c.X, c.Y, 0), V(ax.X, ax.Y, 0), V(-ax.Y, ax.X, 0), V(0, 0, 1)), col, M.Wood, nil, par)
	OBJ.Wedge2D(par, fr, P1b, P1, P2, -dep / 2, dep / 2, col, M.Wood)
	OBJ.Wedge2D(par, fr, C1b, C1, C2, -dep / 2, dep / 2, col, M.Wood)
	-- civatalar: iki uca yakin, her iki yuzde baslik + pul
	if o.bolts ~= false then
		local bc = o.boltCol or rgb(52, 52, 56)
		for _, e in ipairs({ { (P1 + P1b) / 2 + ax * (bw * .55) }, { (C1 + C1b) / 2 - ax * (bw * .55) } }) do
			local q = e[1]
			for _, sz in ipairs({ -1, 1 }) do
				CY(par, fr, "z", q.X, q.Y, sz > 0 and dep / 2 or -dep / 2 - .04, .04, bw * .5, rgb(70, 70, 74), M.Metal)
				CY(par, fr, "z", q.X, q.Y, sz > 0 and dep / 2 + .04 or -dep / 2 - .1, .06, bw * .3, bc, M.Metal)
			end
		end
	end
end

-- -------------------------------------------------------------------------------- MADEN TAHKIMAT CERCEVESI (olculu: dikmeler yan duvarlara, kaplama tahtalari tavana dayanir)
-- cf: zemin ortasi (yerel x enine, z tunel boyunca). o.wl / o.wr: sol/sag duvar mesafesi; o.roof(x0, x1, z0, z1): o alanda en alcak tavan yuksekligi (cf'ye gore)
function OBJ.MineEntrance(cf, par, w, h, o)
	o = o or {}
	local m = model("MineEntranceFrame", par)
	local TW, TWD, TWL = rgb(104, 76, 48), rgb(84, 60, 38), rgb(126, 94, 60)
	local pd, pdz = 1.1, 1.1
	local wl, wr = o.wl or w / 2 + .3, o.wr or w / 2 + .3
	local xL, xR = -wl + .14, wr - .14                      -- dikme dis yuzleri (duvara .14 kala)
	local roof = o.roof or function() return h + 1.6 end
	local LZ, lt = 1.7, .28                                  -- kaplama tahtasi yari boyu, kalinlik
	local capH = 1.15
	local rmin = roof(xL, xR, -LZ - .3, LZ + .3)
	local boardTop = rmin - .03
	local capTop = boardTop - lt
	local capBot = capTop - capH
	-- taban pabuclari (dikme altinda kalas) + dikmeler (koseleri pahli)
	for _, sx in ipairs({ -1, 1 }) do
		local xo = sx < 0 and xL or xR
		local xi = xo - sx * pd
		local a, b = math.min(xo, xi), math.max(xo, xi)
		B(m, cf, a - .1, b + .1, 0, .3, -pdz / 2 - .35, pdz / 2 + .35, TWD, M.WoodPlanks)
		CHB(m, cf, a, b, .3, capBot, -pdz / 2, pdz / 2, .12, TW, M.Wood)
		-- dikme ust kama takozu (dikme-kiris arasi, on/arka yuzde ince sac kelepce)
		B(m, cf, a - .06, b + .06, capBot - .5, capBot, -pdz / 2 - .06, -pdz / 2, rgb(48, 48, 52), M.Metal)
		B(m, cf, a - .06, b + .06, capBot - .5, capBot, pdz / 2, pdz / 2 + .06, rgb(48, 48, 52), M.Metal)
		for _, zz in ipairs({ -pdz / 2 - .1, pdz / 2 + .06 }) do
			for _, yy in ipairs({ capBot - .36, capBot - .14 }) do CY(m, cf, "z", (a + b) / 2, yy, zz, .04, .12, rgb(150, 150, 150), M.Metal) end
		end
	end
	-- baslik kirisi (duvardan duvara, uclari duvara .14 kala)
	CHB(m, cf, xL, xR, capBot, capTop, -pdz / 2 - .05, pdz / 2 + .05, .1, TWD, M.Wood)
	-- diz payandalari (dikme ic yuzunden kiris altina)
	for _, sx in ipairs({ -1, 1 }) do
		local px = (sx < 0) and (xL + pd) or (xR - pd)
		local fz = cf * CF(0, 0, 0)
		OBJ.KneeBrace(m, fz, px, capBot, -sx, 3.0, .6, .62, TWL)
	end
	-- kaplama tahtalari (tunel boyunca, kirisin ustunde) + tavana kadar takoz/blok dolgu
	local r = lcg(o.seed or 55)
	local x = xL + .05
	while x < xR - .5 do
		local bw2 = math.min(r(.62, .86), xR - .05 - x)
		if bw2 < .3 then break end
		local zA, zB = -LZ + r(-.25, .1), LZ + r(-.1, .25)
		B(m, cf, x, x + bw2, capTop, boardTop, zA, zB, TWL:Lerp(TWD, r(0, .6)), M.WoodPlanks)
		-- blok dolgu: tahtanin uzerinde, kiris hizasinda (tavan bosluguna gore)
		local gap = roof(x, x + bw2, -.55, .55) - boardTop
		if gap > .06 then
			local g1 = gap - .03
			B(m, cf, x + .06, x + bw2 - .06, boardTop, boardTop + g1, -.5, .5, TWD:Lerp(TW, r()), M.Wood)
		end
		x = x + bw2 + r(.06, .14)
	end
	return m, { capBot = capBot, xL = xL, xR = xR }
end

end

do -- kapsam
-- =====================================================================================================
-- V3 (C): YEMEK CADIRI (gorunur ahsap iskelet, cizgili kanvas cati, FOOD tabelasi, servis tezgahi),
-- TUVALET KULUBESI (tek tek tahtalar, cerceveli, mentese + kol, istemle acilan kapi)
-- =====================================================================================================
local IRON = rgb(46, 46, 50)
local LOGC, LOGD = rgb(150, 106, 66), rgb(118, 82, 50)
local CANVAS_R, CANVAS_W = rgb(176, 50, 44), rgb(236, 226, 204)

-- egimli cati yuzeyinde sirta dik seritler (z boyunca sirayla, her serit sacaktan sirta)
local function slopeStripes(par, cf, E, Hr, yb, z0, z1, sw, cols, mat, th, topGap)
	local Ls0 = math.sqrt(E * E + Hr * Hr)
	local Ls = Ls0 - (topGap or 0)
	local n = math.max(1, math.floor((z1 - z0) / sw + .5))
	local w = (z1 - z0) / n
	for _, sgn in ipairs({ -1, 1 }) do
		local s2 = Vector2.new(-sgn * E, Hr) / Ls0
		local n2 = Vector2.new(sgn * Hr, E) / Ls0
		local pc = Vector2.new(sgn * E, yb) + s2 * (Ls / 2) + n2 * (th / 2)
		local Y3 = V(n2.X, n2.Y, 0)
		local Z3 = V(s2.X, s2.Y, 0) * -1
		local X3 = Y3:Cross(Z3)
		for i = 0, n - 1 do
			local zc = z0 + (i + .5) * w
			B(par, cf * CFrame.fromMatrix(V(pc.X, pc.Y, zc), X3, Y3, Z3), -w / 2, w / 2, -th / 2, th / 2, -Ls / 2, Ls / 2, cols[(i % #cols) + 1], mat)
		end
	end
end

OBJ.SlopeStripes = slopeStripes
-- iki yuzey arasi 45 derece payanda (2B, duzlemde): J birlesim kosesi, dj J'ye dogru birim yon (x,y), bw kalinlik
local function brace2D(par, fr, Jx, Jy, djx, djy, L, bw, dep, col)
	-- uclari direk yuzune ve kiris altina tam oturan kesik payanda + iki yuzde civata
	OBJ.KneeBrace(par, fr, Jx, Jy, (djx > 0) and -1 or 1, L, bw, dep, col)
end

-- -------------------------------------------------------------------------------- YEMEK CADIRI
function OBJ.Pavilion(cf, par, o)
	o = o or {}
	local m = model("FoodPavilion", par)
	local L, Wd, PH = o.l or 52, o.w or 18, 11.5
	local hl, hw = L / 2, Wd / 2
	local np = 7
	local xs = {}
	for i = 0, np - 1 do xs[#xs + 1] = -hl + .6 + i * (L - 1.2) / (np - 1) end
	local pd = 1.1
	-- yuvarlak kutuk direkler + tas ayak + demir bilezik
	for _, x in ipairs(xs) do
		for _, sz in ipairs({ -1, 1 }) do
			local z = sz * (hw - .6)
			B(m, cf, x - .95, x + .95, 0, .7, z - .95, z + .95, I.stoneD, M.Cobble)
			CY(m, cf, "y", x, .7, z, .25, pd + .1, IRON, M.Metal)
			CY(m, cf, "y", x, .95, z, PH - .95, pd, LOGC, M.Wood)
		end
	end
	-- sacak kirisleri (boyuna) + bag kirisleri (enine)
	for _, sz in ipairs({ -1, 1 }) do
		local z = sz * (hw - .6)
		B(m, cf, -hl - .8, hl + .8, PH, PH + 1.1, z - .6, z + .6, LOGD, M.Wood)
	end
	for _, x in ipairs(xs) do B(m, cf, x - .5, x + .5, PH, PH + 1.1, -hw + 1.2, hw - 1.2, LOGD, M.Wood) end
	-- dirsek payandalari: direk ic yuzu -> sacak kirisi alti (boyuna), direk -> bag kirisi alti (enine)
	for i, x in ipairs(xs) do
		for _, sz in ipairs({ -1, 1 }) do
			local z = sz * (hw - .6)
			local fz = cf * CF(0, 0, z)
			if i > 1 then brace2D(m, fz, x - pd / 2, PH, .7071, .7071, 2.6, .5, .5, LOGD) end
			if i < np then brace2D(m, fz, x + pd / 2, PH, -.7071, .7071, 2.6, .5, .5, LOGD) end
			local fx = cf * CF(x, 0, 0) * ANG(0, -PI / 2, 0)   -- yerel x = dunya z
			brace2D(m, fx, sz * (hw - .6 - pd / 2), PH, sz * .7071, .7071, 2.4, .5, .45, LOGD)
		end
	end
	-- cati iskeleti: sirt kirisi + uclarda dikme + gorunur mertekler
	local cfr = cf * ANG(0, PI / 2, 0)                -- yerel x = enine, z = boyuna (sirt)
	local E, Hr = hw + 1.6, (hw + 1.6) * .55
	local yb = PH + 1.1
	local rx = .45
	local yr = yb + Hr * (1 - rx / E)
	B(m, cfr, -rx, rx, yr - 1.0, yr, -hl - 1.4, hl + 1.4, LOGD, M.Wood)
	for _, x in ipairs({ xs[1], xs[np] }) do
		B(m, cf, x - .4, x + .4, yb, yr - 1.0, -.4, .4, LOGC, M.Wood)
	end
	local Ls0 = math.sqrt(E * E + Hr * Hr)
	local rh, rwid = .55, .45
	local rafterZ = {}
	for i = 0, 12 do rafterZ[#rafterZ + 1] = -hl - .9 + i * (L + 1.8) / 12 end
	for _, zr in ipairs(rafterZ) do
		for _, sgn in ipairs({ -1, 1 }) do
			local Pe = Vector2.new(sgn * (E - 1.0), yb + Hr * (1.0 / E))
			local nnx = Hr / Ls0
			local xt = rx + nnx * rh + .01
			local Pt = Vector2.new(sgn * xt, yb + Hr * (1 - xt / E))
			local u = (Pt - Pe).Unit
			local nn = Vector2.new(sgn * Hr, E) / Ls0
			local c = (Pe + Pt) / 2 - nn * (rh / 2)
			local len = (Pt - Pe).Magnitude
			local Y3 = V(nn.X, nn.Y, 0)
			local Z3 = V(u.X, u.Y, 0) * -1
			local X3 = Y3:Cross(Z3)
			B(m, cfr * CFrame.fromMatrix(V(c.X, c.Y, zr), X3, Y3, Z3), -rwid / 2, rwid / 2, -rh / 2, rh / 2, -len / 2, len / 2, LOGC, M.Wood)
		end
	end
	-- kanvas: sirta dik kirmizi/krem seritler + sirt kapagi + uc ucgenleri (kanvas)
	local z0, z1 = -hl - 1.4, hl + 1.4
	slopeStripes(m, cfr, E, Hr, yb, z0, z1, 2.2, { CANVAS_R, CANVAS_W }, M.Fabric, .12, .8)
	do
		local xs2 = .72
		local yc = yr
		B(m, cfr, -.7, .7, yc, yc + .35, z0, z1, CANVAS_R, M.Fabric)
	end
	-- sacak boyunca asili ucgen flamalar (kanvas kenarindan)
	for _, sgn in ipairs({ -1, 1 }) do
		local zc = sgn * (E - .05)
		local x = z0 + .4
		local k = 0
		while x < z1 - .6 do
			k = k + 1
			TRI(m, cf, x, yb, .5, -.9, zc - .03, zc + .03, (k % 2 == 0) and CANVAS_W or CANVAS_R, M.Fabric)
			x = x + 1.15
		end
	end
	-- asili fenerler (bag kirislerinin altindan)
	for i, x in ipairs(xs) do
		if i > 1 and i < np then
			B(m, cf, x - .05, x + .05, PH - 1.6, PH, -.05, .05, IRON, M.Metal)
			OBJ.LanternBox(m, cf * CF(x, PH - 1.6 - 2.2 * .8, 0), .8, i % 2 == 0)
		end
	end
	-- uzun ahsap masa (bacakli sehpalar + ust tahtalar) ve iki yan bank
	local TL, TD, TY = L - 20, 4.6, 3.3
	local tx0 = -hl + 4
	local legX = {}
	for i = 0, 5 do legX[#legX + 1] = tx0 + 1.2 + i * (TL - 2.4) / 5 end
	local tcx = tx0 + TL / 2
	for _, x in ipairs(legX) do
		B(m, cf, x - .35, x + .35, 0, .3, -TD / 2 + .2, TD / 2 - .2, I.plankD, M.Wood)
		B(m, cf, x - .3, x + .3, .3, TY - .6, -.4, .4, I.plankD, M.Wood)
		B(m, cf, x - .3, x + .3, TY - .6, TY - .3, -TD / 2 + .3, TD / 2 - .3, I.plankD, M.Wood)
	end
	for i = 1, #legX - 1 do B(m, cf, legX[i] + .3, legX[i + 1] - .3, 1.2, 1.7, -.25, .25, I.plankD, M.Wood) end
	for j = 0, 3 do
		local zz = -TD / 2 + j * TD / 4
		B(m, cf, tx0, tx0 + TL, TY - .3, TY, zz + .01, zz + TD / 4 - .01, (j % 2 == 0) and I.plank or I.logL, M.WoodPlanks)
	end
	for _, sz in ipairs({ -1, 1 }) do
		local zc = sz * (TD / 2 + 1.5)
		for _, x in ipairs(legX) do B(m, cf, x - .3, x + .3, 0, 1.8, zc - .5, zc + .5, I.plankD, M.Wood) end
		B(m, cf, tx0, tx0 + TL, 1.8, 2.1, zc - .7, zc + .7, I.plank, M.WoodPlanks)
	end
	-- sofra: tabak takimlari + orta hatta servis parcalari (detayli; renkli blok yok)
	OBJ.FoodTable(m, cf * CF(0, TY, 0), tx0, tx0 + TL, TD)
	-- servis tezgahi (dogu ucu): on paneli dikey tahtali; ustunde tepsiler, pankek, tabak/kupa yigini, pecete
	local cx0, cx1 = hl - 9.5, hl - 6.5
	local cz0, cz1 = -hw + 2.4, hw - 2.4
	B(m, cf, cx0, cx1, 0, 3.3, cz0, cz1, I.plankD, M.Wood)
	B(m, cf, cx0 - .3, cx1 + .3, 3.3, 3.6, cz0 - .3, cz1 + .3, I.plank, M.WoodPlanks)
	local nb = math.floor((cz1 - cz0) / .7)
	for i = 0, nb - 1 do
		local zz = cz0 + i * (cz1 - cz0) / nb
		B(m, cf, cx0 - .08, cx0, .2, 3.1, zz + .02, zz + (cz1 - cz0) / nb - .02, (i % 2 == 0) and I.plank or rgb(140, 100, 64), M.WoodPlanks)
	end
	OBJ.ServeCounter(m, cf * CF((cx0 + cx1) / 2, 3.6, 0), cz0, cz1, cx1 - cx0)
	-- su bidonu sehpasi (4 ayak + kusak + ust tabla) + mavi bidon + kapak + musluk + altinda kupa
	do
		local sx0, sz0 = cx0 - 1.6, cz0 + 1.2
		for _, ox in ipairs({ -.6, .6 }) do for _, oz in ipairs({ -.6, .6 }) do B(m, cf, sx0 + ox - .1, sx0 + ox + .1, 0, 2.2, sz0 + oz - .1, sz0 + oz + .1, I.plankD, M.Wood) end end
		B(m, cf, sx0 - .7, sx0 + .7, 2.2, 2.4, sz0 - .7, sz0 + .7, I.plank, M.WoodPlanks)
		for _, oz in ipairs({ -.6, .6 }) do B(m, cf, sx0 - .5, sx0 + .5, .6, .8, sz0 + oz - .06, sz0 + oz + .06, I.plankD, M.Wood) end
		CY(m, cf, "y", sx0, 2.4, sz0, 1.25, 1.0, rgb(70, 130, 190), M.Glass, { tr = .25 })
		CY(m, cf, "y", sx0, 3.65, sz0, .12, .5, rgb(70, 130, 190), M.Glass, { tr = .25 })
		CY(m, cf, "y", sx0, 3.77, sz0, .1, .36, rgb(230, 230, 236), M.SmoothPlastic)
		CY(m, cf, "x", sx0 + .5, 2.62, sz0, .22, .1, rgb(220, 60, 40), M.SmoothPlastic)
		B(m, cf, sx0 + .64, sx0 + .7, 2.67, 2.75, sz0 - .03, sz0 + .03, rgb(220, 60, 40), M.SmoothPlastic)
	end
	-- urun kasalari (tezgah arkasi, ustu acik): elma / portakal / lahana
	for k, zc in ipairs({ -5, -2, 1.4 }) do
		OBJ.Crate(cf * CF(cx1 + 1.4, 0, zc) * ANG(0, PI / 2, 0), m, { w = 2.3, d = 1.9, h = 1.5, open = true, seed = 40 + k, fill = ({ OBJ.FILL.apple, OBJ.FILL.orange, OBJ.FILL.cabbage })[k], name = "ProduceCrate" })
	end
	-- FOOD tabelasi: bati bag kirisinden iki zincirle asili, kampa bakar
	do
		local x = xs[1]
		local bx0, bx1 = x - .25, x + .1
		local sy0, sy1 = PH - 3.4, PH - 1.0
		local sz = 4.6
		local bd = B(m, cf, bx0, bx1, sy0, sy1, -sz, sz, CANVAS_R, M.WoodPlanks, { name = "FoodSign" })
		-- cerceve citalari
		for _, yy in ipairs({ { sy1 - .18, sy1 }, { sy0, sy0 + .18 } }) do B(m, cf, bx0 - .06, bx0, yy[1], yy[2], -sz, sz, rgb(240, 214, 150), M.Wood) end
		for _, zz in ipairs({ { -sz, -sz + .18 }, { sz - .18, sz } }) do B(m, cf, bx0 - .06, bx0, sy0 + .18, sy1 - .18, zz[1], zz[2], rgb(240, 214, 150), M.Wood) end
		-- zincirler (kirisin altina)
		for _, zz in ipairs({ -sz + .8, sz - .8 }) do B(m, cf, bx0 + .1, bx1 - .1, sy1, PH, zz - .05, zz + .05, IRON, M.Metal) end
		for _, face in ipairs({ Enum.NormalId.Left, Enum.NormalId.Right }) do
			local sg = Instance.new("SurfaceGui")
			sg.Face = face
			sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
			sg.PixelsPerStud = 40
			sg.LightInfluence = 1
			sg.Parent = bd
			local tl = Instance.new("TextLabel")
			tl.Size = UDim2.fromScale(.8, .72)
			tl.Position = UDim2.fromScale(.1, .14)
			tl.BackgroundTransparency = 1
			tl.Text = "FOOD"
			tl.Font = Enum.Font.FredokaOne
			tl.TextScaled = true
			tl.TextColor3 = Color3.fromRGB(252, 236, 196)
			tl.TextStrokeTransparency = .2
			tl.TextStrokeColor3 = Color3.fromRGB(70, 26, 18)
			tl.Parent = sg
		end
		-- iki yanda catal ve kasik simgeleri (tabela yuzunde)
		for _, sgn in ipairs({ -1, 1 }) do
			local zc = sgn * (sz - .9)
			B(m, cf, bx0 - .05, bx0, sy0 + .4, sy0 + 1.4, zc - .07, zc + .07, rgb(240, 214, 150), M.SmoothPlastic)
			if sgn < 0 then
				for _, dz in ipairs({ -.22, 0, .22 }) do B(m, cf, bx0 - .05, bx0, sy0 + 1.4, sy0 + 2.0, zc + dz - .05, zc + dz + .05, rgb(240, 214, 150), M.SmoothPlastic) end
			else
				B(m, cf, bx0 - .05, bx0, sy0 + 1.4, sy0 + 2.05, zc - .22, zc + .22, rgb(240, 214, 150), M.SmoothPlastic)
			end
		end
	end
	-- sacak boyunca dize ampuller (sacak kirisinin altinda kancalarda)
	for _, sgn in ipairs({ -1, 1 }) do
		local z = sgn * (hw - .6)
		local x = -hl
		local k = 0
		while x <= hl do
			local near = false
			for _, px in ipairs(xs) do if math.abs(px - x) < 3.2 then near = true end end
			if not near then
				k = k + 1
				B(m, cf, x - .04, x + .04, PH - .5, PH, z - .04, z + .04, IRON, M.Metal)
				local bulb = CY(m, cf, "y", x, PH - .85, z, .35, .26, rgb(255, 222, 160), M.Neon)
				if k % 4 == 0 then addLight(bulb, nil, 10, .4, rgb(255, 210, 150)) end
			end
			x = x + 1.3
		end
	end
	return m
end

-- -------------------------------------------------------------------------------- TUVALET KULUBESI (buyuk; tek tek dikey tahtalar, kose dikmeleri, kusaklar, cerceveli istem kapisi)
function OBJ.Outhouse(cf, par, o)
	local m = model("Outhouse", par)
	local W, D, H = 6.6, 6.6, 10.2
	local hw, hd = W / 2, D / 2
	local FT = .6
	local t = .28
	local pc = .5
	-- tas temel + ahsap taban
	B(m, cf, -hw - .25, hw + .25, 0, FT, -hd - .25, hd + .25, I.stoneD, M.Cobble)
	-- kose dikmeleri
	for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
		B(m, cf, sx > 0 and hw - pc or -hw, sx > 0 and hw or -hw + pc, FT, H, sz > 0 and hd - pc or -hd, sz > 0 and hd or -hd + pc, LOGD, M.Wood)
	end end
	local planks = { rgb(150, 108, 68), rgb(136, 96, 60), rgb(160, 118, 76), rgb(128, 90, 56) }
	local r = lcg(808)
	-- yan + arka duvarlar: dikey tahtalar (dikmelerin arasinda)
	local function wallX(z0, z1, xa, xb)
		local n = math.floor((z1 - z0) / .62)
		local w = (z1 - z0) / n
		for i = 0, n - 1 do
			local hh = H - .25 - r(0, .15)
			B(m, cf, xa, xb, FT, hh, z0 + i * w + .02, z0 + (i + 1) * w - .02, planks[irand(r, 1, 4)], M.WoodPlanks)
		end
	end
	wallX(-hd + pc, hd - pc, -hw, -hw + t)
	wallX(-hd + pc, hd - pc, hw - t, hw)
	do
		local n = math.floor((W - 2 * pc) / .62)
		local w = (W - 2 * pc) / n
		for i = 0, n - 1 do
			B(m, cf, -hw + pc + i * w + .02, -hw + pc + (i + 1) * w - .02, FT, H - .25 - r(0, .15), hd - t, hd, planks[irand(r, 1, 4)], M.WoodPlanks)
		end
	end
	-- ic kusaklar (yatay, tahtalarin ic yuzunde)
	for _, yy in ipairs({ FT + 1.6, FT + 6.4 }) do
		B(m, cf, -hw + t, -hw + t + .2, yy, yy + .5, -hd + pc, hd - pc, LOGD, M.Wood)
		B(m, cf, hw - t - .2, hw - t, yy, yy + .5, -hd + pc, hd - pc, LOGD, M.Wood)
		B(m, cf, -hw + pc, hw - pc, yy, yy + .5, hd - t - .2, hd - t, LOGD, M.Wood)
	end
	-- on duvar: kapi boslugu (3.6 x 8), iki yanda tahtalar, ustte tahtalar + kapi cercevesi
	local DW, DH = 3.4, 7.6
	local fw = .35
	local dx0, dx1 = -DW / 2 - fw, DW / 2 + fw
	for _, rng in ipairs({ { -hw + pc, dx0 }, { dx1, hw - pc } }) do
		local n = math.max(1, math.floor((rng[2] - rng[1]) / .6))
		local w = (rng[2] - rng[1]) / n
		for i = 0, n - 1 do B(m, cf, rng[1] + i * w + .02, rng[1] + (i + 1) * w - .02, FT, H - .3, -hd, -hd + t, planks[irand(r, 1, 4)], M.WoodPlanks) end
	end
	B(m, cf, dx0, dx1, FT + DH + fw, H - .3, -hd, -hd + t, planks[2], M.WoodPlanks)
	-- kapi cercevesi: iki kasa + ust kasa (dis yuze tasar)
	for _, sx in ipairs({ -1, 1 }) do
		-- dis kasa (duvar duzleminin onunde) + ic dolgu (mentese tarafinda kapi suruklemesine pay birakir)
		B(m, cf, sx > 0 and DW / 2 or dx0, sx > 0 and dx1 or -DW / 2, FT, FT + DH, -hd - .12, -hd, LOGC, M.Wood)
		if sx > 0 then B(m, cf, DW / 2, dx1, FT, FT + DH, -hd, -hd + t, LOGD, M.Wood) end
	end
	B(m, cf, dx0, dx1, FT + DH, FT + DH + fw, -hd - .12, -hd + t, LOGC, M.Wood)
	B(m, cf, -DW / 2, DW / 2, FT, FT + .12, -hd, -hd + t, I.stoneD, M.Slate)
	-- kapi (tek tek tahtalar, ic kusaklar, menteseler, kol; istemle acilir)
	leafDoor(m, cf * CF(0, FT + .12, -hd + t / 2 - .05), DW - .1, DH - .2, .24, 1, rgb(146, 104, 64), true)
	-- havalandirma: ust tahtalarda dar yatay yariklar yerine ic tarafta izgara cubuklari (gorunur aralik)
	-- tek yon egimli cati: kama govde + kiremit tahtalar + on/arka sacak tahtasi
	local cfr = cf * ANG(0, PI / 2, 0)
	TRI(m, cfr, hd + .6, H, -(D + 1.2), 1.4, -hw - .6, hw + .6, I.roofD, M.WoodPlanks)
	local Ls = math.sqrt((D + 1.2) ^ 2 + 1.4 ^ 2)
	local s2 = Vector2.new(D + 1.2, 1.4) / Ls
	local n2 = Vector2.new(-1.4, D + 1.2) / Ls
	local nrow = math.floor(Ls / .9)
	for j = 0, nrow - 1 do
		local tk = (j % 2 == 0) and .12 or .16
		local pcx = Vector2.new(-hd - .6, H) + s2 * ((j + .5) * Ls / nrow) + n2 * (tk / 2)
		local Y3 = V(n2.X, n2.Y, 0)
		local X3 = V(0, 0, 1)
		local Z3 = X3:Cross(Y3)
		B(m, cfr * CFrame.fromMatrix(V(pcx.X, pcx.Y, 0), X3, Y3, Z3), -hw - .6, hw + .6, -tk / 2, tk / 2, -Ls / nrow / 2, Ls / nrow / 2, (j % 2 == 0) and rgb(96, 70, 48) or rgb(110, 80, 54), M.WoodPlanks)
	end
	-- ic: oturak kutusu (delikli kapak: dort parca), kagit tutucu
	B(m, cf, -hw + pc, hw - pc, FT, FT + 2.4, hd - t - 2.4, hd - pc, rgb(130, 92, 58), M.WoodPlanks)
	local sy = FT + 2.4
	B(m, cf, -hw + pc, -.6, sy, sy + .12, hd - t - 2.4, hd - pc, I.plank, M.WoodPlanks)
	B(m, cf, .6, hw - pc, sy, sy + .12, hd - t - 2.4, hd - pc, I.plank, M.WoodPlanks)
	B(m, cf, -.6, .6, sy, sy + .12, hd - t - 2.4, hd - t - 1.9, I.plank, M.WoodPlanks)
	B(m, cf, -.6, .6, sy, sy + .12, hd - t - .7, hd - pc, I.plank, M.WoodPlanks)
	B(m, cf, -.6, .6, sy, sy + .02, hd - t - 1.9, hd - t - .7, rgb(30, 24, 20), M.Slate)
	B(m, cf, hw - t - .06, hw - t, sy + 1.6, sy + 2.0, hd - t - 1.4 - .5, hd - t - .6 - .5, IRON, M.Metal)
	CY(m, cf, "z", hw - t - .06 - .2, sy + 1.8, hd - t - 1.3 - .5, .6, .4, rgb(240, 238, 232), M.Fabric)
	return m, { W = W + 1.2, D = D + 1.2 }
end
end

do -- kapsam
-- =====================================================================================================
-- V3 (D): KULUBE IC MEKANI (detayli ranza, panelli saklanma dolabi, torna ayakli masa + banklar, cubuklu sandalyeler,
-- konsollu raf, demir kusakli sandik, kenarli hali, asili fener, duvar aplikleri, cerceveli tablo)
-- LogCabin ile ayni cerceve; doseme ustu y = 1.2
-- =====================================================================================================
local IRON = rgb(44, 44, 48)
function OBJ.CabinInterior(cf, par, o)
	o = o or {}
	local m = model("CabinInterior", par)
	local Y = 1.2
	local wd, wdD = I.plank, I.plankD
	local r = lcg(o.seed or 3)
	local quilt = ({ { rgb(150, 48, 42), rgb(220, 200, 160), rgb(70, 96, 70) }, { rgb(52, 84, 124), rgb(226, 214, 186), rgb(160, 120, 60) }, { rgb(110, 60, 100), rgb(232, 222, 200), rgb(80, 110, 120) } })[(o.seed or 3) % 3 + 1]
	-- ---------------------------------------------------------------- RANZA (sol arka)
	local bx0, bx1, bz0, bz1 = -9.85, -5.85, -.6, 6.8
	for _, x in ipairs({ bx0, bx1 - .45 }) do
		for _, z in ipairs({ bz0, bz1 - .45 }) do
			B(m, cf, x, x + .45, Y, Y + 7.4, z, z + .45, wdD, M.Wood)
			B(m, cf, x - .03, x + .48, Y + 7.4, Y + 7.6, z - .03, z + .48, wd, M.Wood)
		end
	end
	for li, yy in ipairs({ Y + 1.0, Y + 4.4 }) do
		B(m, cf, bx0 + .45, bx1 - .45, yy, yy + .35, bz0, bz0 + .45, wdD, M.Wood)
		B(m, cf, bx0 + .45, bx1 - .45, yy, yy + .35, bz1 - .45, bz1, wdD, M.Wood)
		B(m, cf, bx0, bx0 + .45, yy, yy + .35, bz0 + .45, bz1 - .45, wdD, M.Wood)
		B(m, cf, bx1 - .45, bx1, yy, yy + .35, bz0 + .45, bz1 - .45, wdD, M.Wood)
		-- citalar (tek tek)
		local ns = 7
		for k = 0, ns - 1 do
			local z = bz0 + .45 + k * (bz1 - bz0 - .9) / ns
			B(m, cf, bx0 + .45, bx1 - .45, yy + .15, yy + .35, z + .05, z + (bz1 - bz0 - .9) / ns - .05, wd, M.WoodPlanks)
		end
		-- dosek + yorgan (kareli) + katlanmis carsaf + yastik
		local mx0, mx1, mz0, mz1 = bx0 + .5, bx1 - .5, bz0 + .5, bz1 - .5
		B(m, cf, mx0, mx1, yy + .35, yy + .85, mz0, mz1, rgb(222, 214, 196), M.Fabric)
		local qz1 = mz1 - 1.9
		local nc_, nr_ = 3, 4
		for a = 0, nc_ - 1 do
			for b2 = 0, nr_ - 1 do
				local x0 = mx0 + a * (mx1 - mx0) / nc_
				local z0 = mz0 + b2 * (qz1 - mz0) / nr_
				B(m, cf, x0, x0 + (mx1 - mx0) / nc_, yy + .85, yy + .92, z0, z0 + (qz1 - mz0) / nr_, quilt[((a + b2 + li) % 3) + 1], M.Fabric)
			end
		end
		B(m, cf, mx0, mx1, yy + .85, yy + .97, qz1, qz1 + .35, rgb(244, 240, 230), M.Fabric)
		B(m, cf, mx0 + .3, mx1 - .3, yy + .85, yy + 1.3, mz1 - 1.35, mz1 - .25, rgb(246, 244, 238), M.Fabric)
		B(m, cf, mx0 + .3, mx1 - .3, yy + 1.3, yy + 1.36, mz1 - 1.2, mz1 - .4, rgb(232, 226, 214), M.Fabric)
		-- bas tahtasi (dikey citali) + ayak tahtasi
		local hb = (li == 1) and 2.2 or 1.5
		B(m, cf, bx0 + .45, bx1 - .45, yy + .35 + hb - .25, yy + .35 + hb, bz1 - .4, bz1 - .1, wdD, M.Wood)
		for k = 0, 4 do
			local x = bx0 + .7 + k * (bx1 - bx0 - 1.4) / 4
			B(m, cf, x - .1, x + .1, yy + .35, yy + .35 + hb - .25, bz1 - .32, bz1 - .18, wd, M.Wood)
		end
		B(m, cf, bx0 + .45, bx1 - .45, yy + .35, yy + 1.1, bz0 + .1, bz0 + .35, wd, M.WoodPlanks)
	end
	-- ust ranza korkulugu (acik kenar) + merdiven (dis yuzde)
	B(m, cf, bx1 - .4, bx1 - .2, Y + 5.6, Y + 5.85, bz0 + 2.2, bz1 - .45, wdD, M.Wood)
	for _, z in ipairs({ bz0 + 2.2, bz1 - .65 }) do B(m, cf, bx1 - .4, bx1 - .2, Y + 4.75, Y + 5.6, z, z + .2, wdD, M.Wood) end
	for _, z in ipairs({ { bz0 + .5, bz0 + .66 }, { bz0 + 1.54, bz0 + 1.7 } }) do B(m, cf, bx1, bx1 + .22, Y, Y + 5.6, z[1], z[2], wd, M.Wood) end
	for k = 1, 5 do
		local yy = Y + k * .95
		B(m, cf, bx1, bx1 + .22, yy, yy + .14, bz0 + .66, bz0 + 1.54, wd, M.Wood)
	end
	-- ---------------------------------------------------------------- SAKLANMA DOLABI (sag arka; panelli gecilebilir kapaklar, -X yonune bakar)
	local dx0, dx1, dz0, dz1 = 6.0, 9.85, 1.8, 6.8
	local DH2 = 7.6
	B(m, cf, dx0 + .1, dx1, Y, Y + .4, dz0, dz1, wdD, M.Wood)                              -- kaide
	B(m, cf, dx0, dx1, Y + DH2 - .3, Y + DH2, dz0, dz1, wdD, M.Wood)
	B(m, cf, dx0 - .15, dx1, Y + DH2, Y + DH2 + .25, dz0 - .15, dz1 + .0, wd, M.Wood)      -- tac
	B(m, cf, dx0, dx1, Y + .4, Y + DH2 - .3, dz0, dz0 + .25, wd, M.WoodPlanks)
	B(m, cf, dx0, dx1, Y + .4, Y + DH2 - .3, dz1 - .25, dz1, wd, M.WoodPlanks)
	B(m, cf, dx1 - .2, dx1, Y + .4, Y + DH2 - .3, dz0 + .25, dz1 - .25, wdD, M.Wood)
	local mz = (dz0 + dz1) / 2
	for _, q in ipairs({ { dz0 + .25, mz - .02 }, { mz + .02, dz1 - .25 } }) do
		B(m, cf, dx0, dx0 + .15, Y + .4, Y + DH2 - .3, q[1], q[2], wd, M.WoodPlanks, { nc = true, name = "HideDoor" })
		-- kapak panelleri (iki cerceve citasi) + kulp
		local qa, qb = q[1] + .25, q[2] - .25
		for _, pr in ipairs({ { Y + 1.0, Y + 3.6 }, { Y + 4.2, Y + DH2 - .9 } }) do
			B(m, cf, dx0 - .06, dx0, pr[1], pr[1] + .14, qa, qb, wdD, M.Wood, { nc = true })
			B(m, cf, dx0 - .06, dx0, pr[2] - .14, pr[2], qa, qb, wdD, M.Wood, { nc = true })
			B(m, cf, dx0 - .06, dx0, pr[1] + .14, pr[2] - .14, qa, qa + .14, wdD, M.Wood, { nc = true })
			B(m, cf, dx0 - .06, dx0, pr[1] + .14, pr[2] - .14, qb - .14, qb, wdD, M.Wood, { nc = true })
		end
		local hz = (q[1] < mz) and (mz - .35) or (mz + .25)
		B(m, cf, dx0 - .14, dx0 - .06, Y + 3.7, Y + 4.4, hz, hz + .1, rgb(180, 150, 90), M.Metal, { nc = true })
	end
	B(m, cf, dx0 + .6, dx1 - .2, Y + DH2 - 1.4, Y + DH2 - 1.3, mz - .05, mz + .05, I.ironL, M.Metal, { nc = true })
	for i, c in ipairs({ rgb(120, 52, 40), rgb(70, 86, 58), rgb(52, 84, 110) }) do
		local x = dx0 + .7 + (i - 1) * 1.0
		B(m, cf, x, x + .7, Y + DH2 - 4.2, Y + DH2 - 1.4, mz - .7, mz + .7, c, M.Fabric, { nc = true })
	end
	-- ---------------------------------------------------------------- MASA (torna ayak + etek tahtalari) + iki bank (sag on)
	local tx0, tx1, tz0, tz1 = 3.6, 8.6, -4.6, -1.8
	for _, x in ipairs({ tx0 + .5, tx1 - .5 }) do
		for _, z in ipairs({ tz0 + .5, tz1 - .5 }) do
			CY(m, cf, "y", x, Y, z, .3, .5, wdD, M.Wood)
			CY(m, cf, "y", x, Y + .3, z, 1.5, .38, wdD, M.Wood)
			CY(m, cf, "y", x, Y + 1.8, z, .2, .5, wdD, M.Wood)
			B(m, cf, x - .25, x + .25, Y + 2.0, Y + 2.6, z - .25, z + .25, wdD, M.Wood)
		end
	end
	for _, z in ipairs({ tz0 + .5, tz1 - .5 }) do B(m, cf, tx0 + .75, tx1 - .75, Y + 2.15, Y + 2.6, z - .08, z + .08, wdD, M.Wood) end
	for _, x in ipairs({ tx0 + .5, tx1 - .5 }) do B(m, cf, x - .08, x + .08, Y + 2.15, Y + 2.6, tz0 + .75, tz1 - .75, wdD, M.Wood) end
	for k = 0, 3 do
		local z = tz0 - .2 + k * (tz1 - tz0 + .4) / 4
		B(m, cf, tx0 - .2, tx1 + .2, Y + 2.6, Y + 2.9, z + .01, z + (tz1 - tz0 + .4) / 4 - .01, (k % 2 == 0) and wd or rgb(160, 116, 74), M.WoodPlanks)
	end
	B(m, cf, tx0 + .4, tx1 - .4, Y + 2.9, Y + 2.93, -3.6, -2.8, rgb(180, 60, 50), M.Fabric)
	for _, q in ipairs({ { tz0 - 1.3, tz0 - .3 }, { tz1 + .3, tz1 + 1.3 } }) do
		for _, x in ipairs({ tx0 + .5, tx1 - .5 }) do CY(m, cf, "y", x, Y, (q[1] + q[2]) / 2, 1.45, .4, wdD, M.Wood) end
		B(m, cf, tx0, tx1, Y + 1.45, Y + 1.8, q[1], q[2], wd, M.WoodPlanks)
	end
	-- masa lambasi (kucuk fener)
	OBJ.LanternBox(m, cf * CF(7.75, Y + 2.9 + .18 * .5, -2.35), .5, true)
	-- ---------------------------------------------------------------- RAF (sol on duvar): yan panolar, konsollar, kavanoz + kitap + saksi
	for _, z in ipairs({ -6.4, -2.75 }) do B(m, cf, -9.85, -9.0, Y, Y + 7.2, z, z + .15, wdD, M.Wood) end
	for _, yy in ipairs({ Y + .3, Y + 3.4, Y + 5.0, Y + 6.6 }) do B(m, cf, -9.85, -9.0, yy, yy + .15, -6.25, -2.75, wdD, M.Wood) end
	for _, yy in ipairs({ Y + 3.55, Y + 5.15 }) do
		local z = -6.15
		while z < -3.35 do
			local w = r(.3, .6)
			B(m, cf, -9.75, -9.15, yy, yy + r(.5, 1.0), z, z + w, ({ rgb(140, 60, 40), rgb(60, 90, 120), rgb(200, 180, 120), rgb(90, 110, 70) })[irand(r, 1, 4)], M.Fabric)
			z = z + w + .08
		end
	end
	for k, zc in ipairs({ -5.8, -4.6, -3.4 }) do
		CY(m, cf, "y", -9.42, Y + 6.75, zc, .7, .5, ({ rgb(190, 120, 60), rgb(150, 60, 50), rgb(220, 200, 140) })[k], M.Glass, { tr = .35 })
		CY(m, cf, "y", -9.42, Y + 7.45, zc, .1, .54, rgb(150, 120, 80), M.Wood)
	end
	CY(m, cf, "y", -9.42, Y + .45, -5.4, .9, .7, rgb(150, 86, 56), M.Slate)
	-- ---------------------------------------------------------------- SANDIK (ranza ayak ucunda): govde + kapak + demir kusaklar + kilit
	B(m, cf, -9.5, -6.5, Y, Y + 1.5, -2.4, -1.0, wdD, M.WoodPlanks)
	B(m, cf, -9.6, -6.4, Y + 1.5, Y + 1.8, -2.5, -.9, wd, M.WoodPlanks)
	for _, x in ipairs({ -9.0, -7.0 }) do
		B(m, cf, x - .1, x + .1, Y, Y + 1.5, -2.46, -2.4, IRON, M.Metal)
		B(m, cf, x - .1, x + .1, Y + 1.5, Y + 1.8, -2.56, -2.5, IRON, M.Metal)
	end
	B(m, cf, -8.15, -7.85, Y + 1.1, Y + 1.45, -2.48, -2.4, rgb(180, 150, 90), M.Metal)
	-- ---------------------------------------------------------------- HALI (kenarli, iki katman)
	B(m, cf, -4.2, 2.8, Y, Y + .03, -1.8, 1.85, rgb(150, 62, 46), M.Fabric)
	B(m, cf, -3.7, 2.3, Y + .03, Y + .05, -1.3, 1.5, rgb(200, 160, 110), M.Fabric)
	B(m, cf, -3.2, 1.8, Y + .05, Y + .07, -.8, 1.0, rgb(110, 50, 40), M.Fabric)
	-- ---------------------------------------------------------------- IKI SANDALYE (cubuklu arkalik)
	for _, x in ipairs({ -4.6, 3.2 }) do
		for _, px in ipairs({ x, x + 1.3 }) do
			CY(m, cf, "y", px + .1, Y, 2.1, 1.6, .22, wdD, M.Wood)
		end
		local bz = (x < 0) and 3.4 or 3.4
		for _, px in ipairs({ x, x + 1.3 }) do CY(m, cf, "y", px + .1, Y, bz, 3.9, .24, wdD, M.Wood) end
		B(m, cf, x, x + 1.5, Y + 1.6, Y + 1.8, 2.0, 3.28, wd, M.WoodPlanks)
		B(m, cf, x + .22, x + 1.28, Y + 3.5, Y + 3.8, bz - .1, bz + .1, wd, M.Wood)
		B(m, cf, x + .22, x + 1.28, Y + 1.6, Y + 1.8, bz - .1, bz + .1, wdD, M.Wood)
		for k = 1, 3 do
			local sx = x + .1 + k * 1.3 / 4
			CY(m, cf, "y", sx, Y + 1.8, bz, 1.7, .12, wd, M.Wood)
		end
		B(m, cf, x + .22, x + 1.28, Y + .6, Y + .75, 2.03, 2.17, wdD, M.Wood)
	end
	-- ---------------------------------------------------------------- ASILI FENER (tavan kirisinden)
	local yb = o.yb or 12
	B(m, cf, -.04, .04, yb - 1.6, yb, -.04, .04, IRON, M.Metal)
	OBJ.LanternBox(m, cf * CF(0, yb - 1.6 - 2.2 * .75, 0), .75, true)
	-- ---------------------------------------------------------------- ARKA DUVAR: cerceveli tablo (ocak ustu), iki aplik
	local zw = 6.9
	do
		local px0, px1, py0, py1 = -1.6, 1.6, Y + 6.2, Y + 8.4
		B(m, cf, px0, px1, py0, py1, zw - .08, zw, rgb(70, 46, 30), M.Wood)
		B(m, cf, px0 + .2, px1 - .2, py1 - .2 - .7, py1 - .2, zw - .1, zw - .08, rgb(150, 190, 220), M.SmoothPlastic)
		B(m, cf, px0 + .2, px1 - .2, py0 + .2, py0 + .2 + .6, zw - .1, zw - .08, rgb(70, 120, 70), M.SmoothPlastic)
		B(m, cf, px0 + .2, px1 - .2, py0 + .8, py1 - .9, zw - .1, zw - .08, rgb(120, 150, 170), M.SmoothPlastic)
		TRI(m, cf, -.2, py0 + .8, -1.0, 1.0, zw - .12, zw - .1, rgb(90, 96, 104), M.SmoothPlastic)
		TRI(m, cf, -.2, py0 + .8, .9, 1.0, zw - .12, zw - .1, rgb(90, 96, 104), M.SmoothPlastic)
		TRI(m, cf, -.2, py0 + 1.5, -.3, .3, zw - .14, zw - .12, rgb(240, 240, 244), M.SmoothPlastic)
		TRI(m, cf, -.2, py0 + 1.5, .27, .3, zw - .14, zw - .12, rgb(240, 240, 244), M.SmoothPlastic)
	end
	for _, sx in ipairs({ -1, 1 }) do
		local x = sx * 3.3
		B(m, cf, x - .2, x + .2, Y + 6.6, Y + 7.0, zw - .12, zw, IRON, M.Metal)
		B(m, cf, x - .05, x + .05, Y + 6.7, Y + 6.82, zw - .7, zw - .12, IRON, M.Metal)
		OBJ.LanternBox(m, cf * CF(x, Y + 6.7 - 2.2 * .4, zw - .62), .4, sx > 0)
	end
	return m
end
end

do -- kapsam
-- =====================================================================================================
-- V3 (E): CADIRLAR — renkli kanvas paneller, dikis seritleri, direkler, metal baglantilar, gergi ipleri,
-- kaziklar + gergi tokalari, takviyeli koseler; ic: portatif yataklar, uyku tulumlari, yastiklar,
-- katlanir masa, gaz feneri, canta ve sirt cantalari
-- =====================================================================================================
local IRON, ALU = rgb(46, 46, 50), rgb(170, 172, 178)
local ROPE = rgb(214, 200, 160)

-- kazik + gergi tokasi: zemine cakili (taban zeminin .4 altinda). Ust yuz merkezini dondurur
local function stake(par, cf, x, z)
	local p = B(par, cf, x - .1, x + .1, -.46, .45, z - .1, z + .1, rgb(120, 86, 52), M.Wood, { name = "TentStake" })
	B(par, cf, x - .16, x + .16, .45, .55, z - .16, z + .16, ALU, M.Metal)
	return cf * V(x, .55, z)
end

-- -------------------------------------------------------------------------------- DUVARLI KANVAS CADIR (safari)
function OBJ.WallTent(cf, par, o)
	o = o or {}
	local m = model("WallTent", par)
	local W, D, WH = o.w or 16, o.d or 13, 7.2
	local hw, hd = W / 2, D / 2
	local cv = o.col or I.canvas
	local acc = o.acc or rgb(150, 52, 42)
	local skirt = cv:Lerp(rgb(70, 60, 40), .55)
	local seam = cv:Lerp(Color3.new(0, 0, 0), .12)
	local PF = .8
	-- platform: kirisler + doseme tahtalari (on veranda dahil)
	for _, x in ipairs({ -hw + .3, 0, hw - 1.1 }) do B(m, cf, x - (x == 0 and .4 or 0), x + (x == 0 and .4 or .8), 0, PF - .2, -hd - 2.2, hd + .3, I.plankD, M.Wood) end
	local n = math.floor((D + 2.5) / 1.0)
	local pw = (D + 2.5) / n
	for i = 0, n - 1 do
		local z0 = -hd - 2.2 + i * pw
		B(m, cf, -hw - .3, hw + .3, PF - .2, PF, z0 + .02, z0 + pw - .02, (i % 2 == 0) and I.plank or I.plankD, M.WoodPlanks)
	end
	local t = .15
	local DWd, DHt = 3.6, 6.4
	-- duvar yardimcisi: alt etek (koyu) + ana kanvas + ust renkli bant
	local function wallBox(x0, x1, y0, y1, z0, z1)
		local ys = { y0, math.min(y1, PF + 1.1), math.min(y1, PF + WH - .5), y1 }
		local cs = { skirt, cv, acc }
		for k = 1, 3 do
			if ys[k + 1] > ys[k] + 1e-3 then B(m, cf, x0, x1, ys[k], ys[k + 1], z0, z1, cs[k], M.Fabric) end
		end
	end
	wallBox(-hw, -DWd / 2, PF, PF + WH, -hd, -hd + t)
	wallBox(DWd / 2, hw, PF, PF + WH, -hd, -hd + t)
	B(m, cf, -DWd / 2, DWd / 2, PF + DHt, PF + WH - .5, -hd, -hd + t, cv, M.Fabric)
	B(m, cf, -DWd / 2, DWd / 2, PF + WH - .5, PF + WH, -hd, -hd + t, acc, M.Fabric)
	wallBox(-hw, hw, PF, PF + WH, hd - t, hd)
	-- yan duvarlar: tul pencereli (pencere boslugunu ayirarak)
	local wz0, wz1, wy0, wy1 = -2.0, 2.0, PF + 2.6, PF + 5.2
	for _, sx in ipairs({ -1, 1 }) do
		local xa, xb = sx > 0 and hw - t or -hw, sx > 0 and hw or -hw + t
		wallBox(xa, xb, PF, PF + WH, -hd + t, wz0)
		wallBox(xa, xb, PF, PF + WH, wz1, hd - t)
		wallBox(xa, xb, PF, wy0, wz0, wz1)
		B(m, cf, xa, xb, wy1, PF + WH - .5, wz0, wz1, cv, M.Fabric)
		B(m, cf, xa, xb, PF + WH - .5, PF + WH, wz0, wz1, acc, M.Fabric)
		B(m, cf, xa + (sx > 0 and .05 or 0), xb - (sx < 0 and .05 or 0), wy0, wy1, wz0, wz1, rgb(40, 44, 40), M.Fabric, { tr = .45 })
		-- pencere kapagi rulosu (ustte, dis yuzde) + iki baglama seridi
		local xo = sx * (hw + .2)
		CY(m, cf, "z", xo, wy1 + .2, wz0, wz1 - wz0, .4, seam, M.Fabric)
	end
	-- dikis seritleri (duvarlarin dis yuzunde, dikey)
	for x = -hw + 2.4, hw - 2.4, 3.2 do
		if math.abs(x) > DWd / 2 + .3 then B(m, cf, x - .04, x + .04, PF + 1.1, PF + WH - .5, -hd - .03, -hd, seam, M.Fabric) end
		B(m, cf, x - .04, x + .04, PF + 1.1, PF + WH - .5, hd, hd + .03, seam, M.Fabric)
	end
	-- kapi: rulo yapilmis kapak (ustte) + iki yan kanat baglanmis + kapi direkleri
	CY(m, cf, "x", -DWd / 2, PF + DHt + .25, -hd - .25, DWd, .5, cv:Lerp(Color3.new(0, 0, 0), .06), M.Fabric)
	for _, sx in ipairs({ -1, 1 }) do
		CY(m, cf, "y", sx * (DWd / 2 + .15), PF, -hd - .15, DHt - .02, .3, ALU, M.Metal)
	end
	-- kose takviye yamalari (kosede dis yuzlerde)
	for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
		local x0, x1 = sx > 0 and hw - .9 or -hw, sx > 0 and hw or -hw + .9
		B(m, cf, x0, x1, PF + WH - 1.2, PF + WH - .5, sz > 0 and hd or -hd - .04, sz > 0 and hd + .04 or -hd, skirt, M.Fabric)
	end end
	-- cati: kanvas govde + sirta dik iki renkli seritler + sirt kapagi + sacak (fly)
	local E, Hr = hw + .9, (hw + .9) * .55
	local yb = PF + WH
	local z0, z1 = -hd - .9, hd + .9
	TRI(m, cf, 0, yb, -E, Hr, z0, z1, cv, M.Fabric)
	TRI(m, cf, 0, yb, E, Hr, z0, z1, cv, M.Fabric)
	-- seritler kanvas yuzeyinde (cf: sirt z boyunca -> SlopeStripes x yerel enine ister)
	OBJ.SlopeStripes(m, cf * ANG(0, 0, 0), E, Hr, yb, z0, z1, 2.0, { acc, cv }, M.Fabric, .06, .4)
	-- sirt diregi uclari (beşikten cikar) + metal baslik
	local Yr = yb + Hr
	for _, zz in ipairs({ { z0 - .6, z0 }, { z1, z1 + .6 } }) do
		local zc = (zz[1] + zz[2]) / 2
		CY(m, cf, "z", 0, Yr - .7, zz[1], zz[2] - zz[1], .3, ALU, M.Metal)
	end
	-- gergi ipleri: sacak kenarindan kaziklara (her yanda 3)
	local Ls = math.sqrt(E * E + Hr * Hr)
	for _, sx in ipairs({ -1, 1 }) do
		local nrm = cf:VectorToWorldSpace(V(sx * Hr / Ls, E / Ls, 0))
		for _, zz in ipairs({ z0 + .4, 0, z1 - .4 }) do
			local a = cf * V(sx * E, yb, zz)
			local top = stake(m, cf, sx * (E + 2.0), zz)
			ropeBetween(m, a, cf:VectorToWorldSpace(V(0, -1, 0)), top, cf:VectorToWorldSpace(V(0, 1, 0)), .05, ROPE)
		end
	end
	-- on ve arka: sirt direginden kaziga
	for _, e in ipairs({ -1, 1 }) do
		local a = cf * V(0, Yr - .7, (e < 0) and (z0 - .6) or (z1 + .6))
		local top = stake(m, cf, (e < 0) and 3.0 or 0, (e < 0) and (z0 - 3.0) or (z1 + 2.6))
		ropeBetween(m, a, cf:VectorToWorldSpace(V(0, 0, e)), top, cf:VectorToWorldSpace(V(0, 1, 0)), .05, ROPE)
	end
	-- ic destek: orta direk + ic sirt kirisi
	CY(m, cf, "y", 0, PF, 0, yb - PF, .3, ALU, M.Metal)
	-- ic: iki portatif yatak (aluminyum cerceve) + uyku tulumu + yastik
	local yF = PF
	for k, x in ipairs({ -hw + 1.0, hw - 3.6 }) do
		for _, px in ipairs({ x, x + 2.45 }) do
			for _, pz in ipairs({ -1.4, 4.6 }) do B(m, cf, px, px + .15, yF, yF + 1.4, pz, pz + .15, ALU, M.Metal) end
		end
		for _, px in ipairs({ x, x + 2.45 }) do B(m, cf, px, px + .15, yF + 1.4, yF + 1.6, -1.4, 4.75, ALU, M.Metal) end
		B(m, cf, x + .15, x + 2.45, yF + 1.45, yF + 1.55, -1.4, 4.75, rgb(60, 80, 60), M.Fabric)
		B(m, cf, x + .2, x + 2.4, yF + 1.6, yF + 1.9, -1.3, 4.65, rgb(210, 200, 180), M.Fabric)
		local bag = (k == 1) and rgb(46, 92, 140) or rgb(150, 62, 44)
		B(m, cf, x + .3, x + 2.3, yF + 1.9, yF + 2.25, -1.2, 3.4, bag, M.Fabric)
		B(m, cf, x + .3, x + 2.3, yF + 2.25, yF + 2.32, 2.6, 3.4, bag:Lerp(Color3.new(1, 1, 1), .25), M.Fabric)
		B(m, cf, x + .5, x + 2.1, yF + 1.9, yF + 2.4, 3.6, 4.5, rgb(240, 236, 226), M.Fabric)
	end
	-- katlanir masa (aluminyum X ayak yerine dort ayak + capraz cubuk) + gaz feneri + kupa
	local tx, tz = 0, 2.2
	for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
		B(m, cf, tx + sx * .95 - .06, tx + sx * .95 + .06, yF, yF + 2.4, tz + sz * .65 - .06, tz + sz * .65 + .06, ALU, M.Metal)
	end end
	for _, sz in ipairs({ -1, 1 }) do
		B(m, cf, tx - .89, tx + .89, yF + 1.0, yF + 1.08, tz + sz * .65 - .04, tz + sz * .65 + .04, ALU, M.Metal)
		B(m, cf, tx - .89, tx + .89, yF + 2.3, yF + 2.4, tz + sz * .65 - .05, tz + sz * .65 + .05, ALU, M.Metal)
	end
	for k = 0, 5 do
		local x = tx - 1.1 + k * .37
		B(m, cf, x + .01, x + .36, yF + 2.4, yF + 2.5, tz - .8, tz + .8, (k % 2 == 0) and rgb(170, 126, 80) or rgb(150, 110, 70), M.WoodPlanks)
	end
	OBJ.GasLantern(m, cf * CF(tx - .4, yF + 2.5, tz), .7, true)
	CY(m, cf, "y", tx + .5, yF + 2.5, tz + .2, .4, .3, rgb(60, 110, 160), M.Metal)
	-- canta yigini + sirt cantasi + sogutucu (arka duvar onunde)
	CY(m, cf, "x", -hw + 1.2, yF + .5, hd - t - .7, 2.4, 1.0, rgb(90, 110, 70), M.Fabric)
	CY(m, cf, "x", -hw + 1.4, yF + 1.45, hd - t - .7, 2.0, .9, rgb(160, 90, 50), M.Fabric)
	B(m, cf, hw - 2.6, hw - 1.0, yF, yF + 1.4, hd - t - 1.0, hd - t - .1, rgb(200, 210, 220), M.Plastic)
	B(m, cf, hw - 2.7, hw - .9, yF + 1.4, yF + 1.6, hd - t - 1.1, hd - t - .05, rgb(40, 90, 150), M.Plastic)
	B(m, cf, 1.4, 2.6, yF, yF + 1.8, hd - t - .9, hd - t - .1, rgb(150, 50, 40), M.Fabric)
	B(m, cf, 1.55, 2.45, yF + .3, yF + 1.0, hd - t - 1.15, hd - t - .9, rgb(120, 40, 30), M.Fabric)
	-- ===== V6 AYRINTILAR =====
	-- on sundurma tentesi: on duvar ustunden disari egimli kanvas + iki direk + gergi ipleri
	do
		local drop, run, tt = .6, 2.1, .1
		local zs = -hd - .045
		local Zv = V(0, drop, run).Unit             -- tenteden duvara dogru (yukari-ice)
		local Yv = V(0, run, -drop).Unit            -- ust normal (yukari-disa)
		local Lw = math.sqrt(drop * drop + run * run)
		local topMid = V(0, yb - .02 - drop / 2, zs - run / 2)
		local acf = CFrame.fromMatrix(topMid - Yv * (tt / 2), Yv:Cross(Zv), Yv, Zv)
		local hwA = 3.3
		-- seritli tente (enine iki renk)
		local ns = 6
		for i = 0, ns - 1 do
			local x0 = -hwA + i * 2 * hwA / ns
			mk(V(2 * hwA / ns - .01, tt, Lw), cf * acf * CF(x0 + hwA / ns, 0, 0), (i % 2 == 0) and acc or cv, M.Fabric, nil, m)
		end
		-- on sacak saçagi (sarkik kenar)
		local fr = cf * acf * CF(0, 0, -Lw / 2)
		for i = 0, 10 do
			local x0 = -hwA + i * 2 * hwA / 11
			mk(V(2 * hwA / 11 - .06, .5, .05), fr * CF(x0 + hwA / 11, -tt / 2 - .25, .025), (i % 2 == 0) and acc or cv, M.Fabric, { nc = true }, m)
		end
		local slope = drop / run
		local function ytop(z) return yb - .02 + (z - zs) * slope end
		local ofs = tt / math.cos(math.atan(slope))
		for _, sx in ipairs({ -1, 1 }) do
			local zp = -hd - 1.75
			local yt = ytop(zp - .14) - ofs - .004
			CY(m, cf, "y", sx * 3.0, PF + .06, zp, yt - PF - .06, .26, ALU, M.Metal)
			B(m, cf, sx * 3.0 - .2, sx * 3.0 + .2, PF, PF + .06, zp - .2, zp + .2, IRON, M.Metal)
			local a = cf * V(sx * hwA, ytop(zs - run) - .02, zs - run + .02)
			local top = stake(m, cf, sx * 4.6, -hd - 4.3)
			ropeBetween(m, a, cf:VectorToWorldSpace(V(0, 0, -1)), top, cf:VectorToWorldSpace(V(0, 1, 0)), .05, ROPE)
		end
	end
	-- platforma iki basamakli merdiven (yan kirisler + basamaklar)
	do
		local z1 = -hd - 2.2
		for _, sx in ipairs({ -1, 1 }) do B(m, cf, sx > 0 and 1.28 or -1.52, sx > 0 and 1.52 or -1.28, 0, PF - .2, z1 - 1.2, z1, I.plankD, M.Wood) end
		B(m, cf, -1.28, 1.28, .41, .53, z1 - .6, z1, I.plank, M.WoodPlanks)
		B(m, cf, -1.28, 1.28, .15, .27, z1 - 1.2, z1 - .6, I.plank, M.WoodPlanks)
	end
	-- ic: orta direk etrafinda bos birakan hali + direkte fener kancasi
	B(m, cf, -2.2, 2.2, PF, PF + .04, -hd + .8, -.4, rgb(150, 70, 46), M.Fabric)
	B(m, cf, -1.7, 1.7, PF + .04, PF + .06, -hd + 1.3, -.9, rgb(206, 170, 110), M.Fabric)
	B(m, cf, .15, 1.05, PF + 5.4, PF + 5.5, -.05, .05, IRON, M.Metal)
	B(m, cf, .97, 1.03, PF + 5.1, PF + 5.4, -.03, .03, IRON, M.Metal)
	OBJ.GasLantern(m, cf * CF(1.0, PF + 5.1 - 1.8 * .5, 0), .5, false)
	-- yan pencerelerde fermuar cerceveleri (dis yuz: iki yan + alt)
	for _, sx in ipairs({ -1, 1 }) do
		local xa, xb = sx > 0 and hw or -hw - .03, sx > 0 and hw + .03 or -hw
		B(m, cf, xa, xb, wy0 - .12, wy0, wz0 - .12, wz1 + .12, rgb(36, 36, 40), M.Fabric)
		B(m, cf, xa, xb, wy0, wy1 - .02, wz0 - .12, wz0, rgb(36, 36, 40), M.Fabric)
		B(m, cf, xa, xb, wy0, wy1 - .02, wz1, wz1 + .12, rgb(36, 36, 40), M.Fabric)
	end
	if OBJ.WallTentExtras then OBJ.WallTentExtras(m, cf, { yF = PF, seed = math.floor(W * 7 + D) }) end
	return m, { W = W + .6, D = D + 1.4 }
end

-- -------------------------------------------------------------------------------- A CADIR (iki renkli egimli paneller, A direkleri, gergi ipleri, kaziklar)
function OBJ.ATent(cf, par, o)
	o = o or {}
	local m = model(o.hide and "HideTent" or "Tent", par)
	local W, L, Hh = o.w or 8, o.l or 10, o.h or 6.6
	local cv = o.col or I.canvasO
	local acc = o.acc or cv:Lerp(rgb(240, 236, 220), .55)
	local cvD = cv:Lerp(Color3.new(0, 0, 0), .2)
	local hl = L / 2
	local pw, ph = .16, .32
	local th = .12
	-- zemin brandasi (taban kuveti: koyu)
	B(m, cf, -W / 2 + .2, W / 2 - .2, 0, .05, -hl, hl, cvD, M.Fabric)
	local Yp = Hh - ph / 2
	B(m, cf, -pw, pw, Hh - ph, Hh, -hl + th, hl - th, ALU, M.Metal)
	B(m, cf, -pw, pw, Hh - ph, Hh, hl, hl + .6, ALU, M.Metal)
	B(m, cf, -pw, pw, Hh - ph, Hh, -hl - .6, -hl, ALU, M.Metal)
	-- paneller: alt %62 ana renk, ust kisim acik bant; ikisi arasinda dikis
	for _, sx in ipairs({ -1, 1 }) do
		local Q0 = Vector2.new(sx * W / 2, 0)
		local Q1 = Vector2.new(sx * pw, Yp)
		local Lp = (Q1 - Q0).Magnitude
		local s2 = (Q1 - Q0) / Lp
		local n2 = Vector2.new(sx * s2.Y, -sx * s2.X)
		if n2.Y < 0 then n2 = -n2 end
		local X3, Y3 = V(n2.X, n2.Y, 0), V(s2.X, s2.Y, 0)
		local Z3 = X3:Cross(Y3)
		local cut = .62
		local seg = { { 0, cut, cv }, { cut, 1, acc } }
		for _, sg in ipairs(seg) do
			local a = Q0 + (Q1 - Q0) * sg[1]
			local b = Q0 + (Q1 - Q0) * sg[2]
			local ctr = (a + b) / 2 + n2 * (th / 2)
			local len = (b - a).Magnitude
			B(m, cf * CFrame.fromMatrix(V(ctr.X, ctr.Y, 0), X3, Y3, Z3), -th / 2, th / 2, -len / 2, len / 2, -hl, hl, sg[3], M.Fabric)
		end
		-- dikis seridi (panel dis yuzunde, bant sinirinda)
		local sc = Q0 + (Q1 - Q0) * cut + n2 * (th + .02)
		B(m, cf * CFrame.fromMatrix(V(sc.X, sc.Y, 0), X3, Y3, Z3), -.02, .02, -.06, .06, -hl, hl, cvD, M.Fabric)
		-- alt kose takviyeleri
		for _, e in ipairs({ -1, 1 }) do
			local pc = Q0 + (Q1 - Q0) * .06 + n2 * (th + .02)
			B(m, cf * CFrame.fromMatrix(V(pc.X, pc.Y, 0), X3, Y3, Z3), -.02, .02, -.35, .35, (e < 0) and -hl or hl - .7, (e < 0) and -hl + .7 or hl, cvD, M.Fabric)
		end
		-- yan gergi ipleri: panel ortasindaki halkadan kaziga
		local mid = Q0 + (Q1 - Q0) * .45 + n2 * th
		local nW = cf:VectorToWorldSpace(V(n2.X, n2.Y, 0))
		for _, zz in ipairs({ -hl * .5, hl * .5 }) do
			local a = cf * V(mid.X, mid.Y, zz)
			local top = stake(m, cf, sx * (W / 2 + 1.9), zz)
			ropeBetween(m, a, nW, top, cf:VectorToWorldSpace(V(0, 1, 0)), .045, ROPE)
		end
	end
	-- uc ucgenler
	local function endTri(z0, z1, nc, col)
		for _, sx in ipairs({ -1, 1 }) do
			local Q0 = Vector2.new(sx * W / 2, 0)
			local Q1 = Vector2.new(sx * pw, Yp)
			local yAt0 = Q0.Y + (Q1.Y - Q0.Y) * (0 - Q0.X) / (Q1.X - Q0.X)
			TRI(m, cf, 0, .05, sx * (W / 2) * (1 - .05 / yAt0), yAt0 - .05, z0, z1, col or cvD, M.Fabric, nc and { nc = true, name = "HideFlap" } or nil)
		end
	end
	endTri(hl - th, hl, false, cv)
	if o.hide then endTri(-hl, -hl + th, true, cv)
	else
		-- acik giris: iki yanda rulo yapilmis kapaklar + baglama
		for _, sx in ipairs({ -1, 1 }) do
			CY(m, cf, "y", sx * (W / 2 - 1.3), 0, -hl - .62, 3.0, .6, cv:Lerp(Color3.new(0, 0, 0), .08), M.Fabric)
		end
	end
	-- A direkleri: her ucta iki egik direk (uc ucgeninin disinda, yuzeye teget) + tepe baglantisi
	for _, e in ipairs({ -1, 1 }) do
		local zp = e * (hl + .11)
		for _, sx in ipairs({ -1, 1 }) do
			local a = cf * V(sx * (W / 2 - .25), .09, zp)
			local b = cf * V(sx * (pw + .35 + .1), Hh - ph - .25, zp)
			cylAB(m, a, b, .16, ALU, M.Metal)
		end
		B(m, cf, -pw - .35, pw + .35, Hh - ph - .45, Hh - ph, zp - .1, zp + .1, IRON, M.Metal)
		-- sirt diregi ucundan kaziga gergi
		local tip = cf * V(0, Hh - ph / 2, e * (hl + .6))
		local top = stake(m, cf, (e < 0) and 1.6 or 0, e * (hl + 2.7))
		ropeBetween(m, tip, cf:VectorToWorldSpace(V(0, 0, e)), top, cf:VectorToWorldSpace(V(0, 1, 0)), .045, ROPE)
	end
	-- ic: uyku tulumlari + sirt cantasi (ATentDecor ayrintilari ekler)
	B(m, cf, -W / 2 + 1.2, -.4, .05, .45, -hl + 1.5, hl - 1.2, rgb(52, 84, 120), M.Fabric)
	B(m, cf, .4, W / 2 - 1.2, .05, .45, -hl + 1.5, hl - 1.2, rgb(120, 52, 46), M.Fabric)
	B(m, cf, -.7, .7, .05, 1.6, hl - th - 1.0, hl - th, rgb(70, 86, 58), M.Fabric)
	B(m, cf, -.38, .38, .3, 1.2, hl - th - 1.25, hl - th - 1.0, rgb(56, 70, 46), M.Fabric)
	-- ===== V6 AYRINTILAR =====
	local ZIP, ZIPM = rgb(30, 30, 34), rgb(176, 178, 184)
	for _, sx in ipairs({ -1, 1 }) do
		local Q0 = Vector2.new(sx * W / 2, 0)
		local Q1 = Vector2.new(sx * pw, Yp)
		local Lp = (Q1 - Q0).Magnitude
		local s2 = (Q1 - Q0) / Lp
		local n2 = Vector2.new(sx * s2.Y, -sx * s2.X)
		if n2.Y < 0 then n2 = -n2 end
		local X3, Y3 = V(n2.X, n2.Y, 0), V(s2.X, s2.Y, 0)
		local Z3 = X3:Cross(Y3)
		-- dikey panel dikisleri (yatay dikisi kesmeden iki parca)
		local cutL = .62 * Lp
		for _, zz in ipairs({ -hl * .75, -hl * .25, hl * .25, hl * .75 }) do
			for _, seg in ipairs({ { .05, cutL - .07 }, { cutL + .07, Lp - .12 } }) do
				local mid = Q0 + s2 * ((seg[1] + seg[2]) / 2) + n2 * (th + .01)
				B(m, cf * CFrame.fromMatrix(V(mid.X, mid.Y, zz), X3, Y3, Z3), -.01, .01, -(seg[2] - seg[1]) / 2, (seg[2] - seg[1]) / 2, -.04, .04, cvD, M.Fabric)
			end
		end
		-- kose gergi kayislari: panel alt kosesinden kisa kaziga
		local nW = cf:VectorToWorldSpace(V(n2.X, n2.Y, 0))
		for _, e in ipairs({ -1, 1 }) do
			local pt = Q0 + s2 * 1.3 + n2 * th
			local a = cf * V(pt.X, pt.Y, e * (hl - .95))
			local top = stake(m, cf, sx * (W / 2 + 1.0), e * (hl - .95))
			ropeBetween(m, a, nW, top, cf:VectorToWorldSpace(V(0, 1, 0)), .05, rgb(40, 40, 44))
		end
	end
	-- arka ucgende tul havalandirma + sacakli kapak
	B(m, cf, -.45, .45, 4.2, 4.75, hl, hl + .03, rgb(30, 34, 32), M.Fabric, { tr = .25 })
	for _, q in ipairs({ { -.55, -.45, 4.1, 4.85 }, { .45, .55, 4.1, 4.85 }, { -.45, .45, 4.1, 4.2 } }) do B(m, cf, q[1], q[2], q[3], q[4], hl, hl + .03, cvD, M.Fabric) end
	do
		local Zv, Yv = V(0, -.2, .5).Unit, V(0, .5, .2).Unit
		local c = V(0, 4.88, hl + .25) + Yv * .02
		mk(V(1.2, .04, V(0, .2, .5).Magnitude), cf * CFrame.fromMatrix(c, Yv:Cross(Zv), Yv, Zv), cv, M.Fabric, nil, m)
	end
	-- tepe direginden asili kucuk gaz feneri (ic)
	B(m, cf, -.02, .02, Hh - ph - .3, Hh - ph, -.02, .02, IRON, M.Metal)
	OBJ.GasLantern(m, cf * CF(0, Hh - ph - .3 - 1.8 * .45, 0), .45, true)
	if o.hide then
		-- kapali kapi: orta dikey fermuar (serit + metal disler + surgu + cekme dili), alt yatay fermuar
		local ZN = { nc = true, name = "HideFlap" }
		local zt0 = -hl - .03
		local ytop = Hh - ph - .6
		B(m, cf, -.09, .09, .12, ytop, zt0, -hl, ZIP, M.Fabric, ZN)
		local sy0, sy1 = 2.4, 2.72
		local k = 0
		local y = .18
		while y < ytop - .1 do
			if y + .06 < sy0 - .02 or y > sy1 + .02 then
				local ox = (k % 2 == 0) and -.035 or .005
				B(m, cf, ox, ox + .03, y, y + .06, zt0 - .02, zt0, ZIPM, M.Metal, ZN)
			end
			y = y + .1
			k = k + 1
		end
		B(m, cf, -.08, .08, sy0, sy1, zt0 - .07, zt0, ZIPM, M.Metal, ZN)
		B(m, cf, -.035, .035, sy0 - .38, sy0, zt0 - .06, zt0 - .03, ZIPM, M.Metal, ZN)
		B(m, cf, -.02, .02, sy0 - .62, sy0 - .38, zt0 - .055, zt0 - .035, rgb(190, 50, 40), M.Fabric, ZN)
		local hw0 = (W / 2) * (1 - .3 / Yp) - .5
		B(m, cf, -hw0, -.09, .24, .36, zt0, -hl, ZIP, M.Fabric, ZN)
		B(m, cf, .09, hw0, .24, .36, zt0, -hl, ZIP, M.Fabric, ZN)
		-- yatay fermuar surgusu
		B(m, cf, hw0 - .6, hw0 - .36, .22, .38, zt0 - .06, zt0, ZIPM, M.Metal, ZN)
		-- kapi kenarinda kapak koruma bandi (yagmur kapagi)
		B(m, cf, .09, .3, .4, ytop - .4, zt0, -hl, cvD, M.Fabric, ZN)
	else
		-- acik giris: kapi paspasi + bir cift bot
		B(m, cf, -1.4, 1.4, 0, .05, -hl - 2.3, -hl - .7, rgb(120, 96, 64), M.Fabric)
		for k, bx in ipairs({ -.75, -.15 }) do
			local zb = -hl - 1.9 + (k - 1) * .2
			B(m, cf, bx, bx + .44, .05, .17, zb, zb + .95, rgb(36, 30, 26), M.Rubber)
			B(m, cf, bx + .02, bx + .42, .17, .46, zb + .02, zb + .9, rgb(96, 62, 38), M.Fabric)
			B(m, cf, bx + .02, bx + .42, .46, .99, zb + .5, zb + .9, rgb(96, 62, 38), M.Fabric)
			B(m, cf, bx + .06, bx + .38, .99, 1.04, zb + .54, zb + .86, rgb(70, 46, 30), M.Fabric)
		end
	end
	return m, { W = W + 6, D = L + 7 }
end
end

do -- kapsam
-- =====================================================================================================
-- V4: AHSAP KASA (tek tek tahtalar, dis cerceve citalari, capraz destek, metal kose saclari, civi basi),
-- FICI (tek tek egik citalar + bombeli gobek, demir cember parcalari, ic kapak, tapa), YEMEK SOFRASI ve
-- SERVIS TEZGAHI EKIPMANI (emaye tabak/kupa, catal-bicak, ekmek tahtasi, meyve kasesi, cayd anlik, limonata
-- surahisi, salata, misir tabagi, sos siseleri, buyuk tencere + kepce, tepsiler, su bidonu, sepetler)
-- =====================================================================================================
local IRON, IRONL = rgb(52, 52, 56), rgb(96, 98, 104)
local WOODS = { rgb(164, 122, 78), rgb(150, 110, 70), rgb(176, 134, 88), rgb(140, 102, 64), rgb(158, 118, 74), rgb(130, 94, 60) }
local function dark(c, k) return c:Lerp(Color3.new(0, 0, 0), k) end

-- capraz destek: dikdortgen aciklik (Wo x Ho, merkez cf) icine koselerinden degen egik cita (genislik b)
local function diagBrace(par, cf, Wo, Ho, b, t, col)
	-- L cos a + b sin a = Wo ; L sin a + b cos a = Ho  -> a icin ikiye bolme
	local lo, hi = .05, PI / 2 - .05
	local function Lof(a) return (Wo - b * math.sin(a)) / math.cos(a) end
	for _ = 1, 40 do
		local a = (lo + hi) / 2
		local f = Lof(a) * math.sin(a) + b * math.cos(a) - Ho
		if f > 0 then hi = a else lo = a end
	end
	local a = (lo + hi) / 2
	local L = Lof(a)
	if L <= b then return end
	return mk(V(L, b, t), cf * ANG(0, 0, a), col, M.Wood, nil, par)
end

-- -------------------------------------------------------------------------------- AHSAP KASA
-- o: s (kup) veya w/d/h, open (kapaksiz: ustte urun dolgusu), seed, fill (renk listesi: meyve), name
function OBJ.Crate(cf, par, o)
	o = o or {}
	local r = lcg(o.seed or 7)
	local m = model(o.name or "Crate", par)
	local S = o.s or 2.8
	local W, D, H = o.w or S, o.d or S, o.h or S * .92
	local t, bt, bw = .1, .09, .3
	local core = rgb(52, 38, 26)
	local wc = WOODS[irand(r, 1, #WOODS)]
	-- taban + ic govde (koyu: tahta araliklarindan gorunur)
	B(m, cf, -W / 2 + t, W / 2 - t, 0, t, -D / 2 + t, D / 2 - t, dark(wc, .2), M.Wood)
	local coreTop = o.open and (H - .45) or H
	B(m, cf, -W / 2 + t, W / 2 - t, t, coreTop, -D / 2 + t, D / 2 - t, core, M.Wood)
	-- yan tahtalar (3 yatay tahta, aralarinda ince bosluk)
	local nS, gap = 3, .045
	local sh = (H - gap * (nS - 1)) / nS
	for i = 0, nS - 1 do
		local y0, y1 = i * (sh + gap), i * (sh + gap) + sh
		for _, sx in ipairs({ -1, 1 }) do
			B(m, cf, sx > 0 and W / 2 - t or -W / 2, sx > 0 and W / 2 or -W / 2 + t, y0, y1, -D / 2, D / 2, wc:Lerp(WOODS[irand(r, 1, #WOODS)], .5), M.WoodPlanks)
		end
		for _, sz in ipairs({ -1, 1 }) do
			B(m, cf, -W / 2 + t, W / 2 - t, y0, y1, sz > 0 and D / 2 - t or -D / 2, sz > 0 and D / 2 or -D / 2 + t, wc:Lerp(WOODS[irand(r, 1, #WOODS)], .5), M.WoodPlanks)
		end
	end
	-- kapak (4 tahta, aralikli) veya acik ust: ic dolgu tahtasi
	if not o.open then
		local nL = 4
		local lw = (D - gap * (nL - 1)) / nL
		for i = 0, nL - 1 do
			local z0 = -D / 2 + i * (lw + gap)
			B(m, cf, -W / 2, W / 2, H, H + t, z0, z0 + lw, wc:Lerp(WOODS[irand(r, 1, #WOODS)], .6), M.WoodPlanks)
		end
		-- kapak ust capraz citalari
		for _, sx in ipairs({ -1, 1 }) do B(m, cf, sx * (W / 2 - .35) - bw / 2, sx * (W / 2 - .35) + bw / 2, H + t, H + t + bt, -D / 2 + .05, D / 2 - .05, dark(wc, .12), M.Wood) end
	end
	-- dis cerceve: kose citalari (iki yuzde L), ust/alt kusak citalari, capraz destekler
	local fc = dark(wc, .14)
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			-- X yuzu kose citasi
			B(m, cf, sx > 0 and W / 2 or -W / 2 - bt, sx > 0 and W / 2 + bt or -W / 2, 0, H, sz > 0 and D / 2 - bw or -D / 2, sz > 0 and D / 2 or -D / 2 + bw, fc, M.Wood)
			-- Z yuzu kose citasi (koseyi sarar)
			B(m, cf, sx > 0 and W / 2 - bw or -W / 2 - bt, sx > 0 and W / 2 + bt or -W / 2 + bw, 0, H, sz > 0 and D / 2 or -D / 2 - bt, sz > 0 and D / 2 + bt or -D / 2, fc, M.Wood)
			-- metal kose saclari (ust ve alt, iki yuzde) + civi
			for _, yy in ipairs({ { H - .32, H }, { 0, .32 } }) do
				B(m, cf, sx > 0 and W / 2 + bt or -W / 2 - bt - .03, sx > 0 and W / 2 + bt + .03 or -W / 2 - bt, yy[1], yy[2], sz > 0 and D / 2 - bw or -D / 2, sz > 0 and D / 2 or -D / 2 + bw, IRON, M.Metal)
				B(m, cf, sx > 0 and W / 2 - bw or -W / 2 - bt, sx > 0 and W / 2 + bt or -W / 2 + bw, yy[1], yy[2], sz > 0 and D / 2 + bt or -D / 2 - bt - .03, sz > 0 and D / 2 + bt + .03 or -D / 2 - bt, IRON, M.Metal)
			end
		end
	end
	for _, sx in ipairs({ -1, 1 }) do
		local x0, x1 = sx > 0 and W / 2 or -W / 2 - bt, sx > 0 and W / 2 + bt or -W / 2
		for _, yy in ipairs({ { 0, bw }, { H - bw, H } }) do B(m, cf, x0, x1, yy[1], yy[2], -D / 2 + bw, D / 2 - bw, fc, M.Wood) end
		local fx = cf * CF((x0 + x1) / 2, H / 2, 0) * ANG(0, PI / 2, 0)
		diagBrace(m, fx, D - 2 * bw, H - 2 * bw, bw * .85, bt, fc)
		-- civi basi (kusak uclarinda)
		for _, zz in ipairs({ -D / 2 + bw + .14, D / 2 - bw - .14 }) do
			for _, yy in ipairs({ bw / 2, H - bw / 2 }) do
				B(m, cf, sx > 0 and x1 or x0 - .02, sx > 0 and x1 + .02 or x0, yy - .03, yy + .03, zz - .03, zz + .03, IRONL, M.Metal)
			end
		end
	end
	for _, sz in ipairs({ -1, 1 }) do
		local z0, z1 = sz > 0 and D / 2 or -D / 2 - bt, sz > 0 and D / 2 + bt or -D / 2
		for _, yy in ipairs({ { 0, bw }, { H - bw, H } }) do B(m, cf, -W / 2 + bw, W / 2 - bw, yy[1], yy[2], z0, z1, fc, M.Wood) end
		diagBrace(m, cf * CF(0, H / 2, (z0 + z1) / 2) * ANG(0, 0, 0), W - 2 * bw, H - 2 * bw, bw * .85, bt, fc)
		for _, xx in ipairs({ -W / 2 + bw + .14, W / 2 - bw - .14 }) do
			for _, yy in ipairs({ bw / 2, H - bw / 2 }) do
				B(m, cf, xx - .03, xx + .03, yy - .03, yy + .03, sz > 0 and z1 or z0 - .02, sz > 0 and z1 + .02 or z0, IRONL, M.Metal)
			end
		end
	end
	-- acik kasa: urun dolgusu (meyve / sebze toplari ic govdenin ustunde)
	if o.open and o.fill then
		local fr = o.fill
		local dd = fr.d or .42
		local nx, nz = math.floor((W - 2 * t) / dd), math.floor((D - 2 * t) / dd)
		local ox, oz = -(nx - 1) * dd / 2, -(nz - 1) * dd / 2
		for ix = 0, nx - 1 do
			for iz = 0, nz - 1 do
				local c = fr.cols[irand(r, 1, #fr.cols)]
				local x, z = ox + ix * dd, oz + iz * dd
				BALL(m, cf, x, coreTop + dd / 2, z, dd, c, fr.mat or M.SmoothPlastic)
				if fr.stem and r() < .6 then CY(m, cf, "y", x, coreTop + dd, z, .07, .035, rgb(86, 60, 34), M.Wood) end
			end
		end
		-- ikinci kat (ortada, ust uste duran)
		for ix = 0, nx - 2 do
			for iz = 0, nz - 2 do
				if r() < .55 then
					local x, z = ox + (ix + .5) * dd, oz + (iz + .5) * dd
					BALL(m, cf, x, coreTop + dd / 2 + dd * .7071, z, dd, fr.cols[irand(r, 1, #fr.cols)], fr.mat or M.SmoothPlastic)
				end
			end
		end
	end
	return m, { W = W + 2 * bt + .06, D = D + 2 * bt + .06, H = H + (o.open and 0 or (t + bt)) }
end

-- -------------------------------------------------------------------------------- FICI (12 cita x 2 yari: bombeli gobek)
function OBJ.Barrel(cf, par, o)
	o = o or {}
	local r = lcg(o.seed or 3)
	local m = model(o.name or "Barrel", par)
	local H = o.h or 3.6
	local Rb, Rh = o.rb or 1.2, o.rh or 1.06
	local n, t = 12, .12
	local hh = H / 2
	local alpha = math.atan2(Rb - Rh, hh)
	local Ls = math.sqrt(hh * hh + (Rb - Rh) ^ 2)
	local w = 2 * (Rh - t) * math.tan(PI / n)
	local wc = WOODS[irand(r, 1, #WOODS)]
	local hoopC = o.hoop or IRON
	for k = 0, n - 1 do
		local a = k * 2 * PI / n
		local sc = wc:Lerp(WOODS[irand(r, 1, #WOODS)], .55)
		for _, half in ipairs({ -1, 1 }) do
			-- yarim cita: dis yuz cizgisi (Rh, uc) -> (Rb, gobek); govde ici dogru t
			local f = cf * ANG(0, a, 0)
			local yEnd = half < 0 and 0 or H
			-- yerel radyal duzlem (x radyal, y yukari): dis cizgi orta noktasi
			local midR = (Rh + Rb) / 2
			local midY = (yEnd + hh) / 2
			local tilt = (half < 0) and -alpha or alpha
			-- gobek ucunu t*tan(a) kisalt: iki yari ic kenarda bulusur (disarida ince oluk), ic ice gecmez
			local dl = t * math.tan(alpha) + .002
			local sf = f * CF(midR, midY, 0) * ANG(0, 0, tilt) * CF(-t / 2, (half < 0) and -dl / 2 or dl / 2, 0)
			mk(V(t, Ls - dl, w), sf, sc, M.Wood, { name = "Stave" }, m)
			-- cember parcalari: uc cemberi + ceyrek cember (citanin dis yuzunde, ayni egimde)
			for _, fy in ipairs({ .1, .62 }) do
				-- citanin dis yuzu boyunca uc noktasindan fy oraninda
				local along = (half < 0) and (-Ls / 2 + fy * Ls) or (Ls / 2 - fy * Ls)
				local hoH = .16
				local radAt = Rh + (Rb - Rh) * fy
				local wh = 2 * radAt * math.tan(PI / n)
				mk(V(.05, hoH, wh), f * CF(midR, midY, 0) * ANG(0, 0, tilt) * CF(.025, along, 0), hoopC, M.Metal, { name = "Hoop" }, m)
			end
		end
	end
	-- ic govde (koyu) + ust/alt kapak (citalarin icinde, kenar ustte 'chime' gibi tasar) + kapak tahta cizgileri + tapa
	local rc = Rh - t - .01
	CY(m, cf, "y", 0, .14, 0, H - .28 - .08, 2 * rc, rgb(40, 30, 22), M.Wood)
	CY(m, cf, "y", 0, H - .22, 0, .08, 2 * rc, wc:Lerp(rgb(200, 160, 110), .3), M.Wood)
	CY(m, cf, "y", 0, .06, 0, .08, 2 * rc, dark(wc, .1), M.Wood)
	for _, zz in ipairs({ -.32, .32 }) do local hl = math.sqrt(math.max(.01, rc * rc - (zz + .02) ^ 2)) - .03; B(m, cf, -hl, hl, H - .14, H - .13, zz - .015, zz + .015, dark(wc, .35), M.Wood) end
	CY(m, cf, "y", rc * .45, H - .14, 0, .05, .2, dark(wc, .25), M.Wood)
	-- yan tapa (ust yarinin bir citasinda, gobege yakin; cita dis yuzune dik)
	do
		local midR, midY = (Rh + Rb) / 2, (H + hh) / 2
		CY(m, cf * CF(midR, midY, 0) * ANG(0, 0, alpha), "x", 0, -.38 * Ls, 0, .05, .22, dark(wc, .3), M.Wood)
	end
	return m, { R = Rb + .06, H = H }
end

-- -------------------------------------------------------------------------------- SOFRA / SERVIS EKIPMANI
local ENAMEL = { rgb(236, 236, 230), rgb(60, 104, 160), rgb(176, 48, 40), rgb(70, 120, 88) }
local function plateSet(m, cf, x, z, sd, k)
	-- emaye kamp tabagi (koyu kenar + acik ic) + yiyecek + kupa + catal/bicak
	local rim = ENAMEL[(k % 3) + 2]
	CY(m, cf, "y", x, 0, z, .04, 1.0, rim, M.Metal)
	CY(m, cf, "y", x, .04, z, .02, .84, ENAMEL[1], M.Metal)
	local y = .06
	local f = k % 4
	if f == 0 then
		-- sosis (2) + fasulye
		for _, dz in ipairs({ -.12, .12 }) do CY(m, cf, "x", x - .3, y + .07, z + dz, .44, .14, rgb(150, 72, 44), M.SmoothPlastic) end
		CY(m, cf, "y", x + .28, y, z, .06, .24, rgb(176, 86, 40), M.Sand)
	elseif f == 1 then
		-- misir (yaprakli)
		CY(m, cf, "x", x - .3, y + .1, z, .6, .2, rgb(238, 196, 70), M.Pebble)
		mk(V(.08, .03, .36), cf * CF(x - .14, y + .015, z + .26) * ANG(0, .5, 0), rgb(120, 150, 70), M.Grass, nil, m)
	elseif f == 2 then
		-- yumurta + iki dilim kizarmis ekmek
		CY(m, cf, "y", x - .14, y, z, .03, .38, rgb(248, 246, 236), M.SmoothPlastic)
		CY(m, cf, "y", x - .14, y + .03, z, .04, .14, rgb(246, 180, 40), M.SmoothPlastic)
		B(m, cf, x + .06, x + .36, y, y + .06, z - .17, z + .13, rgb(206, 150, 82), M.Sand)
		B(m, cf, x + .1, x + .32, y + .06, y + .08, z - .13, z + .09, rgb(226, 182, 110), M.Sand)
	else
		-- patates + izgara tavuk butu
		BALL(m, cf, x - .14, y + .13, z + .08, .26, rgb(150, 110, 66), M.Sand)
		CY(m, cf, "x", x + .02, y + .09, z - .1, .34, .18, rgb(176, 104, 52), M.SmoothPlastic)
	end
	-- emaye kupa (govde + agiz kenari + sivi yuzeyi + kulp)
	local mx, mz = x + .82, z - .22 * sd
	local mc = ENAMEL[((k + 1) % 4) + 1]
	CY(m, cf, "y", mx, 0, mz, .4, .32, mc, M.Metal)
	CY(m, cf, "y", mx, .4, mz, .015, .28, (k % 2 == 0) and rgb(60, 36, 20) or rgb(230, 200, 120), M.Glass)
	B(m, cf, mx - .03, mx + .03, .1, .14, mz + .16, mz + .26, mc, M.Metal)
	B(m, cf, mx - .03, mx + .03, .3, .34, mz + .16, mz + .26, mc, M.Metal)
	B(m, cf, mx - .03, mx + .03, .1, .34, mz + .26, mz + .3, mc, M.Metal)
	-- catal (sap + bas + 3 dis) ve bicak (ahsap sap + celik agiz), tabagin iki yaninda
	local fz = z
	local fx = x - .62
	B(m, cf, fx - .03, fx + .03, 0, .02, fz - .1 * sd - .22, fz - .1 * sd + .12, rgb(190, 194, 200), M.Metal)
	B(m, cf, fx - .07, fx + .07, 0, .02, fz - .1 * sd + .12, fz - .1 * sd + .2, rgb(190, 194, 200), M.Metal)
	for _, dx in ipairs({ -.055, 0, .055 }) do B(m, cf, fx + dx - .014, fx + dx + .014, 0, .02, fz - .1 * sd + .2, fz - .1 * sd + .34, rgb(190, 194, 200), M.Metal) end
	local kx = x + .58
	B(m, cf, kx - .035, kx + .035, 0, .04, fz - .3, fz - .02, rgb(110, 74, 44), M.Wood)
	B(m, cf, kx - .025, kx + .025, 0, .02, fz - .02, fz + .34, rgb(206, 210, 216), M.Metal)
end
local function bowl(m, cf, x, z, d, h, col, mat)
	-- kase: taban + egik dis duvar (kisa genis silindir ust uste: daralan dip)
	CY(m, cf, "y", x, 0, z, h * .35, d * .6, col, mat)
	CY(m, cf, "y", x, h * .35, z, h * .65, d, col, mat)
	return h
end
local function fruitPile(m, cf, x, y, z, rr, cols, d, n, seed)
	local r = lcg(seed)
	local pos = { { 0, 0 } }
	for k = 0, 5 do table.insert(pos, { math.cos(k * PI / 3) * d, math.sin(k * PI / 3) * d }) end
	for i = 1, math.min(n, #pos) do
		local q = pos[i]
		BALL(m, cf, x + q[1], y + d / 2, z + q[2], d, cols[irand(r, 1, #cols)], M.SmoothPlastic)
		if r() < .5 then CY(m, cf, "y", x + q[1], y + d, z + q[2], .06, .03, rgb(86, 60, 34), M.Wood) end
	end
	-- ust kat (uc meyvenin cukuruna oturur)
	for k = 0, 2 do
		local a = k * 2 * PI / 3 + PI / 6
		local cx, cz = math.cos(a) * d * .577, math.sin(a) * d * .577
		BALL(m, cf, x + cx, y + d / 2 + d * .8165, z + cz, d, cols[irand(r, 1, #cols)], M.SmoothPlastic)
	end
end
-- sofra (uzun masa ustu). cf: masa ustu yuzeyi (y=0), masa x ekseni boyunca [x0, x1], derinlik TD
function OBJ.FoodTable(m, cf, x0, x1, TD)
	local TL = x1 - x0
	local nset = math.floor(TL / 3.4)
	for i = 0, nset - 1 do
		local x = x0 + 1.7 + i * 3.4
		for _, sd in ipairs({ -1, 1 }) do plateSet(m, cf, x, sd * 1.45, sd, i * 2 + (sd > 0 and 1 or 0)) end
		-- orta hat: donusumlu servis parcalari
		local kind = i % 6
		if kind == 0 then
			-- ekmek tahtasi + somun + kesilmis dilimler + ekmek bicagi
			B(m, cf, x - .55, x + .55, 0, .07, -.36, .36, rgb(176, 128, 78), M.Wood)
			B(m, cf, x + .55, x + .8, 0, .07, -.1, .1, rgb(176, 128, 78), M.Wood)
			CY(m, cf, "x", x - .45, .07 + .2, -.04, .62, .4, rgb(196, 132, 62), M.Sand)
			for k = 0, 1 do CY(m, cf, "x", x + .21 + k * .1, .07 + .2, -.04, .06, .38, rgb(236, 206, 150), M.Sand) end
			B(m, cf, x - .5, x + .4, .07, .1, .2, .28, rgb(206, 210, 216), M.Metal)
		elseif kind == 1 then
			-- ahsap meyve kasesi (elma + portakal yigini)
			local h = bowl(m, cf, x, 0, 1.15, .32, rgb(150, 98, 56), M.Wood)
			fruitPile(m, cf, x, h, 0, .55, { rgb(190, 36, 34), rgb(220, 120, 30), rgb(170, 200, 70), rgb(200, 50, 40) }, .27, 7, 700 + i)
		elseif kind == 2 then
			-- emaye cayd anlik (govde, kapak, tepe topuzu, egik agiz, kulp)
			local c = rgb(54, 96, 150)
			CY(m, cf, "y", x, 0, 0, .62, .56, c, M.Metal)
			CY(m, cf, "y", x, .62, 0, .07, .44, c, M.Metal)
			BALL(m, cf, x, .69 + .06, 0, .12, rgb(30, 30, 34), M.Metal)
			mk(V(.12, .3, .1), cf * CF(x - .41, .45, 0) * ANG(0, 0, .5), c, M.Metal, nil, m)
			B(m, cf, x + .28, x + .36, .14, .2, -.04, .04, rgb(30, 30, 34), M.Metal)
			B(m, cf, x + .28, x + .36, .48, .54, -.04, .04, rgb(30, 30, 34), M.Metal)
			B(m, cf, x + .36, x + .42, .14, .54, -.04, .04, rgb(30, 30, 34), M.Metal)
		elseif kind == 3 then
			-- limonata surahisi (sivi dolu alt + bos ust cam) + kulp + iki limon dilimi tahtada
			CY(m, cf, "y", x, 0, 0, .52, .6, rgb(250, 226, 110), M.Glass, { tr = .35 })
			CY(m, cf, "y", x, .52, 0, .24, .6, rgb(230, 240, 244), M.Glass, { tr = .7 })
			B(m, cf, x + .3, x + .36, .14, .66, -.04, .04, rgb(230, 240, 244), M.Glass, { tr = .5 })
			for k = 0, 1 do CY(m, cf, "y", x - .74 + k * .26, 0, .1, .04, .24, rgb(244, 220, 70), M.SmoothPlastic) end
		elseif kind == 4 then
			-- salata kasesi (yesillik + domatesler)
			local h = bowl(m, cf, x, 0, 1.1, .34, rgb(236, 236, 230), M.Metal)
			for k = 0, 5 do
				local a = k * PI / 3
				mk(V(.2, .04, .14), cf * CF(x + math.cos(a) * .3, h + .02, math.sin(a) * .3) * ANG(0, -a + PI / 2, 0), (k % 2 == 0) and rgb(90, 150, 60) or rgb(120, 176, 70), M.Grass, nil, m)
			end
			for k = 0, 2 do BALL(m, cf, x + math.cos(k * 2.1) * .22, h + .04 + .07, math.sin(k * 2.1) * .22, .14, rgb(210, 50, 40), M.SmoothPlastic) end
		else
			-- misir tabagi (oval servis tabagi + 4 misir) + sos siseleri + tuz/biber
			B(m, cf, x - .7, x + .7, 0, .05, -.4, .4, rgb(236, 236, 230), M.Metal)
			for k = 0, 3 do CY(m, cf, "x", x - .4, .05 + .1, -.27 + k * .18, .8, .18, rgb(238, 196, 70), M.Pebble) end
			for k, c in ipairs({ rgb(186, 30, 28), rgb(226, 182, 40) }) do
				local bx = x + 1.05 + (k - 1) * .26
				CY(m, cf, "y", bx, 0, -.15, .5, .2, c, M.SmoothPlastic)
				CY(m, cf, "y", bx, .5, -.15, .12, .1, c:Lerp(Color3.new(1, 1, 1), .2), M.SmoothPlastic)
			end
			CY(m, cf, "y", x + 1.12, 0, .22, .22, .12, rgb(240, 240, 236), M.Glass)
			CY(m, cf, "y", x + 1.12, .22, .22, .05, .12, rgb(190, 194, 200), M.Metal)
			CY(m, cf, "y", x + 1.32, 0, .22, .22, .12, rgb(40, 40, 44), M.Glass)
			CY(m, cf, "y", x + 1.32, .22, .22, .05, .12, rgb(190, 194, 200), M.Metal)
		end
	end
	-- masa fenerleri (iki adet, kisa kare fener)
	for _, i in ipairs({ 1, 3 }) do
		if i < nset - 1 then OBJ.LanternBox(m, cf * CF(x0 + 1.7 + i * 3.4 + 1.7, 0, 0), .42, false) end
	end
end
-- servis tezgahi ustu: tepsiler (sosis / misir / folyolu patates / pankek), maşa-kasik, buyuk tencere + kepce,
-- tabak yigini, kupa yigini, pecete kutusu, su bidonu (musluklu), ekmek sepeti
function OBJ.ServeCounter(m, cf, cz0, cz1, cw)
	-- cf: tezgah ustu yuzeyi merkezi; tezgah z boyunca [cz0, cz1], genislik cw (x)
	local trays = { -4.2, -1.4, 1.4 }
	for k, zc in ipairs(trays) do
		B(m, cf, -cw / 2 + .3, cw / 2 - .3, 0, .06, zc - 1.1, zc + 1.1, rgb(186, 190, 196), M.Metal)
		for _, sx in ipairs({ -1, 1 }) do B(m, cf, sx > 0 and cw / 2 - .38 or -cw / 2 + .3, sx > 0 and cw / 2 - .3 or -cw / 2 + .38, .06, .22, zc - 1.1, zc + 1.1, rgb(170, 174, 180), M.Metal) end
		for _, sz in ipairs({ -1, 1 }) do B(m, cf, -cw / 2 + .38, cw / 2 - .38, .06, .22, sz > 0 and zc + 1.02 or zc - 1.1, sz > 0 and zc + 1.1 or zc - 1.02, rgb(170, 174, 180), M.Metal) end
		local iw = cw - .76 - .1
		if k == 1 then
			for i = 0, 5 do CY(m, cf, "x", -iw / 2 + .02, .06 + .08, zc - .85 + i * .34, iw - .04, .16, rgb(160, 76, 46), M.SmoothPlastic) end
		elseif k == 2 then
			for i = 0, 4 do CY(m, cf, "x", -iw / 2 + .1, .06 + .1, zc - .8 + i * .4, iw - .2, .2, rgb(238, 196, 70), M.Pebble) end
		else
			for i = 0, 5 do
				local bx, bz = -.45 + (i % 3) * .45, zc - .45 + math.floor(i / 3) * .9
				BALL(m, cf, bx, .06 + .17, bz, .34, rgb(200, 202, 206), M.Foil)
			end
		end
		-- servis masasi / kasigi (tepsi kenarina dayali)
		B(m, cf, cw / 2 - .38, cw / 2 - .3, .22, .25, zc + .3, zc + .9, rgb(200, 204, 210), M.Metal)
	end
	-- pankek tabagi (ust uste ince silindirler + tereyagi)
	CY(m, cf, "y", 0, 0, 4.2, .05, 1.3, rgb(236, 236, 230), M.Metal)
	for i = 0, 5 do CY(m, cf, "y", 0, .05 + i * .07, 4.2, .07, .9 - i * .01, (i % 2 == 0) and rgb(214, 160, 86) or rgb(226, 176, 100), M.Sand) end
	B(m, cf, -.1, .1, .47, .55, 4.1, 4.3, rgb(250, 230, 140), M.SmoothPlastic)
	-- tabak yigini + kupa yigini + pecete kutusu
	for k = 0, 7 do CY(m, cf, "y", .6, k * .05, 5.7, .05, .9, (k % 2 == 0) and ENAMEL[1] or rgb(220, 220, 214), M.Metal) end
	for k = 0, 2 do CY(m, cf, "y", -.65, k * .4, 5.75, .4, .3, ENAMEL[(k % 3) + 2], M.Metal) end
	B(m, cf, -.25, .25, 0, .32, 6.3, 6.5, rgb(176, 128, 78), M.Wood)
	B(m, cf, -.2, .2, .32, .36, 6.33, 6.47, rgb(246, 244, 236), M.SmoothPlastic)
	return m
end
-- buyuk tencere (izgara / ates icin): govde + kenar + iki kulp + kapak + kepce
function OBJ.StewPot(m, cf, d, h)
	CY(m, cf, "y", 0, 0, 0, h, d, rgb(60, 62, 66), M.Metal)
	CY(m, cf, "y", 0, h, 0, .06, d + .08, rgb(80, 82, 88), M.Metal)
	CY(m, cf, "y", 0, h + .06, 0, .02, d - .1, rgb(150, 82, 40), M.Sand)
	for _, sx in ipairs({ -1, 1 }) do
		B(m, cf, sx > 0 and d / 2 or -d / 2 - .22, sx > 0 and d / 2 + .22 or -d / 2, h - .3, h - .22, -.25, .25, rgb(40, 40, 44), M.Metal)
	end
	-- kepce (sap tencere kenarina dayali, egik)
	local A0, B0 = cf * V(-d * .2, h + .08, 0), cf * V(d / 2 + .9, h + 1.0, 0)
	cylAB(m, A0 + (B0 - A0).Unit * .05, B0, .07, rgb(190, 194, 200), M.Metal)
end
-- urun kasalari icin dolgu tanimlari
OBJ.FILL = {
	apple = { d = .4, cols = { rgb(190, 36, 34), rgb(206, 52, 40), rgb(160, 30, 30), rgb(200, 70, 40) }, stem = true },
	orange = { d = .42, cols = { rgb(228, 128, 30), rgb(236, 146, 40), rgb(220, 112, 26) } },
	potato = { d = .44, cols = { rgb(150, 112, 70), rgb(136, 100, 62), rgb(162, 124, 80) }, mat = M.Sand },
	cabbage = { d = .6, cols = { rgb(120, 170, 80), rgb(140, 186, 96), rgb(104, 150, 68) }, mat = M.Grass },
}
-- -------------------------------------------------------------------------------- KRISTAL OLUSUMU (V4): sekizgen prizma (iki kare govde 45 derece
-- capraz) + iki capraz kose-kamali piramitten keskin 8 yuzlu tepe; ic cekirdek farkli tonda (neon yok); kayaya gomulu taban
local function crystal(m, base, w, L, col, core, tr, sub)
	local ph = w * 1.55
	-- kalin kok bolumu (tabanda genis sekizgen gobek, govdeye kademeyle daralir)
	local rw, rl = w * 1.45, L * .26
	mk(V(rw, rl, rw), base * CF(0, rl / 2, 0), col:Lerp(Color3.new(0, 0, 0), .08), M.Glass, { tr = tr - .04, ref = .1, name = "CrystalRoot" }, m)
	mk(V(rw * .92, rl - .06, rw * .92), base * CF(0, rl / 2, 0) * ANG(0, PI / 4, 0), col:Lerp(Color3.new(0, 0, 0), .04), M.Glass, { tr = tr - .04, ref = .1, name = "CrystalRoot" }, m)
	mk(V(w * 1.2, rl * .5, w * 1.2), base * CF(0, rl + rl * .25, 0) * ANG(0, PI / 8, 0), col, M.Glass, { tr = tr, ref = .12, name = "CrystalRoot" }, m)
	-- ana govde (iki capraz kare: sekiz yuz) + sivri 8 yuzlu tepe + ic cekirdek
	mk(V(w, L - rl * .5, w), base * CF(0, (L + rl * .5) / 2, 0), col, M.Glass, { tr = tr, ref = .12, name = "Crystal" }, m)
	mk(V(w * .9, L - rl * .5 - .08, w * .9), base * CF(0, (L + rl * .5) / 2, 0) * ANG(0, PI / 4, 0), col:Lerp(Color3.new(1, 1, 1), .12), M.Glass, { tr = tr, ref = .12, name = "Crystal" }, m)
	cwPyramid(m, base * CF(0, L, 0), w / 2, w / 2, ph, col, M.Glass, { tr = tr - .05, ref = .15, name = "CrystalTip" })
	cwPyramid(m, base * CF(0, L + .025, 0) * ANG(0, PI / 4, 0), w * .45, w * .45, ph * .97, col:Lerp(Color3.new(1, 1, 1), .2), M.Glass, { tr = tr - .05, ref = .15, name = "CrystalTip" })
	mk(V(w * .36, L * .9 - rl * .35, w * .36), base * CF(0, (L * .9 + rl * .35) / 2, 0), core, M.Glass, { tr = .12, name = "CrystalCore" }, m)
	-- ince kristal damarlari: govde yuzeyinde dikey parlak seritler (yuzeye teget)
	for q = 0, 1 do
		mk(V(w * .12, L * .7, .03), base * ANG(0, q * PI / 2, 0) * CF(0, L * .45, -w / 2 - .015), col:Lerp(Color3.new(1, 1, 1), .5), M.Glass, { tr = .2, name = "CrystalVein" }, m)
	end
	-- kokten yana cikan kucuk yavru kristaller
	if sub then
		for q = 0, 1 do
			local a = q * PI + .6
			local bw = w * .42
			local b2 = base * ANG(0, a, 0) * CF(0, rl * .35, -rw * .5) * ANG(-.75, 0, 0)
			local bl = L * .32
			mk(V(bw, bl, bw), b2 * CF(0, bl / 2, 0), col, M.Glass, { tr = tr, ref = .12, name = "Crystal" }, m)
			cwPyramid(m, b2 * CF(0, bl, 0), bw / 2, bw / 2, bw * 1.5, col, M.Glass, { tr = tr - .05, ref = .15, name = "CrystalTip" })
		end
	end
	return base * CF(0, L + ph, 0)
end
OBJ.Crystal = crystal
function OBJ.CrystalFormation(cf, par, s, pal, seed, n)
	local m = model("CrystalFormation", par)
	local r = lcg(seed)
	n = n or irand(r, 5, 8)
	-- taban: iki pahli kaya kutlesi (duvara gomulu gorunum)
	-- kristal ana kayasi: ust uste egik dikdortgen bloklar (kaya)
	for k, q in ipairs({ { 0, .25, .5, 4.4, 1.6, 3.6 }, { -.9, .6, 1.5, 2.8, 2.4, 2.2 }, { 1.1, .45, 1.3, 2.4, 1.8, 2.6 }, { .3, 1.2, 1.9, 2.6, 1.6, 1.8 } }) do
		mk(V(q[4] * s, q[5] * s, q[6] * s), cf * CF(q[1] * s, q[2] * s, q[3] * s) * ANG(r(-.18, .18), r(0, 6.28), r(-.18, .18)), ({ I.rockD, I.rockB, rgb(96, 92, 88), I.rockA })[k], M.Slate, { name = "CrystalRock" }, m)
	end
	local tips = {}
	for k = 1, n do
		local a = (k == 1) and 0 or (r(-1.1, 1.1) + PI)          -- odaya dogru yelpaze (yerel -Z one)
		local rr = (k == 1) and 0 or r(.7, 1.7) * s
		local L = ((k == 1) and r(4.6, 6.0) or r(2.2, 4.6)) * s
		local w = ((k == 1) and r(1.5, 1.85) or r(.75, 1.35)) * s
		local tilt = (k == 1) and r(.12, .25) or r(.3, .8)
		local base = cf * CF(math.sin(a) * rr, .7 * s, math.cos(a) * rr + .5 * s) * ANG(0, a, 0) * ANG(-tilt, 0, 0) * ANG(0, r(0, 1.5), 0)
		local col = pal[irand(r, 1, #pal)]
		local core = pal[1]:Lerp(Color3.new(1, 1, 1), .45)
		table.insert(tips, crystal(m, base, w, L, col, core, r(.22, .34), k <= 3))
	end
	local lp = m:FindFirstChild("Crystal")
	addLight(lp, nil, 20, .9, pal[2])
	-- yerde kopmus kucuk kristaller (yatik, ucu sivri)
	for k = 1, 4 do
		local a = PI - 1.2 + (k - .5) * .6 + r(-.08, .08)
		local rr = r(2.8, 3.6) * s
		local w = r(.22, .36) * s
		local L = r(.5, .9) * s
		local b = cf * CF(math.sin(a) * rr, w * .725 + .02, math.cos(a) * rr) * ANG(0, r(0, 6.28), 0) * ANG(0, 0, -PI / 2) * CF(0, -L / 2, 0)
		crystal(m, b, w, L, pal[irand(r, 1, #pal)], pal[1]:Lerp(Color3.new(1, 1, 1), .4), .25)
	end
	return m, tips
end

-- -------------------------------------------------------------------------------- MADEN ARABASI (V4, ters donmus: ustu asagi, tekerlekler havada)
-- dik halde yerel: x boy, y yukari, z en. Govde: konik kasa (yan duvarlar yamuk, uc duvarlar disa egik), yuvarlak agiz
-- citasi, dikey takviye kusaklari + percinler, alt sasi (U kirisler + traversler), dingil yataklari, iki dingil, 4 adet
-- flansli demiryolu tekerlegi (tabla + flans + gobek + gobek kapagi + 6 radyal kaburga), iki ucta cekme demiri + halka.
function OBJ.OverturnedCart(cf, par)
	local m = model("MineCartOverturned", par)
	local H, xb, xt, hw = 2.2, 1.65, 2.05, 1.1
	local t, lip = .12, .16
	local BODY, BAND, RIV, DARK = rgb(112, 74, 50), rgb(62, 60, 60), rgb(120, 116, 110), rgb(46, 44, 44)
	-- ters cevrilmis cerceve: agiz citalarinin ust yuzu zemine deger
	local base = cf * CF(0, H + lip, 0) * ANG(PI, 0, 0)
	local c = base
	-- taban plakasi
	B(m, c, -xb, xb, 0, t, -hw + t, hw - t, BODY, M.Corroded)
	-- uc duvarlar (disa egik duzlem plaka): alt kenar x=xb, ust kenar x=xt; yan duvarlarin arasinda
	local Lw = math.sqrt((xt - xb) ^ 2 + H * H)
	local ea = math.atan2(xt - xb, H)
	for _, sx in ipairs({ -1, 1 }) do
		local mid = V(sx * (xb + xt) / 2, H / 2, 0)
		local f = c * CF(mid) * ANG(0, 0, -sx * ea) * CF(-sx * t / 2, 0, 0)
		mk(V(t, Lw, 2 * (hw - t)), f, BODY, M.Corroded, nil, m)
	end
	-- yan duvarlar (yamuk profil, dikey): uc duvarlarin dis yuzu cizgisine kadar
	for _, sz in ipairs({ -1, 1 }) do
		local zc = sz * (hw - t / 2)
		local fz = c * CF(0, 0, zc)
		local P = { V2(-xb, 0), V2(xb, 0), V2(xt, H), V2(-xt, H) }
		-- yamuk = orta dikdortgen + iki dik ucgen
		B(m, fz, -xb, xb, 0, H, -t / 2, t / 2, BODY, M.Corroded)
		TRI(m, fz, xb, H, xt - xb, -H, -t / 2, t / 2, BODY, M.Corroded)
		TRI(m, fz, -xb, H, -(xt - xb), -H, -t / 2, t / 2, BODY, M.Corroded)
		-- dikey takviye kusaklari (yan yuz disinda) + percinler
		for _, x in ipairs({ -1.1, 0, 1.1 }) do
			local zo = sz > 0 and hw or -hw - .05
			B(m, c, x - .13, x + .13, .05, H - .05, zo, zo + .05, BAND, M.Metal)
			for _, yy in ipairs({ .35, 1.1, 1.85 }) do
				CY(m, c, "z", x, yy, sz > 0 and hw + .05 or -hw - .05 - .04, .04, .11, RIV, M.Metal)
			end
		end
		-- ust yatay kusak
		B(m, c, -xt + .25, xt - .25, H - .34, H - .14, sz > 0 and hw or -hw - .085, sz > 0 and hw + .085 or -hw, BAND, M.Metal)
	end
	-- agiz citalari (yuvarlak demir dudak): yan + uc kenarlar ayni ust kotta
	for _, sz in ipairs({ -1, 1 }) do
		CY(m, c, "x", -xt, H + lip / 2, sz * (hw - lip / 2), 2 * xt, lip, DARK, M.Metal)
	end
	for _, sx in ipairs({ -1, 1 }) do
		CY(m, c, "z", sx * (xt - lip / 2 - .01), H + lip / 2, -hw + lip, 2 * hw - 2 * lip, lip, DARK, M.Metal)
	end
	-- alt sasi: iki boyuna U kiris + iki travers
	for _, z in ipairs({ -.7, .7 }) do
		B(m, c, -1.92, 1.92, -.28, 0, z - .14, z + .14, DARK, M.Metal)
		B(m, c, -1.92, 1.92, -.32, -.28, z - .2, z + .2, DARK, M.Metal)
	end
	for _, x in ipairs({ -1.8, 1.8 }) do B(m, c, x - .12, x + .12, -.28, 0, -.56, .56, DARK, M.Metal) end
	-- dingiller + yataklar + tekerlekler
	local wr, ax = .55, .1
	local yc = -.32 - .22 - .1
	for _, x in ipairs({ -1.15, 1.15 }) do
		CY(m, c, "z", x, yc, -1.2, 2.4, 2 * ax, IRONL, M.Metal)
		for _, z in ipairs({ -.7, .7 }) do
			-- yatak kutusu: alttan dingile degen, ustten kirise
			B(m, c, x - .22, x + .22, yc + ax, -.32, z - .17, z + .17, BAND, M.Metal)
			CY(m, c, "z", x, (yc + ax - .32) / 2, z + .17, .04, .1, RIV, M.Metal)
		end
		for _, sz in ipairs({ -1, 1 }) do
			local z0 = sz > 0 and 1.2 or -1.2
			-- flans (ic taraf, buyuk cap) -> tabla (ray yuzeyi) -> gobek -> kapak
			local fl, tr, hb = .07, .24, .16
			CY(m, c, "z", x, yc, sz > 0 and z0 or z0 - fl, fl, 2 * wr + .22, DARK, M.Metal)
			local zt = sz > 0 and (z0 + fl) or (z0 - fl - tr)
			local wheel = CY(m, c, "z", x, yc, zt, tr, 2 * wr, rgb(70, 66, 62), M.Metal)
			local zo = sz > 0 and (zt + tr) or zt
			-- 6 radyal kaburga (dis yuzde)
			for q = 0, 5 do
				local a = q * PI / 3
				local fr = c * CF(x, yc, 0) * ANG(0, 0, a)
				B(m, fr, .17, wr - .07, -.045, .045, sz > 0 and zo or zo - .04, sz > 0 and zo + .04 or zo, BAND, M.Metal)
			end
			CY(m, c, "z", x, yc, sz > 0 and zo or zo - hb, hb, .34, BAND, M.Metal)
			CY(m, c, "z", x, yc, sz > 0 and zo + hb or zo - hb - .05, .05, .2, RIV, M.Metal)
		end
	end
	-- uc tampon kirisleri + cekme demirleri + kanca
	for _, sx in ipairs({ -1, 1 }) do
		B(m, c, sx > 0 and 1.92 or -2.04, sx > 0 and 2.04 or -1.92, -.3, 0, -.86, .86, DARK, M.Metal)
		B(m, c, sx > 0 and 2.04 or -2.44, sx > 0 and 2.44 or -2.04, -.22, -.06, -.1, .1, DARK, M.Metal)
		B(m, c, sx > 0 and 2.44 or -2.52, sx > 0 and 2.52 or -2.44, -.36, .08, -.06, .06, DARK, M.Metal)
		for _, z in ipairs({ -.55, .55 }) do CY(m, c, "x", sx > 0 and 2.04 or -2.08, -.15, z, .04, .1, RIV, M.Metal) end
	end
	return m
end

-- -------------------------------------------------------------------------------- PIKNIK MASASI (A ayakli: egik bacaklar, ust kusak, bank kusagi,
-- orta kiris, aralikli ust ve bank tahtalari, civatalar)
function OBJ.PicnicTable(cf, par, o)
	o = o or {}
	local m = model("PicnicTable", par)
	local r = lcg(o.seed or 5)
	local TOP, BEN = 2.9, 1.7
	local legC, brd = rgb(120, 86, 56), I.plank
	for _, sx in ipairs({ -1, 1 }) do
		local xe = sx * 2.6
		-- ust kusak (ic taraf) + bank kusagi (dis taraf); bacaklar arada
		B(m, cf, sx > 0 and xe - .45 or xe + .15, sx > 0 and xe - .15 or xe + .45, TOP - .28, TOP, -1.45, 1.45, legC, M.Wood)
		B(m, cf, sx > 0 and xe + .15 or xe - .45, sx > 0 and xe + .45 or xe - .15, BEN - .3, BEN, -2.75, 2.75, legC, M.Wood)
		for _, sz in ipairs({ -1, 1 }) do
			local zb, zt = sz * 2.05, sz * .55
			local w = .32
			local a = math.atan2(zb - zt, TOP)
			local L = (TOP - w * math.abs(math.sin(a))) / math.cos(a)
			mk(V(.3, L, w), cf * CF(xe, TOP / 2, (zb + zt) / 2) * ANG(-a, 0, 0), legC, M.Wood, nil, m)
			-- civatalar (bank kusaginin dis yuzunde, bacak hizasinda)
			local zc = zb + (zt - zb) * ((BEN - .15) / TOP)
			CY(m, cf, "x", sx > 0 and xe + .45 or xe - .49, BEN - .15, zc, .04, .12, rgb(60, 60, 64), M.Metal)
		end
	end
	-- orta kiris (ust kusaklar arasinda)
	B(m, cf, -2.15, 2.15, TOP - .58, TOP - .28, -.15, .15, legC, M.Wood)
	-- ust tahtalar (5, aralikli) + bank tahtalari (iki yanda 2'ser)
	local nb, gap = 5, .05
	local bw = (3.0 - gap * (nb - 1)) / nb
	for j = 0, nb - 1 do
		local z0 = -1.5 + j * (bw + gap)
		B(m, cf, -3.4, 3.4, TOP, TOP + .24, z0, z0 + bw, brd:Lerp(WOODS[irand(r, 1, #WOODS)], .5), M.WoodPlanks)
	end
	for _, sz in ipairs({ -1, 1 }) do
		for j = 0, 1 do
			local z0 = sz * 1.55 + (sz > 0 and 0 or -1.1) + j * .57
			B(m, cf, -3.4, 3.4, BEN, BEN + .22, z0, z0 + .52, brd:Lerp(WOODS[irand(r, 1, #WOODS)], .5), M.WoodPlanks)
		end
	end
	if o.set then
		plateSet(m, cf * CF(0, TOP + .24, 0), -1.2, .8, 1, o.seed or 1)
		plateSet(m, cf * CF(0, TOP + .24, 0), 1.4, -.8, -1, (o.seed or 1) + 1)
	end
	return m
end

-- -------------------------------------------------------------------------------- TAS MANGAL (tek tek tas siralari + harc derzleri, demir izgara,
-- kor tablasi, izgarada sosis ve misir, tas baca, yan rafta tencere, asili maşa ve spatula)
function OBJ.Grill(cf, par)
	local m = model("StoneGrill", par)
	local r = lcg(808)
	local Wd, Dd, Hh = 6, 2.8, 2.8
	local MORTAR = rgb(92, 88, 82)
	local SC = { rgb(140, 134, 124), rgb(122, 118, 110), rgb(154, 146, 132), rgb(112, 108, 102), rgb(132, 124, 112) }
	-- harc govde (koyu, derzlerden gorunur)
	B(m, cf, -Wd / 2 + .18, Wd / 2 - .18, 0, Hh, -Dd / 2 + .18, Dd / 2 - .18, MORTAR, M.Concrete)
	local rows = 4
	local rh = Hh / rows
	for row = 0, rows - 1 do
		local y0, y1 = row * rh + .02, (row + 1) * rh - .02
		local off = (row % 2 == 0) and 0 or .45
		-- uzun yuzler (z = +-)
		for _, sz in ipairs({ -1, 1 }) do
			local x = -Wd / 2
			local first = true
			while x < Wd / 2 - .05 do
				local w = first and (.9 - off + .01) or r(.75, 1.0)
				first = false
				local x1 = math.min(x + w, Wd / 2)
				if Wd / 2 - x1 < .3 then x1 = Wd / 2 end
				B(m, cf, x + .02, x1 - .02, y0, y1, sz > 0 and Dd / 2 - .18 or -Dd / 2, sz > 0 and Dd / 2 or -Dd / 2 + .18, SC[irand(r, 1, #SC)], M.Slate)
				x = x1
			end
		end
		-- kisa yuzler (x = +-), kose taslari tam boy
		for _, sx in ipairs({ -1, 1 }) do
			local z = -Dd / 2 + .18
			while z < Dd / 2 - .18 - .05 do
				local w = r(.7, .95)
				local z1 = math.min(z + w, Dd / 2 - .18)
				if Dd / 2 - .18 - z1 < .3 then z1 = Dd / 2 - .18 end
				B(m, cf, sx > 0 and Wd / 2 - .18 or -Wd / 2, sx > 0 and Wd / 2 or -Wd / 2 + .18, y0, y1, z + .02, z1 - .02, SC[irand(r, 1, #SC)], M.Slate)
				z = z1
			end
		end
	end
	-- ust tas plaka + kor tablasi (koyu demir) + korlar (koyu kirmizi, neon yok) + izgara cubuklari
	B(m, cf, -Wd / 2 - .1, Wd / 2 + .1, Hh, Hh + .26, -Dd / 2 - .1, Dd / 2 + .1, rgb(108, 104, 98), M.Slate)
	B(m, cf, -1.9, 1.9, Hh + .26, Hh + .36, -1.0, 1.0, rgb(40, 40, 44), M.Metal)
	for _, sz in ipairs({ -1, 1 }) do B(m, cf, -1.9, 1.9, Hh + .36, Hh + .7, sz > 0 and .92 or -1.0, sz > 0 and 1.0 or -.92, rgb(40, 40, 44), M.Metal) end
	for _, sx in ipairs({ -1, 1 }) do B(m, cf, sx > 0 and 1.82 or -1.9, sx > 0 and 1.9 or -1.82, Hh + .36, Hh + .7, -.92, .92, rgb(40, 40, 44), M.Metal) end
	for k = 1, 10 do
		local x, z = -1.45 + ((k - 1) % 5) * .72 + r(-.08, .08), ((k <= 5) and -.38 or .38) + r(-.06, .06)
		local s = r(.18, .3)
		mk(V(s * 1.3, s * .7, s), cf * CF(x, Hh + .38 + s * .35, z) * ANG(0, r(0, 3), 0), (k % 3 == 0) and rgb(150, 40, 20) or rgb(60, 36, 30), (k % 3 == 0) and M.Pebble or M.Slate, nil, m)
	end
	local ember = B(m, cf, -1.6, 1.6, Hh + .36, Hh + .38, -.8, .8, rgb(120, 36, 16), M.Pebble)
	addLight(ember, nil, 9, .7, rgb(255, 120, 60))
	for i = 0, 8 do
		local z = -.84 + i * .21
		B(m, cf, -1.82, 1.82, Hh + .7, Hh + .76, z - .03, z + .03, rgb(70, 70, 74), M.Metal)
	end
	-- izgarada sosisler + misirlar
	for i = 0, 4 do CY(m, cf, "x", -1.5, Hh + .76 + .08, -.63 + i * .21, .7, .15, rgb(150, 70, 42), M.SmoothPlastic) end
	for i = 0, 2 do CY(m, cf, "x", .2, Hh + .76 + .1, -.42 + i * .42, 1.2, .2, rgb(232, 190, 64), M.Pebble) end
	-- tas baca (bir uc)
	B(m, cf, -Wd / 2 - .1, -Wd / 2 + 1.1, Hh + .26, Hh + 4.6, .2, Dd / 2 + .1, rgb(118, 114, 106), M.Cobble)
	B(m, cf, -Wd / 2 - .2, -Wd / 2 + 1.2, Hh + 4.6, Hh + 4.85, .1, Dd / 2 + .2, rgb(96, 92, 88), M.Slate)
	-- yan raf: tencere (diger uc)
	OBJ.StewPot(m, cf * CF(2.68, Hh + .26, 0), 1.0, .7)
	-- asili maşa + spatula (baca yanindaki demir cubukta)
	B(m, cf, -Wd / 2 + 1.1, -Wd / 2 + 1.5, Hh + 3.2, Hh + 3.28, .9, .98, rgb(50, 50, 54), M.Metal)
	B(m, cf, -Wd / 2 + 1.3, -Wd / 2 + 1.36, Hh + 1.9, Hh + 3.2, .99, 1.02, rgb(180, 184, 190), M.Metal)
	B(m, cf, -Wd / 2 + 1.24, -Wd / 2 + 1.42, Hh + 1.6, Hh + 1.9, .99, 1.02, rgb(180, 184, 190), M.Metal)
	return m
end

-- -------------------------------------------------------------------------------- BAYRAK DIREGI (tas kaide + civatali demir taban, kademeli konik
-- direk + bilezikler, altin topuz, makara ipi + koc boynuzu, dalgali uc bantli bayrak)
function OBJ.Flagpole(cf, par)
	local m = model("Flagpole", par)
	B(m, cf, -1.6, 1.6, 0, .5, -1.6, 1.6, I.stoneD, M.Slate)
	B(m, cf, -1.25, 1.25, .5, 1.1, -1.25, 1.25, I.stone, M.Cobble)
	B(m, cf, -.7, .7, 1.1, 1.22, -.7, .7, rgb(56, 56, 60), M.Metal)
	for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do CY(m, cf, "y", sx * .52, 1.22, sz * .52, .08, .14, rgb(90, 90, 96), M.Metal) end end
	local segs = { { 1.22, 9, .56 }, { 9.2, 18, .46 }, { 18.2, 27.4, .36 } }
	for i, sg in ipairs(segs) do
		CY(m, cf, "y", 0, sg[1], 0, sg[2] - sg[1], sg[3], rgb(196, 200, 206), M.Metal)
		if i < #segs then CY(m, cf, "y", 0, sg[2], 0, .2, sg[3] + .06, rgb(150, 154, 160), M.Metal) end
	end
	CY(m, cf, "y", 0, 27.4, 0, .25, .5, rgb(150, 154, 160), M.Metal)
	BALL(m, cf, 0, 27.65 + .3, 0, .6, rgb(214, 172, 60), M.Metal)
	-- ip (direge paralel, ince) + koc boynuzu
	B(m, cf, .32, .38, 3.1, 27.4, -.03, .03, rgb(236, 230, 214), M.Fabric)
	B(m, cf, .28, .5, 3.0, 3.1, -.05, .05, rgb(70, 70, 74), M.Metal)
	-- bayrak: 4 dikey serit, sirayla +-14 derece kirik (dalga), her seritte uc yatay bant
	local cols = { rgb(54, 98, 64), rgb(232, 224, 198), rgb(54, 98, 64) }
	local x, z = .395, 0
	local sw, th, rc = 1.75, .06, .045
	for i = 0, 3 do
		local a = ((i % 2 == 0) and 1 or -1) * RAD(14)
		local dx, dz = math.cos(a), -math.sin(a)
		local s0 = (i == 0) and 0 or rc
		local s1 = (i == 3) and sw or (sw - rc)
		local fr = cf * CF(x + dx * (s0 + s1) / 2, 0, z + dz * (s0 + s1) / 2) * ANG(0, a, 0)
		local L = s1 - s0
		for b2, c in ipairs(cols) do
			local y1 = 27.2 - (b2 - 1) * 1.45
			B(m, fr, -L / 2, L / 2, y1 - 1.45, y1, -th / 2, th / 2, c, M.Fabric)
		end
		x, z = x + dx * sw, z + dz * sw
		-- dikis / bukum cizgisi (dikey ince silindir): iki serit buraya teget deger
		if i < 3 then CY(m, cf, "y", x, 27.2 - 4.35, z, 4.35, 2 * rc, cols[2]:Lerp(Color3.new(0, 0, 0), .1), M.Fabric) end
	end
	return m
end

end

do -- kapsam
-- =====================================================================================================
-- V5: KULUBE IC MEKANLARI (her kulube farkli tema ve olcu; R6 olcegi: masa 3.4, oturak 2.2, yatak 2.4, dolap 9)
--   1 YATAKHANE  : iki buyuk ranza, ayak sandiklari, uzun masa + banklar, raf, portmanto
--   2 MUTFAK     : dokum soba + baca borusu, tezgah + dolap kapaklari + legen, asili tencere rafi, yemek masasi + 4 sandalye,
--                  kiler raflari, cuvallar
--   3 SALON      : kanepe, iki berjer, sehpa, kitapliklar, satranc masasi, ayakli lamba, buyuk hali
--   4 KORUCU OFISI: calisma masasi + koltuk + telsiz, dosya dolaplari, pano, portatif yatak, ilk yardim dolabi
-- Hepsinde: panelli saklanma dolabi (gecilebilir kapak), tavan feneri, ocak yaninda duvar fenerleri, odun sepeti.
-- Yerel: kulube cercevesi (cf), doseme ustu Y = 1.2; ic duvar yuzleri +-(hw - 1.1), +-(hd - 1.1)
-- =====================================================================================================
local IRON = rgb(44, 44, 48)
local WD, WDD, WDL = rgb(150, 108, 70), rgb(112, 78, 50), rgb(176, 132, 88)
local Y = 1.2
local function Bx(m, f, x0, x1, y0, y1, z0, z1, col, mat, o) return B(m, f, x0, x1, Y + y0, Y + y1, z0, z1, col, mat or M.Wood, o) end

-- ---------------------------------------------------------------- PANELLI SAKLANMA DOLABI (f: yerel -Z one bakar; w x d x h)
local function wardrobe(m, f, w, d, h)
	local hw, t = w / 2, .25
	Bx(m, f, -hw, hw, 0, .4, -d / 2 + .1, d / 2, WDD)
	Bx(m, f, -hw, hw, h - .3, h, -d / 2, d / 2, WDD)
	Bx(m, f, -hw - .15, hw + .15, h, h + .25, -d / 2 - .15, d / 2 + .15, WD)
	Bx(m, f, -hw, -hw + t, .4, h - .3, -d / 2, d / 2, WD, M.WoodPlanks)
	Bx(m, f, hw - t, hw, .4, h - .3, -d / 2, d / 2, WD, M.WoodPlanks)
	Bx(m, f, -hw + t, hw - t, .4, h - .3, d / 2 - .2, d / 2, WDD, M.WoodPlanks)
	for _, q in ipairs({ { -hw + t, -.02 }, { .02, hw - t } }) do
		Bx(m, f, q[1], q[2], .4, h - .3, -d / 2, -d / 2 + .15, WD, M.WoodPlanks, { nc = true, name = "HideDoor" })
		local qa, qb = q[1] + .25, q[2] - .25
		for _, pr in ipairs({ { 1.0, h * .45 }, { h * .45 + .6, h - 1.0 } }) do
			Bx(m, f, qa, qb, pr[1], pr[1] + .14, -d / 2 - .06, -d / 2, WDD, nil, { nc = true })
			Bx(m, f, qa, qb, pr[2] - .14, pr[2], -d / 2 - .06, -d / 2, WDD, nil, { nc = true })
			Bx(m, f, qa, qa + .14, pr[1] + .14, pr[2] - .14, -d / 2 - .06, -d / 2, WDD, nil, { nc = true })
			Bx(m, f, qb - .14, qb, pr[1] + .14, pr[2] - .14, -d / 2 - .06, -d / 2, WDD, nil, { nc = true })
		end
		local hx = (q[1] < 0) and -.4 or .3
		Bx(m, f, hx, hx + .1, h * .45 - .4, h * .45 + .4, -d / 2 - .14, -d / 2 - .06, rgb(180, 150, 90), M.Metal, { nc = true })
	end
	-- ic: elbise cubugu + asili giysiler (noclip)
	Bx(m, f, -hw + t, hw - t, h - 1.6, h - 1.5, -.05, .05, rgb(90, 90, 96), M.Metal, { nc = true })
	for i, c in ipairs({ rgb(120, 52, 40), rgb(70, 86, 58), rgb(52, 84, 110) }) do
		local x = -hw + t + .5 + (i - 1) * (w - 2 * t - 1) / 2
		Bx(m, f, x - .35, x + .35, h - 4.6, h - 1.6, -.6, .6, c, M.Fabric, { nc = true })
	end
end
-- ---------------------------------------------------------------- MASA (kare ayak + etek + aralikli tahta ust)
local function table_(m, f, L, W, H, col)
	col = col or WD
	for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
		Bx(m, f, sx * (L / 2 - .35) - .22, sx * (L / 2 - .35) + .22, 0, H - .3, sz * (W / 2 - .35) - .22, sz * (W / 2 - .35) + .22, WDD)
	end end
	for _, sz in ipairs({ -1, 1 }) do Bx(m, f, -L / 2 + .57, L / 2 - .57, H - .8, H - .3, sz * (W / 2 - .35) - .1, sz * (W / 2 - .35) + .1, WDD) end
	for _, sx in ipairs({ -1, 1 }) do Bx(m, f, sx * (L / 2 - .35) - .1, sx * (L / 2 - .35) + .1, H - .8, H - .3, -W / 2 + .57, W / 2 - .57, WDD) end
	local n = math.max(3, math.floor(W / .8))
	local bw = (W + .3) / n
	for k = 0, n - 1 do
		local z = -W / 2 - .15 + k * bw
		Bx(m, f, -L / 2 - .15, L / 2 + .15, H - .3, H, z + .02, z + bw - .02, (k % 2 == 0) and col or col:Lerp(WDD, .3), M.WoodPlanks)
	end
	return H
end
-- ---------------------------------------------------------------- SANDALYE (oturak 2.2, cubuklu arkalik, yerel +Z arkalik)
local function chair(m, f, col)
	col = col or WD
	local s, hb = 1.9, 5.0
	for _, sx in ipairs({ -1, 1 }) do
		Bx(m, f, sx * (s / 2 - .2) - .14, sx * (s / 2 - .2) + .14, 0, 2.0, -s / 2 + .06, -s / 2 + .34, WDD)
		Bx(m, f, sx * (s / 2 - .2) - .14, sx * (s / 2 - .2) + .14, 0, hb, s / 2 - .34, s / 2 - .06, WDD)
	end
	Bx(m, f, -s / 2, s / 2, 2.0, 2.25, -s / 2, s / 2 - .4, col, M.WoodPlanks)
	Bx(m, f, -s / 2 + .34, s / 2 - .34, hb - .5, hb - .1, s / 2 - .3, s / 2 - .1, col)
	for k = 1, 3 do
		local x = -s / 2 + .34 + k * (s - .68) / 4
		Bx(m, f, x - .07, x + .07, 2.25, hb - .5, s / 2 - .25, s / 2 - .15, col)
	end
	Bx(m, f, -s / 2 + .34, s / 2 - .34, .7, .85, -s / 2 + .13, -s / 2 + .27, WDD)
end
-- ---------------------------------------------------------------- BANK
local function bench(m, f, L)
	for _, sx in ipairs({ -1, 1 }) do Bx(m, f, sx * (L / 2 - .5) - .2, sx * (L / 2 - .5) + .2, 0, 1.95, -.55, .55, WDD) end
	Bx(m, f, -L / 2 + .7, L / 2 - .7, .6, .8, -.12, .12, WDD)
	Bx(m, f, -L / 2, L / 2, 1.95, 2.25, -.7, .7, WD, M.WoodPlanks)
end
-- ---------------------------------------------------------------- RAF / KITAPLIK (yerel -Z one; arka duvara dayali)
local function shelf(m, f, w, h, d, r, kind)
	local hw = w / 2
	for _, sx in ipairs({ -1, 1 }) do Bx(m, f, sx > 0 and hw - .2 or -hw, sx > 0 and hw or -hw + .2, 0, h, -d / 2, d / 2, WDD) end
	Bx(m, f, -hw + .2, hw - .2, 0, h, d / 2 - .12, d / 2, WD, M.WoodPlanks)
	local ns = math.floor(h / 1.9)
	for k = 0, ns do
		local y = .2 + k * (h - .45) / ns
		Bx(m, f, -hw + .2, hw - .2, y, y + .16, -d / 2, d / 2 - .12, WD)
		if k < ns then
			local x = -hw + .3
			local ytop = .2 + (k + 1) * (h - .45) / ns
			while x < hw - .55 do
				if kind == "jars" then
					local dd = r(.45, .6)
					if x + dd > hw - .3 then break end
					CY(m, f, "y", x + dd / 2, Y + y + .16, 0, r(.6, .9), dd, ({ rgb(190, 120, 60), rgb(150, 60, 50), rgb(220, 200, 140), rgb(120, 150, 90) })[irand(r, 1, 4)], M.Glass, { tr = .3 })
					x = x + dd + .12
				else
					local bw = r(.22, .4)
					if x + bw > hw - .3 then break end
					local bh = math.min(r(.9, 1.45), ytop - y - .3)
					Bx(m, f, x, x + bw, y + .16, y + .16 + bh, -d / 2 + .1, d / 2 - .2, ({ rgb(140, 50, 40), rgb(50, 80, 120), rgb(200, 176, 110), rgb(70, 100, 60), rgb(110, 70, 110), rgb(60, 60, 60) })[irand(r, 1, 6)], M.Fabric)
					x = x + bw + ((r() < .15) and .35 or .02)
				end
			end
		end
	end
end
-- ---------------------------------------------------------------- HALI (uc katman kenarli)
local function rug(m, f, w, d, cols)
	Bx(m, f, -w / 2, w / 2, 0, .03, -d / 2, d / 2, cols[1], M.Fabric)
	Bx(m, f, -w / 2 + .5, w / 2 - .5, .03, .05, -d / 2 + .5, d / 2 - .5, cols[2], M.Fabric)
	Bx(m, f, -w / 2 + 1.0, w / 2 - 1.0, .05, .07, -d / 2 + 1.0, d / 2 - 1.0, cols[3], M.Fabric)
end
-- ---------------------------------------------------------------- SANDIK
local function trunk(m, f, w, d, col)
	Bx(m, f, -w / 2, w / 2, 0, 1.6, -d / 2, d / 2, col or WDD, M.WoodPlanks)
	Bx(m, f, -w / 2 - .1, w / 2 + .1, 1.6, 1.95, -d / 2 - .1, d / 2 + .1, WD, M.WoodPlanks)
	for _, x in ipairs({ -w / 2 + .5, w / 2 - .5 }) do
		Bx(m, f, x - .1, x + .1, 0, 1.6, -d / 2 - .06, -d / 2, IRON, M.Metal)
		Bx(m, f, x - .1, x + .1, 1.6, 1.95, -d / 2 - .16, -d / 2 - .1, IRON, M.Metal)
	end
	Bx(m, f, -.18, .18, 1.15, 1.55, -d / 2 - .08, -d / 2, rgb(180, 150, 90), M.Metal)
end
-- ---------------------------------------------------------------- RANZA (buyuk; yerel: uzun kenar Z boyunca, merdiven +X yuzde)
local function bunk(m, f, W, L, quilt)
	local hw, hl = W / 2, L / 2
	for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
		local x0 = sx > 0 and hw - .5 or -hw
		local z0 = sz > 0 and hl - .5 or -hl
		Bx(m, f, x0, x0 + .5, 0, 8.8, z0, z0 + .5, WDD)
		Bx(m, f, x0 - .04, x0 + .54, 8.8, 9.0, z0 - .04, z0 + .54, WD)
	end end
	for li, yy in ipairs({ 1.3, 5.6 }) do
		Bx(m, f, -hw + .5, hw - .5, yy, yy + .4, -hl, -hl + .5, WDD)
		Bx(m, f, -hw + .5, hw - .5, yy, yy + .4, hl - .5, hl, WDD)
		Bx(m, f, -hw, -hw + .5, yy, yy + .4, -hl + .5, hl - .5, WDD)
		Bx(m, f, hw - .5, hw, yy, yy + .4, -hl + .5, hl - .5, WDD)
		for k = 0, 7 do
			local z = -hl + .5 + k * (L - 1) / 8
			Bx(m, f, -hw + .5, hw - .5, yy + .2, yy + .4, z + .05, z + (L - 1) / 8 - .05, WD, M.WoodPlanks)
		end
		local mx0, mx1, mz0, mz1 = -hw + .55, hw - .55, -hl + .55, hl - .55
		Bx(m, f, mx0, mx1, yy + .4, yy + 1.0, mz0, mz1, rgb(224, 216, 198), M.Fabric)
		local qz1 = mz1 - 2.2
		for a = 0, 2 do for b2 = 0, 3 do
			local x0 = mx0 + a * (mx1 - mx0) / 3
			local z0 = mz0 + b2 * (qz1 - mz0) / 4
			Bx(m, f, x0, x0 + (mx1 - mx0) / 3, yy + 1.0, yy + 1.08, z0, z0 + (qz1 - mz0) / 4, quilt[((a + b2 + li) % 3) + 1], M.Fabric)
		end end
		Bx(m, f, mx0, mx1, yy + 1.0, yy + 1.14, qz1, qz1 + .4, rgb(244, 240, 230), M.Fabric)
		Bx(m, f, mx0 + .35, mx1 - .35, yy + 1.0, yy + 1.5, mz1 - 1.6, mz1 - .3, rgb(246, 244, 238), M.Fabric)
		local hb = (li == 1) and 2.4 or 1.7
		Bx(m, f, -hw + .5, hw - .5, yy + .4 + hb - .28, yy + .4 + hb, hl - .45, hl - .1, WDD)
		for k = 0, 4 do
			local x = -hw + .8 + k * (W - 1.6) / 4
			Bx(m, f, x - .11, x + .11, yy + .4, yy + .4 + hb - .28, hl - .36, hl - .2, WD)
		end
	end
	-- ust kat korkulugu + merdiven (+X dis yuzde)
	Bx(m, f, hw - .45, hw - .2, 6.9, 7.2, -hl + 2.6, hl - .5, WDD)
	for _, z in ipairs({ -hl + 2.6, hl - .75 }) do Bx(m, f, hw - .45, hw - .2, 6.0, 6.9, z, z + .25, WDD) end
	for _, z in ipairs({ { -hl + .6, -hl + .8 }, { -hl + 1.9, -hl + 2.1 } }) do Bx(m, f, hw, hw + .25, 0, 6.9, z[1], z[2], WD) end
	for k = 1, 6 do Bx(m, f, hw, hw + .25, k * 1.0, k * 1.0 + .16, -hl + .8, -hl + 1.9, WD) end
end
-- ---------------------------------------------------------------- TEK KISILIK YATAK (yerel: bas +Z)
local function bed(m, f, W, L, cols)
	local hw, hl = W / 2, L / 2
	for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
		Bx(m, f, sx * hw - (sx > 0 and .4 or 0), sx * hw + (sx < 0 and .4 or 0), 0, sz > 0 and 4.4 or 2.6, sz * hl - (sz > 0 and .4 or 0), sz * hl + (sz < 0 and .4 or 0), WDD)
	end end
	for _, sx in ipairs({ -1, 1 }) do Bx(m, f, sx > 0 and hw - .4 or -hw, sx > 0 and hw or -hw + .4, .9, 1.5, -hl + .4, hl - .4, WD) end
	Bx(m, f, -hw + .4, hw - .4, 3.0, 4.2, hl - .3, hl - .1, WD, M.WoodPlanks)
	Bx(m, f, -hw + .4, hw - .4, 1.5, 2.3, -hl + .1, -hl + .3, WD, M.WoodPlanks)
	Bx(m, f, -hw + .4, hw - .4, 1.2, 1.5, -hl + .4, hl - .4, WDD, M.WoodPlanks)
	Bx(m, f, -hw + .45, hw - .45, 1.5, 2.2, -hl + .45, hl - .45, rgb(226, 218, 200), M.Fabric)
	Bx(m, f, -hw + .45, hw - .45, 2.2, 2.3, -hl + .45, hl - 2.2, cols[1], M.Fabric)
	Bx(m, f, -hw + .45, hw - .45, 2.2, 2.34, hl - 2.2, hl - 1.8, rgb(244, 240, 230), M.Fabric)
	Bx(m, f, -hw + .8, hw - .8, 2.2, 2.75, hl - 1.6, hl - .5, rgb(246, 244, 238), M.Fabric)
	Bx(m, f, -hw + .45, hw - .45, 2.3, 2.36, -hl + .8, -hl + 2.4, cols[2], M.Fabric)
end
-- ---------------------------------------------------------------- KANEPE / BERJER (yerel: arkalik +Z, oturma yonu -Z)
local function sofa(m, f, L, fab, fab2)
	local hl = L / 2
	Bx(m, f, -hl, hl, 0, .35, -1.7, 1.7, WDD)
	Bx(m, f, -hl, hl, .35, 1.4, -1.7, 1.7, fab, M.Fabric)
	Bx(m, f, -hl, hl, 1.4, 4.6, .9, 1.7, fab, M.Fabric)
	for _, sx in ipairs({ -1, 1 }) do Bx(m, f, sx > 0 and hl - .7 or -hl, sx > 0 and hl or -hl + .7, 1.4, 3.0, -1.7, .9, fab, M.Fabric) end
	local n = math.max(1, math.floor((L - 1.4) / 2.4))
	local cw = (L - 1.4) / n
	for k = 0, n - 1 do
		local x0 = -hl + .7 + k * cw
		Bx(m, f, x0 + .03, x0 + cw - .03, 1.4, 2.2, -1.65, .9, fab2, M.Fabric)
		Bx(m, f, x0 + .1, x0 + cw - .1, 2.2, 4.2, .5, .9, fab2, M.Fabric)
	end
end
-- ---------------------------------------------------------------- DUVAR FENERI (duvardan kol + kanca + fener; f: duvar noktasi, yerel -Z odaya)
local function sconce(m, f, y, light)
	Bx(m, f, -.2, .2, y - .2, y + .3, -.12, 0, IRON, M.Metal)
	Bx(m, f, -.05, .05, y, y + .12, -.9, -.12, IRON, M.Metal)
	Bx(m, f, -.04, .04, y - .25, y, -.9, -.82, IRON, M.Metal)
	OBJ.LanternBox(m, f * CF(0, Y + y - .25 - 2.2 * .42, -.86), .42, light)
end
-- ---------------------------------------------------------------- ODUN SEPETI (ocak yaninda)
local function woodBasket(m, f)
	Bx(m, f, -.7, .7, 0, .12, -.7, .7, rgb(150, 112, 70))
	for _, sz in ipairs({ -1, 1 }) do Bx(m, f, -.7, .7, .12, 1.1, sz > 0 and .6 or -.7, sz > 0 and .7 or -.6, rgb(150, 112, 70)) end
	for _, sx in ipairs({ -1, 1 }) do Bx(m, f, sx > 0 and .6 or -.7, sx > 0 and .7 or -.6, .12, 1.1, -.6, .6, rgb(150, 112, 70)) end
	for i = 0, 2 do CY(m, f, "z", -.4 + i * .4, Y + .12 + .2, -.55, 1.1, .4, (i % 2 == 0) and I.bark or I.barkL, M.Wood) end
	CY(m, f, "z", -.2, Y + .32 + .346, -.55, 1.1, .4, I.barkD, M.Wood)
	CY(m, f, "z", .2, Y + .32 + .346, -.55, 1.1, .4, I.bark, M.Wood)
end
-- ---------------------------------------------------------------- PORTMANTO + BOTLAR
local function coatRack(m, f)
	Bx(m, f, -.5, .5, 0, .15, -.5, .5, WDD)
	Bx(m, f, -.12, .12, .15, 6.6, -.12, .12, WDD)
	for _, sx in ipairs({ -1, 1 }) do Bx(m, f, sx > 0 and .12 or -.72, sx > 0 and .72 or -.12, 6.0, 6.15, -.07, .07, WDD) end
	Bx(m, f, -.62, -.12, 3.6, 6.0, .12, .52, rgb(110, 70, 46), M.Fabric)
	Bx(m, f, -.42, .42, 6.6, 6.68, -.42, .42, rgb(70, 54, 40), M.Fabric)
	Bx(m, f, -.2, .2, 6.68, 7.0, -.2, .2, rgb(70, 54, 40), M.Fabric)
	for i, x in ipairs({ .7, 1.3 }) do
		Bx(m, f, x, x + .48, 0, .32, -.55, .55, rgb(60, 42, 30), M.Fabric)
		Bx(m, f, x, x + .48, .32, 1.3, 0, .55, rgb(60, 42, 30), M.Fabric)
	end
end

-- ---------------------------------------------------------------- AYAKLI LAMBA (kademeli dokum ayak, tornali govde + bogumlar,
-- zincirli anahtar, catal (harp), duy + ampul, ici bos pileli kumas abajur + ust/alt seritler + orumcek, kablo + priz)
local function floorLamp(m, f, wallX)
	local BR1, BR2, BRD = rgb(168, 134, 74), rgb(196, 162, 96), rgb(112, 86, 46)
	local SH, SHI = rgb(236, 222, 186), rgb(250, 238, 210)
	-- ayak: alt plaka + kubbe + boyun halkasi + kece
	CY(m, f, "y", 0, Y, 0, .04, 1.5, rgb(60, 50, 40), M.Fabric)
	CY(m, f, "y", 0, Y + .04, 0, .12, 1.5, BRD, M.Metal)
	CY(m, f, "y", 0, Y + .16, 0, .1, 1.32, BR1, M.Metal)
	CY(m, f, "y", 0, Y + .26, 0, .1, 1.05, BR2, M.Metal)
	CY(m, f, "y", 0, Y + .36, 0, .08, .78, BR1, M.Metal)
	CY(m, f, "y", 0, Y + .44, 0, .16, .42, BRD, M.Metal)
	-- govde: uc parca + iki bogum + ince halkalar
	local y = Y + .6
	for k, q in ipairs({ { 1.6, .2 }, { 1.4, .18 }, { .8, .16 } }) do
		CY(m, f, "y", 0, y, 0, q[1], q[2], BR1, M.Metal)
		y = y + q[1]
		if k < 3 then
			CY(m, f, "y", 0, y, 0, .06, .3, BRD, M.Metal)
			CY(m, f, "y", 0, y + .06, 0, .2, .38, BR2, M.Metal)
			CY(m, f, "y", 0, y + .26, 0, .06, .3, BRD, M.Metal)
			y = y + .32
		end
	end
	-- anahtar kutusu + zincir + boncuk
	CY(m, f, "y", 0, y, 0, .32, .34, BR2, M.Metal)
	local ys = y + .32
	CY(m, f, "y", .13, y - .3, 0, .3, .03, BRD, M.Metal, { nc = true })
	BALL(m, f, .13, y - .34, 0, .08, BR2, M.Metal, { nc = true })
	-- catal (harp) eyerligi + iki kol + tepe
	B(m, f, -.5, .5, ys, ys + .08, -.06, .06, BRD, M.Metal)
	for _, sx in ipairs({ -1, 1 }) do B(m, f, sx * .46 - .03, sx * .46 + .03, ys + .08, ys + 1.15, -.03, .03, BRD, M.Metal) end
	local yt = ys + 1.15
	for _, sx in ipairs({ -1, 1 }) do
		cylAB(m, f * V(sx * .46, yt + .03, 0), f * V(sx * .09, yt + .2755, 0), .06, BRD, M.Metal)
	end
	-- duy + ampul
	CY(m, f, "y", 0, ys + .08, 0, .38, .3, BR2, M.Metal)
	CY(m, f, "y", 0, ys + .46, 0, .06, .34, BRD, M.Metal)
	local bulb = BALL(m, f, 0, ys + .52 + .24, 0, .48, rgb(255, 236, 190), M.Neon)
	addLight(bulb, nil, 16, .75, rgb(255, 222, 170))
	-- abajur: 16 panelli ici bos davul (ust .1 asagida); alt/ust seritler disarida; ic astar acik renk
	local R, n, t = 1.05, 16, .05
	local y0, y1 = ys - .2, ys + 1.28
	local sideIn = 2 * R * math.tan(PI / n)
	for i = 0, n - 1 do
		local a = (i + .5) * 2 * PI / n
		local pc = f * CF(math.sin(a) * (R + t / 2), (y0 + y1) / 2, math.cos(a) * (R + t / 2)) * ANG(0, a, 0)
		mk(V(sideIn - .004, y1 - y0, t), pc, (i % 2 == 0) and SH or SH:Lerp(rgb(200, 180, 140), .18), M.Fabric, { nc = true }, m)
		mk(V(sideIn * 1.02, .12, .04), pc * CF(0, -(y1 - y0) / 2 + .06, t / 2 + .02), rgb(150, 70, 50), M.Fabric, { nc = true }, m)
		mk(V(sideIn * 1.02, .12, .04), pc * CF(0, (y1 - y0) / 2 - .06, t / 2 + .02), rgb(150, 70, 50), M.Fabric, { nc = true }, m)
		mk(V(sideIn - .03, y1 - y0 - .3, .02), pc * CF(0, 0, -t / 2 - .01), SHI, M.Fabric, { nc = true }, m)
	end
	-- orumcek: tepe halkasi + 3 tel (abajur ust kenarina)
	CY(m, f, "y", 0, yt + .3, 0, .08, .24, BRD, M.Metal)
	BALL(m, f, 0, yt + .47, 0, .18, BR2, M.Metal)
	for k = 0, 2 do
		local a = k * 2 * PI / 3 + .3
		cylAB(m, f * V(math.sin(a) * .125, yt + .34, math.cos(a) * .125), f * V(math.sin(a) * (R - .025), y1 - .05, math.cos(a) * (R - .025)), .04, BRD, M.Metal, { nc = true })
	end
	-- kablo: ayaktan duvara (zeminde) + priz
	B(m, f, wallX + .06, -.75, Y, Y + .05, -.04, .04, rgb(40, 34, 30), M.Rubber, { nc = true })
	B(m, f, wallX, wallX + .06, Y + .6, Y + 1.0, -.16, .16, rgb(232, 226, 212), M.SmoothPlastic)
	B(m, f, wallX + .06, wallX + .14, Y + .66, Y + .8, -.06, .06, rgb(60, 54, 48), M.Plastic)
	B(m, f, wallX + .06, wallX + .1, Y + .05, Y + .66, -.04, .04, rgb(40, 34, 30), M.Rubber, { nc = true })
end
-- =====================================================================================================
function OBJ.CabinInteriorV5(cf, par, o)
	local m = model("CabinInterior", par)
	local W, D = o.w, o.d
	local hw, hd = W / 2, D / 2
	local xi, zi = hw - 1.1, hd - 1.1
	local r = lcg(o.seed or 3)
	local th = o.theme or 1
	local yb = o.yb or 12
	local function F(x, z, yaw, dy) return cf * CF(x, dy or 0, z) * ANG(0, yaw or 0, 0) end
	-- ortak: saklanma dolabi (sag duvar, arka koseye yakin; kapaklar -X'e bakar)
	local wd, wdp = 4.4, 3.2
	wardrobe(m, F(xi - wdp / 2 - .2, zi - wd / 2 - .5, PI / 2), wd, wdp, 9.2)
	-- ortak: tavan feneri + ocak yaninda iki duvar feneri + odun sepeti
	B(m, cf, -.04, .04, yb - 1.8, yb, -.04, .04, IRON, M.Metal)
	OBJ.LanternBox(m, cf * CF(0, yb - 1.8 - 2.2 * .8, 0), .8, true)
	for _, sx in ipairs({ -1, 1 }) do sconce(m, F(sx * 3.7, zi, 0), 6.4, sx > 0) end
	woodBasket(m, F(-3.4, zi - .85, 0))
	if th == 1 then
		-- YATAKHANE
		local Q = { { rgb(150, 48, 42), rgb(220, 200, 160), rgb(70, 96, 70) }, { rgb(52, 84, 124), rgb(226, 214, 186), rgb(160, 120, 60) } }
		bunk(m, F(-xi + 2.5, zi - 4.1, 0), 4.8, 8.0, Q[1])
		bunk(m, F(-xi + 2.5, -zi + 4.1, 0), 4.8, 8.0, Q[2])
		trunk(m, F(-xi + 6.4, zi - 1.6, -PI / 2), 2.6, 1.6)
		trunk(m, F(-xi + 6.4, -zi + 1.6, PI / 2), 2.6, 1.6, rgb(96, 64, 44))
		table_(m, F(xi - 6.6, -1.0, 0), 7.0, 3.6, 3.4)
		for _, sz in ipairs({ -1, 1 }) do bench(m, F(xi - 6.6, -1.0 + sz * 2.9, 0), 6.4) end
		OBJ.LanternBox(m, F(xi - 5.0, -1.0, 0) * CF(0, Y + 3.4, 0), .5, true)
		shelf(m, F(6.5, -zi + .75, PI), 3.6, 8.0, 1.5, r, "books")
		coatRack(m, F(-5.0, -zi + 1.0, 0))
		rug(m, F(-1.0, .5, 0), 7, 5.5, { rgb(150, 62, 46), rgb(200, 160, 110), rgb(110, 50, 40) })
	elseif th == 2 then
		-- MUTFAK: sol duvar boyunca tezgah, arka sol kosede soba
		local cz0, cz1 = -zi + 1.0, zi - 4.2
		local cd = 2.2
		Bx(m, cf, -xi, -xi + cd - .1, 0, 3.0, cz0, cz1, WDD)
		Bx(m, cf, -xi, -xi + cd, 3.0, 3.4, cz0 - .1, cz1 + .1, WDL, M.WoodPlanks)
		local nd = math.floor((cz1 - cz0) / 1.6)
		for k = 0, nd - 1 do
			local z0 = cz0 + k * (cz1 - cz0) / nd
			local z1 = z0 + (cz1 - cz0) / nd
			Bx(m, cf, -xi + cd - .1, -xi + cd, .3, 2.7, z0 + .06, z1 - .06, WD, M.WoodPlanks)
			Bx(m, cf, -xi + cd, -xi + cd + .08, 1.7, 1.9, (z0 + z1) / 2 - .05, (z0 + z1) / 2 + .05, rgb(180, 150, 90), M.Metal)
		end
		-- legen (tezgahta) + iki tabak + kesme tahtasi + kavanozlar
		Bx(m, cf, -xi + .3, -xi + 1.8, 3.4, 3.55, -1.2, .8, rgb(226, 230, 232), M.Marble)
		for _, q in ipairs({ { -xi + .3, -xi + .45, -1.2, .8 }, { -xi + 1.65, -xi + 1.8, -1.2, .8 }, { -xi + .45, -xi + 1.65, -1.2, -1.05 }, { -xi + .45, -xi + 1.65, .65, .8 } }) do
			Bx(m, cf, q[1], q[2], 3.55, 3.9, q[3], q[4], rgb(226, 230, 232), M.Marble)
		end
		Bx(m, cf, -xi + .45, -xi + 1.65, 3.55, 3.6, -1.05, .65, rgb(120, 170, 200), M.Glass, { tr = .3 })
		Bx(m, cf, -xi + .4, -xi + 1.6, 3.4, 3.48, 2.0, 3.6, rgb(176, 128, 78))
		CY(m, cf, "x", -xi + .6, Y + 3.48 + .22, 2.8, .8, .44, rgb(196, 132, 62), M.Sand)
		for k = 0, 2 do CY(m, cf, "y", -xi + .9, Y + 3.4, cz0 + .6 + k * .7, .8, .5, ({ rgb(190, 120, 60), rgb(150, 60, 50), rgb(220, 200, 140) })[k + 1], M.Glass, { tr = .35 }) end
		-- dokum soba (ayakli govde + kapak + ust plaka + baca borusu tavana)
		local sx0, sz0 = -xi + 1.7, zi - 1.9
		for _, ox in ipairs({ -1.0, 1.0 }) do for _, oz in ipairs({ -.8, .8 }) do Bx(m, cf, sx0 + ox - .15, sx0 + ox + .15, 0, .6, sz0 + oz - .15, sz0 + oz + .15, IRON, M.Metal) end end
		Bx(m, cf, sx0 - 1.2, sx0 + 1.2, .6, 2.9, sz0 - 1.0, sz0 + 1.0, rgb(40, 40, 44), M.Metal)
		Bx(m, cf, sx0 - 1.3, sx0 + 1.3, 2.9, 3.1, sz0 - 1.1, sz0 + 1.1, rgb(56, 56, 60), M.Metal)
		Bx(m, cf, sx0 + 1.2, sx0 + 1.28, 1.0, 2.4, sz0 - .6, sz0 + .6, rgb(56, 56, 60), M.Metal)
		Bx(m, cf, sx0 + 1.28, sx0 + 1.36, 1.6, 1.8, sz0 - .1, sz0 + .3, rgb(180, 150, 90), M.Metal)
		local glow = Bx(m, cf, sx0 + 1.2, sx0 + 1.21, .68, .88, sz0 - .4, sz0 + .4, rgb(255, 120, 40), M.Neon)
		addLight(glow, nil, 10, .6, rgb(255, 140, 60))
		CY(m, cf, "y", sx0, Y + 3.1, sz0, yb - Y - 3.1, .6, rgb(50, 50, 54), M.Metal)
		CY(m, cf, "y", sx0 - .8, Y + 3.1, sz0 + .1, .5, .8, rgb(70, 70, 74), M.Metal)
		-- asili tencere rafi (tavandan iki cubuk + yatay demir + kancalarda tencereler)
		local rx = -xi + 3.6
		for _, z in ipairs({ -2.5, 2.5 }) do Bx(m, cf, rx - .04, rx + .04, 8.6, yb - Y, z - .04, z + .04, IRON, M.Metal) end
		Bx(m, cf, rx - .06, rx + .06, 8.5, 8.6, -2.6, 2.6, IRON, M.Metal)
		for k, z in ipairs({ -1.9, -.6, .7, 1.9 }) do
			Bx(m, cf, rx - .02, rx + .02, 8.0, 8.5, z - .02, z + .02, IRON, M.Metal)
			CY(m, cf, "y", rx, Y + 8.0 - (.7 - k * .05), z, .7 - k * .05, .8 - k * .08, ({ rgb(160, 90, 50), rgb(60, 60, 64), rgb(150, 82, 44), rgb(70, 70, 74) })[k], M.Metal)
		end
		-- yemek masasi + 4 sandalye
		local tx, tz = 3.0, -1.5
		table_(m, F(tx, tz, 0, .07), 6.0, 3.8, 3.4)
		for _, q in ipairs({ { -1.2, -2.55, PI }, { 1.2, -2.55, PI }, { -1.2, 2.55, 0 }, { 1.2, 2.55, 0 } }) do chair(m, F(tx + q[1], tz + q[2], q[3], .07)) end
		-- kiler rafi (sag duvar onu) + cuvallar + iki kucuk fici
		shelf(m, F(xi - .75, -zi + 3.0, PI / 2), 3.6, 8.0, 1.5, r, "jars")
		for k, q in ipairs({ { -xi + 3.2, cz0 + .4 }, { -xi + 4.5, cz0 + .5 } }) do
			Bx(m, cf, q[1] - .55, q[1] + .55, 0, 1.2, q[2] - .42, q[2] + .42, rgb(170, 146, 104), M.Fabric)
			Bx(m, cf, q[1] - .36, q[1] + .36, 1.2, 1.42, q[2] - .27, q[2] + .27, rgb(158, 134, 94), M.Fabric)
		end
		OBJ.Barrel(F(xi - 2.0, -zi + 6.4, 0) * CF(0, Y, 0), m, { seed = 90 + (o.seed or 1), h = 2.8, rb = .9, rh = .8 })
		rug(m, F(tx, tz, 0), 8.5, 7.5, { rgb(60, 90, 70), rgb(200, 190, 150), rgb(70, 110, 80) })
	elseif th == 3 then
		-- SALON: ocaga bakan kanepe, iki berjer, sehpa, kitapliklar, satranc masasi, ayakli lamba
		rug(m, F(0, 3.0, 0), 12, 8.5, { rgb(110, 40, 36), rgb(196, 150, 96), rgb(140, 60, 44) })
		sofa(m, F(0, .4, PI, .07), 8.0, rgb(96, 60, 44), rgb(120, 76, 54))
		for _, sx in ipairs({ -1, 1 }) do sofa(m, F(sx * 6.2, 4.2, sx * PI / 2, .07), 3.4, rgb(70, 90, 70), rgb(90, 112, 86)) end
		table_(m, F(0, 4.4, 0, .07), 4.0, 2.2, 1.8, rgb(120, 80, 50))
		OBJ.LanternBox(m, F(1.0, 4.4, 0, .07) * CF(0, Y + 1.8, 0), .45, false)
		Bx(m, cf, -1.3, -.7, 1.87, 2.02, 3.8, 4.6, rgb(150, 50, 40), M.Fabric)
		Bx(m, cf, -.6, 0, 1.87, 1.99, 4.2, 5.0, rgb(50, 80, 120), M.Fabric)
		shelf(m, F(-xi + .75, zi - 4.0, -PI / 2), 4.4, 8.6, 1.5, r, "books")
		shelf(m, F(-xi + .75, -zi + 4.4, -PI / 2), 4.4, 8.6, 1.5, r, "books")
		-- satranc masasi (4x4 kareli ust) + iki tabure
		local cx, cz = xi - 3.4, -zi + 3.4
		table_(m, F(cx, cz, 0), 2.6, 2.6, 3.0, WDD)
		for a = 0, 3 do for b2 = 0, 3 do
			local x0, z0 = cx - 1.0 + a * .5, cz - 1.0 + b2 * .5
			Bx(m, cf, x0, x0 + .5, 3.0, 3.03, z0, z0 + .5, ((a + b2) % 2 == 0) and rgb(236, 226, 200) or rgb(60, 40, 30), M.Wood)
		end end
		for _, sz in ipairs({ -1, 1 }) do
			local zc = cz + sz * 2.4
			for _, ox in ipairs({ -.5, .5 }) do for _, oz in ipairs({ -.5, .5 }) do Bx(m, cf, cx + ox - .12, cx + ox + .12, 0, 2.0, zc + oz - .12, zc + oz + .12, WDD) end end
			Bx(m, cf, cx - .8, cx + .8, 2.0, 2.25, zc - .8, zc + .8, WD, M.WoodPlanks)
		end
		floorLamp(m, F(-xi + 2.6, 0, 0), -2.6)
		coatRack(m, F(-5.2, -zi + 1.0, 0))
	else
		-- KORUCU OFISI: calisma masasi + koltuk + telsiz + evrak; dosya dolaplari; pano; portatif yatak; ilk yardim dolabi
		local dx, dz = xi - 3.5, -zi + 3.0
		-- masa: iki cekmeceli govde (cekmeceler sandalyeye, +Z'ye bakar) + ust + arka modesty paneli
		for _, sx in ipairs({ -1, 1 }) do
			local x0 = dx + sx * 2.3
			Bx(m, cf, x0 - .8, x0 + .8, 0, .25, dz - 1.3, dz + 1.3, WDD)
			Bx(m, cf, x0 - .8, x0 + .8, .25, 3.1, dz - 1.4, dz + 1.4, WDD)
			for k = 0, 2 do
				local y0 = .4 + k * .9
				Bx(m, cf, x0 - .7, x0 + .7, y0, y0 + .8, dz + 1.4, dz + 1.48, WD, M.WoodPlanks)
				Bx(m, cf, x0 - .25, x0 + .25, y0 + .34, y0 + .48, dz + 1.48, dz + 1.56, rgb(180, 150, 90), M.Metal)
			end
		end
		Bx(m, cf, dx - 1.5, dx + 1.5, 1.2, 3.1, dz - 1.4, dz - 1.25, WD, M.WoodPlanks)
		Bx(m, cf, dx - 3.3, dx + 3.3, 3.1, 3.4, dz - 1.6, dz + 1.6, WDL, M.WoodPlanks)
		Bx(m, cf, dx - 3.3, dx + 3.3, 3.04, 3.1, dz + 1.45, dz + 1.6, WDD)
		-- telsiz (sahra tipi): metal kasa, on yuzu sandalyeye (+Z) bakar
		do
			local rx0, rx1, rz0, rz1 = dx + 1.0, dx + 2.9, dz - 1.35, dz - .15
			local OL, OLD, BLK = rgb(86, 94, 70), rgb(64, 70, 52), rgb(26, 28, 26)
			for _, q in ipairs({ { rx0 + .1, rx0 + .3 }, { rx1 - .3, rx1 - .1 } }) do
				Bx(m, cf, q[1], q[2], 3.4, 3.48, rz0 + .1, rz0 + .3, BLK, M.Rubber)
				Bx(m, cf, q[1], q[2], 3.4, 3.48, rz1 - .3, rz1 - .1, BLK, M.Rubber)
			end
			Bx(m, cf, rx0, rx1, 3.48, 4.5, rz0, rz1 - .12, OL, M.Metal)
			Bx(m, cf, rx0 - .05, rx1 + .05, 4.5, 4.58, rz0 - .05, rz1 - .07, OLD, M.Metal)
			-- on panel (cerceve) + hoparlor izgarasi + skala camı + ibre + uc dugme + iki anahtar
			Bx(m, cf, rx0, rx1, 3.48, 4.5, rz1 - .12, rz1 - .06, OLD, M.Metal)
			for k = 0, 5 do
				local yy = 3.62 + k * .12
				Bx(m, cf, rx0 + .12, rx0 + .8, yy, yy + .06, rz1 - .06, rz1 - .02, BLK, M.Metal)
			end
			Bx(m, cf, rx0 + 1.0, rx1 - .12, 4.08, 4.38, rz1 - .06, rz1 - .03, rgb(230, 214, 160), M.Glass, { tr = .1 })
			Bx(m, cf, rx0 + 1.45, rx0 + 1.48, 4.1, 4.36, rz1 - .03, rz1 - .01, rgb(190, 40, 30), M.SmoothPlastic)
			for k, x in ipairs({ rx0 + 1.15, rx0 + 1.5, rx0 + 1.85 }) do
				CY(m, cf, "z", x, Y + 3.82, rz1 - .06, .1, .2, BLK, M.Plastic)
				CY(m, cf, "z", x, Y + 3.82, rz1 + .04, .04, .12, rgb(200, 200, 196), M.Metal)
			end
			for _, x in ipairs({ rx0 + 1.0, rx0 + 1.3 }) do
				Bx(m, cf, x, x + .1, 3.56, 3.66, rz1 - .06, rz1 - .02, rgb(200, 200, 196), M.Metal)
				Bx(m, cf, x + .03, x + .07, 3.6, 3.64, rz1 - .02, rz1 + .1, rgb(200, 200, 196), M.Metal)
			end
			-- tasima sapi (iki ayak + kulp)
			for _, x in ipairs({ rx0 + .4, rx1 - .4 }) do Bx(m, cf, x - .06, x + .06, 4.58, 4.78, (rz0 + rz1) / 2 - .1, (rz0 + rz1) / 2 + .02, BLK, M.Metal) end
			Bx(m, cf, rx0 + .34, rx1 - .34, 4.78, 4.86, (rz0 + rz1) / 2 - .1, (rz0 + rz1) / 2 + .02, BLK, M.Rubber)
			-- teleskopik anten (arka sag kose, uc kademe)
			local ax, az = rx1 - .2, rz0 + .2
			CY(m, cf, "y", ax, Y + 4.58, az, .2, .18, BLK, M.Metal)
			CY(m, cf, "y", ax, Y + 4.78, az, .9, .07, rgb(180, 180, 184), M.Metal)
			CY(m, cf, "y", ax, Y + 5.68, az, .8, .05, rgb(190, 190, 194), M.Metal)
			CY(m, cf, "y", ax, Y + 6.48, az, .6, .035, rgb(200, 200, 204), M.Metal)
			BALL(m, cf, ax, Y + 7.12, az, .08, rgb(200, 200, 204), M.Metal)
			-- el mikrofonu: sol yanda kanca + mikrofon + kivrik kablo
			Bx(m, cf, rx0 - .08, rx0, 4.0, 4.2, rz1 - .6, rz1 - .4, BLK, M.Metal)
			Bx(m, cf, rx0 - .4, rx0 - .08, 3.62, 4.22, rz1 - .68, rz1 - .32, BLK, M.Plastic)
			Bx(m, cf, rx0 - .3, rx0 - .18, 3.8, 4.0, rz1 - .32, rz1 - .28, rgb(70, 70, 70), M.Plastic)
			Bx(m, cf, rx0 - .27, rx0 - .21, 3.4, 3.62, rz1 - .53, rz1 - .47, BLK, M.Rubber, { nc = true })
			Bx(m, cf, rx0 - .21, rx0 + .05, 3.4, 3.46, rz1 - .53, rz1 - .47, BLK, M.Rubber, { nc = true })
		end
		for k = 0, 4 do Bx(m, cf, dx - 2.4, dx - .9, 3.4 + k * .04, 3.44 + k * .04, dz - .3 + k * .02, dz + .9 + k * .02, rgb(246, 244, 236), M.SmoothPlastic) end
		CY(m, cf, "y", dx - .3, Y + 3.4, dz + .8, .45, .36, rgb(176, 48, 40), M.Metal)
		OBJ.LanternBox(m, F(dx - 2.6, dz - .9, 0) * CF(0, Y + 3.4, 0), .45, true)
		-- koltuk (masaya donuk, yerel +Z arkalik)
		chair(m, F(dx, dz + 2.6, 0), rgb(120, 80, 50))
		-- dosya dolaplari (sag duvar, pencere altinda kalan alcak boy)
		for k = 0, 1 do
			local z0 = -1.2 + k * 2.0
			Bx(m, cf, xi - 2.0, xi, 0, 4.6, z0, z0 + 1.9, rgb(96, 102, 96), M.Metal)
			for j = 0, 2 do
				local y0 = .3 + j * 1.4
				Bx(m, cf, xi - 2.08, xi - 2.0, y0, y0 + 1.25, z0 + .1, z0 + 1.8, rgb(120, 126, 120), M.Metal)
				Bx(m, cf, xi - 2.16, xi - 2.08, y0 + .8, y0 + .95, z0 + .7, z0 + 1.2, rgb(200, 200, 196), M.Metal)
			end
		end
		-- pano (sol duvar, mantar + iğneli renkli kagitlar + harita alani)
		local px = -xi
		Bx(m, cf, px, px + .15, 4.4, 8.2, -zi + 1.5, -zi + 7.0, rgb(70, 46, 30))
		Bx(m, cf, px + .15, px + .22, 4.6, 8.0, -zi + 1.7, -zi + 6.8, rgb(176, 136, 90), M.Cardboard)
		Bx(m, cf, px + .22, px + .25, 5.6, 7.8, -zi + 1.9, -zi + 4.6, rgb(150, 180, 130), M.SmoothPlastic)
		for k, q in ipairs({ { 4.8, 5.8, -zi + 4.9 }, { 6.2, 7.6, -zi + 5.0 }, { 4.8, 5.5, -zi + 2.2 }, { 4.8, 5.6, -zi + 6.0 } }) do
			Bx(m, cf, px + .22, px + .25, q[1], q[2], q[3], q[3] + .8, ({ rgb(246, 244, 236), rgb(250, 230, 120), rgb(240, 200, 200), rgb(200, 230, 250) })[k], M.SmoothPlastic)
			Bx(m, cf, px + .25, px + .3, q[2] - .2, q[2] - .1, q[3] + .35, q[3] + .45, rgb(200, 40, 40), M.SmoothPlastic)
		end
		-- portatif yatak (sol duvar arkasi) + ayak ucunda sandik
		bed(m, F(-xi + 2.0, zi - 4.4, 0), 3.6, 7.6, { rgb(80, 96, 70), rgb(120, 60, 46) })
		trunk(m, F(-xi + 5.4, zi - 6.4, -PI / 2), 2.4, 1.5)
		-- ilk yardim dolabi (duvarda, beyaz + kirmizi arti) — on duvar, kapi ile pencere arasi
		local fx = -5.6
		Bx(m, cf, fx - .8, fx + .8, 4.8, 6.4, -zi, -zi + .5, rgb(236, 236, 230), M.Metal)
		Bx(m, cf, fx - .12, fx + .12, 5.2, 6.0, -zi + .5, -zi + .55, rgb(200, 40, 40), M.SmoothPlastic)
		Bx(m, cf, fx - .4, -.12 + fx, 5.48, 5.72, -zi + .5, -zi + .55, rgb(200, 40, 40), M.SmoothPlastic)
		Bx(m, cf, fx + .12, fx + .4, 5.48, 5.72, -zi + .5, -zi + .55, rgb(200, 40, 40), M.SmoothPlastic)
		coatRack(m, F(-8.4, -zi + 1.0, 0))
		rug(m, F(1.0, 0, 0), 8, 6, { rgb(60, 70, 100), rgb(190, 180, 150), rgb(80, 90, 120) })
	end
	return m
end
end

do -- kapsam
-- =====================================================================================================
-- V6: PIKNIK SAHNESI (kareli ortu, hasir sepet, yiyecekler, oturan oyuncu karakteri) + SEYIR DURBUNU
-- =====================================================================================================
local IRON = rgb(46, 46, 50)

-- ---------------------------------------------------------------- OTURAN KARAKTER
-- Oyuncunun o anki avatari bir kez olusturulur (CommandBar / sunucu). Istemcide (LocalScript onizleme) avatar
-- olusturma API'si calismadigi icin klasik R6 bloklu govde kullanilir.
local SIT = { rh = math.rad(90), lh = -math.rad(90), rs = math.rad(52), ls = -math.rad(20) }
local function seatedFallback(par, rootW, cols)
	local m = Instance.new("Model")
	m.Name = "PicnicSitter"
	local function P(name, size, cfw, col, mesh)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.CFrame = cfw
		p.Color = col
		p.Material = Enum.Material.SmoothPlastic
		p.Anchored = true
		p.CanTouch = false
		p.CanQuery = false
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		if mesh then
			local sm = Instance.new("SpecialMesh")
			sm.MeshType = Enum.MeshType.Head
			sm.Scale = V(1.25, 1.25, 1.25)
			sm.Parent = p
		end
		p.Parent = m
		return p
	end
	local T = rootW
	P("Torso", V(2, 2, 1), T, cols.torso)
	local h = P("Head", V(2, 1, 1), T * CF(0, 1.5, 0), cols.head, true)
	h.Transparency = 1
	h.CanCollide = false
	P("Right Arm", V(1, 2, 1), T * CF(1, .5, 0) * ANG(SIT.rs, 0, 0) * CF(.5, -.5, 0), cols.rarm)
	P("Left Arm", V(1, 2, 1), T * CF(-1, .5, 0) * ANG(-SIT.ls, 0, 0) * CF(-.5, -.5, 0), cols.larm)
	P("Right Leg", V(.98, 1, 2), T * CF(.5, -1, -1), cols.rleg)
	P("Left Leg", V(.98, 1, 2), T * CF(-.5, -1, -1), cols.lleg)
	m.Parent = par
	return m
end

local function seatedAvatar(par, rootW, userName)
	local ok, rig = pcall(function()
		local uid = Players:GetUserIdFromNameAsync(userName)
		local desc = Players:GetHumanoidDescriptionFromUserId(uid)
		return Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R6)
	end)
	if ok and rig and rig:FindFirstChild("Torso") and rig:FindFirstChild("HumanoidRootPart") then
		local ok2 = pcall(function()
			rig.Name = "PicnicSitter"
			local hum = rig:FindFirstChildOfClass("Humanoid")
			if hum then
				hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
				hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
				hum.RequiresNeck = false
				hum.BreakJointsOnDeath = false
				hum.DisplayName = " "
			end
			for _, d in ipairs(rig:GetDescendants()) do
				if d:IsA("Script") or d:IsA("LocalScript") then d:Destroy() end
			end
			local root, torso = rig.HumanoidRootPart, rig.Torso
			-- eski pozlar
			local old = {}
			for _, p in ipairs(rig:GetDescendants()) do if p:IsA("BasePart") then old[p] = p.CFrame end end
			-- hedef pozlar: kok -> govde -> uzuvlar (oturma acilari motor C0'ina eklenir)
			local tgt = {}
			tgt[root] = rootW
			local rj = root:FindFirstChild("RootJoint")
			tgt[torso] = rj and (rootW * rj.C0 * rj.C1:Inverse()) or rootW
			local add = { ["Right Hip"] = SIT.rh, ["Left Hip"] = SIT.lh, ["Right Shoulder"] = SIT.rs, ["Left Shoulder"] = SIT.ls, ["Neck"] = 0 }
			for _, j in ipairs(torso:GetChildren()) do
				if j:IsA("Motor6D") and j.Part1 and add[j.Name] then
					tgt[j.Part1] = tgt[torso] * j.C0 * ANG(0, 0, add[j.Name]) * j.C1:Inverse()
				end
			end
			-- aksesuarlar: tutamak eklentisi govdedeki ayni adli eklentiye oturtulur (poz cozulmemis olsa da dogru yer)
			local headP = rig:FindFirstChild("Head")
			for _, acc in ipairs(rig:GetChildren()) do
				if acc:IsA("Accessory") then
					local hnd = acc:FindFirstChild("Handle")
					if hnd and hnd:IsA("BasePart") then
						local ha = hnd:FindFirstChildOfClass("Attachment")
						local placed = false
						if ha then
							local limbs = {}
							for limb, lc in pairs(tgt) do table.insert(limbs, { limb, lc }) end
							for _, q in ipairs(limbs) do
								local limb, lc = q[1], q[2]
								local ba = limb:FindFirstChild(ha.Name)
								if ba and ba:IsA("Attachment") then
									tgt[hnd] = lc * ba.CFrame * ha.CFrame:Inverse()
									placed = true
									break
								end
							end
						end
						if not placed and headP and tgt[headP] then
							tgt[hnd] = tgt[headP] * CF(0, .5, 0) * acc.AttachmentPoint:Inverse()
						end
					end
				end
			end
			-- kalan parcalar: bagli olduklari uzuvla birlikte tasinir
			local links = {}
			for _, d in ipairs(rig:GetDescendants()) do
				if (d:IsA("JointInstance") or d:IsA("WeldConstraint")) and d.Part0 and d.Part1 then
					table.insert(links, { d.Part0, d.Part1 })
				end
			end
			for p, ocf in pairs(old) do
				if not tgt[p] then
					local base = headP
					for _, l in ipairs(links) do
						if l[1] == p and tgt[l[2]] then base = l[2] break end
						if l[2] == p and tgt[l[1]] then base = l[1] break end
					end
					if base and tgt[base] then tgt[p] = tgt[base] * old[base]:Inverse() * ocf end
				end
			end
			for _, d in ipairs(rig:GetDescendants()) do
				if d:IsA("JointInstance") or d:IsA("WeldConstraint") then d:Destroy() end
			end
			for p, c in pairs(tgt) do
				p.Anchored = true
				p.CFrame = c
				p.CanTouch = false
				p.CanQuery = false
				if p.Name ~= "Torso" and p.Name ~= "Head" and not p.Name:find("Leg") then p.CanCollide = false end
			end
			-- kafa gorunmez (yuz cikartmalari kaldirilir); aksesuarlar gorunur kalir
			if headP then
				headP.Transparency = 1
				headP.CanCollide = false
				for _, d in ipairs(headP:GetChildren()) do
					if d:IsA("Decal") then d:Destroy() end
				end
			end
			rig:SetAttribute("Decor", true)
			rig.Parent = par
		end)
		if ok2 then return rig end
		pcall(function() rig:Destroy() end)
	end
	-- yedek: klasik R6 (renkler mumkunse avatardan)
	local cols = { head = rgb(245, 205, 48), torso = rgb(13, 105, 172), rarm = rgb(245, 205, 48), larm = rgb(245, 205, 48), rleg = rgb(164, 189, 71), lleg = rgb(164, 189, 71) }
	pcall(function()
		local uid = Players:GetUserIdFromNameAsync(userName)
		local d = Players:GetHumanoidDescriptionFromUserId(uid)
		cols = { head = d.HeadColor, torso = d.TorsoColor, rarm = d.RightArmColor, larm = d.LeftArmColor, rleg = d.RightLegColor, lleg = d.LeftLegColor }
	end)
	local fb = seatedFallback(par, rootW, cols)
	fb:SetAttribute("Decor", true)
	return fb
end

-- ---------------------------------------------------------------- PIKNIK SEPETI (ici bos hasir govde: dama orgu dis yuz, kareli astar, rulo kenar,
-- arkadan menteseli acik kapak: ic yuzde kayisla tutulan tabak + catal/bicak/kasik; icinde sise, iki kadeh, kavanoz, pecete, baget)
local function hamper(m, f)
	local W1, W2, WD, LTH = rgb(204, 160, 96), rgb(170, 124, 68), rgb(132, 92, 52), rgb(98, 58, 34)
	local G1, G2 = rgb(200, 44, 44), rgb(244, 240, 232)
	local hw, hd, H = 1.2, .8, 1.2
	local yb, yt = .1, H - .12
	-- ayaklar
	for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do B(m, f, sx * (hw - .12) - .1, sx * (hw - .12) + .1, 0, yb, sz * (hd - .12) - .1, sz * (hd - .12) + .1, WD, M.Wood) end end
	-- govde iskeleti (ici bos): taban + dort cekirdek duvar
	B(m, f, -hw + .17, hw - .17, yb, yb + .12, -hd + .17, hd - .17, WD, M.Wood)
	for _, sz in ipairs({ -1, 1 }) do B(m, f, -hw + .05, hw - .05, yb, yt, sz > 0 and hd - .17 or -hd + .05, sz > 0 and hd - .05 or -hd + .17, W2, M.Fabric) end
	for _, sx in ipairs({ -1, 1 }) do B(m, f, sx > 0 and hw - .17 or -hw + .05, sx > 0 and hw - .05 or -hw + .17, yb, yt, -hd + .17, hd - .17, W2, M.Fabric) end
	-- dis yuz dama orgu (alternatif cikinti ve ton)
	local rows = 6
	local rh = (yt - yb) / rows
	local function weave(nc2, len, place)
		local cw = len / nc2
		for i = 0, nc2 - 1 do for j = 0, rows - 1 do
			local up = ((i + j) % 2 == 0)
			place(-len / 2 + i * cw, -len / 2 + (i + 1) * cw, yb + j * rh, yb + (j + 1) * rh, up and .05 or .03, up and W1 or W2)
		end end
	end
	for _, sz in ipairs({ -1, 1 }) do
		weave(10, 2 * (hw - .05), function(a, b2, y0, y1, t, col)
			B(m, f, a, b2, y0, y1, sz > 0 and hd - .05 or -hd + .05 - t, sz > 0 and hd - .05 + t or -hd + .05, col, M.Fabric)
		end)
	end
	for _, sx in ipairs({ -1, 1 }) do
		weave(6, 2 * (hd - .05), function(a, b2, y0, y1, t, col)
			B(m, f, sx > 0 and hw - .05 or -hw + .05 - t, sx > 0 and hw - .05 + t or -hw + .05, y0, y1, a, b2, col, M.Fabric)
		end)
	end
	for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
		B(m, f, sx > 0 and hw - .05 or -hw, sx > 0 and hw or -hw + .05, yb, yt, sz > 0 and hd - .05 or -hd, sz > 0 and hd or -hd + .05, WD, M.Wood)
	end end
	-- rulo kenar (dort kol)
	for _, sz in ipairs({ -1, 1 }) do B(m, f, -hw - .02, hw + .02, yt, H, sz > 0 and hd - .17 or -hd - .02, sz > 0 and hd + .02 or -hd + .17, WD, M.Wood) end
	for _, sx in ipairs({ -1, 1 }) do B(m, f, sx > 0 and hw - .17 or -hw - .02, sx > 0 and hw + .02 or -hw + .17, yt, H, -hd + .17, hd - .17, WD, M.Wood) end
	-- kareli astar: taban 4x2 kare + ic duvarlar
	local ix, iz = hw - .17, hd - .17
	for i = 0, 3 do for j = 0, 1 do
		B(m, f, -ix + i * ix / 2, -ix + (i + 1) * ix / 2, yb + .12, yb + .14, -iz + j * iz, -iz + (j + 1) * iz, ((i + j) % 2 == 0) and G1 or G2, M.Fabric)
	end end
	local yl = yb + .14
	for _, sz in ipairs({ -1, 1 }) do B(m, f, -ix + .02, ix - .02, yl, yt, sz > 0 and iz - .02 or -iz, sz > 0 and iz or -iz + .02, G1, M.Fabric) end
	for _, sx in ipairs({ -1, 1 }) do B(m, f, sx > 0 and ix - .02 or -ix, sx > 0 and ix or -ix + .02, yl, yt, -iz + .02, iz - .02, G2, M.Fabric) end
	-- icerik: sise, iki kadeh, recel kavanozu, rulo pecete, baget
	CY(m, f, "y", .7, yl, -.3, .75, .3, rgb(50, 96, 52), M.Glass, { tr = .1 })
	CY(m, f, "y", .7, yl + .75, -.3, .12, .2, rgb(50, 96, 52), M.Glass, { tr = .1 })
	CY(m, f, "y", .7, yl + .87, -.3, .3, .11, rgb(50, 96, 52), M.Glass, { tr = .1 })
	CY(m, f, "y", .7, yl + 1.17, -.3, .1, .13, rgb(120, 30, 40), M.Fabric)
	for _, q in ipairs({ { -.35, -.32 }, { -.02, -.42 } }) do
		CY(m, f, "y", q[1], yl, q[2], .03, .22, rgb(230, 236, 240), M.Glass, { tr = .3 })
		CY(m, f, "y", q[1], yl + .03, q[2], .32, .04, rgb(230, 236, 240), M.Glass, { tr = .3 })
		CY(m, f, "y", q[1], yl + .35, q[2], .26, .2, rgb(230, 236, 240), M.Glass, { tr = .4 })
	end
	CY(m, f, "y", .72, yl, .32, .4, .34, rgb(170, 40, 60), M.Glass, { tr = .15 })
	CY(m, f, "y", .72, yl + .4, .32, .08, .36, G1, M.Fabric)
	CY(m, f, "x", -.98, yl + .14, -.25, .46, .28, G2, M.Fabric)
	cylAB(m, f * V(-.72, yl + .1, .38), f * V(.45, yl + 1.45, -.08), .28, rgb(206, 156, 86), M.Sand)
	-- yan kulplar (deri: iki tutturma + tutma seridi)
	for _, sx in ipairs({ -1, 1 }) do
		local x0 = sx * hw
		for _, z in ipairs({ -.32, .32 }) do B(m, f, sx > 0 and x0 or x0 - .2, sx > 0 and x0 + .2 or x0, H - .5, H - .38, z - .06, z + .06, LTH, M.Fabric) end
		B(m, f, sx > 0 and x0 + .2 or x0 - .28, sx > 0 and x0 + .28 or x0 - .2, H - .5, H - .38, -.38, .38, LTH, M.Fabric)
	end
	-- on yuz: iki deri kayis + toka + sarkan uc
	for _, x in ipairs({ -.6, .6 }) do
		B(m, f, x - .09, x + .09, .3, yt, -hd - .06, -hd - .0, LTH, M.Fabric)
		B(m, f, x - .12, x + .12, .62, .66, -hd - .1, -hd - .06, rgb(196, 176, 110), M.Metal)
		B(m, f, x - .12, x + .12, .82, .86, -hd - .1, -hd - .06, rgb(196, 176, 110), M.Metal)
		for _, sx in ipairs({ -1, 1 }) do B(m, f, x + sx * .12 - .02, x + sx * .12 + .02, .66, .82, -hd - .1, -hd - .06, rgb(196, 176, 110), M.Metal) end
		B(m, f, x - .07, x + .07, .3, .62, -hd - .09, -hd - .06, LTH:Lerp(Color3.new(0, 0, 0), .15), M.Fabric)
	end
	-- kapak: arkadan iki menteseli, ~100 derece acik
	local lid = f * CF(0, H, hd + .02) * ANG(math.rad(100), 0, 0)
	B(m, lid, -hw - .02, hw + .02, 0, .1, -2 * hd - .04, 0, WD, M.Wood)
	for i = 0, 5 do for j = 0, 2 do
		local x0 = -hw + .08 + i * (2 * hw - .16) / 6
		local z0 = -2 * hd + .04 + j * (2 * hd - .16) / 3
		B(m, lid, x0, x0 + (2 * hw - .16) / 6, .1, ((i + j) % 2 == 0) and .14 or .12, z0, z0 + (2 * hd - .16) / 3, ((i + j) % 2 == 0) and W1 or W2, M.Fabric)
	end end
	-- kapak ic yuzu: astar + kayisla tutulan tabak + catal bicak kasik
	B(m, lid, -hw + .1, hw - .1, -.02, 0, -2 * hd + .06, -.08, G2, M.Fabric)
	CY(m, lid, "y", -.5, -.08, -hd, .06, .95, rgb(246, 246, 242), M.SmoothPlastic)
	B(m, lid, -.58, -.42, -.1, -.08, -hd - .6, -hd + .6, LTH, M.Fabric)
	for _, e in ipairs({ -1, 1 }) do B(m, lid, -.58, -.42, -.08, -.02, -hd + (e > 0 and .54 or -.6), -hd + (e > 0 and .6 or -.54), LTH, M.Fabric) end
	for k, x in ipairs({ .3, .55, .8 }) do
		B(m, lid, x - .04, x + .04, -.05, -.02, -hd - .55, -hd + .1, rgb(200, 200, 204), M.Metal)
		local hc = ({ rgb(200, 200, 204), rgb(200, 200, 204), rgb(200, 200, 204) })[k]
		if k == 1 then B(m, lid, x - .06, x + .06, -.05, -.02, -hd + .1, -hd + .5, hc, M.Metal) end
		if k == 2 then for _, tx in ipairs({ -.05, 0, .05 }) do B(m, lid, x + tx - .012, x + tx + .012, -.05, -.02, -hd + .1, -hd + .4, hc, M.Metal) end end
		if k == 3 then CY(m, lid, "y", x, -.05, -hd + .2, .03, .2, hc, M.Metal) end
	end
	B(m, lid, .18, .92, -.08, -.05, -hd - .3, -hd - .18, LTH, M.Fabric)
	for _, x in ipairs({ .18, .89 }) do B(m, lid, x, x + .03, -.05, -.02, -hd - .3, -hd - .18, LTH, M.Fabric) end
	-- menteseler
	for _, x in ipairs({ -.7, .7 }) do B(m, f, x - .12, x + .12, H - .12, H - .02, hd + .02, hd + .06, rgb(70, 70, 74), M.Metal) end
	return H
end

-- ---------------------------------------------------------------- SANDVIC (ekmek + marul + domates + peynir + ekmek)
local function sandwich(m, f)
	B(m, f, -.36, .36, 0, .1, -.36, .36, rgb(226, 190, 130), M.Sand)
	B(m, f, -.4, .4, .1, .14, -.4, .4, rgb(100, 170, 70), M.Grass)
	B(m, f, -.3, .3, .14, .18, -.3, .3, rgb(200, 50, 40), M.SmoothPlastic)
	mk(V(.62, .04, .62), f * CF(0, .2, 0) * ANG(0, PI / 4, 0), rgb(246, 200, 70), M.SmoothPlastic, nil, m)
	B(m, f, -.36, .36, .22, .32, -.36, .36, rgb(226, 190, 130), M.Sand)
end

-- ---------------------------------------------------------------- PIKNIK SAHNESI
function OBJ.PicnicScene(cf, par, o)
	o = o or {}
	local m = model("Picnic", par)
	local r = lcg(o.seed or 808)
	-- kareli (gingham) ortu: 10 x 8 kare, iki ton + kesisim koyu
	local nx, nz, ts = 10, 8, .8
	local hx, hz = nx * ts / 2, nz * ts / 2
	local C1, C2, C3 = rgb(178, 34, 40), rgb(226, 120, 120), rgb(246, 242, 236)
	for i = 0, nx - 1 do for j = 0, nz - 1 do
		local a, b = i % 2, j % 2
		local col = (a == 1 and b == 1) and C1 or ((a + b == 1) and C2 or C3)
		B(m, cf, -hx + i * ts, -hx + (i + 1) * ts, 0, .05, -hz + j * ts, -hz + (j + 1) * ts, col, M.Fabric)
	end end
	local Y0 = .05
	local function F(x, z, yaw) return cf * CF(x, Y0, z) * ANG(0, yaw or 0, 0) end
	-- sepet (sol arka)
	hamper(m, F(-2.6, -1.9, .15))
	-- iki tabak + sandvicler
	for k, q in ipairs({ { .6, -.3 }, { -1.3, .9 } }) do
		CY(m, F(q[1], q[2]), "y", 0, 0, 0, .05, 1.2, rgb(244, 244, 240), M.SmoothPlastic)
		CY(m, F(q[1], q[2]), "y", 0, .05, 0, .03, .9, rgb(226, 226, 222), M.SmoothPlastic)
		sandwich(m, F(q[1] - .1, q[2], .3 + k) * CF(0, .08, 0))
	end
	-- uzum salkimi (tabakta, kureler birbirine teget)
	do
		local g = F(3.1, 1.7)
		CY(m, g, "y", 0, 0, 0, .05, 1.0, rgb(240, 238, 230), M.SmoothPlastic)
		local d = .17
		for i = -1, 1 do for j = -1, 1 do BALL(m, g, i * d, .05 + d / 2, j * d, d, rgb(110, 40, 90), M.SmoothPlastic) end end
		for i = 0, 1 do for j = 0, 1 do BALL(m, g, (i - .5) * d, .05 + d / 2 + d * .7071, (j - .5) * d, d, rgb(126, 52, 104), M.SmoothPlastic) end end
		BALL(m, g, 0, .05 + d / 2 + 2 * d * .7071, 0, d, rgb(110, 40, 90), M.SmoothPlastic)
		CY(m, g, "y", 0, .05 + d + 2 * d * .7071, 0, .2, .04, rgb(90, 70, 40), M.Wood)
	end
	-- elmalar (sap + yaprak)
	for k, q in ipairs({ { -2.5, 1.8, rgb(196, 30, 36) }, { -2.05, 2.15, rgb(140, 186, 60) }, { -2.6, 2.4, rgb(186, 36, 40) } }) do
		local a = F(q[1], q[2])
		BALL(m, a, 0, .225, 0, .45, q[3], M.SmoothPlastic)
		CY(m, a, "y", 0, .45, 0, .12, .04, rgb(90, 64, 36), M.Wood)
		mk(V(.16, .02, .08), a * CF(.093, .53, 0) * ANG(0, 0, .4), rgb(80, 140, 50), M.Grass, nil, m)
	end
	-- karpuz dilimleri (kabuk + kirmizi kama) tabakta
	do
		local w = F(2.4, -1.6, .4)
		CY(m, w, "y", 0, 0, 0, .05, 1.3, rgb(240, 238, 230), M.SmoothPlastic)
		for k = 0, 1 do
			local s = w * CF(-.22 + k * .44, .05, 0)
			B(m, s, -.1, .1, 0, .1, -.45, .45, rgb(60, 120, 50), M.SmoothPlastic)
			B(m, s, -.1, .1, .1, .14, -.45, .45, rgb(220, 236, 190), M.SmoothPlastic)
			mk(V(.2, .38, .9), s * CF(0, .14 + .19, 0) * ANG(0, PI, 0), rgb(230, 70, 80), M.SmoothPlastic, { shape = "Wedge" }, m)
		end
	end
	-- peynir kamasi + kesme tahtasi + bicak
	do
		local b = F(.2, -1.9, -.2)
		B(m, b, -.8, .8, 0, .1, -.5, .5, rgb(170, 122, 76), M.Wood)
		mk(V(.5, .36, .7), b * CF(-.3, .1 + .18, 0), rgb(246, 202, 80), M.SmoothPlastic, { shape = "Wedge" }, m)
		B(m, b, .1, .7, .1, .12, .05, .16, rgb(200, 200, 204), M.Metal)
		B(m, b, .1, .3, .12, .18, .06, .15, rgb(60, 40, 30), M.Wood)
	end
	-- somun ekmek
	do
		local lf = F(-1.0, -.4, .5)
		CY(m, lf, "x", -.55, .25, 0, 1.1, .5, rgb(180, 120, 60), M.Sand)
		CY(m, lf, "x", -.59, .25, 0, .04, .44, rgb(220, 180, 120), M.Sand)
		CY(m, lf, "x", .55, .25, 0, .04, .44, rgb(220, 180, 120), M.Sand)
	end
	-- meyve suyu sisesi + iki bardak + termos + pecete + cilek kasesi
	CY(m, F(2.9, .3), "y", 0, 0, 0, .9, .38, rgb(240, 150, 40), M.Glass, { tr = .15 })
	CY(m, F(2.9, .3), "y", 0, .9, 0, .1, .28, rgb(240, 150, 40), M.Glass, { tr = .15 })
	CY(m, F(2.9, .3), "y", 0, 1.0, 0, .25, .15, rgb(240, 150, 40), M.Glass, { tr = .15 })
	CY(m, F(2.9, .3), "y", 0, 1.25, 0, .06, .18, rgb(200, 40, 40), M.Metal)
	for k, q in ipairs({ { 2.3, .7, rgb(200, 50, 50) }, { 2.4, -.2, rgb(50, 100, 170) } }) do
		CY(m, F(q[1], q[2]), "y", 0, 0, 0, .38, .3, q[3], M.Plastic)
	end
	CY(m, F(-3.4, -.3), "y", 0, 0, 0, 1.0, .42, rgb(60, 110, 80), M.Metal)
	CY(m, F(-3.4, -.3), "y", 0, 1.0, 0, .26, .44, rgb(200, 200, 204), M.Metal)
	for k, q in ipairs({ { 1.7, -.1 } }) do B(m, F(q[1], q[2], .2 * k), -.3, .3, 0, .04, -.3, .3, rgb(250, 250, 248), M.Fabric) end
	do
		local bw = F(-2.9, .9)
		CY(m, bw, "y", 0, 0, 0, .3, .8, rgb(236, 236, 240), M.SmoothPlastic)
		for k = 0, 6 do
			local a = k * 2 * PI / 7
			BALL(m, bw, math.cos(a) * .22, .3 + .09, math.sin(a) * .22, .18, rgb(210, 30, 40), M.SmoothPlastic)
		end
		BALL(m, bw, 0, .3 + .09, 0, .18, rgb(210, 30, 40), M.SmoothPlastic)
	end
	-- oturan karakter: ortunun on kenarinda, yiyeceklere donuk
	local rootW = O * (cf * CF(.4, Y0 + 1.5 + .01, 2.55))
	seatedAvatar(m, rootW, o.user or "syn_x8")
	return m
end

-- ---------------------------------------------------------------- SEYIR DURBUNU (ahsap uc ayak, aksesuar tepsisi, catal kafa, pirinc tup + gunes siperligi, arayici durbun, odaklayici + diyagonal + goz merceği)
function OBJ.Telescope(cf, par, o)
	o = o or {}
	local m = model("Telescope", par)
	local WOOD, WOODD = rgb(150, 104, 60), rgb(116, 80, 46)
	local BRASS, BRD, BLK = rgb(184, 148, 78), rgb(132, 102, 52), rgb(30, 30, 32)
	local yHead = 3.6
	local rTop, rFoot = .22, 1.35
	local tilt = math.atan((rFoot - rTop) / yHead)
	-- ayaklar (iki bolum + kelepce + lastik ayak)
	local legs = {}
	for k = 0, 2 do
		local a = k * 2 * PI / 3
		local dir = V(math.sin(a), 0, math.cos(a))
		local top = V(0, yHead - .1 * math.sin(tilt) - .004, 0) + dir * rTop
		local foot = V(0, .1 * math.sin(tilt), 0) + dir * rFoot
		local u = (foot - top).Unit
		local L = (foot - top).Magnitude
		local p1 = top + u * (L * .48)
		local p2 = p1 + u * .16
		local p3 = foot - u * .12
		cylAB(m, cf * top, cf * p1, .2, WOOD, M.Wood)
		cylAB(m, cf * p1, cf * p2, .26, BRD, M.Metal)
		cylAB(m, cf * p2, cf * p3, .16, WOODD, M.Wood)
		cylAB(m, cf * p3, cf * foot, .2, BLK, M.Rubber)
		legs[k + 1] = { top = top, u = u, dir = dir }
	end
	-- aksesuar tepsisi (merkez disk + uc kol ayaklara) + iki goz mercegi kutusu
	local yT = 1.5
	CY(m, cf, "y", 0, yT, 0, .08, .8, BRD, M.Metal)
	for _, lg in ipairs(legs) do
		local t = (yT + .04 - lg.top.Y) / lg.u.Y
		local pc = lg.top + lg.u * t
		local rr = Vector2.new(pc.X, pc.Z).Magnitude - .1 / math.cos(tilt) - .006
		cylAB(m, cf * (lg.dir * .4 + V(0, yT + .04, 0)), cf * (lg.dir * rr + V(0, yT + .04, 0)), .06, BRD, M.Metal)
	end
	CY(m, cf, "y", .15, yT + .08, .1, .22, .2, BLK, M.Plastic)
	CY(m, cf, "y", -.18, yT + .08, -.05, .16, .24, BLK, M.Plastic)
	-- kafa plakasi + azimut mili + kilit topuzu
	CY(m, cf, "y", 0, yHead, 0, .15, .72, BRD, M.Metal)
	CY(m, cf, "y", 0, yHead + .15, 0, .18, .24, BRASS, M.Metal)
	CY(m, cf, "x", .12, yHead + .24, 0, .12, .06, BRD, M.Metal)
	BALL(m, cf, .29, yHead + .24, 0, .1, BLK, M.Plastic)
	-- catal (yoke): taban + iki kol + yukseklik eksen topuzlari
	local ya = yHead + .95
	B(m, cf, -.46, .46, yHead + .33, yHead + .45, -.15, .15, BRD, M.Metal)
	for _, sx in ipairs({ -1, 1 }) do
		B(m, cf, sx > 0 and .36 or -.46, sx > 0 and .46 or -.36, yHead + .45, ya + .15, -.12, .12, BRD, M.Metal)
		CY(m, cf, "x", sx > 0 and .275 or -.36, ya, 0, .085, .12, BRASS, M.Metal)
		CY(m, cf, "x", sx > 0 and .46 or -.54, ya, 0, .08, .3, BLK, M.Plastic)
	end
	-- tup cercevesi: eksen merkezinde, 11 derece yukari; yerel -Z ileri
	local T = cf * CF(0, ya, 0) * ANG(math.rad(o.elev or 11), 0, 0)
	local function seg(z0, z1, d, col, mat, op) return CY(m, T, "z", 0, 0, z0, z1 - z0, d, col, mat, op) end
	seg(1.45, 1.6, .6, BRD, M.Metal)
	seg(.62, 1.45, .55, BRASS, M.Metal)
	seg(.5, .62, .62, BRD, M.Metal)
	seg(-.5, .5, .55, BRASS, M.Metal)
	seg(-.62, -.5, .62, BRD, M.Metal)
	seg(-1.6, -.62, .55, BRASS, M.Metal)
	-- objektif mercek + ici bos gunes siperligi (12 serit)
	seg(-1.62, -1.6, .5, rgb(150, 190, 210), M.Glass, { tr = .2, ref = .2 })
	for i = 0, 11 do
		local a = (i + .5) * 2 * PI / 12
		local ri, th = .26, .07
		local side = 2 * ri * math.tan(PI / 12)
		mk(V(side - .004, th, .7), T * CF(math.sin(a) * (ri + th / 2), math.cos(a) * (ri + th / 2), -1.95) * ANG(0, 0, -a), BRASS:Lerp(BRD, .25), M.Metal, nil, m)
	end
	-- odaklayici + topuzlar + diyagonal ayna + goz mercegi (yukari) + lastik goz kapagi
	seg(1.6, 1.9, .3, BLK, M.Metal)
	for _, sx in ipairs({ -1, 1 }) do CY(m, T, "x", sx > 0 and .15 or -.27, -.05, 1.75, .12, .16, BRASS, M.Metal) end
	B(m, T, -.13, .13, -.13, .13, 1.9, 2.16, BLK, M.Metal)
	CY(m, T, "y", 0, .13, 2.03, .34, .2, BLK, M.Metal)
	CY(m, T, "y", 0, .47, 2.03, .12, .26, rgb(20, 20, 22), M.Rubber)
	-- arayici durbun (iki ayakli halka yatak uzerinde)
	for _, z in ipairs({ .15, .95 }) do B(m, T, -.04, .04, .275, .405, z - .05, z + .05, BLK, M.Metal) end
	CY(m, T, "z", 0, .475, -.05, 1.2, .14, BLK, M.Metal)
	CY(m, T, "z", 0, .475, -.12, .07, .18, BLK, M.Metal)
	return m
end
end

do -- kapsam
-- =====================================================================================================
-- V7: DEV KAMP ATESI (kalin kutuklerle uc kademeli konik yigin, koz halkalari, komurlesmis uclar, buyuk alev),
-- DUVARLI CADIR IC ESYALARI, ORMAN ALTI DEV YAPRAKLI BITKI
-- =====================================================================================================
local IRON = rgb(46, 46, 50)
local ALU = rgb(170, 172, 178)
local CHAR, EMB = rgb(52, 38, 30), rgb(255, 106, 30)

-- ---------------------------------------------------------------- DEV KAMP ATESI
function OBJ.GiantBonfire(cf, par, o)
	o = o or {}
	local m = model(o.name or "Campfire", par)
	local r = lcg(o.seed or 91)
	local R = o.R or 11.2
	local top0 = .14
	-- kul yatagi + kor tabakasi
	CY(m, cf, "y", 0, 0, 0, .1, 2 * 9.7, rgb(48, 42, 38), M.Slate)
	CY(m, cf, "y", 0, .1, 0, .04, 2 * 8.2, rgb(30, 26, 24), M.Slate)
	-- kalin kutuk: kabuklu alt kisim (kabuk seritli) + kor halkasi + komurlesmis ust kisim
	local function log(Bp, Tp, d, charF, col)
		local u = (Tp - Bp).Unit
		local L = (Tp - Bp).Magnitude
		local P1 = Bp + u * (L * (1 - charF))
		local Pe = P1 + u * .3
		cylAB(m, Bp, P1, d, col, M.Wood)
		cylAB(m, P1, Pe, d, EMB, M.Neon)
		cylAB(m, Pe, Tp, d, CHAR, M.Slate)
		barkStrips(m, Bp, Bp + u * (L * .42), d, 4, r)
	end
	local base = (cf * V(0, top0, 0)).Y
	local function lean(ang, rB, hTop, rT, d, charF, col)
		local dir = V(math.cos(ang), 0, math.sin(ang))
		local Bp = cf * (dir * rB)
		local Tp = cf * (dir * rT + V(0, hTop, 0))
		local u = (Tp - Bp).Unit
		local lift = (d / 2) * math.sqrt(math.max(0, 1 - u.Y * u.Y))
		Bp = V(Bp.X, base + lift, Bp.Z)
		Tp = Bp + u * ((Tp - Bp).Magnitude)
		log(Bp, Tp, d, charF, col)
	end
	-- merkez direk kutuk
	local cd = 2.3
	CY(m, cf, "y", 0, top0, 0, 9.6, cd, BARKS[2], M.Wood)
	CY(m, cf, "y", 0, top0 + 9.6, 0, .3, cd, EMB, M.Neon)
	CY(m, cf, "y", 0, top0 + 9.9, 0, 5.1, cd, CHAR, M.Slate)
	local a0 = r(0, 2 * PI)
	for i = 0, 4 do lean(a0 + RAD(i * 72), 7.6, 12.8, 2.55, 2.7, .3, BARKS[(i % #BARKS) + 1]) end
	for i = 0, 4 do lean(a0 + RAD(36 + i * 72), 7.9, 8.6, 4.17, 2.4, .26, BARKS[((i + 1) % #BARKS) + 1]) end
	for i = 0, 9 do lean(a0 + RAD(18 + i * 36), 9.0, 3.6, 7.7, 1.7, .22, BARKS[((i + 2) % #BARKS) + 1]) end
	-- korlar + komur parcalari (kul ustunde, kutuk aralarinda)
	for i = 0, 9 do
		local a = a0 + RAD(i * 36)
		local rr = 4.5 + r(-.3, .3)
		local w = r(.35, .6)
		B(m, cf * CF(math.cos(a) * rr, 0, math.sin(a) * rr) * ANG(0, r(0, 3), 0), -w, w, top0, top0 + .16, -w * .7, w * .7, (i % 2 == 0) and I.ember or EMB, M.Neon)
	end
	-- alev ve isik tasiyicilari (gorunmez)
	local function src(y, sz) return B(m, cf, -sz, sz, y, y + .6, -sz, sz, I.fire, M.Neon, { tr = 1, nc = true, nq = true, noshadow = true, name = "FireSource" }) end
	local fires = { { 1.0, 30, 25 }, { 5.5, 28, 20 }, { 9.5, 22, 16 } }
	local main
	for k, q in ipairs(fires) do
		local p = src(top0 + q[1], .5)
		local fi = Instance.new("Fire")
		fi.Size, fi.Heat = q[2], q[3]
		fi.Color = Color3.fromRGB(255, 112, 34)
		fi.SecondaryColor = Color3.fromRGB(255, 200, 80)
		fi.Parent = p
		if k == 1 then main = p end
	end
	for i = 0, 3 do
		local a = a0 + RAD(45 + i * 90)
		local p = B(m, cf * CF(math.cos(a) * 3.6, 0, math.sin(a) * 3.6), -.4, .4, top0 + 1.4, top0 + 2.0, -.4, .4, I.fire, M.Neon, { tr = 1, nc = true, nq = true, noshadow = true, name = "FireSource" })
		local fi = Instance.new("Fire")
		fi.Size, fi.Heat = 24, 18
		fi.Color = Color3.fromRGB(255, 120, 40)
		fi.SecondaryColor = Color3.fromRGB(255, 186, 70)
		fi.Parent = p
	end
	addLight(main, nil, o.light or 60, 3, rgb(255, 150, 70))
	local hi = src(top0 + 7.0, .4)
	addLight(hi, nil, 44, 1.6, rgb(255, 170, 90))
	-- alev hacmi (parcacik): genis tabandan yukselen dil dil alevler
	local fv = B(m, cf, -4.2, 4.2, top0 + .6, top0 + 1.2, -4.2, 4.2, I.fire, M.Neon, { tr = 1, nc = true, nq = true, noshadow = true, name = "FlameVolume" })
	local fl = Instance.new("ParticleEmitter")
	fl.Texture = "rbxasset://textures/particles/fire_main.dds"
	fl.Rate = 46
	fl.Lifetime = NumberRange.new(1.1, 1.9)
	fl.Speed = NumberRange.new(8, 14)
	fl.Acceleration = V(0, 5, 0)
	fl.SpreadAngle = Vector2.new(8, 8)
	fl.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 5), NumberSequenceKeypoint.new(.45, 8), NumberSequenceKeypoint.new(1, 1.5) })
	fl.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, .35), NumberSequenceKeypoint.new(.6, .55), NumberSequenceKeypoint.new(1, 1) })
	fl.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 226, 120)), ColorSequenceKeypoint.new(.4, Color3.fromRGB(255, 140, 40)), ColorSequenceKeypoint.new(1, Color3.fromRGB(200, 50, 20)) })
	fl.LightEmission = 1
	fl.Rotation = NumberRange.new(0, 360)
	fl.RotSpeed = NumberRange.new(-40, 40)
	fl.Parent = fv
	-- kivilcimlar + yukselen korlar + duman sutunu
	local sp = Instance.new("ParticleEmitter")
	sp.Rate = 28
	sp.Lifetime = NumberRange.new(2, 4)
	sp.Speed = NumberRange.new(9, 18)
	sp.SpreadAngle = Vector2.new(30, 30)
	sp.Acceleration = V(0, 3, 0)
	sp.Size = NumberSequence.new(.35, 0)
	sp.LightEmission = 1
	sp.Color = ColorSequence.new(Color3.fromRGB(255, 180, 70))
	sp.Parent = hi
	local smk = src(top0 + 14.5, .6)
	local sm = Instance.new("ParticleEmitter")
	sm.Texture = "rbxasset://textures/particles/smoke_main.dds"
	sm.Rate = 5
	sm.Lifetime = NumberRange.new(6, 9)
	sm.Speed = NumberRange.new(5, 8)
	sm.SpreadAngle = Vector2.new(12, 12)
	sm.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 6), NumberSequenceKeypoint.new(1, 22) })
	sm.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, .55), NumberSequenceKeypoint.new(1, 1) })
	sm.Color = ColorSequence.new(Color3.fromRGB(70, 66, 62))
	sm.RotSpeed = NumberRange.new(-15, 15)
	sm.Parent = smk
	-- yigin noclip (icine girilip saklanilir); tas halka kati
	if o.noclip ~= false then
		for _, d2 in ipairs(m:GetDescendants()) do
			if d2:IsA("BasePart") then d2.CanCollide = false; d2.CanTouch = false end
		end
		m:SetAttribute("HideSpot", true)
	end
	-- tas halka: iri, duzensiz bloklar
	local n = o.stones or 24
	for i = 0, n - 1 do
		local a = (i + r(-.04, .04)) / n * 2 * PI
		local chord = 2 * PI * (R - 1) / n
		local w = math.min(chord * .78, r(1.9, 2.6))
		local h = r(1.2, 2.1)
		local dd = r(1.7, 2.3)
		local scf = cf * ANG(0, -a + PI / 2, 0) * CF(0, 0, -R) * ANG(0, r(-.08, .08), 0)
		stoneLump(m, scf, w, h, dd, r)
	end
	return m, { R = R + 1.3 }
end

-- ---------------------------------------------------------------- DUVARLI CADIR IC ESYALARI (yerel: taban ustu yF; ic duvar yuzleri x +-7.85, z +-6.35)
local function campChair(m, f, yF, col)
	-- katlanir kamp sandalyesi: aluminyum ayaklar + capraz cubuklar + kanvas oturak ve arkalik (yerel -Z one)
	for _, sx in ipairs({ -1, 1 }) do
		B(m, f, sx * .42 - .04, sx * .42 + .04, yF, yF + 2.1, -.42, -.34, ALU, M.Metal)
		B(m, f, sx * .42 - .04, sx * .42 + .04, yF, yF + 3.4, .34, .42, ALU, M.Metal)
		B(m, f, sx * .42 - .04, sx * .42 + .04, yF + 1.0, yF + 1.06, -.34, .34, ALU, M.Metal)
		B(m, f, sx * .42 - .04, sx * .42 + .04, yF + 2.1, yF + 2.16, -.42, .34, ALU, M.Metal)
	end
	B(m, f, -.38, .38, yF + 1.5, yF + 1.6, -.42, .38, col, M.Fabric)
	B(m, f, -.38, .38, yF + 2.2, yF + 3.3, .34, .38, col, M.Fabric)
	B(m, f, -.38, .38, yF + .5, yF + .56, .34, .42, ALU, M.Metal)
end
local function slatCrate(m, f, yF, w, d, h, col)
	B(m, f, -w / 2 + .08, w / 2 - .08, yF, yF + h, -d / 2 + .14, d / 2 - .14, col:Lerp(Color3.new(0, 0, 0), .2), M.Wood)
	for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
		B(m, f, sx > 0 and w / 2 - .14 or -w / 2, sx > 0 and w / 2 or -w / 2 + .14, yF, yF + h, sz > 0 and d / 2 - .14 or -d / 2, sz > 0 and d / 2 or -d / 2 + .14, col, M.Wood)
	end end
	for k = 0, 2 do
		local y0 = yF + .1 + k * (h - .2) / 3
		B(m, f, -w / 2 + .14, w / 2 - .14, y0, y0 + (h - .2) / 3 - .08, -d / 2, -d / 2 + .08, col, M.WoodPlanks)
		B(m, f, -w / 2 + .14, w / 2 - .14, y0, y0 + (h - .2) / 3 - .08, d / 2 - .08, d / 2, col, M.WoodPlanks)
	end
	B(m, f, -w / 2, w / 2, yF + h, yF + h + .1, -d / 2, d / 2, col:Lerp(rgb(200, 170, 120), .2), M.WoodPlanks)
	return yF + h + .1
end
local function footTrunk(m, f, yF, w, d, col)
	B(m, f, -w / 2, w / 2, yF, yF + 1.2, -d / 2, d / 2, col, M.WoodPlanks)
	B(m, f, -w / 2 - .06, w / 2 + .06, yF + 1.2, yF + 1.5, -d / 2 - .06, d / 2 + .06, col:Lerp(rgb(60, 40, 30), .3), M.WoodPlanks)
	for _, x in ipairs({ -w / 2 + .35, w / 2 - .35 }) do
		B(m, f, x - .08, x + .08, yF, yF + 1.2, -d / 2 - .05, -d / 2, IRON, M.Metal)
		B(m, f, x - .08, x + .08, yF + 1.2, yF + 1.5, -d / 2 - .11, -d / 2 - .06, IRON, M.Metal)
	end
	B(m, f, -.14, .14, yF + .9, yF + 1.2, -d / 2 - .07, -d / 2, rgb(180, 150, 90), M.Metal)
	for _, sx in ipairs({ -1, 1 }) do B(m, f, sx > 0 and w / 2 or -w / 2 - .08, sx > 0 and w / 2 + .08 or -w / 2, yF + .8, yF + .9, -.25, .25, IRON, M.Metal) end
end
local function shirt(m, f, x, yTop, z, col)
	local NC = { nc = true }
	B(m, f, x - .45, x + .45, yTop - 1.1, yTop, z - .03, z + .03, col, M.Fabric, NC)
	B(m, f, x - .8, x - .45, yTop - .45, yTop, z - .03, z + .03, col, M.Fabric, NC)
	B(m, f, x + .45, x + .8, yTop - .45, yTop, z - .03, z + .03, col, M.Fabric, NC)
end

function OBJ.WallTentExtras(m, cf, o)
	local yF = o.yF or .8
	local r = lcg(o.seed or 61)
	-- komodin sandiklari (yatak baslarinda, ic tarafta) + mum + kitap
	for _, sx in ipairs({ -1, 1 }) do
		local x = sx * 3.75
		local f = cf * CF(x, 0, 4.0)
		local top = slatCrate(m, f, yF, 1.0, 1.0, 1.5, rgb(160, 120, 76))
		CY(m, f, "y", -.18, top, -.1, .08, .36, rgb(180, 150, 90), M.Metal)
		CY(m, f, "y", -.18, top + .08, -.1, .4, .14, rgb(246, 240, 220), M.SmoothPlastic)
		B(m, f, .02, .38, top, top + .1, -.3, .2, (sx < 0) and rgb(120, 40, 36) or rgb(40, 70, 110), M.Fabric)
	end
	-- yatak ucunda sandiklar
	for _, sx in ipairs({ -1, 1 }) do footTrunk(m, cf * CF(sx * 5.7, 0, -2.25), yF, 2.4, 1.3, (sx < 0) and rgb(96, 64, 44) or rgb(70, 86, 60)) end
	-- yatak ustu: ayakta katlanmis battaniye + kitap
	for k, x in ipairs({ -7.0, 4.4 }) do
		B(m, cf, x + .4, x + 2.2, yF + 2.25, yF + 2.45, -1.15, -.5, (k == 1) and rgb(200, 180, 140) or rgb(150, 60, 50), M.Fabric)
	end
	B(m, cf, 5.2, 5.8, yF + 2.25, yF + 2.37, .6, 1.4, rgb(80, 110, 70), M.Fabric)
	-- masa basinda iki katlanir sandalye (masaya donuk)
	campChair(m, cf * CF(1.8, 0, 2.2) * ANG(0, PI / 2, 0), yF, rgb(46, 90, 60))
	campChair(m, cf * CF(-1.8, 0, 2.2) * ANG(0, -PI / 2, 0), yF, rgb(150, 70, 44))
	-- masa ustu: harita + pusula + oyun kagidi destesi
	B(m, cf, .05, 1.0, yF + 2.5, yF + 2.51, 1.45, 2.2, rgb(226, 210, 160), M.SmoothPlastic)
	CY(m, cf, "y", .7, yF + 2.51, 1.7, .06, .26, rgb(180, 150, 90), M.Metal)
	CY(m, cf, "y", .7, yF + 2.57, 1.7, .01, .2, rgb(240, 240, 236), M.Glass, { tr = .2 })
	for k = 0, 5 do B(m, cf, -1.0, -.72, yF + 2.5 + k * .012, yF + 2.512 + k * .012, 1.45, 1.8, (k == 5) and rgb(180, 40, 40) or rgb(240, 238, 230), M.SmoothPlastic) end
	-- lavabo sehpasi (on sol kose) + emaye legen + ibrik + havlu + aynasi
	do
		local f = cf * CF(-6.9, 0, -5.55)
		for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do B(m, f, sx * .55 - .08, sx * .55 + .08, yF, yF + 2.6, sz * .45 - .08, sz * .45 + .08, rgb(130, 92, 58), M.Wood) end end
		B(m, f, -.63, .63, yF + 2.6, yF + 2.72, -.53, .53, rgb(150, 108, 70), M.WoodPlanks)
		B(m, f, -.47, .47, yF + .6, yF + .7, -.37, .37, rgb(150, 108, 70), M.WoodPlanks)
		CY(m, f, "y", 0, yF + 2.72, 0, .26, .9, rgb(236, 238, 240), M.SmoothPlastic)
		CY(m, f, "y", 0, yF + 2.98, 0, .04, 1.0, rgb(40, 60, 110), M.SmoothPlastic)
		CY(m, f, "y", .1, yF + .7, 0, .7, .42, rgb(236, 238, 240), M.SmoothPlastic)
		CY(m, f, "y", .1, yF + 1.4, 0, .16, .3, rgb(40, 60, 110), M.SmoothPlastic)
		B(m, f, .63, .7, yF + 1.7, yF + 2.6, -.3, .3, rgb(230, 226, 210), M.Fabric, { nc = true })
		B(m, f, .55, .63, yF + 2.5, yF + 2.6, -.3, .3, rgb(130, 92, 58), M.Wood)
		local zw = -6.35
		B(m, cf, -7.45, -6.35, yF + 3.5, yF + 4.9, zw, zw + .06, rgb(110, 80, 50), M.Wood)
		B(m, cf, -7.33, -6.47, yF + 3.62, yF + 4.78, zw + .06, zw + .08, rgb(200, 214, 220), M.Glass, { ref = .45 })
	end
	-- on sag kose: iki olta (duvara yasli) + olta kutusu + sirt cantasi
	for k = 0, 1 do
		local x = 6.4 + k * .5
		cylAB(m, cf * V(x, yF + .01, -5.4), cf * V(x + .15, yF + 5.6, -6.3), .08, rgb(60, 50, 40), M.Wood)
		CY(m, cf, "x", x + .075, yF + 1.05, -5.62, .14, .28, rgb(40, 40, 44), M.Metal)
	end
	B(m, cf, 4.6, 5.8, yF, yF + .6, -6.1, -5.4, rgb(60, 110, 70), M.Plastic)
	B(m, cf, 5.05, 5.35, yF + .6, yF + .7, -5.8, -5.7, rgb(40, 40, 44), M.Metal)
	B(m, cf, 6.6, 7.6, yF, yF + 1.6, -4.6, -3.8, rgb(150, 90, 40), M.Fabric)
	B(m, cf, 6.7, 7.5, yF + .3, yF + 1.0, -4.85, -4.6, rgb(130, 76, 34), M.Fabric)
	B(m, cf, 6.65, 7.55, yF + 1.6, yF + 1.9, -4.5, -3.9, rgb(130, 76, 34), M.Fabric)
	-- arka orta: iki ust uste acik sandik raf + konserveler + kavanoz
	for k = 0, 1 do
		local y0 = yF + k * 1.3
		local f = cf * CF(0, 0, 5.85)
		B(m, f, -1.0, 1.0, y0, y0 + .1, -.45, .45, rgb(170, 128, 80), M.WoodPlanks)
		B(m, f, -1.0, 1.0, y0 + 1.2, y0 + 1.3, -.45, .45, rgb(170, 128, 80), M.WoodPlanks)
		for _, sx in ipairs({ -1, 1 }) do B(m, f, sx > 0 and .9 or -1.0, sx > 0 and 1.0 or -.9, y0 + .1, y0 + 1.2, -.45, .45, rgb(150, 110, 70), M.WoodPlanks) end
		B(m, f, -.9, .9, y0 + .1, y0 + 1.2, .37, .45, rgb(150, 110, 70), M.WoodPlanks)
		for j = 0, 3 do
			CY(m, f, "y", -.65 + j * .42, y0 + .1, -.05, .5, .34, ({ rgb(190, 50, 40), rgb(60, 120, 60), rgb(200, 170, 60), rgb(190, 50, 40) })[j + 1], M.Metal)
		end
	end
	-- sol yatak ustunde ic camasir ipi (on duvardan arka duvara) + asili giysiler, mandallar
	local yR = yF + 6.3
	B(m, cf, -5.63, -5.57, yR - .03, yR + .03, -6.35, 6.35, rgb(214, 200, 160), M.Fabric, { nc = true })
	for k, q in ipairs({ { -3.6, rgb(180, 60, 50) }, { -1.2, rgb(70, 110, 160) }, { 1.4, rgb(230, 226, 214) } }) do
		local f = cf * CF(-5.6, 0, q[1]) * ANG(0, PI / 2, 0)
		shirt(m, f, 0, yR - .03, 0, q[2])
		for _, x in ipairs({ -.35, .35 }) do B(m, f, x - .04, x + .04, yR - .12, yR + .1, -.06, -.03, rgb(200, 170, 120), M.Wood, { nc = true }) end
	end
	B(m, cf, -5.63, -5.57, yR - 1.3, yR - .03, 3.2, 4.0, rgb(240, 200, 80), M.Fabric, { nc = true })
	-- orta direkte kanca + asili ceket
	B(m, cf, -.06, .06, yF + 5.0, yF + 5.12, -.35, -.15, IRON, M.Metal)
	B(m, cf, -.45, .45, yF + 3.1, yF + 5.0, -.6, -.3, rgb(110, 84, 50), M.Fabric, { nc = true })
	B(m, cf, -.55, -.45, yF + 3.7, yF + 4.95, -.6, -.3, rgb(110, 84, 50), M.Fabric, { nc = true })
	B(m, cf, .45, .55, yF + 3.7, yF + 4.95, -.6, -.3, rgb(110, 84, 50), M.Fabric, { nc = true })
	-- yatak yanlarinda kucuk hasir paspas
	for _, sx in ipairs({ -1, 1 }) do B(m, cf, sx > 0 and 2.45 or -4.3, sx > 0 and 4.3 or -2.45, yF, yF + .04, -1.0, 3.0, rgb(176, 150, 100), M.Fabric) end
end

-- ---------------------------------------------------------------- DEV YAPRAKLI ORMAN ALTI BITKISI (fil kulagi tipi; noclip)
function OBJ.JunglePlant(cf, par, s, seed)
	local r = lcg(seed)
	local m = model("JunglePlant", par)
	local NC = { nc = true }
	local n = 5
	local G = { rgb(48, 112, 46), rgb(64, 132, 52), rgb(40, 98, 42), rgb(76, 140, 60) }
	local a0 = r(0, 2 * PI)
	for i = 1, n do
		local a = a0 + i * 2 * PI / n + r(-.12, .12)
		local dirH = V(math.cos(a), 0, math.sin(a))
		local h = (1.4 + i * .32 + r(0, .2)) * s
		local out = r(1.2, 1.5) * s
		local base = cf * (dirH * (.25 * s) + V(0, -.05, 0))
		local L, Wd = r(1.7, 2.4) * s, r(.75, .95) * s
		local tip0 = cf * (dirH * out + V(0, h, 0))
		local f = CFrame.lookAt(tip0, tip0 + cf:VectorToWorldSpace(dirH)) * ANG(-r(.15, .45), 0, r(-.15, .15))
		local nrm = f.UpVector
		local rad = .06 * s
		local u = (tip0 - base).Unit
		local tip = tip0 - nrm * (.03 + rad * math.sqrt(math.max(0, 1 - (u:Dot(nrm)) ^ 2)) + .004)
		cylAB(m, base, tip, 2 * rad, rgb(80, 120, 52), M.Grass, { nc = true })
		mk(V(Wd, .06, L), f * CF(0, 0, -L / 2 + .1), G[irand(r, 1, #G)], M.Grass, NC, m)
		mk(V(.06, .02, L * .85), f * CF(0, .04, -L / 2 + .1), rgb(120, 170, 90), M.Grass, NC, m)
	end
	return m
end
end

-- =====================================================================================================
-- YERLESIM (v2): engebeli zemin uzerinde yapilar (duz alanlarda), zikzak patikalar (zemine yapisik seritler),
-- iskele + buyuk tekne, magara dekoru, dev agaclar, otel tipi camlar, calilar, cicekler, otlar
-- =====================================================================================================
local FOLD = {}
local function folder(name)
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = MAP
	FOLD[name] = f
	cur = f
	return f
end
local function yawTo(x, z, tx, tz) return math.deg(math.atan2(-(tx - x), -(tz - z))) end
local function W(x, z, yaw, y) return CF(x, y or 0, z) * ANG(0, RAD(yaw or 0), 0) end
-- yapinin zarfini kayda isle (bitkiler girmesin) + zemin izgarasi
local function claim(x, z, w, d, yaw, h, v, pad, y)
	occRect(x, z, w, d, yaw, v or 3, pad or 1)
	regBox(W(x, z, yaw, (y or 0) + h / 2), V(w, h, d))
end

-- ---------------------------------------------------------------- izgara: cim disi (kumsal / deniz) dolu
do
	local G2 = insetPoly(GRASS, 1.5)
	for ix = 0, GW - 1 do
		breathe(GHt * 4)
		for iz = 0, GHt - 1 do
			local x, z = GX0 + ix + .5, GZ0 + iz + .5
			if not pointInPoly(G2, x, z) then OCC[gidx(ix, iz)] = 8 end
		end
	end
end

local CAMP = { -10, -25 }
local TENTC = { -115, -105 }
local YC = flatY("camp")
local YT = flatY("tents")

-- ---------------------------------------------------------------- KAMP MERKEZI (dev ates + kutuk banklar)
folder("Camp")
local function campAt(ang, rr) return CAMP[1] + rr * math.cos(RAD(ang)), CAMP[2] + rr * math.sin(RAD(ang)) end
do
	local x, z = campAt(-64, 23)
	OBJ.Flagpole(W(x, z, -60, YC + .06), cur)
	claim(x, z, 3.2, 3.2, -60, 30, 3, 1, YC)
	x, z = campAt(-45, 23)
	OBJ.Woodpile(W(x, z, 135, YC + .06), cur, { l = 8 })
	claim(x, z, 8.8, 3.6, 135, 4.4, 3, 1, YC)
	x, z = campAt(-18, 26)
	OBJ.AxeStump(W(x, z, 10, YC + .06), cur)
	claim(x, z, 10, 10, 10, 4.5, 3, 1, YC)
	x, z = campAt(-112, 24)
	OBJ.Signpost(W(x, z, 0, YC + .06), cur, { { kind = "cabins", yaw = yawTo(x, z, -70, 72) }, { kind = "tents", yaw = yawTo(x, z, TENTC[1], TENTC[2]) }, { kind = "food", yaw = yawTo(x, z, 50, -42) }, { kind = "depot", yaw = yawTo(x, z, 15, -168) }, { kind = "cave", yaw = yawTo(x, z, CM.X, CM.Y) } })
	claim(x, z, 9.6, 9.6, 0, 12, 3, 0, YC)
end

-- ---------------------------------------------------------------- YEMEK KAMERIYESI (uzun ahsap masa) + MUTFAK
folder("Dining")
local YP = flatY("pav")
OBJ.Pavilion(W(50, -42, 0, YP), cur, { l = 52, w = 18 })
claim(50, -42, 55, 21.5, 0, 22, 3, 1, YP)
OBJ.Grill(W(74, -26, -90, YP), cur)
claim(74, -26, 3.2, 6.2, -90, 7.6, 3, 1, YP)
-- kasa / fici duzenleri: ust uste istif, yapilarin yaninda fici gruplari (her biri sabit ve temasli)
do
	local _, a1 = OBJ.Crate(W(72, -55, 10, YP), cur, { s = 2.6, seed = 51 })
	OBJ.Crate(W(75.4, -55.9, 30, YP), cur, { s = 2.3, seed = 52 })
	OBJ.Crate(W(72.1, -55.1, 38, YP + a1.H), cur, { s = 1.8, seed = 53 })
	claim(73.6, -55.4, 6.6, 4.2, 20, 5, 3, 1, YP)
	OBJ.Crate(W(70, -21, -15, YP), cur, { s = 2.4, seed = 54 })
	claim(70, -21, 3, 3, -15, 2.8, 3, 1, YP)
	for i, q in ipairs({ { 68.4, -58.9 }, { 80, -46 }, { 66.9, -19.6 }, { 66.2, -22.3 } }) do
		OBJ.Barrel(W(q[1], q[2], i * 40, YP), cur, { seed = 60 + i })
		claim(q[1], q[2], 2.6, 2.6, 0, 3.7, 3, 1, YP)
	end
end
for _, q in ipairs({ { 40, -14, 12 }, { 60, -16, -18 } }) do
	OBJ.PicnicTable(W(q[1], q[2], q[3], YP), cur, { seed = q[1], set = q[1] < 50 })
	claim(q[1], q[2], 7, 6.2, q[3], 3.3, 3, 1, YP)
end

-- ---------------------------------------------------------------- KUTUK KULUBELER (silindir kutuk duvarlar)
folder("Cabins")
for i, c in ipairs(CABINS) do
	local y = flatY("cab" .. i)
	local cf = W(c[1], c[2], c[3], y)
	local cw, cd = CABSZ[i][1], CABSZ[i][2]
	local m, info = OBJ.LogCabin(cf, cur, { w = cw, d = cd })
	m.Name = "LogCabin" .. i
	local cc = cabinFront(i, 2.2)
	claim(cc[1], cc[2], cw + 2.6, cd + 11.6, c[3], 28, 3, .3, y)
	OBJ.CabinInteriorV5(cf, m, { seed = i * 7, yb = info.yb, w = cw, d = cd, theme = i })
end

-- ---------------------------------------------------------------- CADIR ALANI
folder("Tents")
local function polar(a, r) return TENTC[1] + math.cos(RAD(a)) * r, TENTC[2] + math.sin(RAD(a)) * r end
for i, t in ipairs({ { 150, 26, I.canvas }, { 300, 26, I.canvasG } }) do
	local x, z = polar(t[1], t[2])
	local yaw = yawTo(x, z, TENTC[1], TENTC[2])
	OBJ.WallTent(W(x, z, yaw, YT + .06), cur, { w = 16, d = 13, col = t[3] })
	claim(x, z, 22, 22, yaw, 18, 3, 1, YT)
end
for i, t in ipairs({ { 10, false, I.canvasO }, { 70, true, I.canvasB }, { 205, true, I.canvasG }, { 250, false, rgb(170, 60, 48) } }) do
	local x, z = polar(t[1], 22)
	local yaw = yawTo(x, z, TENTC[1], TENTC[2])
	local tm = OBJ.ATent(W(x, z, yaw, YT + .06), cur, { hide = t[2], col = t[3], w = 8, l = 10, h = 6.6 })
	OBJ.ATentDecor(W(x, z, yaw, YT + .06), tm, { w = 8, l = 10 })
	claim(x, z, 13, 17, yaw, 7, 3, 1, YT)
end
do
	-- cadir alaninda camasir ipi (iki cadirin arasinda, cadir alani kenarinda)
	local x, z = polar(184, 34)
	local yaw = yawTo(x, z, TENTC[1], TENTC[2])
	OBJ.Clothesline(W(x, z, yaw, YT), cur, 12)
	claim(x, z, 12.6, 2.2, yaw, 6.6, 3, .5, YT)
end
folder("Outhouses")
do
	local y1 = flatY("out1")
	local yaw = yawTo(-75, 72, -75, 62)
	OBJ.Outhouse(W(-75, 72, yaw, y1 + .01), cur)
	claim(-75, 72, 7.6, 7.6, yaw, 12, 3, 1, y1)
	local ox, oz = TENTC[1] + 34.5 * math.cos(RAD(228)), TENTC[2] + 34.5 * math.sin(RAD(228))
	local yaw2 = yawTo(ox, oz, TENTC[1], TENTC[2])
	OBJ.Outhouse(W(ox, oz, yaw2, YT + .06), cur)
	claim(ox, oz, 7.6, 7.6, yaw2, 12, 3, 1, YT)
end

-- ---------------------------------------------------------------- ERZAK ALANI (guney patikasinin ucu)
folder("Depot")
local DEPOT = { 15, -170 }
do
	local YD = flatY("depot")
	local dcf = W(DEPOT[1], DEPOT[2], 180, YD + .06)     -- yerel -Z = patikaya (kuzeye) bakar
	local m = model("SupplyShelter", cur)
	local LOG, LOGD2 = I.log, I.logD
	-- SUNDURMA: on 3 direk (7.2), arka 3 direk (5.4), kiris kutukleri, egik mertekler, cati tahtalari, arka tahta duvar
	local zf, zb = 2.4, 7.6
	local hf, hb = 7.2, 5.4
	local pdm = .7
	for _, x in ipairs({ -5.6, 0, 5.6 }) do
		B(m, dcf, x - .6, x + .6, 0, .35, zf - .6, zf + .6, I.stoneD, M.Slate)
		CY(m, dcf, "y", x, .35, zf, hf - .35, pdm, LOG, M.Wood)
		B(m, dcf, x - .6, x + .6, 0, .35, zb - .45, zb + .45, I.stoneD, M.Slate)
		CY(m, dcf, "y", x, .35, zb, hb - .35, pdm, LOG, M.Wood)
	end
	local bw = .7
	B(m, dcf, -6.6, 6.6, hf, hf + .7, zf - bw / 2, zf + bw / 2, LOGD2, M.Wood)
	B(m, dcf, -6.6, 6.6, hb, hb + .7, zb - bw / 2, zb + bw / 2, LOGD2, M.Wood)
	-- mertekler: alt yuzleri iki kirisin arka ust kenarlarina deger
	local P1, P2 = Vector2.new(zb + bw / 2, hb + .7), Vector2.new(zf + bw / 2, hf + .7)
	local dir = (P2 - P1).Unit
	local nrm = Vector2.new(-dir.Y, dir.X)
	if nrm.Y < 0 then nrm = -nrm end
	local L0, L1 = -1.2, (P2 - P1).Magnitude + 1.6
	local rh = .4
	for _, x in ipairs({ -6.2, -3.1, 0, 3.1, 6.2 }) do
		local a, b = P1 + dir * L0, P1 + dir * L1
		local c = (a + b) / 2 + nrm * (rh / 2)
		local Y3 = V(0, nrm.Y, nrm.X)
		local Z3 = V(0, -dir.Y, -dir.X)
		mk(V(.32, rh, (b - a).Magnitude), dcf * CFrame.fromMatrix(V(x, c.Y, c.X), Y3:Cross(Z3), Y3, Z3), LOG, M.Wood, nil, m)
	end
	-- cati tahtalari (mertek ustu duzlemde, kenar kenara)
	local nb = 7
	local span = L1 - L0
	local bwid = span / nb
	for k = 0, nb - 1 do
		local s0 = L0 + k * bwid
		local mid = P1 + dir * (s0 + bwid / 2) + nrm * (rh + .08)
		local Y3 = V(0, nrm.Y, nrm.X)
		local Z3 = V(0, -dir.Y, -dir.X)
		mk(V(13.6, .16, bwid - .02), dcf * CFrame.fromMatrix(V(0, mid.Y, mid.X), Y3:Cross(Z3), Y3, Z3), (k % 2 == 0) and I.roof or I.roofD, M.WoodPlanks, nil, m)
	end
	-- arka tahta duvar (direklerin arkasinda, dikey tahtalar)
	local x = -6.2
	local rw = lcg(77)
	while x < 6.2 do
		local w = math.min(rw(.45, .6), 6.2 - x)
		B(m, dcf, x + .015, x + w - .015, 0, hb, zb + .45, zb + .61, (rw() < .5) and I.plank or I.plankD, M.WoodPlanks)
		x = x + w
	end
	-- asili fener (on kirisin altinda)
	B(m, dcf, 2.75, 2.85, hf - 1.0, hf, zf - .05, zf + .05, I.iron, M.Metal)
	OBJ.LanternBox(m, dcf * CF(2.8, hf - 1.0 - 2.2 * .75, zf), .75, true)
	-- halat kangali: arka direge asili (8 parca halka) + kanca
	do
		local hx, hy, hz = -5.6, 3.6, zb - pdm / 2
		B(m, dcf, hx - .06, hx + .06, hy + .7, hy + .9, hz - .3, hz, I.iron, M.Metal)
		-- kangal: on yuzu gorunen halat rulosu + ortada koyu bosluk izi; kancaya ustten deger
		CY(m, dcf, "z", hx, hy + .05, hz - .52, .28, 1.3, rgb(188, 160, 110), M.Fabric)
		CY(m, dcf, "z", hx, hy + .05, hz - .54, .02, .6, rgb(120, 96, 62), M.Fabric)
		B(m, dcf, hx - .1, hx + .1, hy - .6, hy + .7 - .02, hz - .54 - .02, hz - .54, rgb(176, 148, 100), M.Fabric)
	end
	-- sundurma alti: iki kasa + ustte bir kasa; uc fici; cuval yigini
	local function crate(cf2, o) local _, sz = OBJ.Crate(cf2, cur, o) return sz end
	local s1 = crate(dcf * CF(-4.0, 0, 5.4) * ANG(0, .05, 0), { s = 2.8, seed = 11 })
	crate(dcf * CF(-.8, 0, 5.5) * ANG(0, -.04, 0), { s = 2.6, seed = 12 })
	crate(dcf * CF(-3.4, s1.H, 5.45) * ANG(0, .32, 0), { s = 2.0, seed = 13 })
	for i, q in ipairs({ { 2.2, 5.85, 0 }, { 4.85, 5.85, .4 }, { 3.5, 3.4, .9 } }) do OBJ.Barrel(dcf * CF(q[1], 0, q[2]) * ANG(0, q[3], 0), cur, { seed = 20 + i }) end
	-- cuvallar (cuval bezi: govde + daralan agiz + bag ipi), kasalarin onunde
	for i, q in ipairs({ { -3.8, 2.7, .2 }, { -2.5, 2.8, -.3 }, { -1.2, 2.7, .1 } }) do
		local c2 = dcf * CF(q[1], 0, q[2]) * ANG(0, q[3], 0)
		local y0 = 0
		B(cur, c2, -.55, .55, y0, y0 + 1.1, -.42, .42, rgb(170, 146, 104), M.Fabric, { name = "Sack" })
		B(cur, c2, -.38, .38, y0 + 1.1, y0 + 1.3, -.28, .28, rgb(158, 134, 94), M.Fabric, { name = "Sack" })
		B(cur, c2, -.22, .22, y0 + 1.3, y0 + 1.36, -.16, .16, rgb(158, 134, 94), M.Fabric, { name = "Sack" })
		B(cur, c2, -.24, .24, y0 + 1.36, y0 + 1.42, -.18, .18, rgb(120, 96, 62), M.Fabric, { name = "Sack" })
		B(cur, c2, -.2, .2, y0 + 1.42, y0 + 1.58, -.15, .15, rgb(158, 134, 94), M.Fabric, { name = "Sack" })
	end
	-- ACIK ALAN: kasa piramidi (iki alt + bir ust), yatik fici (takozlu), ficinin ustunde kucuk kasa
	local s2 = crate(dcf * CF(-6.4, 0, -3.2) * ANG(0, .25, 0), { s = 2.7, seed = 14 })
	crate(dcf * CF(-6.4 + 2.7 * math.cos(.25) + .3, 0, -3.2 - 2.7 * math.sin(.25) - .1) * ANG(0, .25, 0), { s = 2.7, seed = 15 })
	crate(dcf * CF(-6.4 + 1.6, s2.H, -3.2 - .45) * ANG(0, .5, 0), { s = 2.1, seed = 16 })
	do
		-- yatik fici: bir cita yuzu asagida (gobek kenari zemine deger), iki yanda takoz
		local Rb = 1.2
		local Hb = 3.6
		local c3 = dcf * CF(4.6, 0, -3.6) * ANG(0, .3, 0)
		OBJ.Barrel(c3 * CF(Hb / 2, Rb, 0) * ANG(0, 0, PI / 2), cur, { seed = 31 })
		local w = 2 * (1.06 - .12) * math.tan(PI / 12)
		local s30, c30 = .5, math.sqrt(3) / 2
		local z0 = Rb * s30 - (w / 2) * c30 - (Rb - Rb * c30 - (w / 2) * s30) / math.tan(PI / 6)
		for _, sd in ipairs({ -1, 1 }) do
			local l = .45
			local h = l * math.tan(PI / 6)
			-- takoz egimi komsu cita yuzunun duzlemiyle cakisir (30 derece), yuzun zemine indigi cizgiden baslar
			mk(V(.3, h, l), c3 * CF(0, h / 2, sd * (z0 + l / 2)) * ANG(0, sd > 0 and 0 or PI, 0), rgb(96, 70, 44), M.Wood, { shape = "Wedge", name = "Chock" }, cur)
		end
		OBJ.Barrel(dcf * CF(7.2, 0, -.4) * ANG(0, 1.1, 0), cur, { seed = 32 })
		crate(dcf * CF(7.2, 3.6, -.4) * ANG(0, .7, 0), { s = 1.5, seed = 17 })
	end
	claim(DEPOT[1], DEPOT[2], 18, 16, 180, 10, 3, 1, YD)
end

-- ---------------------------------------------------------------- MAGARA ICI
folder("CaveProps")
local CAVE_LOCAL = {}
do
	local cy = CFL
	local rk = lcg(9)
	local nrm = Vector2.new(cdir.Y, -cdir.X)
	local function along(t, lat) return CM + cdir * t + nrm * lat end
	-- giris: ahsap maden cercevesi (koselerde capraz payandalar), koridora dik
	do
		-- olcum: koridor kabugu kutularina isin (duvar mesafeleri + tavan alt yuzu)
		local function rayBox(o, d, bcf, sz)
			local lo, ld = bcf:PointToObjectSpace(o), bcf:VectorToObjectSpace(d)
			local tmin, tmax = -1e9, 1e9
			for _, ax in ipairs({ "X", "Y", "Z" }) do
				local h2 = sz[ax] / 2
				if math.abs(ld[ax]) < 1e-9 then
					if math.abs(lo[ax]) > h2 then return nil end
				else
					local t1, t2 = (-h2 - lo[ax]) / ld[ax], (h2 - lo[ax]) / ld[ax]
					if t1 > t2 then t1, t2 = t2, t1 end
					tmin, tmax = math.max(tmin, t1), math.min(tmax, t2)
					if tmin > tmax then return nil end
				end
			end
			if tmax < 0 then return nil end
			return math.max(tmin, 0)
		end
		local function cast(o, d)
			local best = 60
			for _, b in ipairs(CAVESHELL) do
				local t = rayBox(o, d, b[1], b[2])
				if t and t < best then best = t end
			end
			return best
		end
		for k, tt in ipairs({ 1.2, 15 }) do
			local p = along(tt, 0)
			local ecf = CF(p.X, cy, p.Y) * CFrame.lookAt(V(), V(cdir.X, 0, cdir.Y))
			local wl, wr = 60, 60
			for _, yy in ipairs({ .4, 2, 4, 6, 8, 10, 11.5 }) do
				for _, zz in ipairs({ -.9, 0, .9 }) do
					wl = math.min(wl, cast(ecf * V(0, yy, zz), ecf:VectorToWorldSpace(V(-1, 0, 0))))
					wr = math.min(wr, cast(ecf * V(0, yy, zz), ecf:VectorToWorldSpace(V(1, 0, 0))))
				end
			end
			local function roof(x0, x1, z0, z1)
				local mn = 60
				local nx = math.max(2, math.ceil((x1 - x0) / .5))
				for i = 0, nx do
					for _, zz in ipairs({ z0, (z0 + z1) / 2, z1 }) do
						mn = math.min(mn, 5 + cast(ecf * V(x0 + (x1 - x0) * i / nx, 5, zz), ecf:VectorToWorldSpace(V(0, 1, 0))))
					end
				end
				return mn
			end
			OBJ.MineEntrance(ecf, cur, 11, 8.6, { wl = math.min(wl, 7.6), wr = math.min(wr, 7.6), roof = roof, seed = 55 + k })
		end
	end
	-- giris agzi: katmanli dev kaya plakalari (yalnizca kaya: ic ice izinli), bosluga girmez
	do
		local cm = model("CaveMouth", ROCKF)
		local yawC = math.atan2(-cdir.X, -cdir.Y)
		local function slab(t, lat, y, sx, sy, sz, ry, rz)
			if lat > 3 then lat = lat + 3 end
			local p = along(t, lat)
			local c = CF(p.X, y, p.Y) * ANG(0, yawC + (ry or 0), 0) * ANG(0, 0, rz or 0)
			if not hitsVoid(c, V(sx, sy, sz)) then
				rockAt(cm, c, V(sx, sy, sz))
				-- havada kalmasin: altindaki en alcak zemine kadar destek kayasi (bosluga ve patikaya girmez)
				local bot = c.Position.Y - sy / 2 - math.abs(math.sin(rz or 0)) * sx / 2
				local gmin = 1e9
				for _, q in ipairs({ { 0, 0 }, { -.35, -.35 }, { .35, -.35 }, { -.35, .35 }, { .35, .35 } }) do
					local w = c * V(q[1] * sx, 0, q[2] * sz)
					gmin = math.min(gmin, groundY(w.X, w.Z))
				end
				if bot > gmin + .05 then
					local hh = bot - gmin + 2.2
					local sc2 = CF(c.Position.X, gmin - 1.2 + hh / 2, c.Position.Z) * ANG(0, yawC + (ry or 0) + rk(-.15, .15), 0)
					local ssz = V(sx * .8, hh, sz * .8)
					if not hitsVoid(sc2, ssz) and pathDist(c.Position.X, c.Position.Z) > 4.5 then rockAt(cm, sc2, ssz) end
				end
			end
		end
		for _, sd in ipairs({ -1, 1 }) do
			slab(-3.5, sd * 10.5, cy + 2.5, 7, 7, 9, rk(-.2, .2), sd * .08)
			slab(-5.5, sd * 12.5, cy + 6.5, 9, 5, 8, rk(-.3, .3), sd * .14)
			slab(-2.5, sd * 9.5, cy + 10.5, 8, 4, 10, rk(-.2, .2), -sd * .1)
			slab(-6.5, sd * 15, cy + 1.5, 8, 4, 7, rk(-.4, .4), sd * .2)
			slab(-1.5, sd * 8.5, cy + 15, 10, 4, 9, rk(-.2, .2), sd * .12)
		end
		-- ust cikinti (asimetrik, iki kademeli; koselerde egik bloklar)
		slab(-2.2, -1.2, cy + 13.4, 22, 2.6, 9, .05, .04)
		slab(-3.8, 2.0, cy + 15.8, 16, 2.4, 7, -.08, -.06)
		slab(-2.6, -9.0, cy + 15.2, 6, 3, 7, .1, RAD(32))
		slab(-2.6, 9.4, cy + 15.6, 6, 3, 7, -.1, -RAD(36))
	end
	-- ray hatti: agizdan koridor boyunca odaya; altinda cakil yatagi
	local RAILPTS = { along(1.9, 0), along(CLen, 0), Vector2.new(127, 101.5) }
	for i = 1, #RAILPTS - 1 do
		local A, Bp = RAILPTS[i], RAILPTS[i + 1]
		local f = CFrame.lookAt(V(A.X, cy, A.Y), V(Bp.X, cy, Bp.Y))
		local L = (Bp - A).Magnitude
		-- ikinci parca koseden yarim genislik sonra baslar: iki cakil yatagi ust uste binmez (z-titreme yok)
		B(cur, f, -2.8, 2.8, 0, .1, -L, (i > 1) and -2.85 or 0, rgb(96, 90, 84), M.Pebble, { name = "Ballast" })
		OBJ.RailRun(cur, A + (Bp - A).Unit * (i > 1 and 2.9 or 0), Bp, cy + .1, 2.6)
	end
	do
		-- hat sonu tampon (iki dikme + kiris)
		local A, Bp = RAILPTS[2], RAILPTS[3]
		local f = CFrame.lookAt(V(Bp.X, cy, Bp.Y), V(Bp.X + (Bp - A).Unit.X, cy, Bp.Y + (Bp - A).Unit.Y))
		for _, sx in ipairs({ -1.3, 1.3 }) do B(cur, f, sx - .25, sx + .25, 0, 1.8, -1.4, -.9, rgb(92, 66, 44), M.Wood) end
		B(cur, f, -1.9, 1.9, 1.0, 1.6, -.9, -.5, rgb(120, 40, 30), M.Wood)
	end
	-- kristaller: koselere ve duvar diplerine, kalin, yari saydam, odaya dogru egik
	local PAL = { b = { rgb(120, 206, 240), rgb(170, 230, 252), rgb(90, 170, 226) }, p = { rgb(170, 130, 240), rgb(210, 176, 252), rgb(140, 100, 216) }, g = { rgb(120, 230, 176), rgb(176, 250, 214), rgb(80, 196, 146) } }
	local CRYS = {}
	for _, q in ipairs({ { 22, -1, "b" }, { 34, 1, "p" }, { 46, -1, "g" } }) do
		local p = along(q[1], q[2] * 4.2)
		table.insert(CRYS, { p.X, p.Y, .8, q[3] })
	end
	for _, q in ipairs({ { 115.2, 93.2, 1.1, "b" }, { 139.2, 93.6, 1.25, "p" }, { 139.4, 115.6, 1.15, "b" }, { 114.8, 115.4, 1.2, "g" }, { 128, 115.8, .9, "p" }, { 149.5, 105.2, .8, "g" } }) do
		table.insert(CRYS, q)
	end
	for i, q in ipairs(CRYS) do
		local toC = Vector2.new(127, 104) - Vector2.new(q[1], q[2])
		local yaw = math.atan2(-toC.X, -toC.Y)
		OBJ.CrystalFormation(CF(q[1], cy, q[2]) * ANG(0, yaw, 0), cur, q[3], PAL[q[4]], 700 + i)
	end
	-- devrilmis maden arabasi + dokulmus cevher
	OBJ.OverturnedCart(W(121.5, 108.5, 28, cy), cur)
	for k = 1, 7 do
		local a = rk(0, 2 * PI)
		local w = rk(.35, .6)
		mk(V(w, w * .8, w), CF(124.4 + math.cos(a) * rk(0, 1.4), cy - w * .15, 106.6 + math.sin(a) * rk(0, 1.4)) * ANG(rk(-.4, .4), rk(0, 3), rk(-.4, .4)), (k % 3 == 0) and rgb(150, 210, 240) or rgb(96, 90, 86), (k % 3 == 0) and M.Glass or M.Slate, { tr = (k % 3 == 0) and .3 or 0 }, cur)
	end
	-- madenci kampi: kasalar, varil, kask (kasanin ustunde), yatak rulosu
	local _, ca = OBJ.Crate(W(126.6, 112.7, 20, cy), cur, { s = 2.4, seed = 71 })
	local _, cb = OBJ.Crate(W(126.5, 112.6, 48, cy + ca.H), cur, { s = 1.6, seed = 72 })
	OBJ.Crate(W(129.6, 113.3, -5, cy), cur, { s = 1.9, seed = 73 })
	OBJ.Barrel(W(123.0, 113.6, 0, cy), cur, { seed = 74, h = 3.2, rb = 1.05, rh = .94 })
	OBJ.MinerHelmet(W(126.5, 112.6, 60, cy + ca.H + cb.H), cur)
	do
		local m = model("Bedroll", cur)
		CY(m, CF(), "x", 131, cy + .45, 97.5, 4.4, .9, rgb(120, 60, 48), M.Fabric)
		B(m, CF(), 131, 135.4, cy, cy + .08, 96.6, 99.6, rgb(90, 70, 56), M.Fabric)
		B(m, CF(), 135.6, 136.8, cy, cy + .5, 97, 98.2, rgb(220, 210, 190), M.Fabric)
	end
	-- kayaya saplanmis kazma
	do
		local m = model("PickRock", cur)
		local rr = lcg(17)
		stoneLump(m, CF(117.5, cy, 111.2) * ANG(0, .4, 0), 3.4, 2.2, 2.8, rr, { I.rockB, I.rockD, rgb(100, 98, 94) })
		local R = ANG(0, RAD(-30), 0) * ANG(0, 0, RAD(-60))
		local tip = R * V(1.7, 3.8, 0)
		local target = V(117.5, cy + 2.2 - .35, 111.2)
		OBJ.Pickaxe(CF(target - tip) * R, m)
	end
	-- gaz fenerleri: duvar braketlerine asili (koridor + oda)
	local function wallLantern(px, pz, nx, nz, light)
		local m = model("WallLantern", cur)
		local yb = cy + 7.6
		-- braket: duvardan ice uzanan demir kol (duvara gomulu ucu kayada, magarada izinli)
		local inner = Vector2.new(px, pz)
		local out = inner - Vector2.new(nx, nz) * 1.8
		local f = CFrame.lookAt(V(out.X, yb, out.Y), V(inner.X, yb, inner.Y))
		B(m, f, -.08, .08, -.08, .08, -2.2, 0, rgb(46, 46, 50), M.Metal)
		B(m, f, -.05, .05, -.5, -.08, -.08, .08, rgb(46, 46, 50), M.Metal)
		OBJ.GasLantern(m, CF(out.X, yb - .5 - 1.8, out.Y), 1, light)
	end
	for i, t in ipairs({ 8, 20, 32, 44 }) do
		local sd = (i % 2 == 0) and 1 or -1
		local p = along(t, sd * 7.6)
		wallLantern(p.X, p.Y, nrm.X * sd, nrm.Y * sd, true)
	end
	wallLantern(127, 117.6, 0, 1, true)
	wallLantern(127, 90.4, 0, -1, true)
	wallLantern(142.6, 98, 1, 0, true)
	-- dikitler (zeminden yukselen, daralan tas konileri; tavanda sarkit YOK)
	local function stalagmite(x, z, hgt)
		local m = model("Stalagmite", cur)
		local y = cy
		local segs = { { 1.6, .36 }, { 1.12, .3 }, { .74, .22 } }
		local top = .74
		for i, sgm in ipairs(segs) do
			local d = sgm[1] * (hgt / 3.5) ^ .3
			local hh = hgt * sgm[2]
			CY(m, CF(), "y", x, y, z, hh, d, ({ I.rockA, I.rockB, I.rockC })[i], M.Slate)
			y = y + hh
			top = d
		end
		cwPyramid(m, CF(x, y, z), top * .34, top * .34, hgt * .2, I.rockC, M.Slate)
	end
	for _, q in ipairs({ { 136.5, 109, 3.0 }, { 112.6, 102.6, 2.2 }, { 135.5, 99.5, 2.6 } }) do stalagmite(q[1], q[2], q[3]) end
	-- yan girinti: haritanin parcasi (acik, girilebilir) -> kucuk madenci nisi: duvar feneri, iki kasa, fici
	do
		wallLantern(151.55, 108, 1, 0, true)
		OBJ.Crate(W(148.4, 104.7, 12, cy), cur, { s = 1.8, seed = 81 })
		OBJ.Crate(W(148.6, 111.0, -20, cy), cur, { s = 2.0, seed = 82 })
		OBJ.Barrel(W(144.9, 105.2, 0, cy), cur, { seed = 83, h = 2.8, rb = .9, rh = .8 })
	end
	-- girintinin agzinda sarmasik/yosun perdesi: tavan kenarindan sarkan iki sira sulur + yapraklar (gecilebilir saklanma)
	do
		local mc = model("HideMoss", cur)
		mc:SetAttribute("HideSpot", true)
		local r = lcg(5)
		local z0, z1, ytop = 103.05, 112.95, cy + 11.5
		local GR = { rgb(56, 96, 52), rgb(70, 112, 60), rgb(48, 84, 44), rgb(84, 122, 66), rgb(62, 104, 50) }
		local NC = { nc = true, name = "HideMoss" }
		-- ust yosun kusagi (tavan alt yuzune yapisik)
		B(mc, CF(), 143.1, 143.62, ytop - .55, ytop, z0, z1, rgb(60, 98, 54), M.Grass, NC)
		local n = 26
		local sw = (z1 - z0) / n
		for i = 0, n - 1 do
			local back = (i % 2 == 1)
			local xa, xb = back and 143.36 or 143.12, back and 143.5 or 143.26
			local za, zb = z0 + i * sw + .02, z0 + (i + 1) * sw - .02
			local yb = cy + ((r() < .3) and r(0, .35) or r(.4, 2.2))
			local col = GR[irand(r, 1, #GR)]
			B(mc, CF(), xa, xb, yb, ytop - .55, za, zb, col, M.Grass, NC)
			-- yapraklar: sulurun dis yuzunde, sirayla egik
			local face = back and xb or xa
			local dx = back and .05 or -.05
			local y = ytop - .9
			local k = 0
			while y > yb + .35 do
				local lw, lh = r(.34, .5), r(.22, .32)
				local zc = (za + zb) / 2 + ((k % 2 == 0) and -.06 or .06)
				local lc = col:Lerp(rgb(110, 150, 80), r(0, .4))
				mk(V(.05, lh, lw), CF(face + dx / 2, y, zc) * ANG((k % 2 == 0) and .45 or -.45, 0, 0), lc, M.Grass, NC, mc)
				if r() < .07 then BALL(mc, CF(), face + dx + (back and .06 or -.06), y, zc, .12, (r() < .5) and rgb(236, 230, 240) or rgb(170, 120, 200), M.SmoothPlastic, { nc = true, name = "HideMoss" }) end
				y = y - r(.45, .7)
				k = k + 1
			end
		end
	end
end

-- ---------------------------------------------------------------- PATIKALAR: zikzak iz, zemine yapisan seritler
folder("Paths")
local TRAIL = {}
do
	local zr = lcg(8080)
	for pi, p in ipairs(PATHS) do
		local w = p[1]
		-- kontrol cizgisini ~6 studda yeniden ornekle
		local pts = {}
		for i = 2, #p - 1 do
			local a, b = Vector2.new(p[i][1], p[i][2]), Vector2.new(p[i + 1][1], p[i + 1][2])
			local L = (b - a).Magnitude
			local n = math.max(1, math.floor(L / 6.5 + .5))
			for k = 0, n - 1 do table.insert(pts, a:Lerp(b, k / n)) end
		end
		table.insert(pts, Vector2.new(p[#p][1], p[#p][2]))
		-- zikzak: ic noktalari dik yonde alternatif kaydir (uclar sabit)
		local zz = {}
		local side = (zr() < .5) and 1 or -1
		for i, q in ipairs(pts) do
			if i == 1 or i == #pts then
				zz[i] = q
			else
				local d = (pts[i + 1] - pts[i - 1]).Unit
				local nrm = Vector2.new(-d.Y, d.X)
				local amp = zr(1.6, 3.4) * math.min(1, (i - 1) / 2, (#pts - i) / 2)
				zz[i] = q + nrm * side * amp
				if zr() < .8 then side = -side end
			end
		end
		-- yumusat (bir tur), uclar sabit
		local sm = { zz[1] }
		for i = 2, #zz - 1 do sm[i] = zz[i - 1] * .22 + zz[i] * .56 + zz[i + 1] * .22 end
		sm[#zz] = zz[#zz]
		TRAIL[pi] = { w = w, pts = sm }
	end
end
local function trailDist(x, z)
	local best, bw = 1e9, 0
	local pq = Vector2.new(x, z)
	for _, t in ipairs(TRAIL) do
		for i = 1, #t.pts - 1 do
			local a, b = t.pts[i], t.pts[i + 1]
			local ab = b - a
			local u = math.clamp((pq - a):Dot(ab) / ab:Dot(ab), 0, 1)
			local d = (pq - (a + ab * u)).Magnitude - t.w / 2
			if d < best then best, bw = d, t.w end
		end
	end
	return best, bw
end
-- serit: merkez (x, z), yon d, uzunluk L, genislik w; zemine gore egim + yuvarlanma
local nStrip = 0
local function strip(x, z, d, L, w, col, lift, name)
	local nrm = Vector2.new(-d.Y, d.X)
	for _, o in ipairs({ { 0, 0 }, { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 }, { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
		local px, pz = x + d.X * L / 2 * o[1] + nrm.X * w / 2 * o[2], z + d.Y * L / 2 * o[1] + nrm.Y * w / 2 * o[2]
		if occAt(px, pz) >= 3 then return false end
	end
	local function g(px, pz) return groundY(px, pz) end
	local hf, hb = g(x + d.X * L / 2, z + d.Y * L / 2), g(x - d.X * L / 2, z - d.Y * L / 2)
	local hl, hr = g(x + nrm.X * w / 2, z + nrm.Y * w / 2), g(x - nrm.X * w / 2, z - nrm.Y * w / 2)
	local hc = g(x, z)
	local F = V(d.X * L, hf - hb, d.Y * L).Unit
	local Rt = V(nrm.X * w, hl - hr, nrm.Y * w).Unit
	local Up = Rt:Cross(F)
	if Up.Y < 0 then Up = -Up end
	Rt = F:Cross(Up).Unit
	local top = math.max(hc, (hf + hb) / 2, (hl + hr) / 2) + lift
	local th = .32
	local c = V(x, top - th / 2, z)
	mk(V(w, th, L), CFrame.fromMatrix(c, Rt, Up, -F), col, M.Ground, { name = name or "Path", noshadow = true }, cur)
	nStrip = nStrip + 1
	return true
end
do
	local pr = lcg(4040)
	local COLS = { I.dirt, I.dirtL, rgb(124, 98, 70), rgb(132, 106, 76) }
	for pi, t in ipairs(TRAIL) do
		local k = 0
		for i = 1, #t.pts - 1 do
			breathe(200)
			local a, b = t.pts[i], t.pts[i + 1]
			local L = (b - a).Magnitude
			local d = (b - a).Unit
			local n = math.max(1, math.floor(L / 1.5 + .5))
			local sl = L / n
			for j = 0, n - 1 do
				local c = a + d * ((j + .5) * sl)
				local ww = t.w * (.92 + .12 * vnoise(c.X / 6, c.Y / 6, 33))
				k = k + 1
				-- ardisik seritler farkli yukseklikte: kesisen yuzeyler ust uste binmez (titreme yok)
				local cn = vnoise(c.X / 9, c.Y / 9, 61)
				local col = I.dirt:Lerp(I.dirtL, math.clamp(cn * 1.4 - .2, 0, 1))
				strip(c.X, c.Y, d, sl, ww, col, .12 + (pi % 4) * .026 + ((k % 2 == 0) and 0 or .013))
				local q = a + d * (j * sl)
				occCircle(q.X, q.Y, ww / 2 + .4, 1)
			end
			occCircle(b.X, b.Y, t.w / 2 + .4, 1)
			-- donus noktasinda kose yamasi (aci ortalamasi)
			if i < #t.pts - 1 then
				local d2 = (t.pts[i + 2] - b).Unit
				local dm = (d + d2)
				if dm.Magnitude > .1 then strip(b.X, b.Y, dm.Unit, t.w * .6, t.w * .92, I.dirt:Lerp(I.dirtL, .4), .12 + (pi % 4) * .026 + .033, "PathJoint") end
			end
		end
		-- kenar taslari (seyrek, patikanin iki yaninda; zemine gomulu)
		for i = 1, #t.pts - 1, 2 do
			local a, b = t.pts[i], t.pts[i + 1]
			local d = (b - a).Unit
			local nrm = Vector2.new(-d.Y, d.X)
			for _, sd in ipairs({ -1, 1 }) do
				if pr() < .28 then
					local q = a:Lerp(b, pr(.2, .8)) + nrm * sd * (t.w / 2 + .9)
					if occAt(q.X, q.Y) < 2 then
						local s = pr(.5, .9)
						local gy = groundMin(q.X, q.Y, s)
						mk(V(s * 1.3, s * .7, s), CF(q.X, gy + s * .2, q.Y) * ANG(pr(-.2, .2), pr(0, 3), pr(-.2, .2)), (pr() < .5) and I.rockA or I.rockC, M.Slate, { name = "EdgeStone" }, cur)
						occCircle(q.X, q.Y, s, 2)
					end
				end
			end
		end
	end
end
-- test dokumu (yalniz yerel testte): patika orta cizgisi boyunca zemin kotu
if rawget(_G, "ISLAND_WALKDUMP") then
	for pi, t in ipairs(TRAIL) do
		for i = 1, #t.pts - 1 do
			local a, b = t.pts[i], t.pts[i + 1]
			local L = (b - a).Magnitude
			for k = 0, math.floor(L) do
				local q = a:Lerp(b, k / math.max(1, L))
				print(string.format("WALK %d %.2f %.2f %.2f", pi, q.X, groundY(q.X, q.Y), q.Y))
			end
		end
	end
end
-- duz alan aciklik zeminleri: yumusak, duzensiz kenarli disk (ucgen yelpaze), ustunde toprak lekeleri
do
	local function clearing(cxc, czc, R, y, seed)
		local f = model("Clearing", cur)
		local N = 72
		local pts = {}
		for i = 0, N - 1 do
			local a = i / N * 2 * PI
			local rr = R + (vnoise(math.cos(a) * 3 + seed, math.sin(a) * 3, 41) - .5) * 4.5
			pts[i] = Vector2.new(cxc + math.cos(a) * rr, czc + math.sin(a) * rr)
		end
		local C0 = Vector2.new(cxc, czc)
		for i = 0, N - 1 do
			breathe(20)
			triPrism(f, C0, pts[i], pts[(i + 1) % N], y, y + .06, I.dirtL, M.Ground, { name = "Clearing", noshadow = true })
		end
		occCircle(cxc, czc, R + 2.5, 1)
	end
	clearing(CAMP[1], CAMP[2], 32, YC, 0)
	clearing(TENTC[1], TENTC[2], 31, YT, 9)
	clearing(DEPOT[1], DEPOT[2], 12.5, flatY("depot"), 5)
end
-- aciklik ustundeki objeler
OBJ.GiantBonfire(W(CAMP[1], CAMP[2], 0, YC + .06), FOLD.Camp, { name = "Campfire", noclip = true })
claim(CAMP[1], CAMP[2], 25, 25, 0, 17, 3, 1, YC)
for i = 0, 9 do
	local a = i * 36 + 18
	local x, z = CAMP[1] + 16.6 * math.sin(RAD(a)), CAMP[2] + 16.6 * math.cos(RAD(a))
	OBJ.LogBench(W(x, z, a, YC + .06), FOLD.Camp, { l = 6.5, seed = 300 + i })
	claim(x, z, 6.8, 2.6, a, 2.4, 3, 1, YC)
end
OBJ.Bonfire(W(TENTC[1], TENTC[2], 0, YT + .06), FOLD.Tents, { name = "TentFirePit", R = 3.6, d = .7, H = 3.6, logs = 5, rb = 2.0, stones = 11, ss = .62, fire = 7, light = 26, seed = 12 })
claim(TENTC[1], TENTC[2], 9, 9, 0, 4, 3, 1, YT)
for i = 0, 3 do
	local a = i * 90 + 45
	local x, z = TENTC[1] + 7.2 * math.sin(RAD(a)), TENTC[2] + 7.2 * math.cos(RAD(a))
	OBJ.LogBench(W(x, z, a, YT + .06), FOLD.Tents, { l = 5, seed = 400 + i })
	claim(x, z, 5.3, 2.6, a, 2.4, 3, 1, YT)
end


-- ---------------------------------------------------------------- FENERLER + TABELALAR (patika kenarinda, zemine gomulu)
folder("Lamps")
local lampN = 0
local function lampAt(x, z, yaw, light)
	if occFreeCircle(x, z, 1.1) then
		local gy = groundMin(x, z, .9)
		local armC = W(x, z, yaw, gy + 7.6) * CF(0, 0, 1.6)
		if not GREG.free(obbOf(armC, V(1.6, 5.4, 3.8))) then return false end
		lampN = lampN + 1
		OBJ.LanternPost(W(x, z, yaw, gy - .3), cur, { light = light })
		claim(x, z, 1.8, 1.8, yaw, 11, 3, 1, gy)
		regBox(armC, V(1.6, 5.4, 3.8))
		return true
	end
end
do
	for pi, t in ipairs(TRAIL) do
		local acc = 0
		for i = 2, #t.pts - 1, 3 do
			local a, b = t.pts[i], t.pts[i + 1]
			local d = (b - a).Unit
			local nrm = Vector2.new(-d.Y, d.X)
			local sd = (i % 2 == 0) and 1 or -1
			local q = a + nrm * sd * (t.w / 2 + 1.6)
			local v = -nrm * sd
			if lampAt(q.X, q.Y, math.deg(math.atan2(v.X, v.Y)), (lampN % 2 == 0)) then acc = acc + 1 end
		end
	end
end
-- kavsak tabelalari: levhalar gercek hedeflere doner
local DEST = { tents = TENTC, food = { 50, -42 }, depot = { 15, -168 }, cave = { CM.X, CM.Y }, camp = CAMP, cabins = { -70, 72 } }
local function signDirs(x, z, list)
	local d = {}
	for _, k in ipairs(list) do table.insert(d, { kind = k, yaw = yawTo(x, z, DEST[k][1], DEST[k][2]) }) end
	return d
end
for _, q in ipairs({ { -63, 14, { "cabins", "camp", "food" } }, { -2, -96, { "camp", "depot", "tents" } }, { -86, -84, { "tents", "camp", "depot" } }, { 49, 56, { "cave", "camp", "cabins" } } }) do
	if occFreeCircle(q[1], q[2], 1.4) then
		local gy = groundMin(q[1], q[2], 1.0)
		OBJ.Signpost(W(q[1], q[2], 0, gy - .3), cur, signDirs(q[1], q[2], q[3]))
		claim(q[1], q[2], 9.6, 9.6, 0, 12, 3, 0, gy)
	end
end
-- seyir noktasi: bank + durbun (bati sirtinin onu)
do
	local y = flatY("look")
	OBJ.LogBench(W(-152, 64, 70, y), cur, { l = 6 })
	claim(-152, 64, 6.2, 1.8, 70, 2.6, 3, 1, y)
	OBJ.Telescope(W(-156, 71, 60, y), cur, { elev = 11 })
	claim(-156, 71, 3.4, 3.4, 60, 5.2, 3, 1, y)
end

-- ---------------------------------------------------------------- DEV AGACLAR (uzun dallar, dolgun yaprak)
folder("Trees")
local GIANTS = { { -160, 30, 1.0, 101 }, { -132, 140, .95, 102 }, { -180, -80, 1.0, 103 }, { -95, -170, 1.05, 104 }, { 150, -140, 1.0, 105 },
	{ 190, 50, .95, 106 }, { 40, 160, 1.0, 108 }, { 120, -45, .9, 109 }, { -70, -30, .95, 110 }, { 30, -110, .9, 111 }, { 200, -100, 1, 112 }, { -205, 0, 1, 113 },
	{ 95, 175, 1, 114 }, { 160, 20, 1, 115 }, { -20, 140, .9, 116 }, { -150, -20, .95, 117 }, { 85, 60, .9, 118 },
	{ -200, -130, .9, 119 }, { 60, -150, .95, 120 }, { -60, 160, .9, 121 }, { 180, -60, .9, 122 }, { -120, 40, .85, 123 }, { 130, 160, .9, 124 }, { -175, 100, .9, 125 } }
local nGiant = 0
local function tryGiant(x, z, s, sd, hollow)
	s = s * 1.42
	for tries = 0, 14 do
		local ox = (tries == 0) and 0 or (lcg(sd + tries)(-14, 14))
		local oz = (tries == 0) and 0 or (lcg(sd + tries * 7)(-14, 14))
		local px, pz = x + ox, z + oz
		if pointInPoly(insetPoly(GRASS, 10), px, pz) and occFreeCircle(px, pz, 8.5 * s) and trailDist(px, pz) > 5 then
			local gy = math.min(groundMin(px, pz, 4 * s), groundMin(px, pz, 6.5 * s), groundMin(px, pz, 9 * s))
			local m = OBJ.GiantTree(W(px, pz, (sd * 37) % 90, gy - .8), cur, s, sd, { hollow = hollow })
			if m then
				occCircle(px, pz, 5.6 * s, 4)
				occCircle(px, pz, 8 * s, .5)
				nGiant = nGiant + 1
				return true
			end
		end
	end
	return false
end
tryGiant(-26, 70, 1.0, 107, true)
for _, g in ipairs(GIANTS) do tryGiant(g[1], g[2], g[3], g[4]) end
do
	-- ek dev agaclar: tropik orman yogunlugu (bos kalan orman alanlarina)
	local gr = lcg(4040)
	for k = 1, 160 do
		if nGiant >= 17 then break end
		local x, z = gr(-215, 215), gr(-205, 205)
		if (x - CAMP[1]) ^ 2 + (z - CAMP[2]) ^ 2 > 55 ^ 2 then tryGiant(x, z, gr(.85, 1.0), 300 + k) end
	end
end
-- piknik: syn_x8 karakteri kareli ortu uzerinde oturur (duz alan "picnic"); cevresi bitkilerden korunur
do
	local px, pz = 156, -48
	local y = flatY("picnic")
	local pf = Instance.new("Folder")
	pf.Name = "Picnic"
	pf.Parent = MAP
	OBJ.PicnicScene(W(px, pz, 200, y), pf, { user = "syn_x8" })
	claim(px, pz, 10, 8.4, 200, 4, 3, 1, y)
	occCircle(px, pz, 6.5, 4)
end

-- ---------------------------------------------------------------- CAMLAR (otel tipi, orman kusaklari + sirt yamaclari)
do
	local r = lcg(2024)
	local GIN = insetPoly(GRASS, 6)
	local placed, tries = 0, 0
	while placed < 130 and tries < 9000 do
		tries = tries + 1
		breathe(400)
		local x, z = r(-225, 225), r(-215, 215)
		-- yogunluk: sirtlara yakin + kenar ormani daha yogun, kamp cevresi seyrek
		local rd = 1e9
		for _, rg in ipairs(RIDGES) do for i = 1, #rg - 1 do rd = math.min(rd, segDist(x, z, rg[i][1], rg[i][2], rg[i + 1][1], rg[i + 1][2])) end end
		local edge = distToPoly(GRASS, x, z)
		local pref = math.max(math.exp(-(rd / 30) ^ 2), (edge < 40) and .7 or 0, (vnoise(x / 40, z / 40, 77) > .55) and .8 or .15)
		local s = r(.85, 1.45)
		if r() < pref and pointInPoly(GIN, x, z) and occFreeCircle(x, z, 4.8) and trailDist(x, z) > 6.6 * s + .5 then
			local gy = groundMin(x, z, 1.2 * s)
			local m = OBJ.Conifer(W(x, z, r(0, 90), gy - .3), cur, s, 3000 + tries)
			if m then
				placed = placed + 1
				occCircle(x, z, 3, 4)
				occCircle(x, z, 7 * s, 2)
				occCircle(x, z, 9 * s, .5)
			end
		end
	end
	print("[Ada] cam", placed, tries)
end

-- ---------------------------------------------------------------- KAYA OBEKLERI, CALILAR, EGRELTILER, CICEKLER, OTLAR
folder("Plants")
occCircle(110, 100, 46, 6)
for _, q in ipairs({ { 46, -24 }, { -106, -112 }, { -3, -96 }, { -66, 26 }, { 31, 18 }, { -72, 46 }, { -36, 20 } }) do occCircle(q[1], q[2], 2.6, 3) end
do
	local nrm = Vector2.new(cdir.Y, -cdir.X)
	for t = -6, CLen + 2, 2 do
		local p = CM + cdir * t
		occCircle(p.X, p.Y, 9, 6)
	end
end
do
	local r = lcg(555)
	local GIN = insetPoly(GRASS, 3)
	local function onIsland(x, z) return pointInPoly(GIN, x, z) end
	-- kaya obekleri (birbirine giren 2-4 dev blok)
	local nR, tries = 0, 0
	while nR < 36 and tries < 9000 do
		tries = tries + 1
		breathe(400)
		local x, z = r(-230, 235), r(-222, 218)
		local s = r(.9, 1.7)
		if onIsland(x, z) and occFreeCircle(x, z, 4 * s + 1, .5) and trailDist(x, z) > 6 * s and GREG.free(obbOf(W(x, z, 0, groundY(x, z) + 3 * s), V(12 * s, 6 * s, 12 * s))) then
			boulderCluster(FOLD.Plants, x, z, s)
			nR = nR + 1
		end
	end
	-- kesik kutukler, devrik kutukler, mantarlar (orman tabani)
	local nS, nL, nM = 0, 0, 0
	tries = 0
	while nS < 30 and tries < 4000 do
		tries = tries + 1
		breathe(300)
		local x, z = r(-220, 220), r(-210, 210)
		local s = r(.8, 1.3)
		if onIsland(x, z) and occFreeCircle(x, z, 5.4 * s, .5) and GREG.free(obbOf(W(x, z, 0, groundY(x, z) + .6), V(9 * s, 3.6, 9 * s))) then
			local gy = groundMin(x, z, 1.4 * s)
			local m, rad = OBJ.TreeStump(W(x, z, r(0, 90), gy - .15), cur, s, 7000 + tries)
			occCircle(x, z, rad, 2)
			nS = nS + 1
		end
	end
	tries = 0
	while nL < 22 and tries < 4000 do
		tries = tries + 1
		breathe(300)
		local x, z = r(-215, 215), r(-205, 205)
		local L = r(7, 13)
		local a = r(0, 2 * PI)
		local d = r(1.3, 2.0)
		local ax, az = x - math.cos(a) * L / 2, z - math.sin(a) * L / 2
		local bx, bz = x + math.cos(a) * L / 2, z + math.sin(a) * L / 2
		local okL = onIsland(ax, az) and onIsland(bx, bz) and trailDist(x, z) > L / 2 + 2
		for t = 0, 4 do okL = okL and occFreeCircle(ax + (bx - ax) * t / 4, az + (bz - az) * t / 4, d / 2 + 1.2) end
		if okL and GREG.free(obbOf(CFrame.lookAt(V(x, groundY(x, z) + d / 2, z), V(bx, groundY(x, z) + d / 2, bz)), V(d + 1, d + 2, L + 1))) then
			local ya, yb = groundMin(ax, az, d / 2), groundMin(bx, bz, d / 2)
			local ym = groundMin(x, z, d / 2)
			if math.abs(ya - yb) < 3 then
				local sink = .3
				local pa = V(ax, ya + d / 2 - sink, az)
				local pb = V(bx, yb + d / 2 - sink, bz)
				local mid = (pa + pb) / 2
				if mid.Y - d / 2 > ym + .1 then pa = pa - V(0, mid.Y - d / 2 - ym + .1, 0) pb = pb - V(0, mid.Y - d / 2 - ym + .1, 0) end
				OBJ.FallenLog(cur, pa, pb, d, 8000 + tries)
				regBox(CFrame.lookAt((pa + pb) / 2, pb), V(d + 1.6, d + .6, L + .2))
				for t = 0, 4 do occCircle(ax + (bx - ax) * t / 4, az + (bz - az) * t / 4, d / 2 + 1, 2) end
				nL = nL + 1
			end
		end
	end
	tries = 0
	while nM < 70 and tries < 5000 do
		tries = tries + 1
		breathe(300)
		local x, z = r(-220, 220), r(-210, 210)
		if onIsland(x, z) and occFreeCircle(x, z, 1.8, .5) and GREG.free(obbOf(W(x, z, 0, groundY(x, z) + .6), V(3, 1.2, 1.4))) then
			local gy = groundMin(x, z, 1.2)
			OBJ.Mushrooms(W(x, z, r(0, 90), gy - .05), cur, 9000 + tries)
			occCircle(x, z, 1.4, 2)
			nM = nM + 1
		end
	end
	print("[Ada] kutuk", nS, "devrik", nL, "mantar", nM)
	-- dev yaprakli orman alti bitkileri (yogun tropik orman hissi; noclip)
	local nJ = 0
	tries = 0
	while nJ < 150 and tries < 12000 do
		tries = tries + 1
		breathe(400)
		local x, z = r(-225, 225), r(-215, 215)
		local s = r(.85, 1.3)
		local gy0 = groundY(x, z)
		if onIsland(x, z) and trailDist(x, z) > 4 and occFreeCircle(x, z, 3.5 * s, .5) and GREG.free(obbOf(W(x, z, 0, gy0 + 2.4 * s), V(7.8 * s, 4.4 * s, 7.8 * s))) then
			local gy = groundMin(x, z, .4)
			OBJ.JunglePlant(W(x, z, r(0, 90), gy), cur, s, 6100 + tries)
			occCircle(x, z, 3.6 * s, 2)
			regBox(W(x, z, 0, gy0 + 2.4 * s), V(7.4 * s, 4.4 * s, 7.4 * s))
			nJ = nJ + 1
		end
	end
	print("[Ada] orman alti bitkisi", nJ)
	-- calilar (noclip, 2-4 parca)
	local nB = 0
	tries = 0
	while nB < 470 and tries < 22000 do
		tries = tries + 1
		breathe(400)
		local x, z = r(-225, 225), r(-215, 215)
		local s = r(.8, 1.5)
		local gy0 = groundY(x, z)
		if onIsland(x, z) and occFreeCircle(x, z, 2.2 * s + .6, .5) and GREG.free(obbOf(W(x, z, 0, gy0 + 1.0 * s), V(3.6 * s, 3.4 * s, 3.6 * s))) then
			local gy = groundMin(x, z, 1.2 * s)
			local m, rad = OBJ.Bush(W(x, z, r(0, 90), gy - .25), cur, s, 1200 + tries)
			occCircle(x, z, rad, 2)
			nB = nB + 1
		end
	end
	-- egreltiler
	local nF = 0
	tries = 0
	while nF < 230 and tries < 16000 do
		tries = tries + 1
		breathe(400)
		local x, z = r(-225, 225), r(-215, 215)
		local gy = groundMin(x, z, 2)
		if onIsland(x, z) and occFreeCircle(x, z, 3.0, .5) and GREG.free(obbOf(W(x, z, 0, gy + 1), V(4.4, 2, 4.4))) then
			OBJ.Fern(W(x, z, r(0, 90), gy - .1), cur, 2000 + tries)
			occCircle(x, z, 2.2, 2)
			nF = nF + 1
		end
	end
	-- cicek obekleri
	local nP = 0
	tries = 0
	while nP < 95 and tries < 8000 do
		tries = tries + 1
		breathe(400)
		local gx, gz = r(-220, 220), r(-210, 210)
		if onIsland(gx, gz) and occFreeCircle(gx, gz, 2.4, .5) then
			local col = FLOWER[irand(r, 1, #FLOWER)]
			local fkind = irand(r, 1, 4)
			for _ = 1, irand(r, 4, 7) do
				local x, z = gx + r(-2, 2), gz + r(-2, 2)
				if occFreeCircle(x, z, 1.0, .5) and GREG.free(obbOf(W(x, z, 0, groundY(x, z) + .8), V(1, 1.8, 1))) then
					local gy = groundMin(x, z, .5)
					OBJ.Flower(W(x, z, r(0, 360), gy - .1), cur, col, r(.9, 1.7), fkind)
					occCircle(x, z, .85, 2)
				end
			end
			nP = nP + 1
		end
	end
	-- ot obekleri (yogun)
	local nT = 0
	tries = 0
	while nT < 1150 and tries < 50000 do
		tries = tries + 1
		breathe(400)
		local x, z = r(-228, 228), r(-215, 215)
		if onIsland(x, z) and occFreeCircle(x, z, 1.6, .5) and GREG.free(obbOf(W(x, z, 0, groundY(x, z) + .6), V(1.3, 2.4, 1.3))) then
			local gy = groundMin(x, z, .5)
			OBJ.Tuft(W(x, z, r(0, 90), gy - .08), cur, 5000 + tries, (r() < .25) and 1.5 or 1)
			occCircle(x, z, 1.05, 2)
			nT = nT + 1
		end
	end
	print(string.format("[Ada] kaya %d cali %d egrelti %d cicek obegi %d ot %d serit %d fener %d", nR, nB, nF, nP, nT, nStrip, lampN))
end
print(string.format("[Ada] dev agac %d", nGiant))

-- =====================================================================================================
-- GORUNMEZ BARIYERLER: sinir yarlarinin onunde kesintisiz duvar + tirmanilabilir kayalarin ustunu kapatan sutunlar
-- =====================================================================================================
local function buildBarriers()
	local BAR = Instance.new("Folder")
	BAR.Name = "Barriers"
	BAR.Parent = MAP
	local TOPY = 260
	local function inv(size, cf, name)
		local p = mk(size, cf, C.white, M.SmoothPlastic, { tr = 1, nq = true, noshadow = true, name = name }, BAR)
		p.CanTouch = false
		return p
	end
	-- 1) SINIR DUVARI: RINGPOLY boyunca kalin (4 stud), cok yuksek gorunmez duvar. Ic yuzu tam sinir cizgisinde.
	local n = #RINGPOLY
	for i = 1, n do
		local a, b = RINGPOLY[i], RINGPOLY[i % n + 1]
		local d = (b - a).Unit
		local out = Vector2.new(d.Y, -d.X)
		local L = (b - a).Magnitude
		local mid = (a + b) / 2 + out * 2
		local yb = -12
		inv(V(4, TOPY - yb, L + 6), CFrame.lookAt(V(mid.X, (TOPY + yb) / 2, mid.Y), V(mid.X + d.X, (TOPY + yb) / 2, mid.Y + d.Y)), "Barrier_Ring")
	end
	-- 2) KAYA KORUYUCULARI: tirmanilabilir kaya kutlelerinin (dag, sirtlar, sinir yarlari, magara agzi/kabugu)
	-- 1 studluk izgarada zemin + 0.6 .. +12 bandindaki ayak izi bulunur; dolu hucreler dikdortgenlere birlestirilir
	-- ve zeminden TOPY'ye kadar gorunmez sutun olur. Boylece hicbir kayanin ustune cikilamaz; kayanin disindaki
	-- yurunebilir alan etkilenmez (sapma en fazla yarim stud).
	local mark, gyc = {}, {}
	local function key(ix, iz) return (ix + 600) * 2048 + (iz + 600) end
	local function gy(ix, iz)
		local k = key(ix, iz)
		local v = gyc[k]
		if not v then v = groundY(ix + .5, iz + .5); gyc[k] = v end
		return v
	end
	-- magara bosluklarinin (koridor, oda, yan girinti) tabani: koruyucu sutun konmaz (tavan kayalari bandin icinde kalsa bile)
	local function inVoid(x, z)
		for _, v in ipairs(VOIDS) do
			local lp = v.cf:PointToObjectSpace(V(x, v.cf.Position.Y, z))
			if math.abs(lp.X) <= v.size.X / 2 + .2 and math.abs(lp.Z) <= v.size.Z / 2 + .2 then return true end
		end
		return false
	end
	local X0, X1, Z0, Z1 = 1e9, -1e9, 1e9, -1e9
	local BANDY = { .4, 1.2, 2, 2.8, 3.5, 4.2, 5, 5.8, 6.5, 7.2, 8, 9, 10, 11, 12 }
	for _, r in ipairs(ROCKLIST) do
		breathe(40)
		local cf, hs = r.cf, r.size / 2
		local xa, xb, za, zb = 1e9, -1e9, 1e9, -1e9
		for _, sx in ipairs({ -1, 1 }) do for _, sy in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
			local w = cf * V(sx * hs.X, sy * hs.Y, sz * hs.Z)
			xa, xb, za, zb = math.min(xa, w.X), math.max(xb, w.X), math.min(za, w.Z), math.max(zb, w.Z)
		end end end
		for ix = math.floor(xa), math.ceil(xb) do
			for iz = math.floor(za), math.ceil(zb) do
				local k = key(ix, iz)
				if not mark[k] and not inVoid(ix + .5, iz + .5) then
					local g = gy(ix, iz)
					local hitc = false
					for _, q in ipairs({ { .5, .5 }, { .02, .02 }, { .98, .02 }, { .02, .98 }, { .98, .98 }, { .5, .02 }, { .5, .98 }, { .02, .5 }, { .98, .5 } }) do
						for _, dy in ipairs(BANDY) do
							local lp = cf:PointToObjectSpace(V(ix + q[1], g + dy, iz + q[2]))
							if math.abs(lp.X) <= hs.X and math.abs(lp.Y) <= hs.Y and math.abs(lp.Z) <= hs.Z then hitc = true break end
						end
						if hitc then break end
					end
					if hitc then
						mark[k] = true
						X0, X1, Z0, Z1 = math.min(X0, ix), math.max(X1, ix), math.min(Z0, iz), math.max(Z1, iz)
					end
				end
			end
		end
	end
	local done, nG = {}, 0
	for iz = Z0, Z1 do
		breathe(X1 - X0)
		for ix = X0, X1 do
			local k = key(ix, iz)
			if mark[k] and not done[k] then
				local w = 1
				while mark[key(ix + w, iz)] and not done[key(ix + w, iz)] do w = w + 1 end
				local h = 1
				while true do
					local ok = true
					for jx = ix, ix + w - 1 do
						local k2 = key(jx, iz + h)
						if not mark[k2] or done[k2] then ok = false break end
					end
					if not ok then break end
					h = h + 1
				end
				local gmin = 1e9
				for jz = iz, iz + h - 1 do for jx = ix, ix + w - 1 do done[key(jx, jz)] = true; gmin = math.min(gmin, gy(jx, jz)) end end
				local yb = gmin - 2
				inv(V(w, TOPY - yb, h), CF(ix + w / 2, (TOPY + yb) / 2, iz + h / 2), "RockGuard")
				nG = nG + 1
			end
		end
	end
	print("[Ada] kaya koruyucu sutun", nG, "kaya", #ROCKLIST)
end
buildBarriers()

-- orman havasi: hafif polen / toz zerrecikleri (birkac hacim yayici; dusuk oran, mobilde ucuz)
do
	local AT = Instance.new("Folder")
	AT.Name = "ForestAtmos"
	AT.Parent = MAP
	for _, q in ipairs({ { -10, -25 }, { -100, 60 }, { -115, -105 }, { 50, -40 }, { 20, 90 }, { -160, 0 }, { 150, -60 }, { 60, 150 } }) do
		local y = groundY(q[1], q[2]) + 6
		local p = mk(V(70, 10, 70), CF(q[1], y, q[2]), C.white, M.SmoothPlastic, { nc = true, nq = true, tr = 1, noshadow = true, name = "PollenVolume" }, AT)
		p.CanTouch = false
		local pe = Instance.new("ParticleEmitter")
		pe.Shape = Enum.ParticleEmitterShape.Box
		pe.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
		pe.Rate = 5
		pe.Lifetime = NumberRange.new(8, 12)
		pe.Speed = NumberRange.new(.2, .6)
		pe.SpreadAngle = Vector2.new(180, 180)
		pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(.2, .12), NumberSequenceKeypoint.new(.8, .1), NumberSequenceKeypoint.new(1, 0) })
		pe.Transparency = NumberSequence.new(.25)
		pe.LightEmission = .6
		pe.Color = ColorSequence.new(Color3.fromRGB(255, 246, 210))
		pe.RotSpeed = NumberRange.new(-20, 20)
		pe.Parent = p
	end
	-- yer sisi: orman ici alcak, yavas suruklenen nem bulutlari (tropik orman havasi)
	for _, q in ipairs({ { -170, -60 }, { -60, -150 }, { 100, -125 }, { 175, -10 }, { 150, 60 }, { -150, 130 }, { 40, 170 }, { -60, 160 }, { -190, 40 }, { 190, -140 }, { -40, 60 }, { 110, 20 } }) do
		local y = groundY(q[1], q[2]) + 3
		local p = mk(V(76, 4, 76), CF(q[1], y, q[2]), C.white, M.SmoothPlastic, { nc = true, nq = true, tr = 1, noshadow = true, name = "MistVolume" }, AT)
		p.CanTouch = false
		local pe = Instance.new("ParticleEmitter")
		pe.Name = "GroundMist"
		pe.Texture = "rbxasset://textures/particles/smoke_main.dds"
		pe.Shape = Enum.ParticleEmitterShape.Box
		pe.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
		pe.Rate = 1.4
		pe.Lifetime = NumberRange.new(14, 20)
		pe.Speed = NumberRange.new(.3, .9)
		pe.SpreadAngle = Vector2.new(180, 10)
		pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 16), NumberSequenceKeypoint.new(1, 30) })
		pe.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(.3, .86), NumberSequenceKeypoint.new(.7, .88), NumberSequenceKeypoint.new(1, 1) })
		pe.Color = ColorSequence.new(Color3.fromRGB(226, 236, 224))
		pe.RotSpeed = NumberRange.new(-6, 6)
		pe.Rotation = NumberRange.new(0, 360)
		pe.Parent = p
	end
end

-- BEYAZ PARILTI (specular glint taklidi): kisa omurlu, kucuk, toplamali (LightEmission 1) yildiz parcaciklari.
-- Yalnizca uygun yuzeylerde ve cok dusuk oranla: kristal yuzleri, baltanin bilenmis agzi, gunesli cayirlarda cig.
local function buildSparkles()
	if not CONFIG.Sparkles then return end
	local tex = (CONFIG.SparkleTexture ~= "" and CONFIG.SparkleTexture) or nil
	local function spark(part, rate, size, col, life)
		local pe = Instance.new("ParticleEmitter")
		pe.Name = "WhiteSparkle"
		if tex then pe.Texture = tex end
		if tex and CONFIG.SparkleFlipbook then
			pe.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
			pe.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
		end
		pe.Rate = rate
		pe.Lifetime = NumberRange.new(life * .7, life)
		pe.Speed = NumberRange.new(0, 0)
		pe.LockedToPart = true
		pe.LightEmission = 1
		pe.LightInfluence = 0
		pe.Brightness = 1.4
		pe.ZOffset = .4
		pe.Rotation = NumberRange.new(0, 90)
		pe.RotSpeed = NumberRange.new(-25, 25)
		pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(.45, size), NumberSequenceKeypoint.new(1, 0) })
		pe.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(.4, .05), NumberSequenceKeypoint.new(1, 1) })
		pe.Color = ColorSequence.new(col or Color3.new(1, 1, 1))
		pe.Parent = part
		return pe
	end
	local n = 0
	for _, d in ipairs(MAP:GetDescendants()) do
		if d:IsA("Model") and d.Name == "CrystalFormation" then
			local c = d:FindFirstChild("Crystal")
			if c then spark(c, 1.2, .55, Color3.new(1, 1, 1):Lerp(c.Color, .25), .55); n = n + 1 end
		elseif d:IsA("BasePart") and d.Name == "AxeBevel" and not d.Parent:FindFirstChild("WhiteSparkleMark") then
			local mk2 = Instance.new("BoolValue")
			mk2.Name = "WhiteSparkleMark"
			mk2.Parent = d.Parent
			spark(d, .3, .45, nil, .5); n = n + 1
		end
	end
	-- cig parlamalari: acik, gunesli cayir lekeleri (zemine teget ince gorunmez hacim)
	local SP = Instance.new("Folder")
	SP.Name = "Sparkles"
	SP.Parent = MAP
	for _, q in ipairs({ { 30, 8 }, { -50, -60 }, { -30, 40 }, { 60, 20 }, { -85, -40 } }) do
		local y = groundY(q[1], q[2]) + .35
		local p = mk(V(26, .5, 26), CF(q[1], y, q[2]), C.white, M.SmoothPlastic, { nc = true, nq = true, tr = 1, noshadow = true, name = "DewGlints" }, SP)
		p.CanTouch = false
		local pe = spark(p, 2.2, .26, Color3.fromRGB(255, 252, 240), .4)
		pe.Shape = Enum.ParticleEmitterShape.Box
		pe.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
		n = n + 1
	end
	print("[Ada] parilti yayici", n)
end
buildSparkles()


-- =====================================================================================================
-- ISARETLER + KAYIT
-- =====================================================================================================
local org = mk(V(1, 1, 1), CF(), C.white, M.Metal, { nc = true, nq = true, tr = 1, name = "IslandOrigin" }, MAP)
MAP.PrimaryPart = org
MAP:SetAttribute("BuildOrigin", O)
tag(MAP, "IslandMapRoot")
local spf = Instance.new("Folder")
spf.Name = "Spawn"
spf.Parent = MAP
local SPAWNS = { -- 15 dogma noktasi: kamp atesinin cevresi, patikalar, kameriye, cadir alani
	{ -10.0, 0.5, 0 }, { 5.0, -4.4, 36 }, { 14.3, -17.1, 72 }, { -10.0, -50.5, 180 }, { -25.0, -45.6, 216 }, { -34.3, -32.9, 252 }, { -34.3, -17.1, 288 }, { -25.0, -4.4, 324 },
	{ 46, -24, 180 }, { -106, -112, 0 }, { -3, -96, 0 }, { -66, 26, 180 }, { 31, 18, 200 }, { -72, 46, 150 }, { -36, 20, 30 },
}
for _, s in ipairs(SPAWNS) do
	local p = mk(V(2, 1, 1), CF(s[1], groundY(s[1], s[2]) + 3, s[2]) * ANG(0, RAD(s[3]), 0), C.white, M.Metal,
		{ nc = true, nq = true, tr = 1, name = "Spawner" }, spf)
	p.CanTouch = false
end

-- ISIK PROFILI (her iki modda haritanin icinde): canli, hafif sisli tropik orman sabahi; saat sabit 9:40
-- MapsAtmosphere bu klasorun ozniteliklerini Lighting'e, icindeki efektleri Lighting'in altina kopyalayabilir.
do
	local LP = Instance.new("Configuration")
	LP.Name = "LightingProfile"
	local A = {
		ClockTime = 9.65, GeographicLatitude = 18, Brightness = 3.4, ExposureCompensation = .18,
		Ambient = Color3.fromRGB(70, 92, 66), OutdoorAmbient = Color3.fromRGB(124, 152, 112),
		ColorShift_Top = Color3.fromRGB(255, 230, 186), ColorShift_Bottom = Color3.fromRGB(60, 104, 56),
		EnvironmentDiffuseScale = 1, EnvironmentSpecularScale = .9, GlobalShadows = true, ShadowSoftness = .12,
	}
	for k, v in pairs(A) do LP:SetAttribute(k, v) end
	local at = Instance.new("Atmosphere")
	at.Density, at.Offset, at.Glare, at.Haze = .43, .22, .55, 2.4
	at.Color, at.Decay = Color3.fromRGB(196, 222, 184), Color3.fromRGB(84, 128, 78)
	at.Parent = LP
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Brightness, cc.Contrast, cc.Saturation = .03, .2, .36
	cc.TintColor = Color3.fromRGB(240, 255, 232)
	cc.Parent = LP
	local bl = Instance.new("BloomEffect")
	bl.Intensity, bl.Size, bl.Threshold = .7, 28, 1.25
	bl.Parent = LP
	local sr = Instance.new("SunRaysEffect")
	sr.Intensity, sr.Spread = .22, .62
	sr.Parent = LP
	local dof = Instance.new("DepthOfFieldEffect")
	dof.FarIntensity, dof.FocusDistance, dof.InFocusRadius, dof.NearIntensity = .22, 55, 60, 0
	dof.Parent = LP
	LP:SetAttribute("CloudCover", .55)
	LP:SetAttribute("CloudDensity", .7)
	LP:SetAttribute("CloudColor", Color3.fromRGB(244, 250, 242))
	LP.Parent = MAP
end

local parent = CONFIG.ParentTo
local old = parent:FindFirstChild("IslandMap")
if old then old:Destroy() end
MAP.Parent = parent
if not CONFIG.TeleportToLobby then
	-- Command Bar: Ctrl+Z ile geri alinabilsin
	pcall(function() game:GetService("ChangeHistoryService"):SetWaypoint("IslandMap kuruldu") end)
end
print(string.format("[Ada] Harita hazir -> %s.IslandMap | parca: %d | isik: %d", parent:GetFullName(), made, NLIGHT))

-- (yalnizca LocalScript onizlemesi) kapilari istemcide calistir: oyunda bu isi MapRuntimeServer yapar
if CONFIG.TeleportToLobby and RunService:IsClient() then
	local TweenService = game:GetService("TweenService")
	for _, d in ipairs(MAP:GetDescendants()) do
		if d:IsA("Model") and CollectionService:HasTag(d, "IslandDoor") and d:FindFirstChild("DoorPrompt") then
			local leaves = {}
			for _, lf in ipairs(d:GetChildren()) do
				if lf:IsA("Model") and lf.PrimaryPart then
					table.insert(leaves, { m = lf, closed = lf:GetPivot(), phi = lf:GetAttribute("Phi"), slide = lf:GetAttribute("Slide") })
				end
			end
			local pr = Instance.new("ProximityPrompt")
			pr.ActionText = "Open"
			pr.ObjectText = "Door"
			pr.MaxActivationDistance = 8
			pr.RequiresLineOfSight = false
			pr.HoldDuration = 0
			pr.Parent = d.DoorPrompt
			local alpha = Instance.new("NumberValue")
			local open, tw = false, nil
			alpha.Changed:Connect(function(x)
				for _, L in ipairs(leaves) do
					if typeof(L.slide) == "Vector3" then L.m:PivotTo(L.closed + L.slide * x)
					else L.m:PivotTo(L.closed * CFrame.Angles(0, (L.phi or 0) * x, 0)) end
				end
			end)
			pr.Triggered:Connect(function()
				open = not open
				pr.ActionText = open and "Close" or "Open"
				if tw then tw:Cancel() end
				local slide = typeof(leaves[1] and leaves[1].slide) == "Vector3"
				tw = TweenService:Create(alpha, TweenInfo.new(slide and .9 or .5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Value = open and 1 or 0 })
				tw:Play()
			end)
		end
	end

	if CONFIG.PreviewLighting then
		-- onizleme: haritadaki LightingProfile'i Lighting'e uygula
		local L = game:GetService("Lighting")
		pcall(function() L.Technology = Enum.Technology.Future end)
		local LP = MAP.LightingProfile
		for k, v in pairs(LP:GetAttributes()) do
			if k:sub(1, 5) ~= "Cloud" then pcall(function() L[k] = v end) end
		end
		pcall(function()
			local cl = workspace.Terrain:FindFirstChildOfClass("Clouds") or Instance.new("Clouds")
			cl.Cover, cl.Density, cl.Color = LP:GetAttribute("CloudCover"), LP:GetAttribute("CloudDensity"), LP:GetAttribute("CloudColor")
			cl.Parent = workspace.Terrain
		end)
		for _, c in ipairs(L:GetChildren()) do
			if c:IsA("Atmosphere") or c:IsA("PostEffect") or c:IsA("Sky") then c:Destroy() end
		end
		for _, c in ipairs(LP:GetChildren()) do c:Clone().Parent = L end
	end

	local plr = Players.LocalPlayer
	local ch = plr and (plr.Character or plr.CharacterAdded:Wait())
	local hrp = ch and ch:WaitForChild("HumanoidRootPart", 10)
	if hrp then hrp.CFrame = O * CF(SPAWNS[1][1], groundY(SPAWNS[1][1], SPAWNS[1][2]) + 3.2, SPAWNS[1][2]) * ANG(0, RAD(SPAWNS[1][3]), 0) end
end

