--[[
	OFIS HARITASI (TEK KAT)  |  LocalScript
	StarterPlayer > StarterPlayerScripts icine LocalScript olarak koyun; oyuna girince harita sizin istemcinizde kurulur.

	Plan (ust gorunus, kuzey = +Z):
	  - Giris / resepsiyon (guney orta) -> genis koridor kuzeye (T'nin govdesi)
	  - Dogu-bati ana koridor (T'nin kolu) -> iki ucundan kuzeye uzanan kollar (U)
	  - Odalar: calisma odasi (U'nun ortasi), toplanti odasi, mudur odasi, arsiv, kadin WC, erkek WC,
	    dekoratif (calismayan) asansor
	  - Tavan 15 stud: R6 karakter ziplasa da tavana degmez. Kapi bosluklari 5.5 stud (R6 rahat gecer).
	Kurallar: kapi onlerinde esya yok, parcalar ic ice gecmez (yalnizca yuzeyleri temas eder), plastik
	malzeme yok, yazi yok. Dis camlar kirilabilir (GlassBreak); arkalari gorunmez bariyerle kapali.
	Calisan kisimlar (kapi ac/kapa vb.) MapRuntimeServer / MapRuntimeClient scriptlerindedir.
	Etiketler: OfficeMapRoot (kok), OfficeDoor (kapilar)
]]

local CONFIG = {
	Origin = Vector3.new(0, 1200, 0), -- haritanin merkezi (zemin kaplamasi alti)
	Lights = true,                    -- tavan lambalarina isik
	LightEvery = 2,                   -- her N tavan panelinden birine isik (performans)
	YieldEvery = 800,                 -- Studio / istemci donmasin diye arada bir bekler
	ParentTo = Workspace,
	TeleportToLobby = true,   -- (LocalScript) kurulunca karakteri lobiye isinla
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
local O = CF(CONFIG.Origin)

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
}

-- ------------------------------------------------------------ yapilandirma
local FH = 0.2      -- zemin kaplamasi ust yuzu (yurunen yuzey)
local CH = 15       -- tavan alt yuzu (R6 ziplama tepe noktasi ~12.2)
local WH = 15.4     -- duvar ust kotu = tavan dosemesi ust kotu
local DH = 9.6      -- kapi boslugu yuksekligi
local JT = 0.25     -- kapi / pencere kasasi kalinligi

-- ------------------------------------------------------------ parca olusturma
local MAP = Instance.new("Model")
MAP.Name = "OfficeMap"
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

local function model(name, parent)
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent or cur
	return m
end

-- zemin uzerinde yerlesim: x, z (harita), yaw derece. Objeler -Z yonune "bakar".
local function at(x, z, yaw, y)
	return CF(x, y or FH, z) * ANG(0, RAD(yaw or 0), 0)
end

local function tag(inst, name) CollectionService:AddTag(inst, name) end


-- =====================================================================================================
-- YAPI: plan verisi
-- =====================================================================================================
-- Odalar (ic olculer; zemin kaplamasi / tavan / supurgelik bu dikdortgenlerden uretilir)
local ROOMS = {
	lobby   = { -39.5, 39.5, -55, -34.5, floor = { C.charcoal, M.Marble }, wall = C.terracotta },
	manager = { -63, -40.5, -55, -34.5, floor = { C.walnut, M.Planks }, wall = C.bottle },
	stem    = { -6.5, 6.5, -34.5, -7.5, floor = { C.terrazzo, M.Granite }, wall = C.sage },
	bar     = { -63, 63, -7.5, 5.5, floor = { C.terrazzo, M.Granite }, wall = C.sage },
	armW    = { -63, -50.5, 5.5, 55, floor = { C.terrazzo, M.Granite }, wall = C.sage },
	armE    = { 50.5, 63, 5.5, 55, floor = { C.terrazzo, M.Granite }, wall = C.sage },
	work    = { -49.5, 49.5, 6.5, 55, floor = { C.indigo, M.Carpet }, wall = C.mustard },
	wcW     = { -25.5, -7.5, -33.5, -8.5, floor = { C.tileW, M.Tile }, wall = C.coral },
	wcM     = { 7.5, 25.5, -33.5, -8.5, floor = { C.tileM, M.Tile }, wall = C.cobalt },
	archive = { -63, -26.5, -33.5, -8.5, floor = { C.concrete, M.Concrete }, wall = C.ochre },
	meeting = { 26.5, 63, -33.5, -8.5, floor = { C.oak, M.Planks }, wall = C.burgundy },
}
local SHUT = C.gray -- kapali teknik hacim (gorunmez)

-- Duvar bosluklari: { a0, a1, y0, y1, kind }
local function door(a0, a1) return { a0, a1, 0, DH, "door" } end
local function win(a0, a1, sill, head) return { a0, a1, sill or 3, head or 12, "win" } end

-- Duvarlar: axis = duvarin uzandigi eksen, band = kalinlik araligi (diger eksende), a = uzunluk araligi,
-- lo / hi = kalinligin alt / ust yarisinin renk araliklari { {bas, son, renk, malzeme}, ... }
local WALLS = {
	-- DIS DUVARLAR (dis yari: kaplama; ic yari: odanin boyasi)
	{ name = "Ext_S", axis = "x", band = { -56, -55 }, a = { -64, 64 }, ext = "lo",
		lo = { { -64, 64, C.brick, M.Brick } },
		hi = { { -64, -40, C.bottle, M.Plaster }, { -40, 40, C.terracotta, M.Plaster }, { 40, 64, SHUT, M.Concrete } },
		open = { win(-60, -53), win(-50, -43.5), win(-38, -31, 1.5), win(-29, -22, 1.5), win(-20, -13, 1.5),
			{ -6, 6, 0, DH, "entrance" }, win(13, 20, 1.5), win(22, 29, 1.5), win(31, 38, 1.5) } },
	{ name = "Ext_N", axis = "x", band = { 55, 56 }, a = { -64, 64 }, ext = "hi",
		hi = { { -64, 64, C.brick, M.Brick } },
		lo = { { -64, -50, C.sage, M.Plaster }, { -50, 50, C.mustard, M.Plaster }, { 50, 64, C.sage, M.Plaster } },
		open = { win(-60, -53.5), win(-46, -38), win(-34, -26), win(-22, -14), win(-10, -2), win(2, 10), win(14, 22),
			win(26, 34), win(38, 46), win(53.5, 60) } },
	{ name = "Ext_W", axis = "z", band = { -64, -63 }, a = { -55, 55 }, ext = "lo",
		lo = { { -55, 55, C.brick, M.Brick } },
		hi = { { -55, -34, C.bottle, M.Plaster }, { -34, -8, C.ochre, M.Plaster }, { -8, 55, C.sage, M.Plaster } },
		open = { win(-52, -45.5), win(-43.5, -37), win(-30, -24, 5), win(-19, -13, 5), win(-5, 3), win(10, 17),
			win(21, 28), win(32, 39), win(43, 50) } },
	{ name = "Ext_E", axis = "z", band = { 63, 64 }, a = { -55, 55 }, ext = "hi",
		hi = { { -55, 55, C.brick, M.Brick } },
		lo = { { -55, -34, SHUT, M.Concrete }, { -34, -8, C.burgundy, M.Plaster }, { -8, 55, C.sage, M.Plaster } },
		open = { win(-31, -24.5), win(-22, -15.5), win(-5, 3), win(10, 17), win(21, 28), win(32, 39), win(43, 50) } },

	-- IC DUVARLAR (her yari kendi odasinin rengini tasir)
	{ name = "Lobby_N_W", axis = "x", band = { -34.5, -33.5 }, a = { -63, -6.5 },
		lo = { { -63, -40, C.bottle, M.Plaster }, { -40, -6.5, C.terracotta, M.Plaster } },
		hi = { { -63, -26, C.ochre, M.Plaster }, { -26, -6.5, C.coral, M.Tile } } },
	{ name = "Lobby_N_E", axis = "x", band = { -34.5, -33.5 }, a = { 6.5, 63 },
		lo = { { 6.5, 40, C.terracotta, M.Plaster }, { 40, 63, SHUT, M.Concrete } },
		hi = { { 6.5, 26, C.cobalt, M.Tile }, { 26, 63, C.burgundy, M.Plaster } } },
	{ name = "Bar_S_W", axis = "x", band = { -8.5, -7.5 }, a = { -63, -6.5 },
		lo = { { -63, -26, C.ochre, M.Plaster }, { -26, -6.5, C.coral, M.Tile } },
		hi = { { -63, -6.5, C.sage, M.Plaster } },
		open = { door(-47, -41) } },
	{ name = "Bar_S_E", axis = "x", band = { -8.5, -7.5 }, a = { 6.5, 63 },
		lo = { { 6.5, 26, C.cobalt, M.Tile }, { 26, 63, C.burgundy, M.Plaster } },
		hi = { { 6.5, 63, C.sage, M.Plaster } },
		open = { door(41, 47) } },
	{ name = "Stem_W", axis = "z", band = { -7.5, -6.5 }, a = { -33.5, -8.5 },
		lo = { { -33.5, -8.5, C.coral, M.Tile } }, hi = { { -33.5, -8.5, C.sage, M.Plaster } },
		open = { door(-24, -18) } },
	{ name = "Stem_E", axis = "z", band = { 6.5, 7.5 }, a = { -33.5, -8.5 },
		lo = { { -33.5, -8.5, C.sage, M.Plaster } }, hi = { { -33.5, -8.5, C.cobalt, M.Tile } },
		open = { door(-24, -18) } },
	{ name = "Archive_WC", axis = "z", band = { -26.5, -25.5 }, a = { -33.5, -8.5 },
		lo = { { -33.5, -8.5, C.ochre, M.Plaster } }, hi = { { -33.5, -8.5, C.coral, M.Tile } } },
	{ name = "WC_Meeting", axis = "z", band = { 25.5, 26.5 }, a = { -33.5, -8.5 },
		lo = { { -33.5, -8.5, C.cobalt, M.Tile } }, hi = { { -33.5, -8.5, C.burgundy, M.Plaster } } },
	{ name = "Lobby_W", axis = "z", band = { -40.5, -39.5 }, a = { -55, -34.5 },
		lo = { { -55, -34.5, C.bottle, M.Plaster } }, hi = { { -55, -34.5, C.terracotta, M.Plaster } },
		open = { door(-48, -42) } },
	{ name = "Lobby_E", axis = "z", band = { 39.5, 40.5 }, a = { -55, -34.5 },
		lo = { { -55, -34.5, C.terracotta, M.Plaster } }, hi = { { -55, -34.5, SHUT, M.Concrete } },
		open = { { -48.5, -41.5, 0, 10, "elevator" } } },
	{ name = "Work_S", axis = "x", band = { 5.5, 6.5 }, a = { -50.5, 50.5 },
		lo = { { -50.5, 50.5, C.sage, M.Plaster } }, hi = { { -50.5, 50.5, C.mustard, M.Plaster } },
		open = { door(-30, -20), door(20, 30) } },
	{ name = "Work_W", axis = "z", band = { -50.5, -49.5 }, a = { 6.5, 55 },
		lo = { { 6.5, 55, C.sage, M.Plaster } }, hi = { { 6.5, 55, C.mustard, M.Plaster } },
		open = { door(27, 33) } },
	{ name = "Work_E", axis = "z", band = { 49.5, 50.5 }, a = { 6.5, 55 },
		lo = { { 6.5, 55, C.mustard, M.Plaster } }, hi = { { 6.5, 55, C.sage, M.Plaster } },
		open = { door(27, 33) } },
}

-- yardimci: duvarin "a" ekseni + kalinlik (c) ekseni koordinatlarindan kutu
local function wallBox(axis, a0, a1, y0, y1, c0, c1, col, mat, o)
	if a1 - a0 < 1e-3 or y1 - y0 < 1e-3 then return nil end
	if axis == "x" then
		return B(cur, CF(), a0, a1, y0, y1, c0, c1, col, mat, o)
	else
		return B(cur, CF(), c0, c1, y0, y1, a0, a1, col, mat, o)
	end
end

local function rangeAt(ranges, m)
	for _, r in ipairs(ranges) do
		if m >= r[1] - 1e-6 and m <= r[2] + 1e-6 then return r[3], r[4] end
	end
	return ranges[1][3], ranges[1][4]
end

local function buildWall(w)
	local c0, c1 = w.band[1], w.band[2]
	local cm = (c0 + c1) / 2
	local open = w.open or {}
	for side = 1, 2 do
		local ranges = side == 1 and w.lo or w.hi
		local lc0, lc1 = side == 1 and c0 or cm, side == 1 and cm or c1
		local pts = { w.a[1], w.a[2] }
		for _, r in ipairs(ranges) do table.insert(pts, r[1]); table.insert(pts, r[2]) end
		for _, op in ipairs(open) do table.insert(pts, op[1]); table.insert(pts, op[2]) end
		table.sort(pts)
		local uniq = {}
		for _, p in ipairs(pts) do
			if p >= w.a[1] - 1e-6 and p <= w.a[2] + 1e-6 and (#uniq == 0 or p - uniq[#uniq] > 1e-4) then
				table.insert(uniq, p)
			end
		end
		for i = 1, #uniq - 1 do
			local p, q = uniq[i], uniq[i + 1]
			local m = (p + q) / 2
			local col, mat = rangeAt(ranges, m)
			local hole = nil
			for _, op in ipairs(open) do
				if m > op[1] and m < op[2] then hole = op end
			end
			if not hole then
				wallBox(w.axis, p, q, 0, WH, lc0, lc1, col, mat)
			else
				if hole[3] > 0 then wallBox(w.axis, p, q, 0, hole[3], lc0, lc1, col, mat) end
				if hole[4] < WH then wallBox(w.axis, p, q, hole[4], WH, lc0, lc1, col, mat) end
			end
		end
	end
end

-- =====================================================================================================
-- KAPILAR (MapRuntimeServer uyumlu: model "OfficeDoor" etiketi, "DoorPrompt" parcasi, "DoorLeaf" kanat modeli
-- PrimaryPart = "Hinge", attribute "Phi" = acilma acisi)
-- =====================================================================================================
local HROT = { px = CF(), nx = ANG(0, PI, 0), pz = ANG(0, -PI / 2, 0), nz = ANG(0, PI / 2, 0) }
local HVEC = { px = V(1, 0, 0), nx = V(-1, 0, 0), pz = V(0, 0, 1), nz = V(0, 0, -1) }
local DOORS = {}

-- tek kanat: hinge = mentese ekseninin dunya-yerel konumu (Vector3), dir = kanadin uzandigi yon anahtari,
-- swing = acildigi yon (Vector3), w/h = kanat genisligi / yuksekligi, d = kalinlik, st = stil tablosu
local function leaf(doorModel, hinge, dir, swing, w, h, d, st)
	local X = HVEC[dir]
	local negZ = V(0, 1, 0):Cross(X)
	local phi = (negZ:Dot(swing) > 0) and 1.45 or -1.45
	local z0, z1 = 0, d
	if phi < 0 then z0, z1 = -d, 0 end
	local hcf = CF(hinge) * HROT[dir] -- mentese cercevesi (y = kanadin alt kenari)
	local lm = model("DoorLeaf", doorModel)
	local hp = mk(V(.1, .1, .1), hcf * CF(0, h / 2, 0), C.white, M.Metal,
		{ nc = true, nq = true, tr = 1, name = "Hinge" }, lm)
	lm.PrimaryPart = hp
	lm:SetAttribute("Phi", phi)
	local f0, f1 = z0, z1 -- kanat yuzeyleri
	-- govde
	B(lm, hcf, 0, w, 0, h, f0, f1, st.col, st.mat)
	-- iki yuzde cita cerceveli panel gorunumu (yuzeye temas eder)
	local mo = .12
	for side = 1, 2 do
		local a, b2 = (side == 1) and (f1) or (f0 - .04), (side == 1) and (f1 + .04) or f0
		B(lm, hcf, .45, w - .45, h - .9, h - .9 + mo, a, b2, st.trim, st.tmat)
		B(lm, hcf, .45, w - .45, 1.4, 1.4 + mo, a, b2, st.trim, st.tmat)
		B(lm, hcf, .45, .45 + mo, 1.4 + mo, h - .9, a, b2, st.trim, st.tmat)
		B(lm, hcf, w - .45 - mo, w - .45, 1.4 + mo, h - .9, a, b2, st.trim, st.tmat)
		B(lm, hcf, .45 + mo, w - .45 - mo, (h * .48), (h * .48) + mo, a, b2, st.trim, st.tmat)
		-- tekmelik
		B(lm, hcf, .1, w - .1, .1, .9, (side == 1) and f1 or (f0 - .02), (side == 1) and (f1 + .02) or f0, C.chrome, M.Metal)
	end
	-- kollar (iki yuz): rozet + kol
	if st.handle ~= false then
		local hx, hy = w - .95, 3.3 - (st.yoff or 0)
		CY(lm, hcf, "z", hx, hy, f1, .05, .34, C.chrome, M.Metal)
		B(lm, hcf, hx - .75, hx + .07, hy - .05, hy + .05, f1 + .05, f1 + .14, C.chrome, M.Metal)
		CY(lm, hcf, "z", hx, hy, f0 - .05, .05, .34, C.chrome, M.Metal)
		B(lm, hcf, hx - .75, hx + .07, hy - .05, hy + .05, f0 - .14, f0 - .05, C.chrome, M.Metal)
	end
	-- mentese kanatlari (yuzeyde)
	for _, y in ipairs({ .9, h / 2, h - 1.1 }) do
		B(lm, hcf, .02, .3, y, y + .45, (phi > 0) and (f0 - .02) or f1, (phi > 0) and f0 or (f1 + .02), C.brass, M.Metal)
	end
	return lm
end

local DOOR_STYLE = {
	wood = { col = C.cherry, mat = M.Wood, trim = C.woodD, tmat = M.Wood },
	oak = { col = C.woodL, mat = M.Wood, trim = C.oak, tmat = M.Wood },
	teal = { col = C.petrol, mat = M.Wood, trim = C.teal, tmat = M.Wood },
	plum = { col = C.plum, mat = M.Wood, trim = C.dark, tmat = M.Metal },
}

-- duvar bosluguna kapi: w = duvar kaydi, op = bosluk, swing = +1 (c ekseninde + yone acilir) / -1,
-- double = cift kanat
local function buildDoor(w, op, swing, double, style)
	local axis = w.axis
	local c0, c1 = w.band[1], w.band[2]
	local cm = (c0 + c1) / 2
	local a0, a1 = op[1], op[2]
	local dm = model("Door", cur)
	tag(dm, "OfficeDoor")
	local function bx(pa0, pa1, y0, y1, pc0, pc1, col, mat, o)
		if axis == "x" then return B(dm, CF(), pa0, pa1, y0, y1, pc0, pc1, col, mat, o)
		else return B(dm, CF(), pc0, pc1, y0, y1, pa0, pa1, col, mat, o) end
	end
	-- kasa (bosluk icinde, duvar yuzlerine temas)
	local kc = C.woodD
	bx(a0, a0 + JT, 0, DH - JT, c0, c1, kc, M.Wood)
	bx(a1 - JT, a1, 0, DH - JT, c0, c1, kc, M.Wood)
	bx(a0, a1, DH - JT, DH, c0, c1, kc, M.Wood)
	-- esik
	bx(a0 + JT, a1 - JT, 0, FH, c0, c1, C.gray, M.Marble)
	-- pervazlar (iki yuz, duvar yuzunun disinda)
	for _, s in ipairs({ { c0 - .08, c0 }, { c1, c1 + .08 } }) do
		bx(a0 - .35, a0, FH, DH, s[1], s[2], kc, M.Wood)
		bx(a1, a1 + .35, FH, DH, s[1], s[2], kc, M.Wood)
		bx(a0 - .35, a1 + .35, DH, DH + .35, s[1], s[2], kc, M.Wood)
	end
	-- kanatlar
	local g = .06
	local la0, la1 = a0 + JT + g, a1 - JT - g
	local h = DH - JT - .05 - (FH + .05)
	local y = FH + .05
	local sv = (axis == "x") and V(0, 0, swing) or V(swing, 0, 0)
	local d = .3
	local hc = cm + swing * d / 2 -- mentese acilan yuzde
	local function pos(a) if axis == "x" then return V(a, y, hc) else return V(hc, y, a) end end
	local pdir, ndir = (axis == "x") and "px" or "pz", (axis == "x") and "nx" or "nz"
	if double then
		local lw = (la1 - la0 - g) / 2
		leaf(dm, pos(la0), pdir, sv, lw, h, d, style)
		leaf(dm, pos(la1), ndir, sv, lw, h, d, style)
	else
		leaf(dm, pos(la0), pdir, sv, la1 - la0, h, d, style)
	end
	-- istem parcasi (sunucu buraya ProximityPrompt kurar)
	local pp = (axis == "x") and V((a0 + a1) / 2, 4.2, cm) or V(cm, 4.2, (a0 + a1) / 2)
	mk(V(.3, .3, .3), CF(pp), C.white, M.Metal, { nc = true, nq = true, tr = 1, name = "DoorPrompt" }, dm)
	table.insert(DOORS, { axis = axis, a0 = a0, a1 = a1, c0 = c0, c1 = c1, swing = swing, double = double })
	return dm
end

-- =====================================================================================================
-- PENCERELER (dis duvarlarda): kasa + kayit + cam (kirilabilir) + ic / dis denizlik
-- =====================================================================================================
local WINDOWS = {}
local function buildWindow(w, op)
	local axis = w.axis
	local c0, c1 = w.band[1], w.band[2]
	local cm = (c0 + c1) / 2
	local a0, a1, sill, head = op[1], op[2], op[3], op[4]
	local outLo = (w.ext == "lo") -- dis taraf c0 tarafi mi
	local wm = model("Window", cur)
	local function bx(pa0, pa1, y0, y1, pc0, pc1, col, mat, o)
		if axis == "x" then return B(wm, CF(), pa0, pa1, y0, y1, pc0, pc1, col, mat, o)
		else return B(wm, CF(), pc0, pc1, y0, y1, pa0, pa1, col, mat, o) end
	end
	local fc, ft = C.anthracite, .25
	-- kasa (bosluk icinde)
	bx(a0, a1, sill, sill + ft, c0, c1, fc, M.Metal)
	bx(a0, a1, head - ft, head, c0, c1, fc, M.Metal)
	bx(a0, a0 + ft, sill + ft, head - ft, c0, c1, fc, M.Metal)
	bx(a1 - ft, a1, sill + ft, head - ft, c0, c1, fc, M.Metal)
	-- kayitlar + cam
	local g0, g1 = cm - .1, cm + .1
	local m0, m1 = cm - .2, cm + .2
	local ty = math.min(head - ft - 1.5, sill + 6.2)
	local am = (a0 + a1) / 2
	bx(a0 + ft, a1 - ft, ty, ty + .2, m0, m1, fc, M.Metal) -- yatay kayit
	bx(am - .1, am + .1, sill + ft, ty, m0, m1, fc, M.Metal) -- alt dikey kayit
	bx(am - .1, am + .1, ty + .2, head - ft, m0, m1, fc, M.Metal) -- ust dikey kayit
	local gl = { tr = .55, ref = .08, name = "WindowGlass" }
	for _, seg in ipairs({ { a0 + ft, am - .1 }, { am + .1, a1 - ft } }) do
		bx(seg[1], seg[2], sill + ft, ty, g0, g1, C.glass, M.Glass, { tr = gl.tr, ref = gl.ref, name = gl.name })
		bx(seg[1], seg[2], ty + .2, head - ft, g0, g1, C.glass, M.Glass, { tr = gl.tr, ref = gl.ref, name = gl.name })
	end
	-- denizlikler
	local inC0, inC1 = outLo and c1 or (c0 - .45), outLo and (c1 + .45) or c0
	local exC0, exC1 = outLo and (c0 - .4) or c1, outLo and c0 or (c1 + .4)
	bx(a0 - .25, a1 + .25, sill - .2, sill, inC0, inC1, C.offwhite, M.Marble)
	bx(a0 - .2, a1 + .2, sill - .25, sill, exC0, exC1, C.lgray, M.Limestone)
	table.insert(WINDOWS, { axis = axis, a0 = a0, a1 = a1, sill = sill, head = head, c0 = c0, c1 = c1, outLo = outLo })
	return wm
end

-- =====================================================================================================
-- INSA: dosemeler, duvarlar, kapilar, pencereler, zemin kaplamalari, tavanlar, supurgelikler
-- =====================================================================================================
zone("Structure")
-- tasiyici doseme + cati
B(cur, CF(), -64, 64, -1.2, 0, -56, 56, C.concrete, M.Concrete, { name = "Slab" })
B(cur, CF(), -64, 64, WH, WH + 1.2, -56, 56, C.concrete, M.Concrete, { name = "Roof" })
-- cati parapeti + sacak (dis yuzeyde)
B(cur, CF(), -64, 64, WH + 1.2, WH + 2.6, -56, -55.4, C.cladding, M.Concrete)
B(cur, CF(), -64, 64, WH + 1.2, WH + 2.6, 55.4, 56, C.cladding, M.Concrete)
B(cur, CF(), -64, -63.4, WH + 1.2, WH + 2.6, -55.4, 55.4, C.cladding, M.Concrete)
B(cur, CF(), 63.4, 64, WH + 1.2, WH + 2.6, -55.4, 55.4, C.cladding, M.Concrete)
B(cur, CF(), -64.4, 64.4, WH + .2, WH + 1.2, -56.4, -56, C.cladding, M.Concrete)
B(cur, CF(), -64.4, 64.4, WH + .2, WH + 1.2, 56, 56.4, C.cladding, M.Concrete)
B(cur, CF(), -64.4, -64, WH + .2, WH + 1.2, -56, 56, C.cladding, M.Concrete)
B(cur, CF(), 64, 64.4, WH + .2, WH + 1.2, -56, 56, C.cladding, M.Concrete)

local WALL_BY = {}
for _, w in ipairs(WALLS) do
	zone("Wall_" .. w.name, MAP:FindFirstChild("Structure"))
	buildWall(w)
	WALL_BY[w.name] = w
	for _, op in ipairs(w.open or {}) do
		if op[5] == "win" then buildWindow(w, op) end
	end
end

-- kapilar (acilma yonleri: odanin icine)
zone("Doors")
buildDoor(WALL_BY.Lobby_W, WALL_BY.Lobby_W.open[1], -1, false, DOOR_STYLE.wood)      -- mudur (batiya)
buildDoor(WALL_BY.Bar_S_W, WALL_BY.Bar_S_W.open[1], -1, false, DOOR_STYLE.oak)       -- arsiv (guneye)
buildDoor(WALL_BY.Bar_S_E, WALL_BY.Bar_S_E.open[1], -1, false, DOOR_STYLE.plum)      -- toplanti (guneye)
buildDoor(WALL_BY.Stem_W, WALL_BY.Stem_W.open[1], -1, false, DOOR_STYLE.teal)        -- kadin WC (batiya)
buildDoor(WALL_BY.Stem_E, WALL_BY.Stem_E.open[1], 1, false, DOOR_STYLE.teal)         -- erkek WC (doguya)
buildDoor(WALL_BY.Work_S, WALL_BY.Work_S.open[1], 1, true, DOOR_STYLE.oak)           -- calisma (kuzeye, cift)
buildDoor(WALL_BY.Work_S, WALL_BY.Work_S.open[2], 1, true, DOOR_STYLE.oak)
buildDoor(WALL_BY.Work_W, WALL_BY.Work_W.open[1], 1, false, DOOR_STYLE.oak)          -- calisma bati (doguya)
buildDoor(WALL_BY.Work_E, WALL_BY.Work_E.open[1], -1, false, DOOR_STYLE.oak)         -- calisma dogu (batiya)

-- zemin kaplamalari ve tavanlar
zone("Floors")
for name, r in pairs(ROOMS) do
	B(cur, CF(), r[1], r[2], 0, FH, r[3], r[4], r.floor[1], r.floor[2], { name = "Floor_" .. name })
end
zone("Ceilings")
for name, r in pairs(ROOMS) do
	B(cur, CF(), r[1], r[2], CH, WH, r[3], r[4], C.ceil, M.Plaster, { name = "Ceiling_" .. name })
end


-- =====================================================================================================
-- GIRIS: otomatik-gorunumlu surgulu cam kapi (sunucu "Slide" ile acar)
-- =====================================================================================================
zone("Entrance", MAP:FindFirstChild("Structure"))
do
	local z0, z1 = -56, -55
	-- esik + kasa + ust kutu (ray kutusu)
	B(cur, CF(), -6, 6, 0, FH, z0, z1, C.charcoal, M.Granite)
	B(cur, CF(), -6, -5.75, FH, DH, z0, z1, C.anthracite, M.Metal)
	B(cur, CF(), 5.75, 6, FH, DH, z0, z1, C.anthracite, M.Metal)
	B(cur, CF(), -5.75, 5.75, DH - .7, DH, z0, z1, C.anthracite, M.Metal)
	-- sabit yan camlar (dis duzlem)
	for s = -1, 1, 2 do
		local a0, a1 = (s < 0) and -5.75 or 2.9, (s < 0) and -2.9 or 5.75
		local fz0, fz1 = -55.85, -55.6
		B(cur, CF(), a0, a1, FH, FH + .45, fz0, fz1, C.alu, M.Metal)
		B(cur, CF(), a0, a1, DH - .95, DH - .7, fz0, fz1, C.alu, M.Metal)
		B(cur, CF(), a0, a0 + .2, FH + .45, DH - .95, fz0, fz1, C.alu, M.Metal)
		B(cur, CF(), a1 - .2, a1, FH + .45, DH - .95, fz0, fz1, C.alu, M.Metal)
		B(cur, CF(), a0 + .2, a1 - .2, FH + .45, DH - .95, -55.77, -55.68, C.glassG, M.Glass, { tr = .5, ref = .1, name = "EntranceGlass" })
	end
	-- surgulu kanatlar (ic duzlem)
	local dm = model("EntranceDoor", cur)
	tag(dm, "OfficeDoor")
	dm:SetAttribute("DoorSound", "Sliding")
	for s = -1, 1, 2 do
		local a0, a1 = (s < 0) and -2.9 or .02, (s < 0) and -.02 or 2.9
		local lz0, lz1 = -55.45, -55.2
		local lm = model("DoorLeaf", dm)
		local y0, y1 = FH + .05, DH - .75
		local hp = mk(V(.1, .1, .1), CF((a0 + a1) / 2, (y0 + y1) / 2, (lz0 + lz1) / 2), C.white, M.Metal,
			{ nc = true, nq = true, tr = 1, name = "Hinge" }, lm)
		lm.PrimaryPart = hp
		lm:SetAttribute("Slide", V(s * 2.84, 0, 0))
		B(lm, CF(), a0, a1, y0, y0 + .5, lz0, lz1, C.alu, M.Metal)
		B(lm, CF(), a0, a1, y1 - .25, y1, lz0, lz1, C.alu, M.Metal)
		B(lm, CF(), a0, a0 + .22, y0 + .5, y1 - .25, lz0, lz1, C.alu, M.Metal)
		B(lm, CF(), a1 - .22, a1, y0 + .5, y1 - .25, lz0, lz1, C.alu, M.Metal)
		B(lm, CF(), a0 + .22, a1 - .22, y0 + .5, y1 - .25, -55.37, -55.28, C.glassG, M.Glass, { tr = .5, ref = .1, name = "EntranceGlass" })
		-- yatay itme kollari (iki yuz)
		local bx0, bx1 = a0 + .5, a1 - .5
		for _, f in ipairs({ { lz1, lz1 + .06, lz1 + .06, lz1 + .14 }, { lz0 - .06, lz0, lz0 - .14, lz0 - .06 } }) do
			B(lm, CF(), bx0, bx0 + .12, 3.9, 4.1, f[1], f[2], C.chrome, M.Metal)
			B(lm, CF(), bx1 - .12, bx1, 3.9, 4.1, f[1], f[2], C.chrome, M.Metal)
			B(lm, CF(), bx0, bx1, 3.92, 4.08, f[3], f[4], C.chrome, M.Metal)
		end
		-- fircali alt conta
		B(lm, CF(), a0 + .05, a1 - .05, y0 - .04, y0, lz0 + .05, lz1 - .05, C.black, M.Rubber)
	end
	mk(V(.3, .3, .3), CF(0, 4.2, -55.5), C.white, M.Metal, { nc = true, nq = true, tr = 1, name = "DoorPrompt" }, dm)
	-- ic yuzde ray kapagi ve sensor
	B(cur, CF(), -5.75, 5.75, DH - .7, DH + .35, -55, -54.75, C.alu, M.Metal)
	B(cur, CF(), -.6, .6, DH - .9, DH - .7, -54.95, -54.8, C.black, M.Metal)
	BALL(cur, CF(), 0, DH - .97, -54.875, .14, C.red, M.Neon)
	-- dis saçak (giris kanopisi)
	B(cur, CF(), -9, 9, 10.6, 11.2, -60, -56, C.anthracite, M.Metal)
	B(cur, CF(), -9, 9, 10.45, 10.6, -59.9, -56, C.alu, M.Metal)
	for _, x in ipairs({ -8.6, 8.6 }) do
		CY(cur, CF(), "y", x, 0, -59.5, 10.45, .5, C.anthracite, M.Metal)
	end
	-- dis paspas (yuzeyde)
	B(cur, CF(), -5, 5, 0, .06, -59.5, -56.2, C.dark, M.Rubber)
end

-- =====================================================================================================
-- DEKORATIF ASANSOR (calismaz): lobi dogu duvari
-- =====================================================================================================
zone("Elevator", MAP:FindFirstChild("Structure"))
do
	local x0, x1 = 39.5, 40.5
	local za, zb = -48.5, -41.5
	local st = C.chrome
	B(cur, CF(), x0, x1, 0, FH, za, zb, C.alu, M.Diamond)
	B(cur, CF(), x0, x1, FH, 10, za, za + .25, st, M.Metal)
	B(cur, CF(), x0, x1, FH, 10, zb - .25, zb, st, M.Metal)
	B(cur, CF(), x0, x1, 9.6, 10, za + .25, zb - .25, st, M.Metal)
	-- kapi kanatlari (kapali, govde icinde)
	B(cur, CF(), 39.9, 40.1, FH, 9.6, za + .25, -45.02, C.alu, M.Metal)
	B(cur, CF(), 39.9, 40.1, FH, 9.6, -44.98, zb - .25, C.alu, M.Metal)
	B(cur, CF(), 40.1, 40.5, FH, 9.6, za + .25, zb - .25, C.black, M.Metal) -- kuyu karanligi
	-- kanat ust sinirlari (lobi yuzu tarafinda ince citalar)
	for _, zz in ipairs({ { za + .25, -45.02 }, { -44.98, zb - .25 } }) do
		B(cur, CF(), 39.86, 39.9, 1.6, 1.7, zz[1] + .2, zz[2] - .2, st, M.Metal)
		B(cur, CF(), 39.86, 39.9, 8.2, 8.3, zz[1] + .2, zz[2] - .2, st, M.Metal)
	end
	-- cevre kasa (lobi yuzu)
	B(cur, CF(), 39.25, 39.5, FH, 10, -49.4, za, st, M.Metal)
	B(cur, CF(), 39.25, 39.5, FH, 10, zb, -40.6, st, M.Metal)
	B(cur, CF(), 39.25, 39.5, 10, 11.3, -49.4, -40.6, st, M.Metal)
	B(cur, CF(), 39.2, 39.25, 10.1, 11.2, -49.3, -40.7, C.dark, M.Metal)
	-- kat gostergesi (yazisiz: ok isiklari)
	B(cur, CF(), 39.1, 39.2, 10.35, 10.95, -45.6, -44.4, C.black, M.Glass, { ref = .2, name = "Display" })
	BR(cur, CF(), 39.08, 10.8, -45, .04, .18, .28, ANG(0, 0, 0), C.green, M.Neon)
	BR(cur, CF(), 39.08, 10.5, -45, .04, .18, .28, ANG(0, 0, 0), C.dark, M.Neon)
	-- cagri paneli
	B(cur, CF(), 39.35, 39.5, 3.4, 5.4, -40.3, -39.7, st, M.Metal)
	B(cur, CF(), 39.33, 39.35, 3.5, 5.3, -40.24, -39.76, C.alu, M.Metal)
	for i, y in ipairs({ 4.75, 4.05 }) do
		CY(cur, CF(), "x", 39.27, y, -40, .06, .36, C.chrome, M.Metal)
		CY(cur, CF(), "x", 39.23, y, -40, .04, .22, i == 1 and C.orange or C.white, M.Neon)
	end
end

-- =====================================================================================================
-- GECIS KIRISLERI (acik gecislerde tavandan sarkan bulkhead)
-- =====================================================================================================
zone("Bulkheads", MAP:FindFirstChild("Structure"))
local HEADERS = {
	{ -6.5, 6.5, -34.5, -33.5 }, { -6.5, 6.5, -8.5, -7.5 },
	{ -63, -50.5, 5.5, 6.5 }, { 50.5, 63, 5.5, 6.5 },
}
for _, h in ipairs(HEADERS) do
	B(cur, CF(), h[1], h[2], 12.8, CH, h[3], h[4], C.cream, M.Plaster)
end

-- =====================================================================================================
-- SUPURGELIKLER (duvar yuzeyleri; kapi pervazlari ve acikliklar disarida birakilir)
-- =====================================================================================================
local TRIM = {
	lobby = { C.black, M.Marble }, manager = { C.woodD, M.Wood }, stem = { C.anthracite, M.Granite },
	bar = { C.anthracite, M.Granite }, armW = { C.anthracite, M.Granite }, armE = { C.anthracite, M.Granite },
	work = { C.walnut, M.Wood }, wcW = { C.coral, M.Tile }, wcM = { C.cobalt, M.Tile },
	archive = { C.dark, M.Metal }, meeting = { C.woodD, M.Wood },
}
local function roomFaces(w, side)
	local c = (side == 1) and w.band[1] or w.band[2]
	local res = {}
	for name, r in pairs(ROOMS) do
		local a0, a1, b0, b1
		if w.axis == "x" then a0, a1, b0, b1 = r[1], r[2], r[3], r[4] else a0, a1, b0, b1 = r[3], r[4], r[1], r[2] end
		local touches = (side == 1 and math.abs(b1 - c) < 1e-4) or (side == 2 and math.abs(b0 - c) < 1e-4)
		if touches then
			local s0, s1 = math.max(a0, w.a[1]), math.min(a1, w.a[2])
			if s1 - s0 > .05 then table.insert(res, { name = name, s0 = s0, s1 = s1, ra0 = a0, ra1 = a1 }) end
		end
	end
	return res, c
end
local function subtract(segs, cut0, cut1)
	local out = {}
	for _, s in ipairs(segs) do
		if cut1 <= s[1] or cut0 >= s[2] then table.insert(out, s)
		else
			if cut0 > s[1] then table.insert(out, { s[1], cut0 }) end
			if cut1 < s[2] then table.insert(out, { cut1, s[2] }) end
		end
	end
	return out
end
-- ozel kesimler (duvar adi, yuz, a0, a1): asansor kasasi, sabit esyalar
local SKIRT_CUT = {
	{ "Lobby_E", 1, -49.4, -40.6 },
}
zone("Skirting", MAP:FindFirstChild("Structure"))
for _, w in ipairs(WALLS) do
	for side = 1, 2 do
		local faces, c = roomFaces(w, side)
		for _, fc in ipairs(faces) do
			local segs = { { fc.s0, fc.s1 } }
			if w.axis == "z" then segs = subtract(segs, fc.ra0 - 1, fc.ra0 + .1); segs = subtract(segs, fc.ra1 - .1, fc.ra1 + 1) end
			for _, op in ipairs(w.open or {}) do
				if op[3] < .5 then segs = subtract(segs, op[1] - .4, op[2] + .4) end
			end
			for _, cut in ipairs(SKIRT_CUT) do
				if cut[1] == w.name and cut[2] == side then segs = subtract(segs, cut[3], cut[4]) end
			end
			local tc = TRIM[fc.name]
			local tall = (tc[2] == M.Tile) and .75 or .55
			for _, s in ipairs(segs) do
				if s[2] - s[1] > .08 then
					local c0, c1 = (side == 1) and (c - .1) or c, (side == 1) and c or (c + .1)
					wallBox(w.axis, s[1], s[2], FH, FH + tall, c0, c1, tc[1], tc[2])
				end
			end
		end
	end
end

-- =====================================================================================================
-- TAVAN: asma tavan izgarasi (calisma odasi), lineer armaturler (koridorlar), spotlar (lobi)
-- =====================================================================================================
zone("CeilingGrid", MAP:FindFirstChild("Structure"))
local LIGHTS = 0
local function addLight(part, face, range, bright, col)
	if not CONFIG.Lights then return end
	LIGHTS = LIGHTS + 1
	if LIGHTS % CONFIG.LightEvery ~= 0 then return end
	local l
	if face then
		l = Instance.new("SurfaceLight")
		l.Face = face
		l.Angle = 120
	else
		l = Instance.new("PointLight")
	end
	l.Range = range or 18
	l.Brightness = bright or 1
	l.Color = col or Color3.fromRGB(255, 244, 226)
	l.Shadows = false
	l.Parent = part
end

-- calisma odasi asma tavan
do
	local r = ROOMS.work
	local x0, x1, z0, z1 = r[1], r[2], r[3], r[4]
	local wa = .12
	local bc, bm = C.white, M.Metal
	-- duvar kosebenti
	B(cur, CF(), x0, x1, CH - .06, CH, z0, z0 + wa, bc, bm)
	B(cur, CF(), x0, x1, CH - .06, CH, z1 - wa, z1, bc, bm)
	B(cur, CF(), x0, x0 + wa, CH - .06, CH, z0 + wa, z1 - wa, bc, bm)
	B(cur, CF(), x1 - wa, x1, CH - .06, CH, z0 + wa, z1 - wa, bc, bm)
	local nx, nz = 25, 12
	local px, pz = (x1 - x0) / nx, (z1 - z0) / nz
	local bw = .1
	local mains = {}
	for i = 1, nx - 1 do
		local x = x0 + i * px
		B(cur, CF(), x - bw / 2, x + bw / 2, CH - .12, CH, z0 + wa, z1 - wa, bc, bm)
		mains[i] = x
	end
	for i = 0, nx - 1 do
		local a = (i == 0) and (x0 + wa) or (mains[i] + bw / 2)
		local b = (i == nx - 1) and (x1 - wa) or (mains[i + 1] - bw / 2)
		for j = 1, nz - 1 do
			local z = z0 + j * pz
			B(cur, CF(), a, b, CH - .08, CH, z - bw / 2, z + bw / 2, bc, bm)
		end
		-- armatur paneli (2 hucrede bir, satranc duzeni)
		for j = 0, nz - 1 do
			if (i % 3 == 1) and (j % 2 == 0) then
				local za = (j == 0) and (z0 + wa) or (z0 + j * pz + bw / 2)
				local zb = (j == nz - 1) and (z1 - wa) or (z0 + (j + 1) * pz - bw / 2)
				local fr = .14
				B(cur, CF(), a, b, CH - .05, CH, za, za + fr, C.alu, M.Metal)
				B(cur, CF(), a, b, CH - .05, CH, zb - fr, zb, C.alu, M.Metal)
				B(cur, CF(), a, a + fr, CH - .05, CH, za + fr, zb - fr, C.alu, M.Metal)
				B(cur, CF(), b - fr, b, CH - .05, CH, za + fr, zb - fr, C.alu, M.Metal)
				local d = B(cur, CF(), a + fr, b - fr, CH - .03, CH, za + fr, zb - fr, C.white, M.Neon, { name = "LightPanel" })
				addLight(d, Enum.NormalId.Bottom, 20, .9)
			end
		end
	end
end

-- lineer armatur (kutu + difuzor + uc kapaklar)
local function linear(x0, x1, z0, z1, alongX)
	B(cur, CF(), x0, x1, CH - .18, CH, z0, z1, C.anthracite, M.Metal)
	local d
	if alongX then
		d = B(cur, CF(), x0 + .1, x1 - .1, CH - .24, CH - .18, z0 + .08, z1 - .08, C.white, M.Neon, { name = "LightStrip" })
	else
		d = B(cur, CF(), x0 + .08, x1 - .08, CH - .24, CH - .18, z0 + .1, z1 - .1, C.white, M.Neon, { name = "LightStrip" })
	end
	addLight(d, nil, 22, 1.1)
end
for z = -31, -15, 8 do linear(-.3, .3, z, z + 6, false) end
for x = -60, 52, 10 do
	linear(x, x + 6, -1.3, -.7, true)
end
for z = 9, 45, 9 do
	linear(-57.05, -56.45, z, z + 6, false)
	linear(56.45, 57.05, z, z + 6, false)
end

-- gomme spot (trim halkasi + isik diski)
local function downlight(x, z, room)
	CY(cur, CF(), "y", x, CH - .06, z, .06, 1.3, C.chrome, M.Metal)
	local d = CY(cur, CF(), "y", x, CH - .1, z, .04, .9, C.white, M.Neon, { name = "Downlight" })
	addLight(d, nil, 18, .9)
end
for x = -32, 32, 8 do
	for _, z in ipairs({ -50.5, -43, -38.5 }) do downlight(x, z) end
end
for _, p in ipairs({ { -57, -50 }, { -47, -50 }, { -57, -40 }, { -47, -40 } }) do downlight(p[1], p[2]) end -- mudur
for _, p in ipairs({ { 32, -30 }, { 57, -30 }, { 32, -12 }, { 57, -12 } }) do downlight(p[1], p[2]) end -- toplanti
for _, p in ipairs({ { -21, -29 }, { -12, -29 }, { -21, -20 }, { -12, -13 }, { 21, -29 }, { 12, -29 }, { 21, -20 }, { 12, -13 } }) do
	downlight(p[1], p[2])
end
-- arsiv: endustriyel bant armaturleri
for _, x in ipairs({ -56, -46, -36 }) do
	for _, z in ipairs({ -28, -16 }) do
		B(cur, CF(), x - .35, x + .35, CH - .3, CH, z - 3, z + 3, C.orange, M.Metal)
		local d = B(cur, CF(), x - .22, x + .22, CH - .42, CH - .3, z - 2.8, z + 2.8, C.white, M.Neon, { name = "LightStrip" })
		addLight(d, nil, 20, 1)
	end
end

-- =====================================================================================================
-- DIS BARIYERLER (camlar kirilsa bile disari cikilamaz) -> OfficeMap.Barriers
-- =====================================================================================================
local BAR = Instance.new("Folder")
BAR.Name = "Barriers"
BAR.Parent = MAP
local function barrier(x0, x1, y0, y1, z0, z1, name)
	local p = B(BAR, CF(), x0, x1, y0, y1, z0, z1, C.white, M.Metal, { tr = 1, nq = true, noshadow = true, name = name or "Barrier" })
	p.CanTouch = false
	return p
end
local BX, BZ, BT, BY = 64.45, 56.45, 3, 26
barrier(-BX - BT, BX + BT, 0, BY, -BZ - BT, -BZ, "Barrier_S")
barrier(-BX - BT, BX + BT, 0, BY, BZ, BZ + BT, "Barrier_N")
barrier(-BX - BT, -BX, 0, BY, -BZ, BZ, "Barrier_W")
barrier(BX, BX + BT, 0, BY, -BZ, BZ, "Barrier_E")


-- =====================================================================================================
-- OBJE KUTUPHANESI (her obje >= 20 parca; parcalar yalnizca yuzeyden temas eder)
-- Yerel cerceve: y = 0 objenin oturdugu yuzey, objeler -Z yonune bakar (on yuzu -Z).
-- =====================================================================================================
local OBJ = {}
local OBJCOUNT = {}

local function kit(name, cf, par, small)
	local m = model(name, par or cur)
	OBJCOUNT[name] = (OBJCOUNT[name] or 0) + 1
	local function oo(o)
		local t = {}
		if o then for k2, v in pairs(o) do t[k2] = v end end
		if small then t.nc = true end
		return t
	end
	local k = { m = m, cf = cf }
	function k.b(x0, x1, y0, y1, z0, z1, col, mat, o) return B(m, cf, x0, x1, y0, y1, z0, z1, col, mat, oo(o)) end
	function k.cy(axis, x, y, z, len, d, col, mat, o) return CY(m, cf, axis, x, y, z, len, d, col, mat, oo(o)) end
	function k.ball(x, y, z, d, col, mat, o) return BALL(m, cf, x, y, z, d, col, mat, oo(o)) end
	function k.br(x, y, z, sx, sy, sz, rot, col, mat, o) return BR(m, cf, x, y, z, sx, sy, sz, rot or CF(), col, mat, oo(o)) end
	function k.wedge(x, y, z, sx, sy, sz, rot, col, mat, o)
		local t = oo(o); t.shape = "Wedge"
		return BR(m, cf, x, y, z, sx, sy, sz, rot or CF(), col, mat, t)
	end
	-- yatay daire uzerinde teget kutular (halka): n adet, ic yaricap ri, kalinlik t, yukseklik y0..y1
	function k.ring(cx, cz, ri, t, y0, y1, n, col, mat, o, a0)
		local half = ri * math.tan(PI / n) * .96
		for i = 0, n - 1 do
			local a = (a0 or 0) + i * 2 * PI / n
			local r = ri + t / 2
			BR(m, cf, cx + math.sin(a) * r, (y0 + y1) / 2, cz + math.cos(a) * r, half * 2, y1 - y0, t, ANG(0, a, 0), col, mat, oo(o))
		end
	end
	return k
end
local function pick(t, i) return t[((i - 1) % #t) + 1] end

-- ---------------------------------------------------------------------------------------- calisma masasi
-- 7 x 3.6, yukseklik 3; kullanici -Z tarafinda oturur
function OBJ.Desk(cf, par, o)
	o = o or {}
	local k = kit("Desk", cf, par)
	local top, edge = o.top or C.woodL, o.edge or C.anthracite
	local fr = o.frame or C.anthracite
	k.b(-3.5, 3.5, 2.85, 3, -1.8, 1.8, top, M.Wood)
	k.b(-3.56, 3.56, 2.85, 3, -1.86, -1.8, edge, M.Wood)
	k.b(-3.56, 3.56, 2.85, 3, 1.8, 1.86, edge, M.Wood)
	k.b(-3.56, -3.5, 2.85, 3, -1.8, 1.8, edge, M.Wood)
	k.b(3.5, 3.56, 2.85, 3, -1.8, 1.8, edge, M.Wood)
	for _, s in ipairs({ -1, 1 }) do
		local x0, x1 = (s < 0) and -3.35 or 3.05, (s < 0) and -3.05 or 3.35
		k.b(x0, x1, 2.75, 2.85, -1.6, 1.6, fr, M.Metal)      -- ust ray
		k.b(x0, x1, .14, 2.75, -.15, .15, fr, M.Metal)       -- kolon
		k.b(x0, x1, .04, .14, -1.6, 1.6, fr, M.Metal)        -- ayak
		k.cy("y", (x0 + x1) / 2, 0, -1.45, .04, .16, C.black, M.Rubber)
		k.cy("y", (x0 + x1) / 2, 0, 1.45, .04, .16, C.black, M.Rubber)
	end
	k.b(-3.05, 3.05, 2.65, 2.85, .9, 1.2, fr, M.Metal)        -- arka kiris
	k.b(-2.1, -1.9, 2.45, 2.65, 1.2, 1.25, fr, M.Metal)
	k.b(1.9, 2.1, 2.45, 2.65, 1.2, 1.25, fr, M.Metal)
	k.b(-2.9, 2.9, 1.2, 2.65, 1.25, 1.33, o.panel or C.petrol, M.Fabric) -- on panel (perde)
	-- kablo kanali
	k.b(-2.5, 2.5, 2.45, 2.55, .3, .85, C.dark, M.Metal)
	k.b(-2.5, 2.5, 2.55, 2.75, .3, .35, C.dark, M.Metal)
	k.b(-2.5, 2.5, 2.55, 2.75, .8, .85, C.dark, M.Metal)
	k.b(-2.45, -2.35, 2.75, 2.85, .3, .85, C.dark, M.Metal)
	k.b(2.35, 2.45, 2.75, 2.85, .3, .85, C.dark, M.Metal)
	-- cekmeceli dolap (tekerlekli)
	if o.pedestal ~= false then
		local px0, px1, pz0, pz1 = -2.95, -1.45, -1.3, 1.1
		k.b(px0, px1, .25, 2.4, pz0, pz1, o.ped or C.lgray, M.Metal)
		for _, c in ipairs({ { px0 + .2, pz0 + .2 }, { px1 - .2, pz0 + .2 }, { px0 + .2, pz1 - .2 }, { px1 - .2, pz1 - .2 } }) do
			k.b(c[1] - .08, c[1] + .08, .2, .25, c[2] - .08, c[2] + .08, C.dark, M.Metal)
			k.cy("x", c[1] - .05, .1, c[2], .1, .2, C.black, M.Rubber)
		end
		local rows = { { .3, 1.2 }, { 1.25, 1.85 }, { 1.9, 2.35 } }
		for _, r in ipairs(rows) do
			k.b(px0 + .05, px1 - .05, r[1], r[2], pz0 - .06, pz0, o.ped or C.lgray, M.Metal)
			local hy = r[2] - .18
			k.b(-2.55, -2.45, hy - .04, hy + .04, pz0 - .12, pz0 - .06, C.chrome, M.Metal)
			k.b(-1.95, -1.85, hy - .04, hy + .04, pz0 - .12, pz0 - .06, C.chrome, M.Metal)
			k.b(-2.55, -1.85, hy - .04, hy + .04, pz0 - .18, pz0 - .12, C.chrome, M.Metal)
		end
		k.cy("z", -1.75, 2.2, pz0 - .09, .03, .1, C.brass, M.Metal)
	end
	return k.m
end

-- masa ustu bolme paneli (karsilikli masalarin arasinda, masa ust kenar bandlarina oturur)
function OBJ.Divider(cf, par, o)
	o = o or {}
	local k = kit("Divider", cf, par)
	local w = o.w or 3.5
	local col = o.col or C.mustard
	k.b(-w, -w + .1, 0, 1.6, -.06, .06, C.alu, M.Metal)
	k.b(w - .1, w, 0, 1.6, -.06, .06, C.alu, M.Metal)
	k.b(-w, w, 1.6, 1.7, -.06, .06, C.alu, M.Metal)
	k.b(-w + .1, w - .1, 0, .1, -.06, .06, C.alu, M.Metal)
	local n = 4
	local seg = (2 * w - .2 - (n - 1) * .06) / n
	for i = 0, n - 1 do
		local a = -w + .1 + i * (seg + .06)
		k.b(a, a + seg, .1, 1.6, -.05, .05, (i % 2 == 0) and col or C.cork, (i % 2 == 0) and M.Fabric or M.Wood)
		if i < n - 1 then k.b(a + seg, a + seg + .06, .1, 1.6, -.06, .06, C.alu, M.Metal) end
	end
	-- kiskaclar (masa bandlarina)
	for _, x in ipairs({ -w + .6, w - .6 }) do
		k.b(x - .15, x + .15, 0, .25, -.12, -.06, C.dark, M.Metal)
		k.b(x - .15, x + .15, 0, .25, .06, .12, C.dark, M.Metal)
	end
	-- not kagitlari ve raptiyeler (mantar bolumlerde)
	local notes = { C.yellow, C.pink, C.mint, C.paper, C.salmon }
	local NP = { { 1, .2, .5 }, { 1, .85, .8 }, { 3, .15, .9 }, { 3, .8, .4 }, { 3, .9, 1.0 } }
	for i = 1, 5 do
		local base = -w + .1 + NP[i][1] * (seg + .06)
		local x = base + NP[i][2]
		local y = NP[i][3]
		k.b(x, x + .45, y, y + .45, -.065, -.05, notes[i], M.Fabric)
		k.cy("z", x + .225, y + .38, -.08, .015, .06, pick({ C.red, C.blue, C.green }, i), M.Metal)
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- ofis koltugu
function OBJ.Chair(cf, par, o)
	o = o or {}
	local exec = o.exec
	local k = kit(exec and "ExecChair" or "OfficeChair", cf, par)
	local fab = o.col or C.teal
	local smat = exec and M.Leather or M.Fabric
	local base = exec and C.chrome or C.dark
	k.cy("y", 0, .25, 0, .2, .6, base, M.Metal)
	for i = 0, 4 do
		local a = i * 2 * PI / 5
		local function P(r) return math.sin(a) * r, math.cos(a) * r end
		local lx, lz = P(.37 + .5)
		k.br(lx, .34, lz, .18, .12, 1.0, ANG(0, a, 0), base, M.Metal)
		local hx, hz = P(1.22)
		k.br(hx, .25, hz, .16, .06, .16, ANG(0, a, 0), C.dark, M.Metal)
		k.br(hx, .11, hz, .14, .22, .22, ANG(0, a, 0), C.black, M.Rubber, { shape = "Cyl" })
	end
	k.cy("y", 0, .45, 0, .4, .3, C.black, M.Rubber)
	k.cy("y", 0, .85, 0, .5, .18, C.chrome, M.Metal)
	k.b(-.4, .4, 1.35, 1.5, -.4, .4, C.dark, M.Metal)
	k.b(.4, .85, 1.4, 1.45, -.2, -.15, C.dark, M.Metal)
	k.b(-1, 1, 1.5, 1.62, -1, 1, C.dark, M.Metal)
	k.b(-.95, .95, 1.62, 1.95, -.95, .95, fab, smat)
	k.b(-.15, .15, 1.35, 1.5, .4, 1.27, C.dark, M.Metal)
	local bt = exec and 5.2 or 4.4
	k.b(-.15, .15, 1.5, 2.2, 1.15, 1.27, C.dark, M.Metal)
	k.b(-.95, .95, 2.2, bt, 1.15, 1.25, exec and fab or C.dark, exec and smat or M.Metal)
	k.b(-.88, .88, 2.28, bt - .08, 1.03, 1.15, fab, smat)
	k.b(-.7, .7, 2.6, 3.0, .95, 1.03, fab, smat)
	if exec then
		for r = 0, 3 do
			for c = 0, 2 do
				k.cy("z", -.5 + c * .5, 3.35 + r * .45, 1.01, .02, .08, C.dark, M.Leather)
			end
		end
	end
	for _, s in ipairs({ -1, 1 }) do
		local a0, a1 = (s < 0) and -1.12 or 1.0, (s < 0) and -1.0 or 1.12
		k.b(a0, a1, 1.5, 2.55, -.1, .25, C.dark, M.Metal)
		local p0, p1 = (s < 0) and -1.2 or .95, (s < 0) and -.95 or 1.2
		k.b(p0, p1, 2.55, 2.7, -.55, .55, exec and fab or C.black, exec and smat or M.Rubber)
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- monitor
local SCREENS = {
	{ C.screenOn, C.blue, C.cyan, C.paper }, { rgb(26, 40, 30), C.green, C.mint, C.yellow },
	{ rgb(44, 26, 52), C.purple, C.pink, C.lilac }, { rgb(14, 20, 30), C.orange, C.cyan, C.white },
}
function OBJ.Monitor(cf, par, o)
	o = o or {}
	local k = kit("Monitor", cf, par, true)
	local sc = SCREENS[o.theme or 1]
	local hc = o.col or C.black
	k.b(-.6, .6, 0, .06, -.15, .55, hc, M.Metal)
	k.b(-.12, .12, .06, 1.3, .3, .42, C.alu, M.Metal)
	k.b(-.9, .9, .9, 2.05, .06, .3, hc, M.Metal)
	k.b(-1.22, 1.22, .78, 2.17, -.04, .06, sc[1], M.Neon, { name = "Screen" })
	k.b(-1.3, 1.3, 2.17, 2.25, -.05, .06, hc, M.Metal)
	k.b(-1.3, 1.3, .7, .78, -.05, .06, hc, M.Metal)
	k.b(-1.3, -1.22, .78, 2.17, -.05, .06, hc, M.Metal)
	k.b(1.22, 1.3, .78, 2.17, -.05, .06, hc, M.Metal)
	k.b(1.1, 1.16, .72, .76, -.06, -.05, C.cyan, M.Neon)
	for i = 0, 2 do k.b(.7 + i * .12, .78 + i * .12, .7 - .03, .7, -.02, .04, C.dark, M.Metal) end
	-- ekran icerigi (soyut arayuz, yazisiz)
	local z0, z1 = -.05, -.04
	k.b(-1.22, 1.22, .78, .86, z0, z1, C.dark, M.Neon)
	for i = 0, 4 do k.b(-1.15 + i * .12, -1.07 + i * .12, .8, .84, -.06, -.05, sc[2 + (i % 3)], M.Neon) end
	k.b(-1.15, -.75, .92, 2.1, z0, z1, sc[2], M.Neon)
	k.b(-.68, 1.15, 1.85, 2.1, z0, z1, sc[3], M.Neon)
	k.b(-.68, .2, .92, 1.78, z0, z1, sc[4], M.Neon)
	k.b(.27, 1.15, 1.35, 1.78, z0, z1, sc[2], M.Neon)
	k.b(.27, 1.15, .92, 1.28, z0, z1, sc[3], M.Neon)
	for i = 0, 3 do
		local w = .5 + ((i * 3) % 4) * .07
		k.b(-.62, -.62 + w, 1.0 + i * .18, 1.06 + i * .18, -.06, -.05, sc[1], M.Neon)
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- klavye
function OBJ.Keyboard(cf, par, o)
	o = o or {}
	local k = kit("Keyboard", cf, par, true)
	local base, key = o.base or C.anthracite, o.key or C.dark
	k.b(-1.1, 1.1, .02, .1, -.38, .38, base, M.Metal)
	k.b(-1.05, -.85, 0, .02, -.3, .3, C.black, M.Rubber)
	k.b(.85, 1.05, 0, .02, -.3, .3, C.black, M.Rubber)
	local rows = { 7, 7, 7, 6 }
	local z = .32
	for r, n in ipairs(rows) do
		local kz0 = z - .12
		local x0, x1 = -1.04, 1.04
		local gap = .03
		local w = (x1 - x0 - (n - 1) * gap) / n
		for i = 0, n - 1 do
			local a = x0 + i * (w + gap)
			local c = key
			if (r == 1 and i == 0) or (r == 3 and i == n - 1) then c = o.accent or C.orange end
			k.b(a, a + w, .1, .15, kz0, z, c, M.Metal)
		end
		z = z - .135
	end
	-- bosluk satiri
	k.b(-1.04, -.62, .1, .15, -.36, -.24, key, M.Metal)
	k.b(-.58, .46, .1, .15, -.36, -.24, key, M.Metal)
	k.b(.5, .74, .1, .15, -.36, -.24, key, M.Metal)
	k.b(.78, 1.04, .1, .15, -.36, -.24, key, M.Metal)
	k.b(-.9, -.84, .1, .11, .345, .365, C.green, M.Neon)
	return k.m
end

-- ---------------------------------------------------------------------------------------- fare + altlik
function OBJ.Mouse(cf, par, o)
	o = o or {}
	local k = kit("Mouse", cf, par, true)
	local pad = o.pad or C.indigo
	local body = o.col or C.dark
	k.b(-.43, .43, 0, .02, -.36, .36, pad, M.Rubber)
	k.b(-.45, .45, 0, .025, -.38, -.36, C.black, M.Fabric)
	k.b(-.45, .45, 0, .025, .36, .38, C.black, M.Fabric)
	k.b(-.45, -.43, 0, .025, -.36, .36, C.black, M.Fabric)
	k.b(.43, .45, 0, .025, -.36, .36, C.black, M.Fabric)
	local sl = { { .02, .045, .15, .26 }, { .045, .07, .16, .27 }, { .07, .095, .155, .26 }, { .095, .115, .14, .24 },
		{ .115, .13, .12, .21 }, { .13, .145, .095, .17 } }
	for i, s in ipairs(sl) do
		k.b(-s[3], s[3], s[1], s[2], -s[4], s[4], (i == 2) and C.gray or body, M.Metal)
	end
	k.b(-.095, -.025, .145, .16, -.17, -.03, body, M.Metal)
	k.b(.025, .095, .145, .16, -.17, -.03, body, M.Metal)
	k.cy("x", -.02, .175, -.11, .04, .06, C.gray, M.Rubber)
	k.b(-.02, .02, .145, .155, -.02, .02, C.cyan, M.Neon)
	k.b(-.17, -.16, .045, .095, -.1, .05, C.black, M.Rubber)
	k.b(.16, .17, .045, .095, -.1, .05, C.black, M.Rubber)
	k.b(-.175, -.17, .06, .08, -.08, -.04, C.gray, M.Metal)
	k.b(-.175, -.17, .06, .08, -.02, .02, C.gray, M.Metal)
	k.b(-.03, .03, .145, .15, .08, .12, o.accent or C.cyan, M.Metal)
	k.b(-.06, .06, .13, .135, .17, .2, o.accent or C.cyan, M.Metal)
	return k.m
end

-- ---------------------------------------------------------------------------------------- bilgisayar kasasi
function OBJ.PC(cf, par, o)
	o = o or {}
	local k = kit("PCTower", cf, par)
	local col = o.col or C.anthracite
	for _, c in ipairs({ { -.4, -.85 }, { .25, -.85 }, { -.4, .7 }, { .25, .7 } }) do
		k.b(c[1], c[1] + .15, 0, .06, c[2], c[2] + .15, C.black, M.Rubber)
	end
	k.b(-.45, .45, .06, 1.9, -.95, 1, col, M.Metal)
	k.b(-.45, .45, .06, 1.9, -1, -.95, C.dark, M.Metal)
	for i = 0, 6 do
		local x = -.39 + i * .12
		k.b(x, x + .06, .2, 1.45, -1.03, -1, C.black, M.Metal)
	end
	k.cy("z", 0, 1.7, -1.07, .07, .14, C.chrome, M.Metal)
	k.b(-.12, .12, 1.58, 1.6, -1.02, -1, o.led or C.cyan, M.Neon)
	k.b(-.32, -.24, 1.62, 1.66, -1.02, -1, C.black, M.Metal)
	k.b(-.32, -.24, 1.7, 1.74, -1.02, -1, C.black, M.Metal)
	k.b(.24, .32, 1.62, 1.68, -1.02, -1, C.pink, M.Metal)
	k.b(.24, .32, 1.71, 1.77, -1.02, -1, C.green, M.Metal)
	for i = 0, 5 do
		local y = .5 + i * .18
		k.b(.45, .47, y, y + .08, -.6, .6, C.black, M.Metal)
	end
	k.b(-.3, .3, 1.9, 1.93, -.6, -.2, C.black, M.Metal)
	k.b(-.3, .3, 1.9, 1.93, .1, .5, C.black, M.Metal)
	k.cy("z", 0, 1.3, 1, .03, .5, C.black, M.Metal)
	k.b(-.3, -.1, .4, 1.0, 1, 1.02, C.gray, M.Metal)
	return k.m
end

-- ---------------------------------------------------------------------------------------- dizustu bilgisayar
function OBJ.Laptop(cf, par, o)
	o = o or {}
	local k = kit("Laptop", cf, par, true)
	local col = o.col or C.alu
	k.b(-.75, .75, .01, .08, -.5, .5, col, M.Metal)
	k.b(-.6, -.45, 0, .01, -.4, -.3, C.black, M.Rubber)
	k.b(.45, .6, 0, .01, -.4, -.3, C.black, M.Rubber)
	local rows = 5
	for r = 0, rows - 1 do
		local z = .38 - r * .1
		local n = (r == rows - 1) and 3 or 6
		local w = (1.2 - (n - 1) * .02) / n
		for i = 0, n - 1 do
			local a = -.6 + i * (w + .02)
			k.b(a, a + w, .08, .1, z - .08, z, C.dark, M.Metal)
		end
	end
	k.b(-.3, .3, .08, .085, -.45, -.14, C.gray, M.Metal)
	-- kapak (arkaya 15 derece yatik; mentese tabanin arka ust kenarinda)
	local hinge = CF(0, .08, .5) * ANG(RAD(15), 0, 0)
	local lid = cf * hinge
	B(k.m, lid, -.75, .75, 0, 1.0, -.05, 0, col, M.Metal, { nc = true })
	B(k.m, lid, -.7, .7, .06, .95, -.055, -.05, C.black, M.Metal, { nc = true })
	B(k.m, lid, -.66, .66, .1, .9, -.06, -.055, (o.theme and SCREENS[o.theme][1]) or C.screenOn, M.Neon, { nc = true })
	B(k.m, lid, -.6, -.1, .5, .82, -.065, -.06, C.cyan, M.Neon, { nc = true })
	B(k.m, lid, -.05, .6, .5, .82, -.065, -.06, C.paper, M.Neon, { nc = true })
	return k.m
end

-- ---------------------------------------------------------------------------------------- masa lambasi
function OBJ.DeskLamp(cf, par, o)
	o = o or {}
	local k = kit("DeskLamp", cf, par, true)
	local col = o.col or C.red
	k.cy("y", 0, 0, 0, .06, .7, col, M.Metal)
	k.cy("y", 0, .06, 0, .04, .4, C.dark, M.Metal)
	k.b(-.07, -.05, .1, .22, -.04, .04, col, M.Metal)
	k.b(.05, .07, .1, .22, -.04, .04, col, M.Metal)
	k.cy("x", -.05, .18, 0, .1, .08, C.chrome, M.Metal)
	-- alt kol (iki paralel cubuk), egik
	local a1 = CF(0, .18, 0) * ANG(RAD(20), 0, 0)
	for _, s in ipairs({ -1, 1 }) do
		local x0 = (s < 0) and -.09 or .07
		B(k.m, cf * a1, x0, x0 + .02, -.02, 1.3, -.02, .02, col, M.Metal, { nc = true })
		B(k.m, cf * a1, (s < 0) and -.07 or .06, (s < 0) and -.06 or .07, .3, .9, -.008, .008, C.chrome, M.Metal, { nc = true })
	end
	local j2 = a1 * CF(0, 1.3, 0)
	B(k.m, cf * j2, -.07, -.02, -.04, .04, -.04, .04, C.chrome, M.Metal, { nc = true })
	B(k.m, cf * j2, .02, .07, -.04, .04, -.04, .04, C.chrome, M.Metal, { nc = true })
	-- ust kol (tek cubuk, iki eklem yarisi arasindan cikar), ileri egik
	local a2 = j2 * ANG(RAD(-100), 0, 0)
	B(k.m, cf * a2, -.02, .02, 0, 1.0, -.02, .02, col, M.Metal, { nc = true })
	local hd = a2 * CF(0, 1.05, 0) * ANG(RAD(-40), 0, 0)
	B(k.m, cf * hd, -.06, .06, 0, .12, -.06, .06, C.dark, M.Metal, { nc = true })
	local sh = hd * CF(0, .12, 0)
	local sl = { { .12, .2 }, { .2, .28 }, { .28, .36 }, { .36, .44 } }
	for i, s in ipairs(sl) do
		CY(k.m, cf * sh, "y", 0, (i - 1) * .06, 0, .06, s[2], col, M.Metal, { nc = true })
	end
	CY(k.m, cf * sh, "y", 0, .24, 0, .02, .38, C.white, M.Neon, { nc = true })
	k.b(.2, .26, .06, .09, -.03, .03, C.dark, M.Metal)
	k.b(-.02, .02, 0, .03, .38, .5, C.black, M.Rubber)
	k.cy("z", 0, .03, .35, .03, .04, C.dark, M.Rubber)
	return k.m
end

-- ---------------------------------------------------------------------------------------- masa telefonu
function OBJ.Phone(cf, par, o)
	o = o or {}
	local k = kit("DeskPhone", cf, par, true)
	local col = o.col or C.dark
	k.b(-.4, .4, 0, .08, -.35, .45, col, M.Metal)
	k.b(-.4, .4, .08, .12, -.35, .05, col, M.Metal)
	k.b(-.4, .4, .08, .2, .05, .45, col, M.Metal)
	-- ahize
	k.b(-.38, .38, .2, .28, .1, .44, C.black, M.Metal)
	k.b(-.38, -.24, .28, .34, .08, .46, C.black, M.Metal)
	k.b(.24, .38, .28, .34, .08, .46, C.black, M.Metal)
	-- tus takimi + ekran
	for r = 0, 3 do
		for c = 0, 2 do
			k.b(-.34 + c * .13, -.24 + c * .13, .12, .14, -.3 + r * .08, -.24 + r * .08, C.gray, M.Metal)
		end
	end
	k.b(.08, .34, .12, .135, -.3, -.06, C.screenOn, M.Neon)
	k.b(.14, .3, .12, .14, -.03, .03, C.red, M.Metal)
	-- kordon
	k.b(-.42, -.4, 0, .26, .38, .42, C.black, M.Rubber)
	k.b(-.6, -.42, 0, .03, .38, .42, C.black, M.Rubber)
	return k.m
end


-- ---------------------------------------------------------------------------------------- su damacanasi (sebil)
function OBJ.WaterDispenser(cf, par, o)
	o = o or {}
	local k = kit("WaterDispenser", cf, par)
	local body = o.col or C.offwhite
	k.b(-.7, .7, 0, .1, -.65, .7, C.dark, M.Metal)
	k.b(-.75, .75, .1, 3.2, -.7, .75, body, M.Metal)
	k.b(-.78, .78, 3.2, 3.35, -.73, .78, C.lgray, M.Metal)
	k.b(-.65, .65, .3, 1.7, -.73, -.7, body, M.Metal)
	k.b(-.4, .4, 1.5, 1.58, -.79, -.73, C.dark, M.Metal)
	k.b(-.5, .5, 2.0, 3.0, -.72, -.7, C.dark, M.Metal)
	k.b(-.45, .45, 2.0, 2.08, -.95, -.72, C.gray, M.Metal)
	for i = 0, 3 do k.b(-.4 + i * .22, -.3 + i * .22, 2.08, 2.1, -.92, -.75, C.dark, M.Metal) end
	for i, x in ipairs({ -.22, .22 }) do
		local c = (i == 1) and C.blue or C.red
		k.b(x - .08, x + .08, 2.6, 2.85, -.85, -.72, c, M.Metal)
		k.b(x - .03, x + .03, 2.5, 2.6, -.82, -.76, C.chrome, M.Metal)
		k.b(x - .05, x + .05, 2.85, 2.95, -.95, -.75, c, M.Metal)
		k.b(x - .03, x + .03, 3.05, 3.1, -.71, -.7, c, M.Neon)
	end
	-- sise yuvasi + damacana
	k.cy("y", 0, 3.35, 0, .15, 1.0, C.lgray, M.Metal)
	local gl = { tr = .35, ref = .15 }
	local sl = { { .3, .35 }, { .1, .6 }, { .1, .9 }, { .15, 1.1 }, { .4, 1.2 }, { .1, 1.25 }, { .35, 1.2 }, { .1, 1.25 },
		{ .25, 1.2 }, { .1, 1.1 }, { .07, .9 }, { .05, .6 } }
	local y = 3.5
	for i, s in ipairs(sl) do
		k.cy("y", 0, y, 0, s[1], s[2], C.water, M.Glass, gl)
		y = y + s[1]
	end
	-- bardaklik
	k.b(.75, .8, 2.3, 2.5, -.38, -.22, C.lgray, M.Metal)
	k.cy("y", .95, 1.9, -.3, 1.0, .3, C.white, M.Metal, { tr = .2 })
	k.cy("y", .95, 1.8, -.3, .1, .32, C.lgray, M.Metal)
	return k.m
end

-- ---------------------------------------------------------------------------------------- fotokopi kagidi kolileri
local function paperBox(k, x, y, z, rot, lid, stripe)
	local f = CF(x, y, z) * ANG(0, RAD(rot or 0), 0)
	local m = k.m
	B(m, k.cf * f, -.72, .72, 0, .86, -.47, .47, C.kraft, M.Cardboard)
	B(m, k.cf * f, -.75, .75, .86, .9, -.5, .5, lid or C.kraft, M.Cardboard)
	B(m, k.cf * f, -.75, .75, .62, .86, -.5, -.47, lid or C.kraft, M.Cardboard)
	B(m, k.cf * f, -.75, .75, .62, .86, .47, .5, lid or C.kraft, M.Cardboard)
	B(m, k.cf * f, -.75, -.72, .62, .86, -.47, .47, lid or C.kraft, M.Cardboard)
	B(m, k.cf * f, .72, .75, .62, .86, -.47, .47, lid or C.kraft, M.Cardboard)
	B(m, k.cf * f, -.73, -.72, .4, .52, -.15, .15, C.soil, M.Cardboard)
	B(m, k.cf * f, .72, .73, .4, .52, -.15, .15, C.soil, M.Cardboard)
	B(m, k.cf * f, -.72, .72, .2, .3, -.48, -.47, stripe or C.blue, M.Cardboard)
	B(m, k.cf * f, -.72, -.3, .32, .36, -.48, -.47, stripe or C.blue, M.Cardboard)
end
function OBJ.PaperBoxes(cf, par, o)
	o = o or {}
	local k = kit("PaperBoxes", cf, par)
	paperBox(k, 0, 0, 0, 0, nil, C.blue)
	paperBox(k, 0, .9, 0, 4, C.kraft, C.green)
	-- yaninda kapagi acik koli + paketler
	local f = CF(1.8, 0, .1) * ANG(0, RAD(-6), 0)
	local m = k.m
	B(m, cf * f, -.72, .72, 0, .06, -.47, .47, C.kraft, M.Cardboard)
	B(m, cf * f, -.72, .72, .06, .86, -.47, -.44, C.kraft, M.Cardboard)
	B(m, cf * f, -.72, .72, .06, .86, .44, .47, C.kraft, M.Cardboard)
	B(m, cf * f, -.72, -.69, .06, .86, -.44, .44, C.kraft, M.Cardboard)
	B(m, cf * f, .69, .72, .06, .86, -.44, .44, C.kraft, M.Cardboard)
	for i = 0, 4 do
		local y0 = .06 + i * .16
		B(m, cf * f, -.69, .69, y0, y0 + .15, -.43, .44, C.paper, M.Fabric)
		B(m, cf * f, -.2, .2, y0, y0 + .15, -.44, -.43, (i % 2 == 0) and C.red or C.cobalt, M.Fabric)
	end
	-- acik kapak kanatlari (disari dogru dusmus)
	B(m, cf * f * CF(0, .86, -.47) * ANG(RAD(-100), 0, 0), -.72, .72, 0, .45, 0, .02, C.kraft, M.Cardboard)
	B(m, cf * f * CF(0, .86, .47) * ANG(RAD(100), 0, 0), -.72, .72, 0, .45, -.02, 0, C.kraft, M.Cardboard)
	return k.m
end

-- ---------------------------------------------------------------------------------------- kagit destesi
function OBJ.PaperStack(cf, par, o)
	o = o or {}
	local k = kit("PaperStack", cf, par, true)
	local y = 0
	for i = 1, 16 do
		local dx = ((i * 7) % 5 - 2) * .008
		local dz = ((i * 3) % 5 - 2) * .008
		local c = (i % 5 == 0) and C.cream or C.paper
		k.b(-.35 + dx, .35 + dx, y, y + .012, -.5 + dz, .5 + dz, c, M.Fabric)
		y = y + .012
	end
	-- ustte zimbali iki sayfa + atas
	k.br(.05, y + .006, .02, .7, .012, 1.0, ANG(0, RAD(12), 0), C.paper, M.Fabric)
	k.br(.05, y + .018, .02, .7, .012, 1.0, ANG(0, RAD(16), 0), C.cream, M.Fabric)
	local yy = y + .024
	k.b(-.2, .1, yy, yy + .006, -.3, .2, C.gray, M.Fabric)
	k.b(-.2, .1, yy, yy + .006, .25, .38, C.gray, M.Fabric)
	k.b(.12, .14, yy, yy + .01, .33, .43, C.chrome, M.Metal)
	k.b(.16, .18, yy, yy + .01, .35, .45, C.chrome, M.Metal)
	return k.m
end

-- ---------------------------------------------------------------------------------------- tukenmez kalem (yatay, x ekseni boyunca)
function OBJ.Pen(cf, par, o)
	o = o or {}
	local k = kit("Pen", cf, par, true)
	local col = o.col or C.blue
	local yc = .028
	local x = -.31
	local seg = { { .012, .012, C.dark }, { .02, .022, C.chrome }, { .025, .032, C.chrome }, { .025, .042, C.chrome } }
	for _, s in ipairs(seg) do k.cy("x", x, yc, 0, s[1], s[2], s[3], M.Metal); x = x + s[1] end
	for i = 1, 10 do
		local ring = (i % 2 == 1)
		k.cy("x", x, yc, 0, .018, ring and .055 or .05, ring and C.black or col, ring and M.Rubber or M.Metal)
		x = x + .018
	end
	k.cy("x", x, yc, 0, .3, .05, col, M.Metal); x = x + .3
	k.cy("x", x, yc, 0, .02, .052, C.chrome, M.Metal); x = x + .02
	k.cy("x", x, yc, 0, .03, .045, col, M.Metal); x = x + .03
	k.cy("x", x, yc, 0, .03, .03, C.chrome, M.Metal)
	-- klips
	k.b(x - .19, x - .03, yc + .025, yc + .032, -.008, .008, C.chrome, M.Metal)
	k.b(x - .03, x - .01, yc + .025, yc + .04, -.008, .008, C.chrome, M.Metal)
	return k.m
end

-- ---------------------------------------------------------------------------------------- kalem kutusu (kalemlerle)
function OBJ.PenCup(cf, par, o)
	o = o or {}
	local k = kit("PenCup", cf, par, true)
	local col = o.col or C.cobalt
	local mat = M.Metal
	k.b(-.175, .175, 0, .03, -.175, .175, col, mat)
	k.b(-.175, .175, .03, .45, -.175, -.155, col, mat)
	k.b(-.175, .175, .03, .45, .155, .175, col, mat)
	k.b(-.175, -.155, .03, .45, -.155, .155, col, mat)
	k.b(.155, .175, .03, .45, -.155, .155, col, mat)
	for i = 0, 2 do
		local y = .1 + i * .12
		k.b(-.165, .165, y, y + .02, -.185, -.175, C.chrome, M.Metal)
	end
	local pens = { { -.085, -.085, C.blue }, { .075, -.07, C.red }, { -.07, .085, C.black } }
	for _, p in ipairs(pens) do
		k.cy("y", p[1], .03, p[2], .52, .05, p[3], M.Metal)
		k.cy("y", p[1], .55, p[2], .13, .056, p[3], M.Metal)
		k.cy("y", p[1], .68, p[2], .02, .04, C.chrome, M.Metal)
		k.b(p[1] + .028, p[1] + .036, .5, .66, p[2] - .006, p[2] + .006, C.chrome, M.Metal)
	end
	-- kursun kalem (alti kose ~ kare), cetvel
	k.b(.055, .105, .03, .6, .05, .1, C.yellow, M.Wood)
	k.b(.06, .1, .6, .64, .055, .095, C.chrome, M.Metal)
	k.b(.06, .1, .64, .68, .055, .095, C.pink, M.Rubber)
	k.b(-.05, .05, .03, .72, -.006, .006, C.white, M.Metal, { tr = .3 })
	return k.m
end

-- ---------------------------------------------------------------------------------------- kupa bardak
function OBJ.Mug(cf, par, o)
	o = o or {}
	local k = kit("Mug", cf, par, true)
	local col, band = o.col or C.mustard, o.band or C.white
	k.cy("y", 0, 0, 0, .02, .28, C.dark, M.Rubber)
	k.cy("y", 0, .02, 0, .13, .32, col, M.Marble)
	k.cy("y", 0, .15, 0, .05, .32, band, M.Marble)
	k.cy("y", 0, .2, 0, .2, .32, col, M.Marble)
	k.cy("y", 0, .4, 0, .01, .24, o.drink or C.coffee, M.Foil)
	k.ring(0, 0, .1355, .025, .4, .43, 12, col, M.Marble, nil, PI / 12)
	k.b(.16, .26, .3, .34, -.025, .025, col, M.Marble)
	k.b(.16, .26, .1, .14, -.025, .025, col, M.Marble)
	k.b(.26, .3, .1, .34, -.025, .025, col, M.Marble)
	return k.m
end

-- ---------------------------------------------------------------------------------------- surahi (cam, su dolu)
function OBJ.Pitcher(cf, par, o)
	o = o or {}
	local k = kit("Pitcher", cf, par, true)
	local wet = { tr = .3, ref = .1 }
	local dry = { tr = .65, ref = .15 }
	k.cy("y", 0, 0, 0, .03, .44, C.glass, M.Glass, dry)
	local y = .03
	local sl = { { .12, .5, wet }, { .12, .52, wet }, { .12, .52, wet }, { .1, .5, wet }, { .1, .48, dry }, { .08, .44, dry },
		{ .08, .42, dry }, { .06, .44, dry }, { .04, .48, dry } }
	for _, s in ipairs(sl) do
		k.cy("y", 0, y, 0, s[1], s[2], s[3] == wet and C.water or C.glass, M.Glass, s[3])
		y = y + s[1]
	end
	-- ağız (gaga) ve kulp
	k.wedge(0, y - .03, -.28, .14, .06, .08, ANG(0, PI, 0), C.glass, M.Glass, dry)
	k.b(-.025, .025, .55, .6, .24, .38, C.glass, M.Glass, dry)
	k.b(-.025, .025, .2, .25, .26, .38, C.glass, M.Glass, dry)
	k.b(-.025, .025, .2, .6, .38, .42, C.glass, M.Glass, dry)
	-- kapak
	k.cy("y", 0, y, .04, .03, .34, C.dark, M.Metal)
	k.cy("y", 0, y + .03, .04, .05, .12, C.dark, M.Metal)
	k.b(-.05, .05, y, y + .02, .21, .26, C.dark, M.Metal)
	for _, ty in ipairs({ .17, .25, .33 }) do k.b(.26, .266, ty, ty + .006, -.04, .04, C.white, M.Glass, { tr = .4 }) end
	k.b(-.04, .04, y, y + .025, .26, .3, C.dark, M.Metal)
	return k.m
end

-- ---------------------------------------------------------------------------------------- makas (masada yatay)
function OBJ.Scissors(cf, par, o)
	o = o or {}
	local k = kit("Scissors", cf, par, true)
	local col = o.col or C.orange
	local t = .012
	for layer = 0, 1 do
		local s = (layer == 0) and 1 or -1
		local y0 = layer * t
		local rot = ANG(0, RAD(6 * s), 0)
		local f = CF(0, 0, 0) * rot
		-- bicak (pivotun -x tarafi) ve sap (pivotun +x tarafi)
		B(k.m, cf * f, -.62, -.04, y0, y0 + t, -.03, .03, C.chrome, M.Metal, { nc = true })
		B(k.m, cf * f, -.04, .1, y0, y0 + t, -.035, .035, C.chrome, M.Metal, { nc = true })
		B(k.m, cf * f, .1, .215, y0, y0 + t, -.025 + s * .06, .025 + s * .06, col, M.Rubber, { nc = true })
		-- sap halkasi (8 parca)
		local cx, cz = .32, s * .09
		local ri, w = .07, .035
		local half = ri * math.tan(PI / 8)
		for i = 0, 7 do
			local a = i * PI / 4
			local r = ri + w / 2
			B(k.m, cf * f * CF(cx + math.cos(a) * r, y0 + t / 2, cz + math.sin(a) * r) * ANG(0, -a, 0),
				-w / 2, w / 2, -t / 2, t / 2, -half, half, col, M.Rubber, { nc = true })
		end
	end
	k.cy("y", 0, 2 * t, 0, .01, .04, C.dark, M.Metal)
	return k.m
end

-- ---------------------------------------------------------------------------------------- tel cop kutusu
function OBJ.TrashBin(cf, par, o)
	o = o or {}
	local s = o.s or 1
	local k = kit("TrashBin", cf, par, s < .8)
	local col = o.col or C.dark
	k.cy("y", 0, 0, 0, .05 * s, 1.0 * s, col, M.Metal)
	local n = 16
	for i = 0, n - 1 do
		local a = i * 2 * PI / n
		local r = .48 * s
		k.br(math.sin(a) * r, .5 * s, math.cos(a) * r, .04 * s, .9 * s, .04 * s, ANG(0, a, 0), col, M.Metal)
	end
	k.ring(0, 0, .46 * s, .04 * s, .95 * s, 1.0 * s, n, col, M.Metal)
	k.cy("y", 0, .05 * s, 0, .75 * s, .8 * s, C.black, M.Rubber)
	local papers = { { -.12, .14 }, { .14, .05 }, { 0, -.16 } }
	for i, p in ipairs(papers) do
		k.ball(p[1] * s, .8 * s + .075 * s, p[2] * s, .15 * s, (i == 2) and C.yellow or C.paper, M.Fabric)
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- sarj kablosu + telefon
function OBJ.Charger(cf, par, o)
	o = o or {}
	local k = kit("ChargerCable", cf, par, true)
	local cc = o.col or C.white
	-- adaptor
	k.b(-.1, .1, 0, .12, -.1, .1, cc, M.Metal)
	k.b(-.06, -.04, .04, .08, -.16, -.1, C.chrome, M.Metal)
	k.b(.04, .06, .04, .08, -.16, -.1, C.chrome, M.Metal)
	k.b(-.03, .03, .03, .09, .1, .16, cc, M.Rubber)
	-- kablo (dik acili yol, masada)
	local path = { { 0, .16 }, { 0, .45 }, { .35, .45 }, { .35, .25 }, { .7, .25 }, { .7, .6 }, { 1.05, .6 }, { 1.05, .4 }, { 1.3, .4 } }
	local w = .03
	for i = 1, #path - 1 do
		local a, b = path[i], path[i + 1]
		local x0, x1 = math.min(a[1], b[1]), math.max(a[1], b[1])
		local z0, z1 = math.min(a[2], b[2]), math.max(a[2], b[2])
		if x1 - x0 < 1e-6 then x0, x1 = x0 - w / 2, x1 + w / 2; if i > 1 then z0 = z0 + ((a[2] < b[2]) and w / 2 or 0); z1 = z1 - ((a[2] < b[2]) and 0 or w / 2) end
		else z0, z1 = z0 - w / 2, z1 + w / 2; x0 = x0 + ((a[1] < b[1]) and w / 2 or 0); x1 = x1 - ((a[1] < b[1]) and 0 or w / 2) end
		k.b(x0, x1, 0, w, z0, z1, cc, M.Rubber)
	end
	k.b(.45, .6, 0, .01, .5, .56, C.dark, M.Fabric)
	k.b(.66, .74, .03, .036, .2, .3, C.red, M.Rubber)
	k.b(-.02, .02, .12, .125, -.02, .02, C.green, M.Neon)
	-- telefon
	local px = 1.3
	k.b(px, px + .06, 0, .03, .38, .42, cc, M.Rubber)
	k.b(px + .06, px + .44, 0, .04, .2, .6, C.dark, M.Metal)
	k.b(px + .08, px + .42, .04, .045, .22, .58, C.screenOn, M.Neon)
	k.b(px + .36, px + .4, .045, .05, .26, .3, C.black, M.Metal)
	k.b(px + .3, px + .34, .045, .05, .27, .29, C.black, M.Metal)
	k.b(px + .08, px + .42, .045, .05, .22, .23, C.cyan, M.Neon)
	return k.m
end

-- ---------------------------------------------------------------------------------------- uzatma kablosu (grup priz)
function OBJ.PowerStrip(cf, par, o)
	o = o or {}
	local k = kit("PowerStrip", cf, par, true)
	k.b(-.9, .9, .02, .16, -.18, .18, C.white, M.Metal)
	for _, c in ipairs({ { -.85, -.15 }, { .75, -.15 }, { -.85, .09 }, { .75, .09 } }) do
		k.b(c[1], c[1] + .1, 0, .02, c[2], c[2] + .06, C.black, M.Rubber)
	end
	k.b(.65, .82, .16, .19, -.08, .08, C.red, M.Metal)
	k.b(.7, .77, .19, .2, -.03, .03, C.orange, M.Neon)
	for i = 0, 3 do
		local x = -.7 + i * .32
		k.cy("y", x, .16, 0, .015, .24, C.lgray, M.Metal)
		if i == 1 or i == 3 then
			k.b(x - .07, x - .04, .175, .18, -.015, .015, C.black, M.Metal)
			k.b(x + .04, x + .07, .175, .18, -.015, .015, C.black, M.Metal)
		end
	end
	-- iki fis takili
	for _, x in ipairs({ -.7, -.06 }) do
		k.cy("y", x, .175, 0, .2, .2, C.black, M.Rubber)
		k.b(x - .03, x + .03, .22, .28, .1, .3, C.black, M.Rubber)
	end
	-- kablo
	k.b(.9, 1.6, 0, .05, -.025, .025, C.white, M.Rubber)
	k.b(1.6, 1.65, 0, .05, -.025, .4, C.white, M.Rubber)
	return k.m
end

-- ---------------------------------------------------------------------------------------- zimba + zimba teli kutusu
function OBJ.Stapler(cf, par, o)
	o = o or {}
	local k = kit("Stapler", cf, par, true)
	local col = o.col or C.red
	k.b(-.08, .08, 0, .01, -.4, -.3, C.black, M.Rubber)
	k.b(-.08, .08, 0, .01, .25, .35, C.black, M.Rubber)
	k.b(-.1, .1, .01, .05, -.45, .4, C.dark, M.Metal)
	k.b(-.06, .06, .05, .055, -.43, -.33, C.chrome, M.Metal)
	k.b(-.08, .08, .05, .14, .28, .4, C.dark, M.Metal)
	k.cy("x", -.1, .12, .34, .02, .04, C.chrome, M.Metal)
	k.cy("x", .08, .12, .34, .02, .04, C.chrome, M.Metal)
	-- magazin
	k.b(-.07, .07, .14, .15, -.38, .28, C.chrome, M.Metal)
	k.b(-.07, -.06, .15, .19, -.38, .28, C.chrome, M.Metal)
	k.b(.06, .07, .15, .19, -.38, .28, C.chrome, M.Metal)
	k.b(-.04, .04, .15, .17, -.34, .2, C.gray, M.Metal)
	k.cy("z", 0, .18, .2, .06, .02, C.chrome, M.Metal)
	-- ust kapak
	k.b(-.09, .09, .19, .25, -.42, .3, col, M.Metal)
	k.b(-.09, .09, .14, .25, .3, .42, col, M.Metal)
	k.b(-.1, -.09, .17, .24, -.3, .2, C.dark, M.Metal)
	k.b(.09, .1, .17, .24, -.3, .2, C.dark, M.Metal)
	k.b(-.06, .06, .25, .27, -.38, -.1, C.black, M.Rubber)
	-- tel kutusu
	k.b(.2, .4, 0, .08, -.2, 0, C.yellow, M.Cardboard)
	k.b(.2, .4, .08, .09, -.2, 0, C.dark, M.Cardboard)
	k.b(.24, .36, .09, .1, -.18, -.02, C.chrome, M.Metal)
	k.b(.19, .2, .02, .06, -.15, -.05, C.dark, M.Cardboard)
	return k.m
end

-- ---------------------------------------------------------------------------------------- hesap makinesi
function OBJ.Calculator(cf, par, o)
	o = o or {}
	local k = kit("Calculator", cf, par, true)
	local col = o.col or C.dark
	k.b(-.28, .28, 0, .06, -.42, .42, col, M.Metal)
	k.b(-.24, .24, .06, .065, .2, .38, C.black, M.Metal)
	k.b(-.2, .2, .065, .07, .23, .35, rgb(150, 170, 120), M.Neon)
	for i = 0, 3 do k.b(-.2 + i * .1, -.12 + i * .1, .06, .065, .14, .18, C.soil, M.Metal) end
	for r = 0, 4 do
		for c = 0, 3 do
			local x0 = -.23 + c * .12
			local z0 = -.38 + r * .1
			local kc = (c == 3) and (o.accent or C.orange) or ((r == 0 and c == 0) and C.red or C.gray)
			k.b(x0, x0 + .1, .06, .085, z0, z0 + .08, kc, M.Rubber)
		end
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- not defteri (sert kapak, lastikli)
function OBJ.Notebook(cf, par, o)
	o = o or {}
	local k = kit("Notebook", cf, par, true)
	local col = o.col or C.burgundy
	k.b(-.36, .36, 0, .02, -.5, .5, col, M.Leather)
	local y = .02
	for i = 1, 8 do
		k.b(-.34, .35, y, y + .012, -.48, .48, (i % 2 == 0) and C.cream or C.paper, M.Fabric)
		y = y + .012
	end
	k.b(-.36, .36, y, y + .02, -.5, .5, col, M.Leather)
	k.b(-.38, -.36, 0, y + .02, -.5, .5, col, M.Leather)
	local t = y + .02
	k.b(.26, .29, t, t + .006, -.5, .5, C.black, M.Rubber)
	k.b(.26, .29, 0, t + .006, -.506, -.5, C.black, M.Rubber)
	k.b(.26, .29, 0, t + .006, .5, .506, C.black, M.Rubber)
	k.b(-.1, -.07, .02 + .005, .02 + .04, -.56, -.5, C.yellow, M.Fabric)
	k.b(-.1, -.07, 0, .025, -.62, -.5, C.yellow, M.Fabric)
	for _, c in ipairs({ { .3, -.48 }, { .3, .44 }, { -.34, -.48 }, { -.34, .44 } }) do
		k.b(c[1], c[1] + .06, t, t + .004, c[2], c[2] + .04, C.brass, M.Metal)
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- dosya klasorleri (6 adet, sirtlari onde)
local BINDER_COLS = { C.red, C.cobalt, C.yellow, C.green, C.purple, C.orange, C.teal, C.pink }
function OBJ.Binders(cf, par, o)
	o = o or {}
	local k = kit("Binders", cf, par, o.small ~= false)
	local n = o.n or 6
	local w = .28
	for i = 0, n - 1 do
		local x = (i - (n - 1) / 2) * w
		local col = pick(BINDER_COLS, i + 1 + (o.shift or 0))
		k.b(x - .14, x + .14, 0, 1.05, -.475, -.445, col, M.Cardboard)
		k.b(x - .14, x - .12, 0, 1.05, -.445, .475, col, M.Cardboard)
		k.b(x + .12, x + .14, 0, 1.05, -.445, .475, col, M.Cardboard)
		k.b(x - .12, x + .12, .03, 1.0, -.445, .45, C.paper, M.Fabric)
		k.b(x - .09, x + .09, .55, .85, -.485, -.475, C.white, M.Cardboard)
		k.cy("z", x, .3, -.485, .01, .12, C.black, M.Metal)
	end
	return k.m
end


-- ---------------------------------------------------------------------------------------- dosya dolabi (4 cekmece)
function OBJ.FilingCabinet(cf, par, o)
	o = o or {}
	local k = kit("FilingCabinet", cf, par)
	local col = o.col or C.teal
	k.b(-.85, .85, 0, .15, -1.15, 1.2, C.dark, M.Metal)
	k.b(-.9, .9, .15, 4.3, -1.2, 1.25, col, M.Metal)
	k.b(-.92, .92, 4.3, 4.4, -1.24, 1.27, C.dark, M.Metal)
	for i = 0, 3 do
		local y0 = .2 + i * 1.02
		local y1 = y0 + .98
		local yc = y1 - .35
		k.b(-.86, .86, y0, y1, -1.26, -1.2, col, M.Metal)
		k.b(-.35, -.3, yc - .04, yc + .04, -1.32, -1.26, C.chrome, M.Metal)
		k.b(.3, .35, yc - .04, yc + .04, -1.32, -1.26, C.chrome, M.Metal)
		k.b(-.35, .35, yc - .04, yc + .04, -1.38, -1.32, C.chrome, M.Metal)
		k.b(-.25, .25, yc + .12, yc + .28, -1.28, -1.26, C.chrome, M.Metal)
		k.b(-.21, .21, yc + .15, yc + .25, -1.29, -1.28, C.paper, M.Cardboard)
	end
	k.cy("z", .62, 3.85, -1.29, .03, .12, C.brass, M.Metal)
	return k.m
end

-- ---------------------------------------------------------------------------------------- metal arsiv rafi
function OBJ.Shelving(cf, par, o)
	o = o or {}
	local k = kit("Shelving", cf, par)
	local col = o.col or C.orange
	local W, D = o.w or 3, 1
	for _, x in ipairs({ -1, 1 }) do
		for _, z in ipairs({ -1, 1 }) do
			local x0, x1 = (x < 0) and -W or W - .12, (x < 0) and -W + .12 or W
			local z0, z1 = (z < 0) and -D or D - .12, (z < 0) and -D + .12 or D
			k.b(x0, x1, .05, 8, z0, z1, col, M.Metal)
			k.b(x0 - ((x < 0) and .03 or 0), x1 + ((x > 0) and .03 or 0), 0, .05, z0 - ((z < 0) and .03 or 0), z1 + ((z > 0) and .03 or 0), C.dark, M.Metal)
		end
	end
	local SHELF_Y = { .3, 2.1, 3.9, 5.7, 7.5 }
	for _, y in ipairs(SHELF_Y) do
		k.b(-W + .12, W - .12, y, y + .1, -D, D, C.lgray, M.Metal)
		k.b(-W + .12, W - .12, y - .15, y, -D, -D + .04, col, M.Metal)
		k.b(-W + .12, W - .12, y - .15, y, D - .04, D, col, M.Metal)
	end
	local L = math.sqrt(7.1 ^ 2 + (2 * D - .24) ^ 2)
	local th = math.atan((2 * D - .24) / 7.1)
	for _, x in ipairs({ -1, 1 }) do
		local xa = x * (W + .01)
		local xb = x * (W + .03)
		k.br(xa, 3.95, 0, .02, L, .06, ANG(th, 0, 0), C.dark, M.Metal)
		k.br(xb, 3.95, 0, .02, L, .06, ANG(-th, 0, 0), C.dark, M.Metal)
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- arsiv kutulari (3 adet)
function OBJ.ArchiveBoxes(cf, par, o)
	o = o or {}
	local k = kit("ArchiveBoxes", cf, par)
	local lids = o.lids or { C.kraft, C.teal, C.kraft }
	for i = 0, 2 do
		local x = (i - 1) * 1.2
		local lid = lids[i + 1]
		k.b(x - .55, x + .55, 0, .85, -.85, .85, C.kraft, M.Cardboard)
		k.b(x - .58, x + .58, .85, .9, -.88, .88, lid, M.Cardboard)
		k.b(x - .58, x + .58, .65, .85, -.88, -.85, lid, M.Cardboard)
		k.b(x - .58, x + .58, .65, .85, .85, .88, lid, M.Cardboard)
		k.b(x - .58, x - .55, .65, .85, -.85, .85, lid, M.Cardboard)
		k.b(x + .55, x + .58, .65, .85, -.85, .85, lid, M.Cardboard)
		k.b(x - .2, x + .2, .48, .6, -.86, -.85, C.soil, M.Cardboard)
		k.b(x - .3, x + .3, .12, .4, -.86, -.85, C.paper, M.Cardboard)
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- toplanti masasi
function OBJ.MeetingTable(cf, par, o)
	o = o or {}
	local k = kit("MeetingTable", cf, par)
	local L, D = o.l or 10, o.d or 3
	k.b(-L, L, 2.85, 3, -D, D, o.top or C.walnut, M.Wood)
	k.b(-L - .06, L + .06, 2.85, 3, -D - .06, -D, C.brass, M.Metal)
	k.b(-L - .06, L + .06, 2.85, 3, D, D + .06, C.brass, M.Metal)
	k.b(-L - .06, -L, 2.85, 3, -D, D, C.brass, M.Metal)
	k.b(L, L + .06, 2.85, 3, -D, D, C.brass, M.Metal)
	for _, s in ipairs({ -1, 1 }) do
		local xc = s * (L * .6)
		k.b(xc - .3, xc + .3, .15, 2.75, -1.5, 1.5, C.anthracite, M.Metal)
		k.b(xc - .5, xc + .5, 0, .15, -2, 2, C.anthracite, M.Metal)
		k.b(xc - .5, xc + .5, 2.75, 2.85, -2, 2, C.anthracite, M.Metal)
	end
	k.b(-L * .6 + .5, L * .6 - .5, 2.55, 2.85, -.2, .2, C.anthracite, M.Metal)
	-- kablo kutusu kapagi + priz modulleri
	k.b(-1.5, 1.5, 3, 3.02, -.4, .4, C.alu, M.Metal)
	for _, x0 in ipairs({ -1.3, .1 }) do
		k.b(x0, x0 + 1.2, 3.02, 3.04, -.25, .25, C.dark, M.Metal)
		k.b(x0 + .1, x0 + .4, 3.04, 3.05, -.15, .15, C.black, M.Metal)
		k.b(x0 + .5, x0 + .8, 3.04, 3.05, -.15, .15, C.black, M.Metal)
		k.b(x0 + .9, x0 + 1.0, 3.04, 3.05, -.08, -.02, C.lgray, M.Metal)
		k.b(x0 + .9, x0 + 1.0, 3.04, 3.05, .02, .08, C.lgray, M.Metal)
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- tavan projeksiyonu (y = 0 tavan yuzeyi, asagi sarkar)
function OBJ.Projector(cf, par, o)
	o = o or {}
	local k = kit("Projector", cf, par)
	k.cy("y", 0, -.05, 0, .05, .8, C.white, M.Metal)
	k.cy("y", 0, -1.5, 0, 1.45, .15, C.white, M.Metal)
	k.b(-.6, .6, -1.58, -1.5, -.5, .5, C.white, M.Metal)
	for _, x in ipairs({ -.5, .5 }) do
		for _, z in ipairs({ -.4, .4 }) do k.cy("y", x, -1.78, z, .2, .05, C.chrome, M.Metal) end
	end
	k.b(-.75, .75, -2.28, -1.78, -.7, .7, C.offwhite, M.Metal)
	k.cy("z", .35, -2.03, -.78, .08, .4, C.dark, M.Metal)
	k.cy("z", .35, -2.03, -.84, .06, .44, C.black, M.Rubber)
	k.cy("z", .35, -2.03, -.86, .02, .3, C.glass, M.Glass, { tr = .2, ref = .3 })
	for i = 0, 4 do
		local z = -.5 + i * .22
		k.b(.75, .77, -2.2, -1.86, z, z + .12, C.dark, M.Metal)
	end
	k.b(-.5, -.42, -2.0, -1.96, -.71, -.7, C.green, M.Neon)
	k.b(-.35, -.27, -2.0, -1.96, -.71, -.7, C.orange, M.Neon)
	k.b(-.5, .4, -2.2, -1.86, .7, .72, C.dark, M.Metal)
	k.b(-.04, .04, -1.78, -1.58, .55, .6, C.black, M.Rubber)
	return k.m
end

-- ---------------------------------------------------------------------------------------- duvar ekrani (z = 0 duvar yuzu, -Z disari)
function OBJ.WallTV(cf, par, o)
	o = o or {}
	local k = kit("WallTV", cf, par)
	local W, H = o.w or 3.3, o.h or 1.9
	k.b(-.8, .8, -.5, .5, -.05, 0, C.dark, M.Metal)
	k.b(-.6, -.5, -.1, .1, -.35, -.05, C.dark, M.Metal)
	k.b(.5, .6, -.1, .1, -.35, -.05, C.dark, M.Metal)
	k.b(-W + .3, W - .3, -H + .3, H - .3, -.55, -.35, C.black, M.Metal)
	k.b(-W, W, -H, H, -.6, -.55, C.black, M.Metal)
	k.b(-W + .1, W - .1, -H + .1, H - .1, -.66, -.6, rgb(18, 24, 38), M.Neon, { name = "Screen" })
	k.b(-W, W, H - .1, H, -.67, -.6, C.black, M.Metal)
	k.b(-W, W, -H, -H + .1, -.67, -.6, C.black, M.Metal)
	k.b(-W, -W + .1, -H + .1, H - .1, -.67, -.6, C.black, M.Metal)
	k.b(W - .1, W, -H + .1, H - .1, -.67, -.6, C.black, M.Metal)
	-- sunum (soyut grafik)
	local z0, z1 = -.67, -.66
	k.b(-W + .3, W - .3, H - .5, H - .3, z0, z1, C.terracotta, M.Neon)
	local bars = { .5, .9, .7, 1.3, 1.1 }
	for i, h in ipairs(bars) do
		local x = -W + .5 + (i - 1) * .55
		k.b(x, x + .35, -H + .4, -H + .4 + h, z0, z1, pick({ C.cyan, C.mustard, C.mint, C.salmon, C.lilac }, i), M.Neon)
	end
	k.cy("z", 1.4, -.1, z0, .01, 1.6, C.mustard, M.Neon)
	k.b(.4, .6, .9, 1.0, z0, z1, C.cyan, M.Neon)
	k.b(.4, .6, .7, .8, z0, z1, C.salmon, M.Neon)
	k.b(-.1, .1, -H + .15, -H + .2, -.67, -.66, C.white, M.Neon)
	-- ses cubugu
	k.b(-.2, .2, -H - .45, -H - .25, -.15, 0, C.dark, M.Metal)
	k.b(-2.4, 2.4, -H - .5, -H - .2, -.45, -.15, C.anthracite, M.Fabric)
	k.b(-2.3, 2.3, -H - .48, -H - .22, -.47, -.45, C.black, M.Fabric)
	if o.drop then
		k.b(-.12, .12, -H - .25, -.5, -.06, 0, C.white, M.Metal)
		k.b(-.12, .12, -o.drop, -H - .45, -.06, 0, C.white, M.Metal)
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- beyaz tahta (duvara)
function OBJ.Whiteboard(cf, par, o)
	o = o or {}
	local k = kit("Whiteboard", cf, par)
	local W, H = o.w or 4, o.h or 2
	k.b(-W, W, H - .12, H, -.1, 0, C.alu, M.Metal)
	k.b(-W, W, -H, -H + .12, -.1, 0, C.alu, M.Metal)
	k.b(-W, -W + .12, -H + .12, H - .12, -.1, 0, C.alu, M.Metal)
	k.b(W - .12, W, -H + .12, H - .12, -.1, 0, C.alu, M.Metal)
	k.b(-W + .12, W - .12, -H + .12, H - .12, -.04, 0, C.white, M.Metal, { ref = .08 })
	-- cizimler (akis semasi, yazisiz)
	local z0, z1 = -.045, -.04
	local function rect(x0, x1, y0, y1, col)
		local t = .04
		k.b(x0, x1, y1 - t, y1, z0, z1, col, M.Metal)
		k.b(x0, x1, y0, y0 + t, z0, z1, col, M.Metal)
		k.b(x0, x0 + t, y0 + t, y1 - t, z0, z1, col, M.Metal)
		k.b(x1 - t, x1, y0 + t, y1 - t, z0, z1, col, M.Metal)
	end
	rect(-3.3, -1.9, .4, 1.4, C.blue)
	rect(-.7, .7, .4, 1.4, C.red)
	rect(1.9, 3.3, .4, 1.4, C.green)
	rect(-.7, .7, -1.5, -.5, C.black)
	k.b(-1.9, -.7, .88, .92, z0, z1, C.black, M.Metal)
	k.b(.7, 1.9, .88, .92, z0, z1, C.black, M.Metal)
	k.b(-.02, .02, -.5, .4, z0, z1, C.black, M.Metal)
	k.br(-.78, .95, -.0475, .2, .04, .005, ANG(0, 0, RAD(35)), C.black, M.Metal)
	k.br(-.78, .85, -.0525, .2, .04, .005, ANG(0, 0, RAD(-35)), C.black, M.Metal)
	-- tepsi + kalemler + silgi
	k.b(-3, 3, -H - .2, -H - .1, -.35, 0, C.alu, M.Metal)
	k.b(-3, 3, -H - .1, -H - .02, -.35, -.3, C.alu, M.Metal)
	local mk2 = { C.black, C.blue, C.red }
	for i, c in ipairs(mk2) do
		local x = -2.6 + (i - 1) * .8
		local y = -H - .1 + .056
		k.cy("x", x, y, -.18, .5, .1, C.white, M.Metal)
		k.cy("x", x + .5, y, -.18, .15, .11, c, M.Metal)
		k.cy("x", x - .03, y, -.18, .03, .08, c, M.Metal)
	end
	k.b(1.2, 1.6, -H - .1, -H - .02, -.29, -.11, C.dark, M.Fabric)
	k.b(1.2, 1.6, -H - .02, -H + .06, -.27, -.13, C.cobalt, M.Wood)
	return k.m
end

-- ---------------------------------------------------------------------------------------- yonetici masasi
function OBJ.ExecDesk(cf, par, o)
	o = o or {}
	local k = kit("ExecDesk", cf, par)
	local wd = o.col or C.walnut
	k.b(-4.5, 4.5, 2.9, 3.1, -2, 2, wd, M.Wood)
	k.b(-3.5, 3.5, 3.1, 3.11, -1.6, .8, o.inlay or C.bottle, M.Leather)
	k.b(-4.56, 4.56, 2.9, 3.1, -2.06, -2, C.brass, M.Metal)
	k.b(-4.56, 4.56, 2.9, 3.1, 2, 2.06, C.brass, M.Metal)
	k.b(-4.56, -4.5, 2.9, 3.1, -2, 2, C.brass, M.Metal)
	k.b(4.5, 4.56, 2.9, 3.1, -2, 2, C.brass, M.Metal)
	for _, s in ipairs({ -1, 1 }) do
		local x0, x1 = (s < 0) and -4.4 or 2.6, (s < 0) and -2.6 or 4.4
		k.b(x0, x1, .1, 2.9, -1.8, 1.8, wd, M.Wood)
		k.b(x0 + .1, x1 - .1, 0, .1, -1.7, 1.7, C.black, M.Metal)
	end
	for i = 0, 2 do
		local y0 = .2 + i * .9
		k.b(-4.3, -2.7, y0, y0 + .85, -1.86, -1.8, wd, M.Wood)
		k.b(-3.8, -3.2, y0 + .55, y0 + .62, -1.94, -1.86, C.brass, M.Metal)
	end
	k.b(2.7, 4.3, .2, 2.75, -1.86, -1.8, wd, M.Wood)
	k.cy("z", 2.95, 1.6, -1.94, .08, .12, C.brass, M.Metal)
	k.b(-2.6, 2.6, .8, 2.9, 1.6, 1.8, wd, M.Wood)
	k.b(-2.6, 2.6, 1.0, 1.08, 1.8, 1.84, C.brass, M.Metal)
	k.b(-2.6, 2.6, 2.6, 2.68, 1.8, 1.84, C.brass, M.Metal)
	return k.m
end

-- ---------------------------------------------------------------------------------------- kitaplik (kitaplarla)
local function lcg(seed)
	local s = seed
	return function() s = (s * 1103515245 + 12345) % 2147483648; return s / 2147483648 end
end
local BOOK_COLS = { C.burgundy, C.cobalt, C.bottle, C.mustard, C.plum, C.rust, C.petrol, C.cream, C.charcoal, C.salmon, C.teal, C.ochre }
function OBJ.Bookshelf(cf, par, o)
	o = o or {}
	local k = kit("Bookshelf", cf, par)
	local wd = o.col or C.woodD
	local rnd = lcg(o.seed or 7)
	k.b(-2.5, -2.35, 0, 7.5, -.75, .75, wd, M.Wood)
	k.b(2.35, 2.5, 0, 7.5, -.75, .75, wd, M.Wood)
	k.b(-2.35, 2.35, 7.35, 7.5, -.75, .75, wd, M.Wood)
	k.b(-2.35, 2.35, 0, .35, -.7, .75, wd, M.Wood)
	k.b(-2.35, 2.35, .35, 7.35, .65, .75, o.back or C.bottle, M.Wood)
	local levels = { .35, 2.05, 3.7, 5.35 }
	for i = 2, 4 do k.b(-2.35, 2.35, levels[i] - .1, levels[i], -.75, .65, wd, M.Wood) end
	for li, y in ipairs(levels) do
		local top = (li < 4) and (levels[li + 1] - .1) or 7.35
		local x = -2.3
		local stop = (li % 2 == 1) and 1.0 or 2.3
		while true do
			local w = .1 + rnd() * .12
			if x + w > stop then break end
			local h = math.min(top - y - .08, 1.0 + rnd() * .5)
			local d = .9 + rnd() * .15
			local c = BOOK_COLS[1 + math.floor(rnd() * #BOOK_COLS)]
			k.b(x, x + w, y, y + h, -d / 2 - .05, d / 2 - .05, c, M.Fabric)
			x = x + w + .005
		end
		if li % 2 == 1 then
			-- kitap destegi + vazo
			k.b(x + .02, x + .06, y, y + .6, -.4, .3, C.brass, M.Metal)
			k.b(x + .06, x + .4, y, y + .03, -.4, .3, C.brass, M.Metal)
			local vx = 1.75
			k.cy("y", vx, y, -.1, .05, .4, C.white, M.Marble)
			k.cy("y", vx, y + .05, -.1, .35, .55, C.coral, M.Marble)
			k.cy("y", vx, y + .4, -.1, .2, .36, C.coral, M.Marble)
			k.cy("y", vx, y + .6, -.1, .08, .26, C.coral, M.Marble)
		end
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- buyuk saksi bitkisi (kademeli yapraklar)
function OBJ.Plant(cf, par, o)
	o = o or {}
	local k = kit("Plant", cf, par)
	local pot = o.pot or C.terracotta
	k.cy("y", 0, 0, 0, .1, 1.0, C.dark, M.Concrete)
	k.cy("y", 0, .1, 0, .55, 1.1, pot, M.Concrete)
	k.cy("y", 0, .65, 0, .1, 1.1, o.band or C.cream, M.Concrete)
	k.cy("y", 0, .75, 0, .25, 1.1, pot, M.Concrete)
	k.cy("y", 0, 1.0, 0, .15, 1.25, pot, M.Concrete)
	k.cy("y", 0, 1.15, 0, .03, 1.05, C.soil, M.Ground)
	for i = 0, 5 do
		local a = i * PI / 3 + .3
		k.ball(math.sin(a) * .38, 1.18 + .06, math.cos(a) * .38, .12, C.lgray, M.Pebble)
	end
	local trunkTop = 1.18 + (o.h or 2.6)
	k.cy("y", 0, 1.18, 0, trunkTop - 1.18, .14, C.wood, M.Wood)
	local tiers = o.tiers or 5
	local L = .55
	for t = 0, tiers - 1 do
		local yt = 1.8 + t * ((trunkTop - 2.0) / tiers)
		for j = 0, 4 do
			local a = RAD(t * 36 + j * 72)
			local dir = V(math.sin(a), 0, math.cos(a))
			-- sap
			local pr = (.09 + .4) / 2
			k.br(dir.X * pr, yt, dir.Z * pr, .04, .03, .4 - .09, ANG(0, a, 0), C.leaf3, M.Grass)
			-- yaprak
			local tilt = RAD(22 + (t % 2) * 8)
			local r0 = .42
			local cx = r0 + (L / 2) * math.cos(tilt)
			local cy = yt + (L / 2) * math.sin(tilt)
			k.br(dir.X * cx, cy, dir.Z * cx, .32, .03, L, ANG(0, a, 0) * ANG(-tilt, 0, 0), pick({ C.leaf, C.leaf2, C.leaf3 }, t + j + 1), M.Grass)
		end
	end
	-- tepe filizi
	k.cy("y", 0, trunkTop, 0, .2, .08, C.leaf2, M.Grass)
	k.ball(0, trunkTop + .28, 0, .16, C.leaf2, M.Grass)
	return k.m
end

-- ---------------------------------------------------------------------------------------- pasa kilici (sansevieria) - kare saksi
function OBJ.SnakePlant(cf, par, o)
	o = o or {}
	local k = kit("SnakePlant", cf, par)
	local pot = o.pot or C.charcoal
	k.b(-.45, .45, 0, .08, -.45, .45, pot, M.Concrete)
	k.b(-.45, .45, .08, 1.2, -.45, -.4, pot, M.Concrete)
	k.b(-.45, .45, .08, 1.2, .4, .45, pot, M.Concrete)
	k.b(-.45, -.4, .08, 1.2, -.4, .4, pot, M.Concrete)
	k.b(.4, .45, .08, 1.2, -.4, .4, pot, M.Concrete)
	k.b(-.4, .4, .08, 1.12, -.4, .4, C.soil, M.Ground)
	local rnd = lcg(o.seed or 3)
	local spots = { { 0, 0 }, { .25, 0 }, { -.25, 0 }, { 0, .25 }, { 0, -.25 }, { .26, .26 }, { -.26, .26 }, { .26, -.26 }, { -.26, -.26 } }
	for i, s in ipairs(spots) do
		local a = math.atan2(s[1], s[2])
		local h = 1.4 + rnd() * 1.2
		local lean = (i == 1) and 0 or RAD(6 + rnd() * 4)
		local f = CF(s[1], 1.12, s[2]) * ANG(0, a, 0) * ANG(lean, 0, 0)
		B(k.m, cf * f, -.06, .06, 0, h, -.012, .012, (i % 3 == 0) and C.leaf3 or C.leaf, M.Grass)
		B(k.m, cf * f, .06, .075, .1, h - .1, -.012, .012, C.yellow, M.Grass)
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- masa sukulenti
function OBJ.Succulent(cf, par, o)
	o = o or {}
	local k = kit("Succulent", cf, par, true)
	local pot = o.pot or C.coral
	k.cy("y", 0, 0, 0, .03, .3, pot, M.Marble)
	k.cy("y", 0, .03, 0, .12, .34, pot, M.Marble)
	k.cy("y", 0, .15, 0, .03, .34, C.white, M.Marble)
	k.cy("y", 0, .18, 0, .07, .34, pot, M.Marble)
	k.cy("y", 0, .25, 0, .04, .38, C.white, M.Marble)
	k.cy("y", 0, .29, 0, .01, .3, C.soil, M.Ground)
	for i = 0, 7 do
		local a = i * PI / 4
		local tilt = RAD(25)
		local L = .14
		local r0 = .07
		local cx = r0 + L / 2 * math.cos(tilt)
		k.br(math.sin(a) * cx, .32 + L / 2 * math.sin(tilt), math.cos(a) * cx, .05, .025, L, ANG(0, a, 0) * ANG(-tilt, 0, 0), C.mint, M.Grass)
	end
	for i = 0, 5 do
		local a = i * PI / 3 + .3
		local tilt = RAD(55)
		local L = .1
		local r0 = .035
		local cx = r0 + L / 2 * math.cos(tilt)
		k.br(math.sin(a) * cx, .36 + L / 2 * math.sin(tilt), math.cos(a) * cx, .035, .02, L, ANG(0, a, 0) * ANG(-tilt, 0, 0), C.leaf2, M.Grass)
	end
	k.cy("y", 0, .3, 0, .06, .05, C.leaf2, M.Grass)
	return k.m
end

-- ---------------------------------------------------------------------------------------- resepsiyon bankosu (on yuzu -Z, ziyaretci tarafi)
function OBJ.Reception(cf, par, o)
	o = o or {}
	local k = kit("ReceptionDesk", cf, par)
	local W = 6
	k.b(-W + .15, W - .15, 0, .3, -1.45, -1.35, C.black, M.Metal)
	k.b(-W, W, .3, 3.8, -1.5, -1.35, C.charcoal, M.Metal)
	local n = 24
	for i = 0, n - 1 do
		local x = -W + .15 + i * .5
		k.b(x, x + .2, .3, 3.8, -1.6, -1.5, (i % 2 == 0) and C.oak or C.walnut, M.Wood)
	end
	k.b(-W, -W + .15, 0, 3.8, -1.35, 1.6, C.charcoal, M.Metal)
	k.b(W - .15, W, 0, 3.8, -1.35, 1.6, C.charcoal, M.Metal)
	k.b(-W + .15, W - .15, 2.85, 3, -1.35, 1.6, C.woodL, M.Wood)
	k.b(-W - .1, W + .1, 3.8, 3.95, -1.75, -1.0, C.terrazzo, M.Marble)
	k.b(-W + .1, W - .1, 3.76, 3.8, -1.72, -1.62, C.white, M.Neon)
	for _, s in ipairs({ -1, 1 }) do
		local x0, x1 = (s < 0) and -W + .15 or 4.2, (s < 0) and -4.2 or W - .15
		k.b(x0, x1, 0, 2.85, -1.35, 1.4, C.charcoal, M.Metal)
		k.b(x0 + .05, x1 - .05, .4, 2.75, 1.4, 1.45, C.oak, M.Wood)
		k.b((x0 + x1) / 2 - .3, (x0 + x1) / 2 + .3, 2.4, 2.48, 1.45, 1.52, C.brass, M.Metal)
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- kanepe
function OBJ.Sofa(cf, par, o)
	o = o or {}
	local k = kit("Sofa", cf, par)
	local fab = o.col or C.mustard
	local cush = o.cush or fab
	for _, x in ipairs({ -1, 1 }) do
		for _, z in ipairs({ -1, 1 }) do
			k.b(x * 3.1 - .1, x * 3.1 + .1, 0, .4, z * 1.2 - .1, z * 1.2 + .1, C.brass, M.Metal)
		end
	end
	k.b(-3.5, 3.5, .4, 1, -1.5, 1.5, fab, M.Fabric)
	local xs = { { -3, -1.01 }, { -.99, .99 }, { 1.01, 3 } }
	for _, x in ipairs(xs) do
		k.b(x[1], x[2], 1, 1.6, -1.45, .9, cush, M.Fabric)
		k.b(x[1], x[2], 1.6, 3, .5, .9, cush, M.Fabric)
		local cx = (x[1] + x[2]) / 2
		k.cy("z", cx - .4, 2.4, .48, .02, .1, C.dark, M.Fabric)
		k.cy("z", cx + .4, 2.4, .48, .02, .1, C.dark, M.Fabric)
	end
	k.b(-3.5, 3.5, 1, 3.2, .9, 1.5, fab, M.Fabric)
	k.b(-3.5, -3, 1, 2.3, -1.5, .9, fab, M.Fabric)
	k.b(3, 3.5, 1, 2.3, -1.5, .9, fab, M.Fabric)
	k.b(-3.5, -3, 2.3, 2.4, -1.5, .9, o.pipe or C.dark, M.Leather)
	k.b(3, 3.5, 2.3, 2.4, -1.5, .9, o.pipe or C.dark, M.Leather)
	k.b(-2.8, -2.0, 1.6, 2.5, .2, .46, o.pillow or C.teal, M.Fabric)
	k.b(2.0, 2.8, 1.6, 2.5, .2, .46, o.pillow2 or C.coral, M.Fabric)
	return k.m
end

-- ---------------------------------------------------------------------------------------- sehpa
function OBJ.CoffeeTable(cf, par, o)
	o = o or {}
	local k = kit("CoffeeTable", cf, par)
	k.b(-2, 2, 1.35, 1.5, -1.2, 1.2, C.white, M.Marble)
	k.b(-1.7, 1.7, 1.2, 1.35, -1.05, -.97, C.brass, M.Metal)
	k.b(-1.7, 1.7, 1.2, 1.35, .97, 1.05, C.brass, M.Metal)
	k.b(-1.85, -1.77, 1.2, 1.35, -.9, .9, C.brass, M.Metal)
	k.b(1.77, 1.85, 1.2, 1.35, -.9, .9, C.brass, M.Metal)
	for _, x in ipairs({ -1, 1 }) do
		for _, z in ipairs({ -1, 1 }) do
			local x0 = (x < 0) and -1.85 or 1.7
			local z0 = (z < 0) and -1.05 or .9
			k.b(x0, x0 + .15, 0, 1.2, z0, z0 + .15, C.brass, M.Metal)
		end
	end
	k.b(-1.7, 1.7, .3, .38, -.9, .9, C.walnut, M.Wood)
	-- dergi (yazisiz duz kapak)
	k.br(-.6, .395, 0, 1.0, .03, 1.3, ANG(0, RAD(8), 0), C.cobalt, M.Fabric)
	k.br(-.55, .425, .05, 1.0, .03, 1.3, ANG(0, RAD(-5), 0), C.coral, M.Fabric)
	k.br(.8, .395, -.1, .9, .03, 1.2, ANG(0, RAD(3), 0), C.mint, M.Fabric)
	-- kase + toplar
	k.cy("y", -.8, 1.5, -.3, .04, .4, C.charcoal, M.Slate)
	k.cy("y", -.8, 1.54, -.3, .1, .7, C.charcoal, M.Slate)
	k.cy("y", -.8, 1.64, -.3, .05, .8, C.charcoal, M.Slate)
	k.ball(-.95, 1.69 + .09, -.3, .18, C.mustard, M.Marble)
	k.ball(-.7, 1.69 + .09, -.2, .18, C.coral, M.Marble)
	k.ball(-.75, 1.69 + .09, -.48, .18, C.teal, M.Marble)
	-- vazo + kitaplar
	k.cy("y", .9, 1.5, .4, .05, .3, C.white, M.Marble)
	k.cy("y", .9, 1.55, .4, .45, .45, C.cobalt, M.Marble)
	k.cy("y", .9, 2.0, .4, .15, .25, C.cobalt, M.Marble)
	k.cy("y", .9, 2.15, .4, .05, .32, C.cobalt, M.Marble)
	k.b(.1, 1.3, 1.5, 1.62, -.75, -.05, C.burgundy, M.Fabric)
	k.b(.15, 1.2, 1.62, 1.72, -.7, -.12, C.cream, M.Fabric)
	return k.m
end

-- ---------------------------------------------------------------------------------------- duvar saati (rakamsiz)
function OBJ.Clock(cf, par, o)
	o = o or {}
	local k = kit("WallClock", cf, par)
	local R = o.r or .8
	local fc = o.frame or C.dark
	k.cy("z", 0, 0, -.02, .02, 2 * R + .24, fc, M.Metal)
	k.cy("z", 0, 0, -.06, .04, 2 * R, o.face or C.cream, M.Marble)
	local ri = R + .07
	local half = ri * math.tan(PI / 12) * .95
	for i = 0, 11 do
		local a = i * PI / 6
		local r = ri + .03
		k.br(math.sin(a) * r, math.cos(a) * r, -.05, half * 2, .06, .06, ANG(0, 0, -a), fc, M.Metal)
	end
	for i = 0, 11 do
		local a = i * PI / 6
		local big = (i % 3 == 0)
		local r = R - (big and .14 or .1)
		k.br(math.sin(a) * r, math.cos(a) * r, -.065, big and .05 or .03, big and .16 or .08, .01, ANG(0, 0, -a), C.black, M.Metal)
	end
	local function hand(ang, len, w, z, col)
		local a = RAD(ang)
		k.br(math.sin(a) * len / 2, math.cos(a) * len / 2, z, w, len, .01, ANG(0, 0, -a), col, M.Metal)
	end
	hand(305, R * .55, .07, -.075, C.black)
	hand(60, R * .8, .045, -.085, C.black)
	hand(160, R * .85, .015, -.095, C.red)
	k.cy("z", 0, 0, -.11, .01, .08, C.red, M.Metal)
	return k.m
end

-- ---------------------------------------------------------------------------------------- konsol / sideboard
function OBJ.Sideboard(cf, par, o)
	o = o or {}
	local k = kit("Sideboard", cf, par)
	local col = o.col or C.petrol
	for _, x in ipairs({ -2.8, 2.65 }) do
		for _, z in ipairs({ -.75, .6 }) do k.b(x, x + .15, 0, .6, z, z + .15, C.brass, M.Metal) end
	end
	k.b(-3, 3, .6, 2.9, -.9, .9, col, M.Wood)
	k.b(-3.05, 3.05, 2.9, 3, -.95, .95, o.top or C.oak, M.Wood)
	local w = (6 - .06) / 4
	for i = 0, 3 do
		local x0 = -2.98 + i * (w + .02)
		k.b(x0, x0 + w - .02, .65, 2.85, -.96, -.9, col, M.Wood)
		local hx = (i % 2 == 0) and (x0 + w - .25) or (x0 + .2)
		k.b(hx, hx + .05, 1.5, 1.55, -1.02, -.96, C.brass, M.Metal)
		k.b(hx, hx + .05, 2.05, 2.1, -1.02, -.96, C.brass, M.Metal)
		k.b(hx, hx + .05, 1.5, 2.1, -1.08, -1.02, C.brass, M.Metal)
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- bekleme banki (3 kisilik)
function OBJ.Bench(cf, par, o)
	o = o or {}
	local k = kit("Bench", cf, par)
	local col = o.col or C.coral
	k.b(-3.5, 3.5, 1.0, 1.2, -.1, .1, C.anthracite, M.Metal)
	for _, x in ipairs({ -2.8, 2.8 }) do
		k.b(x - .1, x + .1, .1, 1.0, -.1, .1, C.anthracite, M.Metal)
		k.b(x - .15, x + .15, 0, .1, -1, 1, C.anthracite, M.Metal)
	end
	for _, cx in ipairs({ -2.3, 0, 2.3 }) do
		k.b(cx - .1, cx + .1, 1.2, 1.5, -.1, .1, C.anthracite, M.Metal)
		k.b(cx - 1.05, cx + 1.05, 1.5, 1.6, -.9, .9, C.alu, M.Metal)
		k.b(cx - 1, cx + 1, 1.6, 1.75, -.85, .75, col, M.Leather)
		k.b(cx - .1, cx + .1, 1.6, 2.2, .85, .95, C.alu, M.Metal)
		k.b(cx - 1, cx + 1, 2.2, 3.4, .85, .95, C.alu, M.Metal)
		k.b(cx - .95, cx + .95, 2.3, 3.3, .75, .85, col, M.Leather)
	end
	for _, x in ipairs({ -1.15, 1.15 }) do
		k.b(x - .05, x + .05, 1.2, 2.3, -.1, .1, C.anthracite, M.Metal)
		k.b(x - .1, x + .1, 2.3, 2.4, -.7, .3, C.anthracite, M.Metal)
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- portmanto (kiyafet askisi) + palto
function OBJ.CoatRack(cf, par, o)
	o = o or {}
	local k = kit("CoatRack", cf, par)
	local col = o.col or C.woodD
	k.cy("y", 0, 0, 0, .3, .4, col, M.Wood)
	for i = 0, 3 do
		local a = PI / 4 + i * PI / 2
		local r = (.22 + 1.12) / 2
		k.br(math.sin(a) * r, .09, math.cos(a) * r, .1, .1, 1.12 - .22, ANG(0, a, 0), col, M.Wood)
		k.cy("y", math.sin(a) * 1.05, 0, math.cos(a) * 1.05, .04, .16, C.black, M.Rubber)
	end
	k.cy("y", 0, .3, 0, 5.9, .18, col, M.Wood)
	k.ball(0, 6.35, 0, .3, col, M.Wood)
	local hooks = {}
	for i = 0, 5 do
		local a = i * PI / 3 + ((i % 2 == 1) and 0 or 0)
		local y = (i % 2 == 0) and 5.6 or 4.9
		table.insert(hooks, { a, y })
		local r = (.1 + .45) / 2
		k.br(math.sin(a) * r, y, math.cos(a) * r, .05, .07, .35, ANG(0, a, 0), C.brass, M.Metal)
		k.br(math.sin(a) * .475, y + .1, math.cos(a) * .475, .05, .27, .05, ANG(0, a, 0), C.brass, M.Metal)
		k.ball(math.sin(a) * .475, y + .265, math.cos(a) * .475, .06, C.brass, M.Metal)
	end
	-- palto (bir kancaya asili)
	local a = hooks[1][1]
	local f = CF(0, 0, 0) * ANG(0, a, 0)
	local m = k.m
	local yt = hooks[1][2] - .035
	local cc = o.coat or C.rust
	B(m, cf * f, -.35, .35, yt - .2, yt, .45, .65, cc, M.Fabric)
	B(m, cf * f, -.8, .8, yt - 2.9, yt - .2, .5, .82, cc, M.Fabric)
	B(m, cf * f, -.95, -.8, yt - 2.2, yt - .25, .52, .8, cc, M.Fabric)
	B(m, cf * f, .8, .95, yt - 2.2, yt - .25, .52, .8, cc, M.Fabric)
	B(m, cf * f, -.05, .05, yt - 2.9, yt - 1.55, .82, .84, C.dark, M.Fabric)
	B(m, cf * f, -.05, .05, yt - 1.4, yt - .3, .82, .84, C.dark, M.Fabric)
	for i = 0, 3 do
		B(m, cf * f, .1, .18, yt - .8 - i * .5, yt - .72 - i * .5, .82, .85, C.dark, M.Wood)
	end
	B(m, cf * f, -.65, -.25, yt - 2.0, yt - 1.9, .82, .86, cc, M.Fabric)
	B(m, cf * f, .25, .65, yt - 2.0, yt - 1.9, .82, .86, cc, M.Fabric)
	B(m, cf * f, -.8, .8, yt - 1.55, yt - 1.4, .82, .85, C.dark, M.Leather)
	return k.m
end

-- ---------------------------------------------------------------------------------------- mantar pano (duvara)
function OBJ.CorkBoard(cf, par, o)
	o = o or {}
	local k = kit("CorkBoard", cf, par)
	local W, H = o.w or 2, o.h or 1.4
	k.b(-W, W, H - .15, H, -.12, 0, C.woodL, M.Wood)
	k.b(-W, W, -H, -H + .15, -.12, 0, C.woodL, M.Wood)
	k.b(-W, -W + .15, -H + .15, H - .15, -.12, 0, C.woodL, M.Wood)
	k.b(W - .15, W, -H + .15, H - .15, -.12, 0, C.woodL, M.Wood)
	k.b(-W + .15, W - .15, -H + .15, H - .15, -.08, 0, C.cork, M.Wood)
	local notes = { { -1.6, .3, .7, .9, C.paper }, { -.7, .5, .6, .6, C.yellow }, { .1, .1, .8, 1.0, C.paper },
		{ 1.1, .45, .6, .6, C.pink }, { -1.5, -1.0, .8, .6, C.mint }, { -.5, -1.05, .9, .7, C.paper }, { 1.0, -.9, .7, .8, C.salmon },
		{ .55, -.6, .3, .3, C.cyan } }
	for i, n in ipairs(notes) do
		k.b(n[1], n[1] + n[3], n[2], n[2] + n[4], -.09, -.08, n[5], M.Fabric)
		k.cy("z", n[1] + n[3] / 2, n[2] + n[4] - .1, -.11, .02, .07, pick({ C.red, C.blue, C.green, C.yellow }, i), M.Metal)
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- cerceveli soyut tablo (duvara)
local ART = {
	{ bg = C.cream, a = C.terracotta, b = C.petrol, c = C.mustard },
	{ bg = C.charcoal, a = C.coral, b = C.mint, c = C.gold },
	{ bg = C.salmon, a = C.indigo, b = C.cream, c = C.bottle },
	{ bg = C.mint, a = C.plum, b = C.orange, c = C.cobalt },
}
function OBJ.Art(cf, par, o)
	o = o or {}
	local k = kit("FramedArt", cf, par)
	local W, H = o.w or 1.6, o.h or 2.1
	local p = ART[o.palette or 1]
	local fc = o.frame or C.black
	k.b(-W, W, H - .15, H, -.15, 0, fc, M.Wood)
	k.b(-W, W, -H, -H + .15, -.15, 0, fc, M.Wood)
	k.b(-W, -W + .15, -H + .15, H - .15, -.15, 0, fc, M.Wood)
	k.b(W - .15, W, -H + .15, H - .15, -.15, 0, fc, M.Wood)
	k.b(-W + .15, W - .15, -H + .15, H - .15, -.06, 0, p.bg, M.Fabric)
	local z0, z1 = -.07, -.06
	local w, h = W - .15, H - .15
	k.cy("z", -w * .25, h * .35, z0, .01, w * .9, p.a, M.Fabric)
	k.b(w * .3, w * .85, -h * .1, h * .7, z0, z1, p.b, M.Fabric)
	k.b(-w * .85, w * .2, -h * .55, -h * .35, z0, z1, p.c, M.Fabric)
	for i = 0, 3 do
		local x = -w * .8 + i * w * .22
		k.b(x, x + w * .1, -h * .9, -h * .62, z0, z1, (i % 2 == 0) and p.a or p.b, M.Fabric)
	end
	for i = 0, 2 do
		k.cy("z", w * .45 + i * w * .15, -h * .55, z0, .01, w * .1, p.c, M.Fabric)
	end
	k.b(w * .35, w * .8, h * .76, h * .82, z0, z1, p.c, M.Fabric)
	k.b(w * .35, w * .55, -h * .32, -h * .2, z0, z1, p.a, M.Fabric)
	k.cy("z", -w * .25, h * .35, -.08, .01, w * .3, p.c, M.Fabric)
	k.b(-w * .9, -w * .6, h * .78, h * .9, z0, z1, p.b, M.Fabric)
	k.b(-w * .9, -w * .6, -h * .25, -h * .15, z0, z1, p.b, M.Fabric)
	return k.m
end


-- ---------------------------------------------------------------------------------------- klozet (duvar z = 0, -Z'ye bakar)
function OBJ.Toilet(cf, par, o)
	o = o or {}
	local k = kit("Toilet", cf, par)
	local ce = C.white
	k.b(-.55, .55, 0, .1, -1.8, -.4, ce, M.Marble)
	k.b(-.45, .45, .1, .9, -1.7, -.5, ce, M.Marble)
	k.b(-.7, .7, .9, 1.2, -2.2, -.35, ce, M.Marble)
	k.b(-.75, .75, 1.2, 1.45, -2.3, -.35, ce, M.Marble)
	k.b(-.75, .75, 1.45, 1.55, -2.3, -.35, ce, M.Marble)
	k.b(-.45, .45, 1.55, 1.56, -1.95, -.75, rgb(150, 190, 200), M.Marble)
	local sc = o.seat or C.white
	k.b(-.75, .75, 1.55, 1.65, -2.3, -1.95, sc, M.Marble)
	k.b(-.75, .75, 1.55, 1.65, -.75, -.45, sc, M.Marble)
	k.b(-.75, -.45, 1.55, 1.65, -1.95, -.75, sc, M.Marble)
	k.b(.45, .75, 1.55, 1.65, -1.95, -.75, sc, M.Marble)
	k.cy("x", -.6, 1.6, -.4, .2, .08, C.chrome, M.Metal)
	k.cy("x", .4, 1.6, -.4, .2, .08, C.chrome, M.Metal)
	k.b(-.5, .5, .9, 1.55, -.35, -.25, ce, M.Marble)
	k.b(-.72, .72, 1.6, 3.2, -.33, -.25, sc, M.Marble)
	k.b(-.8, .8, 1.55, 3.4, -.25, 0, ce, M.Marble)
	k.b(-.85, .85, 3.4, 3.5, -.3, 0, ce, M.Marble)
	k.cy("y", 0, 3.5, -.15, .03, .25, C.chrome, M.Metal)
	k.cy("y", 0, 3.53, -.15, .02, .1, C.lgray, M.Metal)
	k.b(.55, .7, .9, 1.1, -.3, -.15, C.chrome, M.Metal)
	k.cy("z", .62, 1.0, -.15, .15, .08, C.chrome, M.Metal)
	k.cy("y", .62, 1.1, -.22, .45, .06, C.chrome, M.Metal)
	k.b(.7, .85, .97, 1.03, -.25, -.2, C.chrome, M.Metal)
	return k.m
end

-- ---------------------------------------------------------------------------------------- pisuar + bolme (duvar z = 0)
function OBJ.Urinal(cf, par, o)
	o = o or {}
	local k = kit("Urinal", cf, par)
	local ce = C.white
	k.b(-.75, .75, 2.0, 2.2, -1.3, 0, ce, M.Marble)
	k.b(-.7, .7, 2.2, 4.2, -1.0, 0, ce, M.Marble)
	k.b(-.7, .7, 4.2, 4.4, -.8, 0, ce, M.Marble)
	k.b(-.5, .5, 2.3, 3.8, -1.02, -1.0, C.offwhite, M.Marble)
	k.cy("y", 0, 2.2, -1.15, .02, .2, C.chrome, M.Metal)
	k.cy("y", 0, 4.4, -.3, .4, .1, C.chrome, M.Metal)
	k.cy("y", 0, 4.8, -.3, .08, .14, C.chrome, M.Metal)
	k.cy("y", 0, 4.88, -.3, .32, .1, C.chrome, M.Metal)
	k.b(-.15, .15, 5.2, 5.5, -.45, -.15, C.chrome, M.Metal)
	k.cy("z", 0, 5.35, -.15, .15, .1, C.chrome, M.Metal)
	k.b(.15, .35, 5.3, 5.36, -.42, -.36, C.chrome, M.Metal)
	k.b(-.05, .05, 5.38, 5.44, -.46, -.45, C.red, M.Neon)
	k.b(-.13, -.07, 5.25, 5.31, -.46, -.45, C.black, M.Metal)
	k.cy("x", .7, 3.9, -.5, .03, .1, C.chrome, M.Metal)
	k.cy("x", -.73, 3.9, -.5, .03, .1, C.chrome, M.Metal)
	if o.divider ~= false then
		k.b(1.0, 1.08, 1.8, 5.4, -2.0, -.05, o.col or C.cobalt, M.Metal)
		for _, y in ipairs({ 2.5, 4.4 }) do
			k.b(.92, 1.0, y, y + .4, -.15, 0, C.chrome, M.Metal)
			k.b(1.08, 1.16, y, y + .4, -.15, 0, C.chrome, M.Metal)
		end
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- lavabo tezgahi + ayna (duvar z = 0)
function OBJ.Vanity(cf, par, o)
	o = o or {}
	local k = kit("Vanity", cf, par)
	local W = o.w or 3
	local n = o.n or 2
	k.b(-W, W, 2.9, 3.1, -2, 0, o.top or C.charcoal, M.Granite)
	k.b(-W, W, 3.1, 3.6, -.1, 0, o.top or C.charcoal, M.Granite)
	k.b(-W, W, 2.5, 2.9, -2, -1.9, o.top or C.charcoal, M.Granite)
	for _, x in ipairs({ -W + .5, 0, W - .5 }) do
		k.b(x - .05, x + .05, 1.8, 2.9, -.15, 0, C.chrome, M.Metal)
		k.b(x - .05, x + .05, 2.75, 2.9, -1.8, -.15, C.chrome, M.Metal)
	end
	for i = 1, n do
		local x = -W + (2 * W) * (i - .5) / n
		k.cy("y", x, 3.1, -1.1, .05, .7, C.white, M.Marble)
		k.cy("y", x, 3.15, -1.1, .25, 1.1, C.white, M.Marble)
		k.cy("y", x, 3.4, -1.1, .1, 1.2, C.white, M.Marble)
		k.cy("y", x, 3.5, -1.1, .01, 1.0, rgb(170, 200, 210), M.Marble)
		k.cy("y", x, 3.1, -.35, .08, .25, C.chrome, M.Metal)
		k.cy("y", x, 3.18, -.35, .82, .12, C.chrome, M.Metal)
		k.b(x - .05, x + .05, 3.9, 4.0, -.75, -.41, C.chrome, M.Metal)
		k.b(x - .05, x + .05, 3.75, 3.9, -.75, -.65, C.chrome, M.Metal)
		k.b(x - .03, x + .03, 4.0, 4.05, -.4, -.15, C.chrome, M.Metal)
		k.cy("y", x, 3.7, -.7, .05, .08, C.dark, M.Metal)
	end
	-- sabunluk (aralarda)
	for i = 1, n + 1 do
		local x = -W + (2 * W) * (i - 1) / n
		x = math.clamp(x, -W + .3, W - .3)
		k.cy("y", x, 3.1, -.45, .4, .25, o.soap or C.coral, M.Marble)
		k.cy("y", x, 3.5, -.45, .05, .1, C.chrome, M.Metal)
		k.cy("y", x, 3.55, -.45, .07, .12, C.chrome, M.Metal)
		k.b(x - .02, x + .02, 3.58, 3.61, -.62, -.51, C.chrome, M.Metal)
	end
	-- ayna (kirilmaz)
	local mr = k.b(-W + .2, W - .2, 4.4, 7.4, -.08, 0, rgb(200, 214, 220), M.Glass, { ref = .45, tr = .05, name = "Mirror" })
	mr:SetAttribute("Unbreakable", true)
	k.b(-W + .05, W - .05, 7.4, 7.55, -.12, 0, C.chrome, M.Metal)
	k.b(-W + .05, W - .05, 4.25, 4.4, -.12, 0, C.chrome, M.Metal)
	k.b(-W + .05, -W + .2, 4.4, 7.4, -.12, 0, C.chrome, M.Metal)
	k.b(W - .2, W - .05, 4.4, 7.4, -.12, 0, C.chrome, M.Metal)
	return k.m
end

-- ---------------------------------------------------------------------------------------- el kurutma makinesi (duvar z = 0; cf govde ortasi)
function OBJ.HandDryer(cf, par, o)
	o = o or {}
	local k = kit("HandDryer", cf, par)
	k.b(-.55, .55, -.65, .65, -.03, 0, C.dark, M.Metal)
	k.b(-.5, .5, -.6, .6, -.6, -.03, C.white, M.Metal)
	k.b(-.48, .48, -.55, .55, -.63, -.6, C.chrome, M.Metal)
	for i = 0, 5 do
		local y = .1 + i * .07
		k.b(-.35, .35, y, y + .04, -.66, -.63, C.dark, M.Metal)
	end
	k.cy("y", 0, -.72, -.35, .12, .25, C.chrome, M.Metal)
	k.cy("y", 0, -.76, -.35, .04, .18, C.dark, M.Metal)
	k.b(-.04, .04, -.4, -.36, -.64, -.63, C.cyan, M.Neon)
	for _, s in ipairs({ -1, 1 }) do
		for i = 0, 3 do
			local y = -.3 + i * .15
			local x0 = (s < 0) and -.53 or .5
			k.b(x0, x0 + .03, y, y + .08, -.5, -.15, C.dark, M.Metal)
		end
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- kagit havlu dispenseri (duvar z = 0)
function OBJ.TowelDispenser(cf, par, o)
	o = o or {}
	local k = kit("TowelDispenser", cf, par)
	k.b(-.65, .65, -.85, .85, -.03, 0, C.dark, M.Metal)
	k.b(-.6, .6, -.8, .8, -.5, -.03, C.white, M.Metal)
	k.b(-.4, .4, -.2, .4, -.52, -.5, C.dark, M.Metal, { tr = .3 })
	for i = 0, 5 do
		local x = -.3 + i * .1
		k.b(x, x + .09, -.95, -.8, -.35, -.2, C.paper, M.Fabric)
	end
	k.cy("z", 0, .6, -.53, .03, .12, C.chrome, M.Metal)
	k.b(-.62, -.6, -.8, .8, -.45, -.08, C.lgray, M.Metal)
	k.b(.6, .62, -.8, .8, -.45, -.08, C.lgray, M.Metal)
	k.b(-.45, .45, -.83, -.8, -.5, -.36, C.lgray, M.Metal)
	for i = 0, 2 do k.b(.45, .55, -.1 + i * .12, -.04 + i * .12, -.51, -.5, (i == 0) and C.green or C.lgray, M.Metal) end
	k.b(-.55, .55, .8, .83, -.45, -.1, C.lgray, M.Metal)
	for _, x in ipairs({ -.5, 0, .5 }) do k.cy("z", x, .7, -.52, .02, .05, C.chrome, M.Metal) end
	return k.m
end

-- ---------------------------------------------------------------------------------------- elektrik supurgesi (yerde, hortumlu)
function OBJ.Vacuum(cf, par, o)
	o = o or {}
	local k = kit("Vacuum", cf, par)
	local col = o.col or C.red
	k.b(-.5, .5, .15, .75, -.7, .6, col, M.Metal)
	k.b(-.45, .45, .75, .85, -.6, .5, C.dark, M.Metal)
	k.b(-.3, -.22, .85, 1.15, -.05, .05, C.dark, M.Metal)
	k.b(.22, .3, .85, 1.15, -.05, .05, C.dark, M.Metal)
	k.b(-.3, .3, 1.15, 1.22, -.08, .08, C.dark, M.Metal)
	for _, s in ipairs({ -1, 1 }) do
		k.cy("x", (s < 0) and -.62 or .5, .3, .3, .12, .6, C.black, M.Rubber)
		k.cy("x", (s < 0) and -.65 or .62, .3, .3, .03, .3, C.lgray, M.Metal)
	end
	k.ball(0, .075, -.5, .15, C.dark, M.Rubber)
	k.b(-.45, .45, .15, .35, -.75, -.7, C.dark, M.Rubber)
	k.cy("z", 0, .55, -.85, .15, .3, C.dark, M.Metal)
	k.b(.25, .4, .85, .87, -.4, -.25, C.yellow, M.Metal)
	-- hortum
	local hc, hc2 = C.anthracite, C.dark
	k.cy("z", 0, .55, -1.3, .45, .2, hc, M.Rubber)
	k.ball(0, .55, -1.4, .2, hc2, M.Rubber)
	k.cy("y", 0, .215, -1.4, .235, .2, hc, M.Rubber)
	k.ball(0, .115, -1.4, .2, hc2, M.Rubber)
	k.cy("x", .1, .115, -1.4, .7, .2, hc, M.Rubber)
	k.cy("x", .8, .115, -1.4, .1, .22, hc2, M.Rubber)
	k.cy("x", .9, .115, -1.4, .7, .2, hc, M.Rubber)
	k.ball(1.7, .115, -1.4, .2, hc2, M.Rubber)
	k.cy("z", 1.7, .115, -2.6, 1.1, .2, hc, M.Rubber)
	k.cy("z", 1.7, .115, -2.75, .15, .22, C.dark, M.Metal)
	-- boru + yer basligi
	k.cy("z", 1.7, .1, -4.4, 1.65, .14, C.chrome, M.Metal)
	k.b(1.1, 2.3, 0, .15, -4.9, -4.4, C.dark, M.Metal)
	k.b(1.15, 2.25, 0, .05, -4.95, -4.9, C.black, M.Fabric)
	k.cy("x", 1.05, .05, -4.5, .05, .1, C.black, M.Rubber)
	k.cy("x", 2.3, .05, -4.5, .05, .1, C.black, M.Rubber)
	-- kablo
	k.b(-.04, .04, .2, .3, .6, .9, C.black, M.Rubber)
	k.b(-.04, .04, 0, .3, .9, .98, C.black, M.Rubber)
	return k.m
end

-- ---------------------------------------------------------------------------------------- paspas (duvara yaslanmis; duvar +Z tarafinda)
function OBJ.Mop(cf, par, o)
	o = o or {}
	local k = kit("Mop", cf, par)
	for i = 0, 15 do
		local a = i * PI / 8
		local r = (.15 + .6) / 2
		k.br(math.sin(a) * r, .02, math.cos(a) * r, .05, .04, .45, ANG(0, a, 0), (i % 2 == 0) and C.offwhite or C.cream, M.Fabric)
	end
	k.cy("y", 0, .04, 0, .12, .32, C.blue, M.Metal)
	k.cy("y", 0, .16, 0, .14, .14, C.blue, M.Metal)
	local f = CF(0, .32, 0) * ANG(RAD(8), 0, 0)
	CY(k.m, cf * f, "y", 0, 0, 0, 4.2, .06, C.alu, M.Metal)
	CY(k.m, cf * f, "y", 0, 4.2, 0, .8, .08, o.col or C.blue, M.Rubber)
	CY(k.m, cf * f, "y", 0, 5.0, 0, .05, .05, C.dark, M.Metal)
	B(k.m, cf * f, -.02, .02, 5.05, 5.2, -.06, .06, C.dark, M.Rubber)
	return k.m
end

-- ---------------------------------------------------------------------------------------- tekerlekli paspas kovasi (sikma aparatli)
function OBJ.MopBucket(cf, par, o)
	o = o or {}
	local k = kit("MopBucket", cf, par)
	local col = o.col or C.yellow
	k.b(-.9, .9, .25, .35, -.7, .7, C.dark, M.Metal)
	for _, x in ipairs({ -.8, .7 }) do
		for _, z in ipairs({ -.55, .55 }) do k.cy("x", x, .125, z, .1, .25, C.black, M.Rubber) end
	end
	k.b(-.85, .85, .35, .9, -.65, .65, col, M.Metal)
	k.b(-.9, .9, .9, 1.0, -.7, -.65, col, M.Metal)
	k.b(-.9, .9, .9, 1.0, .65, .7, col, M.Metal)
	k.b(-.9, -.85, .9, 1.0, -.65, .65, col, M.Metal)
	k.b(.85, .9, .9, 1.0, -.65, .65, col, M.Metal)
	k.b(-.85, .85, .9, .92, -.65, .65, rgb(110, 140, 150), M.Glass, { tr = .2, ref = .1 })
	k.b(-.5, .5, 1.0, 1.6, .1, .65, C.lgray, M.Metal)
	k.b(-.85, -.5, .92, 1.1, .3, .45, C.lgray, M.Metal)
	k.b(.5, .85, .92, 1.1, .3, .45, C.lgray, M.Metal)
	k.cy("x", -.15, 1.65, .55, .3, .1, C.dark, M.Metal)
	local lf = CF(0, 1.72, .55) * ANG(RAD(20), 0, 0)
	B(k.m, cf * lf, -.04, .04, 0, 1.6, -.04, .04, C.dark, M.Metal)
	B(k.m, cf * lf, -.3, .3, 1.6, 1.7, -.05, .05, C.black, M.Rubber)
	for _, s in ipairs({ -1, 1 }) do
		k.cy("x", (s < 0) and -.95 or .9, .85, 0, .05, .1, C.dark, M.Metal)
		k.b((s < 0) and -.98 or .95, (s < 0) and -.95 or .98, .9, 1.8, -.03, .03, C.chrome, M.Metal)
	end
	k.b(-.98, .98, 1.8, 1.85, -.03, .03, C.chrome, M.Metal)
	k.b(-.6, .6, .5, .7, -.66, -.65, C.black, M.Metal)
	return k.m
end

-- ---------------------------------------------------------------------------------------- temizlik arabasi
function OBJ.CleaningCart(cf, par, o)
	o = o or {}
	local k = kit("CleaningCart", cf, par)
	local col = o.col or C.cobalt
	for _, x in ipairs({ -1.4, 1.3 }) do
		for _, z in ipairs({ -.6, .5 }) do
			k.b(x, x + .1, .3, 3.2, z, z + .1, C.alu, M.Metal)
			k.cy("x", x, .15, z + .05, .1, .3, C.black, M.Rubber)
		end
	end
	for _, y in ipairs({ .3, 1.5, 3.0 }) do k.b(-1.3, 1.3, y, y + .1, -.6, .6, col, M.Metal) end
	k.b(-1.4, 1.4, 3.2, 3.3, -.6, .6, col, M.Metal)
	k.b(-1.05, -.95, 3.3, 3.8, .45, .55, C.alu, M.Metal)
	k.b(.95, 1.05, 3.3, 3.8, .45, .55, C.alu, M.Metal)
	k.b(-1.05, 1.05, 3.8, 3.9, .42, .58, C.black, M.Rubber)
	-- cop torbasi askisi
	k.b(1.4, 2.5, 2.9, 3.0, -.6, -.5, C.alu, M.Metal)
	k.b(1.4, 2.5, 2.9, 3.0, .5, .6, C.alu, M.Metal)
	k.b(2.4, 2.5, 2.9, 3.0, -.5, .5, C.alu, M.Metal)
	k.b(1.45, 2.4, .4, 2.9, -.5, .5, C.yellow, M.Rubber)
	-- sprey siseler (ust raf)
	for i, x in ipairs({ -.9, -.4, .1 }) do
		local c = pick({ C.mint, C.pink, C.cyan }, i)
		k.cy("y", x, 3.3, 0, .55, .3, c, M.Marble)
		k.cy("y", x, 3.85, 0, .1, .12, C.white, M.Marble)
		k.b(x - .06, x + .06, 3.95, 4.15, -.12, .08, C.white, M.Marble)
		k.b(x - .03, x + .03, 3.95, 4.08, .08, .15, C.white, M.Marble)
	end
	-- kova (alt raf) + bezler (orta raf)
	k.cy("y", -.6, .4, 0, .05, .6, C.red, M.Metal)
	k.cy("y", -.6, .45, 0, .6, .7, C.red, M.Metal)
	k.cy("y", -.6, 1.05, 0, .05, .76, C.red, M.Metal)
	for i, c in ipairs({ C.yellow, C.blue, C.pink }) do
		k.b(-.2 + (i - 1) * .45, .2 + (i - 1) * .45, 1.6, 1.75, -.35, .35, c, M.Fabric)
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- yangin tupu (duvar z = 0, cf zeminde)
function OBJ.Extinguisher(cf, par, o)
	o = o or {}
	local k = kit("Extinguisher", cf, par)
	local zc = -.35
	k.b(-.25, .25, 2.0, 3.6, -.05, 0, C.dark, M.Metal)
	k.b(-.2, .2, 2.0, 2.1, -.62, -.05, C.dark, M.Metal)
	k.cy("y", 0, 2.1, zc, .1, .56, C.red, M.Metal)
	k.cy("y", 0, 2.2, zc, .7, .6, C.red, M.Metal)
	k.cy("y", 0, 2.9, zc, .3, .6, C.white, M.Metal)
	k.cy("y", 0, 3.2, zc, .3, .6, C.red, M.Metal)
	k.cy("y", 0, 3.5, zc, .1, .5, C.red, M.Metal)
	k.cy("y", 0, 3.6, zc, .08, .36, C.red, M.Metal)
	k.cy("y", 0, 3.68, zc, .12, .2, C.chrome, M.Metal)
	k.b(-.1, .1, 3.8, 4.0, -.45, -.25, C.chrome, M.Metal)
	k.b(-.06, .06, 4.0, 4.04, -.7, -.25, C.black, M.Metal)
	k.b(-.05, .05, 3.86, 3.9, -.7, -.45, C.black, M.Metal)
	k.cy("z", 0, 3.95, -.5, .05, .1, C.chrome, M.Metal)
	k.cy("z", 0, 3.95, -.51, .01, .07, C.white, M.Metal)
	k.cy("x", .1, 3.95, -.35, .03, .06, C.yellow, M.Metal)
	k.b(.1, .47, 3.82, 3.88, -.38, -.32, C.black, M.Rubber)
	k.b(.42, .47, 2.5, 3.82, -.38, -.32, C.black, M.Rubber)
	k.cy("y", .445, 2.3, -.35, .2, .1, C.black, M.Rubber)
	k.cy("y", .445, 2.1, -.35, .2, .14, C.black, M.Rubber)
	k.b(.43, .46, 2.5, 2.56, -.39, -.38, C.yellow, M.Metal)
	return k.m
end

-- ---------------------------------------------------------------------------------------- split klima ic unitesi (duvar z = 0, cf govde ortasi)
function OBJ.ACUnit(cf, par, o)
	o = o or {}
	local k = kit("ACUnit", cf, par)
	k.b(-1.75, 1.75, -.45, .45, -.05, 0, C.lgray, M.Metal)
	k.b(-1.8, 1.8, -.5, .5, -.8, -.05, C.white, M.Metal)
	k.b(-1.8, 1.8, -.2, .5, -.85, -.8, C.offwhite, M.Metal)
	for i = 0, 9 do
		local z = -.78 + i * .07
		k.b(-1.7, 1.7, .5, .53, z, z + .04, C.lgray, M.Metal)
	end
	k.br(0, -.6, -.62, 3.2, .04, .35, ANG(RAD(25), 0, 0), C.offwhite, M.Metal)
	for i = 0, 2 do k.b(1.2 + i * .12, 1.26 + i * .12, -.1, -.06, -.86, -.85, (i == 0) and C.cyan or C.green, M.Neon) end
	k.b(-1.85, -1.8, -.45, .45, -.75, -.1, C.lgray, M.Metal)
	k.b(1.8, 1.85, -.45, .45, -.75, -.1, C.lgray, M.Metal)
	k.cy("y", 1.5, -(o.drop or 3), -.15, (o.drop or 3) - .5, .1, C.white, M.Metal)
	k.cy("x", 1.85, -.3, -.15, 1.0, .18, C.white, M.Rubber)
	return k.m
end

-- ---------------------------------------------------------------------------------------- panel radyator (duvar z = 0, cf zeminde)
function OBJ.Radiator(cf, par, o)
	o = o or {}
	local k = kit("Radiator", cf, par)
	local W = o.w or 2.5
	local col = o.col or C.white
	for _, x in ipairs({ -W + .4, W - .4 }) do k.b(x - .05, x + .05, .9, 1.2, -.2, 0, C.dark, M.Metal) end
	k.b(-W, W, .6, 2.4, -.3, -.2, col, M.Metal)
	k.b(-W, W, .6, 2.4, -.45, -.35, col, M.Metal)
	local n = math.floor((2 * W - .1) / .2)
	for i = 0, n - 1 do
		local x = -W + .05 + i * .2
		k.b(x, x + .1, .7, 2.3, -.35, -.3, col, M.Metal)
	end
	k.b(-W, W, 2.4, 2.45, -.45, -.2, C.lgray, M.Metal)
	k.b(-W - .03, -W, .6, 2.4, -.45, -.2, C.lgray, M.Metal)
	k.b(W, W + .03, .6, 2.4, -.45, -.2, C.lgray, M.Metal)
	local px = -W + .25
	k.cy("y", px, 0, -.25, .3, .1, C.chrome, M.Metal)
	k.b(px - .08, px + .08, .3, .45, -.33, -.17, C.chrome, M.Metal)
	k.cy("y", px, .45, -.25, .15, .1, C.chrome, M.Metal)
	k.cy("z", px, .38, -.42, .09, .14, C.white, M.Metal)
	return k.m
end

-- ---------------------------------------------------------------------------------------- cok fonksiyonlu yazici
function OBJ.Printer(cf, par, o)
	o = o or {}
	local k = kit("Printer", cf, par)
	local col = o.col or C.offwhite
	for _, x in ipairs({ -1, .9 }) do
		for _, z in ipairs({ -.85, .75 }) do k.cy("x", x, .1, z + .05, .1, .2, C.black, M.Rubber) end
	end
	k.b(-1.2, 1.2, .2, 1.6, -1, 1, C.anthracite, M.Metal)
	k.b(-1.15, 1.15, .25, .9, -1.05, -1, col, M.Metal)
	k.b(-1.15, 1.15, .95, 1.55, -1.05, -1, col, M.Metal)
	k.b(-.4, .4, .75, .83, -1.08, -1.05, C.dark, M.Metal)
	k.b(-.4, .4, 1.4, 1.48, -1.08, -1.05, C.dark, M.Metal)
	k.b(-1.2, 1.2, 1.6, 2.9, -1, 1, col, M.Metal)
	k.b(-1.6, -1.2, 2.2, 2.25, -.7, .5, C.dark, M.Metal)
	k.b(-1.55, -1.25, 2.25, 2.27, -.6, .4, C.paper, M.Fabric)
	k.b(-1.15, 1.15, 2.9, 3.15, -.9, .95, C.anthracite, M.Metal)
	k.b(-.9, .9, 3.15, 3.5, -.5, .8, col, M.Metal)
	k.b(-.7, .7, 3.5, 3.55, -.2, .75, C.dark, M.Metal)
	k.b(-.55, .55, 3.55, 3.58, -.1, .7, C.paper, M.Fabric)
	k.b(.2, 1.15, 2.9, 3.0, -1.25, -.9, C.dark, M.Metal)
	k.b(.3, .8, 3.0, 3.01, -1.2, -.95, C.screenOn, M.Neon)
	for i = 0, 3 do
		local z = -1.2 + i * .07
		k.b(.88, 1.05, 3.0, 3.02, z, z + .05, (i == 0) and C.green or C.lgray, M.Metal)
	end
	for i = 0, 4 do
		local y = 1.8 + i * .2
		k.b(1.2, 1.22, y, y + .1, -.5, .5, C.dark, M.Metal)
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- evrak imha makinesi
function OBJ.Shredder(cf, par, o)
	o = o or {}
	local k = kit("Shredder", cf, par)
	for _, x in ipairs({ -.45, .35 }) do
		for _, z in ipairs({ -.3, .2 }) do k.cy("x", x, .06, z + .05, .1, .12, C.black, M.Rubber) end
	end
	k.b(-.55, .55, .12, 1.8, -.4, .4, C.anthracite, M.Metal)
	k.b(-.3, .3, .3, 1.4, -.42, -.4, C.dark, M.Metal, { tr = .3 })
	k.b(-.6, .6, 1.8, 2.15, -.45, .45, C.dark, M.Metal)
	k.b(-.4, .4, 2.15, 2.16, -.03, .03, C.black, M.Metal)
	for i = 0, 2 do k.b(.42 + i * 0, .52, 2.15, 2.17, -.3 + i * .1, -.24 + i * .1, (i == 0) and C.green or C.red, M.Metal) end
	for i = 0, 4 do
		local x = -.3 + i * .14
		k.b(x, x + .06, 2.16, 2.5 - (i % 2) * .1, -.01, .01, C.paper, M.Fabric)
	end
	for i = 0, 3 do k.b(.6, .62, 1.85 + i * .07, 1.89 + i * .07, -.3, .3, C.black, M.Metal) end
	k.b(-.3, .3, 1.95, 2.0, -.47, -.45, C.black, M.Metal)
	return k.m
end

-- ---------------------------------------------------------------------------------------- semsiyelik (semsiyelerle)
function OBJ.UmbrellaStand(cf, par, o)
	o = o or {}
	local k = kit("UmbrellaStand", cf, par)
	local col = o.col or C.brass
	k.cy("y", 0, 0, 0, .08, .9, C.dark, M.Metal)
	for i = 0, 11 do
		local a = i * PI / 6
		k.br(math.sin(a) * .42, .99, math.cos(a) * .42, .04, 1.82, .04, ANG(0, a, 0), col, M.Metal)
	end
	k.ring(0, 0, .4, .04, 1.9, 1.96, 12, col, M.Metal)
	local ub = { { .15, 0, C.red, 0 }, { -.1, .15, C.cobalt, 2 }, { -.08, -.15, C.bottle, 4 } }
	for _, u in ipairs(ub) do
		local x, z = u[1], u[2]
		k.cy("y", x, .08, z, .1, .04, C.chrome, M.Metal)
		k.cy("y", x, .18, z, .5, .12, u[3], M.Fabric)
		k.cy("y", x, .68, z, .62, .16, u[3], M.Fabric)
		k.cy("y", x, 1.3, z, .05, .1, C.dark, M.Metal)
		k.cy("y", x, 1.35, z, .75, .05, C.chrome, M.Metal)
		k.cy("y", x, 2.1, z, .2, .08, C.woodD, M.Wood)
		local a = u[4]
		k.br(x + math.sin(a) * .08, 2.33, z + math.cos(a) * .08, .06, .06, .16, ANG(0, a, 0), C.woodD, M.Wood)
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- sunucu kabini
function OBJ.ServerRack(cf, par, o)
	o = o or {}
	local k = kit("ServerRack", cf, par)
	for _, x in ipairs({ -1.05, 1.05 }) do
		for _, z in ipairs({ -1.1, 1.1 }) do k.cy("y", x, 0, z, .1, .12, C.black, M.Metal) end
	end
	k.b(-1.1, -1.0, .1, 6.5, -1.2, 1.2, C.black, M.Metal)
	k.b(1.0, 1.1, .1, 6.5, -1.2, 1.2, C.black, M.Metal)
	k.b(-1.0, 1.0, 6.4, 6.5, -1.2, 1.2, C.black, M.Metal)
	k.b(-1.0, 1.0, .1, .3, -1.2, 1.2, C.black, M.Metal)
	k.b(-1.0, 1.0, .3, 6.4, 1.1, 1.2, C.black, M.Metal)
	k.b(-1.0, -.88, .3, 6.4, -1.2, -1.1, C.dark, M.Metal)
	k.b(.88, 1.0, .3, 6.4, -1.2, -1.1, C.dark, M.Metal)
	for i = 0, 8 do
		local y0 = .5 + i * .6
		local h = (i == 4) and .25 or .45
		k.b(-.88, .88, y0, y0 + h, -1.15, 1.0, C.anthracite, M.Metal)
		if i == 4 then
			for j = 0, 7 do
				k.b(-.8 + j * .2, -.68 + j * .2, y0 + .05, y0 + .2, -1.2, -1.15, pick({ C.blue, C.yellow, C.red, C.green }, j + 1), M.Rubber)
			end
		else
			k.b(-.85, .85, y0 + .03, y0 + h - .03, -1.17, -1.15, C.dark, M.Metal)
			k.b(.6, .66, y0 + .2, y0 + .25, -1.18, -1.17, C.green, M.Neon)
			k.b(.7, .76, y0 + .2, y0 + .25, -1.18, -1.17, (i % 3 == 0) and C.orange or C.cyan, M.Neon)
		end
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- portatif merdiven (A tipi)
function OBJ.StepLadder(cf, par, o)
	o = o or {}
	local k = kit("StepLadder", cf, par)
	local col = o.col or C.alu
	local H = 5
	local th = math.atan(.7 / H)
	local L = math.sqrt(H * H + .49) - .14
	for _, side in ipairs({ -1, 1 }) do
		for _, fb in ipairs({ -1, 1 }) do
			local zb = fb * .8
			local rot = ANG(-fb * th, 0, 0)
			local cx = side * .61
			local mid = V(cx, .12 + (L / 2) * math.cos(th), zb - fb * (L / 2) * math.sin(th))
			k.br(mid.X, mid.Y, mid.Z, .12, L, .1, rot, col, M.Metal)
			k.b(cx - .07, cx + .07, 0, .1, zb - .07, zb + .07, C.black, M.Rubber)
		end
	end
	for i, y in ipairs({ 1.2, 2.4, 3.6 }) do
		local z = -.8 + (y - .12) * math.tan(th)
		k.b(-.55, .55, y - .06, y + .06, z - .15, z + .15, col, M.Metal)
		k.b(-.5, .5, y + .06, y + .08, z - .12, z + .12, C.black, M.Rubber)
	end
	k.b(-.75, .75, H + .05, H + .2, -.3, .3, o.cap or C.orange, M.Metal)
	for _, s in ipairs({ -1, 1 }) do
		k.b(s > 0 and .67 or -.70, s > 0 and .70 or -.67, 2.48, 2.52, -.45, .45, C.dark, M.Metal)
	end
	for _, s in ipairs({ -1, 1 }) do
		k.b(s > 0 and .67 or -.70, s > 0 and .70 or -.67, 4.6, 4.85, -.2, .2, C.dark, M.Metal)
	end
	k.b(-.55, .55, 1.0, 1.1, .62, .66, col, M.Metal)
	k.b(-.55, .55, 3.0, 3.1, .37, .41, col, M.Metal)
	return k.m
end

-- ---------------------------------------------------------------------------------------- kahve istasyonu (dolap + makine)
function OBJ.CoffeeStation(cf, par, o)
	o = o or {}
	local k = kit("CoffeeStation", cf, par)
	local col = o.col or C.plum
	k.b(-2.45, 2.45, 0, .3, -.9, 1, C.black, M.Metal)
	k.b(-2.5, 2.5, .3, 2.85, -1, 1, col, M.Wood)
	k.b(-2.55, 2.55, 2.85, 3.0, -1.1, 1.05, C.terrazzo, M.Marble)
	for _, x in ipairs({ -2.45, .02 }) do
		k.b(x, x + 2.43, .35, 2.8, -1.05, -1, col, M.Wood)
	end
	k.b(-.2, -.12, 1.8, 2.5, -1.1, -1.05, C.brass, M.Metal)
	k.b(.12, .2, 1.8, 2.5, -1.1, -1.05, C.brass, M.Metal)
	-- espresso makinesi
	local x0 = -1.8
	k.b(x0, x0 + 1.4, 3.0, 4.6, -.4, .8, C.chrome, M.Metal)
	k.b(x0 + .1, x0 + 1.3, 3.0, 3.1, -.9, -.4, C.dark, M.Metal)
	k.b(x0 + .15, x0 + 1.25, 3.1, 3.12, -.85, -.45, C.black, M.Metal)
	k.b(x0 + .1, x0 + 1.3, 3.9, 4.6, -.6, -.4, C.chrome, M.Metal)
	k.b(x0 + .55, x0 + .85, 3.75, 3.9, -.55, -.45, C.dark, M.Metal)
	k.b(x0 + .2, x0 + .4, 4.3, 4.45, -.62, -.6, C.cyan, M.Neon)
	for i = 0, 2 do k.cy("z", x0 + .7 + i * .2, 4.37, -.65, .05, .1, C.dark, M.Metal) end
	k.cy("y", x0 + .7, 4.6, .3, .5, .6, C.dark, M.Glass, { tr = .3 })
	k.cy("y", x0 + .7, 5.1, .3, .06, .64, C.black, M.Metal)
	-- bardak yigini
	for i = 0, 3 do k.cy("y", .4, 3.0 + i * .12, .2, .12, .32 - i * .005, C.white, M.Marble) end
	k.cy("y", 1.5, 3.0, .3, .5, .5, C.kraft, M.Metal)
	k.cy("y", 1.5, 3.5, .3, .06, .54, C.woodD, M.Wood)
	return k.m
end

-- ---------------------------------------------------------------------------------------- giris paspasi (gomme, aluminyum citali)
function OBJ.EntranceMat(cf, par, o)
	o = o or {}
	local k = kit("EntranceMat", cf, par)
	local W, D = o.w or 5, o.d or 2
	k.b(-W, W, 0, .02, -D, D, C.black, M.Rubber)
	k.b(-W - .1, W + .1, 0, .05, -D - .1, -D, C.alu, M.Metal)
	k.b(-W - .1, W + .1, 0, .05, D, D + .1, C.alu, M.Metal)
	k.b(-W - .1, -W, 0, .05, -D, D, C.alu, M.Metal)
	k.b(W, W + .1, 0, .05, -D, D, C.alu, M.Metal)
	local n = 20
	local step = 2 * D / n
	for i = 0, n - 1 do
		local z0 = -D + i * step
		k.b(-W, W, .02, .045, z0, z0 + step, (i % 2 == 0) and C.alu or o.col or C.rust, (i % 2 == 0) and M.Metal or M.Carpet)
	end
	return k.m
end


-- =====================================================================================================
-- DIS MEKAN OBJELERI
-- =====================================================================================================
-- yaprak dokulu agac (kureler birbirine yalnizca teget)
function OBJ.Tree(cf, par, o)
	o = o or {}
	local k = kit("Tree", cf, par)
	local s = o.s or 1
	-- agac izgarasi + toprak
	k.b(-2.2 * s, 2.2 * s, 0, .08, -2.2 * s, -1.9 * s, C.dark, M.Metal)
	k.b(-2.2 * s, 2.2 * s, 0, .08, 1.9 * s, 2.2 * s, C.dark, M.Metal)
	k.b(-2.2 * s, -1.9 * s, 0, .08, -1.9 * s, 1.9 * s, C.dark, M.Metal)
	k.b(1.9 * s, 2.2 * s, 0, .08, -1.9 * s, 1.9 * s, C.dark, M.Metal)
	k.b(-1.9 * s, 1.9 * s, 0, .05, -1.9 * s, 1.9 * s, C.soil, M.Ground)
	k.cy("y", 0, .05, 0, .5 * s, 1.3 * s, C.woodD, M.Wood)
	for i = 0, 3 do
		local a = i * PI / 2 + .4
		local r = (.66 + 1.4) / 2 * s
		k.br(math.sin(a) * r, .12, math.cos(a) * r, .22 * s, .14, (1.4 - .66) * s, ANG(0, a, 0), C.woodD, M.Wood)
	end
	k.cy("y", 0, .55 * s + .05, 0, 4 * s, .9 * s, C.woodD, M.Wood)
	k.cy("y", 0, 4.55 * s + .05, 0, 3 * s, .7 * s, C.woodD, M.Wood)
	local top = 7.55 * s + .05
	local lc = { o.leaf or C.leaf, C.leaf2, C.leaf3 }
	local R0 = 3.2 * s
	k.ball(0, top + R0 * .8, 0, R0 * 1.6, lc[1], M.LeafyGrass)
	local cy = top + R0 * .72
	local rc = R0 * .8
	local r1 = 1.45 * s
	for i = 0, 5 do
		local a = i * PI / 3 + (o.rot or 0)
		local d = R0 * .8 + r1 + .02
		k.ball(math.sin(a) * d, cy - .4 * s, math.cos(a) * d, r1 * 2, lc[1 + (i % 3)], M.LeafyGrass)
	end
	local r2 = 1.2 * s
	for i = 0, 2 do
		local a = i * 2 * PI / 3 + .5 + (o.rot or 0)
		local d = 2.2 * s
		k.ball(math.sin(a) * d, cy + R0 * .8 + r2 * .7, math.cos(a) * d, r2 * 2, lc[1 + ((i + 1) % 3)], M.LeafyGrass)
	end
	return k.m
end

-- sokak lambasi
function OBJ.LampPost(cf, par, o)
	o = o or {}
	local k = kit("LampPost", cf, par)
	local col = o.col or C.anthracite
	k.b(-.6, .6, 0, .3, -.6, .6, C.concrete, M.Concrete)
	for _, x in ipairs({ -.4, .4 }) do
		for _, z in ipairs({ -.4, .4 }) do k.cy("y", x, .3, z, .1, .12, C.chrome, M.Metal) end
	end
	k.cy("y", 0, .3, 0, 1.2, .7, col, M.Metal)
	k.cy("y", 0, 1.5, 0, .15, .55, col, M.Metal)
	k.b(-.12, .12, .7, 1.1, -.38, -.35, C.dark, M.Metal)
	k.cy("y", 0, 1.65, 0, 8.5, .32, col, M.Metal)
	k.cy("y", 0, 10.15, 0, .2, .42, col, M.Metal)
	k.cy("y", 0, 10.35, 0, 1.6, .26, col, M.Metal)
	k.b(-.12, .12, 11.6, 11.82, .13, 1.75, col, M.Metal)
	k.b(-.45, .45, 11.82, 11.95, 1.7, 3.2, col, M.Metal)
	k.b(-.5, .5, 11.4, 11.82, 1.75, 3.15, col, M.Metal)
	local lg = k.b(-.4, .4, 11.3, 11.4, 1.85, 3.05, rgb(255, 236, 200), M.Neon, { name = "Lamp" })
	if CONFIG.Lights then
		local l = Instance.new("SpotLight")
		l.Face = Enum.NormalId.Bottom; l.Range = 30; l.Angle = 100; l.Brightness = 1.4; l.Color = rgb(255, 226, 180)
		l.Parent = lg
	end
	k.b(-.2, .2, 3, 3.6, -.25, -.16, C.dark, M.Metal)
	k.b(-.18, .18, 6.0, 7.6, -.04 - .16, -.16, o.banner or C.terracotta, M.Fabric)
	k.b(-.05, .05, 7.6, 7.7, -.5, -.16, col, M.Metal)
	k.b(-.05, .05, 5.9, 6.0, -.5, -.16, col, M.Metal)
	k.b(-.18, .18, 6.0, 7.6, -.5, -.46, o.banner or C.terracotta, M.Fabric)
	return k.m
end

-- park halindeki sedan otomobil (on -Z)
function OBJ.Car(cf, par, o)
	o = o or {}
	local k = kit("Car", cf, par)
	local col = o.col or C.cobalt
	local W = 2.9
	for _, x in ipairs({ -1, 1 }) do
		for _, z in ipairs({ -2.9, 2.9 }) do
			local x0 = (x < 0) and -W - .05 or W - .75
			k.cy("x", x0, 1.15, z, .8, 2.3, C.black, M.Rubber)
			k.cy("x", (x < 0) and x0 - .05 or x0 + .8, 1.15, z, .05, 1.4, C.lgray, M.Metal)
		end
	end
	k.b(-W, W, 1.0, 2.6, -1.75, 1.75, col, M.Metal)
	k.b(-W, W, 1.0, 2.6, -5.6, -4.05, col, M.Metal)
	k.b(-W, W, 1.0, 2.6, 4.05, 5.6, col, M.Metal)
	for _, z in ipairs({ { -4.05, -1.75 }, { 1.75, 4.05 } }) do
		k.b(-W, W, 2.3, 2.6, z[1], z[2], col, M.Metal)
		k.b(-2.15, 2.15, 1.0, 2.3, z[1], z[2], C.dark, M.Metal)
	end
	k.b(-2.1, 2.1, .6, 1.0, -4.05, 4.05, C.dark, M.Metal)
	-- kabin (camlar kirilabilir; harita disi dekor)
	k.b(-W + .25, W - .25, 2.6, 4.3, -1.8, 2.6, col, M.Metal)
	k.b(-W + .3, W - .3, 2.6, 4.2, -2.9, -1.8, C.glass, M.Glass, { tr = .35, ref = .2 })
	k.b(-W + .3, W - .3, 2.6, 4.1, 2.6, 3.5, C.glass, M.Glass, { tr = .35, ref = .2 })
	k.b(-W + .2, -W + .25, 2.8, 4.1, -1.6, .3, C.glass, M.Glass, { tr = .35, ref = .2 })
	k.b(-W + .2, -W + .25, 2.8, 4.1, .5, 2.4, C.glass, M.Glass, { tr = .35, ref = .2 })
	k.b(W - .25, W - .2, 2.8, 4.1, -1.6, .3, C.glass, M.Glass, { tr = .35, ref = .2 })
	k.b(W - .25, W - .2, 2.8, 4.1, .5, 2.4, C.glass, M.Glass, { tr = .35, ref = .2 })
	-- tamponlar, farlar, stoplar, aynalar, kollar
	k.b(-W, W, .9, 1.5, -5.75, -5.6, C.dark, M.Rubber)
	k.b(-W, W, .9, 1.5, 5.6, 5.75, C.dark, M.Rubber)
	for _, s in ipairs({ -1, 1 }) do
		local x0, x1 = (s < 0) and -W + .2 or W - 1.0, (s < 0) and -W + 1.0 or W - .2
		k.b(x0, x1, 1.9, 2.3, -5.65, -5.6, C.white, M.Neon)
		k.b(x0, x1, 1.9, 2.3, 5.6, 5.65, C.red, M.Neon)
		k.b((s < 0) and -W - .35 or W, (s < 0) and -W or W + .35, 2.7, 3.0, -1.7, -1.4, col, M.Metal)
		k.b((s < 0) and -W - .03 or W, (s < 0) and -W or W + .03, 2.2, 2.3, -.5, -.1, C.chrome, M.Metal)
		k.b((s < 0) and -W - .03 or W, (s < 0) and -W or W + .03, 2.2, 2.3, 1.2, 1.6, C.chrome, M.Metal)
	end
	k.b(-.9, .9, 1.2, 1.7, -5.8, -5.75, C.white, M.Metal)
	k.b(-.9, .9, 1.2, 1.7, 5.75, 5.8, C.white, M.Metal)
	k.b(-1.2, 1.2, 1.55, 1.8, -5.64, -5.6, C.chrome, M.Metal)
	return k.m
end

-- tas saksi + cit bitkisi
function OBJ.Planter(cf, par, o)
	o = o or {}
	local k = kit("Planter", cf, par)
	local L = o.l or 5
	k.b(-L, L, 0, 1.8, -1.2, -1.0, C.concrete, M.Concrete)
	k.b(-L, L, 0, 1.8, 1.0, 1.2, C.concrete, M.Concrete)
	k.b(-L, -L + .2, 0, 1.8, -1.0, 1.0, C.concrete, M.Concrete)
	k.b(L - .2, L, 0, 1.8, -1.0, 1.0, C.concrete, M.Concrete)
	k.b(-L + .2, L - .2, 0, 1.6, -1.0, 1.0, C.soil, M.Ground)
	k.b(-L - .05, L + .05, 1.8, 1.95, -1.25, 1.25, C.lgray, M.Limestone)
	local n = math.max(9, math.floor((2 * L - .4) / 1.1))
	local w = (2 * L - .4) / n
	for i = 0, n - 1 do
		local x0 = -L + .2 + i * w
		local h = .5 + ((i * 5) % 3) * .25
		k.b(x0, x0 + w, 1.95, 2.95, -.9, .9, (i % 2 == 0) and C.leaf3 or C.leaf, M.LeafyGrass)
		k.b(x0 + .05, x0 + w - .05, 2.95, 2.95 + h, -.8, .8, (i % 2 == 0) and C.leaf2 or C.leaf3, M.LeafyGrass)
	end
	return k.m
end


-- =====================================================================================================
-- DOSEME / YERLESIM
-- yon: 0 = guneye (-Z) bakar, 180 = kuzeye, -90 = doguya (+X), 90 = batiya (-X)
-- =====================================================================================================
local function W(x, y, z, yaw) return CF(x, y, z) * ANG(0, RAD(yaw or 0), 0) end
local function R(base, x, y, z, yaw) return base * CF(x, y, z) * ANG(0, RAD(yaw or 0), 0) end
local FURN = MAP:FindFirstChild("Furniture") or Instance.new("Folder")
FURN.Name = "Furniture"
FURN.Parent = MAP
local function room(name) zone(name, FURN) end

-- ---------------------------------------------------------------------------------------- is istasyonu
local CHAIR_COLS = { C.teal, C.coral, C.mustard, C.indigo, C.bottle, C.plum, C.rust, C.petrol }
local PANEL_COLS = { C.petrol, C.burgundy, C.bottle, C.plum, C.rust, C.indigo }
local MUG_COLS = { C.mustard, C.cobalt, C.coral, C.bottle, C.white, C.plum }
local function workstation(x, z, yaw, idx, pod)
	local base = W(x, FH, z, yaw)
	OBJ.Desk(base, cur, { panel = PANEL_COLS[(pod % #PANEL_COLS) + 1], ped = (idx % 2 == 0) and C.lgray or C.sage })
	OBJ.Monitor(R(base, 0, 3, .75), cur, { theme = (idx % 4) + 1 })
	OBJ.Keyboard(R(base, 0, 3, -.6), cur, { accent = pick({ C.orange, C.cyan, C.pink, C.yellow }, idx + 1) })
	OBJ.Mouse(R(base, 1.65, 3, -.6), cur, { pad = pick({ C.indigo, C.burgundy, C.bottle, C.charcoal }, idx + 1) })
	OBJ.PC(R(base, 2.4, 0, .2), cur, { led = pick({ C.cyan, C.pink, C.green, C.orange }, idx + 1) })
	local jx = ((idx * 37) % 7 - 3) * .1
	local jy = ((idx * 53) % 41) - 20
	OBJ.Chair(R(base, jx, 0, -3.4, 180 + jy), cur, { col = pick(CHAIR_COLS, idx + pod + 1) })
	local v = idx % 6
	local mc = pick(MUG_COLS, idx + 1)
	if v == 0 then
		OBJ.Mug(R(base, -2.0, 3, -1.0, 20), cur, { col = mc })
		OBJ.PaperStack(R(base, -2.85, 3, -.35, 6), cur)
		OBJ.PenCup(R(base, -2.9, 3, 1.2, 10), cur)
		OBJ.Phone(R(base, 2.75, 3, 1.05, -8), cur)
		OBJ.Stapler(R(base, 2.75, 3, -.9, 15), cur)
	elseif v == 1 then
		OBJ.Notebook(R(base, -2.6, 3, -.55, -12), cur, { col = pick({ C.burgundy, C.bottle, C.indigo }, idx + 1) })
		OBJ.Binders(R(base, -2.55, 3, 1.1, 0), cur, { n = 6, shift = idx })
		OBJ.DeskLamp(R(base, 2.85, 3, 1.15, 0), cur, { col = pick({ C.red, C.teal, C.mustard }, idx + 1) })
		OBJ.Mug(R(base, 2.8, 3, -1.0, -30), cur, { col = mc })
	elseif v == 2 then
		OBJ.Charger(R(base, -3.35, 3, -1.35, 0), cur)
		OBJ.PaperStack(R(base, -2.65, 3, .05, -4), cur)
		OBJ.Succulent(R(base, -2.9, 3, 1.3, 0), cur, { pot = pick({ C.coral, C.cobalt, C.mustard }, idx + 1) })
		OBJ.PenCup(R(base, 2.9, 3, 1.25, -15), cur, { col = C.rust })
		OBJ.Calculator(R(base, 2.8, 3, -.7, 8), cur)
	elseif v == 3 then
		OBJ.Scissors(R(base, -2.55, 3, -1.25, 25), cur)
		OBJ.Notebook(R(base, -2.7, 3, -.1, 5), cur, { col = C.cobalt })
		OBJ.PenCup(R(base, -2.9, 3, 1.25, 0), cur, { col = C.mustard })
		OBJ.Phone(R(base, 2.75, 3, 1.05, 4), cur, { col = C.charcoal })
		OBJ.Mug(R(base, 2.8, 3, -.85, 60), cur, { col = mc, drink = C.tea })
	elseif v == 4 then
		OBJ.PaperStack(R(base, -2.7, 3, -.6, -8), cur)
		OBJ.Pen(R(base, -2.6, 3, -1.45, 10), cur, { col = C.red })
		OBJ.Binders(R(base, -2.55, 3, 1.1, 0), cur, { n = 5, shift = idx + 2 })
		OBJ.Succulent(R(base, 2.9, 3, 1.3, 0), cur, { pot = C.white })
		OBJ.Stapler(R(base, 2.7, 3, -.85, -10), cur, { col = C.cobalt })
	else
		OBJ.Mug(R(base, -2.0, 3, -1.05, 200), cur, { col = mc })
		OBJ.Calculator(R(base, -2.85, 3, -.6, -6), cur, { col = C.charcoal, accent = C.cyan })
		OBJ.DeskLamp(R(base, -2.85, 3, 1.15, 0), cur, { col = C.cobalt })
		OBJ.PenCup(R(base, 2.9, 3, 1.25, 0), cur)
		OBJ.Notebook(R(base, 2.7, 3, -.55, 8), cur, { col = C.mustard })
	end
	if idx % 3 == 0 then OBJ.TrashBin(R(base, -.85, 0, .6), cur, { s = .6 }) end
end

-- =====================================================================================================
-- CALISMA ODASI
-- =====================================================================================================
room("WorkRoom")
do
	local idx = 0
	local pod = 0
	for _, cz in ipairs({ 22, 40 }) do
		for _, cx in ipairs({ -30, 0, 30 }) do
			workstation(cx - 3.56, cz - 1.86, 0, idx, pod); idx = idx + 1
			workstation(cx + 3.56, cz - 1.86, 0, idx, pod); idx = idx + 1
			workstation(cx - 3.56, cz + 1.86, 180, idx, pod); idx = idx + 1
			workstation(cx + 3.56, cz + 1.86, 180, idx, pod); idx = idx + 1
			local dc = pick({ C.mustard, C.teal, C.coral, C.lilac, C.sage, C.salmon }, pod + 1)
			OBJ.Divider(W(cx - 3.56, FH + 3, cz), cur, { w = 3.4, col = dc })
			OBJ.Divider(W(cx + 3.56, FH + 3, cz, 180), cur, { w = 3.4, col = dc })
			pod = pod + 1
		end
	end
	-- kuzey duvari: radyatorler (pencere altlari), dosya dolaplari (ara ayaklarda)
	for _, x in ipairs({ -42, -30, -18, -6, 6, 18, 30, 42 }) do
		OBJ.Radiator(W(x, FH, 55, 0), cur, { w = 2.5 })
	end
	for i, x in ipairs({ -36, -24, 24, 36 }) do
		OBJ.FilingCabinet(W(x, FH, 53.6, 0), cur, { col = pick({ C.teal, C.rust, C.indigo, C.bottle }, i) })
	end
	OBJ.Printer(W(-12, FH, 53.4, 0), cur)
	OBJ.PaperBoxes(W(10.5, FH, 53.9, 0), cur)
	OBJ.Shredder(W(-14.8, FH, 54.3, 0), cur)
	-- kose bitkileri
	OBJ.Plant(W(-47, FH, 52.5), cur, { pot = C.terracotta })
	OBJ.Plant(W(47, FH, 52.5), cur, { pot = C.cobalt, band = C.white })
	OBJ.SnakePlant(W(-47.5, FH, 9.5), cur)
	OBJ.SnakePlant(W(47.5, FH, 9.5), cur, { pot = C.rust, seed = 9 })
	OBJ.CoatRack(W(-46, FH, 40), cur, { coat = C.bottle })
	OBJ.CoatRack(W(46, FH, 18), cur, { coat = C.rust })
	-- duvar ogeleri
	OBJ.Whiteboard(W(-49.5, FH + 6.5, 16, -90), cur)
	OBJ.CorkBoard(W(49.5, FH + 6.5, 44, 90), cur)
	OBJ.Art(W(49.5, FH + 7, 16, 90), cur, { palette = 2 })
	OBJ.Art(W(-49.5, FH + 7, 44, -90), cur, { palette = 3 })
	OBJ.Clock(W(0, FH + 10, 6.5, 180), cur)
	OBJ.ACUnit(W(-38, FH + 12.3, 6.5, 180), cur, { drop = 2.0 })
	OBJ.ACUnit(W(38, FH + 12.3, 6.5, 180), cur, { drop = 2.0 })
	OBJ.Extinguisher(W(-8, FH, 6.5, 180), cur)
	OBJ.TrashBin(W(-15, FH, 7.3), cur, { col = C.rust })
	OBJ.TrashBin(W(15, FH, 7.3), cur, { col = C.rust })
end

-- =====================================================================================================
-- LOBI
-- =====================================================================================================
room("Lobby")
do
	OBJ.EntranceMat(W(0, FH, -52.6), cur, { w = 5, d = 2.2 })
	local rc = W(20, FH, -44, 90)
	OBJ.Reception(rc, cur)
	OBJ.Monitor(R(rc, -2.2, 3, -.25, 180), cur, { theme = 3 })
	OBJ.Keyboard(R(rc, -2.2, 3, .55, 180), cur)
	OBJ.Mouse(R(rc, -3.85, 3, .55, 180), cur)
	OBJ.Phone(R(rc, 1.4, 3, .3, 180), cur)
	OBJ.PenCup(R(rc, 2.6, 3, -.4, 0), cur, { col = C.terracotta })
	OBJ.PaperStack(R(rc, 3.6, 3, .4, 80), cur)
	OBJ.Succulent(R(rc, -5.2, 3.95, -1.35, 0), cur, { pot = C.mustard })
	OBJ.Mug(R(rc, .3, 3, 1.0, 0), cur, { col = C.terracotta })
	OBJ.Chair(R(rc, -1, 0, 3.0, 0), cur, { col = C.terracotta })
	OBJ.PC(R(rc, -1.0, 0, -.2, 180), cur)
	OBJ.TrashBin(R(rc, 3.2, 0, 0), cur, { s = .6 })
	-- bekleme alani
	OBJ.Sofa(W(-30.5, FH, -44.5, -90), cur, { col = C.mustard, pillow = C.teal, pillow2 = C.coral })
	OBJ.Sofa(W(-17.5, FH, -44.5, 90), cur, { col = C.teal, cush = C.petrol, pillow = C.mustard, pillow2 = C.salmon })
	OBJ.CoffeeTable(W(-24, FH, -44.5, 90), cur)
	OBJ.Plant(W(-36.5, FH, -52.5), cur, { pot = C.charcoal, band = C.terracotta })
	OBJ.Plant(W(-36.5, FH, -37.2), cur, { pot = C.terracotta })
	OBJ.Plant(W(36.5, FH, -36.8), cur, { pot = C.cobalt })
	OBJ.SnakePlant(W(9.5, FH, -53.8), cur, { pot = C.terracotta })
	OBJ.UmbrellaStand(W(-8.8, FH, -53.8), cur)
	OBJ.Bench(W(29.5, FH, -35.6, 0), cur, { col = C.cobalt })
	OBJ.Plant(W(-12, FH, -36.2), cur, { pot = C.mustard, h = 2.2 })
	OBJ.Plant(W(12, FH, -36.2), cur, { pot = C.mustard, h = 2.2 })
	-- duvarlar
	OBJ.Clock(W(-24, FH + 9.5, -34.5, 0), cur, { frame = C.terracotta })
	OBJ.Art(W(22, FH + 7, -34.5, 0), cur, { w = 2.4, h = 3, palette = 1 })
	OBJ.Art(W(-39.5, FH + 7.5, -38, -90), cur, { palette = 4 })
	OBJ.Extinguisher(W(39.5, FH, -37, 90), cur)
	OBJ.ACUnit(W(-12, FH + 12.3, -34.5, 0), cur, { drop = 2.0 })
	OBJ.WallTV(W(-24, FH + 6.2, -34.5, 0), cur, { w = 2.6, h = 1.5 })
end

-- =====================================================================================================
-- KORIDORLAR (govde + kol)
-- =====================================================================================================
room("Corridors")
do
	-- govde: su sebili (damacana) + cop kutusu + bitki
	OBJ.WaterDispenser(W(-5.6, FH, -29.5, -90), cur)
	OBJ.TrashBin(W(-5.8, FH, -32.3), cur, { s = .8, col = C.cobalt })
	OBJ.Plant(W(5.2, FH, -32.5), cur, { pot = C.sage, band = C.white, h = 2.3 })
	OBJ.Art(W(-6.5, FH + 7, -12.5, -90), cur, { palette = 1, w = 1.4, h = 1.8 })
	OBJ.Art(W(6.5, FH + 7, -12.5, 90), cur, { palette = 3, w = 1.4, h = 1.8 })
	OBJ.Extinguisher(W(6.5, FH, -30.5, 90), cur)
	-- kol: kahve istasyonu, yazici, kagit kolileri, evrak imha
	local cs = W(-12, FH, 4.4, 0)
	OBJ.CoffeeStation(cs, cur)
	OBJ.Mug(R(cs, .9, 3, -.5, 30), cur, { col = C.coral })
	OBJ.Mug(R(cs, .05, 3, -.65, 20), cur, { col = C.cobalt, drink = C.tea })
	OBJ.Pitcher(R(cs, 2.05, 3, -.45, 0), cur)
	OBJ.TrashBin(W(-16.2, FH, 4.6), cur, { s = .85, col = C.plum })
	OBJ.Printer(W(12, FH, 4.4, 0), cur, { col = C.white })
	OBJ.PaperBoxes(W(15.3, FH, 4.3, 0), cur)
	OBJ.Shredder(W(8.6, FH, 4.95, 0), cur)
	OBJ.CoatRack(W(-36, FH, 3.9), cur, { coat = C.plum })
	OBJ.CorkBoard(W(-30, FH + 6, -7.5, 180), cur)
	OBJ.Clock(W(30, FH + 10, -7.5, 180), cur)
	OBJ.Plant(W(-61.3, FH, -5.8), cur, { pot = C.rust })
	OBJ.Plant(W(61.3, FH, -5.8), cur, { pot = C.rust })
	OBJ.Radiator(W(-63, FH, -1, -90), cur)
	OBJ.Radiator(W(63, FH, -1, 90), cur)
	OBJ.Extinguisher(W(-55, FH, -7.5, 180), cur)
	OBJ.Bench(W(35, FH, 4.4, 0), cur, { col = C.mustard })
	-- U kollari
	for _, s in ipairs({ -1, 1 }) do
		for i, z in ipairs({ 13.5, 24.5, 35.5, 46.5 }) do
			OBJ.Radiator(W(s * 63, FH, z, s * 90), cur, { w = 2.5 })
		end
		OBJ.Plant(W(s * 61.4, FH, 19), cur, { pot = C.terracotta, h = 2.4 })
		OBJ.Plant(W(s * 61.4, FH, 41), cur, { pot = C.cobalt, h = 2.4 })
		OBJ.SnakePlant(W(s * 61.8, FH, 53.8), cur, { seed = 5 + s })
		OBJ.Art(W(s * 50.5, FH + 7, 15, -s * 90), cur, { palette = (s < 0) and 2 or 4, w = 1.4, h = 1.8 })
		OBJ.Art(W(s * 50.5, FH + 7, 45, -s * 90), cur, { palette = (s < 0) and 1 or 3, w = 1.4, h = 1.8 })
	end
	OBJ.Vacuum(W(58, FH, 52.5, 90), cur)
end

-- =====================================================================================================
-- MUDUR ODASI
-- =====================================================================================================
room("Manager")
do
	local d = W(-54, FH, -45, 90)
	OBJ.ExecDesk(d, cur)
	OBJ.Laptop(R(d, -.6, 3.11, -.6, 0), cur, { theme = 2 })
	OBJ.DeskLamp(R(d, 3.6, 3.1, 1.25, 0), cur, { col = C.brass })
	OBJ.Phone(R(d, 2.8, 3.11, -.6, 10), cur, { col = C.walnut })
	OBJ.PenCup(R(d, -3.7, 3.1, 1.2, 0), cur, { col = C.bottle })
	OBJ.Notebook(R(d, 1.4, 3.11, -.9, -15), cur, { col = C.burgundy })
	OBJ.Pen(R(d, .2, 3.11, -1.3, 20), cur, { col = C.gold })
	OBJ.Mug(R(d, -2.6, 3.11, -.9, 140), cur, { col = C.white })
	OBJ.Binders(R(d, -3.95, 3.1, .05, 0), cur, { n = 3, shift = 4 })
	OBJ.Chair(R(d, 0, 0, -3.6, 180), cur, { exec = true, col = C.burgundy })
	OBJ.Chair(W(-49.5, FH, -47.4, 90), cur, { col = C.bottle })
	OBJ.Chair(W(-49.5, FH, -42.6, 90), cur, { col = C.bottle })
	OBJ.Bookshelf(W(-58, FH, -35.4, 0), cur, { seed = 11 })
	OBJ.Bookshelf(W(-52.5, FH, -35.4, 0), cur, { seed = 23, back = C.burgundy })
	OBJ.CoatRack(W(-61.6, FH, -37.6), cur, { coat = C.charcoal })
	OBJ.Plant(W(-42.6, FH, -37), cur, { pot = C.bottle, band = C.gold })
	OBJ.Plant(W(-61.4, FH, -53.4), cur, { pot = C.terracotta })
	OBJ.Radiator(W(-56.5, FH, -55, 180), cur)
	OBJ.Radiator(W(-46.75, FH, -55, 180), cur)
	OBJ.Art(W(-40.5, FH + 7, -38.2, 90), cur, { palette = 2, w = 1.5, h = 2.0 })
	OBJ.Clock(W(-40.5, FH + 10, -52, 90), cur, { frame = C.gold, face = C.white })
	OBJ.ACUnit(W(-46, FH + 12.3, -34.5, 0), cur, { drop = 2.0 })
	OBJ.TrashBin(W(-56.8, FH, -50.6), cur, { s = .7, col = C.gold })
end

-- =====================================================================================================
-- TOPLANTI ODASI
-- =====================================================================================================
room("Meeting")
do
	OBJ.MeetingTable(W(44.75, FH, -21.5), cur, { l = 10, d = 3 })
	for i, x in ipairs({ 37, 40.9, 44.75, 48.6, 52.5 }) do
		OBJ.Chair(W(x + ((i % 2) * .2 - .1), FH, -16, ((i * 7) % 11) - 5), cur, { col = C.burgundy })
		OBJ.Chair(W(x, FH, -27, 180 + ((i * 5) % 9) - 4), cur, { col = C.burgundy })
	end
	OBJ.Chair(W(32.2, FH, -21.5, -90), cur, { col = C.plum })
	OBJ.Chair(W(57.3, FH, -21.5, 90), cur, { col = C.plum })
	-- masa ustu
	local t = W(44.75, FH, -21.5)
	OBJ.Laptop(R(t, -6, 3, -1.6, 0), cur, { theme = 4 })
	OBJ.Laptop(R(t, 3.2, 3, 1.7, 180), cur, { theme = 1, col = C.dark })
	OBJ.Notebook(R(t, -2.2, 3, 1.8, 10), cur, { col = C.indigo })
	OBJ.Notebook(R(t, 6.4, 3, -1.8, 170), cur, { col = C.coral })
	OBJ.Pen(R(t, -1.3, 3, 1.9, 75), cur)
	OBJ.Pitcher(R(t, 0, 3, -1.0, 0), cur)
	OBJ.Mug(R(t, -1.0, 3, -1.1, 0), cur, { col = C.white })
	OBJ.Mug(R(t, 1.0, 3, -1.15, 90), cur, { col = C.white })
	OBJ.PaperStack(R(t, -6.2, 3, 1.7, -10), cur)
	-- duvarlar
	OBJ.WallTV(W(26.5, FH + 7.2, -21.5, -90), cur, { drop = 6.6 })
	OBJ.Projector(W(52, CH, -21.5, 90), cur)
	OBJ.Whiteboard(W(46, FH + 6.5, -33.5, 180), cur)
	local sb = W(31.5, FH, -9.52, 0)
	OBJ.Sideboard(sb, cur, { col = C.burgundy })
	OBJ.Pitcher(R(sb, -1.8, 3, 0, 0), cur)
	for i = 0, 3 do OBJ.Mug(R(sb, -.6 + i * .6, 3, .1, 90), cur, { col = pick({ C.white, C.mustard, C.white, C.teal }, i + 1) }) end
	OBJ.Succulent(R(sb, 2.2, 3, 0, 0), cur, { pot = C.mustard })
	OBJ.Plant(W(61.2, FH, -10.5), cur, { pot = C.burgundy })
	OBJ.Plant(W(28.6, FH, -31.4), cur, { pot = C.charcoal })
	OBJ.Radiator(W(63, FH, -27.75, 90), cur)
	OBJ.Radiator(W(63, FH, -18.75, 90), cur)
	OBJ.Clock(W(55, FH + 10, -8.5, 0), cur)
	OBJ.ACUnit(W(36, FH + 12.3, -33.5, 180), cur, { drop = 2.0 })
end

-- =====================================================================================================
-- ARSIV
-- =====================================================================================================
room("Archive")
do
	local units = {}
	for _, x in ipairs({ -59.5, -53.3, -47.1, -40.9, -34.7 }) do table.insert(units, { x, -32.33 }) end
	for _, z in ipairs({ -25.5, -18.5 }) do
		for _, x in ipairs({ -54, -47.8, -41.6 }) do table.insert(units, { x, z }) end
	end
	local SY = { .4, 2.2, 4.0, 5.8, 7.6 }
	for i, u in ipairs(units) do
		local b = W(u[1], FH, u[2], 0)
		OBJ.Shelving(b, cur, { col = pick({ C.orange, C.cobalt, C.orange }, i) })
		for j, y in ipairs(SY) do
			local key = (i * 3 + j) % 5
			if key == 0 then
				OBJ.Binders(R(b, -1.9, y, 0, 0), cur, { n = 6, shift = i + j, small = false })
				OBJ.ArchiveBoxes(R(b, .9, y, 0, 0), cur, { lids = { C.kraft, C.kraft, C.kraft } })
			else
				OBJ.ArchiveBoxes(R(b, 0, y, 0, 0), cur, { lids = { pick({ C.kraft, C.teal }, i + j), C.kraft, pick({ C.rust, C.kraft }, i * j) } })
			end
		end
	end
	OBJ.ServerRack(W(-27.8, FH, -32.2, 180), cur)
	OBJ.ServerRack(W(-30.15, FH, -32.2, 180), cur)
	local d = W(-31, FH, -16.5, 90)
	OBJ.Desk(d, cur, { panel = C.ochre })
	OBJ.Monitor(R(d, 0, 3, .75), cur, { theme = 2 })
	OBJ.Keyboard(R(d, 0, 3, -.6), cur)
	OBJ.Mouse(R(d, 1.65, 3, -.6), cur)
	OBJ.PC(R(d, 2.4, 0, .2), cur)
	OBJ.Chair(R(d, 0, 0, -3.4, 175), cur, { col = C.ochre })
	OBJ.Binders(R(d, -2.55, 3, 1.1), cur, { n = 6 })
	OBJ.Mug(R(d, 2.8, 3, -1.0, 45), cur, { col = C.rust })
	OBJ.StepLadder(W(-35, FH, -10.2, 0), cur)
	OBJ.Vacuum(W(-29.5, FH, -24, 0), cur, { col = C.green })
	OBJ.Shredder(W(-57, FH, -9.5, 0), cur)
	OBJ.TrashBin(W(-59, FH, -9.6), cur, { s = .9 })
	OBJ.Extinguisher(W(-26.5, FH, -12, 90), cur)
	OBJ.Clock(W(-50, FH + 10.5, -8.5, 0), cur)
	OBJ.PaperBoxes(W(-61.2, FH, -10.9, 90), cur)
end

-- =====================================================================================================
-- TUVALETLER (kabinler: ac/kapa kapili)
-- =====================================================================================================
local STALL_STYLE = {
	W = { col = C.coral, mat = M.Metal, trim = C.salmon, tmat = M.Metal, yoff = -.5 },
	M = { col = C.cobalt, mat = M.Metal, trim = C.indigo, tmat = M.Metal, yoff = -.5 },
}
local function stalls(xb, xf, bounds, st, pc)
	local s = (xf > xb) and 1 or -1
	local fi0, fi1 = math.min(xf, xf - s * .1), math.max(xf, xf - s * .1) -- on panel duzlemi
	local pb0, pb1 = math.min(xb, xf - s * .1), math.max(xb, xf - s * .1)   -- bolme (arka duvar -> on panel)
	local zfirst, zlast = bounds[1], bounds[#bounds]
	for j = 2, #bounds do
		local b = bounds[j]
		B(cur, CF(), pb0, pb1, 1.0, 8.0, b - .05, b + .05, pc, M.Metal)
	end
	B(cur, CF(), fi0, fi1, 8.0, 8.15, zfirst, zlast + .05, C.chrome, M.Metal)
	for j = 1, #bounds - 1 do
		local z0, z1 = bounds[j], bounds[j + 1]
		local zl0 = (j == 1) and (z0 + .1) or (z0 + .05)
		local zr1 = z1 - .05
		for _, p in ipairs({ { zl0, z0 + .7 }, { z1 - .7, zr1 } }) do
			B(cur, CF(), fi0, fi1, FH + .4, 8.0, p[1], p[2], pc, M.Metal)
			B(cur, CF(), fi0 - .03, fi1 + .03, FH, FH + .4, p[1] + ((p[1] == zl0 and j == 1) and 0 or .02), p[2] - .02, C.chrome, M.Metal)
		end
		-- kapi
		local dm = model("StallDoor", cur)
		tag(dm, "OfficeDoor")
		local la, lb = z0 + .75, z1 - .75
		leaf(dm, V(xf, FH + .9, la), "pz", V(s, 0, 0), lb - la, 6.4, .1, st)
		mk(V(.3, .3, .3), CF(xf - s * .05, 4.2, (z0 + z1) / 2), C.white, M.Metal, { nc = true, nq = true, tr = 1, name = "DoorPrompt" }, dm)
		table.insert(DOORS, { axis = "z", a0 = z0 + .7, a1 = z1 - .7, c0 = fi0, c1 = fi1, swing = s, double = false, stall = true })
		-- klozet + kucuk cop kutusu + kagit tutucu
		local zc = (z0 + z1) / 2
		OBJ.Toilet(W(xb, FH, zc, s * -90), cur)
		OBJ.TrashBin(W(xb + s * .55, FH, z1 - .65), cur, { s = .5, col = C.chrome })
	end
end

room("WomenWC")
do
	stalls(-25.5, -18.5, { -33.5, -27.1, -20.7, -14.3 }, STALL_STYLE.W, C.salmon)
	local v = W(-7.5, FH, -12.5, 90)
	OBJ.Vanity(v, cur, { w = 3, n = 2, top = C.charcoal, soap = C.coral })
	OBJ.HandDryer(W(-21, FH + 4.6, -8.5, 0), cur)
	OBJ.TowelDispenser(W(-16.5, FH + 4.8, -8.5, 0), cur)
	OBJ.TrashBin(W(-8.3, FH, -17.2), cur, { s = .8, col = C.chrome })
	OBJ.MopBucket(W(-10, FH, -31.8, 0), cur)
	OBJ.Mop(W(-12.6, FH, -32.7, 180), cur, { col = C.coral })
	OBJ.SnakePlant(W(-17.2, FH, -9.4), cur, { pot = C.white })
end
room("MenWC")
do
	stalls(25.5, 18.5, { -33.5, -27.1, -20.7 }, STALL_STYLE.M, C.indigo)
	for _, z in ipairs({ -18, -15, -12 }) do
		OBJ.Urinal(W(25.5, FH, z, 90), cur, { col = C.indigo })
	end
	local v = W(7.5, FH, -12.5, -90)
	OBJ.Vanity(v, cur, { w = 3, n = 2, top = C.anthracite, soap = C.cobalt })
	OBJ.HandDryer(W(12.5, FH + 4.6, -8.5, 0), cur)
	OBJ.TowelDispenser(W(17, FH + 4.8, -8.5, 0), cur)
	OBJ.TrashBin(W(8.3, FH, -17.2), cur, { s = .8, col = C.chrome })
	OBJ.CleaningCart(W(10.0, FH, -31.8, 0), cur)
end


-- =====================================================================================================
-- DIS MEKAN (bariyer disinda, yalnizca dekor): kaldirim, cimen, otopark, yol, agaclar, lambalar, arabalar
-- =====================================================================================================
local EXT = Instance.new("Folder")
EXT.Name = "Exterior"
EXT.Parent = MAP
zone("Ground", EXT)
do
	local G = C.leaf2
	-- kaldirim halkasi (bina cevresi)
	B(cur, CF(), -72, 72, -2, 0, -64, -56, C.lgray, M.Pavement)
	B(cur, CF(), -72, 72, -2, 0, 56, 64, C.lgray, M.Pavement)
	B(cur, CF(), -72, -64, -2, 0, -56, 56, C.lgray, M.Pavement)
	B(cur, CF(), 64, 72, -2, 0, -56, 56, C.lgray, M.Pavement)
	-- bina tabani (doseme alti)
	B(cur, CF(), -64, 64, -2, -1.2, -56, 56, C.concrete, M.Concrete)
	-- cimen
	B(cur, CF(), -220, 220, -2.4, -.4, -220, -64, G, M.Grass)
	B(cur, CF(), -220, 220, -2.4, -.4, 64, 220, G, M.Grass)
	B(cur, CF(), -220, -72, -2.4, -.4, -64, 64, G, M.Grass)
	B(cur, CF(), 72, 220, -2.4, -.4, -64, 64, G, M.Grass)
	-- yaya yolu (kaldirimdan otoparka)
	B(cur, CF(), -6, 6, -.4, 0, -72, -64, C.lgray, M.Pavement)
	-- otopark
	B(cur, CF(), -62, 62, -.4, -.3, -112, -72, C.anthracite, M.Asphalt)
	for i = 0, 16 do
		local x = -60 + i * 7.5
		B(cur, CF(), x - .1, x + .1, -.3, -.29, -84, -74, C.white, M.Asphalt)
		B(cur, CF(), x - .1, x + .1, -.3, -.29, -110, -100, C.white, M.Asphalt)
	end
	B(cur, CF(), -60.1, 60.1, -.3, -.29, -84.2, -84, C.white, M.Asphalt)
	B(cur, CF(), -60.1, 60.1, -.3, -.29, -100, -99.8, C.white, M.Asphalt)
	-- kaldirim taslari (otopark kenari)
	B(cur, CF(), -62, 62, -.3, 0, -72.6, -72, C.lgray, M.Concrete)
	-- yol
	B(cur, CF(), -220, 220, -.4, -.3, -150, -126, C.charcoal, M.Asphalt)
	for i = 0, 21 do
		local x = -210 + i * 20
		B(cur, CF(), x, x + 8, -.3, -.29, -138.15, -137.85, C.yellow, M.Asphalt)
	end
	B(cur, CF(), -220, 220, -.4, 0, -126, -122, C.lgray, M.Pavement)
	B(cur, CF(), -6, 6, -.4, -.3, -122, -112, C.anthracite, M.Asphalt)
end
zone("Props", EXT)
do
	-- bina onu saksilar
	for _, x in ipairs({ -40, -22, 22, 40 }) do OBJ.Planter(W(x, 0, -61.2), cur, { l = 5 }) end
	-- agaclar
	for i, x in ipairs({ -55, -35, -15, 15, 35, 55 }) do
		OBJ.Tree(W(x, 0, 70), cur, { s = .95 + (i % 3) * .1, rot = i })
		OBJ.Tree(W(x + 8, -.4, 92), cur, { s = 1.1, rot = i * 2 })
	end
	for i, z in ipairs({ -40, -15, 10, 35 }) do
		OBJ.Tree(W(-80, -.4, z), cur, { s = 1.0 + (i % 2) * .15, rot = i })
		OBJ.Tree(W(80, -.4, z), cur, { s = 1.05, rot = i + 3 })
	end
	for i, x in ipairs({ -45, -15, 15, 45 }) do OBJ.Tree(W(x, -.3, -92), cur, { s = .8, rot = i }) end
	-- sokak lambalari
	for _, z in ipairs({ -80, -104 }) do
		OBJ.LampPost(W(-64.5, -.4, z, 90), cur)
		OBJ.LampPost(W(64.5, -.4, z, -90), cur)
	end
	for _, x in ipairs({ -50, 0, 50 }) do OBJ.LampPost(W(x, 0, -123.5, 0), cur) end
	-- park halindeki arabalar
	local cars = { { 0, -79, C.cobalt }, { 2, -79, C.red }, { 3, -79, C.white }, { 7, -79, C.charcoal }, { 9, -79, C.mustard },
		{ 13, -79, C.bottle }, { 1, -105, C.lgray }, { 5, -105, C.burgundy }, { 8, -105, C.teal }, { 12, -105, C.black } }
	for i, c in ipairs(cars) do
		local x = -60 + 7.5 * (c[1] + .5)
		OBJ.Car(W(x, -.3, c[2], (c[2] < -90) and 180 or 0), cur, { col = c[3] })
	end
end


-- =====================================================================================================
-- ISARETLER + KAYIT
-- =====================================================================================================
local org = mk(V(1, 1, 1), CF(), C.white, M.Metal, { nc = true, nq = true, tr = 1, name = "OfficeOrigin" }, MAP)
MAP.PrimaryPart = org
MAP:SetAttribute("BuildOrigin", O)
tag(MAP, "OfficeMapRoot")
local spf = Instance.new("Folder")
spf.Name = "Spawn"
spf.Parent = MAP
local SPAWNS = { { 0, -44, 180 } }
for _, s in ipairs(SPAWNS) do
	local p = mk(V(2, 1, 1), CF(s[1], FH + 3, s[2]) * ANG(0, RAD(s[3]), 0), C.white, M.Metal,
		{ nc = true, nq = true, tr = 1, name = "Spawner" }, spf)
	p.CanTouch = false
end

local parent = CONFIG.ParentTo
local old = parent:FindFirstChild("OfficeMap")
if old then old:Destroy() end
MAP.Parent = parent
print(string.format("[Ofis] Harita hazir -> %s.OfficeMap | parca: %d | isik: %d", parent:GetFullName(), made, LIGHTS))

-- (yalnizca LocalScript onizlemesi) kapilari istemcide calistir: oyunda bu isi MapRuntimeServer yapar
if CONFIG.TeleportToLobby and RunService:IsClient() then
	local TweenService = game:GetService("TweenService")
	for _, d in ipairs(MAP:GetDescendants()) do
		if d:IsA("Model") and CollectionService:HasTag(d, "OfficeDoor") and d:FindFirstChild("DoorPrompt") then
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

	local plr = Players.LocalPlayer
	local ch = plr and (plr.Character or plr.CharacterAdded:Wait())
	local hrp = ch and ch:WaitForChild("HumanoidRootPart", 10)
	if hrp then hrp.CFrame = O * CF(SPAWNS[1][1], FH + 3.2, SPAWNS[1][2]) * ANG(0, RAD(SPAWNS[1][3]), 0) end
end

