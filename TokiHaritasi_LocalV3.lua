--[[
	TOKI HARITASI (KULENIN EN UST KATI: DUBLEKS LUKS DAIRE)  |  LocalScript
	StarterPlayer > StarterPlayerScripts icine LocalScript olarak koyun; oyuna girince harita sizin istemcinizde kurulur.

	Plan (ust gorunus, kuzey = +Z):
	  - Ortada dogu-bati uzanan ic koridor. Kuzeyinde yan yana: buyuk yatak odasi, banyo (WC + dus + kuvet),
	    kucuk yatak odasi, antre (dairenin giris kapisi). Guneyinde: cift yukseklikli salon (asma katli) ve
	    mutfak + yemek alani. Salon ve mutfaktan surme cam kapilarla genis terasa (balkon) cikilir.
	  - Salonda yuzer mermer basamakli merdivenle cikilan asma kat (kutuphane / calisma kosesi).
	  - Saklanma: kapaklari hep kapali, kapagin icinden gecilerek girilen dolaplar (istem yok).
	  - Tavan 15 stud (salon 30 stud). Kapi bosluklari 6 stud genis, 9.6 stud yuksek.
	Kurallar: kapi onlerinde esya yok, parcalar ic ice gecmez, plastik malzeme yok, yazi / sembol yok.
	Etiketler: TokiMapRoot (kok), TokiDoor (kapilar)
]]

local CONFIG = {
	Origin = Vector3.new(0, 1200, 0), -- haritanin merkezi (zemin kaplamasi alti)
	Lights = true,                    -- isiklar
	YieldEvery = 800,                 -- Studio / istemci donmasin diye arada bir bekler
	ParentTo = workspace,
	City = true,                      -- cevre sehir: kulenin alt katlari, sokaklar, komsu binalar
	TeleportToLobby = true,   -- (LocalScript) kurulunca karakteri haritaya isinla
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

-- ------------------------------------------------------------ yapilandirma
local FH = 0.2      -- zemin kaplamasi ust yuzu (yurunen yuzey)
local CH = 15       -- tavan alt yuzu (normal odalar)
local WH = 15.4     -- duvar ust kotu = tavan dosemesi ust kotu
local SH = 30.4     -- salon (cift yukseklik) duvar ust kotu; salon tavani SH - .4
local MZ = 15.4     -- asma kat dosemesi ust kotu
local MF = 15.6     -- asma kat yurunen yuzey
local DH = 9.6      -- kapi boslugu yuksekligi
local JT = 0.25     -- kapi / pencere kasasi kalinligi
local NLIGHT = 0     -- gercek isik sayaci

-- ------------------------------------------------------------ parca olusturma
local MAP = Instance.new("Model")
MAP.Name = "TokiMap"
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
	return CF(x, y or FH, z) * ANG(0, RAD(yaw or 0), 0)
end

local function tag(inst, name) CollectionService:AddTag(inst, name) end

-- =====================================================================================================
-- YAPI: plan verisi (ic olculer), duvarlar, kapilar, pencereler, surme teras kapilari, doseme / tavan / cati
-- =====================================================================================================
-- sicak notr palet (fotograflar: krem, bej, mese, ceviz, siyah ince cerceveler, pirinc)
local H = {
	cream = rgb(238, 232, 222), ivory = rgb(244, 240, 232), linen = rgb(226, 218, 204), greige = rgb(206, 198, 186),
	sand = rgb(214, 200, 180), taupe = rgb(152, 138, 124), mocha = rgb(112, 88, 68), clay = rgb(178, 150, 124),
	oak = rgb(192, 154, 112), oakL = rgb(214, 186, 148), oakP = rgb(222, 204, 176), walnut = rgb(108, 76, 54),
	walnutD = rgb(74, 52, 38), boucle = rgb(236, 231, 222), stone = rgb(200, 194, 186), stoneD = rgb(152, 148, 142),
	marbleW = rgb(238, 236, 232), marbleK = rgb(38, 36, 36), black = rgb(30, 30, 32), brass = rgb(192, 154, 92),
	charcoal = rgb(62, 62, 64), grey = rgb(134, 134, 136), greyL = rgb(184, 184, 184), greyD = rgb(92, 92, 96),
	tileG = rgb(176, 174, 170), tileL = rgb(214, 212, 208), deck = rgb(150, 112, 80), rail = rgb(44, 44, 48),
	sheer = rgb(246, 244, 238), drape = rgb(172, 158, 140), leather = rgb(176, 104, 64), navy = rgb(54, 64, 86),
	ceil = rgb(244, 242, 236), glow = rgb(255, 228, 184), glowC = rgb(255, 240, 214),
}
local function addLight(part, face, range, bright, col, angle)
	if not CONFIG.Lights then return end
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
	l.Color = col or Color3.fromRGB(255, 232, 196)
	l.Shadows = false
	l.Parent = part
	NLIGHT = NLIGHT + 1
	return l
end


local function RS(x0, x1, z0, z1, wall, wmat, floor, fmat, top)
	return { x0, x1, z0, z1, wall = { wall, wmat }, floor = { floor, fmat }, top = top or WH }
end
local P_ = M.Plaster
-- PLAN: koridor alt alta birlesik iki keskin koseli "C" (E harfi) seklindedir. Odalar koridorun cevresine dizilir:
--   bati: cift yukseklikli salon (asma katli); C'lerin icleri: mutfak (alt), banyo + kucuk yatak odasi (ust);
--   kuzey: buyuk yatak odasi; guney: antre; kuzeybati: teras; dogu ve guney: yalnizca cam kirilarak cikilan dis servis alani.
local ROOMS = {
	salon = RS(-48, -1, 0, 40, H.cream, P_, H.oak, M.Planks, SH),
	c_bot = RS(0, 44, 0, 8, H.linen, P_, H.oak, M.Planks),
	c_sp1 = RS(0, 8, 8, 28, H.linen, P_, H.oak, M.Planks),
	c_mid = RS(0, 44, 28, 36, H.linen, P_, H.oak, M.Planks),
	c_sp2 = RS(0, 8, 36, 56, H.linen, P_, H.oak, M.Planks),
	c_top = RS(0, 44, 56, 64, H.linen, P_, H.oak, M.Planks),
	kitchen = RS(9, 36, 9, 27, H.ivory, P_, H.tileL, M.Tile),
	bath = RS(9, 22, 37, 55, H.tileG, M.Tile, H.tileG, M.Tile),
	small = RS(23, 36, 37, 55, H.ivory, P_, H.oakP, M.Planks),
	master = RS(-12, 30, 65, 90, H.greige, P_, H.oakL, M.Planks),
	antre = RS(6, 34, -12, -1, H.cream, P_, H.stone, M.Limestone),
}
local CORR = { c_bot = true, c_sp1 = true, c_mid = true, c_sp2 = true, c_top = true }
local function door(a0, a1, swing, style, double) return { a0, a1, 0, DH, "door", swing = swing, style = style or "oak", double = double } end
local function win(a0, a1, y0, y1, o) o = o or {}; o[1], o[2], o[3], o[4], o[5] = a0, a1, y0, y1, "win"; return o end
local function slide(a0, a1) return { a0, a1, 0, 12, "slide" } end
local function arch(a0, a1, y1) return { a0, a1, 0, y1 or 11, "arch" } end

-- duvarlar: axis = uzandigi eksen, band = kalinlik araligi, a = uzunluk araligi, h = ust kot, ext = dis yuz
local WALLS = {
	-- salon
	{ name = "Salon_W", axis = "z", band = { -49, -48 }, a = { 0, 40 }, h = SH,
		open = { win(4, 16, 2.6, 12), win(24, 36, 2.6, 12), win(6, 34, 17.4, 28.6) } },
	{ name = "Salon_S", axis = "x", band = { -1, 0 }, a = { -49, 0 }, h = SH,
		open = { win(-46, -35, 2.6, 12), win(-43, -35, 17.4, 28.6), win(-27, -12, 17.4, 28.6) } },
	{ name = "Salon_N", axis = "x", band = { 40, 41 }, a = { -49, -1 }, h = SH,
		open = { win(-46, -36, .2, 12, { tall = true }), slide(-28, -18), win(-14, -4, .2, 12, { tall = true }),
			win(-30, -18, 16.6, 28.6), win(-14, -4, 16.6, 28.6) } },
	{ name = "Salon_E", axis = "z", band = { -1, 0 }, a = { 0, 41 }, h = SH, open = { door(18, 26, -1, "oak", true) } },
	-- koridor dis duvarlari
	{ name = "Corr_S", axis = "x", band = { -1, 0 }, a = { 0, 45 }, open = { arch(14, 26), win(37, 43, 3, 12.4) } },
	{ name = "Spine_W", axis = "z", band = { -1, 0 }, a = { 41, 64 }, open = { win(46, 54, 3, 12.4) } },
	{ name = "Top_N", axis = "x", band = { 64, 65 }, a = { -13, 45 }, open = { door(14, 20, 1, "walnut"), win(33, 43, 3, 12.4) } },
	{ name = "Bot_N", axis = "x", band = { 8, 9 }, a = { 8, 45 }, open = { door(28, 34, 1, "oak") } },
	{ name = "Mid_S", axis = "x", band = { 27, 28 }, a = { 8, 45 }, open = { door(26, 32, -1, "oak") } },
	{ name = "Mid_N", axis = "x", band = { 36, 37 }, a = { 8, 45 }, open = { door(29.5, 35.5, 1, "white") } },
	{ name = "Top_S", axis = "x", band = { 55, 56 }, a = { 8, 45 } },
	{ name = "Sp1_E", axis = "z", band = { 8, 9 }, a = { 9, 27 } },
	{ name = "Sp2_E", axis = "z", band = { 8, 9 }, a = { 37, 55 }, open = { door(42, 48, 1, "white") } },
	{ name = "Kit_E", axis = "z", band = { 36, 37 }, a = { 9, 27 }, open = { win(10.5, 16.5, 3, 12.4), win(19.5, 25.5, 3, 12.4) } },
	{ name = "Small_E", axis = "z", band = { 36, 37 }, a = { 37, 55 }, open = { win(42, 50, 3, 12.4) } },
	{ name = "Bath_Small", axis = "z", band = { 22, 23 }, a = { 37, 55 } },
	{ name = "End_B", axis = "z", band = { 44, 45 }, a = { 0, 8 }, open = { win(1.5, 6.5, 1.6, 12.4) } },
	{ name = "End_M", axis = "z", band = { 44, 45 }, a = { 28, 36 }, open = { win(29.5, 34.5, 1.6, 12.4) } },
	{ name = "End_T", axis = "z", band = { 44, 45 }, a = { 56, 64 }, open = { win(57.5, 62.5, 1.6, 12.4) } },
	-- buyuk yatak odasi
	{ name = "Master_W", axis = "z", band = { -13, -12 }, a = { 65, 90 }, open = { slide(69, 75) } },
	{ name = "Master_N", axis = "x", band = { 90, 91 }, a = { -13, 31 }, open = { win(-10, -4, 3, 12.4), win(21, 27, 3, 12.4) } },
	{ name = "Master_E", axis = "z", band = { 30, 31 }, a = { 65, 90 }, open = { win(70, 77, 3, 12.4), win(80, 87, 3, 12.4) } },
	-- antre
	{ name = "Antre_W", axis = "z", band = { 5, 6 }, a = { -12, -1 } },
	{ name = "Antre_E", axis = "z", band = { 34, 35 }, a = { -12, -1 }, open = { win(-10, -4, 3, 12.4) } },
	{ name = "Antre_S", axis = "x", band = { -13, -12 }, a = { 5, 35 } },
}

local function roomAtFace(axis, side, c, m)
	for name, r in pairs(ROOMS) do
		local a0, a1, b0, b1
		if axis == "x" then a0, a1, b0, b1 = r[1], r[2], r[3], r[4] else a0, a1, b0, b1 = r[3], r[4], r[1], r[2] end
		local touches = (side == 1 and math.abs(b1 - c) < 1e-4) or (side == 2 and math.abs(b0 - c) < 1e-4)
		if touches and m > a0 - 1e-4 and m < a1 + 1e-4 then return r, name end
	end
	return nil
end

local function wallBox(axis, a0, a1, y0, y1, c0, c1, col, mat, o)
	if a1 - a0 < 1e-3 or y1 - y0 < 1e-3 then return nil end
	if axis == "x" then return B(cur, CF(), a0, a1, y0, y1, c0, c1, col, mat, o)
	else return B(cur, CF(), c0, c1, y0, y1, a0, a1, col, mat, o) end
end

local function buildWall(w)
	local c0, c1 = w.band[1], w.band[2]
	local cm = (c0 + c1) / 2
	local top = w.h or WH
	local open = w.open or {}
	for side = 1, 2 do
		local lc0, lc1 = side == 1 and c0 or cm, side == 1 and cm or c1
		local face = side == 1 and c0 or c1
		local pts = { w.a[1], w.a[2] }
		for _, r in pairs(ROOMS) do
			if w.axis == "x" then table.insert(pts, r[1]); table.insert(pts, r[2]) else table.insert(pts, r[3]); table.insert(pts, r[4]) end
		end
		for _, op in ipairs(open) do table.insert(pts, op[1]); table.insert(pts, op[2]) end
		table.sort(pts)
		local uniq = {}
		for _, p in ipairs(pts) do
			if p >= w.a[1] - 1e-6 and p <= w.a[2] + 1e-6 and (#uniq == 0 or p - uniq[#uniq] > 1e-4) then table.insert(uniq, p) end
		end
		for i = 1, #uniq - 1 do
			local p, q = uniq[i], uniq[i + 1]
			local m = (p + q) / 2
			local col, mat, split = EXTC, EXTM, top
			local r = roomAtFace(w.axis, side, face, m)
			if r then col, mat = r.wall[1], r.wall[2]; split = math.min(top, r.top) end
			-- duvarin ilgili oda tavanindan yukarisi dis cephe (cati ustu)
			local function piece(y0, y1)
				if y1 <= y0 then return end
				if y0 < split then wallBox(w.axis, p, q, y0, math.min(y1, split), lc0, lc1, col, mat) end
				if y1 > split then wallBox(w.axis, p, q, math.max(y0, split), y1, lc0, lc1, EXTC, EXTM) end
			end
			local holes = {}
			for _, op in ipairs(open) do if m > op[1] and m < op[2] then table.insert(holes, op) end end
			table.sort(holes, function(a, b) return a[3] < b[3] end)
			local y = 0
			for _, hl in ipairs(holes) do
				piece(y, hl[3])
				y = hl[4]
			end
			piece(y, top)
		end
	end
end

-- =====================================================================================================
-- KAPILAR (MapRuntimeServer uyumlu: "TokiDoor" etiketi, "DoorPrompt" parcasi, "DoorLeaf" kanat modeli,
-- PrimaryPart = "Hinge", attribute "Phi" / "Slide")
-- =====================================================================================================
local HROT = { px = CF(), nx = ANG(0, PI, 0), pz = ANG(0, -PI / 2, 0), nz = ANG(0, PI / 2, 0) }
local HVEC = { px = V(1, 0, 0), nx = V(-1, 0, 0), pz = V(0, 0, 1), nz = V(0, 0, -1) }
local DOORS = {}
local DOOR_STYLE = {
	oak = { col = H.oak, mat = M.Wood, groove = H.walnut, handle = H.black },
	walnut = { col = H.walnut, mat = M.Wood, groove = H.walnutD, handle = H.brass },
	white = { col = H.ivory, mat = M.Wood, groove = H.greige, handle = H.black },
}

-- modern dumduz kanat: ince yatay kanal citalari, siyah / pirinc kol, gizli mentese
local function leaf(doorModel, hinge, dir, swing, w, h, d, st)
	local X = HVEC[dir]
	local negZ = V(0, 1, 0):Cross(X)
	local phi = (negZ:Dot(swing) > 0) and 1.45 or -1.45
	local f0, f1 = 0, d
	if phi < 0 then f0, f1 = -d, 0 end
	local hcf = CF(hinge) * HROT[dir]
	local lm = model("DoorLeaf", doorModel)
	local hp = mk(V(.1, .1, .1), hcf * CF(0, h / 2, 0), C.white, M.Metal, { nc = true, nq = true, tr = 1, name = "Hinge" }, lm)
	lm.PrimaryPart = hp
	lm:SetAttribute("Phi", phi)
	B(lm, hcf, 0, w, 0, h, f0, f1, st.col, st.mat)
	for side = 1, 2 do
		local a, b2 = (side == 1) and f1 or (f0 - .03), (side == 1) and (f1 + .03) or f0
		for _, yy in ipairs({ h * .3, h * .62 }) do B(lm, hcf, .5, w - .5, yy, yy + .07, a, b2, st.groove, st.mat) end
		B(lm, hcf, .3, w - .3, .25, .5, a, b2, st.groove, M.Wood)
	end
	local hx, hy = w - .8, 3.3
	for _, f in ipairs({ { f1, 1 }, { f0, -1 } }) do
		local z = f[1]
		local sg = f[2]
		local zz0, zz1 = (sg > 0) and z or (z - .04), (sg > 0) and (z + .04) or z
		B(lm, hcf, hx - .14, hx + .14, hy - .3, hy + .3, zz0, zz1, st.handle, M.Metal)
		local za, zb = (sg > 0) and (z + .04) or (z - .24), (sg > 0) and (z + .24) or (z - .04)
		B(lm, hcf, hx - .05, hx + .05, hy - .05, hy + .05, za, zb, st.handle, M.Metal)
		local zc0, zc1 = (sg > 0) and (z + .24) or (z - .34), (sg > 0) and (z + .34) or (z - .24)
		B(lm, hcf, hx - .85, hx + .05, hy - .06, hy + .06, zc0, zc1, st.handle, M.Metal)
	end
	return lm
end

local function buildDoor(w, op)
	local axis = w.axis
	local c0, c1 = w.band[1], w.band[2]
	local cm = (c0 + c1) / 2
	local a0, a1 = op[1], op[2]
	local st = DOOR_STYLE[op.style]
	local dm = model("Door", cur)
	tag(dm, "TokiDoor")
	dm:SetAttribute("DoorSound", "Wood")
	local function bx(pa0, pa1, y0, y1, pc0, pc1, col, mat, o)
		if axis == "x" then return B(dm, CF(), pa0, pa1, y0, y1, pc0, pc1, col, mat, o)
		else return B(dm, CF(), pc0, pc1, y0, y1, pa0, pa1, col, mat, o) end
	end
	local kc = (op.style == "white") and H.ivory or H.walnutD
	bx(a0, a0 + JT, 0, DH - JT, c0, c1, kc, M.Wood)
	bx(a1 - JT, a1, 0, DH - JT, c0, c1, kc, M.Wood)
	bx(a0, a1, DH - JT, DH, c0, c1, kc, M.Wood)
	bx(a0 + JT, a1 - JT, 0, FH, c0, c1, H.stoneD, M.Marble)
	for _, s in ipairs({ { c0 - .06, c0 }, { c1, c1 + .06 } }) do
		bx(a0 - .25, a0, FH, DH, s[1], s[2], kc, M.Wood)
		bx(a1, a1 + .25, FH, DH, s[1], s[2], kc, M.Wood)
		bx(a0 - .25, a1 + .25, DH, DH + .25, s[1], s[2], kc, M.Wood)
	end
	local g = .06
	local la0, la1 = a0 + JT + g, a1 - JT - g
	local h = DH - JT - .05 - (FH + .05)
	local y = FH + .05
	local sv = (axis == "x") and V(0, 0, op.swing) or V(op.swing, 0, 0)
	local d = .3
	local hc = cm + op.swing * d / 2
	local function pos(a) if axis == "x" then return V(a, y, hc) else return V(hc, y, a) end end
	local pdir, ndir = (axis == "x") and "px" or "pz", (axis == "x") and "nx" or "nz"
	if op.double then
		local lw = (la1 - la0 - g) / 2
		leaf(dm, pos(la0), pdir, sv, lw, h, d, st)
		leaf(dm, pos(la1), ndir, sv, lw, h, d, st)
	else
		leaf(dm, pos(la0), pdir, sv, la1 - la0, h, d, st)
	end
	local pp = (axis == "x") and V((a0 + a1) / 2, 4.2, cm) or V(cm, 4.2, (a0 + a1) / 2)
	mk(V(.3, .3, .3), CF(pp), C.white, M.Metal, { nc = true, nq = true, tr = 1, name = "DoorPrompt" }, dm)
	table.insert(DOORS, { axis = axis, a0 = a0, a1 = a1, c0 = c0, c1 = c1, swing = op.swing, double = op.double, w = w.name })
	return dm
end

-- kapisiz kemerli gecis: ahsap kasa + pervaz
local function buildArch(w, op)
	local axis = w.axis
	local c0, c1 = w.band[1], w.band[2]
	local a0, a1, y1 = op[1], op[2], op[4]
	local m = model("Arch", cur)
	local function bx(pa0, pa1, y0, yy1, pc0, pc1, col, mat)
		if axis == "x" then return B(m, CF(), pa0, pa1, y0, yy1, pc0, pc1, col, mat)
		else return B(m, CF(), pc0, pc1, y0, yy1, pa0, pa1, col, mat) end
	end
	bx(a0, a0 + JT, FH, y1 - JT, c0, c1, H.walnut, M.Wood)
	bx(a1 - JT, a1, FH, y1 - JT, c0, c1, H.walnut, M.Wood)
	bx(a0, a1, y1 - JT, y1, c0, c1, H.walnut, M.Wood)
	bx(a0, a0 + JT, 0, FH, c0, c1, H.walnut, M.Wood)
	bx(a1 - JT, a1, 0, FH, c0, c1, H.walnut, M.Wood)
	bx(a0 + JT, a1 - JT, 0, FH, c0, c1, H.stoneD, M.Marble)
	for _, s in ipairs({ { c0 - .06, c0 }, { c1, c1 + .06 } }) do
		bx(a0 - .25, a0, FH, y1, s[1], s[2], H.walnutD, M.Wood)
		bx(a1, a1 + .25, FH, y1, s[1], s[2], H.walnutD, M.Wood)
		bx(a0 - .25, a1 + .25, y1, y1 + .25, s[1], s[2], H.walnutD, M.Wood)
	end
	table.insert(DOORS, { axis = axis, a0 = a0, a1 = a1, c0 = c0, c1 = c1, swing = 1, arch = true, w = w.name })
end

-- =====================================================================================================
-- PENCERELER: ince siyah aluminyum kasa, buyuk camlar (kirilabilir), dikey kayitlar ~6 stud araliklarla
-- =====================================================================================================
local WINDOWS = {}
local function buildWindow(w, op)
	local axis = w.axis
	local c0, c1 = w.band[1], w.band[2]
	local cm = (c0 + c1) / 2
	local a0, a1, sill, head = op[1], op[2], op[3], op[4]
	local outLo = roomAtFace(axis, 1, c0, (a0 + a1) / 2) == nil
	local wm = model("Window", cur)
	local function bx(pa0, pa1, y0, y1, pc0, pc1, col, mat, o)
		if axis == "x" then return B(wm, CF(), pa0, pa1, y0, y1, pc0, pc1, col, mat, o)
		else return B(wm, CF(), pc0, pc1, y0, y1, pa0, pa1, col, mat, o) end
	end
	local fc, ft = H.black, .22
	-- ic yuzde pervaz bosluk icinde kalir: kasa disa yakin ince profil
	local k0, k1 = cm - .3, cm + .3
	-- bosluk ici kaplama (duvar kalinligi boyunca, kasa disinda)
	local rc, rm = (outLo and H.cream) or H.cream, M.Plaster
	local inA, inB = outLo and k1 or c0, outLo and c1 or k0
	local exA, exB = outLo and c0 or k1, outLo and k0 or c1
	for _, s in ipairs({ { inA, inB, H.ivory, M.Plaster }, { exA, exB, EXTC, EXTM } }) do
		bx(a0, a0 + .04, sill, head, s[1], s[2], s[3], s[4])
		bx(a1 - .04, a1, sill, head, s[1], s[2], s[3], s[4])
		bx(a0 + .04, a1 - .04, head - .04, head, s[1], s[2], s[3], s[4])
		if sill > .25 then bx(a0 + .04, a1 - .04, sill, sill + .04, s[1], s[2], s[3], s[4]) end
	end
	local f0 = (sill > .25) and (sill + .04) or sill
	-- kasa
	bx(a0 + .04, a1 - .04, f0, f0 + ft, k0, k1, fc, M.Metal)
	bx(a0 + .04, a1 - .04, head - .04 - ft, head - .04, k0, k1, fc, M.Metal)
	bx(a0 + .04, a0 + .04 + ft, f0 + ft, head - .04 - ft, k0, k1, fc, M.Metal)
	bx(a1 - .04 - ft, a1 - .04, f0 + ft, head - .04 - ft, k0, k1, fc, M.Metal)
	-- dikey kayitlar
	local L = (a1 - a0) - .08 - 2 * ft
	local n = math.max(1, math.floor(L / 6.5 + .5))
	local mw = .16
	local pw = (L - (n - 1) * mw) / n
	local gy0, gy1 = f0 + ft, head - .04 - ft
	-- uzun camlarda yatay kayit (cam boyu 13 studu gecmesin)
	local tr = nil
	if gy1 - gy0 > 13 then tr = (gy0 + gy1) / 2 end
	local gl = { tr = .62, ref = .12, name = "WindowGlass" }
	for j = 0, n - 1 do
		local pa = a0 + .04 + ft + j * (pw + mw)
		local pb = pa + pw
		if tr then
			bx(pa, pb, gy0, tr - .08, cm - .06, cm + .06, rgb(186, 206, 214), M.Glass, { tr = gl.tr, ref = gl.ref, name = gl.name })
			bx(pa, pb, tr - .08, tr + .08, k0 + .1, k1 - .1, fc, M.Metal)
			bx(pa, pb, tr + .08, gy1, cm - .06, cm + .06, rgb(186, 206, 214), M.Glass, { tr = gl.tr, ref = gl.ref, name = gl.name })
		else
			bx(pa, pb, gy0, gy1, cm - .06, cm + .06, rgb(186, 206, 214), M.Glass, { tr = gl.tr, ref = gl.ref, name = gl.name })
		end
		if j < n - 1 then bx(pb, pb + mw, gy0, gy1, k0 + .06, k1 - .06, fc, M.Metal) end
	end
	-- denizlikler (yalnizca yuksek parapetli pencerelerde)
	if sill > .25 then
		local iC0, iC1 = outLo and c1 or (c0 - .4), outLo and (c1 + .4) or c0
		local eC0, eC1 = outLo and (c0 - .35) or c1, outLo and c0 or (c1 + .35)
		bx(a0 - .2, a1 + .2, sill - .16, sill, iC0, iC1, H.marbleW, M.Marble)
		bx(a0 - .15, a1 + .15, sill - .2, sill, eC0, eC1, EXTD, M.Metal)
	end
	table.insert(WINDOWS, { axis = axis, a0 = a0, a1 = a1, sill = sill, head = head, c0 = c0, c1 = c1, outLo = outLo, w = w.name, tall = op.tall })
	return wm
end

-- =====================================================================================================
-- SURME CAM TERAS KAPISI: iki kanat ortadan ayrilip ic yuzde duvar onune kayar ("Slide" attribute)
-- =====================================================================================================
local function buildSlide(w, op)
	local axis = w.axis
	local c0, c1 = w.band[1], w.band[2]
	local cm = (c0 + c1) / 2
	local a0, a1, head = op[1], op[2], op[4]
	local inSide = (roomAtFace(axis, 2, c1, (a0 + a1) / 2) ~= nil) and 1 or -1 -- ic taraf c ekseninde hangi yonde
	local dm = model("SlidingDoor", cur)
	tag(dm, "TokiDoor")
	local function bx(par, pa0, pa1, y0, y1, pc0, pc1, col, mat, o)
		if axis == "x" then return B(par, CF(), pa0, pa1, y0, y1, pc0, pc1, col, mat, o)
		else return B(par, CF(), pc0, pc1, y0, y1, pa0, pa1, col, mat, o) end
	end
	local fc = H.black
	-- kasa (bosluk icinde)
	bx(dm, a0, a0 + .3, 0, head - .3, c0, c1, fc, M.Metal)
	bx(dm, a1 - .3, a1, 0, head - .3, c0, c1, fc, M.Metal)
	bx(dm, a0, a1, head - .3, head, c0, c1, fc, M.Metal)
	bx(dm, a0 + .3, a1 - .3, 0, FH, c0, c1, H.charcoal, M.Metal)
	bx(dm, a0 + .3, a1 - .3, FH, FH + .06, c0 + .2, c1 - .2, H.greyD, M.Metal)
	-- sabit dis cam (kasanin dis yarisinda yok: acik gecis) -> ic yuzde ray ve kanatlar
	local f = (inSide > 0) and c1 or c0                 -- ic duvar yuzu
	local t0, t1 = (inSide > 0) and f or (f - .5), (inSide > 0) and (f + .5) or f
	-- ust ray (duvar yuzune vidali, bosluk + iki yana uzanir)
	local W2 = (a1 - a0)
	bx(dm, a0 - W2 / 2 - .2, a1 + W2 / 2 + .2, head, head + .35, t0, t1, fc, M.Metal)
	-- kanatlar
	local lw = W2 / 2 + .15
	local lz0, lz1 = (inSide > 0) and (f + .08) or (f - .38), (inSide > 0) and (f + .38) or (f - .08)
	for i, sx in ipairs({ -1, 1 }) do
		local la0 = (sx < 0) and (a0 - .15) or ((a0 + a1) / 2)
		local la1 = la0 + lw
		if sx > 0 then la0, la1 = (a0 + a1) / 2, a1 + .15 end
		local lm = model("DoorLeaf", dm)
		local hpos = (axis == "x") and V((la0 + la1) / 2, 6, (lz0 + lz1) / 2) or V((lz0 + lz1) / 2, 6, (la0 + la1) / 2)
		local hp = mk(V(.1, .1, .1), CF(hpos), C.white, M.Metal, { nc = true, nq = true, tr = 1, name = "Hinge" }, lm)
		lm.PrimaryPart = hp
		local sv = sx * (lw - .45)
		lm:SetAttribute("Slide", (axis == "x") and V(sv, 0, 0) or V(0, 0, sv))
		local y0, y1 = FH + .08, head - .02
		local pf = .32
		bx(lm, la0, la1, y0, y0 + pf, lz0, lz1, fc, M.Metal)
		bx(lm, la0, la1, y1 - pf, y1, lz0, lz1, fc, M.Metal)
		bx(lm, la0, la0 + pf, y0 + pf, y1 - pf, lz0, lz1, fc, M.Metal)
		bx(lm, la1 - pf, la1, y0 + pf, y1 - pf, lz0, lz1, fc, M.Metal)
		local g = bx(lm, la0 + pf, la1 - pf, y0 + pf, y1 - pf, (lz0 + lz1) / 2 - .05, (lz0 + lz1) / 2 + .05, rgb(190, 210, 216), M.Glass,
			{ tr = .66, ref = .12, name = "DoorGlass" })
		g:SetAttribute("Unbreakable", true)
		-- dikey kulp (ortadaki kenar)
		local hx = (sx < 0) and (la1 - pf - .25) or (la0 + pf + .25)
		local hz0 = (inSide > 0) and lz1 or (lz0 - .12)
		local hz1 = (inSide > 0) and (lz1 + .12) or lz0
		bx(lm, hx - .06, hx + .06, 4.4, 7.6, hz0, hz1, H.charcoal, M.Metal)
	end
	local pp = (axis == "x") and V((a0 + a1) / 2, 4.2, cm) or V(cm, 4.2, (a0 + a1) / 2)
	mk(V(.3, .3, .3), CF(pp), C.white, M.Metal, { nc = true, nq = true, tr = 1, name = "DoorPrompt" }, dm)
	table.insert(DOORS, { axis = axis, a0 = a0, a1 = a1, c0 = c0, c1 = c1, swing = inSide, slide = true, w = w.name,
		track = { a0 - W2 / 2 - .2, a1 + W2 / 2 + .2, lz0, lz1 } })
	return dm
end

-- =====================================================================================================
-- INSA: doseme, cati, duvarlar, kapilar, pencereler, zemin kaplamalari, tavanlar
-- =====================================================================================================
zone("Structure")
-- kule ust dosemesi (iki blok: A bati, B dogu)
local TOWER = { { -49, -13, -20, 77 }, { -13, 63, -20, 91 } }
for i, t in ipairs(TOWER) do B(cur, CF(), t[1], t[2], -1.2, 0, t[3], t[4], H.stoneD, M.Concrete, { name = "Slab" }) end
-- catilar (oda + duvar disi kapsami)
local ROOFS = {
	{ -49, 0, -1, 41, SH },                 -- salon
	{ 0, 45, -1, 9, WH }, { 0, 37, 9, 27, WH }, { 0, 45, 27, 37, WH }, { 0, 37, 37, 55, WH },
	{ -1, 0, 41, 55, WH }, { -1, 45, 55, 64, WH }, { -13, 31, 64, 91, WH }, { 31, 45, 64, 65, WH },
	{ 5, 35, -13, -1, WH },
}
local function inRoof(x, z, y)
	for _, r in ipairs(ROOFS) do
		if x > r[1] and x < r[2] and z > r[3] and z < r[4] and math.abs(r[5] - y) < .01 then return true end
	end
	return false
end
for _, r in ipairs(ROOFS) do
	B(cur, CF(), r[1], r[2], r[5], r[5] + 1.2, r[3], r[4], H.stoneD, M.Concrete, { name = "Roof" })
end
-- cati kenarlari: disariya bakan kenarlarda parapet + koyu metal kornis (1 studluk ornekleme ile parcali)
local KORX, KORZ = {}, {}
local function roofEdges()
-- korniş bantlari: ic koselerde z yonlu bant, x yonlu bandin oldugu yerde kisaltilir
for _, q in ipairs(KORX) do B(cur, CF(), q[1], q[2], q[5], q[5] + 1.2, q[3], q[4], EXTD, M.Metal) end
for _, q in ipairs(KORZ) do
	local z0, z1 = q[3], q[4]
	for _, e in ipairs(KORX) do
		if math.abs(e[5] - q[5]) < 1.3 and e[1] < q[2] - 1e-3 and e[2] > q[1] + 1e-3 then
			if e[3] < z1 - 1e-3 and e[4] > z0 + 1e-3 then
				if (e[3] + e[4]) / 2 > (z0 + z1) / 2 then z1 = math.min(z1, e[3]) else z0 = math.max(z0, e[4]) end
			end
		end
	end
	if z1 - z0 > .05 then B(cur, CF(), q[1], q[2], q[5], q[5] + 1.2, z0, z1, EXTD, M.Metal) end
end
	for _, r in ipairs(ROOFS) do
		local y = r[5]
		local sides = {
			{ "x", r[3], -1, r[1], r[2] }, { "x", r[4], 1, r[1], r[2] },
			{ "z", r[1], -1, r[3], r[4] }, { "z", r[2], 1, r[3], r[4] },
		}
		for _, sd in ipairs(sides) do
			local ax, c, dir, a0, a1 = sd[1], sd[2], sd[3], sd[4], sd[5]
			local segs, cs = {}, nil
			local n = math.floor(a1 - a0 + .5)
			for i = 0, n - 1 do
				local m = a0 + i + .5
				local ox, oz
				if ax == "x" then ox, oz = m, c + dir * .5 else ox, oz = c + dir * .5, m end
				local outside = not inRoof(ox, oz, y) and not (y < SH - 1 and inRoof(ox, oz, SH))
					and not (ox > 14 and ox < 26 and oz > -20 and oz < -13)       -- kule cekirdegi
				if outside then
					if not cs then cs = a0 + i end
				elseif cs then table.insert(segs, { cs, a0 + i }); cs = nil end
			end
			if cs then table.insert(segs, { cs, a1 }) end
			for _, g in ipairs(segs) do
				local t = .6
				if ax == "z" then
					-- kose: x yonlu parapet koseyi aliyor; z yonlu parcayi t kadar kisalt
					if math.abs(g[1] - r[3]) < 1e-3 and not inRoof(c - dir * .5, r[3] - .5, y) then g = { g[1] + t, g[2] } end
					if math.abs(g[2] - r[4]) < 1e-3 and not inRoof(c - dir * .5, r[4] + .5, y) then g = { g[1], g[2] - t } end
				end
				local p0, p1 = (dir < 0) and c or (c - t), (dir < 0) and (c + t) or c
				local k0, k1 = (dir < 0) and (c - .3) or c, (dir < 0) and c or (c + .3)
				if ax == "x" then
					B(cur, CF(), g[1], g[2], y + 1.2, y + 3.0, p0, p1, EXTC, EXTM)
					table.insert(KORX, { g[1], g[2], k0, k1, y })
				else
					B(cur, CF(), p0, p1, y + 1.2, y + 3.0, g[1], g[2], EXTC, EXTM)
					table.insert(KORZ, { k0, k1, g[1], g[2], y })
				end
			end
		end
	end
end
roofEdges()

local WALL_BY = {}
for _, w in ipairs(WALLS) do
	zone("Wall_" .. w.name, MAP:FindFirstChild("Structure"))
	buildWall(w)
	WALL_BY[w.name] = w
	for _, op in ipairs(w.open or {}) do
		if op[5] == "win" then buildWindow(w, op) end
	end
end

zone("Doors")
for _, w in ipairs(WALLS) do
	for _, op in ipairs(w.open or {}) do
		if op[5] == "door" then buildDoor(w, op)
		elseif op[5] == "slide" then buildSlide(w, op)
		elseif op[5] == "arch" then buildArch(w, op) end
	end
end

zone("Floors")
for name, r in pairs(ROOMS) do
	B(cur, CF(), r[1], r[2], 0, FH, r[3], r[4], r.floor[1], r.floor[2], { name = "Floor_" .. name })
end
zone("Ceilings")
for name, r in pairs(ROOMS) do
	if name == "salon" then
		B(cur, CF(), r[1], r[2], SH - .4, SH, r[3], r[4], H.ceil, M.Plaster, { name = "Ceiling_salon" })
	else
		B(cur, CF(), r[1], r[2], CH, WH, r[3], r[4], H.ceil, M.Plaster, { name = "Ceiling_" .. name })
	end
end

-- =====================================================================================================
-- ASMA KAT (salon batisi, x -48..-32) + MERMER MERDIVEN (guney duvari boyunca, batiya yukselir)
-- Merdiven: duvar tarafi z = 0, acik (cam korkuluklu) taraf z = 6. Basamak altlari profile tam oturan dolaplar.
-- =====================================================================================================
zone("Mezzanine", MAP:FindFirstChild("Structure"))
local MZX = -32                         -- asma kat dogu kenari
local SW0, SW1 = 0, 6                   -- merdiven genisligi: duvar (0) .. acik yan (6)
B(cur, CF(), -48, MZX, CH, MZ, 0, 40, H.ceil, M.Plaster, { name = "MezzSlab" })
B(cur, CF(), -48, MZX, MZ, MF, 0, 40, H.oak, M.Planks, { name = "Floor_mezz" })
-- kenar kaplamasi (ceviz) - merdiven varis bolgesi haric
B(cur, CF(), MZX, MZX + .15, CH - .4, MF, SW1 + .12, 40, H.walnut, M.Wood)
B(cur, CF(), MZX, MZX + .15, CH - .46, CH - .4, SW1 + .12, 40, H.black, M.Metal)
do
	local g = B(cur, CF(), MZX - .12, MZX - .04, MF, MF + 3.6, SW1 + .12, 40, rgb(196, 214, 218), M.Glass, { tr = .7, ref = .1, name = "RailGlass" })
	g:SetAttribute("Unbreakable", true)
	B(cur, CF(), MZX - .3, MZX - .12, MF, MF + .35, SW1 + .12, 40, H.black, M.Metal)
	B(cur, CF(), MZX - .04, MZX, MF, MF + .35, SW1 + .12, 40, H.black, M.Metal)
	B(cur, CF(), MZX - .16, MZX, MF + 3.6, MF + 3.72, SW1 + .12, 40, H.walnut, M.Wood)
end

zone("Stairs", MAP:FindFirstChild("Structure"))
local STEP_N, RISE, TREAD = 13, 1.1, 2.0
local TT = .42
local STEPS = {}
for i = 1, STEP_N do
	local xa = MZX + (STEP_N - i) * TREAD
	local xb = xa + TREAD
	local top = FH + RISE * i
	STEPS[i] = { xa, xb, top }
	B(cur, CF(), xa, xb, top - TT, top, SW0, SW1, H.marbleW, M.Marble, { name = "Step" })
	B(cur, CF(), xb, xb + .04, top - .12, top - .04, SW0, SW1, H.brass, M.Metal)
	B(cur, CF(), xb - .4, xb - .3, top, top + .01, SW0 + .3, SW1 - .3, H.stoneD, M.Marble)
	B(cur, CF(), (xa + xb) / 2 - .22, (xa + xb) / 2 + .22, top - .36, top - .08, SW1, SW1 + .04, H.black, M.Metal)
end
B(cur, CF(), STEPS[1][1], STEPS[1][2], FH, STEPS[1][3] - TT, SW0, SW1, H.marbleK, M.Marble, { name = "StepPlinth" })
do
	local x1, y1 = STEPS[1][2], STEPS[1][3] - .6
	local x2 = MZX
	local y2 = y1 + (x1 - MZX) * RISE / TREAD
	local dx, dy = x2 - x1, y2 - y1
	local L = math.sqrt(dx * dx + dy * dy)
	local ang = math.atan2(dy, dx)
	local hgt = 3.9
	local ux, uy = dx / L, dy / L
	local nx, ny = -uy, ux
	if ny < 0 then nx, ny = -nx, -ny end
	local cx, cy = (x1 + x2) / 2 + nx * hgt / 2, (y1 + y2) / 2 + ny * hgt / 2
	local rot = ANG(0, 0, ang)
	local g = BR(cur, CF(), cx, cy, SW1 + .08, L, hgt, .08, rot, rgb(196, 214, 218), M.Glass, { tr = .7, ref = .1, name = "RailGlass" })
	g:SetAttribute("Unbreakable", true)
	local tx, ty = (x1 + x2) / 2 + nx * (hgt + .07), (y1 + y2) / 2 + ny * (hgt + .07)
	BR(cur, CF(), tx, ty, SW1 + .08, L, .14, .2, rot, H.walnut, M.Wood)
	-- duvar tarafi kupeste (noclip) + pirinc tasiyicilar
	local wy = 3.4
	local wcx, wcy = (x1 + x2) / 2, (y1 + y2) / 2 + .6 + wy
	BR(cur, CF(), wcx, wcy, SW0 + .45, L, .2, .2, rot, H.walnut, M.Wood, { nc = true, name = "WallRail" })
	for j = 1, 5 do
		local f = (j - .5) / 5
		local px, py = x1 + dx * f, y1 + .6 + dy * f + wy - .1
		B(cur, CF(), px - .05, px + .05, py - .35, py - .07, SW0, SW0 + .4, H.brass, M.Metal, { nc = true })
	end
end

-- merdiven alti dolaplari (kapaklar acik tarafa, kuzeye bakar)
zone("UnderStairs", MAP:FindFirstChild("Structure"))
local UZ1 = SW1 - .12                   -- kapak on yuzu
local HIDE_I = 9
do
	local m = model("UnderStairStorage", cur)
	local hm = model("HidingUnderStair", cur)
	local wd, dk = H.walnut, H.walnutD
	B(m, CF(), STEPS[HIDE_I - 1][1], STEPS[2][2], FH, FH + .3, SW0, UZ1 - .3, H.black, M.Metal)
	B(hm, CF(), MZX, STEPS[HIDE_I][2], FH, FH + .12, SW0, UZ1 - .3, H.black, M.Metal)
	local hx0, hx1 = MZX, STEPS[HIDE_I][2]
	B(hm, CF(), hx0, hx0 + .15, FH + .12, STEPS[STEP_N][3] - TT, SW0, UZ1 - .16, wd, M.Wood)
	B(hm, CF(), hx1 - .15, hx1, FH + .12, STEPS[HIDE_I][3] - TT, SW0, UZ1 - .16, wd, M.Wood)
	B(hm, CF(), hx0 + .15, hx1 - .15, FH + .12, FH + .24, SW0, UZ1 - .16, wd, M.Wood)
	for i = HIDE_I, STEP_N do
		local xa, xb, top = STEPS[i][1], STEPS[i][2], STEPS[i][3]
		local x0 = math.max(xa, hx0 + .15)
		local x1 = math.min(xb, hx1 - .15)
		B(hm, CF(), x0, x1, top - TT - .15, top - TT, SW0, UZ1 - .16, wd, M.Wood)
		B(hm, CF(), x0, x1, FH + .24, top - TT - .15, SW0, SW0 + .1, dk, M.Wood)
		B(hm, CF(), xa + .02, xb - .02, FH + .14, top - TT - .03, UZ1 - .16, UZ1, wd, M.Wood, { nc = true, name = "HideDoor" })
		B(hm, CF(), xa + .3, xb - .3, top - TT - .25, top - TT - .2, UZ1, UZ1 + .02, dk, M.Wood, { nc = true })
	end
	for i = HIDE_I + 1, STEP_N do
		local xb, top = STEPS[i][2], STEPS[i][3]
		B(hm, CF(), xb - .15, xb, STEPS[i - 1][3], top - TT - .15, SW0 + .1, UZ1 - .16, dk, M.Wood)
	end
	local mz = (SW0 + UZ1) / 2 - .6
	B(hm, CF(), hx0 + .15, hx1 - .15, 7.55, 7.65, mz - .05, mz + .05, C.chrome, M.Metal)
	for i, c in ipairs({ H.navy, H.taupe, H.charcoal, H.clay }) do
		local x = hx0 + .8 + (i - 1) * 2.0
		B(hm, CF(), x, x + .5, 7.35, 7.45, mz - .3, mz + .3, C.alu, M.Metal, { nc = true })
		B(hm, CF(), x - .05, x + .55, 4.6, 7.35, mz - .4, mz + .4, c, M.Fabric, { nc = true })
	end
	for i = 2, HIDE_I - 1 do
		local xa, xb, top = STEPS[i][1], STEPS[i][2], STEPS[i][3]
		local ytop = top - TT
		B(m, CF(), xa, xb, FH + .3, ytop, SW0, UZ1 - .16, dk, M.Wood)
		B(m, CF(), xa + .02, xb - .02, FH + .32, ytop - .03, UZ1 - .16, UZ1, wd, M.Wood)
		B(m, CF(), xa + .3, xb - .3, ytop - .25, ytop - .2, UZ1, UZ1 + .02, dk, M.Wood)
		if ytop - FH > 2.4 then
			B(m, CF(), (xa + xb) / 2 - .02, (xa + xb) / 2 + .02, FH + .6, ytop - .45, UZ1, UZ1 + .02, dk, M.Wood)
		end
	end
	for i = 2, STEP_N do
		local xa, xb, top = STEPS[i][1], STEPS[i][2], STEPS[i][3]
		local l = B(cur, CF(), xa + .1, xb - .1, top - TT - .03, top - TT, UZ1 + .03, SW1 - .01, H.glow, M.Neon, { name = "StepLED" })
		if i == 5 or i == 11 then addLight(l, Enum.NormalId.Bottom, 12, .6, H.glow, 110) end
	end
end

-- =====================================================================================================
-- DETAYLAR: isik yardimcisi, supurgelikler, gizli LED'li asma tavan bantlari (cove), spotlar,
-- teras dosemesi + cam korkuluk, dis bariyerler
-- =====================================================================================================
-- ------------------------------------------------------------------------------------ supurgelikler
zone("Skirting", MAP:FindFirstChild("Structure"))
local SK_H, SK_T = .5, .08
local SKIRT_CUT = {
	{ "salon", "S", MZX, STEPS[1][2] },          -- merdiven + merdiven alti dolaplar
	{ "salon", "E", 27.9, 39.1 },                -- TV duvari
	{ "kitchen", "W", 9.4, 26.6 },               -- mutfak dolap dizisi
	{ "kitchen", "N", 12.0, 24.6 },              -- mutfak kuzey tezgahi
	{ "antre", "S", 20 - 3.1, 20 + 3.1 },        -- giris kapisi kasasi
}
local function pointInRoom(x, z)
	for _, r in pairs(ROOMS) do if x > r[1] and x < r[2] and z > r[3] and z < r[4] then return true end end
	return false
end
local function skirtRoom(name, r, y)
	y = y or FH
	local sides = {
		S = { axis = "x", c = r[3], a0 = r[1], a1 = r[2], dir = 1 },
		N = { axis = "x", c = r[4], a0 = r[1], a1 = r[2], dir = -1 },
		W = { axis = "z", c = r[1], a0 = r[3], a1 = r[4], dir = 1 },
		E = { axis = "z", c = r[2], a0 = r[3], a1 = r[4], dir = -1 },
	}
	for key, s in pairs(sides) do
		local segs = { { s.a0, s.a1 } }
		local function cut(c0, c1)
			local out = {}
			for _, g in ipairs(segs) do
				if c1 <= g[1] or c0 >= g[2] then table.insert(out, g)
				else
					if c0 > g[1] then table.insert(out, { g[1], c0 }) end
					if c1 < g[2] then table.insert(out, { c1, g[2] }) end
				end
			end
			segs = out
		end
		-- duvarsiz (komsu odaya acik) kisimlar
		local n = math.floor(s.a1 - s.a0 + .5)
		for i = 0, n - 1 do
			local m = s.a0 + i + .5
			local ox, oz
			if s.axis == "x" then ox, oz = m, s.c - s.dir * .5 else ox, oz = s.c - s.dir * .5, m end
			if pointInRoom(ox, oz) then cut(s.a0 + i, s.a0 + i + 1) end
		end
		for _, d in ipairs(DOORS) do
			if d.axis == s.axis and (math.abs(d.c0 - s.c) < 1e-3 or math.abs(d.c1 - s.c) < 1e-3) then
				cut(d.a0 - (d.slide and 0 or .25), d.a1 + (d.slide and 0 or .25))
			end
		end
		for _, wn in ipairs(WINDOWS) do
			if wn.axis == s.axis and wn.sill < .25 and (math.abs(wn.c0 - s.c) < 1e-3 or math.abs(wn.c1 - s.c) < 1e-3) then cut(wn.a0, wn.a1) end
		end
		for _, k2 in ipairs(SKIRT_CUT) do if k2[1] == name and k2[2] == key then cut(k2[3], k2[4]) end end
		for _, g in ipairs(segs) do
			local a, b2 = g[1], g[2]
			if s.axis == "z" then
				if math.abs(a - s.a0) < 1e-3 then a = a + SK_T end
				if math.abs(b2 - s.a1) < 1e-3 then b2 = b2 - SK_T end
			end
			if b2 - a > .1 then
				local c0, c1 = s.c, s.c + s.dir * SK_T
				if c1 < c0 then c0, c1 = c1, c0 end
				if s.axis == "x" then B(cur, CF(), a, b2, y, y + SK_H, c0, c1, H.ivory, M.Wood)
				else B(cur, CF(), c0, c1, y, y + SK_H, a, b2, H.ivory, M.Wood) end
			end
		end
	end
end
for name, r in pairs(ROOMS) do
	if name ~= "bath" then skirtRoom(name, r) end
end
do
	local y = MF
	B(cur, CF(), -48, MZX - .3, y, y + SK_H, 0, SK_T, H.ivory, M.Wood)
	B(cur, CF(), -48, -48 + SK_T, y, y + SK_H, SK_T, 40 - SK_T, H.ivory, M.Wood)
	B(cur, CF(), -33.4, MZX - .3, y, y + SK_H, 40 - SK_T, 40, H.ivory, M.Wood)
end

-- ------------------------------------------------------------------------------------ asma tavan bantlari (cove) + spotlar
zone("Coves", MAP:FindFirstChild("Structure"))
local function cove(x0, x1, z0, z1, ytop, dep, wd, lights)
	local yb = ytop - dep
	local col = H.ceil
	B(cur, CF(), x0, x1, yb, ytop, z0, z0 + wd, col, M.Plaster)
	B(cur, CF(), x0, x1, yb, ytop, z1 - wd, z1, col, M.Plaster)
	B(cur, CF(), x0, x0 + wd, yb, ytop, z0 + wd, z1 - wd, col, M.Plaster)
	B(cur, CF(), x1 - wd, x1, yb, ytop, z0 + wd, z1 - wd, col, M.Plaster)
	local ix0, ix1, iz0, iz1 = x0 + wd, x1 - wd, z0 + wd, z1 - wd
	local lp, lt = .35, .2
	local strips = {}
	B(cur, CF(), ix0, ix1, yb, yb + lt, iz0, iz0 + lp, col, M.Plaster)
	table.insert(strips, B(cur, CF(), ix0, ix1, yb + lt, yb + lt + .05, iz0, iz0 + lp - .05, H.glow, M.Neon, { name = "CoveLED" }))
	B(cur, CF(), ix0, ix1, yb, yb + lt, iz1 - lp, iz1, col, M.Plaster)
	table.insert(strips, B(cur, CF(), ix0, ix1, yb + lt, yb + lt + .05, iz1 - lp + .05, iz1, H.glow, M.Neon, { name = "CoveLED" }))
	B(cur, CF(), ix0, ix0 + lp, yb, yb + lt, iz0 + lp, iz1 - lp, col, M.Plaster)
	table.insert(strips, B(cur, CF(), ix0, ix0 + lp - .05, yb + lt, yb + lt + .05, iz0 + lp, iz1 - lp, H.glow, M.Neon, { name = "CoveLED" }))
	B(cur, CF(), ix1 - lp, ix1, yb, yb + lt, iz0 + lp, iz1 - lp, col, M.Plaster)
	table.insert(strips, B(cur, CF(), ix1 - lp + .05, ix1, yb + lt, yb + lt + .05, iz0 + lp, iz1 - lp, H.glow, M.Neon, { name = "CoveLED" }))
	for i = 1, math.min(lights or 0, #strips) do addLight(strips[i], Enum.NormalId.Top, 16, .9, H.glow, 160) end
	return yb
end
-- kare gomme spot (yuvarlak degil)
local function spot(x, z, y, light, range, bright)
	B(cur, CF(), x - .45, x + .45, y - .05, y, z - .45, z + .45, H.black, M.Metal)
	local d = B(cur, CF(), x - .3, x + .3, y - .08, y - .05, z - .3, z + .3, H.glowC, M.Neon, { name = "Downlight" })
	if light then addLight(d, nil, range or 16, bright or .7, H.glowC) end
	return d
end
local function lineSlot(x0, x1, z0, z1, y)
	B(cur, CF(), x0, x1, y - .12, y, z0, z1, H.black, M.Metal)
	return B(cur, CF(), x0 + .06, x1 - .06, y - .16, y - .12, z0 + .06, z1 - .06, H.glowC, M.Neon, { name = "LightSlot" })
end
-- salon: 30 stud tavan bandi + asma kat alti spotlar
cove(-48, -1, 0, 40, SH - .4, 1.2, 3, 2)
for _, p in ipairs({ { -44, 10 }, { -36, 10 }, { -44, 30 }, { -36, 30 } }) do
	spot(p[1], p[2], CH, p[2] == 30, 18, .7)
end
-- mutfak
cove(9, 36, 9, 27, CH, 1.2, 2.4, 1)
spot(22, 18, CH, true, 20, .7)
spot(30, 14, CH, false)
-- koridor: E sekli boyunca lineer yariklar
do
	local slots = {
		{ 2, 10, 3.7, 4.3 }, { 16, 24, 3.7, 4.3 }, { 32, 40, 3.7, 4.3 },
		{ 3.7, 4.3, 12, 20 }, { 2, 10, 31.7, 32.3 }, { 16, 24, 31.7, 32.3 }, { 32, 40, 31.7, 32.3 },
		{ 3.7, 4.3, 40, 48 }, { 2, 10, 59.7, 60.3 }, { 16, 24, 59.7, 60.3 }, { 32, 40, 59.7, 60.3 },
	}
	for i, sl in ipairs(slots) do
		local d = lineSlot(sl[1], sl[2], sl[3], sl[4], CH)
		if i % 3 == 2 then addLight(d, Enum.NormalId.Bottom, 16, .8, H.glowC, 120) end
	end
end
-- buyuk yatak odasi
cove(-12, 30, 65, 90, CH, 1.2, 2.6, 2)
spot(8, 78, CH, true, 18, .6)
-- kucuk yatak odasi
cove(23, 36, 37, 55, CH, 1.0, 2.0, 1)
spot(29.5, 46, CH, true, 16, .6)
-- antre
cove(6, 34, -12, -1, CH, 1.0, 2.0, 1)
spot(20, -6.5, CH, true, 16, .6)
-- banyo: duz tavan, kare spotlar + havalandirma izgarasi
spot(15.5, 41, CH, true, 16, .6)
spot(12, 50, CH, false)
spot(18.5, 51, CH, true, 14, .5)
B(cur, CF(), 16.6, 20.6, CH - .06, CH, 48.6, 49.6, H.greyL, M.Metal)
for i = 0, 5 do B(cur, CF(), 16.8 + i * .62, 17.1 + i * .62, CH - .1, CH - .06, 48.7, 49.5, H.greyD, M.Metal) end

-- ------------------------------------------------------------------------------------ TERAS (kuzeybati)
zone("Terrace")
local TERR = { { -48.4, -13, 41, 76.4 }, { -13, -1, 41, 64 } }
do
	for ti, t in ipairs(TERR) do
		local z = t[3]
		local i = 0
		while z + .94 <= t[4] + 1e-6 do
			local zb = z + .94
			B(cur, CF(), t[1], t[2], 0, FH, z, zb, (i % 3 == 0) and rgb(146, 108, 78) or ((i % 3 == 1) and H.deck or rgb(158, 118, 86)), M.Planks, { name = "Floor_terrace" })
			if zb + .06 <= t[4] + 1e-6 then B(cur, CF(), t[1], t[2], 0, FH - .05, zb, zb + .06, rgb(56, 42, 32), M.Wood) end
			z = zb + .06
			i = i + 1
		end
		if t[4] - z > 1e-3 then B(cur, CF(), t[1], t[2], 0, FH, z, t[4], H.deck, M.Planks, { name = "Floor_terrace" }) end
	end
	-- bati kenari + kuzey kenari: beton bordur, cam korkuluk, siyah kupeste ve dikmeler
	local gc = rgb(196, 214, 218)
	B(cur, CF(), -49, -48.4, 0, 1.4, 41, 76.4, EXTC, EXTM)
	B(cur, CF(), -49, -13, 0, 1.4, 76.4, 77, EXTC, EXTM)
	local g1 = B(cur, CF(), -48.74, -48.66, 1.4, 4.6, 41, 76.4, gc, M.Glass, { tr = .72, ref = .1, name = "RailGlass" })
	local g2 = B(cur, CF(), -48.4, -13, 1.4, 4.6, 76.66, 76.74, gc, M.Glass, { tr = .72, ref = .1, name = "RailGlass" })
	g1:SetAttribute("Unbreakable", true); g2:SetAttribute("Unbreakable", true)
	B(cur, CF(), -49, -48.4, 4.6, 4.78, 41, 76.4, H.rail, M.Metal)
	B(cur, CF(), -49, -13, 4.6, 4.78, 76.4, 77, H.rail, M.Metal)
	for _, z in ipairs({ 50, 59, 68 }) do B(cur, CF(), -48.66, -48.54, 1.4, 4.6, z - .12, z + .12, H.rail, M.Metal) end
	for _, x in ipairs({ -40, -31, -22 }) do B(cur, CF(), x - .12, x + .12, 1.4, 4.6, 76.54, 76.66, H.rail, M.Metal) end
end

-- ------------------------------------------------------------------------------------ DIS SERVIS ALANI (yalnizca cam kirilarak cikilir)
zone("OuterArea")
local CORE = { 14, 26, -20, -13 }
local OUT_PAR = { { -49, 14, -20, -19 }, { 26, 63, -20, -19 }, { 62, 63, -19, 91 }, { 31, 62, 90, 91 }, { -49, -48, -19, -1 } }
local WALKS = { { 45, 49, -1, 65 }, { 37, 45, 9, 27 }, { 37, 45, 37, 55 }, { 31, 35, 65, 90 }, { 45, 62, 65, 69 }, { -48, 14, -19, -15 }, { 26, 62, -19, -15 }, { 35, 45, -15, -1 } }
do
	-- izgara maskesi: kule ustu - (bina + teras + kule cekirdegi + parapet)
	local X0, X1, Z0, Z1 = -49, 63, -20, 91
	local W, Hh = X1 - X0, Z1 - Z0
	local mask = {}
	local function rectIn(list, x, z)
		for _, r in ipairs(list) do if x > r[1] and x < r[2] and z > r[3] and z < r[4] then return true end end
		return false
	end
	local TERR_FULL = { { -49, -13, 41, 77 }, { -13, -1, 41, 64 } }
	for i = 0, W - 1 do
		mask[i] = {}
		for j = 0, Hh - 1 do
			local x, z = X0 + i + .5, Z0 + j + .5
			local inTower = rectIn(TOWER, x, z)
			local v = inTower and not rectIn(ROOFS, x, z) and not rectIn(TERR_FULL, x, z) and not rectIn({ CORE }, x, z) and not rectIn(OUT_PAR, x, z)
			if v then mask[i][j] = rectIn(WALKS, x, z) and 2 or 1 else mask[i][j] = 0 end
		end
	end
	-- acgozlu dikdortgen birlestirme
	local used = {}
	for i = 0, W - 1 do used[i] = {} end
	for j = 0, Hh - 1 do
		for i = 0, W - 1 do
			local t = mask[i][j]
			if t > 0 and not used[i][j] then
				local w = 1
				while i + w < W and mask[i + w][j] == t and not used[i + w][j] do w = w + 1 end
				local h = 1
				local ok = true
				while ok and j + h < Hh do
					for q = 0, w - 1 do if mask[i + q][j + h] ~= t or used[i + q][j + h] then ok = false break end end
					if ok then h = h + 1 end
				end
				for q = 0, w - 1 do for r = 0, h - 1 do used[i + q][j + r] = true end end
				local x0, x1, z0, z1 = X0 + i, X0 + i + w, Z0 + j, Z0 + j + h
				if t == 1 then
					B(cur, CF(), x0, x1, 0, FH, z0, z1, rgb(146, 142, 134), M.Pebble, { name = "Floor_outer" })
				else
					-- beton karo yuruyus yolu: koyu derz taban + 2x2 karolar
					B(cur, CF(), x0, x1, 0, FH - .04, z0, z1, rgb(70, 70, 72), M.Concrete, { name = "Floor_outer" })
					for gx = x0, x1 - 1, 2 do
						for gz = z0, z1 - 1, 2 do
							local ex, ez = math.min(gx + 2, x1), math.min(gz + 2, z1)
							B(cur, CF(), gx + .03, ex - .03, FH - .04, FH, gz + .03, ez - .03, ((gx + gz) % 4 == 0) and rgb(186, 182, 174) or rgb(172, 168, 160), M.Pavement)
						end
					end
				end
			end
		end
	end
	-- parapetler (1.0 kalin, 4.2 yuksek) + metal kupeste + ust korkuluk
	for _, r in ipairs(OUT_PAR) do
		B(cur, CF(), r[1], r[2], 0, 4.2, r[3], r[4], EXTC, EXTM)
		B(cur, CF(), r[1], r[2], 4.2, 4.35, r[3], r[4], EXTD, M.Metal)
	end
	-- kule cekirdegi (merdiven / asansor): antrenin guneyinde, giris kapisi buraya acilir
	local cm = model("StairCore", cur)
	B(cm, CF(), CORE[1], CORE[2], 0, 24, CORE[3], CORE[4], EXTC, EXTM)
	B(cm, CF(), CORE[1] - .3, CORE[2] + .3, 24, 25.2, CORE[3], CORE[4] + .3, EXTD, M.Metal)
	for _, x in ipairs({ 16.5, 21.5 }) do
		B(cm, CF(), x, x + 2, 15, 21, CORE[3] - .1, CORE[3], EXTD, M.Metal)
		B(cm, CF(), x + .15, x + 1.85, 15.15, 20.85, CORE[3] - .15, CORE[3] - .1, C.winDark, M.Metal, { ref = .2 })
	end
end

-- ------------------------------------------------------------------------------------ DIS BARIYERLER + CATI KAPAKLARI
local BAR = Instance.new("Folder")
BAR.Name = "Barriers"
BAR.Parent = MAP
local function barrier(x0, x1, y0, y1, z0, z1, name)
	local p = B(BAR, CF(), x0, x1, y0, y1, z0, z1, C.white, M.Metal, { tr = 1, nq = true, noshadow = true, name = name or "Barrier" })
	p.CanTouch = false
	return p
end
barrier(-52, 66, -2, 42, -23, -20.05, "Barrier_S")
barrier(63.05, 66, -2, 42, -20.05, 94, "Barrier_E")
barrier(-16, 63.05, -2, 42, 91.05, 94, "Barrier_N")
barrier(-16, -13.05, -2, 42, 77.05, 91.05, "Barrier_NW")
barrier(-52, -13.05, -2, 42, 77.05, 80, "Barrier_TerraceN")
barrier(-52, -49.05, -2, 42, -20.05, 77.05, "Barrier_W")
-- catilarin ustu: kimse catiya cikamasin
for i, r in ipairs(ROOFS) do barrier(r[1], r[2], r[5] + 1.3, 42, r[3], r[4], "Barrier_RoofLid") end
barrier(CORE[1] - .3, CORE[2] + .3, 25.3, 42, CORE[3], CORE[4] + .3, "Barrier_CoreLid")


-- =====================================================================================================
-- OBJE KUTUPHANESI (her obje >= 20 parca; parcalar yalnizca yuzeyden temas eder)
-- Yerel cerceve: y = 0 objenin oturdugu yuzey, objeler -Z yonune bakar (on yuzu -Z).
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
	local NP = { { 1, 0, .45 }, { 1, 1, .85 }, { 3, 0, .95 }, { 3, 1, .4 } }
	for i = 1, 4 do
		local base = -w + .1 + NP[i][1] * (seg + .06)
		local x = base + NP[i][2] * (seg - .45)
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
	k.b(.75, .77, 2.3, 2.5, -.38, -.22, C.lgray, M.Metal)
	k.cy("y", .89, 2.0, -.3, .75, .24, C.white, M.Metal, { tr = .2 })
	k.cy("y", .89, 1.92, -.3, .08, .26, C.lgray, M.Metal)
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
	local col = o.col or C.slate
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
	local col = o.col or C.navyP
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
	local k = kit("Bookshelf", cf, par, false, o.s or .85)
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
	k.b(-W, W, .3, 3.8, -1.5, -1.35, C.slate, M.Metal)
	local n = 24
	for i = 0, n - 1 do
		local x = -W + .15 + i * .5
		k.b(x, x + .2, .3, 3.8, -1.6, -1.5, (i % 2 == 0) and C.oakP or C.ashW, M.Wood)
	end
	k.b(-W, -W + .15, 0, 3.8, -1.35, 1.6, C.slate, M.Metal)
	k.b(W - .15, W, 0, 3.8, -1.35, 1.6, C.slate, M.Metal)
	k.b(-W + .15, W - .15, 2.85, 3, -1.35, 1.6, C.frost, M.Wood)
	k.b(-W - .1, W + .1, 3.8, 3.95, -1.75, -1.0, C.frost, M.Marble)
	k.b(-W + .1, W - .1, 3.76, 3.8, -1.72, -1.62, C.white, M.Neon)
	for _, s in ipairs({ -1, 1 }) do
		local x0, x1 = (s < 0) and -W + .15 or 4.2, (s < 0) and -4.2 or W - .15
		k.b(x0, x1, 0, 2.85, -1.35, 1.4, C.slate, M.Metal)
		k.b(x0 + .05, x1 - .05, .4, 2.75, 1.4, 1.45, C.oakP, M.Wood)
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
	local col = o.col or C.slate
	for _, x in ipairs({ -2.8, 2.65 }) do
		for _, z in ipairs({ -.75, .6 }) do k.b(x, x + .15, 0, .6, z, z + .15, C.brass, M.Metal) end
	end
	k.b(-3, 3, .6, 2.9, -.9, .9, col, M.Wood)
	k.b(-3.05, 3.05, 2.9, 3, -.95, .95, o.top or C.oakP, M.Wood)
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
	local col = o.col or C.denim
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
-- v2 OBJELERI (oncekilerin yerine gecenler + yeniler). Tum renkler soluk / soguk tonlarda.
-- =====================================================================================================
-- duz plaka, kenar koseleri pahli (cf'nin XY duzleminde; kalinlik z0..z1). k = kit
local function plateCH(k, x0, x1, y0, y1, z0, z1, c, col, mat, o)
	c = math.min(c, (x1 - x0) / 2 - .002, (y1 - y0) / 2 - .002)
	k.b(x0 + c, x1 - c, y0, y1, z0, z1, col, mat, o)
	k.b(x0, x0 + c, y0 + c, y1 - c, z0, z1, col, mat, o)
	k.b(x1 - c, x1, y0 + c, y1 - c, z0, z1, col, mat, o)
	k.tri(x0 + c, y0 + c, -c, -c, z0, z1, col, mat, o)
	k.tri(x1 - c, y0 + c, c, -c, z0, z1, col, mat, o)
	k.tri(x0 + c, y1 - c, -c, c, z0, z1, col, mat, o)
	k.tri(x1 - c, y1 - c, c, c, z0, z1, col, mat, o)
end

-- ---------------------------------------------------------------------------------------- calisma masasi (v2)
-- yarim genislik o.w (vars. 2.8), derinlik 3.6, yukseklik 3; kullanici -Z tarafinda oturur
function OBJ.Desk(cf, par, o)
	o = o or {}
	local k = kit("Desk", cf, par)
	local W = o.w or 2.8
	local top, edge, fr = o.top or C.frost, o.edge or C.slate, o.frame or C.slate
	k.b(-W, W, 2.85, 3, -1.8, 1.8, top, M.Wood)
	k.b(-W - .06, W + .06, 2.85, 3, -1.86, -1.8, edge, M.Wood)
	k.b(-W - .06, W + .06, 2.85, 3, 1.8, 1.86, edge, M.Wood)
	k.b(-W - .06, -W, 2.85, 3, -1.8, 1.8, edge, M.Wood)
	k.b(W, W + .06, 2.85, 3, -1.8, 1.8, edge, M.Wood)
	for _, s in ipairs({ -1, 1 }) do
		local x0, x1 = (s < 0) and (-W + .15) or (W - .45), (s < 0) and (-W + .45) or (W - .15)
		k.b(x0, x1, 2.75, 2.85, -1.6, 1.6, fr, M.Metal)
		k.b(x0, x1, .14, 2.75, -.15, .15, fr, M.Metal)
		k.b(x0, x1, .04, .14, -1.6, 1.6, fr, M.Metal)
		k.cy("y", (x0 + x1) / 2, 0, -1.45, .04, .16, C.black, M.Rubber)
		k.cy("y", (x0 + x1) / 2, 0, 1.45, .04, .16, C.black, M.Rubber)
	end
	k.b(-W + .45, W - .45, 2.65, 2.85, .9, 1.2, fr, M.Metal)
	k.b(-W + 1.3, -W + 1.5, 2.45, 2.65, 1.2, 1.25, fr, M.Metal)
	k.b(W - 1.5, W - 1.3, 2.45, 2.65, 1.2, 1.25, fr, M.Metal)
	k.b(-W + .6, W - .6, 1.2, 2.65, 1.25, 1.33, o.panel or C.denim, M.Fabric)
	k.b(-W + 1, W - 1, 2.45, 2.55, .3, .85, C.deep, M.Metal)
	k.b(-W + 1, W - 1, 2.55, 2.75, .3, .35, C.deep, M.Metal)
	k.b(-W + 1, W - 1, 2.55, 2.75, .8, .85, C.deep, M.Metal)
	k.b(-W + .95, -W + 1.05, 2.75, 2.85, .3, .85, C.deep, M.Metal)
	k.b(W - 1.05, W - .95, 2.75, 2.85, .3, .85, C.deep, M.Metal)
	if o.pedestal ~= false then
		local px0, px1, pz0, pz1 = -W + .55, -W + 2.05, -1.3, 1.1
		local pc = (px0 + px1) / 2
		k.b(px0, px1, .25, 2.4, pz0, pz1, o.ped or C.coolGray, M.Metal)
		for _, c in ipairs({ { px0 + .2, pz0 + .2 }, { px1 - .2, pz0 + .2 }, { px0 + .2, pz1 - .2 }, { px1 - .2, pz1 - .2 } }) do
			k.b(c[1] - .08, c[1] + .08, .2, .25, c[2] - .08, c[2] + .08, C.dark, M.Metal)
			k.cy("x", c[1] - .05, .1, c[2], .1, .2, C.black, M.Rubber)
		end
		for _, r in ipairs({ { .3, 1.2 }, { 1.25, 1.85 }, { 1.9, 2.35 } }) do
			k.b(px0 + .05, px1 - .05, r[1], r[2], pz0 - .06, pz0, o.ped or C.coolGray, M.Metal)
			local hy = r[2] - .18
			k.b(pc - .35, pc - .25, hy - .04, hy + .04, pz0 - .12, pz0 - .06, C.chrome, M.Metal)
			k.b(pc + .25, pc + .35, hy - .04, hy + .04, pz0 - .12, pz0 - .06, C.chrome, M.Metal)
			k.b(pc - .35, pc + .35, hy - .04, hy + .04, pz0 - .18, pz0 - .12, C.chrome, M.Metal)
		end
		k.cy("z", px1 - .25, 2.2, pz0 - .09, .03, .1, C.chrome, M.Metal)
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- monitor (duvar kagidi; simge yok)
local WALLP = {
	{ rgb(150, 176, 200), rgb(176, 198, 214), rgb(204, 214, 220), rgb(120, 140, 150), rgb(86, 104, 112) },
	{ rgb(110, 130, 160), rgb(140, 156, 180), rgb(180, 186, 200), rgb(96, 112, 120), rgb(70, 82, 90) },
	{ rgb(170, 186, 190), rgb(196, 206, 206), rgb(214, 216, 210), rgb(130, 150, 140), rgb(96, 116, 108) },
	{ rgb(60, 72, 96), rgb(84, 96, 124), rgb(120, 128, 150), rgb(70, 80, 96), rgb(46, 54, 66) },
}
function OBJ.Monitor(cf, par, o)
	o = o or {}
	local k = kit("Monitor", cf, par, true)
	local wp = WALLP[o.theme or 1]
	local hc = o.col or C.deep
	k.b(-.6, .6, 0, .06, -.15, .55, hc, M.Metal)
	k.b(-.12, .12, .06, 1.3, .3, .42, C.alu, M.Metal)
	k.b(-.9, .9, .9, 2.05, .06, .3, hc, M.Metal)
	for i = 0, 3 do k.b(-.6 + i * .32, -.4 + i * .32, 1.75, 1.85, .3, .31, C.black, M.Metal) end
	k.b(-1.22, 1.22, .78, 2.17, -.04, .06, wp[5], M.Neon, { name = "Screen" })
	k.b(-1.3, 1.3, 2.17, 2.25, -.05, .06, hc, M.Metal)
	k.b(-1.3, 1.3, .7, .78, -.05, .06, hc, M.Metal)
	k.b(-1.3, -1.22, .78, 2.17, -.05, .06, hc, M.Metal)
	k.b(1.22, 1.3, .78, 2.17, -.05, .06, hc, M.Metal)
	k.b(1.1, 1.16, .72, .76, -.06, -.05, C.paleBlue, M.Neon)
	for i = 0, 2 do k.b(.7 + i * .12, .78 + i * .12, .67, .7, -.02, .04, C.black, M.Metal) end
	-- yumusak gecisli duvar kagidi (gokyuzu -> ufuk -> tepe)
	local ys = { 2.17, 1.85, 1.55, 1.3, 1.1, .78 }
	for i = 1, 4 do k.b(-1.22, 1.22, ys[i + 1], ys[i], -.05, -.04, wp[i], M.Neon) end
	return k.m
end

-- ---------------------------------------------------------------------------------------- ofis koltugu (v2, gercekci)
function OBJ.Chair(cf, par, o)
	o = o or {}
	local exec = o.exec
	local k = kit(exec and "ExecChair" or "OfficeChair", cf, par)
	local fab = o.col or C.denim
	local smat = exec and M.Leather or M.Fabric
	local base = exec and C.chrome or C.deep
	local shell = exec and C.deep or C.slate
	-- yildiz ayak + ikiz tekerler
	k.cy("y", 0, .28, 0, .2, .55, base, M.Metal)
	for i = 0, 4 do
		local a = i * 2 * PI / 5
		local sa, ca = math.sin(a), math.cos(a)
		local r0, r1 = .36, 1.2
		k.br(sa * (r0 + r1) / 2, .37, ca * (r0 + r1) / 2, .16, .1, r1 - r0, ANG(0, a, 0), base, M.Metal)
		k.br(sa * 1.27, .36, ca * 1.27, .14, .12, .14, ANG(0, a, 0), C.black, M.Rubber)
		k.br(sa * 1.27, .26, ca * 1.27, .1, .08, .1, ANG(0, a, 0), C.dark, M.Metal)
		for _, t in ipairs({ -1, 1 }) do
			local tx, tz = ca * t * .045, -sa * t * .045
			k.br(sa * 1.27 + tx, .11, ca * 1.27 + tz, .07, .22, .22, ANG(0, a, 0), C.black, M.Rubber, { shape = "Cyl" })
		end
	end
	-- gaz pistonu (teleskopik kilif)
	local gy = .48
	for i, s in ipairs({ { .14, .3 }, { .14, .28 }, { .14, .26 }, { .1, .24 } }) do
		k.cy("y", 0, gy, 0, s[1], s[2], C.black, M.Rubber); gy = gy + s[1]
	end
	k.cy("y", 0, gy, 0, 1.3 - gy, .16, C.chrome, M.Metal)
	-- mekanizma + kollar
	k.b(-.45, .45, 1.3, 1.45, -.5, .35, C.dark, M.Metal)
	k.b(.45, .9, 1.36, 1.41, -.25, -.19, C.dark, M.Metal)
	k.cy("x", .9, 1.385, -.22, .08, .1, C.black, M.Rubber)
	k.cy("z", 0, 1.375, -.62, .12, .14, C.black, M.Rubber)
	-- oturak
	k.chb(-1, 1, 1.45, 1.55, -1, .95, .25, shell, M.Metal)
	k.chb(-.97, .97, 1.55, 1.85, -.95, .9, .3, fab, smat)
	k.wedge(0, 1.7, -1.0, 1.34, .3, .1, CF(), fab, smat)
	k.b(-.6, .6, 1.85, 1.86, -.6, .5, C.slate, smat)
	-- sirt omurgasi
	k.b(-.12, .12, 1.3, 1.45, .35, 1.12, C.dark, M.Metal)
	local bt = exec and 3.1 or 2.4
	k.b(-.12, .12, 1.45, 2.33, 1.0, 1.12, C.dark, M.Metal)
	-- egik sirt (8 derece)
	local bk = k.at(CF(0, 2.35, 1.06) * ANG(RAD(8), 0, 0))
	plateCH(bk, -.95, .95, 0, bt, 0, .1, .35, shell, M.Metal)
	plateCH(bk, -.88, .88, .08, bt - .08, -.14, 0, .3, fab, smat)
	plateCH(bk, -.7, .7, .35, .8, -.2, -.14, .12, fab, smat)
	if exec then
		for r = 0, 3 do
			for c = 0, 2 do bk.cy("z", -.5 + c * .5, 1.1 + r * .5, -.16, .02, .08, C.deep, M.Leather) end
		end
		bk.b(-.06, .06, bt, bt + .25, .02, .08, C.chrome, M.Metal)
		bk.b(-.4, -.28, bt, bt + .25, .02, .08, C.chrome, M.Metal)
		bk.b(.28, .4, bt, bt + .25, .02, .08, C.chrome, M.Metal)
		plateCH(bk, -.6, .6, bt + .25, bt + .85, -.06, .1, .2, fab, smat)
	end
	-- kolcaklar
	for _, s in ipairs({ -1, 1 }) do
		local a0, a1 = (s < 0) and -1.1 or .45, (s < 0) and -.45 or 1.1
		k.b(a0, a1, 1.3, 1.45, -.1, .15, C.dark, M.Metal)
		local p0, p1 = (s < 0) and -1.1 or 1.0, (s < 0) and -1.0 or 1.1
		k.b(p0, p1, 1.45, 2.45, -.1, .15, C.dark, M.Metal)
		k.chb((s < 0) and -1.2 or .92, (s < 0) and -.92 or 1.2, 2.45, 2.6, -.7, .45, .08, exec and fab or C.black, exec and smat or M.Rubber)
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- kanepe / tekli koltuk (v2)
function OBJ.Sofa(cf, par, o)
	o = o or {}
	local n = o.n or 3
	local k = kit(n == 1 and "Armchair" or "Sofa", cf, par)
	local fab = o.col or C.seaP
	local cush = o.cush or fab
	local sw = 2.0
	local inner = n * sw + (n - 1) * .02
	local H = inner / 2
	local W = H + .45
	for _, x in ipairs({ -1, 1 }) do
		for _, z in ipairs({ -1, 1 }) do
			k.cy("y", x * (W - .3), 0, z * 1.15, .3, .22, C.woodD, M.Wood)
			k.cy("y", x * (W - .3), .3, z * 1.15, .15, .28, C.woodD, M.Wood)
		end
	end
	k.chb(-W, W, .45, 1.1, -1.45, 1.45, .12, fab, M.Fabric)
	for i = 0, n - 1 do
		local x0 = -H + i * (sw + .02)
		k.chb(x0, x0 + sw, 1.1, 1.65, -1.42, .85, .15, cush, M.Fabric)
		k.wedge(x0 + sw / 2, 1.375, -1.445, sw - .3, .55, .05, CF(), cush, M.Fabric)
		k.chb(x0 + .02, x0 + sw - .02, 1.65, 2.9, .45, .85, .12, cush, M.Fabric)
		k.cy("z", x0 + sw / 2 - .45, 2.3, .43, .02, .09, C.slate, M.Fabric)
		k.cy("z", x0 + sw / 2 + .45, 2.3, .43, .02, .09, C.slate, M.Fabric)
	end
	k.b(-W, W, 1.1, 3.0, .85, 1.45, fab, M.Fabric)
	k.cy("x", -W, 3.3, 1.15, 2 * W, .6, fab, M.Fabric)
	for _, s in ipairs({ -1, 1 }) do
		local a0, a1 = (s < 0) and -W or H, (s < 0) and -H or W
		k.b(a0, a1, 1.1, 2.2, -1.45, .85, fab, M.Fabric)
		k.cy("z", (a0 + a1) / 2, 2.4, -1.45, 2.3, .4, fab, M.Fabric)
		k.cy("z", (a0 + a1) / 2, 2.4, -1.47, .02, .3, C.slate, M.Fabric)
	end
	if n > 1 then
		k.chb(-H + .2, -H + .95, 1.65, 2.45, .1, .43, .1, o.pillow or C.paleBlue, M.Fabric)
		k.chb(H - .95, H - .2, 1.65, 2.45, .1, .43, .1, o.pillow2 or C.lavP, M.Fabric)
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- cerceveli manzara tablosu (sembol yok)
local LAND = {
	{ sky = { rgb(196, 210, 222), rgb(214, 222, 228), rgb(226, 228, 226) }, far = rgb(150, 166, 180), near = rgb(108, 126, 138), ground = rgb(140, 152, 140), water = rgb(170, 190, 204) },
	{ sky = { rgb(176, 186, 204), rgb(200, 204, 216), rgb(222, 214, 206) }, far = rgb(136, 140, 164), near = rgb(96, 104, 124), ground = rgb(120, 130, 120), water = rgb(150, 164, 186) },
	{ sky = { rgb(206, 214, 212), rgb(220, 224, 218), rgb(232, 230, 220) }, far = rgb(160, 172, 160), near = rgb(118, 136, 122), ground = rgb(150, 160, 136), water = rgb(178, 196, 194) },
	{ sky = { rgb(150, 166, 186), rgb(178, 190, 204), rgb(206, 210, 214) }, far = rgb(116, 130, 146), near = rgb(76, 90, 104), ground = rgb(98, 112, 110), water = rgb(136, 156, 172) },
}
function OBJ.Art(cf, par, o)
	o = o or {}
	local k = kit("FramedArt", cf, par)
	local W, H = o.w or 1.8, o.h or 1.3
	local p = LAND[o.palette or 1]
	local fc = o.frame or C.slate
	k.b(-W, W, H - .15, H, -.15, 0, fc, M.Wood)
	k.b(-W, W, -H, -H + .15, -.15, 0, fc, M.Wood)
	k.b(-W, -W + .15, -H + .15, H - .15, -.15, 0, fc, M.Wood)
	k.b(W - .15, W, -H + .15, H - .15, -.15, 0, fc, M.Wood)
	k.b(-W + .15, W - .15, -H + .15, H - .15, -.1, -.07, C.frost, M.Fabric)
	k.b(-W + .15, W - .15, -H + .15, -H + .3, -.12, -.1, C.frost, M.Fabric)
	k.b(-W + .15, W - .15, H - .3, H - .15, -.12, -.1, C.frost, M.Fabric)
	k.b(-W + .15, -W + .3, -H + .3, H - .3, -.12, -.1, C.frost, M.Fabric)
	k.b(W - .3, W - .15, -H + .3, H - .3, -.12, -.1, C.frost, M.Fabric)
	-- tuval (ic pencere): gokyuzu bantlari, uzak / yakin daglar, su, kiyi
	local x0, x1, y0, y1 = -W + .3, W - .3, -H + .3, H - .3
	local hh = y1 - y0
	local zA, zB = -.11, -.1
	local yh = y0 + hh * .38 -- ufuk cizgisi
	local yb = { y1, y1 - hh * .2, y1 - hh * .42, yh }
	for i = 1, 3 do k.b(x0, x1, yb[i + 1], yb[i], zA, zB, p.sky[i], M.Fabric) end
	k.b(x0, x1, y0 + hh * .16, yh, zA, zB, p.water, M.Fabric)
	k.b(x0, x1, y0, y0 + hh * .16, zA, zB, p.ground, M.Fabric)
	local ww = x1 - x0
	-- uzak daglar (ikiz dik ucgenlerle ikizkenar)
	local function mountain(cx, base, w, h, col, za, zb)
		k.tri(cx, base, -w / 2, h, za, zb, col, M.Fabric)
		k.tri(cx, base, w / 2, h, za, zb, col, M.Fabric)
	end
	mountain(x0 + ww * .25, yh, ww * .5, hh * .3, p.far, -.12, -.11)
	mountain(x0 + ww * .7, yh, ww * .6, hh * .24, p.far, -.13, -.12)
	mountain(x0 + ww * .45, yh, ww * .34, hh * .16, p.near, -.14, -.13)
	k.b(x0, x0 + ww * .3, yh - hh * .03, yh, -.12, -.11, p.near, M.Fabric)
	k.b(x1 - ww * .25, x1, yh - hh * .02, yh, -.12, -.11, p.near, M.Fabric)
	return k.m
end

-- ---------------------------------------------------------------------------------------- duvar ekrani (bos, karanlik)
function OBJ.WallTV(cf, par, o)
	o = o or {}
	local k = kit("WallTV", cf, par)
	local W, H = o.w or 3.3, o.h or 1.9
	k.b(-.8, .8, -.5, .5, -.05, 0, C.dark, M.Metal)
	k.b(-.6, -.5, -.1, .1, -.35, -.05, C.dark, M.Metal)
	k.b(.5, .6, -.1, .1, -.35, -.05, C.dark, M.Metal)
	k.b(-W + .3, W - .3, -H + .3, H - .3, -.55, -.35, C.black, M.Metal)
	for i = 0, 3 do k.b(-W + .6 + i * .5, -W + .9 + i * .5, H - .55, H - .4, -.35, -.34, C.dark, M.Metal) end
	k.b(-W, W, -H, H, -.6, -.55, C.black, M.Metal)
	k.b(-W + .1, W - .1, -H + .1, H - .1, -.66, -.6, rgb(22, 26, 32), M.Glass, { ref = .25, name = "Screen" })
	k.b(-W, W, H - .1, H, -.67, -.6, C.black, M.Metal)
	k.b(-W, W, -H, -H + .1, -.67, -.6, C.black, M.Metal)
	k.b(-W, -W + .1, -H + .1, H - .1, -.67, -.6, C.black, M.Metal)
	k.b(W - .1, W, -H + .1, H - .1, -.67, -.6, C.black, M.Metal)
	k.b(-.04, .04, -H + .04, -H + .07, -.68, -.67, C.paleBlue, M.Neon)
	k.b(-.2, .2, -H - .45, -H - .25, -.15, 0, C.dark, M.Metal)
	k.b(-2.4, 2.4, -H - .5, -H - .2, -.45, -.15, C.deep, M.Fabric)
	k.b(-2.3, 2.3, -H - .48, -H - .22, -.47, -.45, C.black, M.Fabric)
	if o.drop then
		k.b(-.12, .12, -H - .25, -.5, -.06, 0, C.frost, M.Metal)
		k.b(-.12, .12, -o.drop, -H - .45, -.06, 0, C.frost, M.Metal)
	end
	return k.m
end
-- ekran camini kirilmaz yap (WallTV)
local _WallTV = OBJ.WallTV
OBJ.WallTV = function(cf, par, o)
	local m = _WallTV(cf, par, o)
	for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") and p.Name == "Screen" then p:SetAttribute("Unbreakable", true) end end
	return m
end

-- ---------------------------------------------------------------------------------------- beyaz tahta (temiz)
function OBJ.Whiteboard(cf, par, o)
	o = o or {}
	local k = kit("Whiteboard", cf, par)
	local W, H = o.w or 4, o.h or 2
	k.b(-W, W, H - .12, H, -.1, 0, C.alu, M.Metal)
	k.b(-W, W, -H, -H + .12, -.1, 0, C.alu, M.Metal)
	k.b(-W, -W + .12, -H + .12, H - .12, -.1, 0, C.alu, M.Metal)
	k.b(W - .12, W, -H + .12, H - .12, -.1, 0, C.alu, M.Metal)
	k.b(-W + .12, W - .12, -H + .12, H - .12, -.04, 0, C.frost, M.Metal, { ref = .12 })
	for _, x in ipairs({ -W + .3, W - .4 }) do
		k.b(x, x + .1, H, H + .06, -.08, 0, C.slate, M.Metal)
		k.b(x, x + .1, -H - .06, -H, -.08, 0, C.slate, M.Metal)
	end
	k.b(-3, 3, -H - .2, -H - .1, -.35, 0, C.alu, M.Metal)
	k.b(-3, 3, -H - .1, -H - .02, -.35, -.3, C.alu, M.Metal)
	for i, c in ipairs({ C.black, C.navyP, C.dustyR }) do
		local x = -2.6 + (i - 1) * .8
		local y = -H - .1 + .056
		k.cy("x", x, y, -.18, .5, .1, C.frost, M.Metal)
		k.cy("x", x + .5, y, -.18, .15, .11, c, M.Metal)
		k.cy("x", x - .03, y, -.18, .03, .08, c, M.Metal)
	end
	k.b(1.2, 1.6, -H - .1, -H - .02, -.29, -.11, C.dark, M.Fabric)
	k.b(1.2, 1.6, -H - .02, -H + .06, -.27, -.13, C.slate, M.Wood)
	return k.m
end

-- ---------------------------------------------------------------------------------------- SAKLANMA DOLABI (icine girilir, kapaklari ac / kapa)
-- 6 x 3.8 x 8.6; on -Z. Ic bosluk 5.7 x 3.6 x 7.1 (R6 rahat sigar).
function OBJ.Wardrobe(cf, par, o)
	o = o or {}
	local k = kit("HidingWardrobe", cf, par)
	local col = o.col or C.paleBlue
	local hcol = o.trim or C.coolGray
	k.b(-2.85, 2.85, 0, .3, -1.75, 1.8, C.slate, M.Metal)
	k.b(-2.85, 2.85, .3, .45, -1.8, 1.8, col, M.Wood)
	k.b(-3.0, -2.85, 0, 8.4, -1.8, 1.9, col, M.Wood)
	k.b(2.85, 3.0, 0, 8.4, -1.8, 1.9, col, M.Wood)
	k.b(-2.85, 2.85, .3, 8.25, 1.8, 1.9, col, M.Wood)
	k.b(-2.85, 2.85, 8.25, 8.4, -1.8, 1.8, col, M.Wood)
	k.b(-3.05, 3.05, 8.4, 8.6, -1.95, 1.95, hcol, M.Wood)
	k.b(-2.85, 2.85, 7.6, 7.7, .2, 1.8, col, M.Wood)
	k.cy("x", -2.85, 7.2, .9, 5.7, .1, C.chrome, M.Metal)
	-- askida bir ceket (icinden gecilebilir)
	k.b(2.1, 2.3, 6.9, 7.15, .5, 1.3, C.alu, M.Metal, { nc = true })
	k.b(1.85, 2.55, 4.4, 6.9, .55, 1.25, o.coat or C.navyP, M.Fabric, { nc = true })
	-- kapaklar
	local dm = model("Door", k.m)
	tag(dm, "TokiDoor")
	local wcf = cf
	local hw = 2.97
	local lw = hw - .01
	-- kanatlari dunya koordinatinda kurmak icin cf'yi gecici olarak kullan
	local function leafAt(hx, dir)
		local hcf = wcf * CF(hx, .32, -1.95) * HROT[dir]
		local lm = model("DoorLeaf", dm)
		local X = (wcf - wcf.Position):VectorToWorldSpace(HVEC[dir])
		local negZ = V(0, 1, 0):Cross(X)
		local out = (wcf - wcf.Position):VectorToWorldSpace(V(0, 0, -1))
		local phi = (negZ:Dot(out) > 0) and 1.45 or -1.45
		local hp = mk(V(.1, .1, .1), hcf * CF(0, 4.03, 0), C.white, M.Metal, { nc = true, nq = true, tr = 1, name = "Hinge" }, lm)
		lm.PrimaryPart = hp
		lm:SetAttribute("Phi", phi)
		local z0, z1, zo0, zo1, zp0, zp1, zb0, zb1
		if phi > 0 then z0, z1, zo0, zo1, zp0, zp1, zb0, zb1 = 0, .15, -.03, 0, -.1, -.03, -.16, -.1
		else z0, z1, zo0, zo1, zp0, zp1, zb0, zb1 = -.15, 0, 0, .03, .03, .1, .1, .16 end
		local h = 8.06
		local w = lw
		B(lm, hcf, 0, w, 0, h, z0, z1, col, M.Wood)
		local tw = .1
		B(lm, hcf, .25, w - .25, h - .4, h - .4 + tw, zo0, zo1, hcol, M.Wood)
		B(lm, hcf, .25, w - .25, .4, .4 + tw, zo0, zo1, hcol, M.Wood)
		B(lm, hcf, .25, .25 + tw, .4 + tw, h - .4, zo0, zo1, hcol, M.Wood)
		B(lm, hcf, w - .25 - tw, w - .25, .4 + tw, h - .4, zo0, zo1, hcol, M.Wood)
		local hx2 = w - .45
		B(lm, hcf, hx2 - .04, hx2 + .04, 3.6, 3.7, zp0, zp1, C.chrome, M.Metal)
		B(lm, hcf, hx2 - .04, hx2 + .04, 5.1, 5.2, zp0, zp1, C.chrome, M.Metal)
		B(lm, hcf, hx2 - .04, hx2 + .04, 3.6, 5.2, zb0, zb1, C.chrome, M.Metal)
	end
	leafAt(-hw, "px")
	leafAt(hw, "nx")
	mk(V(.3, .3, .3), cf * CF(0, 4.2, -1.875), C.white, M.Metal, { nc = true, nq = true, tr = 1, name = "DoorPrompt" }, dm)
	return k.m
end


-- =====================================================================================================
-- v2 BITKILER: her biri farkli tur, buyuk boy
-- =====================================================================================================
-- canli yesil palet (v5)
local PG = { g1 = rgb(60, 170, 64), g2 = rgb(104, 200, 74), g3 = rgb(36, 138, 58), gy = rgb(150, 204, 70), stem = rgb(84, 140, 60), rib = rgb(168, 220, 130) }
-- yaprak plakasi: cercevenin XY duzleminde, taban (0,0), uc (0,L); kalinlik z
local function leafPlate(k2, L, w, t, col, mat, rib, blunt, off)
	off = off or 0
	local a, b = .15 * L, (blunt and .82 or .68) * L
	k2.b(-w / 2, w / 2, off + a, off + b, -t / 2, t / 2, col, mat)
	k2.tri(0, off + a, -w / 2, -a, -t / 2, t / 2, col, mat)
	k2.tri(0, off + a, w / 2, -a, -t / 2, t / 2, col, mat)
	k2.tri(0, off + b, -w / 2, L - b, -t / 2, t / 2, col, mat)
	k2.tri(0, off + b, w / 2, L - b, -t / 2, t / 2, col, mat)
	k2.b(-.015, .015, off + .02, off + L * .9, t / 2, t / 2 + .008, rib or PG.rib, mat)
end
-- yuvarlak saksi (kademeli silindirler) -> toprak ust kotu
local function pebbles(k, r, y)
	for i = 0, 4 do
		local a = i * 1.26 + .3
		k.ball(math.sin(a) * r, y + .06, math.cos(a) * r, .12, (i % 2 == 0) and C.frost or C.lgray, M.Pebble, { nc = true })
	end
end
local function roundPot(k, d, h, col, band)
	k.cy("y", 0, 0, 0, .08, d * 1.02, C.deep, M.Concrete)
	local q = k.at(CF(0, .08, 0))
	q.cy("y", 0, 0, 0, .12, d * .86, C.deep, M.Concrete)
	q.cy("y", 0, .12, 0, h * .55, d * .92, col, M.Concrete)
	q.cy("y", 0, .12 + h * .55, 0, h * .08, d * .92, C.brass, M.Metal)
	q.cy("y", 0, .12 + h * .63, 0, h * .37 - .2, d * .92, col, M.Concrete)
	q.cy("y", 0, h - .08, 0, .2, d, C.brass, M.Metal)
	q.cy("y", 0, h + .12, 0, .03, d * .88, C.soil, M.Ground)
	pebbles(q, d * .34, h + .15)
	return h + .15 + .08
end
local function squarePot(k, w, h, col)
	k.chb(-w / 2 - .04, w / 2 + .04, 0, .08, -w / 2 - .04, w / 2 + .04, w * .12, C.deep, M.Concrete)
	local q = k.at(CF(0, .08, 0))
	q.chb(-w / 2, w / 2, 0, h, -w / 2, w / 2, w * .12, col, M.Concrete)
	q.chb(-w / 2 - .06, w / 2 + .06, h, h + .14, -w / 2 - .06, w / 2 + .06, w * .12, C.brass, M.Metal)
	q.chb(-w / 2 + .08, w / 2 - .08, h + .14, h + .17, -w / 2 + .08, w / 2 - .08, w * .1, C.soil, M.Ground)
	pebbles(q, w * .38, h + .17)
	return h + .17 + .08
end
-- egik govde silindiri: taban (x,y,z), yaw a, dikeyden egim t, uzunluk L -> ucunun cercevesi
local function stalk(k, x, y, z, a, t, L, d, col)
	local f = CF(x, y, z) * ANG(0, a, 0) * ANG(t, 0, 0)
	k.at(f).cy("y", 0, 0, 0, L, d, col, M.Wood)
	return f * CF(0, L, 0)
end

-- 1) Deve tabani (monstera): yarikli dev yapraklar
function OBJ.Monstera(cf, par, o)
	o = o or {}
	local k = kit("Monstera", cf, par, false, o.s or 1)
	local top = roundPot(k, 1.9, 1.6, o.pot or C.slate, C.frost)
	k.flags.nc = true
	local n = 8
	for i = 0, n - 1 do
		local a = i * 2 * PI / n + .2
		local t = RAD(18 + (i % 3) * 9)
		local L = 2.4 + (i % 3) * .5
		local tip = stalk(k, math.sin(a) * .22, top + .04, math.cos(a) * .22, a, t, L, .07, PG.stem)
		local lf = k.at(tip * CF(0, .06, 0) * ANG(RAD(55 - (i % 2) * 15), 0, 0))
		local col = (i % 2 == 0) and PG.g3 or PG.g1
		-- uc parcali yarikli yaprak
		lf.b(-.22, .22, .2, 1.55, -.02, .02, col, M.Grass)
		lf.tri(0, .2, -.22, -.2, -.02, .02, col, M.Grass)
		lf.tri(0, .2, .22, -.2, -.02, .02, col, M.Grass)
		lf.tri(0, 1.55, -.22, .35, -.02, .02, col, M.Grass)
		lf.tri(0, 1.55, .22, .35, -.02, .02, col, M.Grass)
		for _, sx in ipairs({ -1, 1 }) do
			local x0, x1 = sx * .3, sx * .95
			lf.b(math.min(x0, x1), math.max(x0, x1), .45, 1.25, -.02, .02, col, M.Grass)
			lf.tri(x1, 1.25, -sx * .65, .3, -.02, .02, col, M.Grass)
		end
	end
	return k.m
end

-- 2) Keman yaprakli inci (fiddle-leaf fig): uzun govde, iri dalgali yapraklar
function OBJ.FiddleFig(cf, par, o)
	o = o or {}
	local k = kit("FiddleFig", cf, par, false, o.s or 1)
	local top = squarePot(k, 1.5, 1.7, o.pot or C.frost)
	k.flags.nc = true
	k.cy("y", 0, top, 0, 1.6, .22, C.woodD, M.Wood)
	k.cy("y", 0, top + 1.6, 0, 3.4, .16, C.woodD, M.Wood)
	local n = 19
	for i = 0, n - 1 do
		local a = i * RAD(137.5)
		local y = top + 2.0 + i * .16
		local lf = k.at(CF(math.sin(a) * .1, y, math.cos(a) * .1) * ANG(0, a, 0) * ANG(RAD(55), 0, 0))
		leafPlate(lf, 1.25 - (i / n) * .4, .8 - (i / n) * .2, .03, (i % 3 == 0) and PG.g3 or PG.g2, M.Grass, nil, true)
	end
	k.ball(0, top + 5.0 + .12, 0, .24, PG.g2, M.Grass)
	return k.m
end

-- 3) Cennet kusu (strelitzia): uzun sapli kurek yapraklar + turuncu cicek
function OBJ.BirdOfParadise(cf, par, o)
	o = o or {}
	local k = kit("BirdOfParadise", cf, par, false, o.s or 1)
	local top = roundPot(k, 2.0, 1.5, o.pot or C.coolGray, C.slate)
	k.flags.nc = true
	local n = 7
	for i = 0, n - 1 do
		local a = i * 2 * PI / n
		local t = RAD(10 + (i % 3) * 7)
		local L = 2.6 + (i % 4) * .45
		local tip = stalk(k, math.sin(a) * .25, top + .04, math.cos(a) * .25, a, t, L, .07, PG.stem)
		local lf = k.at(tip * CF(0, .05, 0) * ANG(RAD(15), 0, 0))
		leafPlate(lf, 2.0, .62, .03, (i % 2 == 0) and PG.g1 or PG.g3, M.Grass, PG.stem)
	end
	-- cicek (gaga): orta sapin ucunda
	local tip = stalk(k, 0, top + .04, 0, 0, 0, 3.0, .07, PG.stem)
	local fl = k.at(tip * CF(0, .04, 0))
	fl.b(-.05, .05, 0, .12, -.05, .05, PG.gy, M.Grass)
	fl.tri(-.05, .12, .7, .12, -.04, .04, PG.stem, M.Grass)
	fl.tri(.15, .24, .35, .5, -.03, .03, C.orange, M.Fabric)
	fl.tri(.32, .24, .3, .42, .03, .07, C.orange, M.Fabric)
	fl.tri(.25, .24, .2, .55, -.07, -.03, C.denim, M.Fabric)
	return k.m
end

-- 4) Sutun kaktus (kollu, canli yesil, dikenli)
function OBJ.Cactus(cf, par, o)
	o = o or {}
	local k = kit("Cactus", cf, par, false, o.s or 1)
	local top = squarePot(k, 1.6, 1.2, o.pot or C.frost)
	k.flags.nc = true
	local col, rib, sp = rgb(64, 146, 74), rgb(38, 108, 54), rgb(236, 232, 210)
	local H = 4.6
	k.chb(-.45, .45, top, top + H, -.45, .45, .2, col, M.Grass)
	k.cy("y", 0, top + H, 0, .12, .72, col, M.Grass)
	k.cy("y", 0, top + H + .12, 0, .08, .48, col, M.Grass)
	-- dikey kaburgalar (kol baglantilarinda kesik)
	local function ribZ(z0, z1, y0, y1) k.b(-.04, .04, top + y0, top + y1, z0, z1, rib, M.Grass) end
	ribZ(-.47, -.45, .2, 4.4); ribZ(.45, .47, .2, 4.4)
	k.b(-.47, -.45, top + .2, top + 1.75, -.04, .04, rib, M.Grass)
	k.b(-.47, -.45, top + 2.35, top + 4.4, -.04, .04, rib, M.Grass)
	k.b(.45, .47, top + .2, top + 2.55, -.04, .04, rib, M.Grass)
	k.b(.45, .47, top + 3.1, top + 4.4, -.04, .04, rib, M.Grass)
	-- kollar
	k.b(-1.25, -.47, top + 1.8, top + 2.3, -.2, .2, col, M.Grass)
	k.chb(-1.25, -.8, top + 2.3, top + 3.6, -.22, .22, .08, col, M.Grass)
	k.cy("y", -1.025, top + 3.6, 0, .08, .36, col, M.Grass)
	k.b(.47, 1.1, top + 2.6, top + 3.05, -.2, .2, col, M.Grass)
	k.chb(.65, 1.1, top + 3.05, top + 4.0, -.22, .22, .08, col, M.Grass)
	k.cy("y", .875, top + 4.0, 0, .08, .36, col, M.Grass)
	-- diken noktalari (kaburgalarin uzerinde)
	for j = 0, 6 do
		local y = top + .5 + j * .6
		k.b(-.02, .02, y, y + .05, -.5, -.47, sp, M.Grass)
		k.b(-.02, .02, y + .3, y + .35, .47, .5, sp, M.Grass)
	end
	-- tepe cicekleri
	for _, p in ipairs({ { -.14, -.08 }, { .14, -.02 }, { -.02, .16 } }) do
		k.ball(p[1], top + H + .2 + .1, p[2], .2, rgb(232, 120, 150), M.Fabric)
	end
	k.ball(-1.025, top + 3.68 + .08, 0, .16, rgb(240, 190, 80), M.Fabric)
	return k.m
end

-- 5) Areka palmiyesi: kemerli yapraklar ve yaprakciklar
function OBJ.ArecaPalm(cf, par, o)
	o = o or {}
	local k = kit("ArecaPalm", cf, par, false, o.s or 1)
	local top = roundPot(k, 2.0, 1.4, o.pot or C.frost, C.slate)
	k.flags.nc = true
	local n = 6
	for i = 0, n - 1 do
		local a = i * 2 * PI / n + .3
		local tip = stalk(k, math.sin(a) * .3, top + .04, math.cos(a) * .3, a, RAD(8 + (i % 2) * 6), 2.4 + (i % 3) * .5, .09, PG.gy)
		local rf = tip * CF(0, .02, 0) * ANG(RAD(45), 0, 0)
		local rk = k.at(rf)
		rk.b(-.03, .03, 0, 2.6, -.03, .03, PG.stem, M.Wood)
		for j = 1, 5 do
			local yj = .25 + j * .42
			for _, sd in ipairs({ -1, 1 }) do
				local lk = k.at(rf * CF(sd * .07, yj, 0) * ANG(0, 0, RAD(sd * 25)))
				local x0, x1 = (sd < 0) and -1.0 or 0, (sd < 0) and 0 or 1.0
				lk.b(x0, x1, -.05, .05, -.01, .01, (j % 2 == 0) and PG.g2 or PG.g1, M.Grass)
			end
		end
	end
	return k.m
end

-- 6) Bambu (uzun ince saksida, bogumlu)
function OBJ.Bamboo(cf, par, o)
	o = o or {}
	local k = kit("Bamboo", cf, par, false, o.s or 1)
	k.chb(-1.3, 1.3, 0, 1.3, -.45, .45, .15, o.pot or C.slate, M.Concrete)
	k.chb(-1.36, 1.36, 1.3, 1.42, -.51, .51, .15, C.brass, M.Metal)
	k.b(-1.15, 1.15, 1.42, 1.45, -.32, .32, C.soil, M.Ground)
	k.flags.nc = true
	local xs = { -.9, -.55, -.2, .15, .5, .85 }
	for i, x in ipairs(xs) do
		local z = ((i % 2 == 0) and .12 or -.12)
		local y = 1.45
		local segs = 6 + (i % 3)
		for s2 = 1, segs do
			k.cy("y", x, y, z, .95, .13, (s2 % 2 == 0) and PG.gy or PG.stem, M.Wood)
			y = y + .95
			k.cy("y", x, y, z, .05, .16, C.ashW, M.Wood)
			if s2 >= 3 and s2 % 2 == 1 and s2 < segs then
				local a = (z > 0) and 0 or PI
				for _, dy in ipairs({ .025 }) do
					local lf = k.at(CF(x, y + dy, z) * ANG(0, a + ((s2 % 4 == 1) and .35 or -.35), 0) * ANG(RAD(62), 0, 0))
					leafPlate(lf, .62, .15, .02, (s2 % 4 == 1) and PG.g1 or PG.g2, M.Grass, nil, nil, .14)
				end
			end
			y = y + .05
		end
		for j = 0, 2 do
			local a = ({ .25, PI - .25, (i % 2 == 0) and 0 or PI })[j + 1]
			local lf = k.at(CF(x, y, z) * ANG(0, a, 0) * ANG(RAD((j == 2) and 25 or 50), 0, 0))
			leafPlate(lf, .7, .16, .02, PG.g2, M.Grass, nil, nil, .12)
		end
	end
	return k.m
end

-- 7) Topiari (top bicimli zeytin agaci)
function OBJ.Topiary(cf, par, o)
	o = o or {}
	local k = kit("Topiary", cf, par, false, o.s or 1)
	local top = squarePot(k, 1.6, 1.6, o.pot or C.coolGray)
	k.flags.nc = true
	k.cy("y", 0, top, 0, 1.6, .2, C.ashW, M.Wood)
	k.cy("y", 0, top + 1.6, 0, .08, .26, C.ashW, M.Wood)
	k.cy("y", 0, top + 1.68, 0, 1.6, .17, C.ashW, M.Wood)
	local Rc = 1.3
	local yc = top + 3.28 + Rc
	k.ball(0, yc, 0, 2 * Rc, PG.g1, M.LeafyGrass)
	-- yuzeye teget kume toplari (3 enlem halkasi)
	local rings = { { 0, 8, .55, PG.g2 }, { RAD(48), 5, .48, PG.gy }, { RAD(-44), 5, .5, PG.g3 } }
	for ri, rg in ipairs(rings) do
		local el, n, r = rg[1], rg[2], rg[3]
		local D = Rc + r
		for i = 0, n - 1 do
			local a = i * 2 * PI / n + ri * .4
			k.ball(math.sin(a) * D * math.cos(el), yc + D * math.sin(el), math.cos(a) * D * math.cos(el), 2 * r, rg[4], M.LeafyGrass)
		end
	end
	k.ball(0, yc + Rc + .35, 0, .7, PG.g2, M.LeafyGrass)
	return k.m
end

-- 8) Ayakli boston egrelti otu: tepeden kemerlenip sarkan yaprak dallari
function OBJ.FernStand(cf, par, o)
	o = o or {}
	local k = kit("FernStand", cf, par, false, o.s or 1)
	k.chb(-.55, .55, 0, .12, -.55, .55, .15, C.brass, M.Metal)
	k.chb(-.35, .35, .12, 2.8, -.35, .35, .1, o.stand or C.frost, M.Marble)
	k.chb(-.6, .6, 2.8, 2.92, -.6, .6, .15, C.brass, M.Metal)
	k.cy("y", 0, 2.92, 0, .12, .9, o.pot or C.deep, M.Concrete)
	k.cy("y", 0, 3.04, 0, .5, 1.1, o.pot or C.deep, M.Concrete)
	k.cy("y", 0, 3.54, 0, .03, 1.0, C.soil, M.Ground)
	k.flags.nc = true
	local n = 9
	local t = .03
	for i = 0, n - 1 do
		local a = i * 2 * PI / n + ((i % 2 == 0) and 0 or .15)
		local lowA = (i % 2 == 1)
		-- 3 parcali kemer: her parca bir oncekinin ic kenarinda (z = +t/2) mentese ile doner
		local f = CF(math.sin(a) * .2, 3.6, math.cos(a) * .2) * ANG(0, a, 0) * ANG(RAD(lowA and 30 or 20), 0, 0) * CF(0, 0, -t / 2)
		local segs = { { .65, 0 }, { .7, RAD(lowA and 45 or 40) }, { .75, RAD(lowA and 45 or 38) } }
		for si, sg in ipairs(segs) do
			if si > 1 then f = f * CF(0, segs[si - 1][1], t) * ANG(sg[2], 0, 0) * CF(0, 0, -t) end
			local fk = k.at(f)
			local L = sg[1]
			local wr = .05 - si * .01
			fk.b(-wr, wr, 0, L, 0, t, PG.g3, M.Grass)
			if si > 1 then
				for j = 0, 2 do
					local yj = .05 + j * L / 3
					local ll = (si == 2) and (.14 + j * .025) or (.22 - j * .05)
					local col = ((i + j) % 2 == 0) and PG.g2 or PG.g1
					fk.tri(-wr, yj, -ll, .17, 0, t, col, M.Grass)
					fk.tri(wr, yj, ll, .17, 0, t, col, M.Grass)
				end
			end
		end
	end
	return k.m
end

-- 9) ZZ bitkisi: dik saplar, parlak oval yaprakciklar
function OBJ.ZZPlant(cf, par, o)
	o = o or {}
	local k = kit("ZZPlant", cf, par, false, o.s or 1)
	local top = roundPot(k, 1.5, 1.3, o.pot or C.navyP, C.frost)
	k.flags.nc = true
	local n = 5
	for i = 0, n - 1 do
		local a = i * 2 * PI / n + .5
		local L = 2.6 + (i % 3) * .4
		local f0 = CF(math.sin(a) * .25, top + .04, math.cos(a) * .25) * ANG(0, a, 0) * ANG(RAD(20), 0, 0)
		k.at(f0).cy("y", 0, 0, 0, L, .07, PG.g3, M.Grass)
		for j = 1, 3 do
			local y = L * (.4 + j * .2)
			for _, sd in ipairs({ -1, 1 }) do
				local lf = k.at(f0 * CF(sd * .04, y, 0) * ANG(0, 0, RAD(-sd * 60)))
				leafPlate(lf, .3, .17, .02, PG.g3, M.Foil, nil, nil, .06)
			end
		end
	end
	return k.m
end

-- 10) Pasa kilici (buyuk, kare saksi)
function OBJ.SnakePlant(cf, par, o)
	o = o or {}
	local k = kit("SnakePlant", cf, par, false, o.s or 1.4)
	local pot = o.pot or C.deep
	k.b(-.45, .45, 0, .08, -.45, .45, pot, M.Concrete)
	k.b(-.45, .45, .08, 1.2, -.45, -.4, pot, M.Concrete)
	k.b(-.45, .45, .08, 1.2, .4, .45, pot, M.Concrete)
	k.b(-.45, -.4, .08, 1.2, -.4, .4, pot, M.Concrete)
	k.b(.4, .45, .08, 1.2, -.4, .4, pot, M.Concrete)
	k.b(-.4, .4, .08, 1.12, -.4, .4, C.soil, M.Ground)
	k.flags.nc = true
	local rnd = lcg(o.seed or 3)
	local spots = { { 0, 0 }, { .25, 0 }, { -.25, 0 }, { 0, .25 }, { 0, -.25 }, { .26, .26 }, { -.26, .26 }, { .26, -.26 }, { -.26, -.26 }, { .13, .13 }, { -.13, -.13 } }
	for i, sp in ipairs(spots) do
		local a2 = math.atan2(sp[1], sp[2])
		local h = 2.0 + rnd() * 1.4
		local lean = (i == 1) and 0 or RAD(6 + rnd() * 4)
		local lk = k.at(CF(sp[1], 1.12, sp[2]) * ANG(0, a2, 0) * ANG(lean, 0, 0))
		lk.b(-.06, .06, 0, h, -.012, .012, (i % 3 == 0) and PG.g3 or PG.g1, M.Grass)
		lk.b(.06, .075, .1, h - .1, -.012, .012, PG.gy, M.Grass)
	end
	return k.m
end

-- 11) Dracaena (uc govdeli, tepelerde sivri yaprak rozetleri)
function OBJ.Dracaena(cf, par, o)
	o = o or {}
	local k = kit("Dracaena", cf, par, false, o.s or 1)
	local top = squarePot(k, 1.5, 1.4, o.pot or C.slate)
	k.flags.nc = true
	local canes = { { -.36, -.22, 3.0, .1 }, { .34, -.16, 4.6, -.12 }, { 0, .36, 6.2, .05 } }
	for i, c in ipairs(canes) do
		local f0 = CF(c[1], top + .03, c[2]) * ANG(0, i * 2, 0) * ANG(c[4], 0, 0)
		local ck = k.at(f0)
		local sl, y = c[3] / 4 - .03, 0
		for j = 1, 4 do
			ck.cy("y", 0, y, 0, sl, .14, C.ashW, M.Wood); y = y + sl
			if j < 4 then ck.cy("y", 0, y, 0, .04, .17, C.woodD, M.Wood); y = y + .04 end
		end
		local ol = math.sqrt(c[1] * c[1] + c[2] * c[2])
		for t = 0, 2 do
			local n = ({ 5, 7, 7 })[t + 1]
			for j = 0, n - 1 do
				local a = j * 2 * PI / n + t * .45
				local ps = i * 2 + a
				if i == 3 or (math.sin(ps) * c[1] + math.cos(ps) * c[2]) / ol > -.1 then
					local lf = k.at(f0 * CF(0, c[3] - .07 - t * .24, 0) * ANG(0, a, 0) * ANG(RAD(({ 28, 52, 78 })[t + 1]), 0, 0))
					leafPlate(lf, ({ .9, 1.15, 1.25 })[t + 1], .16, .02, ({ PG.g2, PG.g1, PG.gy })[t + 1], M.Grass, nil, nil, ({ .2, .12, .12 })[t + 1])
				end
			end
		end
	end
	return k.m
end


-- =====================================================================================================
-- v2 MUTFAK / DINLENME OBJELERI
-- =====================================================================================================
-- tezgah dizisi (duvar z = 0, on -Z): alt dolaplar, eviye, batarya, fayans, ust dolaplar
function OBJ.KitchenRun(cf, par, o)
	o = o or {}
	local k = kit("KitchenRun", cf, par)
	local L = o.l or 10
	local h = L / 2
	local cab = o.col or C.frost
	local sx = o.sink or 0
	k.b(-h + .05, h - .05, 0, .35, -1.85, -.1, C.deep, M.Metal)
	k.b(-h, h, .35, 2.85, -1.95, 0, cab, M.Wood)
	local n = math.max(2, math.floor(L / 2))
	local dw = (L - (n + 1) * .04) / n
	for i = 0, n - 1 do
		local x0 = -h + .04 + i * (dw + .04)
		k.b(x0, x0 + dw, .4, 2.8, -2.0, -1.95, cab, M.Wood)
		local hx = x0 + dw / 2
		k.b(hx - .4, hx - .34, 2.5, 2.56, -2.06, -2.0, C.chrome, M.Metal)
		k.b(hx + .34, hx + .4, 2.5, 2.56, -2.06, -2.0, C.chrome, M.Metal)
		k.b(hx - .4, hx + .4, 2.5, 2.56, -2.12, -2.06, C.chrome, M.Metal)
	end
	k.b(-h - .05, h + .05, 2.85, 3.05, -2.1, 0, o.top or C.slate, M.Granite)
	-- eviye + batarya
	k.b(sx - 1.0, sx + 1.0, 3.05, 3.07, -1.6, -.5, C.alu, M.Metal)
	k.b(sx - .8, sx + .8, 3.07, 3.08, -1.45, -.65, C.dark, M.Metal)
	k.cy("y", sx, 3.08, -1.05, .012, .14, C.chrome, M.Metal)
	k.cy("y", sx, 3.05, -.3, .08, .24, C.chrome, M.Metal)
	k.cy("y", sx, 3.13, -.3, 1.2, .1, C.chrome, M.Metal)
	k.b(sx - .05, sx + .05, 4.33, 4.43, -.95, -.25, C.chrome, M.Metal)
	k.b(sx - .05, sx + .05, 4.0, 4.33, -.95, -.85, C.chrome, M.Metal)
	k.b(sx + .05, sx + .25, 3.6, 3.65, -.33, -.27, C.chrome, M.Metal)
	-- fayans seritleri
	local tc = { C.tileWh, C.tileB, C.tileWh }
	for i = 0, 2 do k.b(-h, h, 3.05 + i * .5, 3.55 + i * .5, -.05, 0, tc[i + 1], M.Tile) end
	-- ust dolaplar
	k.b(-h, h, 5.8, 8.2, -1.2, 0, cab, M.Wood)
	for i = 0, n - 1 do
		local x0 = -h + .04 + i * (dw + .04)
		k.b(x0, x0 + dw, 5.84, 8.16, -1.25, -1.2, cab, M.Wood)
		local hx = (i % 2 == 0) and (x0 + dw - .3) or (x0 + .3)
		k.b(hx - .03, hx + .03, 5.95, 6.55, -1.31, -1.25, C.chrome, M.Metal)
	end
	k.b(-h + .2, h - .2, 5.77, 5.8, -1.0, -.8, C.frost, M.Neon)
	return k.m
end

-- buzdolabi (cift kapi, duvar z = 0)
function OBJ.Fridge(cf, par, o)
	o = o or {}
	local k = kit("Fridge", cf, par, false, o.s or 1.3)
	local col = o.col or C.alu
	for _, x in ipairs({ -1.25, 1.1 }) do
		for _, z in ipairs({ -1.45, -.3 }) do k.b(x, x + .15, 0, .12, z, z + .15, C.black, M.Rubber) end
	end
	k.chb(-1.5, 1.5, .12, 7.2, -1.6, 0, .12, col, M.Metal)
	k.b(-1.38, 1.38, .15, .45, -1.62, -1.6, C.dark, M.Metal)
	for i = 0, 5 do k.b(-1.2 + i * .45, -1.0 + i * .45, .22, .38, -1.63, -1.62, C.black, M.Metal) end
	k.b(-1.45, 1.45, .5, 5.1, -1.7, -1.62, col, M.Metal)
	k.b(-1.45, 1.45, 5.18, 7.1, -1.7, -1.62, col, M.Metal)
	k.b(-1.45, 1.45, 5.1, 5.18, -1.66, -1.62, C.dark, M.Rubber)
	for _, y in ipairs({ { 3.0, 4.6 }, { 5.4, 6.4 } }) do
		k.b(1.1, 1.16, y[1], y[1] + .1, -1.8, -1.7, C.chrome, M.Metal)
		k.b(1.1, 1.16, y[2] - .1, y[2], -1.8, -1.7, C.chrome, M.Metal)
		k.b(1.08, 1.18, y[1], y[2], -1.88, -1.8, C.chrome, M.Metal)
	end
	k.b(-1.3, -.7, 4.2, 4.6, -1.71, -1.7, C.slate, M.Metal)
	k.b(-1.2, -.8, 4.3, 4.5, -1.72, -1.71, C.paleBlue, M.Neon)
	return k.m
end

-- mikrodalga (tezgah ustu)
function OBJ.Microwave(cf, par, o)
	o = o or {}
	local k = kit("Microwave", cf, par, true)
	for _, x in ipairs({ -.8, .7 }) do
		for _, z in ipairs({ -.6, .45 }) do k.cy("y", x, 0, z, .05, .1, C.black, M.Rubber) end
	end
	k.chb(-.9, .9, .05, 1.05, -.7, .6, .06, o.col or C.frost, M.Metal)
	k.b(-.85, .35, .12, .98, -.74, -.7, C.dark, M.Metal, { ref = .15 })
	k.b(-.7, .2, .25, .85, -.75, -.74, C.black, M.Metal, { ref = .25 })
	k.b(.27, .33, .25, .85, -.8, -.74, C.chrome, M.Metal)
	k.b(.4, .85, .12, .98, -.72, -.7, C.coolGray, M.Metal)
	k.b(.48, .78, .8, .92, -.73, -.72, C.slate, M.Neon)
	for r = 0, 2 do
		for c = 0, 1 do k.b(.48 + c * .17, .6 + c * .17, .55 - r * .13, .64 - r * .13, -.73, -.72, C.alu, M.Metal) end
	end
	k.cy("z", .625, .22, -.75, .03, .14, C.alu, M.Metal)
	for i = 0, 3 do k.b(.9, .92, .3 + i * .15, .38 + i * .15, -.4, .3, C.dark, M.Metal) end
	return k.m
end

-- yemek masasi (pahli kare tabla, ayakli)
function OBJ.DiningTable(cf, par, o)
	o = o or {}
	local k = kit("DiningTable", cf, par)
	local R = o.r or 1.8
	k.chb(-R, R, 2.85, 3.0, -R, R, R * .35, o.top or C.frost, M.Marble)
	k.chb(-R + .05, R - .05, 2.75, 2.85, -R + .05, R - .05, R * .33, C.slate, M.Metal)
	k.cy("y", 0, .15, 0, 2.6, .3, C.slate, M.Metal)
	k.chb(-1.0, 1.0, 0, .15, -1.0, 1.0, .35, C.slate, M.Metal)
	for i = 0, 3 do
		local a = i * PI / 2 + PI / 4
		k.br(math.sin(a) * .55, .35, math.cos(a) * .55, .1, .4, .5, ANG(0, a, 0), C.slate, M.Metal)
	end
	return k.m
end

-- kafe sandalyesi (ahsap)
function OBJ.CafeChair(cf, par, o)
	o = o or {}
	local k = kit("CafeChair", cf, par)
	local wd, st = o.col or C.oakP, o.seat or C.denim
	for _, x in ipairs({ -.75, .75 }) do
		for _, z in ipairs({ -.75, .75 }) do
			k.cy("y", x, 0, z, .9, .12, wd, M.Wood)
			k.cy("y", x, .9, z, .75, .14, wd, M.Wood)
		end
	end
	k.b(-.69, .69, .6, .7, -.79, -.71, wd, M.Wood)
	k.b(-.69, .69, .6, .7, .71, .79, wd, M.Wood)
	k.b(-.79, -.71, .4, .5, -.68, .68, wd, M.Wood)
	k.b(.71, .79, .4, .5, -.68, .68, wd, M.Wood)
	k.chb(-.9, .9, 1.65, 1.8, -.9, .9, .2, wd, M.Wood)
	k.chb(-.82, .82, 1.8, 1.92, -.82, .78, .18, st, M.Fabric)
	for _, x in ipairs({ -.8, .7 }) do k.b(x, x + .1, 1.8, 3.8, .8, .9, wd, M.Wood) end
	for i = 0, 2 do k.b(-.7, .7, 2.3 + i * .45, 2.42 + i * .45, .8, .9, wd, M.Wood) end
	k.b(-.9, .9, 3.8, 3.98, .76, .94, wd, M.Wood)
	return k.m
end


-- =====================================================================================================
-- v3 OBJELERI (oncekilerin yerine gecer): siyah cam ekranlar, buyuk / detayli cop kovasi, kitaplik,
-- merdiven, radyator, klima; ici gecilebilir saklanma dolabi; sarkit avize
-- =====================================================================================================
local SCREEN_BLACK = rgb(10, 12, 16)
local function blackGlass(p)
	p.Reflectance = .22
	p:SetAttribute("Unbreakable", true)
	return p
end

-- ---------------------------------------------------------------------------------------- monitor (kapali, siyah cam)
function OBJ.Monitor(cf, par, o)
	o = o or {}
	local k = kit("Monitor", cf, par, true)
	local hc = o.col or C.deep
	k.b(-.6, .6, 0, .06, -.15, .55, hc, M.Metal)
	k.b(-.12, .12, .06, 1.3, .3, .42, C.alu, M.Metal)
	k.b(-.9, .9, .9, 2.05, .06, .3, hc, M.Metal)
	for i = 0, 3 do k.b(-.6 + i * .32, -.4 + i * .32, 1.75, 1.85, .3, .31, C.black, M.Metal) end
	blackGlass(k.b(-1.22, 1.22, .78, 2.17, -.04, .06, SCREEN_BLACK, M.Glass, { name = "Screen" }))
	k.b(-1.3, 1.3, 2.17, 2.25, -.05, .06, hc, M.Metal)
	k.b(-1.3, 1.3, .7, .78, -.05, .06, hc, M.Metal)
	k.b(-1.3, -1.22, .78, 2.17, -.05, .06, hc, M.Metal)
	k.b(1.22, 1.3, .78, 2.17, -.05, .06, hc, M.Metal)
	for i = 0, 2 do k.b(.7 + i * .12, .78 + i * .12, .67, .7, -.02, .04, C.black, M.Metal) end
	return k.m
end

-- ---------------------------------------------------------------------------------------- dizustu (kapali ekran)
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
	local lid = cf * CF(0, .08, .5) * ANG(RAD(15), 0, 0)
	B(k.m, lid, -.75, .75, 0, 1.0, -.05, 0, col, M.Metal, { nc = true })
	B(k.m, lid, -.7, .7, .06, .95, -.055, -.05, C.black, M.Metal, { nc = true })
	blackGlass(B(k.m, lid, -.66, .66, .1, .9, -.06, -.055, SCREEN_BLACK, M.Glass, { nc = true, name = "Screen" }))
	return k.m
end

-- ---------------------------------------------------------------------------------------- cop kovasi (buyuk, cubuklu, poşetli)
function OBJ.TrashBin(cf, par, o)
	o = o or {}
	local s = o.s or 1.25
	local k = kit("TrashBin", cf, par, false, s)
	local col = o.col or C.slate
	local rim = o.rim or C.chrome
	k.cy("y", 0, 0, 0, .06, 1.2, C.deep, M.Rubber)
	k.cy("y", 0, .06, 0, .08, 1.16, col, M.Metal)
	local n = 22
	for i = 0, n - 1 do
		local a = i * 2 * PI / n
		k.br(math.sin(a) * .55, .14 + .65, math.cos(a) * .55, .05, 1.3, .05, ANG(0, a, 0), col, M.Metal)
	end
	k.ring(0, 0, .575, .04, .14, .24, 12, rim, M.Metal)
	k.ring(0, 0, .575, .04, .72, .8, 12, rim, M.Metal)
	k.ring(0, 0, .5, .1, 1.44, 1.56, 12, rim, M.Metal)
	-- ic poset
	k.cy("y", 0, .14, 0, 1.26, 1.0, C.black, M.Fabric)
	k.ring(0, 0, .6, .03, 1.3, 1.56, 12, C.black, M.Fabric)
	k.ring(0, 0, .47, .16, 1.56, 1.6, 12, C.black, M.Fabric)
	return k.m
end

-- ---------------------------------------------------------------------------------------- kitaplik (luks, ceviz, iki bolmeli)
local BOOK_SETS = {
	{ rgb(92, 34, 40), rgb(30, 52, 86), rgb(34, 70, 56), rgb(120, 92, 52), rgb(52, 50, 60), rgb(150, 132, 104) },
	{ rgb(212, 204, 188), rgb(70, 86, 108), rgb(168, 176, 182), rgb(46, 56, 70), rgb(128, 140, 150), rgb(188, 170, 140) },
	{ rgb(110, 58, 44), rgb(84, 96, 72), rgb(196, 184, 160), rgb(60, 72, 96), rgb(140, 64, 56), rgb(40, 40, 44) },
	{ rgb(36, 60, 92), rgb(220, 214, 200), rgb(150, 40, 46), rgb(70, 110, 120), rgb(200, 160, 90), rgb(90, 90, 98) },
}
function OBJ.Bookshelf(cf, par, o)
	o = o or {}
	local k = kit("Bookshelf", cf, par, false, o.s or 1)
	local wd = o.col or rgb(74, 50, 36)
	local bk = o.back or C.navyP
	local rnd = lcg(o.seed or 7)
	local pal = BOOK_SETS[1 + ((o.seed or 7) % #BOOK_SETS)]
	local gold = C.brass
	local Wd, H = 3, 9
	-- govde
	k.b(-2.85, 2.85, 0, .4, -.62, .8, C.dark, M.Wood)
	k.b(-3, -2.85, 0, H - .3, -.8, .8, wd, M.Wood)
	k.b(2.85, 3, 0, H - .3, -.8, .8, wd, M.Wood)
	k.b(-2.85, 2.85, H - .45, H - .3, -.8, .8, wd, M.Wood)
	k.b(-3.12, 3.12, H - .3, H - .15, -.92, .84, wd, M.Wood)
	k.b(-3.24, 3.24, H - .15, H, -1.04, .88, wd, M.Wood)
	k.b(-2.85, 2.85, .4, .55, -.8, .8, wd, M.Wood)
	k.b(-2.85, 2.85, .55, H - .45, .7, .8, bk, M.Wood)
	k.b(-.06, .06, .55, H - .45, -.8, .7, wd, M.Wood)
	k.b(-3.0, -2.85, 0, .4, -.82, -.8, gold, M.Metal)
	k.b(2.85, 3.0, 0, .4, -.82, -.8, gold, M.Metal)
	local levels = { .55, 2.2, 3.85, 5.5, 7.15 }
	local BAYS = { { -2.85, -.06 }, { .06, 2.85 } }
	for li = 2, #levels do
		local y = levels[li]
		for _, b in ipairs(BAYS) do
			k.b(b[1], b[2], y - .12, y, -.8, .7, wd, M.Wood)
			k.b(b[1], b[2], y - .12, y, -.82, -.8, gold, M.Metal)
			k.b(b[1] + .1, b[2] - .1, y - .14, y - .12, -.62, -.5, C.winLit, M.Neon)
		end
	end
	-- ---- icerik yardimcilari (x imleci)
	local function book(x, y, w, h, d, c, band)
		local z1 = .68
		k.b(x, x + w, y, y + h, z1 - d, z1, c, M.Fabric)
		if band then
			k.b(x + .012, x + w - .012, y + h * .12, y + h * .12 + .03, z1 - d - .006, z1 - d, gold, M.Metal)
			k.b(x + .012, x + w - .012, y + h * .82, y + h * .82 + .03, z1 - d - .006, z1 - d, gold, M.Metal)
		end
		return x + w
	end
	local function row(x, xe, y, top, cnt, setCol)
		local i = 0
		while i < cnt do
			local w = .09 + rnd() * .12
			if x + w > xe then break end
			local h = math.min(top - y - .04, .95 + rnd() * .45)
			local d = .85 + rnd() * .3
			local c = setCol or pal[1 + math.floor(rnd() * #pal)]
			x = book(x, y, w, h, d, c, setCol ~= nil or rnd() < .35) + .004
			i = i + 1
		end
		return x
	end
	local function leaning(x, y, top, hn)
		local th = RAD(10 + rnd() * 8)
		local h = math.min(hn * .97, top - y - .1) / math.cos(th)
		local w = .12 + rnd() * .06
		local x0 = x + h * math.sin(th)
		local cx = x0 + w / 2 * math.cos(th) - h / 2 * math.sin(th)
		local cy = y + w / 2 * math.sin(th) + h / 2 * math.cos(th)
		k.br(cx, cy, .68 - .45, w, h, .9, ANG(0, 0, th), pal[1 + math.floor(rnd() * #pal)], M.Fabric)
		return x0 + w * math.cos(th) + .02
	end
	local function stack(x, y, top, n2, maxL)
		local yy = y
		local L = math.min(1.05 + rnd() * .2, (maxL or 9) - .16)
		for i = 1, n2 do
			local t = .09 + rnd() * .07
			local off = (rnd() - .5) * .12
			k.b(x + .06 + off, x + .06 + off + L, yy, yy + t, -.4, .62, pal[1 + math.floor(rnd() * #pal)], M.Fabric)
			yy = yy + t
		end
		return x + L + .2, yy
	end
	local function bookend(x, y, flip)
		if flip then
			k.b(x, x + .04, y, y + .62, -.42, .3, gold, M.Metal)
			k.b(x + .04, x + .34, y, y + .03, -.42, .3, gold, M.Metal)
			return x + .36
		end
		k.b(x - .3, x, y, y + .03, -.42, .3, gold, M.Metal)
		k.b(x, x + .04, y, y + .62, -.42, .3, gold, M.Metal)
		return x + .06
	end
	local function vase(x, y, top)
		local c = ({ C.frost, C.deep, rgb(160, 180, 176), rgb(196, 168, 150) })[1 + math.floor(rnd() * 4)]
		local h = math.min(top - y - .1, 1.0)
		k.cy("y", x, y, -.05, .05, .42, gold, M.Metal)
		k.cy("y", x, y + .05, -.05, h * .5, .58, c, M.Marble)
		k.cy("y", x, y + .05 + h * .5, -.05, h * .25, .44, c, M.Marble)
		k.cy("y", x, y + .05 + h * .75, -.05, h * .2, .24, c, M.Marble)
		k.cy("y", x, y + .05 + h * .95, -.05, .05, .32, c, M.Marble)
		return x + .4
	end
	local function globe(x, y)
		k.cy("y", x, y, -.05, .05, .5, wd, M.Wood)
		k.cy("y", x, y + .05, -.05, .25, .06, gold, M.Metal)
		k.ball(x, y + .3 + .3, -.05, .6, rgb(120, 150, 160), M.Marble)
		return x + .45
	end
	local function sculpture(x, y)
		k.b(x - .2, x + .2, y, y + .12, -.25, .15, C.deep, M.Marble)
		k.cy("y", x, y + .12, -.05, .32, .08, gold, M.Metal)
		k.ball(x, y + .44 + .14, -.05, .28, gold, M.Metal)
		return x + .3
	end
	local function frame(x, y)
		k.b(x, x + .7, y, y + .06, -.3, .1, C.deep, M.Wood)
		k.b(x, x + .7, y + .06, y + .9, .02, .1, C.deep, M.Wood)
		k.b(x + .08, x + .62, y + .14, y + .82, .0, .02, C.frost, M.Fabric)
		k.b(x + .15, x + .55, y + .22, y + .5, -.01, 0, rgb(150, 176, 186), M.Fabric)
		k.b(x + .15, x + .55, y + .5, y + .74, -.01, 0, rgb(206, 214, 216), M.Fabric)
		return x + .78
	end
	local function boxes(x, y, top, n2)
		local c = ({ C.frost, C.deep, rgb(176, 160, 136) })[1 + math.floor(rnd() * 3)]
		for i = 1, n2 do
			k.b(x, x + .34, y, y + math.min(1.05, top - y - .1), -.35, .62, c, M.Fabric)
			k.b(x + .1, x + .24, y + .6, y + .66, -.36, -.35, gold, M.Metal)
			x = x + .36
		end
		return x
	end
	local function smallPlant(x, y)
		k.cy("y", x, y, -.1, .35, .4, C.frost, M.Concrete)
		k.ball(x, y + .35 + .25, -.1, .5, C.leaf2, M.LeafyGrass, { nc = true })
		return x + .35
	end
	-- ---- bolmeler: her bolme farkli dizilis
	local patterns = o.patterns or {}
	local ci = 0
	for li = 1, #levels do
		local y = levels[li]
		local top = (li < #levels) and (levels[li + 1] - .16) or (H - .47)
		for bi, b in ipairs(BAYS) do
			ci = ci + 1
			local x0, x1 = b[1] + .06, b[2] - .06
			local p = patterns[ci] or (1 + math.floor(rnd() * 6))
			local x = x0
			if p == 1 then
				x = row(x, x1 - 1.5, y, top, 30)
				x = bookend(x + .02, y, true)
				local _, yy = stack(x, y, top, 3, x1 - x)
				if yy < top - .75 then sculpture(x + .6, yy) end
			elseif p == 2 then
				x = row(x, x0 + 1.0, y, top, 12)
				x = vase(x + .3, y, top)
				x = row(x + .1, x1, y, top, 12)
			elseif p == 3 then
				x = row(x, x0 + 1.4, y, top, 14)
				x = leaning(x, y, top, .95)
				x = globe(x + .3, y)
			elseif p == 4 then
				local yy
				x, yy = stack(x, y, top, 4, 1.3)
				if yy < top - .9 then smallPlant(x - .7, yy) end
				x = frame(x + .05, y)
				row(x + .05, x1, y, top, 6)
			elseif p == 5 then
				x = boxes(x, y, top, 3)
				x = row(x + .1, x1 - .5, y, top, 8)
				smallPlant(x + .25, y)
			else
				local sc = pal[1 + math.floor(rnd() * #pal)]
				x = bookend(x + .3, y, false)
				x = row(x, x1 - .4, y, top, 22, sc)
				bookend(x + .02, y, true)
			end
		end
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- seyyar merdiven (buyuk, tepsili)
function OBJ.StepLadder(cf, par, o)
	o = o or {}
	local k = kit("StepLadder", cf, par)
	local col = o.col or C.alu
	local cap = o.cap or C.slate
	local H = 6.3
	local th = math.atan(.88 / (H - .14))
	local L = (H - .16) / math.cos(th)
	local function zc(fb, y) return fb * (1.0 - (y - .13) * math.tan(th)) end
	for _, side in ipairs({ -1, 1 }) do
		for _, fb in ipairs({ -1, 1 }) do
			local cx = side * .72
			local zb = fb * 1.0
			local rot = ANG(-fb * th, 0, 0)
			local mid = V(cx, .13 + (L / 2) * math.cos(th), zb - fb * (L / 2) * math.sin(th))
			k.br(mid.X, mid.Y, mid.Z, .14, L, .11, rot, col, M.Metal)
			k.b(cx - .1, cx + .1, 0, .12, zb - .1, zb + .1, C.black, M.Rubber)
		end
	end
	-- basamaklar (on) + kaymaz seritler
	for _, y in ipairs({ 1.3, 2.55, 3.8, 5.05 }) do
		local z = zc(-1, y)
		k.b(-.65, .65, y - .06, y + .06, z - .24, z + .24, col, M.Metal)
		for r = -1, 1 do k.b(-.6, .6, y + .06, y + .08, z + r * .14 - .04, z + r * .14 + .04, C.black, M.Rubber) end
		k.b(-.65, .65, y - .22, y - .06, z + .2, z + .24, col, M.Metal)
	end
	-- arka capraz kirisler
	for _, y in ipairs({ 1.7, 3.7 }) do
		local z = zc(1, y + .05)
		k.b(-.65, .65, y, y + .1, z - .04, z + .04, col, M.Metal)
	end
	-- ust platform + tepsi + korkuluk
	local Ht = H - .01
	k.b(-.86, .86, Ht, Ht + .15, -.5, .5, cap, M.Metal)
	k.b(-.7, .7, Ht + .15, Ht + .2, -.38, .38, cap, M.Metal)
	k.b(-.7, .7, Ht + .2, Ht + .42, -.38, -.33, cap, M.Metal)
	k.b(-.7, .7, Ht + .2, Ht + .42, .33, .38, cap, M.Metal)
	k.b(-.7, -.65, Ht + .2, Ht + .42, -.33, .33, cap, M.Metal)
	k.b(.65, .7, Ht + .2, Ht + .42, -.33, .33, cap, M.Metal)
	k.b(-.2, .2, Ht + .2, Ht + .3, -.25, -.05, C.chrome, M.Metal)
	for _, sx in ipairs({ -1, 1 }) do
		local x0 = (sx < 0) and -.78 or .7
		k.b(x0, x0 + .08, Ht + .15, Ht + 1.6, .3, .38, col, M.Metal)
	end
	k.b(-.78, .78, Ht + 1.6, Ht + 1.7, .28, .4, col, M.Metal)
	k.b(-.7, .7, Ht + 1.3, Ht + 1.36, .32, .36, C.black, M.Rubber)
	-- yan acilma kollari
	for _, sx in ipairs({ -1, 1 }) do
		local x0 = (sx < 0) and -.83 or .79
		local yb = 2.9
		k.b(x0, x0 + .04, yb, yb + .1, zc(-1, yb + .05), zc(1, yb + .05), C.dark, M.Metal)
		k.cy("x", (sx < 0) and -.86 or .83, yb + .05, 0, .03, .14, C.chrome, M.Metal)
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- panel radyator (buyuk, profilli)
function OBJ.Radiator(cf, par, o)
	o = o or {}
	local k = kit("Radiator", cf, par)
	local W = o.w or 2.5
	local col = o.col or C.white
	local y0, y1 = .55, 3.05
	for _, x in ipairs({ -W + .5, W - .5 }) do k.b(x - .06, x + .06, y1 - .55, y1 - .25, -.3, 0, C.dark, M.Metal) end
	k.b(-W, W, y0, y1, -.42, -.3, col, M.Metal)
	k.b(-W, W, y0 + .1, y1 - .05, -.54, -.42, C.gray, M.Metal)
	k.b(-W, W, y0, y1, -.66, -.54, col, M.Metal)
	local ns = math.floor((y1 - y0 - .2) / .22)
	for i = 1, ns do
		local y = y0 + .1 + i * .22
		k.b(-W + .03, W - .03, y, y + .04, -.68, -.66, col, M.Metal)
	end
	k.b(-W - .05, -W, y0, y1 + .05, -.68, -.3, col, M.Metal)
	k.b(W, W + .05, y0, y1 + .05, -.68, -.3, col, M.Metal)
	local nsl = math.floor(2 * W / .3)
	local sw = (2 * W) / nsl
	for i = 0, nsl - 1 do
		local x = -W + i * sw + sw * .25
		k.b(x, x + sw * .5, y1, y1 + .05, -.66, -.3, col, M.Metal)
	end
	-- termostatik vana (sol) + kilit vanasi (sag) + boru
	local px = -W + .35
	k.cy("y", px, 0, -.48, .3, .14, C.chrome, M.Metal)
	k.b(px - .1, px + .1, .3, .5, -.58, -.38, C.chrome, M.Metal)
	k.cy("y", px, .5, -.48, .15, .1, C.chrome, M.Metal)
	k.cy("z", px, .4, -.86, .28, .26, C.white, M.Metal)
	k.cy("z", px, .4, -.9, .04, .28, C.lgray, M.Metal)
	k.cy("z", px, .4, -.95, .05, .2, C.white, M.Metal)
	local qx = W - .35
	k.cy("y", qx, 0, -.48, .3, .14, C.chrome, M.Metal)
	k.b(qx - .08, qx + .08, .3, .5, -.56, -.4, C.chrome, M.Metal)
	k.cy("y", qx, .5, -.48, .15, .1, C.chrome, M.Metal)
	k.cy("z", qx, .4, -.68, .12, .14, C.chrome, M.Metal)
	k.cy("x", W + .05, y1 - .2, -.48, .06, .07, C.chrome, M.Metal)
	return k.m
end

-- ---------------------------------------------------------------------------------------- duvar tipi klima (buyuk, detayli)
function OBJ.ACUnit(cf, par, o)
	o = o or {}
	local k = kit("ACUnit", cf, par)
	local wc, fc = C.white, C.porcelain
	k.b(-2.3, 2.3, -.6, .6, -.04, 0, C.lgray, M.Metal)
	k.b(-2.4, 2.4, -.35, .62, -.95, -.04, wc, M.Metal)
	k.b(-2.4, 2.4, -.2, .55, -1.05, -.95, fc, M.Metal)
	k.b(-2.4, 2.4, -.35, -.2, -1.0, -.95, wc, M.Metal)
	k.b(-2.4, 2.4, -.65, -.35, -.6, -.04, C.dark, M.Metal)
	k.b(-2.45, -2.4, -.65, .62, -1.05, -.04, wc, M.Metal)
	k.b(2.4, 2.45, -.65, .62, -1.05, -.04, wc, M.Metal)
	k.b(-2.4, -2.3, -.65, -.35, -1.05, -.6, wc, M.Metal)
	k.b(2.3, 2.4, -.65, -.35, -1.05, -.6, wc, M.Metal)
	k.b(-2.3, 2.3, -.65, -.6, -1.05, -.6, wc, M.Metal)
	for i = 0, 13 do
		local x = -2.15 + i * .32
		k.b(x, x + .03, -.6, -.35, -.95, -.6, C.lgray, M.Metal)
	end
	k.b(-2.3, 2.3, -.56, -.5, -1.12, -1.05, wc, M.Metal)
	-- ust emis izgarasi
	for i = 0, 6 do
		local z = -.9 + i * .12
		k.b(-2.3, 2.3, .62, .65, z, z + .05, C.lgray, M.Metal)
	end
	-- on panel ayrimi + gosterge
	k.b(-2.38, 2.38, .28, .3, -1.06, -1.05, C.lgray, M.Metal)
	k.b(1.4, 2.0, -.05, .12, -1.06, -1.05, C.dark, M.Metal)
	k.b(1.48, 1.52, .02, .06, -1.065, -1.06, C.paleBlue, M.Neon)
	-- boru kanali (duvar boyunca asagi) + drenaj
	local drop = o.drop or 3
	k.b(2.45, 2.9, -.25, .15, -.3, 0, wc, M.Metal)
	k.b(2.9, 3.25, -drop, .15, -.3, 0, wc, M.Metal)
	k.b(2.88, 3.27, -drop - .08, -drop, -.32, 0, C.lgray, M.Metal)
	k.b(2.88, 3.27, .15, .2, -.32, 0, C.lgray, M.Metal)
	return k.m
end

-- ---------------------------------------------------------------------------------------- saklanma dolabi (kapaklar kapali, icinden gecilir)
function OBJ.Wardrobe(cf, par, o)
	o = o or {}
	local k = kit("HidingWardrobe", cf, par)
	local col = o.col or C.paleBlue
	local hcol = o.trim or C.coolGray
	k.b(-2.85, 2.85, 0, .3, -1.75, 1.8, C.slate, M.Metal)
	k.b(-2.85, 2.85, .3, .45, -1.8, 1.8, col, M.Wood)
	k.b(-3.0, -2.85, 0, 8.4, -1.8, 1.9, col, M.Wood)
	k.b(2.85, 3.0, 0, 8.4, -1.8, 1.9, col, M.Wood)
	k.b(-2.85, 2.85, .3, 8.25, 1.8, 1.9, col, M.Wood)
	k.b(-2.85, 2.85, 8.25, 8.4, -1.8, 1.8, col, M.Wood)
	k.b(-3.05, 3.05, 8.4, 8.6, -1.95, 1.95, hcol, M.Wood)
	k.b(-2.85, 2.85, 7.6, 7.7, .2, 1.8, col, M.Wood)
	k.cy("x", -2.85, 7.2, .9, 5.7, .1, C.chrome, M.Metal)
	k.b(2.1, 2.3, 6.9, 7.15, .5, 1.3, C.alu, M.Metal, { nc = true })
	k.b(1.85, 2.55, 4.4, 6.9, .55, 1.25, o.coat or C.navyP, M.Fabric, { nc = true })
	k.b(-2.4, -2.2, 6.9, 7.15, .5, 1.3, C.alu, M.Metal, { nc = true })
	k.b(-2.65, -1.95, 3.9, 6.9, .55, 1.25, o.coat2 or C.coolGray, M.Fabric, { nc = true })
	-- kapaklar: sabit, kapali, gecirgen (oyuncu kapagin icinden gecip saklanir)
	local nc = { nc = true }
	for _, sx in ipairs({ -1, 1 }) do
		local xa, xb = (sx < 0) and -2.85 or .005, (sx < 0) and -.005 or 2.85
		local z0, z1 = -1.95, -1.8
		k.b(xa, xb, .45, 8.25, z0, z1, col, M.Wood, { nc = true, name = "HideDoor" })
		local ix0, ix1 = xa + .25, xb - .25
		k.b(ix0, ix1, 7.75, 7.85, z0 - .03, z0, hcol, M.Wood, nc)
		k.b(ix0, ix1, .85, .95, z0 - .03, z0, hcol, M.Wood, nc)
		k.b(ix0, ix0 + .1, .95, 7.75, z0 - .03, z0, hcol, M.Wood, nc)
		k.b(ix1 - .1, ix1, .95, 7.75, z0 - .03, z0, hcol, M.Wood, nc)
		-- havalandirma panjuru (ust bolum)
		for i = 0, 5 do
			local y = 6.0 + i * .26
			k.b(ix0 + .2, ix1 - .2, y, y + .1, z0 - .02, z0, hcol, M.Wood, nc)
		end
		local hx = (sx < 0) and (xb - .12) or (xa + .12)
		k.b(hx - .02, hx + .02, 3.7, 3.8, z0 - .1, z0, C.brass, M.Metal, nc)
		k.b(hx - .02, hx + .02, 5.1, 5.2, z0 - .1, z0, C.brass, M.Metal, nc)
		k.b(hx - .03, hx + .03, 3.7, 5.2, z0 - .16, z0 - .1, C.brass, M.Metal, nc)
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- sarkit avize (pirinc, tavana asili; cf = tavan alt yuzu)
function OBJ.Pendant(cf, par, o)
	o = o or {}
	local k = kit("PendantLight", cf, par, true)
	local drop = o.drop or 3.2
	k.cy("y", 0, -.12, 0, .12, .7, C.brass, M.Metal)
	k.cy("y", 0, -.12 - drop, 0, drop, .06, C.brass, M.Metal, { nc = true })
	local y = -.12 - drop
	k.cy("y", 0, y - .2, 0, .2, .3, C.brass, M.Metal)
	k.cy("y", 0, y - .35, 0, .15, .7, C.brass, M.Metal)
	k.cy("y", 0, y - .5, 0, .15, 1.2, C.brass, M.Metal)
	k.cy("y", 0, y - .62, 0, .12, 1.6, C.brass, M.Metal)
	local bulb = k.cy("y", 0, y - .66, 0, .04, 1.5, C.winLit, M.Neon)
	if CONFIG.Lights then
		local l = Instance.new("PointLight")
		l.Range = 11.2
		l.Brightness = .56
		NLIGHT = NLIGHT + 1
		l.Color = Color3.fromRGB(255, 236, 206)
		l.Shadows = false
		l.Parent = bulb
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- yangin tupu (buyuk, detayli; duvar z = 0)
function OBJ.Extinguisher(cf, par, o)
	o = o or {}
	local k = kit("Extinguisher", cf, par, false, o.s or 1.35)
	local red, zc = rgb(176, 34, 32), -.38
	-- duvar braketi + alt besik
	k.b(-.3, .3, 1.75, 3.95, -.06, 0, C.dark, M.Metal)
	k.b(-.26, .26, 1.75, 1.85, -.74, -.06, C.dark, M.Metal)
	k.b(-.26, -.2, 1.85, 2.05, -.74, -.66, C.dark, M.Metal)
	k.b(.2, .26, 1.85, 2.05, -.74, -.66, C.dark, M.Metal)
	k.b(-.12, .12, 3.7, 3.82, -.1, -.06, C.dark, M.Metal)
	-- govde
	k.cy("y", 0, 1.85, zc, .06, .58, C.black, M.Rubber)
	k.cy("y", 0, 1.91, zc, .6, .6, red, M.Metal)
	k.cy("y", 0, 2.51, zc, .5, .6, C.frost, M.Metal)
	k.cy("y", 0, 3.01, zc, .3, .6, red, M.Metal)
	k.cy("y", 0, 3.31, zc, .09, .54, red, M.Metal)
	k.cy("y", 0, 3.4, zc, .08, .42, red, M.Metal)
	k.cy("y", 0, 3.48, zc, .12, .28, C.chrome, M.Metal)
	-- vana, kollar, emniyet pimi
	k.b(-.11, .11, 3.6, 3.85, zc - .12, zc + .12, C.chrome, M.Metal)
	k.b(-.06, .06, 3.85, 3.9, zc - .55, zc + .12, C.black, M.Metal)
	k.b(-.08, .08, 3.9, 4.0, zc + .02, zc + .12, C.chrome, M.Metal)
	k.b(-.05, .05, 4.0, 4.04, zc - .55, zc + .12, C.black, M.Metal)
	k.cy("x", .11, 3.95, zc - .2, .05, .04, C.yellow, M.Metal)
	k.cy("x", .16, 3.95, zc - .2, .02, .18, C.yellow, M.Metal)
	k.b(-.02, .02, 3.9, 3.93, zc - .3, zc - .26, C.green, M.Fabric)
	-- basinc gostergesi (rakamsiz)
	k.cy("z", 0, 3.74, zc - .18, .06, .22, C.chrome, M.Metal)
	k.cy("z", 0, 3.74, zc - .19, .01, .17, C.frost, M.Metal)
	k.b(-.04, .03, 3.735, 3.745, zc - .2, zc - .19, C.red, M.Metal)
	k.b(.03, .07, 3.76, 3.79, zc - .2, zc - .19, C.green, M.Metal)
	-- hortum + nozul
	k.b(.11, .48, 3.66, 3.74, zc - .04, zc + .04, C.black, M.Rubber)
	k.b(.4, .48, 2.3, 3.66, zc - .04, zc + .04, C.black, M.Rubber)
	k.cy("y", .44, 2.1, zc, .2, .12, C.black, M.Rubber)
	k.cy("y", .44, 1.95, zc, .15, .18, C.dark, M.Rubber)
	return k.m
end

-- ---------------------------------------------------------------------------------------- kagit imha makinesi (buyuk, detayli)
function OBJ.Shredder(cf, par, o)
	o = o or {}
	local k = kit("Shredder", cf, par, false, o.s or 1.25)
	local body, dk = o.col or C.anthracite, C.dark
	for _, x in ipairs({ -.42, .42 }) do
		for _, z in ipairs({ -.3, .3 }) do
			k.cy("x", x - .05, .07, z, .1, .14, C.black, M.Rubber)
			k.b(x - .06, x + .06, .14, .2, z - .06, z + .06, C.chrome, M.Metal)
		end
	end
	k.b(-.55, .55, .2, .28, -.42, .42, dk, M.Metal)
	k.b(-.55, .55, .28, 1.8, -.42, .42, body, M.Metal)
	-- cekmece kapagi: cerceve + seffaf pencere + icinde kirpintilar
	k.b(-.5, .5, .34, 1.62, -.45, -.42, body, M.Metal)
	k.b(-.24, .24, .7, 1.3, -.46, -.45, C.black, M.Metal, { tr = .35 })
	k.b(-.2, .2, .72, 1.0, -.47, -.46, C.paper, M.Fabric, { tr = .2 })
	k.b(-.3, .3, 1.42, 1.5, -.53, -.45, C.chrome, M.Metal)
	k.b(-.48, .48, 1.64, 1.66, -.43, -.42, C.black, M.Metal)
	-- yan havalandirma yariklari
	for i = 0, 5 do
		local y = .55 + i * .16
		k.b(.55, .57, y, y + .06, -.25, .25, C.black, M.Metal)
		k.b(-.57, -.55, y, y + .06, -.25, .25, C.black, M.Metal)
	end
	-- kesme kafasi
	k.b(-.6, .6, 1.8, 2.05, -.46, .46, dk, M.Metal)
	k.b(-.56, .56, 2.05, 2.12, -.42, .42, dk, M.Metal)
	k.b(-.42, .42, 2.12, 2.13, -.06, .06, C.black, M.Metal)
	k.b(-.42, .42, 2.12, 2.14, -.1, -.06, C.chrome, M.Metal)
	k.b(-.42, .42, 2.12, 2.14, .06, .1, C.chrome, M.Metal)
	-- kontrol paneli (yazisiz)
	k.b(.2, .5, 2.12, 2.14, -.38, -.14, C.black, M.Metal)
	for i, c in ipairs({ C.paleBlue, C.frost, C.frost }) do
		k.cy("y", .26 + (i - 1) * .1, 2.14, -.26, .03, .07, c, M.Metal)
	end
	k.b(.43, .46, 2.14, 2.15, -.37, -.34, C.green, M.Neon)
	k.b(.43, .46, 2.14, 2.15, -.18, -.15, rgb(200, 60, 50), M.Metal)
	-- kagit: yarisi girmis bir sayfa + seritler
	k.b(-.3, .3, 2.13, 2.75, -.015, .015, C.paper, M.Fabric)
	for i = 0, 3 do
		local x = -.38 + i * .2
		k.b(x, x + .05, 2.13, 2.3 + (i % 2) * .12, .02, .04, C.paper, M.Fabric)
	end
	-- arka: guc kablosu
	k.b(.3, .38, 1.6, 1.68, .42, .5, C.black, M.Rubber)
	k.b(.3, .38, 0, 1.68, .5, .58, C.black, M.Rubber)
	k.b(.3, 1.1, 0, .05, .58, .66, C.black, M.Rubber)
	return k.m
end

-- ---------------------------------------------------------------------------------------- pisuvar (detayli porselen + fotoselli yikama valfi + cam bolme)
function OBJ.Urinal(cf, par, o)
	o = o or {}
	local k = kit("Urinal", cf, par, false, o.s or 1.1)
	local ce, ch = C.porcelain, C.chrome
	k.chb(-.6, .6, 1.9, 4.5, -.12, 0, .1, ce, M.Marble)
	k.chb(-.7, .7, 2.0, 2.15, -1.3, -.12, .4, ce, M.Marble)
	k.chb(-.66, .66, 2.15, 2.6, -1.2, -.12, .38, ce, M.Marble)
	k.chb(-.64, .64, 2.6, 3.6, -1.05, -.12, .34, ce, M.Marble)
	k.chb(-.6, .6, 3.6, 4.2, -.9, -.12, .3, ce, M.Marble)
	k.chb(-.55, .55, 4.2, 4.4, -.75, -.12, .26, ce, M.Marble)
	-- ic hazne, gider, koku tableti
	k.b(-.28, .28, 2.62, 3.5, -1.07, -1.05, rgb(226, 230, 232), M.Marble)
	k.cy("y", 0, 2.6, -1.13, .02, .14, ch, M.Metal)
	for i = -1, 1 do k.b(i * .04 - .01, i * .04 + .01, 2.62, 2.625, -1.18, -1.08, C.dark, M.Metal) end
	k.cy("y", .3, 2.6, -1.12, .03, .09, C.paleBlue, M.Fabric)
	-- yan montaj civata kapaklari
	k.cy("x", .6, 3.9, -.5, .04, .1, ch, M.Metal)
	k.cy("x", -.64, 3.9, -.5, .04, .1, ch, M.Metal)
	-- yikama valfi
	k.cy("y", 0, 4.4, -.3, .25, .12, ch, M.Metal)
	k.cy("y", 0, 4.65, -.3, .08, .17, ch, M.Metal)
	k.cy("y", 0, 4.73, -.3, .45, .11, ch, M.Metal)
	k.chb(-.15, .15, 5.18, 5.5, -.45, -.15, .06, ch, M.Metal)
	k.b(-.07, .07, 5.32, 5.4, -.47, -.45, C.black, M.Metal, { ref = .2 })
	k.b(.02, .04, 5.35, 5.37, -.48, -.47, C.red, M.Neon)
	k.cy("z", 0, 5.34, -.15, .11, .1, ch, M.Metal)
	k.cy("z", 0, 5.34, -.04, .04, .22, ch, M.Metal)
	k.b(.15, .25, 5.3, 5.38, -.32, -.24, ch, M.Metal)
	k.b(.25, .45, 5.26, 5.42, -.36, -.2, ch, M.Metal)
	k.cy("z", .35, 5.34, -.4, .04, .08, ch, M.Metal)
	k.cy("z", .35, 5.34, -.2, .16, .1, ch, M.Metal)
	-- zemin gideri
	k.b(-.2, .2, 0, .01, -1.2, -.8, ch, M.Metal)
	if o.divider ~= false then
		k.b(1.0, 1.06, 1.6, 5.4, -2.0, -.12, o.col or C.tileB, M.Glass, { tr = .35, ref = .05 })
		k.b(.96, 1.1, 1.5, 5.5, -.12, 0, ch, M.Metal)
		k.cy("z", 1.03, 5.45, -2.0, 1.88, .1, ch, M.Metal)
		k.cy("y", 1.03, 1.52, -2.05, 3.88, .1, ch, M.Metal)
		k.b(1.0, 1.06, 1.52, 1.6, -2.0, -.12, ch, M.Metal)
		k.b(1.06, 1.065, 2.6, 4.4, -1.9, -.22, C.frost, M.Metal, { tr = .5 })
		k.b(.995, 1.0, 2.6, 4.4, -1.9, -.22, C.frost, M.Metal, { tr = .5 })
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- kagit havlu dispenseri (detayli; duvar z = 0)
function OBJ.TowelDispenser(cf, par, o)
	o = o or {}
	local k = kit("TowelDispenser", cf, par, false, o.s or 1.15)
	k.b(-.65, .65, -.85, .85, -.03, 0, C.dark, M.Metal)
	k.chb(-.6, .6, -.8, .8, -.5, -.03, .1, C.frost, M.Metal)
	k.b(-.5, .5, .55, .57, -.51, -.5, C.lgray, M.Metal)
	-- seviye penceresi + icindeki kagit
	k.b(-.26, .26, -.22, .32, -.51, -.5, C.paper, M.Fabric)
	k.b(-.3, .3, -.25, .35, -.52, -.51, C.slate, M.Metal, { tr = .35 })
	k.b(-.33, .33, .35, .38, -.53, -.5, C.lgray, M.Metal)
	k.b(-.33, .33, -.28, -.25, -.53, -.5, C.lgray, M.Metal)
	k.b(-.33, -.3, -.25, .35, -.53, -.5, C.lgray, M.Metal)
	k.b(.3, .33, -.25, .35, -.53, -.5, C.lgray, M.Metal)
	-- itme kolu
	k.b(-.4, .4, -.72, -.58, -.56, -.5, C.alu, M.Metal)
	k.b(-.36, .36, -.68, -.62, -.57, -.56, C.lgray, M.Metal)
	-- cikis yarigi + sarkan havlular
	k.b(-.45, .45, -.83, -.8, -.45, -.15, C.black, M.Metal)
	k.b(-.3, .3, -1.3, -.83, -.32, -.3, C.paper, M.Fabric)
	k.b(-.28, .28, -1.1, -.83, -.3, -.28, C.paper, M.Fabric)
	-- kilit
	k.cy("z", 0, .68, -.53, .03, .14, C.chrome, M.Metal)
	k.b(-.01, .01, .64, .72, -.535, -.53, C.dark, M.Metal)
	-- ust havalandirma yariklari + yan mentese pimleri
	for i = 0, 3 do k.b(-.4 + i * .22, -.28 + i * .22, .8, .81, -.4, -.15, C.dark, M.Metal) end
	for _, y in ipairs({ -.5, .4 }) do k.cy("y", .63, y, -.42, .2, .06, C.chrome, M.Metal) end
	return k.m
end

-- =====================================================================================================
-- EV OBJELERI 1: oturma grubu, sehpalar, TV duvari, hali, aydinlatma
-- Yerel cerceve: y = 0 oturdugu yuzey, objeler -Z yonune bakar (sirt +Z). Duvar objelerinde z = 0 duvar yuzu.
-- =====================================================================================================
local RUG = .04

-- ---------------------------------------------------------------------------------------- moduler L kanepe
-- o.w uzunluk (x), o.d derinlik, o.chaise = "L" / "R" (sezlong ucu), o.cl sezlong uzunlugu
function OBJ.LSofa(cf, par, o)
	o = o or {}
	local k = kit("Sofa", cf, par)
	local w, d = o.w or 14, o.d or 3.8
	local col, cush = o.col or H.boucle, o.cush or o.col or H.boucle
	local base = o.base or H.charcoal
	local fab = o.mat or M.Fabric
	local hw, hd = w / 2, d / 2
	local ch, cl = o.chaise, o.cl or 4.4
	local cx0, cx1
	if ch == "L" then cx0, cx1 = -hw, -hw + 3.6 elseif ch == "R" then cx0, cx1 = hw - 3.6, hw end
	-- gizli kaide (koyu, iceri cekik)
	k.b(-hw + .3, hw - .3, 0, .35, -hd + .3, hd - .3, base, M.Wood)
	-- govde
	k.b(-hw, hw, .35, 1.5, -hd, hd, col, fab)
	if ch then
		k.b(cx0 + .3, cx1 - .3, 0, .35, -hd - cl + .3, -hd + .3, base, M.Wood)
		k.b(cx0, cx1, .35, 1.5, -hd - cl, -hd, col, fab)
	end
	-- kolcaklar (sezlong ucunda kol yok)
	local armL, armR = ch ~= "L", ch ~= "R"
	local ax0 = armL and (-hw + .9) or -hw
	local ax1 = armR and (hw - .9) or hw
	if armL then k.b(-hw, -hw + .9, 1.5, 2.7, -hd, hd - .6, col, fab) end
	if armR then k.b(hw - .9, hw, 1.5, 2.7, -hd, hd - .6, col, fab) end
	-- sirtlik govdesi
	k.b(-hw, hw, 1.5, 3.7, hd - .6, hd, col, fab)
	-- oturma minderleri
	local function seats(a0, a1, z0, z1)
		local n = math.max(1, math.floor((a1 - a0) / 3.4 + .5))
		local pw = (a1 - a0) / n
		for i = 0, n - 1 do
			k.b(a0 + i * pw + .03, a0 + (i + 1) * pw - .03, 1.5, 2.15, z0, z1, cush, fab)
		end
	end
	local sz1 = hd - 1.32
	if ch == "L" then
		seats(cx1, ax1, -hd + .05, sz1)
		k.b(cx0 + .05, cx1 - .03, 1.5, 2.15, -hd - cl + .05, sz1, cush, fab)
	elseif ch == "R" then
		seats(ax0, cx0, -hd + .05, sz1)
		k.b(cx0 + .03, cx1 - .05, 1.5, 2.15, -hd - cl + .05, sz1, cush, fab)
	else
		seats(ax0, ax1, -hd + .05, sz1)
	end
	-- sirt minderleri
	local n = math.max(1, math.floor((ax1 - ax0) / 3.4 + .5))
	local pw = (ax1 - ax0) / n
	for i = 0, n - 1 do
		k.b(ax0 + i * pw + .04, ax0 + (i + 1) * pw - .04, 1.5, 3.45, hd - 1.3, hd - .62, cush, fab)
	end
	-- dekoratif yastiklar
	local pc = o.pillows or { H.sand, H.taupe, H.linen, H.clay }
	local px = { ax0 + .5, ax0 + 2.3, ax1 - 3.9, ax1 - 2.1 }
	for i, x in ipairs(px) do
		k.b(x, x + 1.5, 2.15, 3.25, hd - 1.72, hd - 1.32, pc[((i - 1) % #pc) + 1], M.Fabric)
	end
	-- sezlong ustunde katlanmis ortu
	if ch then
		local tx0, tx1 = cx0 + .3, cx1 - .3
		k.b(tx0, tx1, 2.15, 2.27, -hd - cl + 1.0, -hd - cl + 2.6, o.throw or H.taupe, M.Fabric)
		k.b(tx0, tx1, 2.27, 2.33, -hd - cl + 1.1, -hd - cl + 2.5, o.throw or H.taupe, M.Fabric)
	elseif armR then
		k.b(hw - .9, hw, 2.7, 2.78, -hd + .4, -hd + 2.2, o.throw or H.taupe, M.Fabric)
		k.b(hw, hw + .06, 1.6, 2.78, -hd + .4, -hd + 2.2, o.throw or H.taupe, M.Fabric)
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- yuvarlak hatli bukle berjer
function OBJ.Armchair(cf, par, o)
	o = o or {}
	local k = kit("Armchair", cf, par)
	local col = o.col or H.boucle
	k.chb(-1.45, 1.45, 0, .25, -1.35, 1.35, .45, o.base or H.charcoal, M.Wood)
	k.chb(-1.85, 1.85, .25, 1.4, -1.75, 1.75, .7, col, M.Fabric)
	k.chb(-1.15, 1.15, 1.4, 2.0, -1.6, .8, .35, col, M.Fabric)
	k.chb(-1.85, 1.85, 1.4, 3.3, .8, 1.75, .45, col, M.Fabric)
	k.b(-1.85, -1.15, 1.4, 2.75, -1.45, .8, col, M.Fabric)
	k.b(1.15, 1.85, 1.4, 2.75, -1.45, .8, col, M.Fabric)
	k.b(-1.85, -1.15, 2.75, 2.85, -1.35, .8, col, M.Fabric)
	k.b(1.15, 1.85, 2.75, 2.85, -1.35, .8, col, M.Fabric)
	-- bel yastigi
	k.b(-.8, .8, 2.0, 2.9, .45, .8, o.pillow or H.sand, M.Fabric)
	return k.m
end

-- ---------------------------------------------------------------------------------------- traverten silindir orta sehpa (ustunde kitap, mum)
function OBJ.DrumTable(cf, par, o)
	o = o or {}
	local k = kit("CoffeeTable", cf, par)
	local d = o.d or 4.6
	local col = o.col or rgb(214, 196, 168)
	k.cy("y", 0, 0, 0, .15, d - .5, H.charcoal, M.Wood)
	k.cy("y", 0, .15, 0, 1.25, d - .1, col, M.Limestone)
	k.cy("y", 0, 1.4, 0, .22, d, col, M.Limestone)
	local y = 1.62
	-- kitap yigini
	local bc = { H.taupe, H.ivory, H.walnut }
	for i, c in ipairs(bc) do
		local t = .14
		k.b(-1.3 + i * .03, -.1 - i * .03, y + (i - 1) * t, y + i * t, -.6 + i * .02, .5 - i * .02, c, M.Fabric)
		k.b(-1.3 + i * .03 + .05, -.1 - i * .03, y + (i - 1) * t + .02, y + i * t - .02, .5 - i * .02, .52 - i * .02, H.ivory, M.Fabric)
	end
	-- seramik heykel (dugum) + iki mum
	k.ball(-.7, y + .42 + .25, -.05, .5, H.ivory, M.Marble)
	k.cy("y", .6, y, -.3, .55, .36, H.ivory, M.Marble)
	k.cy("y", .6, y + .55, -.3, .02, .3, H.glow, M.Neon)
	k.cy("y", 1.1, y, .2, .4, .36, H.ivory, M.Marble)
	k.cy("y", 1.1, y + .4, .2, .02, .3, H.glow, M.Neon)
	return k.m
end

-- ---------------------------------------------------------------------------------------- ic ice iki yuvarlak sehpa (siyah cam ust, pirinc halka ayak)
function OBJ.NestTables(cf, par, o)
	o = o or {}
	local k = kit("NestTables", cf, par)
	local top = o.top or H.marbleK
	local function tbl(cx, cz, d, h)
		for _, a in ipairs({ 0, 2 * PI / 3, 4 * PI / 3 }) do
			k.cy("y", cx + math.sin(a) * (d / 2 - .45), 0, cz + math.cos(a) * (d / 2 - .45), h - .3, .14, H.brass, M.Metal)
		end
		k.cy("y", cx, h - .3, cz, .12, d - .2, H.brass, M.Metal)
		k.cy("y", cx, h - .18, cz, .18, d, top, M.Marble, { ref = .15 })
		return h
	end
	local h1 = tbl(0, 0, 3.6, 1.9)
	tbl(2.6, -1.6, 2.6, 1.3)
	-- tabak + meyve
	k.cy("y", -.3, h1, .2, .1, 1.6, H.walnut, M.Wood)
	k.ball(-.55, h1 + .1 + .2, .15, .4, rgb(196, 120, 64), M.Fabric)
	k.ball(-.05, h1 + .1 + .2, .35, .4, rgb(204, 160, 72), M.Fabric)
	return k.m
end

-- ---------------------------------------------------------------------------------------- mermer yan sehpa
function OBJ.SideTable(cf, par, o)
	o = o or {}
	local k = kit("SideTable", cf, par)
	k.cy("y", 0, 0, 0, .12, 1.4, H.marbleW, M.Marble)
	k.cy("y", 0, .12, 0, 2.0, .7, H.marbleW, M.Marble)
	k.cy("y", 0, 2.12, 0, .14, 1.9, H.brass, M.Metal)
	k.cy("y", 0, 2.26, 0, .06, 1.8, H.marbleK, M.Marble, { ref = .1 })
	if o.vase ~= false then
		k.cy("y", .2, 2.32, .1, .7, .44, H.ivory, M.Marble)
		k.cy("y", .2, 3.02, .1, .2, .2, H.ivory, M.Marble)
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- ahsap citali TV duvari + yuzer konsol + TV (z = 0 duvar yuzu)
function OBJ.TVWall(cf, par, o)
	o = o or {}
	local k = kit("TVWall", cf, par)
	local w, h = o.w or 16, o.h or 13.4
	local wood = o.wood or H.oak
	local hw = w / 2
	k.b(-hw, hw, 0, h, -.1, 0, H.walnutD, M.Wood)
	local sw, gap = .32, .22
	local n = math.floor((w + gap) / (sw + gap))
	local x0 = -((n * sw + (n - 1) * gap) / 2)
	for i = 0, n - 1 do
		local x = x0 + i * (sw + gap)
		k.b(x, x + sw, 0, h, -.36, -.1, wood, M.Wood)
	end
	-- TV (siyah cam, kirilmaz) + ince cerceve
	local tw, th, ty = o.tvw or 8.4, o.tvh or 4.8, o.tvy or 4.4
	k.b(-tw / 2, tw / 2, ty, ty + th, -.62, -.36, H.black, M.Metal)
	local s = k.b(-tw / 2 + .08, tw / 2 - .08, ty + .08, ty + th - .08, -.66, -.62, rgb(10, 12, 14), M.Glass, { name = "TVScreen" })
	s.Reflectance = .25
	s:SetAttribute("Unbreakable", true)
	-- yuzer konsol (cekmeceli, alt yuzunde gizli LED)
	local cw = o.cw or 12
	k.b(-cw / 2, cw / 2, 1.3, 2.6, -2.2, -.36, H.walnut, M.Wood)
	for i = 0, 2 do
		local a = -cw / 2 + .1 + i * (cw - .2) / 3
		local b2 = a + (cw - .2) / 3 - .06
		k.b(a, b2, 1.4, 2.5, -2.24, -2.2, H.walnut, M.Wood)
		k.b(a + .4, b2 - .4, 2.38, 2.44, -2.28, -2.24, H.black, M.Metal)
	end
	k.b(-cw / 2 + .2, cw / 2 - .2, 1.26, 1.3, -2.0, -.6, H.glow, M.Neon)
	-- konsol ustu: seramik vazo, kitap, soundbar
	k.b(-2.6, 2.6, 2.6, 2.9, -1.1, -.6, H.charcoal, M.Fabric)
	k.b(-4.75, -4.05, 2.6, 4.0, -1.65, -.95, H.ivory, M.Marble)
	k.b(-4.55, -4.25, 4.0, 4.25, -1.45, -1.15, H.ivory, M.Marble)
	k.b(3.4, 4.9, 2.6, 2.75, -1.9, -.8, H.taupe, M.Fabric)
	k.b(3.45, 4.85, 2.75, 2.9, -1.85, -.85, H.ivory, M.Fabric)
	return k.m
end

-- ---------------------------------------------------------------------------------------- hali (kenar bantli)
function OBJ.Rug(cf, par, o)
	o = o or {}
	local k = kit("Rug", cf, par, true)
	local w, d = o.w or 12, o.d or 9
	local col, bor = o.col or H.linen, o.border or o.col or H.linen
	local bw = o.bw or .35
	k.b(-w / 2 + bw, w / 2 - bw, 0, RUG, -d / 2 + bw, d / 2 - bw, col, M.Fabric)
	k.b(-w / 2, w / 2, 0, RUG, -d / 2, -d / 2 + bw, bor, M.Fabric)
	k.b(-w / 2, w / 2, 0, RUG, d / 2 - bw, d / 2, bor, M.Fabric)
	k.b(-w / 2, -w / 2 + bw, 0, RUG, -d / 2 + bw, d / 2 - bw, bor, M.Fabric)
	k.b(w / 2 - bw, w / 2, 0, RUG, -d / 2 + bw, d / 2 - bw, bor, M.Fabric)
	return k.m
end

-- ---------------------------------------------------------------------------------------- yay ayakli lambader (mermer taban; parca uclari kure eklemlere tegettir)
-- kirik cizgi boru: eklem yerlerinde parcalar ic kosede birlesir (gonye kisaltmasi), ust uste binmez
local function chain(k, pts, d, col, mat)
	local us = {}
	for i = 1, #pts - 1 do us[i] = (pts[i + 1] - pts[i]).Unit end
	local function cut(i) -- i. eklem (pts[i]) icin kisaltma
		if i <= 1 or i >= #pts then return 0 end
		local c = math.clamp(us[i - 1]:Dot(us[i]), -1, 1)
		local a = math.acos(c)
		if a < 1e-3 then return 0 end
		return (d / 2) * math.tan(a / 2) * 1.42 + .004
	end
	for i = 1, #pts - 1 do
		local u = us[i]
		local pa, pb = pts[i] + u * cut(i), pts[i + 1] - u * cut(i + 1)
		local mid = (pa + pb) / 2
		local len = (pb - pa).Magnitude
		local pp = u:Cross(V(0, 1, 0))
		if pp.Magnitude < 1e-3 then pp = u:Cross(V(1, 0, 0)) end
		local rot = CFrame.fromMatrix(V(), u, pp.Unit)
		k.br(mid.X, mid.Y, mid.Z, len, d, d, rot, col, mat, { shape = "Cyl" })
	end
	return us[#us]
end
-- yesillik kuresinin dal ucuna (oktagon yaklasimiyla) degmeden konacagi mesafe
local function capDist(u, r, rad)
	local h = math.sqrt(u.X * u.X + u.Z * u.Z)
	return r * 1.09 / math.max(h, math.abs(u.Y)) + (rad or .06) * 1.5 + .02
end
function OBJ.ArcLamp(cf, par, o)
	o = o or {}
	local k = kit("ArcLamp", cf, par)
	k.b(-.8, .8, 0, .9, -.8, .8, H.marbleK, M.Marble)
	local R = (o.reach or 6) / 2
	local pts = { V(0, .9, 0), V(0, 7.2, 0) }
	for i = 1, 8 do
		local t = i / 8 * PI
		table.insert(pts, V(0, 7.2 + R * math.sin(t), -R * (1 - math.cos(t))))
	end
	table.insert(pts, V(0, 6.9, -2 * R))
	chain(k, pts, .14, H.black, M.Metal)
	local e = pts[#pts]
	-- kubbe abajur
	k.cy("y", e.X, e.Y - .2, e.Z, .2, .3, H.black, M.Metal)
	k.cy("y", e.X, e.Y - .6, e.Z, .4, 1.4, H.black, M.Metal)
	k.cy("y", e.X, e.Y - .85, e.Z, .25, 2.2, H.black, M.Metal)
	local bulb = k.cy("y", e.X, e.Y - .89, e.Z, .04, 1.8, H.glow, M.Neon)
	if o.light ~= false then addLight(bulb, Enum.NormalId.Bottom, 16, .9, H.glow, 120) end
	return k.m
end

-- ---------------------------------------------------------------------------------------- halka avize (pirinc halkalar, ic yuzde LED; cf = tavan alt yuzu)
function OBJ.RingChandelier(cf, par, o)
	o = o or {}
	local k = kit("RingChandelier", cf, par, true)
	local rings = o.rings or { { 0, -6.5, 0, 2.8 }, { 0, -8.0, 0, 2.0 }, { 0, -9.2, 0, 1.3 } }
	k.cy("y", 0, -.15, 0, .15, 1.6, H.brass, M.Metal)
	for ri, r in ipairs(rings) do
		local cx, cy, cz, R = r[1], r[2], r[3], r[4]
		k.ring(cx, cz, R, .18, cy, cy + .22, 28, H.brass, M.Metal)
		k.ring(cx, cz, R - .1, .1, cy - .06, cy, 28, H.glow, M.Neon)
		-- uc askilik tel
		for _, a in ipairs({ 0, 2 * PI / 3, 4 * PI / 3 }) do
			local x, z = cx + math.sin(a + ri) * (R + .09), cz + math.cos(a + ri) * (R + .09)
			k.cy("y", x, cy + .22, z, -(cy + .22), .03, H.brass, M.Metal)
		end
		local lp = k.b(cx - .05, cx + .05, cy + .05, cy + .15, cz - .05, cz + .05, H.brass, M.Metal, { tr = 1 })
		if o.light ~= false then addLight(lp, nil, 20, .9, H.glow) end
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- fume cam sarkit (cf = tavan alt yuzu)
function OBJ.GlassPendant(cf, par, o)
	o = o or {}
	local k = kit("GlassPendant", cf, par, true)
	local drop = o.drop or 4
	k.cy("y", 0, -.12, 0, .12, .6, H.brass, M.Metal)
	k.cy("y", 0, -.12 - drop, 0, drop, .05, H.black, M.Metal)
	local y = -.12 - drop
	k.cy("y", 0, y - .2, 0, .2, .28, H.brass, M.Metal)
	local g1 = k.cy("y", 0, y - 1.3, 0, 1.1, 1.1, o.glass or rgb(120, 104, 88), M.Glass, { tr = .35 })
	local g2 = k.cy("y", 0, y - 1.9, 0, .6, 1.8, o.glass or rgb(120, 104, 88), M.Glass, { tr = .35 })
	g1:SetAttribute("Unbreakable", true); g2:SetAttribute("Unbreakable", true)
	local bulb = k.ball(0, y - 1.9 - .25, 0, .5, H.glow, M.Neon)
	if o.light ~= false then addLight(bulb, nil, o.range or 14, o.bright or .7, H.glow) end
	return k.m
end

-- ---------------------------------------------------------------------------------------- siyah silindir sarkit (cf = tavan alt yuzu)
function OBJ.DrumPendant(cf, par, o)
	o = o or {}
	local k = kit("DrumPendant", cf, par, true)
	local drop = o.drop or 4
	k.b(-.35, .35, -.25, 0, -.35, .35, H.black, M.Metal)
	k.cy("y", 0, -.25 - drop, 0, drop, .05, H.black, M.Metal)
	local y = -.25 - drop
	k.cy("y", 0, y - .3, 0, .3, .5, H.black, M.Metal)
	k.cy("y", 0, y - 1.5, 0, 1.2, 2.2, H.black, M.Metal)
	k.cy("y", 0, y - 1.55, 0, .05, 2.0, H.glow, M.Neon)
	local bulb = k.cy("y", 0, y - 1.58, 0, .03, 1.2, H.glowC, M.Neon)
	if o.light ~= false then addLight(bulb, Enum.NormalId.Bottom, o.range or 14, o.bright or .8, H.glow, 110) end
	return k.m
end

-- ---------------------------------------------------------------------------------------- kure aplik (z = 0 duvar)
function OBJ.GlobeSconce(cf, par, o)
	o = o or {}
	local k = kit("GlobeSconce", cf, par, true)
	k.cy("z", 0, 0, -.06, .06, .5, H.brass, M.Metal)
	k.cy("z", 0, 0, -.36, .3, .1, H.brass, M.Metal)
	local g = k.ball(0, 0, -.36 - .55, 1.1, rgb(250, 244, 232), M.Neon)
	if o.light then addLight(g, nil, 10, .5, H.glow) end
	return k.m
end

-- ---------------------------------------------------------------------------------------- abajurlu lambader (pirinc govde, keten abajur)
function OBJ.FloorLamp(cf, par, o)
	o = o or {}
	local k = kit("FloorLamp", cf, par)
	k.cy("y", 0, 0, 0, .2, 1.5, H.brass, M.Metal)
	k.cy("y", 0, .2, 0, 7.4, .12, H.brass, M.Metal)
	k.cy("y", 0, 7.6, 0, .15, .3, H.brass, M.Metal)
	local b = k.cy("y", 0, 7.75, 0, .05, .8, H.glow, M.Neon, { nc = true })
	k.cy("y", 0, 7.8, 0, 2.0, 2.4, o.shade or H.linen, M.Fabric, { nc = true })
	if o.light then addLight(b, nil, 14, .7, H.glow) end
	return k.m
end

-- ---------------------------------------------------------------------------------------- masa lambasi (seramik govde, keten abajur)
function OBJ.TableLamp(cf, par, o)
	o = o or {}
	local k = kit("TableLamp", cf, par, true)
	local bc = o.base or H.ivory
	k.cy("y", 0, 0, 0, .12, .9, H.brass, M.Metal)
	k.cy("y", 0, .12, 0, 1.3, .7, bc, M.Marble)
	k.cy("y", 0, 1.42, 0, .5, .12, H.brass, M.Metal)
	k.cy("y", 0, 1.92, 0, .04, 1.4, H.brass, M.Metal)
	local b = k.cy("y", 0, 1.96, 0, 1.2, 1.7, o.shade or H.linen, M.Fabric)
	if o.light then addLight(b, nil, 10, .6, H.glow) end
	return k.m
end

-- ---------------------------------------------------------------------------------------- dekor: vazo + kuru dal (dallar noclip)
function OBJ.BranchVase(cf, par, o)
	o = o or {}
	local k = kit("BranchVase", cf, par)
	local vc = o.col or H.ivory
	local h = o.h or 1.8
	k.cy("y", 0, 0, 0, .12, .7, vc, M.Marble)
	k.cy("y", 0, .12, 0, h * .55, 1.1, vc, M.Marble)
	k.cy("y", 0, .12 + h * .55, 0, h * .3, .8, vc, M.Marble)
	k.cy("y", 0, .12 + h * .85, 0, h * .15, .5, vc, M.Marble)
	local top = .12 + h
	k.flags.nc = true
	local brc = o.branch or H.walnutD
	local tips = { V(-.9, top + 3.2, .2), V(.8, top + 2.8, -.3), V(.1, top + 3.8, .5), V(-.3, top + 2.4, -.7) }
	for i, t in ipairs(tips) do
		local hz = V(t.X, 0, t.Z).Unit * .16
		local st = V(hz.X, top + .01, hz.Z)
		local u = chain(k, { st, V(t.X * .4, top + (t.Y - top) * .5, t.Z * .4), t }, .06, brc, M.Wood)
		local c = t + u * capDist(u, .13, .03)
		k.ball(c.X, c.Y, c.Z, .26, o.bloom or rgb(232, 196, 196), M.Fabric)
	end
	k.flags.nc = false
	return k.m
end

-- ---------------------------------------------------------------------------------------- zeytin agaci (beton saksi; yapraklar noclip)
function OBJ.OliveTree(cf, par, o)
	o = o or {}
	local k = kit("OliveTree", cf, par, false, o.s or 1)
	local pc = o.pot or H.stone
	k.cy("y", 0, 0, 0, .2, 2.2, H.stoneD, M.Concrete)
	k.cy("y", 0, .2, 0, 2.2, 2.6, pc, M.Concrete)
	k.cy("y", 0, 2.4, 0, .2, 2.8, pc, M.Concrete)
	k.cy("y", 0, 2.6, 0, .04, 2.4, rgb(78, 60, 44), M.Ground)
	local y0 = 2.64
	local tr = rgb(110, 98, 84)
	local tend = V(.15, y0 + 5.4, .1)
	chain(k, { V(0, y0, 0), V(0, y0 + .9, 0), V(.2, y0 + 2.2, .1), V(-.1, y0 + 4.2, -.1), tend }, .3, tr, M.Wood)
	local hub = tend + V(0, .33, 0)
	k.ball(hub.X, hub.Y, hub.Z, .5, tr, M.Wood)
	local tips = { V(-2.4, y0 + 7.4, .6), V(2.2, y0 + 7.8, -.9), V(.4, y0 + 8.8, 1.9), V(-.9, y0 + 7.0, -2.3), V(1.9, y0 + 6.6, 1.7) }
	local leafC = { rgb(118, 140, 92), rgb(136, 156, 106), rgb(100, 124, 82) }
	k.flags.nc = true
	for i, t in ipairs(tips) do
		local dir = (t - hub).Unit
		local st = hub + dir * capDist(dir, .25, .06)
		local ub = chain(k, { st, t }, .12, tr, M.Wood)
		local c = t + ub * capDist(ub, .55, .06)
		k.ball(c.X, c.Y, c.Z, 1.1, leafC[(i % 3) + 1], M.LeafyGrass)
		local hb = V(-ub.X, 0, -ub.Z)
		for j = 0, 5 do
			local a = j * PI / 3 + i * .7
			local hv = V(math.sin(a), 0, math.cos(a))
			if hb.Magnitude < .3 or hv:Dot(hb.Unit) < .45 then
				local q = c + hv * 1.06 + V(0, .22, 0)
				k.ball(q.X, q.Y, q.Z, .72, leafC[((i + j) % 3) + 1], M.LeafyGrass)
			end
		end
	end
	k.flags.nc = false
	return k.m
end

-- =====================================================================================================
-- EV OBJELERI 2: yataklar, komodinler, saklanma dolaplari (icinden gecilir, kapaklar sabit), calisma kosesi,
-- antre mobilyalari
-- =====================================================================================================

-- ---------------------------------------------------------------------------------------- cift kisilik yatak (dosemeli baslik; basucu +Z)
function OBJ.Bed(cf, par, o)
	o = o or {}
	local k = kit("Bed", cf, par)
	local w, L = o.w or 10, o.L or 12.4
	local hw = w / 2
	local fr = o.frame or H.greige
	local z0, z1 = -L / 2, L / 2
	-- ayaklar + govde
	for _, x in ipairs({ -hw + .5, hw - .9 }) do
		for _, z in ipairs({ z0 + .5, z1 - 1.3 }) do k.b(x, x + .4, 0, .35, z, z + .4, H.walnut, M.Wood) end
	end
	k.chb(-hw, hw, .35, 1.9, z0, z1 - .9, .3, fr, M.Fabric)
	-- baslik: iki yastikli panel (govdenin arkasinda, zeminden)
	k.b(-hw - .2, hw + .2, 0, 1.9, z1 - .9, z1, fr, M.Fabric)
	k.b(-hw - .2, -.03, 1.9, 6.6, z1 - .9, z1, fr, M.Fabric)
	k.b(.03, hw + .2, 1.9, 6.6, z1 - .9, z1, fr, M.Fabric)
	k.b(-hw - .1, -.13, 6.6, 6.8, z1 - .8, z1 - .1, fr, M.Fabric)
	k.b(.13, hw + .1, 6.6, 6.8, z1 - .8, z1 - .1, fr, M.Fabric)
	-- yatak (sirt yuzune temas etmez: .02 bosluk)
	local mz1 = z1 - .92
	k.b(-hw + .2, hw - .2, 1.9, 3.0, z0 + .2, mz1, H.ivory, M.Fabric)
	-- nevresim (ayak ucundan basa %70) + katlanmis ust kisim
	local dz = z0 + .1
	k.b(-hw + .1, hw - .1, 3.0, 3.25, dz, mz1 - 3.6, o.duvet or H.ivory, M.Fabric)
	k.b(-hw + .1, -hw + .2, 1.9, 3.0, dz + .1, mz1 - 3.6, o.duvet or H.ivory, M.Fabric)
	k.b(hw - .2, hw - .1, 1.9, 3.0, dz + .1, mz1 - 3.6, o.duvet or H.ivory, M.Fabric)
	k.b(-hw + .2, hw - .2, 1.9, 3.0, dz, dz + .1, o.duvet or H.ivory, M.Fabric)
	k.b(-hw + .1, hw - .1, 3.25, 3.4, mz1 - 4.4, mz1 - 3.6, o.duvet or H.ivory, M.Fabric)
	-- orme ortu (capraz serit)
	local tc = o.throw or H.taupe
	k.b(-hw + .1, hw - .1, 3.25, 3.37, z0 + 1.4, z0 + 3.4, tc, M.Fabric)
	k.b(-hw - .02, -hw + .1, 2.2, 3.37, z0 + 1.4, z0 + 3.4, tc, M.Fabric)
	k.b(hw - .1, hw + .02, 2.2, 3.37, z0 + 1.4, z0 + 3.4, tc, M.Fabric)
	-- yastiklar: iki buyuk (arkada dik) + dekoratif (onde)
	local pc = o.pillows or { H.ivory, H.sand, H.taupe }
	for _, x in ipairs({ -hw + .5, .2 }) do
		k.b(x, x + hw - .7, 3.0, 4.9, mz1 - .7, mz1 - .05, pc[1], M.Fabric)
		k.b(x + .3, x + hw - 1.0, 3.0, 4.4, mz1 - 1.3, mz1 - .7, pc[2], M.Fabric)
	end
	k.b(-1.2, 1.2, 3.0, 4.0, mz1 - 1.75, mz1 - 1.3, pc[3], M.Fabric)
	return k.m
end

-- ---------------------------------------------------------------------------------------- tek kisilik cekmeceli yatak (platform; basucu +Z)
function OBJ.SingleBed(cf, par, o)
	o = o or {}
	local k = kit("SingleBed", cf, par)
	local w, L = o.w or 5.6, o.L or 11
	local hw = w / 2
	local z0, z1 = -L / 2, L / 2
	local wc = o.wood or H.oakP
	k.b(-hw, hw, 0, .2, z0 + .1, z1, H.charcoal, M.Wood)
	k.b(-hw, hw, .2, 2.0, z0 + .1, z1, wc, M.Wood)
	-- cekmece onleri (-X yuzu: yatagin acik yan tarafi)
	local nd = 3
	local dl = (L - .1) / nd
	for i = 0, nd - 1 do
		local a = z0 + .1 + i * dl + .06
		local b2 = a + dl - .12
		k.b(-hw - .05, -hw, .35, 1.85, a, b2, wc, M.Wood)
		k.b(-hw - .1, -hw - .05, 1.55, 1.65, a + .8, b2 - .8, H.brass, M.Metal)
	end
	k.b(-hw + .1, hw - .1, 2.0, 3.0, z0 + .2, z1 - .05, H.ivory, M.Fabric)
	k.b(-hw, hw, 3.0, 3.2, z0 + .1, z1 - 2.6, o.duvet or H.ivory, M.Fabric)
	k.b(-hw - .1, -hw, 2.1, 3.2, z0 + .1, z1 - 2.6, o.duvet or H.ivory, M.Fabric)
	-- cizgili serit
	for i = 0, 3 do
		local z = z0 + 2.6 + i * .5
		k.b(-hw, hw, 3.2, 3.22, z, z + .18, H.greyD, M.Fabric)
	end
	k.b(-hw + .3, hw - .3, 3.0, 4.6, z1 - .75, z1 - .05, H.ivory, M.Fabric)
	k.b(-hw + .6, hw - .6, 3.0, 4.2, z1 - 1.3, z1 - .75, H.sand, M.Fabric)
	return k.m
end

-- ---------------------------------------------------------------------------------------- komodin (2 cekmece, ince ayak)
function OBJ.Nightstand(cf, par, o)
	o = o or {}
	local k = kit("Nightstand", cf, par)
	local wc = o.wood or H.oak
	for _, x in ipairs({ -1.15, .95 }) do
		for _, z in ipairs({ -.95, .75 }) do k.b(x, x + .2, 0, .7, z, z + .2, wc, M.Wood) end
	end
	k.b(-1.3, 1.3, .7, 3.0, -1.1, 1.1, wc, M.Wood)
	for i, y in ipairs({ .8, 1.9 }) do
		k.b(-1.2, 1.2, y, y + 1.0, -1.14, -1.1, wc, M.Wood)
		k.b(-.5, .5, y + .45, y + .55, -1.24, -1.14, H.black, M.Metal)
	end
	k.b(-1.32, 1.32, 3.0, 3.1, -1.12, 1.12, wc, M.Wood)
	return k.m
end

-- ---------------------------------------------------------------------------------------- yuzer cekmeceli konsol (z = 0 duvar)
function OBJ.FloatConsole(cf, par, o)
	o = o or {}
	local k = kit("Console", cf, par)
	local w = o.w or 8
	local wc = o.wood or H.oak
	local y0, y1, d = o.y0 or 1.6, o.y1 or 3.8, o.d or 2.0
	k.b(-w / 2, w / 2, y0, y1, -d, -.05, wc, M.Wood)
	k.b(-w / 2, w / 2, y0, y1, -.05, 0, H.walnutD, M.Wood)
	k.b(-w / 2 - .05, w / 2 + .05, y1, y1 + .15, -d - .05, 0, H.walnut, M.Wood)
	local n = o.n or 2
	for row = 0, 1 do
		for i = 0, n - 1 do
			local a = -w / 2 + .1 + i * (w - .2) / n
			local b2 = a + (w - .2) / n - .06
			local ya = y0 + .1 + row * (y1 - y0 - .2) / 2
			local yb = ya + (y1 - y0 - .2) / 2 - .06
			k.b(a, b2, ya, yb, -d - .04, -d, wc, M.Wood)
			k.b(a, b2, yb - .06, yb, -d - .08, -d - .04, H.black, M.Metal)
		end
	end
	k.b(-w / 2 + .3, w / 2 - .3, y0 - .04, y0, -d + .3, -.4, H.glow, M.Neon)
	return k.m
end

-- ---------------------------------------------------------------------------------------- arkadan isikli yuvarlak ayna (z = 0 duvar)
function OBJ.RoundMirror(cf, par, o)
	o = o or {}
	local k = kit("RoundMirror", cf, par, true)
	local d = o.d or 5
	k.cy("z", 0, 0, -.04, .04, 1, H.black, M.Metal)
	local glowP = k.cy("z", 0, 0, -.3, .26, d - .6, H.glow, M.Neon)
	k.cy("z", 0, 0, -.42, .12, d, H.black, M.Metal)
	local m = k.cy("z", 0, 0, -.46, .04, d - .2, rgb(210, 216, 220), M.Glass, { ref = .6, name = "Mirror" })
	m:SetAttribute("Unbreakable", true)
	if o.light then addLight(glowP, nil, 10, .5, H.glow) end
	return k.m
end

-- ---------------------------------------------------------------------------------------- yatak ucu banki (dosemeli, ahsap ayak)
function OBJ.Bench(cf, par, o)
	o = o or {}
	local k = kit("Bench", cf, par)
	local w = o.w or 7
	for _, x in ipairs({ -w / 2 + .3, w / 2 - .5 }) do
		for _, z in ipairs({ -.8, .6 }) do k.b(x, x + .2, 0, 1.2, z, z + .2, H.walnut, M.Wood) end
	end
	k.b(-w / 2 + .2, w / 2 - .2, 1.2, 1.4, -.9, .9, H.walnut, M.Wood)
	k.chb(-w / 2, w / 2, 1.4, 2.1, -1, 1, .2, o.col or H.taupe, M.Fabric)
	return k.m
end

-- ---------------------------------------------------------------------------------------- puf
function OBJ.Pouf(cf, par, o)
	o = o or {}
	local k = kit("Pouf", cf, par)
	k.cy("y", 0, 0, 0, .15, 2.0, H.charcoal, M.Wood)
	k.cy("y", 0, .15, 0, 1.6, 2.6, o.col or H.greige, M.Fabric)
	k.cy("y", 0, 1.75, 0, .15, 2.3, o.col or H.greige, M.Fabric)
	return k.m
end

-- ---------------------------------------------------------------------------------------- SAKLANMA DOLABI (kapaklar sabit + gecirgen; ic bos, R6 sigar)
-- o.w genislik, o.d derinlik, o.h yukseklik, o.style = "flat" / "slat" / "glass", o.legs = true ise ayakli
function OBJ.HideWardrobe(cf, par, o)
	o = o or {}
	local k = kit("HidingWardrobe", cf, par)
	local w, d, h = o.w or 6.4, o.d or 3.9, o.h or 9.4
	local col, trim = o.col or H.oak, o.trim or H.walnut
	local hw = w / 2
	local zf, zb = -d / 2, d / 2
	local yb = o.legs and .7 or .12
	if o.legs then
		for _, x in ipairs({ -hw + .3, hw - .6 }) do
			for _, z in ipairs({ zf + .3, zb - .6 }) do k.b(x, x + .3, 0, .7, z, z + .3, trim, M.Wood) end
		end
	else
		k.b(-hw + .1, hw - .1, 0, .12, zf + .3, zb, H.charcoal, M.Wood)
	end
	local t = .16
	k.b(-hw, -hw + t, yb, h, zf + t, zb, col, M.Wood)
	k.b(hw - t, hw, yb, h, zf + t, zb, col, M.Wood)
	k.b(-hw + t, hw - t, yb, yb + t, zf + t, zb, col, M.Wood)
	k.b(-hw + t, hw - t, h - t, h, zf + t, zb, col, M.Wood)
	k.b(-hw + t, hw - t, yb + t, h - t, zb - .1, zb, trim, M.Wood)
	-- ic: aski cubugu, ust raf, asili kiyafetler (noclip)
	local ry = h - 1.6
	k.b(-hw + t, hw - t, h - 1.1, h - 1.0, zf + .6, zb - .1, col, M.Wood)
	k.cy("x", -hw + t, ry, (zf + zb) / 2 + .2, w - 2 * t, .1, C.chrome, M.Metal)
	local coats = o.coats or { H.navy, H.taupe, H.ivory, H.charcoal }
	local nc = { nc = true }
	for i, c in ipairs(coats) do
		local x = -hw + .6 + (i - 1) * ((w - 1.4) / math.max(1, #coats - 1))
		if i == #coats then x = hw - .6 - .5 end
		k.b(x, x + .5, ry - .2, ry - .1, (zf + zb) / 2 - .3, (zf + zb) / 2 + .7, C.alu, M.Metal, nc)
		k.b(x - .05, x + .55, ry - .2 - (2.6 + (i % 2) * .8), ry - .2, (zf + zb) / 2 - .25, (zf + zb) / 2 + .65, c, M.Fabric, nc)
	end
	-- kapaklar (gecirgen)
	local nd = o.doors or 2
	local dw = (w - .02 * (nd + 1)) / nd
	local z0, z1 = zf, zf + t
	for i = 0, nd - 1 do
		local xa = -hw + .02 + i * (dw + .02)
		local xb = xa + dw
		k.b(xa, xb, yb, h, z0, z1, col, M.Wood, { nc = true, name = "HideDoor" })
		if o.style == "slat" then
			local sw, g = .22, .14
			local n = math.floor((dw - .3 + g) / (sw + g))
			local x0 = xa + (dw - (n * sw + (n - 1) * g)) / 2
			for j = 0, n - 1 do
				local x = x0 + j * (sw + g)
				k.b(x, x + sw, yb + .3, h - .3, z0 - .14, z0, o.slat or col, M.Wood, nc)
			end
		elseif o.style == "frame" then
			k.b(xa + .3, xb - .3, h - .55, h - .45, z0 - .04, z0, trim, M.Wood, nc)
			k.b(xa + .3, xb - .3, yb + .45, yb + .55, z0 - .04, z0, trim, M.Wood, nc)
			k.b(xa + .3, xa + .4, yb + .55, h - .55, z0 - .04, z0, trim, M.Wood, nc)
			k.b(xb - .4, xb - .3, yb + .55, h - .55, z0 - .04, z0, trim, M.Wood, nc)
		end
		-- dikey uzun kulp (orta kenara yakin)
		local hin = (o.style == "frame") and .75 or .35
		local hx = ((i % 2) == 0) and (xb - hin) or (xa + hin)
		local hz = (o.style == "slat") and (z0 - .14) or z0
		if not (o.style == "slat") then
			k.b(hx - .05, hx + .05, h * .38, h * .38 + 2.6, hz - .06, hz, o.handle or H.black, M.Metal, nc)
			k.b(hx - .04, hx + .04, h * .38 + .3, h * .38 + 2.3, hz - .2, hz - .06, o.handle or H.black, M.Metal, nc)
		end
	end
	if o.top then o.top(k, h) end
	return k.m
end

-- ---------------------------------------------------------------------------------------- calisma masasi (ahsap ust, siyah metal ayak)
function OBJ.StudyDesk(cf, par, o)
	o = o or {}
	local k = kit("StudyDesk", cf, par)
	local w, d = o.w or 8, o.d or 3.2
	local hw, hd = w / 2, d / 2
	local top = o.top or H.walnut
	for _, x in ipairs({ -hw + .3, hw - .45 }) do
		k.b(x, x + .15, 0, 2.85, -hd + .3, -hd + .45, H.black, M.Metal)
		k.b(x, x + .15, 0, 2.85, hd - .45, hd - .3, H.black, M.Metal)
		k.b(x, x + .15, .15, .3, -hd + .45, hd - .45, H.black, M.Metal)
	end
	k.b(-hw + .45, hw - .45, 2.65, 2.85, hd - .45, hd - .3, H.black, M.Metal)
	k.b(-hw, hw, 2.85, 3.05, -hd, hd, top, M.Wood)
	-- deri sumen
	k.b(-hw + 1.2, hw - 1.6, 3.05, 3.08, -hd + .3, hd - .5, H.mocha, M.Leather)
	return k.m
end

-- ---------------------------------------------------------------------------------------- deri sandalye (ince metal ayak)
function OBJ.LeatherChair(cf, par, o)
	o = o or {}
	local k = kit("LeatherChair", cf, par)
	local col = o.col or H.leather
	for _, x in ipairs({ -.9, .78 }) do
		for _, z in ipairs({ -.9, .78 }) do k.b(x, x + .12, 0, 1.8, z, z + .12, H.black, M.Metal) end
	end
	k.b(-1.0, 1.0, 1.8, 1.95, -1.0, 1.0, H.black, M.Metal)
	k.chb(-1.1, 1.1, 1.95, 2.35, -1.1, 1.0, .25, col, M.Leather)
	k.b(-1.0, 1.0, 2.35, 4.6, .78, 1.0, col, M.Leather)
	k.b(-1.1, 1.1, 2.35, 4.4, 1.0, 1.08, H.black, M.Metal)
	return k.m
end

-- ---------------------------------------------------------------------------------------- cam kapakli duvar dolabi (z = 0 duvar; cf alt kenar)
function OBJ.GlassWallCabinet(cf, par, o)
	o = o or {}
	local k = kit("WallCabinet", cf, par)
	local w, h, d = o.w or 6, o.h or 3.4, o.d or 1.4
	local hw = w / 2
	local col = o.col or H.ivory
	k.b(-hw, hw, 0, .12, -d, 0, col, M.Wood)
	k.b(-hw, hw, h - .12, h, -d, 0, col, M.Wood)
	k.b(-hw, -hw + .12, .12, h - .12, -d, 0, col, M.Wood)
	k.b(hw - .12, hw, .12, h - .12, -d, 0, col, M.Wood)
	k.b(-hw + .12, hw - .12, .12, h - .12, -.08, 0, col, M.Wood)
	k.b(-hw + .12, hw - .12, h / 2 - .05, h / 2 + .05, -d + .2, -.08, col, M.Wood)
	-- kitaplar / kutular
	k.b(-hw + .3, -hw + 1.6, .12, 1.4, -d + .4, -.3, H.ivory, M.Cardboard)
	k.b(-hw + 1.7, -hw + 1.95, .12, 1.3, -d + .35, -.25, H.taupe, M.Fabric)
	k.b(-hw + 1.95, -hw + 2.2, .12, 1.4, -d + .35, -.25, H.greyD, M.Fabric)
	k.b(.4, 2.2, h / 2 + .05, h / 2 + .4, -d + .4, -.3, H.sand, M.Fabric)
	-- iki cam kapak (siyah ince cerceve)
	for _, s in ipairs({ { -hw, 0 }, { 0, hw } }) do
		local a, b2 = s[1] + .01, s[2] - .01
		local z0, z1 = -d - .1, -d
		k.b(a, b2, 0, .12, z0, z1, H.black, M.Metal)
		k.b(a, b2, h - .12, h, z0, z1, H.black, M.Metal)
		k.b(a, a + .12, .12, h - .12, z0, z1, H.black, M.Metal)
		k.b(b2 - .12, b2, .12, h - .12, z0, z1, H.black, M.Metal)
		local g = k.b(a + .12, b2 - .12, .12, h - .12, z0 + .03, z1 - .03, rgb(180, 196, 200), M.Glass, { tr = .6 })
		g:SetAttribute("Unbreakable", true)
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- dairenin giris kapisi (dekoratif, celik; z = 0 duvar yuzu)
function OBJ.FrontDoor(cf, par, o)
	o = o or {}
	local k = kit("FrontDoor", cf, par)
	local w, h = 5.6, 9.6
	local hw = w / 2
	k.b(-hw - .3, hw + .3, 0, h + .3, -.12, 0, H.walnutD, M.Wood)
	k.b(-hw, hw, 0, h - .2, -.3, -.12, H.walnut, M.Wood)
	for _, yy in ipairs({ 2.4, 4.8, 7.2 }) do k.b(-hw + .4, hw - .4, yy, yy + .06, -.33, -.3, H.walnutD, M.Wood) end
	-- kol, kilit, durbun
	k.b(hw - 1.0, hw - .7, 3.0, 3.7, -.34, -.3, H.brass, M.Metal)
	k.b(hw - .95, hw - .75, 3.25, 3.35, -.56, -.34, H.brass, M.Metal)
	k.b(hw - 1.85, hw - .95, 3.25, 3.35, -.66, -.56, H.brass, M.Metal)
	k.b(hw - .95, hw - .75, 2.5, 2.7, -.34, -.3, H.brass, M.Metal)
	k.b(-.12, .12, 6.28, 6.52, -.34, -.3, H.brass, M.Metal)
	-- gomme diafon paneli (kapinin yaninda)
	k.b(hw + .9, hw + 1.9, 4.2, 5.8, -.06, 0, H.black, M.Metal)
	k.b(hw + 1.05, hw + 1.75, 5.0, 5.6, -.08, -.06, rgb(20, 24, 28), M.Metal, { ref = .2 })
	k.b(hw + 1.3, hw + 1.5, 4.45, 4.65, -.1, -.06, H.greyL, M.Metal)
	return k.m
end

-- ---------------------------------------------------------------------------------------- portmanto askilik (duvara; z = 0)
function OBJ.CoatHooks(cf, par, o)
	o = o or {}
	local k = kit("CoatHooks", cf, par)
	local w = o.w or 4.4
	k.b(-w / 2, w / 2, 0, .5, -.12, 0, H.oak, M.Wood)
	local n = 4
	for i = 0, n - 1 do
		local x = -w / 2 + .5 + i * (w - 1) / (n - 1)
		k.b(x - .06, x + .06, .19, .31, -.42, -.12, H.black, M.Metal)
		k.b(x - .08, x + .08, .19, .45, -.54, -.42, H.black, M.Metal)
	end
	-- asili palto + canta (noclip)
	k.b(-w / 2 + .2, -w / 2 + 1.0, -3.2, .3, -.9, -.54, H.drape, M.Fabric, { nc = true })
	k.b(w / 2 - 1.1, w / 2 - .4, -1.4, .3, -.8, -.54, H.mocha, M.Leather, { nc = true })
	return k.m
end

-- =====================================================================================================
-- EV OBJELERI 3: mutfak (duvar dizisi, ada, tabureler), yemek masalari / sandalyeler, vitrin
-- =====================================================================================================

-- ---------------------------------------------------------------------------------------- mutfak duvar dizisi
-- z = 0 duvar yuzu, -Z mutfak. o.segs = { { tip, genislik }, ... } soldan saga (x artar).
-- tipler: "pantry" (saklanma dolabi - kapaklar gecirgen), "fridge", "oven", "sink", "hob", "drawers", "dish", "base"
function OBJ.KitchenWall(cf, par, o)
	o = o or {}
	local k = kit("KitchenWall", cf, par, false, o.s or 1)
	local segs = o.segs
	local Lt = 0
	for _, s in ipairs(segs) do Lt = Lt + s[2] end
	local x = -Lt / 2
	local cab = o.cab or H.oakP           -- dolap kapaklari
	local cab2 = o.cab2 or H.ivory         -- alt dolaplar
	local ctr = o.counter or H.marbleW
	local TH, BD, UD = 9.4, 2.4, 1.3       -- boy dolap ust kotu, alt dolap derinligi, ust dolap derinligi
	local CT = 3.05
	local baseRuns, upperRuns = {}, {}
	local function plinth(a, b2, d) k.b(a, b2, 0, .4, -d + .25, -.05, H.charcoal, M.Wood) end
	local function doorFronts(a, b2, y0, y1, z, n, col, hz, ncDoor)
		local pw = (b2 - a) / n
		for i = 0, n - 1 do
			local xa, xb = a + i * pw + .02, a + (i + 1) * pw - .02
			k.b(xa, xb, y0, y1, z - .1, z, col, M.Wood, ncDoor and { nc = true, name = "HideDoor" } or nil)
			-- gola profil kulp: kapagin ustunde ince siyah kanal
			if hz then k.b(xa + .1, xb - .1, y1 - .1, y1, z - .14, z - .1, H.black, M.Metal, ncDoor and { nc = true } or nil) end
		end
	end
	for _, s in ipairs(segs) do
		local t, w = s[1], s[2]
		local a, b2 = x, x + w
		if t == "pantry" or t == "fridge" or t == "oven" then
			-- boy dolap govdesi (kiler: alcak taban, R6 adimla girer)
			local py = (t == "pantry") and .12 or .4
			k.b(a, b2, 0, py, -BD + .25, -.05, H.charcoal, M.Wood)
			k.b(a, a + .1, py, TH, -BD, -.05, cab2, M.Wood)
			k.b(b2 - .1, b2, py, TH, -BD, -.05, cab2, M.Wood)
			k.b(a + .1, b2 - .1, TH - .12, TH, -BD, -.05, cab2, M.Wood)
			k.b(a, b2, py, TH, -.05, 0, cab2, M.Wood)
			if t == "pantry" then
				-- ic bos (R6 sigar): taban + ust raf
				k.b(a + .1, b2 - .1, py, .26, -BD, -.05, cab2, M.Wood)
				k.b(a + .1, b2 - .1, TH - 1.4, TH - 1.3, -BD + .3, -.05, cab2, M.Wood)
				-- raf ustu kavanozlar
				for i = 0, 3 do
					local cx = a + .7 + i * (w - 1.4) / 3
					k.b(cx - .3, cx + .3, TH - 1.3, TH - .4, -1.3, -.7, rgb(200, 210, 206), M.Glass, { tr = .4 })
					k.b(cx - .32, cx + .32, TH - .4, TH - .26, -1.32, -.68, H.oak, M.Wood)
				end
				doorFronts(a, b2, .12, TH, -BD, 2, cab, false, true)
				for i = 0, 1 do
					local hx = (i == 0) and (a + w / 2 - .3) or (a + w / 2 + .3)
					k.b(hx - .05, hx + .05, 3.6, 6.6, -BD - .2, -BD - .1, H.black, M.Metal, { nc = true })
				end
			elseif t == "fridge" then
				k.b(a + .1, b2 - .1, .4, TH - .12, -BD + .1, -.05, H.greyL, M.Metal)
				-- paslanmaz celik iki kapak (alt dondurucu)
				local st = rgb(196, 198, 200)
				k.b(a + .12, b2 - .12, .45, 3.6, -BD - .02, -BD + .1, st, M.Metal, { ref = .15 })
				k.b(a + .12, b2 - .12, 3.66, TH - .2, -BD - .02, -BD + .1, st, M.Metal, { ref = .15 })
				for _, yy in ipairs({ { 2.6, 3.4 }, { 3.9, 7.4 } }) do
					local hx = b2 - .5
					k.b(hx - .06, hx + .06, yy[1], yy[2], -BD - .3, -BD - .22, H.greyD, M.Metal)
					k.b(hx - .04, hx + .04, yy[1], yy[1] + .12, -BD - .22, -BD - .02, H.greyD, M.Metal)
					k.b(hx - .04, hx + .04, yy[2] - .12, yy[2], -BD - .22, -BD - .02, H.greyD, M.Metal)
				end
				k.b(a + .6, a + 1.6, 6.2, 7.4, -BD - .04, -BD - .02, rgb(30, 34, 38), M.Metal, { ref = .2 })
			else
				-- firin kulesi: alt cekmece, firin, mikrodalga, ust kapak
				k.b(a + .1, b2 - .1, .4, TH - .12, -BD + .1, -.05, H.charcoal, M.Wood)
				doorFronts(a + .1, b2 - .1, .4, 2.3, -BD + .1, 1, cab, true)
				local function appliance(y0, y1)
					k.b(a + .15, b2 - .15, y0, y1, -BD + .02, -BD + .1, rgb(52, 54, 58), M.Metal)
					local g = k.b(a + .35, b2 - .35, y0 + .25, y1 - .55, -BD - .02, -BD + .02, rgb(16, 18, 20), M.Glass, { ref = .25 })
					g:SetAttribute("Unbreakable", true)
					k.b(a + .2, b2 - .2, y1 - .45, y1 - .2, -BD - .02, -BD + .02, rgb(196, 198, 200), M.Metal)
					k.b(a + .5, b2 - .5, y1 - .7, y1 - .6, -BD - .22, -BD - .14, rgb(196, 198, 200), M.Metal)
					k.b(a + .55, a + .65, y1 - .7, y1 - .6, -BD - .14, -BD - .02, rgb(196, 198, 200), M.Metal)
					k.b(b2 - .65, b2 - .55, y1 - .7, y1 - .6, -BD - .14, -BD - .02, rgb(196, 198, 200), M.Metal)
				end
				appliance(2.4, 5.0)
				appliance(5.1, 6.9)
				doorFronts(a + .1, b2 - .1, 7.0, TH - .12, -BD + .1, 1, cab, false)
			end
		else
			table.insert(baseRuns, { a, b2, t })
			table.insert(upperRuns, { a, b2, t })
			plinth(a, b2, BD)
			k.b(a, b2, .4, CT - .2, -BD + .1, -.05, cab2, M.Wood)
			k.b(a, b2, .4, CT - .2, -.05, 0, cab2, M.Wood)
			if t == "drawers" then
				local ys = { .45, 1.3, 2.05, CT - .22 }
				for i = 1, 3 do doorFronts(a, b2, ys[i], ys[i + 1] - .04, -BD + .1, 1, cab2, true) end
			elseif t == "dish" then
				doorFronts(a, b2, .45, CT - .22, -BD + .1, 1, cab2, true)
			else
				doorFronts(a, b2, .45, CT - .22, -BD + .1, math.max(1, math.floor(w / 2.4 + .5)), cab2, true)
			end
		end
		x = b2
	end
	-- tezgah + seramik/mermer arka panel, ust dolaplar, alt LED
	for _, r in ipairs(baseRuns) do
		local a, b2, t = r[1], r[2], r[3]
		k.b(a, b2, CT - .2, CT, -BD - .15, 0, ctr, M.Marble)
		k.b(a, b2, CT, 5.4, -.1, 0, o.splash or H.marbleW, M.Marble)
		if t == "sink" then
			local cx = (a + b2) / 2
			-- tezgah alti lavabo: celik kenar + koyu ic gorunum (tezgaha temas)
			k.b(cx - 1.4, cx + 1.4, CT, CT + .03, -BD + .2, -.6, rgb(180, 182, 186), M.Metal)
			k.b(cx - 1.25, cx + 1.25, CT + .03, CT + .05, -BD + .32, -.72, rgb(70, 72, 76), M.Metal)
			-- armatur: taban, govde, kavisli agiz, kol
			-- kare profil armatur: taban plakasi, dikey govde, yatay agiz, dusen uc, yan kol (parcalar yuzeyden birlesir)
			k.b(cx - .2, cx + .2, CT, CT + .1, -.6, -.2, H.black, M.Metal)
			k.b(cx - .08, cx + .08, CT + .1, CT + 2.1, -.48, -.32, H.black, M.Metal)
			k.b(cx - .08, cx + .08, CT + 1.94, CT + 2.1, -1.4, -.48, H.black, M.Metal)
			k.b(cx - .08, cx + .08, CT + 1.6, CT + 1.94, -1.4, -1.24, H.black, M.Metal)
			k.b(cx + .08, cx + .5, CT + .9, CT + 1.0, -.45, -.35, H.black, M.Metal)
		elseif t == "hob" then
			local cx = (a + b2) / 2
			local g = k.b(cx - 1.5, cx + 1.5, CT, CT + .04, -BD + .2, -.4, rgb(18, 18, 20), M.Glass, { ref = .2, name = "Cooktop" })
			g:SetAttribute("Unbreakable", true)
			for _, p in ipairs({ { -.75, -1.6 }, { .75, -1.6 }, { -.75, -.85 }, { .75, -.85 } }) do
				local bx, bz = cx + p[1], p[2]
				k.b(bx - .32, bx + .32, CT + .04, CT + .045, bz - .32, bz - .26, rgb(78, 78, 84), M.Metal)
				k.b(bx - .32, bx + .32, CT + .04, CT + .045, bz + .26, bz + .32, rgb(78, 78, 84), M.Metal)
				k.b(bx - .32, bx - .26, CT + .04, CT + .045, bz - .26, bz + .26, rgb(78, 78, 84), M.Metal)
				k.b(bx + .26, bx + .32, CT + .04, CT + .045, bz - .26, bz + .26, rgb(78, 78, 84), M.Metal)
			end
			-- ince davlumbaz (ust dolap hizasinda gomme) + ustunde tavana baca
			k.b(cx - 1.6, cx + 1.6, 5.9, 6.3, -BD + .4, 0, rgb(190, 192, 196), M.Metal, { ref = .1 })
			k.b(cx - 1.4, cx + 1.4, 5.86, 5.9, -BD + .6, -.2, rgb(60, 62, 66), M.Metal)
			k.b(cx - .8, cx + .8, 6.3, o.ceil or 13.8, -1.4, 0, rgb(190, 192, 196), M.Metal, { ref = .1 })
		end
	end
	-- tezgah ustu esyalar
	if o.decor then
		local seen = {}
		for _, r in ipairs(baseRuns) do
			local a, b2, t = r[1], r[2], r[3]
			local cx = (a + b2) / 2
			local y = CT
			if t == "drawers" and not seen.coffee then
				seen.coffee = true
				-- espresso makinesi: govde, su haznesi, damlama tepsisi, fincan
				k.b(cx - .55, cx + .55, y, y + .1, -1.5, -.35, H.black, M.Metal)
				k.b(cx - .5, cx + .5, y + .1, y + 1.75, -1.0, -.35, rgb(176, 178, 182), M.Metal, { ref = .15 })
				k.b(cx - .5, cx + .5, y + 1.75, y + 1.85, -1.4, -.35, H.black, M.Metal)
				k.b(cx - .25, cx + .25, y + 1.3, y + 1.75, -1.25, -1.0, H.black, M.Metal)
				k.b(cx - .45, cx + .45, y + .1, y + .16, -1.45, -1.0, rgb(120, 122, 126), M.Metal)
				k.b(cx - .15, cx + .15, y + .16, y + .46, -1.35, -1.05, H.ivory, M.Marble)
				local g = k.b(cx - .4, cx + .4, y + .3, y + 1.2, -.35, -.15, rgb(190, 214, 222), M.Glass, { tr = .5 })
				g:SetAttribute("Unbreakable", true)
			elseif t == "dish" then
				-- kettle + mutfak gerecleri kabi
				k.b(cx - .75, cx + .05, y, y + .12, -1.5, -.7, H.black, M.Metal)
				k.b(cx - .71, cx + .01, y + .12, y + .92, -1.46, -.74, rgb(186, 188, 190), M.Metal, { ref = .15 })
				k.b(cx - .6, cx - .1, y + .92, y + 1.0, -1.35, -.85, H.black, M.Metal)
				k.b(cx - .35 - .06, cx - .35 + .06, y + .25, y + .93, -.74, -.64, H.black, M.Metal)
				k.b(cx + .28, cx + .72, y, y + .7, -.82, -.38, H.ivory, M.Marble)
				for i, dx in ipairs({ -.12, .0, .12 }) do
					k.b(cx + .5 + dx - .03, cx + .5 + dx + .03, y + .7, y + 1.25 + i * .08, -.63 + ((i % 2 == 0) and .1 or -.04), -.57 + ((i % 2 == 0) and .1 or -.04), H.walnut, M.Wood, { nc = true })
				end
			elseif t == "drawers" and seen.coffee then
				-- kesme tahtasi (duvara yaslanmis), bicak blogu, yag sisesi, tuz degirmeni
				k.b(cx - .8, cx + .4, y, y + 1.4, -.24, -.12, H.oak, M.Wood)
				k.b(cx - .55, cx + .1, y, y + 1.0, -.36, -.24, H.walnut, M.Wood)
				k.b(cx + .55, cx + .95, y, y + .75, -1.2, -.65, H.walnut, M.Wood)
				for i = 0, 2 do k.b(cx + .6 + i * .12, cx + .66 + i * .12, y + .75, y + 1.05, -1.0, -.86, H.black, M.Metal) end
				k.b(cx - .44, cx - .16, y, y + .9, -1.44, -1.16, rgb(150, 160, 90), M.Glass, { tr = .3 })
				k.b(cx - .36, cx - .24, y + .9, y + 1.02, -1.36, -1.24, H.black, M.Metal)
				k.b(cx + .04, cx + .26, y, y + .6, -1.61, -1.39, H.walnut, M.Wood)
			end
		end
	end
	for _, r in ipairs(upperRuns) do
		local a, b2, t = r[1], r[2], r[3]
		if t ~= "hob" then
			k.b(a, b2, 5.6, 8.8, -UD, 0, cab, M.Wood)
			local n = math.max(1, math.floor((b2 - a) / 2.4 + .5))
			local pw = (b2 - a) / n
			for i = 0, n - 1 do k.b(a + i * pw + .02, a + (i + 1) * pw - .02, 5.62, 8.8, -UD - .1, -UD, cab, M.Wood) end
			k.b(a + .1, b2 - .1, 5.56, 5.6, -UD + .1, -UD + .4, H.glow, M.Neon, { name = "UnderCabLED" })
		else
			-- davlumbaz iki yaninda dolap yok; acik raf
			k.b(a, (a + b2) / 2 - 1.6, 7.4, 7.55, -1.0, 0, H.walnut, M.Wood)
			k.b((a + b2) / 2 + 1.6, b2, 7.4, 7.55, -1.0, 0, H.walnut, M.Wood)
		end
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- mutfak adasi (mermer ust, selale yan yuzler; oturma tarafi -Z)
function OBJ.Island(cf, par, o)
	o = o or {}
	local k = kit("KitchenIsland", cf, par, false, o.s or 1)
	local w, d = o.w or 12, o.d or 5
	local hw, hd = w / 2, d / 2
	local mb = o.marble or H.marbleW
	local cab = o.cab or H.oakP
	local CT = 3.05
	-- govde (oturma tarafinda 1.3 bacak boslugu)
	k.b(-hw + .3, hw - .3, 0, .4, -hd + 1.6, hd - .25, H.charcoal, M.Wood)
	k.b(-hw + .3, hw - .3, .4, CT - .2, -hd + 1.3, hd - .1, cab, M.Wood)
	local n = math.floor((w - .6) / 2.4 + .5)
	local pw = (w - .6) / n
	for i = 0, n - 1 do
		local a = -hw + .3 + i * pw + .02
		k.b(a, a + pw - .04, .45, CT - .25, hd - .1, hd, cab, M.Wood)
		k.b(a + .1, a + pw - .14, CT - .35, CT - .25, hd, hd + .04, H.black, M.Metal)
	end
	-- selale mermer (yan yuzler + ust)
	k.b(-hw, -hw + .3, 0, CT - .2, -hd, hd, mb, M.Marble)
	k.b(hw - .3, hw, 0, CT - .2, -hd, hd, mb, M.Marble)
	k.b(-hw, hw, CT - .2, CT, -hd, hd, mb, M.Marble)
	-- ust: meyve kasesi + vazo
	k.b(-2.9, -1.1, CT, CT + .08, -.9, .9, H.walnut, M.Wood)
	k.b(-2.9, -1.1, CT + .08, CT + .3, -.9, -.82, H.walnut, M.Wood)
	k.b(-2.9, -1.1, CT + .08, CT + .3, .82, .9, H.walnut, M.Wood)
	k.b(-2.6, -2.1, CT + .08, CT + .4, -.5, .0, rgb(196, 70, 52), M.Fabric)
	k.b(-2.0, -1.5, CT + .08, CT + .38, -.2, .3, rgb(214, 170, 60), M.Fabric)
	k.b(-2.55, -2.05, CT + .08, CT + .36, .15, .65, rgb(120, 160, 60), M.Fabric)
	k.b(2.25, 2.95, CT, CT + 1.3, .05, .75, H.ivory, M.Marble)
	k.b(2.4, 2.8, CT + 1.3, CT + 1.6, .2, .6, H.ivory, M.Marble)
	return k.m
end

-- ---------------------------------------------------------------------------------------- bar taburesi (ahsap ayak, hasir oturak)
function OBJ.BarStool(cf, par, o)
	o = o or {}
	local k = kit("BarStool", cf, par, false, o.s or 1)
	local h = o.h or 2.2
	for _, p in ipairs({ { -.6, -.6 }, { .48, -.6 }, { -.6, .48 }, { .48, .48 } }) do
		k.b(p[1], p[1] + .12, 0, h - .15, p[2], p[2] + .12, H.oak, M.Wood)
	end
	k.b(-.48, .48, .8, .9, -.6, -.48, H.oak, M.Wood)
	k.b(-.48, .48, .8, .9, .48, .6, H.oak, M.Wood)
	k.b(-.75, .75, h - .15, h, -.75, .75, H.oak, M.Wood)
	k.b(-.7, .7, h, h + .22, -.7, .7, o.seat or rgb(196, 168, 120), M.Fabric)
	k.b(-.7, .7, h + .22, h + 1.2, .55, .7, o.seat or rgb(196, 168, 120), M.Fabric)
	return k.m
end

-- ---------------------------------------------------------------------------------------- yemek masasi (masif ahsap, yuvarlatilmis kose)
function OBJ.WoodTable(cf, par, o)
	o = o or {}
	local k = kit("DiningTable", cf, par, false, o.s or 1)
	local w, d = o.w or 10, o.d or 4.6
	local hw, hd = w / 2, d / 2
	local top = o.top or H.oak
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			local x, z = sx * (hw - .9), sz * (hd - .7)
			k.b(x - .16, x + .16, 0, 2.75, z - .16, z + .16, top, M.Wood)
		end
	end
	k.b(-hw + 1.06, hw - 1.06, 2.45, 2.75, -hd + .54, -hd + .7, top, M.Wood)
	k.b(-hw + 1.06, hw - 1.06, 2.45, 2.75, hd - .7, hd - .54, top, M.Wood)
	k.b(-hw + .74, -hw + 1.06, 2.45, 2.75, -hd + .86, hd - .86, top, M.Wood)
	k.b(hw - 1.06, hw - .74, 2.45, 2.75, -hd + .86, hd - .86, top, M.Wood)
	k.chb(-hw, hw, 2.75, 3.0, -hd, hd, .4, top, M.Wood)
	-- servis: amerikan servisler, tabaklar, bardaklar, orta vazo
	if o.set ~= false then
		local places = {}
		for i = 0, 2 do
			local x = -hw + w * (i + .5) / 3
			table.insert(places, { x, -hd + 1.0 })
			table.insert(places, { x, hd - 1.0 })
		end
		for _, p in ipairs(places) do
			k.b(p[1] - .9, p[1] + .9, 3.0, 3.02, p[2] - .6, p[2] + .6, H.taupe, M.Fabric)
			k.cy("y", p[1], 3.02, p[2], .06, .95, H.ivory, M.Marble)
			k.cy("y", p[1], 3.08, p[2], .05, .7, H.greige, M.Marble)
			local gz = p[2] + ((p[2] < 0) and .75 or -.75)
			k.cy("y", p[1] + .7, 3.0, gz, .5, .26, rgb(220, 230, 232), M.Glass, { tr = .5 })
		end
		k.cy("y", 0, 3.0, 0, 1.0, .8, H.ivory, M.Marble)
		k.cy("y", 0, 4.0, 0, .3, .5, H.ivory, M.Marble)
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- dosemeli yemek sandalyesi (kucak formu, ahsap ayak; oturan -Z'ye bakar)
function OBJ.TubChair(cf, par, o)
	o = o or {}
	local k = kit("DiningChair", cf, par, false, o.s or 1)
	local col = o.col or H.sand
	local leg = o.leg or H.walnut
	for _, p in ipairs({ { -.95, -.95 }, { .8, -.95 }, { -.95, .8 }, { .8, .8 } }) do
		k.b(p[1], p[1] + .15, 0, 1.55, p[2], p[2] + .15, leg, M.Wood)
	end
	k.b(-1.05, 1.05, 1.55, 1.7, -1.05, 1.05, leg, M.Wood)
	k.chb(-1.2, 1.2, 1.7, 2.25, -1.25, 1.1, .3, col, M.Fabric)
	k.chb(-1.3, 1.3, 2.25, 3.9, .55, 1.3, .35, col, M.Fabric)
	k.b(-1.3, -.95, 2.25, 3.2, -.9, .55, col, M.Fabric)
	k.b(.95, 1.3, 2.25, 3.2, -.9, .55, col, M.Fabric)
	return k.m
end

-- ---------------------------------------------------------------------------------------- siyah mermer yemek masasi (ceviz kaide)
function OBJ.MarbleTable(cf, par, o)
	o = o or {}
	local k = kit("MarbleTable", cf, par)
	local w, d = o.w or 11, o.d or 4.8
	local hw, hd = w / 2, d / 2
	for _, sx in ipairs({ -1, 1 }) do
		local x = sx * (hw - 2.2)
		k.b(x - 1.1, x + 1.1, 0, .2, -1.4, 1.4, H.walnutD, M.Wood)
		k.b(x - .5, x + .5, .2, 2.55, -1.1, 1.1, H.walnut, M.Wood)
	end
	k.b(-(hw - 2.7), hw - 2.7, 2.35, 2.55, -.8, .8, H.walnut, M.Wood)
	k.chb(-hw, hw, 2.55, 2.95, -hd, hd, .6, H.marbleK, M.Marble, { ref = .08 })
	-- orta kosucu + mermer tabak + meyve
	k.b(-hw + 1.4, hw - 1.4, 2.95, 2.97, -.7, .7, H.walnut, M.Fabric)
	k.b(-1.4, 1.4, 2.97, 3.12, -.8, .8, H.marbleW, M.Marble)
	k.b(-.7, -.25, 3.12, 3.47, -.45, .0, rgb(206, 120, 80), M.Fabric)
	k.b(-.1, .35, 3.12, 3.45, -.4, .05, rgb(214, 170, 60), M.Fabric)
	k.b(-.35, .1, 3.12, 3.42, .15, .6, rgb(196, 70, 52), M.Fabric)
	return k.m
end

-- ---------------------------------------------------------------------------------------- cam vitrin (ceviz cerceve, pirinc detay, aydinlatmali raflar; z = 0 duvar)
function OBJ.Vitrine(cf, par, o)
	o = o or {}
	local k = kit("Vitrine", cf, par)
	local w, h, d = o.w or 6, o.h or 10.4, o.d or 2.0
	local hw = w / 2
	local fr = H.walnut
	k.b(-hw, hw, 0, .5, -d, 0, H.walnutD, M.Wood)
	k.b(-hw, -hw + .2, .5, h, -d, 0, fr, M.Wood)
	k.b(hw - .2, hw, .5, h, -d, 0, fr, M.Wood)
	k.b(-hw + .2, hw - .2, h - .2, h, -d, 0, fr, M.Wood)
	k.b(-hw + .2, hw - .2, .5, h - .2, -.1, 0, H.walnutD, M.Wood)
	-- raflar (ustte gizli LED serit)
	local rnd = lcg(o.seed or 5)
	for i, y in ipairs({ 2.6, 4.9, 7.2 }) do
		k.b(-hw + .2, hw - .2, y, y + .12, -d + .1, -.1, fr, M.Wood)
		k.b(-hw + .3, hw - .3, y + .12, y + .14, -.4, -.2, H.glow, M.Neon)
		-- raf ustu objeler (vazo, kitap, kase)
		local xa = -hw + .5
		for j = 1, 3 do
			local kind = (i + j) % 3
			if kind == 0 then
				k.b(xa + .1, xa + .7, y + .12, y + .12 + 1.0 + rnd() * .6, -1.4, -.8, (j % 2 == 0) and H.ivory or H.mocha, M.Marble)
				xa = xa + 1.4
			elseif kind == 1 then
				for b = 0, 4 do
					k.b(xa + b * .22, xa + b * .22 + .2, y + .12, y + .12 + 1.0 + (b % 3) * .15, -1.5, -.6, ({ H.taupe, H.ivory, H.navy, H.clay, H.greyD })[b + 1], M.Fabric)
				end
				xa = xa + 1.5
			else
				k.b(xa, xa + 1.1, y + .12, y + .47, -1.55, -.45, H.marbleK, M.Marble)
				xa = xa + 1.4
			end
		end
	end
	-- cam kapaklar (pirinc cita)
	for _, s in ipairs({ { -hw, 0 }, { 0, hw } }) do
		local a, b2 = s[1] + .02, s[2] - .02
		local z0, z1 = -d - .12, -d
		k.b(a, b2, .5, .62, z0, z1, H.brass, M.Metal)
		k.b(a, b2, h - .12, h, z0, z1, H.brass, M.Metal)
		k.b(a, a + .12, .62, h - .12, z0, z1, H.brass, M.Metal)
		k.b(b2 - .12, b2, .62, h - .12, z0, z1, H.brass, M.Metal)
		local g = k.b(a + .12, b2 - .12, .62, h - .12, z0 + .04, z1 - .04, rgb(190, 200, 200), M.Glass, { tr = .7 })
		g:SetAttribute("Unbreakable", true)
	end
	return k.m
end

-- =====================================================================================================
-- EV OBJELERI 4: banyo (asma klozet, yuzer lavabo, LED ayna, cam dus, serbest kuvet, havlu radyatoru),
-- perdeler, teras mobilyalari
-- =====================================================================================================
local PORC = rgb(246, 246, 244)

-- ---------------------------------------------------------------------------------------- asma klozet + gomme rezervuar paneli (z = 0 duvar)
function OBJ.WallToilet(cf, par, o)
	o = o or {}
	local k = kit("WallToilet", cf, par)
	-- rezervuar kaplamasi (tezgah gibi duvar boyu raf)
	local pw = o.pw or 5
	k.b(-pw / 2, pw / 2, 0, 3.8, -1.0, 0, o.panel or H.tileG, M.Tile)
	k.b(-pw / 2 - .05, pw / 2 + .05, 3.8, 3.95, -1.1, 0, H.stone, M.Marble)
	-- kumanda plakasi (siyah, iki tus)
	k.b(-.6, .6, 4.6, 5.4, -.06, 0, H.black, M.Metal)
	k.b(-.52, -.04, 4.68, 5.32, -.1, -.06, H.charcoal, M.Metal)
	k.b(.04, .52, 4.68, 5.32, -.1, -.06, H.charcoal, M.Metal)
	-- hazne (asma): duvar paneline temas eden govde, yerden yuksekte
	k.chb(-.85, .85, .9, 2.25, -3.2, -1.0, .4, PORC, M.Marble)
	k.b(-.75, .75, 2.25, 2.3, -3.15, -1.15, H.charcoal, M.Marble)
	k.chb(-.9, .9, 2.3, 2.45, -3.3, -1.1, .42, PORC, M.Marble, { name = "Seat" })
	k.chb(-.88, .88, 2.45, 2.6, -3.25, -1.2, .4, PORC, M.Marble, { name = "Lid" })
	-- kagit tutucu (yan duvara degil panel ustu) + yedek rulo
	local px = pw / 2 - .5
	k.b(px - .5, px + .5, 3.95, 4.05, -.9, -.4, H.black, M.Metal)
	k.cy("x", px - .45, 4.05 + .25, -.65, .9, .5, PORC, M.Fabric)
	return k.m
end

-- ---------------------------------------------------------------------------------------- yuzer lavabo dolabi + LED aynali dolap + duvar bataryasi (z = 0 duvar)
function OBJ.FloatVanity(cf, par, o)
	o = o or {}
	local k = kit("FloatVanity", cf, par)
	local w = o.w or 7.4
	local hw = w / 2
	local cab = o.cab or H.charcoal
	local d = 2.2
	-- dolap (iki kapak + orta iki cekmece)
	k.b(-hw, hw, 1.2, 3.2, -d + .08, 0, cab, M.Wood)
	local fr = { { -hw, -hw + 2.2 }, { -hw + 2.2, hw - 2.2 }, { hw - 2.2, hw } }
	for i, f in ipairs(fr) do
		if i == 2 then
			k.b(f[1] + .02, f[2] - .02, 1.25, 2.18, -d, -d + .08, cab, M.Wood)
			k.b(f[1] + .02, f[2] - .02, 2.22, 3.15, -d, -d + .08, cab, M.Wood)
		else
			k.b(f[1] + .02, f[2] - .02, 1.25, 3.15, -d, -d + .08, cab, M.Wood)
		end
	end
	k.b(-hw + .2, hw - .2, 1.16, 1.2, -d + .3, -.3, H.glow, M.Neon)
	-- tas tezgah + entegre hazne (ust yuzde koyu kenarli cukur gorunumu)
	k.b(-hw - .05, hw + .05, 3.2, 3.55, -d - .15, 0, H.stone, M.Marble)
	k.b(-1.6, 1.6, 3.55, 3.57, -1.85, -.55, H.stoneD, M.Marble)
	k.b(-1.45, 1.45, 3.57, 3.58, -1.75, -.65, rgb(214, 210, 204), M.Marble)
	-- duvar bataryasi (siyah)
	k.b(-.7, .7, 4.0, 4.4, -.06, 0, H.black, M.Metal)
	k.cy("z", 0, 4.2, -.8, .74, .16, H.black, M.Metal)
	k.b(.35, .55, 4.1, 4.3, -.32, -.06, H.black, M.Metal)
	-- sabunluklar
	k.cy("y", -hw + .7, 3.55, -.6, .9, .45, H.ivory, M.Marble)
	k.cy("y", -hw + .7, 4.45, -.6, .25, .14, H.black, M.Metal)
	k.cy("y", -hw + 1.3, 3.55, -.5, .75, .4, H.ivory, M.Marble)
	k.cy("y", hw - .7, 3.55, -.6, .6, .5, H.marbleK, M.Marble)
	-- LED aynali dolap + alt acik raf
	local mw, my0, my1 = w - .4, 6.2, 10.2
	k.b(-mw / 2, mw / 2, my0, my1, -.9, 0, H.black, M.Metal)
	k.b(-mw / 2, mw / 2, my0 - 1.0, my0 - .9, -.9, 0, H.black, M.Metal)
	k.b(-mw / 2, -mw / 2 + .1, my0 - .9, my0, -.9, 0, H.black, M.Metal)
	k.b(mw / 2 - .1, mw / 2, my0 - .9, my0, -.9, 0, H.black, M.Metal)
	k.b(-mw / 2 + .1, mw / 2 - .1, my0 - .9, my0, -.06, 0, rgb(36, 36, 38), M.Metal)
	k.b(-mw / 2 + .1, mw / 2 - .1, my0 - .04, my0, -.85, -.06, H.glow, M.Neon)
	for i, x in ipairs({ -mw / 2 + .6, -mw / 2 + 1.3, mw / 2 - 1.6, mw / 2 - .8 }) do
		k.cy("y", x, my0 - .9, -.5, .45 + (i % 2) * .2, .3, (i % 2 == 0) and H.ivory or H.stone, M.Marble)
	end
	local mir = k.b(-mw / 2 + .15, mw / 2 - .15, my0 + .15, my1 - .15, -.94, -.9, rgb(206, 214, 218), M.Glass, { ref = .55, name = "Mirror" })
	mir:SetAttribute("Unbreakable", true)
	-- ayna icinde LED cerceve
	local fz0, fz1 = -.96, -.94
	k.b(-mw / 2 + .45, mw / 2 - .45, my1 - .55, my1 - .45, fz0, fz1, H.glowC, M.Neon)
	k.b(-mw / 2 + .45, mw / 2 - .45, my0 + .45, my0 + .55, fz0, fz1, H.glowC, M.Neon)
	k.b(-mw / 2 + .45, -mw / 2 + .55, my0 + .55, my1 - .55, fz0, fz1, H.glowC, M.Neon)
	local led = k.b(mw / 2 - .55, mw / 2 - .45, my0 + .55, my1 - .55, fz0, fz1, H.glowC, M.Neon)
	if o.light then addLight(led, nil, 12, .5, H.glowC) end
	return k.m
end

-- ---------------------------------------------------------------------------------------- dus kabini: mozaik zemin, cam bolme, tavan yagmurlama, el dusu, nis raf
-- cf = dus alaninin ic kosesi degil merkezi; w (x) x d (z). Arka duvar +Z (z = d/2), yan duvar +X (x = w/2)
function OBJ.Shower(cf, par, o)
	o = o or {}
	local k = kit("Shower", cf, par)
	local w, d = o.w or 7, o.d or 8.8
	local hw, hd = w / 2, d / 2
	-- mozaik zemin (koyu kucuk karolar + derz)
	k.b(-hw, hw, 0, .02, -hd, hd, rgb(70, 72, 74), M.Concrete)
	local ts = .8
	local nx, nz = math.floor(w / ts), math.floor(d / ts)
	local gx, gz = (w - nx * ts) / 2, (d - nz * ts) / 2
	for i = 0, nx - 1 do
		for j = 0, nz - 1 do
			local x0 = -hw + gx + i * ts + .03
			local z0 = -hd + gz + j * ts + .03
			k.b(x0, x0 + ts - .06, .02, .06, z0, z0 + ts - .06, ((i + j) % 2 == 0) and rgb(96, 98, 100) or rgb(84, 86, 88), M.Tile)
		end
	end
	-- lineer gider
	k.b(-hw + .4, hw - .4, .06, .07, hd - .6, hd - .35, rgb(150, 152, 156), M.Metal)
	-- cam bolme (on yuz -Z, giris -X ucunda bosluk) + siyah profil
	local gx1 = -hw + 4.4
	local g = k.b(gx1, hw, .06, 12.6, -hd - .04, -hd + .04, rgb(206, 220, 222), M.Glass, { tr = .78, ref = .08, name = "ShowerGlass" })
	g:SetAttribute("Unbreakable", true)
	k.b(gx1 - .1, gx1, .06, 12.6, -hd - .06, -hd + .06, H.black, M.Metal)
	k.b(gx1, hw, 12.6, 12.7, -hd - .06, -hd + .06, H.black, M.Metal)
	k.b(gx1, hw, .06, .14, -hd - .06, -hd - .04, H.black, M.Metal)
	-- tavana sabit destek cubugu
	k.b(gx1 - .05, gx1 + .05, 12.7, o.ceil or 14.8, -hd - .05, -hd + .05, H.black, M.Metal)
	-- yagmurlama basligi (tavandan) + el dusu (arka duvarda)
	local cz = .4
	k.cy("y", 0, 12.5, cz, (o.ceil or 14.8) - 12.5, .14, H.black, M.Metal)
	k.cy("y", 0, 12.3, cz, .2, 2.2, H.black, M.Metal)
	k.cy("y", 0, 12.26, cz, .04, 2.0, rgb(150, 150, 154), M.Metal)
	-- arka duvar: termostatik batarya + el dusu cubugu
	local bz = hd
	k.b(-.5, .5, 4.0, 5.2, bz - .08, bz, H.black, M.Metal)
	k.cy("z", -.25, 4.6, bz - .3, .22, .3, H.black, M.Metal)
	k.cy("z", .25, 4.6, bz - .3, .22, .3, H.black, M.Metal)
	k.b(1.4, 1.55, 3.6, 8.4, bz - .2, bz - .1, H.black, M.Metal)
	k.b(1.4, 1.55, 3.6, 3.7, bz - .1, bz, H.black, M.Metal)
	k.b(1.4, 1.55, 8.3, 8.4, bz - .1, bz, H.black, M.Metal)
	k.b(1.3, 1.65, 6.6, 7.0, bz - .4, bz - .2, H.black, M.Metal)
	k.b(.9, 1.3, 6.75, 6.85, bz - .35, bz - .25, H.black, M.Metal)
	k.cy("y", .85, 6.85, bz - .3, 1.1, .18, H.black, M.Metal)
	k.cy("y", .85, 7.95, bz - .3, .2, .5, H.black, M.Metal)
	-- yan duvar: cikintili nis raf (siyah cerceve, LED, sise)
	local nx0 = hw
	k.b(nx0 - .5, nx0, 10.1, 10.2, -1.4, -.2, H.black, M.Metal)
	k.b(nx0 - .5, nx0, 4.2, 4.3, -1.4, -.2, H.black, M.Metal)
	k.b(nx0 - .5, nx0, 4.3, 10.1, -1.4, -1.3, H.black, M.Metal)
	k.b(nx0 - .5, nx0, 4.3, 10.1, -.3, -.2, H.black, M.Metal)
	k.b(nx0 - .05, nx0, 4.3, 10.1, -1.3, -.3, rgb(30, 30, 32), M.Metal)
	for i, y in ipairs({ 6.2, 8.2 }) do
		k.b(nx0 - .5, nx0 - .05, y, y + .08, -1.3, -.3, H.black, M.Metal)
	end
	for i, p in ipairs({ { 4.3, -.95, .9 }, { 4.3, -.55, .7 }, { 6.28, -.8, .8 }, { 8.28, -.9, .6 }, { 8.28, -.55, .9 } }) do
		k.cy("y", nx0 - .2 - .25, p[1], p[2], p[3], .26, (i % 2 == 0) and H.ivory or H.charcoal, M.Marble, { nc = true })
	end
	-- asili havlu (cam profil ustune)
	k.b(gx1 - .1, gx1, 7.2, 10.6, -hd + .06, -hd + .16, H.greyL, M.Fabric, { nc = true })
	return k.m
end

-- ---------------------------------------------------------------------------------------- serbest duran kuvet (yuvarlatilmis) + zemin bataryasi
function OBJ.Bathtub(cf, par, o)
	o = o or {}
	local k = kit("Bathtub", cf, par)
	local w, d = o.w or 9.6, o.d or 4.4
	local hw, hd = w / 2, d / 2
	k.chb(-hw + .5, hw - .5, 0, .25, -hd + .4, hd - .4, .9, H.charcoal, M.Marble)
	k.chb(-hw, hw, .25, 2.6, -hd, hd, 1.4, PORC, M.Marble)
	-- ic hazne gorunumu (ust yuzde)
	k.chb(-hw + .45, hw - .45, 2.6, 2.62, -hd + .45, hd - .45, 1.0, rgb(226, 230, 232), M.Marble)
	k.chb(-hw + .6, hw - .6, 2.62, 2.64, -hd + .6, hd - .6, .9, rgb(176, 206, 214), M.Glass, { tr = .4 })
	-- ayakli batarya
	local fx = hw + .9
	k.cy("y", fx, 0, 0, .1, .7, H.black, M.Metal)
	k.cy("y", fx, .1, 0, 3.6, .16, H.black, M.Metal)
	chain(k, { V(fx, 3.7, 0), V(fx, 3.95, 0), V(fx - .4, 4.05, 0), V(fx - .9, 3.75, 0) }, .14, H.black, M.Metal)
	k.b(fx + .08, fx + .4, 3.1, 3.2, -.05, .05, H.black, M.Metal)
	-- kenarda tahta tepsi + mum
	k.b(-hw + 1.2, -hw + 3.0, 2.64, 2.74, -hd - .2, hd + .2, H.oak, M.Wood)
	k.cy("y", -hw + 1.6, 2.74, .3, .4, .35, H.ivory, M.Marble)
	k.b(-hw + 2.1, -hw + 2.7, 2.74, 2.84, -.6, -.1, H.greige, M.Fabric)
	return k.m
end

-- ---------------------------------------------------------------------------------------- havlu radyatoru (yatay borulu, siyah; z = 0 duvar)
function OBJ.TowelLadder(cf, par, o)
	o = o or {}
	local k = kit("TowelLadder", cf, par)
	local w, h = o.w or 2.6, o.h or 6
	k.b(-w / 2, -w / 2 + .14, 1.0, 1.0 + h, -.35, -.21, H.black, M.Metal)
	for _, y in ipairs({ 1.4, h + .6 }) do
		k.cy("z", -w / 2 + .07, y, -.21, .21, .1, H.black, M.Metal)
	end
	for i = 0, 5 do
		local y = 1.3 + i * (h - .6) / 5
		k.cy("x", -w / 2 + .14, y, -.28, w - .14, .1, H.black, M.Metal)
	end
	-- katlanmis havlu (cubuklarin onunde, noclip)
	k.b(-w / 2 + .5, w / 2 - .3, 2.2, 5.2, -.46, -.33, H.ivory, M.Fabric, { nc = true })
	return k.m
end

-- ---------------------------------------------------------------------------------------- banyo paspasi + terlik
function OBJ.BathMat(cf, par, o)
	o = o or {}
	local k = kit("BathMat", cf, par, true)
	k.b(-1.6, 1.6, 0, .06, -1.0, 1.0, o.col or H.greyL, M.Fabric)
	for _, x in ipairs({ -.55, .25 }) do
		k.b(x, x + .5, .06, .16, -.6, .5, H.sand, M.Fabric)
		k.b(x + .05, x + .45, .16, .26, -.1, .3, H.sand, M.Fabric)
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- perde (tul / fon): x boyunca genislik, ust ray y = h (cf zemin), kivrimlar
-- duvar +Z tarafinda; perde z -t..0 bandinda. Noclip.
function OBJ.Curtain(cf, par, o)
	o = o or {}
	local k = kit(o.sheer and "SheerCurtain" or "Curtain", cf, par, true)
	local w, h = o.w or 6, o.h or 13.6
	local col = o.col or (o.sheer and H.sheer or H.drape)
	local tr = o.sheer and .35 or 0
	local fold = .55
	local n = math.max(2, math.floor(w / fold))
	local fw = w / n
	for i = 0, n - 1 do
		local x = -w / 2 + i * fw
		local back = (i % 2 == 0)
		local z0, z1 = back and -.2 or -.32, back and -.08 or -.2
		k.b(x, x + fw, .12, (o.rail == false and o.full) and h or (h - .12), z0, z1, col, M.Fabric, { tr = tr })
	end
	if o.rail ~= false then
		k.b(-w / 2 - .1, w / 2 + .1, h - .12, h, -.4, 0, H.black, M.Metal)
		if o.mount then
			for _, sx in ipairs({ -1, 1 }) do
				local x = sx * (w / 2 + .1) - sx * .12
				k.b(x - .08, x + .08, h - .12, h, 0, o.mount, H.black, M.Metal)
			end
		end
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- teras: tik kanepe (minderli)
function OBJ.TeakSofa(cf, par, o)
	o = o or {}
	local k = kit("TeakSofa", cf, par)
	local w = o.w or 9
	local hw = w / 2
	local tk = rgb(150, 108, 70)
	local cu = o.cush or H.linen
	for _, x in ipairs({ -hw, hw - .3 }) do
		k.b(x, x + .3, 0, 2.6, -1.8, 1.8, tk, M.Wood)
		k.b(x, x + .3, 2.6, 4.0, 1.2, 1.8, tk, M.Wood)
	end
	k.b(-hw + .3, hw - .3, .6, .9, -1.8, 1.8, tk, M.Wood)
	k.b(-hw + .3, hw - .3, 1.8, 2.0, 1.45, 1.8, tk, M.Wood)
	for i = 0, math.floor((w - .6) / .7) - 1 do
		local x = -hw + .35 + i * .7
		k.b(x, x + .55, 2.0, 3.8, 1.5, 1.8, tk, M.Wood)
	end
	k.b(-hw + .3, hw - .3, 3.8, 4.0, 1.45, 1.8, tk, M.Wood)
	local n = math.max(1, math.floor((w - .6) / 3.2 + .5))
	local pw = (w - .6) / n
	for i = 0, n - 1 do
		local a = -hw + .3 + i * pw + .03
		k.b(a, a + pw - .06, .9, 1.6, -1.75, 1.45, cu, M.Fabric)
		k.b(a, a + pw - .06, 1.6, 3.6, .85, 1.45, cu, M.Fabric)
	end
	k.b(-hw + .7, -hw + 2.0, 1.6, 2.7, .45, .85, H.clay, M.Fabric)
	k.b(hw - 2.0, hw - .7, 1.6, 2.7, .45, .85, H.sand, M.Fabric)
	return k.m
end

-- ---------------------------------------------------------------------------------------- teras: sezlong
function OBJ.Lounger(cf, par, o)
	o = o or {}
	local k = kit("Lounger", cf, par)
	local tk = rgb(150, 108, 70)
	k.b(-1.4, -1.2, 0, 1.1, -4, 4, tk, M.Wood)
	k.b(1.2, 1.4, 0, 1.1, -4, 4, tk, M.Wood)
	k.b(-1.2, 1.2, .8, 1.1, -4, 4, tk, M.Wood)
	k.b(-1.2, 1.2, 1.1, 1.5, -4, 1.4, o.cush or H.linen, M.Fabric)
	-- kalkik sirtlik
	local L, ang = 3.0, RAD(38)
	local cy, cz = 1.1 + math.cos(ang) * .2 + math.sin(ang) * L / 2, 1.4 + math.sin(ang) * .2 + math.cos(ang) * L / 2
	k.br(0, cy, cz, 2.4, .4, L, ANG(-ang, 0, 0), o.cush or H.linen, M.Fabric)
	k.b(-.8, .8, 1.5, 1.9, -3.4, -2.6, H.ivory, M.Fabric)
	return k.m
end

-- ---------------------------------------------------------------------------------------- teras: kare yan sehpa (tik)
function OBJ.TeakTable(cf, par, o)
	o = o or {}
	local k = kit("TeakTable", cf, par)
	local tk = rgb(150, 108, 70)
	local s2, h = (o.s2 or 3) / 2, o.h or 1.4
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			local x, z = sx * (s2 - .2), sz * (s2 - .2)
			k.b(x - .15, x + .15, 0, h - .15, z - .15, z + .15, tk, M.Wood)
		end
	end
	-- citalar altinda iki capraz kayit (ayaklar arasinda)
	for _, sz in ipairs({ -1, 1 }) do
		local z = sz * (s2 - .2)
		k.b(-(s2 - .2) + .15, (s2 - .2) - .15, h - .3, h - .15, z - .1, z + .1, tk, M.Wood)
	end
	local n = math.floor(2 * s2 / .5)
	for i = 0, n - 1 do
		local x = -s2 + i * (2 * s2 / n)
		k.b(x + .03, x + 2 * s2 / n - .03, h - .15, h, -s2, s2, tk, M.Wood)
	end
	if o.lantern then
		k.b(-.4, .4, h, h + .1, -.4, .4, H.black, M.Metal)
		for _, sx in ipairs({ -1, 1 }) do
			for _, sz in ipairs({ -1, 1 }) do
				local xa, za = (sx < 0) and -.4 or .32, (sz < 0) and -.4 or .32
				k.b(xa, xa + .08, h + .1, h + 1.3, za, za + .08, H.black, M.Metal)
			end
		end
		k.b(-.4, .4, h + 1.3, h + 1.4, -.4, .4, H.black, M.Metal)
		local c = k.b(-.15, .15, h + .1, h + .6, -.15, .15, H.glow, M.Neon)
		if o.light then addLight(c, nil, 12, .7, H.glow) end
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- teras: pergola (tik dikmeler, ust citalar; cf zemin, w x d)
function OBJ.Pergola(cf, par, o)
	o = o or {}
	local k = kit("Pergola", cf, par)
	local w, d, h = o.w or 16, o.d or 11, o.h or 11
	local hw, hd = w / 2, d / 2
	local tk = rgb(132, 96, 64)
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			local x, z = sx * (hw - .4), sz * (hd - .4)
			k.b(x - .4, x + .4, .3, h, z - .4, z + .4, tk, M.Wood)
			k.b(x - .55, x + .55, 0, .3, z - .55, z + .55, H.charcoal, M.Metal)
		end
	end
	-- kirisler (x boyunca iki uzun kiris) + capraz citalar
	for _, sz in ipairs({ -1, 1 }) do
		local z = sz * (hd - .4)
		k.b(-hw, hw, h, h + 1.0, z - .3, z + .3, tk, M.Wood)
	end
	local n = math.floor(w / 1.1)
	for i = 0, n - 1 do
		local x = -hw + .2 + i * (w - .4 - .3) / (n - 1)
		k.b(x, x + .3, h + 1.0, h + 1.6, -hd, hd, tk, M.Wood)
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- teras: dikdortgen beton saksi + sus otlari / kucuk calilar (yapraklar noclip)
function OBJ.GrassPlanter(cf, par, o)
	o = o or {}
	local k = kit("Planter", cf, par)
	local w, d, h = o.w or 8, o.d or 2.4, o.h or 2.2
	local hw, hd = w / 2, d / 2
	k.b(-hw, hw, 0, h, -hd, hd, H.stoneD, M.Concrete)
	k.b(-hw + .2, hw - .2, h, h + .04, -hd + .2, hd - .2, rgb(72, 56, 42), M.Ground)
	k.flags.nc = true
	local gc = { rgb(150, 162, 110), rgb(176, 170, 120), rgb(124, 146, 96) }
	local n = math.floor((w - .8) / 1.15)
	for i = 0, n - 1 do
		local x = -hw + .8 + i * 1.15
		for j, a in ipairs({ -18, 0, 18 }) do
			local L = 2.6 + ((i + j) % 3) * .5
			local rot = ANG(0, 0, RAD(a))
			local dx = math.sin(RAD(-a)) * L / 2
			k.br(x + dx, h + .06 + math.cos(RAD(a)) * L / 2, (j - 2) * .45, .08, L, .3, rot, gc[((i + j) % 3) + 1], M.LeafyGrass)
		end
	end
	k.flags.nc = false
	return k.m
end

-- =====================================================================================================
-- v2 OBJELERI (oncekilerin yerine gecer): duz govdeli bitkiler (canli yesil cimen malzemesi), modern cop kovasi,
-- bukle berjer (belirgin renk), detayli ic ice sehpa, modern sezlong, gomme kitaplik, tavana kadar gomme
-- saklanma dolaplari, cati seridi objeleri (klima dis unitesi, servis kapisi, aplik)
-- =====================================================================================================
local GR = { rgb(64, 172, 60), rgb(92, 196, 70), rgb(46, 150, 56), rgb(122, 206, 82) }

-- kure yerlestirici: kureler birbirine ve dal silindirlerine degmeden (gercek kure testi) yerlesir
local function packer(k)
	local P = { balls = {}, segs = {} }
	local function segDist(p, a, b)
		local ab = b - a
		local t = math.clamp((p - a):Dot(ab) / ab:Dot(ab), 0, 1)
		return (p - (a + ab * t)).Magnitude
	end
	function P.seg(a, b, r) table.insert(P.segs, { a, b, r }) end
	function P.ok(c, r)
		for _, q in ipairs(P.balls) do if (q[1] - c).Magnitude < q[2] + r + .012 then return false end end
		for _, s in ipairs(P.segs) do if segDist(c, s[1], s[2]) < r + s[3] * 1.45 + .012 then return false end end
		return true
	end
	function P.add(c, r, col, mat, force)
		if not force and not P.ok(c, r) then return false end
		table.insert(P.balls, { c, r })
		k.ball(c.X, c.Y, c.Z, 2 * r, col, mat or M.Grass)
		return true
	end
	return P
end
-- fibonacci kure yonleri
local function fib(n, i)
	local y = 1 - (i + .5) / n * 2
	local r = math.sqrt(math.max(0, 1 - y * y))
	local a = i * 2.39996
	return V(math.cos(a) * r, y, math.sin(a) * r)
end

-- ---------------------------------------------------------------------------------------- zeytin / sus agaci (duz govde, yogun yesil tac)
function OBJ.OliveTree(cf, par, o)
	o = o or {}
	local k = kit("OliveTree", cf, par, false, o.s or 1)
	local pc = o.pot or H.stone
	-- saksi: alt taban, govde, kalin agiz, ince koyu bant
	k.cy("y", 0, 0, 0, .18, 2.3, H.charcoal, M.Concrete)
	k.cy("y", 0, .18, 0, 1.0, 2.5, pc, M.Concrete)
	k.cy("y", 0, 1.18, 0, .08, 2.56, H.stoneD, M.Concrete)
	k.cy("y", 0, 1.26, 0, 1.1, 2.62, pc, M.Concrete)
	k.cy("y", 0, 2.36, 0, .24, 2.9, pc, M.Concrete)
	k.cy("y", 0, 2.6, 0, .04, 2.6, rgb(70, 54, 40), M.Ground)
	local y0 = 2.64
	-- kabuk dokulu toprak ustu: kucuk cakil taslari
	for i = 0, 7 do
		local a = i * PI / 4 + .3
		k.ball(math.sin(a) * .95, y0 + .1, math.cos(a) * .95, .2, (i % 2 == 0) and H.stone or H.stoneD, M.Pebble)
	end
	-- duz govde + tepe dugumu
	local tr = rgb(104, 88, 72)
	local th = o.trunk or 5.2
	k.cy("y", 0, y0, 0, .3, .5, tr, M.Wood, { name = "TrunkFlare" })
	k.cy("y", 0, y0 + .3, 0, th - .3, .34, tr, M.Wood)
	local HR = .42
	local hubC = V(0, y0 + th + HR, 0)
	k.ball(hubC.X, hubC.Y, hubC.Z, 2 * HR, tr, M.Wood)
	local P = packer(k)
	P.balls[1] = { hubC, HR }
	P.seg(V(0, y0, 0), V(0, y0 + th, 0), .17)
	-- duz dallar (yukari-disari) + uclarinda yaprak kumeleri
	local dirs = { V(1, 1.1, .2), V(-.9, 1.2, .5), V(.1, 1.3, -1), V(-.5, 1.0, -.9), V(.6, 1.4, 1), V(0, 1, 0) }
	local lens = { 1.9, 1.8, 1.7, 1.6, 1.8, 1.3 }
	k.flags.nc = true
	local clusters = {}
	for i, d in ipairs(dirs) do
		local u = d.Unit
		local a = hubC + u * (HR + .01)
		local b = a + u * lens[i]
		local pp = u:Cross(V(0, 1, 0))
		if pp.Magnitude < 1e-3 then pp = V(1, 0, 0) end
		local mid = (a + b) / 2
		k.br(mid.X, mid.Y, mid.Z, lens[i], .13, .13, CFrame.fromMatrix(V(), u, pp.Unit), tr, M.Wood, { shape = "Cyl" })
		P.seg(a, b, .065)
		table.insert(clusters, { b + u * .9, .76 })
	end
	-- kume cekirdekleri
	for i, c in ipairs(clusters) do c.ok = P.add(c[1], c[2], GR[(i % 4) + 1], M.Grass) end
	-- cekirdek cevresi yapraklar (her kumeye 14 deneme)
	for i, c in ipairs(clusters) do
		if c.ok then for j = 0, 15 do
			local dv = fib(16, j)
			local r = .42 + ((i + j) % 3) * .08
			P.add(c[1] + dv * (c[2] + r + .015), r, GR[((i + j) % 4) + 1], M.Grass)
		end end
	end
	-- dis katman kucuk yapraklar
	for i, c in ipairs(clusters) do
		if c.ok then for j = 0, 23 do
			local dv = fib(24, j)
			local r = .26
			P.add(c[1] + dv * (c[2] + .84 + r), r, GR[((i + j + 1) % 4) + 1], M.Grass)
		end end
	end
	k.flags.nc = false
	return k.m
end

-- ---------------------------------------------------------------------------------------- teras saksisi: budanmis simsir cit + iki top simsir
function OBJ.GrassPlanter(cf, par, o)
	o = o or {}
	local k = kit("Planter", cf, par)
	local w, d, h = o.w or 8, o.d or 2.4, o.h or 2.2
	local hw, hd = w / 2, d / 2
	-- beton saksi: kaide, govde, ust kapak (pahli)
	k.b(-hw + .1, hw - .1, 0, .15, -hd + .1, hd - .1, H.charcoal, M.Concrete)
	k.b(-hw, hw, .15, h - .25, -hd, hd, H.stoneD, M.Concrete)
	k.b(-hw - .05, hw + .05, h - .25, h, -hd - .05, -hd + .2, H.stone, M.Concrete)
	k.b(-hw - .05, hw + .05, h - .25, h, hd - .2, hd + .05, H.stone, M.Concrete)
	k.b(-hw - .05, -hw + .2, h - .25, h, -hd + .2, hd - .2, H.stone, M.Concrete)
	k.b(hw - .2, hw + .05, h - .25, h, -hd + .2, hd - .2, H.stone, M.Concrete)
	k.b(-hw + .2, hw - .2, h - .25, h - .2, -hd + .2, hd - .2, rgb(70, 54, 40), M.Ground)
	local sy = h - .2
	k.flags.nc = true
	-- cit govdesi (iki kademeli pahli blok) + ust yuzde kucuk kubbeler
	local cx0, cx1 = -hw + 1.9, hw - 1.9
	k.chb(cx0, cx1, sy, sy + 1.5, -hd + .3, hd - .3, .35, GR[1], M.Grass)
	k.chb(cx0 + .15, cx1 - .15, sy + 1.5, sy + 1.85, -hd + .45, hd - .45, .3, GR[2], M.Grass)
	local P = packer(k)
	local n = math.floor((cx1 - cx0 - .6) / .62)
	for i = 0, n - 1 do
		local x = cx0 + .45 + i * ((cx1 - cx0 - .9) / math.max(1, n - 1))
		P.add(V(x, sy + 1.85 + .25, ((i % 2 == 0) and -.25 or .25)), .25, GR[(i % 4) + 1], M.Grass)
	end
	-- iki uc: top simsir (topraga oturur)
	for _, sx in ipairs({ -1, 1 }) do
		local r = .78
		P.add(V(sx * (hw - .2 - r - .02), sy + r, 0), r, GR[3], M.Grass, true)
		for j = 0, 9 do
			local dv = fib(10, j)
			local q = V(sx * (hw - .2 - r - .02), sy + r, 0) + dv * (r + .2)
			local inside = math.abs(q.X) <= hw - .2 - .2 and math.abs(q.Z) <= hd - .2 - .2
			if dv.Y > -.2 and (inside or q.Y - .19 >= h + .01) then
				P.add(q, .19, GR[(j % 4) + 1], M.Grass)
			end
		end
	end
	k.flags.nc = false
	return k.m
end

-- ---------------------------------------------------------------------------------------- pedalli modern cop kovasi (paslanmaz celik, siyah kapak)
function OBJ.TrashBin(cf, par, o)
	o = o or {}
	local k = kit("PedalBin", cf, par, false, o.s or 1)
	local st = rgb(186, 188, 190)
	k.cy("y", 0, 0, 0, .14, 1.62, H.black, M.Metal)
	k.cy("y", 0, .14, 0, .06, 1.66, H.charcoal, M.Metal)
	k.cy("y", 0, .2, 0, 2.2, 1.6, st, M.Metal, { ref = .12 })
	k.cy("y", 0, 2.4, 0, .08, 1.64, C.chrome, M.Metal, { ref = .2 })
	k.cy("y", 0, 2.48, 0, .1, 1.58, H.black, M.Metal)
	k.cy("y", 0, 2.58, 0, .05, 1.3, H.charcoal, M.Metal)
	-- arka mentese bloku + on pedal
	k.b(-.28, .28, 2.22, 2.56, .9, 1.03, H.black, M.Metal)
	k.b(-.35, .35, .05, .16, -1.25, -.92, C.chrome, M.Metal)
	k.b(-.3, .3, .16, .19, -1.2, -.95, H.black, M.Rubber)
	-- ince dikey kosesiz cizgiler (fircalanmis celik izi)
	return k.m
end

-- ---------------------------------------------------------------------------------------- yuvarlak sirtli bukle berjer (belirgin renk, ceviz ayak, pirinc kaps)
function OBJ.Armchair(cf, par, o)
	o = o or {}
	local k = kit("Armchair", cf, par)
	local col = o.col or rgb(170, 84, 56)
	local col2 = o.col2 or rgb(150, 70, 46)
	-- ayaklar (ceviz, pirinc uclu)
	for _, p in ipairs({ { -1.25, -1.15 }, { 1.25, -1.15 }, { -1.25, 1.15 }, { 1.25, 1.15 } }) do
		k.cy("y", p[1], 0, p[2], .1, .22, H.brass, M.Metal)
		k.cy("y", p[1], .1, p[2], .7, .28, H.walnut, M.Wood)
	end
	k.cy("y", 0, .8, 0, .1, 3.3, H.walnut, M.Wood)
	-- oturma govdesi + yastik + biye
	k.cy("y", 0, .9, 0, .85, 3.6, col, M.Fabric)
	k.cy("y", 0, 1.75, 0, .05, 3.64, col2, M.Fabric)
	k.cy("y", 0, 1.8, 0, .5, 2.86, col, M.Fabric)
	k.cy("y", 0, 2.3, 0, .05, 2.6, col2, M.Fabric)
	-- kavisli sirt + kolcaklar: arka 200 derecelik halka, onde alcalir
	local n, ri, t = 40, 1.56, .34
	local arc = 210
	for i = 0, n - 1 do
		local a = RAD(-arc / 2 + (i + .5) * arc / n)
		local f = math.abs((i + .5) / n - .5) * 2         -- 0 arka orta, 1 on uclar
		local top = 3.75 - f * f * 1.05
		local half = ri * math.tan(RAD(arc / n) / 2) * .96
		local r = ri + t / 2
		-- yerel +Z sirt: a = 0 -> +Z
		k.br(math.sin(a) * r, (1.8 + top) / 2, math.cos(a) * r, half * 2, top - 1.8, t, ANG(0, a, 0), col, M.Fabric)
		k.br(math.sin(a) * r, top + .03, math.cos(a) * r, half * 2, .06, t + .04, ANG(0, a, 0), col2, M.Fabric)
	end
	-- bel yastigi
	k.br(0, 2.85, .95, 1.5, .8, .28, ANG(RAD(-12), 0, 0), o.pillow or H.sand, M.Fabric)
	return k.m
end

-- ---------------------------------------------------------------------------------------- ic ice iki sehpa (mermer ust, pirinc cerceve, ara halka)
function OBJ.NestTables(cf, par, o)
	o = o or {}
	local k = kit("NestTables", cf, par)
	local top = o.top or H.marbleK
	local function tbl(cx, cz, d, h)
		local R = d / 2 - .45
		for _, a in ipairs({ .3, .3 + 2 * PI / 3, .3 + 4 * PI / 3 }) do
			local x, z = cx + math.sin(a) * R, cz + math.cos(a) * R
			k.cy("y", x, 0, z, .06, .26, H.brass, M.Metal)
			k.cy("y", x, .06, z, h - .5, .14, H.brass, M.Metal)
		end
		-- ara halka (bacaklarin ic yuzune temas eden ince halka)
		k.ring(cx, cz, R - .08 - .06, .06, h * .38, h * .38 + .06, 18, H.brass, M.Metal)
		-- ust cerceve, pirinc kenar bandi, mermer ust (pahli iki kat)
		k.cy("y", cx, h - .44, cz, .1, d - .3, H.brass, M.Metal)
		k.cy("y", cx, h - .34, cz, .08, d + .04, H.brass, M.Metal)
		k.cy("y", cx, h - .26, cz, .18, d, top, M.Marble, { ref = .12 })
		k.cy("y", cx, h - .08, cz, .08, d - .14, top, M.Marble, { ref = .12 })
		return h
	end
	local h1 = tbl(0, 0, 3.6, 2.0)
	local h2 = tbl(2.65, -1.65, 2.6, 1.4)
	-- servis tepsisi + meyve + kitap + mum
	k.cy("y", -.5, h1, .3, .08, 1.5, H.walnut, M.Wood)
	k.cy("y", -.5, h1 + .08, .3, .06, 1.3, H.walnutD, M.Wood)
	k.ball(-.72, h1 + .14 + .2, .2, .4, rgb(210, 120, 60), M.Fabric)
	k.ball(-.28, h1 + .14 + .2, .45, .4, rgb(214, 172, 66), M.Fabric)
	k.ball(-.5, h1 + .14 + .18, -.15, .36, rgb(176, 52, 46), M.Fabric)
	k.b(.35, 1.25, h1, h1 + .14, -.75, -.05, H.ivory, M.Fabric)
	k.b(.4, 1.2, h1 + .14, h1 + .26, -.7, -.1, H.taupe, M.Fabric)
	k.cy("y", 2.65, h2, -1.65, .5, .36, H.ivory, M.Marble)
	k.cy("y", 2.65, h2 + .5, -1.65, .02, .3, H.glow, M.Neon)
	return k.m
end

-- ---------------------------------------------------------------------------------------- modern sezlong (siyah aluminyum + tik citali govde, ayarli sirt, tekerlek)
function OBJ.Lounger(cf, par, o)
	o = o or {}
	local k = kit("Lounger", cf, par)
	local tk, al = rgb(150, 108, 70), H.charcoal
	local cu = o.cush or H.linen
	local Z0, Z1 = -4.2, 4.2
	-- yan rayler (aluminyum) + tik kaplama
	for _, sx in ipairs({ -1, 1 }) do
		local x0, x1 = (sx < 0) and -1.35 or 1.15, (sx < 0) and -1.15 or 1.35
		k.b(x0, x1, .9, 1.3, Z0, Z1, al, M.Metal)
		local xo0, xo1 = (sx < 0) and -1.4 or 1.35, (sx < 0) and -1.35 or 1.4
		k.b(xo0, xo1, .95, 1.25, Z0 + .1, Z1 - .1, tk, M.Wood)
		-- ayak (ayak ucu) + tekerlek (bas ucu)
		k.b(x0, x1, 0, .9, Z0 + .1, Z0 + .5, al, M.Metal)
		k.b(x0, x1, .55, .9, Z1 - .7, Z1 - .3, al, M.Metal)
		local ax0 = (sx < 0) and (x0 - .07) or x1
		k.b(ax0, ax0 + .07, .42, .58, Z1 - .58, Z1 - .42, al, M.Metal)
		local wx0 = (sx < 0) and (x0 - .27) or (x1 + .07)
		k.b(wx0, wx0 + .2, 0, 1.0, Z1 - .85, Z1 - .15, H.black, M.Rubber)
		k.b(wx0 + (sx < 0 and -.02 or .2), wx0 + (sx < 0 and 0 or .22), .3, .7, Z1 - .7, Z1 - .3, al, M.Metal)
	end
	k.b(-1.15, 1.15, .9, 1.0, Z0 + .1, Z0 + .3, al, M.Metal)
	k.b(-1.15, 1.15, .9, 1.0, Z1 - .3, Z1 - .1, al, M.Metal)
	-- tik citalar
	local z = Z0 + .4
	while z + .42 <= 1.55 do
		k.b(-1.15, 1.15, 1.1, 1.3, z, z + .42, tk, M.Wood)
		z = z + .52
	end
	-- oturma minderi + biye + dugmeler
	k.b(-1.15, 1.15, 1.3, 1.72, Z0 + .3, 1.45, cu, M.Fabric)
	for _, sx in ipairs({ -1, 1 }) do
		k.b(sx * 1.15 - (sx > 0 and .05 or 0), sx * 1.15 + (sx < 0 and .05 or 0), 1.72, 1.76, Z0 + .3, 1.45, H.greige, M.Fabric)
	end
	for i = 0, 3 do
		k.b(-.07, .07, 1.72, 1.75, Z0 + 1.13 + i * 1.15, Z0 + 1.27 + i * 1.15, H.greige, M.Fabric)
	end
	-- ayarli sirt: mentese P (y 1.3, z 1.7), egim
	local ang = RAD(o.back or 36)
	local L = 2.9
	local u = V(0, math.sin(ang), math.cos(ang))
	local nrm = V(0, math.cos(ang), -math.sin(ang))
	local P0 = V(0, 1.3, 1.72)
	local function slab(s0, s1, n0, n1, x0, x1, col, mat)
		local c = P0 + u * ((s0 + s1) / 2) + nrm * ((n0 + n1) / 2)
		k.br((x0 + x1) / 2, c.Y, c.Z, x1 - x0, n1 - n0, s1 - s0, ANG(-ang, 0, 0), col, mat)
	end
	slab(0, L, 0, .2, -1.15, 1.15, tk, M.Wood)
	slab(.55, L, .2, .62, -1.15, 1.15, cu, M.Fabric)
	slab(.55, L, .62, .66, -.04, .04, H.greige, M.Fabric)
	-- sirt destek dikmeleri
	local zs = 3.4
	local ytop = 1.3 + (zs - P0.Z) * math.tan(ang) - .1 * math.tan(ang) - .03
	k.b(-1.15, 1.15, 1.1, 1.3, zs - .1, zs + .1, al, M.Metal)
	for _, sx in ipairs({ -.9, .7 }) do
		k.b(sx, sx + .2, 1.3, ytop, zs - .1, zs + .1, al, M.Metal)
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- duvara gomulu modern kitaplik (z = 0 duvar; tabandan tavana)
local function shelfItems(k, rnd, x0, x1, y, zb, zf, hmax)
	local x = x0 + .1
	local pal = { H.taupe, H.ivory, H.navy, H.clay, H.greyD, rgb(122, 46, 46), rgb(52, 84, 70), H.sand, H.walnut, rgb(44, 58, 86) }
	local guard = 0
	while x < x1 - .4 and guard < 20 do
		guard = guard + 1
		local kind = math.floor(rnd() * 6)
		if kind <= 2 then
			-- dik kitap grubu
			local nb = 4 + math.floor(rnd() * 6)
			for b = 1, nb do
				local bw = .16 + rnd() * .1
				if x + bw > x1 - .1 then break end
				local bh = math.min(hmax - .15, 1.1 + rnd() * .55)
				local dd = .9 + rnd() * .2
				k.b(x, x + bw, y, y + bh, zb - dd, zb - .05, pal[1 + math.floor(rnd() * #pal)], M.Fabric)
				x = x + bw + .005
			end
			x = x + .12
		elseif kind == 3 then
			-- yatay yigin + ustunde kure obje
			local sw = .9
			if x + sw > x1 - .1 then break end
			local yy = y
			for b = 1, 3 do
				local t = .14 + rnd() * .06
				k.b(x + b * .02, x + sw - b * .02, yy, yy + t, zb - 1.0 + b * .02, zb - .1 - b * .02, pal[1 + math.floor(rnd() * #pal)], M.Fabric)
				yy = yy + t
			end
			k.b(x + sw / 2 - .2, x + sw / 2 + .2, yy, yy + .4, zb - .75, zb - .35, (rnd() < .5) and H.marbleW or H.brass, (rnd() < .5) and M.Marble or M.Metal)
			x = x + sw + .15
		elseif kind == 4 then
			if x + .65 > x1 - .1 then break end
			-- seramik vazo
			local vh = math.min(hmax - .2, .9 + rnd() * .6)
			k.b(x + .05, x + .55, y, y + vh, zb - .85, zb - .35, (rnd() < .5) and H.ivory or H.mocha, M.Marble)
			k.b(x + .15, x + .45, y + vh, y + vh + .1, zb - .75, zb - .45, (rnd() < .5) and H.ivory or H.mocha, M.Marble)
			x = x + .75
		else
			-- cerceveli fotograf (arkaya yaslanmis duz)
			if x + .8 > x1 - .1 then break end
			k.b(x, x + .8, y, y + 1.0, zb - .2, zb - .1, H.black, M.Metal)
			k.b(x + .08, x + .72, y + .08, y + .92, zb - .24, zb - .2, rgb(214, 208, 196), M.Fabric)
			x = x + .95
		end
	end
end
function OBJ.BuiltInBookcase(cf, par, o)
	o = o or {}
	local k = kit("BuiltInBookcase", cf, par)
	local w, h, d = o.w or 15, o.h or 13.2, o.d or 1.7
	local hw = w / 2
	local wd, dk = o.wood or H.oak, o.back or H.walnutD
	local rnd = lcg(o.seed or 11)
	local T = .3
	-- cevre cerceve (tavana / duvara gomulu gorunum)
	k.b(-hw, -hw + T, 0, h, -d, 0, wd, M.Wood)
	k.b(hw - T, hw, 0, h, -d, 0, wd, M.Wood)
	k.b(-hw + T, hw - T, h - T, h, -d, 0, wd, M.Wood)
	k.b(-hw + T, hw - T, 0, .35, -d + .15, 0, H.charcoal, M.Wood)
	k.b(-hw + T, hw - T, .35, h - T, -.1, 0, dk, M.Wood)
	-- alt kapali dolaplar (gola kanalli)
	local cy1 = 2.9
	k.b(-hw + T, hw - T, .35, cy1, -d + .15, -.1, wd, M.Wood)
	local nd = math.max(2, math.floor((w - 2 * T) / 2.4 + .5))
	local dw = (w - 2 * T) / nd
	for i = 0, nd - 1 do
		local a = -hw + T + i * dw + .02
		k.b(a, a + dw - .04, .4, cy1 - .2, -d, -d + .15, wd, M.Wood)
		k.b(a + .15, a + dw - .19, cy1 - .2, cy1 - .12, -d + .02, -d + .15, H.black, M.Metal)
	end
	k.b(-hw + T, hw - T, cy1, cy1 + .14, -d, -.1, H.walnut, M.Wood)
	-- izgara: dikey bolmeler + raflar
	local ncol = math.max(2, math.floor((w - 2 * T) / 3.0 + .5))
	local cw = (w - 2 * T - (ncol - 1) * .14) / ncol
	local y0 = cy1 + .14
	local rows = { 2.3, 2.2, 2.1, 2.1, 2.0 }
	local yRows = { y0 }
	for _, rh in ipairs(rows) do
		local yn = yRows[#yRows] + rh
		if yn > h - T - .5 then break end
		table.insert(yRows, yn)
	end
	local yTopCell = h - T
	for c = 0, ncol - 1 do
		local xa = -hw + T + c * (cw + .14)
		local xb = xa + cw
		if c < ncol - 1 then k.b(xb, xb + .14, y0, h - T, -d, -.1, wd, M.Wood) end
		for r = 1, #yRows do
			local ya = yRows[r]
			local yb = (r < #yRows) and (yRows[r + 1] - .12) or yTopCell
			if r < #yRows then
				k.b(xa, xb, yRows[r + 1] - .12, yRows[r + 1], -d, -.1, wd, M.Wood)
				-- raf altinda LED
				if (r + c) % 2 == 0 then k.b(xa + .1, xb - .1, yRows[r + 1] - .16, yRows[r + 1] - .12, -.5, -.15, H.glow, M.Neon) end
			end
			shelfItems(k, rnd, xa, xb, ya, -.1, -d, yb - ya - .05)
		end
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- SAKLANMA DOLABI v2 (modern; tavana kadar gomme; alt bolum kapaklari gecirgen)
-- o.full: ust ek dolap dahil toplam yukseklik (yerel). Kapaklar sabit; alt bolumun icine girilir.
function OBJ.HideWardrobe(cf, par, o)
	o = o or {}
	local k = kit("HidingWardrobe", cf, par)
	local w, d, h = o.w or 6.4, o.d or 3.9, o.h or 9.4
	local col, trim = o.col or H.oak, o.trim or H.walnut
	local hw = w / 2
	local zf, zb = -d / 2, d / 2
	local yb = .12
	local t = .16
	k.b(-hw + .15, hw - .15, 0, yb, zf + .35, zb, H.charcoal, M.Wood)
	k.b(-hw + .2, hw - .2, 0, .04, zf + .2, zf + .35, H.glow, M.Neon, { nc = true, name = "PlinthLED" })
	k.b(-hw, -hw + t, yb, h, zf + t, zb, col, M.Wood)
	k.b(hw - t, hw, yb, h, zf + t, zb, col, M.Wood)
	k.b(-hw + t, hw - t, yb, yb + t, zf + t, zb, col, M.Wood)
	k.b(-hw + t, hw - t, h - t, h, zf + t, zb, col, M.Wood)
	k.b(-hw + t, hw - t, yb + t, h - t, zb - .1, zb, trim, M.Wood)
	-- ic duzen (hepsi noclip): ust raf + alti LED, aski cubugu + tasiyicilar, kiyafetler, katli kazaklar, ayakkabilar
	local nc = { nc = true }
	local mz = (zf + zb) / 2
	k.b(-hw + t, hw - t, h - 1.3, h - 1.18, zf + .5, zb - .1, col, M.Wood, nc)
	k.b(-hw + t + .2, hw - t - .2, h - 1.34, h - 1.3, mz - .2, mz + .2, H.glow, M.Neon, nc)
	local ry = h - 1.9
	k.b(-hw + t, hw - t, ry - .05, ry + .05, mz + .15, mz + .25, C.chrome, M.Metal, nc)
	local coats = o.coats or { H.navy, H.taupe, H.ivory, H.charcoal, H.clay }
	local span = w - 1.4
	for i, c in ipairs(coats) do
		local x = -hw + .65 + (i - 1) * (span / math.max(1, #coats - 1)) - .25
		if x + .55 > hw - t - .05 then break end
		k.b(x, x + .5, ry - .2, ry - .1, mz - .3, mz + .7, C.alu, M.Metal, nc)
		k.b(x + .2, x + .3, ry - .1, ry - .05, mz + .15, mz + .25, C.alu, M.Metal, nc)
		k.b(x - .04, x + .54, ry - .2 - (2.4 + (i % 3) * .5), ry - .2, mz - .22, mz + .62, c, M.Fabric, nc)
	end
	for i = 0, 2 do
		local x = -hw + .5 + i * 1.3
		if x + 1.1 > hw - t then break end
		k.b(x, x + 1.1, h - 1.18, h - 1.18 + .22 + (i % 2) * .1, mz - .4, mz + .5, ({ H.sand, H.greyL, H.navy })[i + 1], M.Fabric, nc)
	end
	for i = 0, 1 do
		local x = -hw + .6 + i * .9
		k.b(x, x + .35, yb + t, yb + t + .3, zb - .9, zb - .2, H.mocha, M.Leather, nc)
		k.b(x + .4, x + .75, yb + t, yb + t + .3, zb - .9, zb - .2, H.mocha, M.Leather, nc)
	end
	-- kapaklar (gecirgen)
	local nd = o.doors or 2
	local gap = .04
	local dw = (w - gap * (nd + 1)) / nd
	local z0, z1 = zf, zf + t
	for i = 0, nd - 1 do
		local xa = -hw + gap + i * (dw + gap)
		local xb = xa + dw
		k.b(xa, xb, yb + .02, h - .02, z0, z1, col, M.Wood, { nc = true, name = "HideDoor" })
		if o.style == "slat" then
			local sw, g = .22, .14
			local n = math.floor((dw - .3 + g) / (sw + g))
			local x0 = xa + (dw - (n * sw + (n - 1) * g)) / 2
			for j = 0, n - 1 do
				local x = x0 + j * (sw + g)
				k.b(x, x + sw, yb + .3, h - .3, z0 - .14, z0, o.slat or col, M.Wood, nc)
			end
		elseif o.style == "frame" then
			k.b(xa + .3, xb - .3, h - .55, h - .45, z0 - .04, z0, trim, M.Wood, nc)
			k.b(xa + .3, xb - .3, yb + .45, yb + .55, z0 - .04, z0, trim, M.Wood, nc)
			k.b(xa + .3, xa + .4, yb + .55, h - .55, z0 - .04, z0, trim, M.Wood, nc)
			k.b(xb - .4, xb - .3, yb + .55, h - .55, z0 - .04, z0, trim, M.Wood, nc)
		end
		local hin = (o.style == "frame") and .75 or .35
		local hx = ((i % 2) == 0) and (xb - hin) or (xa + hin)
		local hz = (o.style == "slat") and (z0 - .14) or z0
		k.b(hx - .05, hx + .05, h * .32, h * .32 + 3.0, hz - .06, hz, o.handle or H.black, M.Metal, nc)
		k.b(hx - .04, hx + .04, h * .32 + .3, h * .32 + 2.7, hz - .22, hz - .06, o.handle or H.black, M.Metal, nc)
	end
	-- ust ek dolap (tavana kadar, normal kapaklar)
	if o.full and o.full > h + .5 then
		local H2 = o.full
		k.b(-hw, -hw + t, h, H2, zf + t, zb, col, M.Wood)
		k.b(hw - t, hw, h, H2, zf + t, zb, col, M.Wood)
		k.b(-hw + t, hw - t, H2 - t, H2, zf + t, zb, col, M.Wood)
		k.b(-hw + t, hw - t, h, H2 - t, zb - .1, zb, trim, M.Wood)
		k.b(-hw + t, hw - t, h + (H2 - h) / 2 - .06, h + (H2 - h) / 2 + .06, zf + t, zb - .1, col, M.Wood)
		for i = 0, nd - 1 do
			local xa = -hw + gap + i * (dw + gap)
			local xb = xa + dw
			k.b(xa, xb, h + gap, H2 - .02, z0, z1, col, M.Wood)
			local hx = ((i % 2) == 0) and (xb - .35) or (xa + .35)
			k.b(hx - .05, hx + .05, h + .3, h + 1.1, z0 - .06, z0, o.handle or H.black, M.Metal)
		end
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- klima dis unitesi (cati seridi; arka +Z duvar)
function OBJ.Condenser(cf, par, o)
	o = o or {}
	local k = kit("ACCondenser", cf, par)
	local cs = rgb(226, 226, 222)
	-- ayaklar + govde
	for _, x in ipairs({ -1.6, 1.3 }) do k.b(x, x + .3, 0, .4, -1.2, 1.2, H.charcoal, M.Metal) end
	k.b(-1.8, 1.8, .4, 3.4, -1.2, 1.2, cs, M.Metal)
	-- on yuz: fan izgarasi (halkalar + parmaklik) + kenar kanatcik izgara
	local fx = -.4
	k.cy("z", fx, 1.9, -1.24, .04, 2.4, H.greyD, M.Metal)
	for j = -4, 4 do k.b(fx - 1.15, fx + 1.15, 1.9 + j * .26 - .02, 1.9 + j * .26 + .02, -1.28, -1.24, H.charcoal, M.Metal) end
	k.cy("z", fx, 1.9, -1.32, .04, .5, H.charcoal, M.Metal)
	for j = 0, 9 do k.b(1.0, 1.65, .7 + j * .26, .8 + j * .26, -1.24, -1.2, H.greyL, M.Metal) end
	-- ust kapak + yan servis paneli + bakir borular (duvara gider)
	k.b(-1.85, 1.85, 3.4, 3.5, -1.25, 1.25, cs, M.Metal)
	k.b(1.8, 1.84, 1.0, 2.6, -.6, .4, H.greyL, M.Metal)
	k.cy("x", 1.84, 1.4, .1, .5, .18, rgb(184, 110, 64), M.Metal)
	k.cy("x", 1.84, 1.8, .1, .5, .14, rgb(184, 110, 64), M.Metal)
	k.cy("y", 2.44, 1.31, .1, 1.6, .18, rgb(184, 110, 64), M.Metal)
	return k.m
end

-- ---------------------------------------------------------------------------------------- celik servis kapisi (dekoratif; z = 0 duvar)
function OBJ.ServiceDoor(cf, par, o)
	o = o or {}
	local k = kit("ServiceDoor", cf, par)
	local fw = (o.w or 6.2) / 2
	k.b(-fw, fw, 0, 9.9, -.12, 0, H.charcoal, M.Metal)
	k.b(-fw + .3, fw - .3, 0, 9.6, -.3, -.12, rgb(120, 124, 128), M.Metal)
	k.b(-2.4, 2.4, 6.4, 8.6, -.34, -.3, rgb(100, 104, 108), M.Metal)
	for i = 0, 5 do k.b(-2.2, 2.2, 6.6 + i * .34, 6.7 + i * .34, -.38, -.34, H.greyD, M.Metal) end
	k.b(1.9, 2.4, 4.0, 4.6, -.34, -.3, C.chrome, M.Metal)
	k.b(1.2, 2.3, 4.25, 4.35, -.6, -.34, C.chrome, M.Metal)
	k.b(-2.6, 2.6, .1, .5, -.34, -.3, rgb(176, 180, 186), M.Metal)
	return k.m
end

-- ---------------------------------------------------------------------------------------- dis mekan duvar apligi (z = 0 duvar)
function OBJ.WallLamp(cf, par, o)
	o = o or {}
	local k = kit("WallLamp", cf, par, true)
	k.b(-.4, .4, -.6, .6, -.1, 0, H.black, M.Metal)
	k.b(-.35, .35, -.5, .5, -.6, -.1, H.black, M.Metal)
	local g = k.b(-.25, .25, -.65, -.5, -.5, -.2, H.glowC, M.Neon)
	if o.light then addLight(g, Enum.NormalId.Bottom, 12, .7, H.glowC, 120) end
	return k.m
end

-- =====================================================================================================
-- v3 BITKILER: kare / dikdortgen yaprak plakalari, kare kesitli dallar. Her parca bagli oldugu dala ya da
-- topraga kenar boyunca temas eder (havada duran parca yok). Ic ice gecme, yerlesim sirasinda yonlu kutu
-- (SAT) testiyle engellenir.
-- =====================================================================================================
local LG = { rgb(58, 168, 62), rgb(86, 192, 70), rgb(40, 146, 58), rgb(118, 204, 80), rgb(70, 180, 92) }
local RIB = rgb(164, 222, 128)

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

-- bitki kurucu (k = kit; koordinatlar kit yerel cercevesinde)
local function plantKit(k)
	local P = { list = {} }
	function P.put(cf, size, col, mat, force)
		local o = obbOf(cf, size)
		if not force then
			for _, q in ipairs(P.list) do
				if (q.c - o.c).Magnitude < (q.r + o.r) and obbPen(o, q) > .0005 then return false end
			end
		end
		table.insert(P.list, o)
		local p = cf.Position
		k.br(p.X, p.Y, p.Z, size.X, size.Y, size.Z, cf - cf.Position, col, mat)
		return true
	end
	-- yan yuze baglama: ebeveyn ekseni (taban merkezi, +Y boyunca), yari genislik, yuz no (0..3), yukseklik y,
	-- yukselme acisi (yataydan, derece). Donus, cocugun taban kenari etrafinda yapilir -> cocuk yuzun disinda kalir.
	function P.side(par, phw, face, y, elev)
		return par * ANG(0, face * PI / 2, 0) * CF(phw, y, 0) * ANG(0, 0, -(PI / 2 - RAD(elev)))
	end
	-- yatay yuzeye (toprak) baglama: nokta, yon (derece), egim (dikeyden, derece). Cocuk x 0..w tarafinda durur.
	function P.ground(x, y, z, yaw, tilt)
		return CF(x, y, z) * ANG(0, RAD(yaw), 0) * ANG(0, 0, RAD(tilt))
	end
	-- cerceve f'de kare kesitli cubuk (x 0..w, y 0..L, z +-w/2). Donus: cocuk eksen cercevesi (taban merkezi)
	function P.stick(f, L, w, col, mat, force)
		if not P.put(f * CF(w / 2, L / 2, 0), V(w, L, w), col, mat or M.Wood, force) then return nil end
		return f * CF(w / 2, 0, 0)
	end
	-- yaprak plakasi (kalinlik x 0..t, boy y 0..L, en z +-W/2) + ust yuzde ince orta damar
	function P.leaf(f, L, W, t, col)
		if not P.put(f * CF(t / 2, L / 2, 0), V(t, L, W), col, M.Grass) then return false end
		P.put(f * CF(-.006, L * .55, 0), V(.012, L * .7, math.min(.05, W * .18)), RIB, M.Grass)
		return true
	end
	return P
end

-- bir dal boyunca yapraklar (spiral dizilim)
local function leafRun(P, axis, hw, y0, y1, step, L, W, elev, seed)
	local face, n = seed or 0, 0
	local y = y0
	while y <= y1 do
		local f = P.side(axis, hw, face % 4, y, elev + ((n % 3) - 1) * 8)
		P.leaf(f, L, W, .035, LG[((face + n) % #LG) + 1])
		face = face + 1
		n = n + 1
		y = y + step
	end
end

-- kare saksi (beton / seramik) -> toprak ust kotu
local function squarePot(k, w, h, col, rim, P, nostones)
	local hw = w / 2
	k.b(-hw + .1, hw - .1, 0, .12, -hw + .1, hw - .1, H.charcoal, M.Concrete)
	k.b(-hw, hw, .12, h - .2, -hw, hw, col, M.Concrete)
	local function rb(x0, x1, z0, z1)
		if P then P.put(CF((x0 + x1) / 2, h - .1, (z0 + z1) / 2), V(x1 - x0, .2, z1 - z0), rim or col, M.Concrete, true)
		else k.b(x0, x1, h - .2, h, z0, z1, rim or col, M.Concrete) end
	end
	rb(-hw - .05, hw + .05, -hw - .05, -hw + .15)
	rb(-hw - .05, hw + .05, hw - .15, hw + .05)
	rb(-hw - .05, -hw + .15, -hw + .15, hw - .15)
	rb(hw - .15, hw + .05, -hw + .15, hw - .15)
	k.b(-hw + .15, hw - .15, h - .2, h - .17, -hw + .15, hw - .15, rgb(70, 54, 40), M.Ground)
	-- toprak ustu kare cakil taslari
	local st = nostones and {} or { { -.45, .3, .16 }, { .4, -.35, .14 }, { .2, .45, .12 }, { -.3, -.4, .13 } }
	for i, q in ipairs(st) do
		local x, z, s2 = q[1] * hw, q[2] * hw, q[3]
		if P then P.put(CF(x, h - .17 + s2 * .45, z), V(2 * s2, s2 * .9, 2 * s2), (i % 2 == 0) and H.stone or H.stoneD, M.Slate, true)
		else k.b(x - s2, x + s2, h - .17, h - .17 + s2 * .9, z - s2, z + s2, (i % 2 == 0) and H.stone or H.stoneD, M.Slate) end
	end
	return h - .17
end

-- ---------------------------------------------------------------------------------------- duz govdeli agac (zeytin / ficus)
function OBJ.OliveTree(cf, par, o)
	o = o or {}
	local k = kit("OliveTree", cf, par, false, o.s or 1)
	local P = plantKit(k)
	local top = squarePot(k, 2.8, 2.6, o.pot or H.stone, H.stoneD, P)
	local tr = rgb(104, 88, 72)
	local TH, TW = o.trunk or 5.4, .36
	local trunk = P.stick(CF(-TW / 2, top, 0), TH, TW, tr, M.Wood, true)
	-- dallar: { yuz, yukseklik, yukselme, boy }
	local BR_ = { { 0, 3.9, 34, 2.4 }, { 1, 4.2, 40, 2.3 }, { 2, 4.5, 30, 2.5 }, { 3, 4.8, 46, 2.1 }, { 0, 5.1, 58, 1.8 }, { 2, 5.25, 62, 1.7 }, { 1, 5.35, 70, 1.5 }, { 3, 5.38, 72, 1.4 } }
	local seed = 0
	for bi, b in ipairs(BR_) do
		local ax = P.stick(P.side(trunk, TW / 2, b[1], b[2], b[3]), b[4], .16, tr, M.Wood)
		if ax then
			-- ince dallar
			for ti, tp in ipairs({ .45, .68, .9 }) do
				local tw = P.stick(P.side(ax, .08, (bi + ti) % 4, b[4] * tp, 28 + ti * 6), 1.0 + (ti % 2) * .2, .07, tr, M.Wood)
				if tw then leafRun(P, tw, .035, .12, 1.0, .13, .42, .26, 22, seed); seed = seed + 1 end
			end
			leafRun(P, ax, .08, b[4] * .35, b[4] - .1, .2, .46, .3, 26, bi)
		end
	end
	-- govde ust ucunda yapraklar
	leafRun(P, trunk, TW / 2, TH - .6, TH - .1, .18, .5, .3, 40, 3)
	return k.m
end

-- ---------------------------------------------------------------------------------------- yaprakli saksi bitkisi (ficus / kemancı yapragi)
function OBJ.FiddleFig(cf, par, o)
	o = o or {}
	local k = kit("FiddleFig", cf, par, false, o.s or 1)
	local P = plantKit(k)
	local top = squarePot(k, 1.7, 1.8, o.pot or H.ivory, H.greige, P)
	local stems = { { 0, 6, 4.6 }, { 120, 10, 3.6 }, { 240, 8, 4.0 } }
	for i, sdef in ipairs(stems) do
		local a = RAD(sdef[1])
		local ax = P.stick(P.ground(math.sin(a) * .3, top, math.cos(a) * .3, sdef[1], sdef[2]), sdef[3], .1, PG.stem, M.Wood)
		if ax then leafRun(P, ax, .05, 1.2, sdef[3] - .1, .32, .8, .62, 30, i * 2) end
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- pasa kilici (kilic yaprakli; topraktan dik plakalar)
function OBJ.SnakePlant(cf, par, o)
	o = o or {}
	local k = kit("SnakePlant", cf, par, false, o.s or 1)
	local P = plantKit(k)
	local top = squarePot(k, 1.4, 1.5, o.pot or H.charcoal, H.black, P, true)
	-- 3x3 dizilim; dis siradaki yapraklar merkezden disa dogru egilir (birbirine degmez)
	local n = 0
	for gx = -1, 1 do
		for gz = -1, 1 do
			local x, z = gx * .34, gz * .34
			local r = math.sqrt(x * x + z * z)
			local yaw, tilt = (n * 37) % 360, 2
			if r > .01 then yaw = math.deg(math.atan2(z / r, -x / r)); tilt = (r > .4) and 11 or 7 end
			local f = P.ground(x, top, z, yaw, tilt)
			local L = 2.6 + ((n * 7) % 5) * .3
			if r < .01 then L = 3.6 end
			if P.put(f * CF(.04, L / 2, 0), V(.08, L, .3), (n % 2 == 0) and rgb(46, 120, 60) or rgb(64, 150, 70), M.Grass) then
				P.put(f * CF(.084, L * .5, 0), V(.008, L * .85, .05), rgb(196, 214, 110), M.Grass)
			end
			n = n + 1
		end
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- ZZ bitkisi (kare yaprak ciftleri dik saplarda)
function OBJ.ZZPlant(cf, par, o)
	o = o or {}
	local k = kit("ZZPlant", cf, par, false, o.s or 1)
	local P = plantKit(k)
	local top = squarePot(k, 1.4, 1.4, o.pot or H.navy, H.brass, P)
	for i = 0, 5 do
		local a = i * 60 + 15
		local ax = P.stick(P.ground(math.sin(RAD(a)) * .22, top, math.cos(RAD(a)) * .22, a, 8 + (i % 3) * 6), 2.2 + (i % 3) * .5, .07, rgb(70, 120, 52), M.Wood)
		if ax then leafRun(P, ax, .035, .6, 2.0 + (i % 3) * .5, .2, .34, .26, 34, i) end
	end
	return k.m
end
OBJ.Dracaena = OBJ.FiddleFig
OBJ.Monstera = OBJ.FiddleFig

-- ---------------------------------------------------------------------------------------- vazoda kuru dal + kare cicekler
function OBJ.BranchVase(cf, par, o)
	o = o or {}
	local k = kit("BranchVase", cf, par)
	local vc = o.col or H.ivory
	local h = o.h or 1.8
	k.b(-.32, .32, 0, .1, -.32, .32, vc, M.Marble)
	k.b(-.36, .36, .1, .1 + h * .7, -.36, .36, vc, M.Marble)
	k.b(-.26, .26, .1 + h * .7, .1 + h, -.26, .26, vc, M.Marble)
	local P = plantKit(k)
	local top = .1 + h
	local brc = o.branch or H.walnutD
	for i = 0, 3 do
		local yaw = i * 90 + 20
		local ax = P.stick(P.ground(math.sin(RAD(yaw)) * .06, top, math.cos(RAD(yaw)) * .06, yaw, 12 + (i % 2) * 10), 2.6 + (i % 3) * .5, .05, brc, M.Wood)
		if ax then
			local y = 1.2
			local face = i
			while y < 2.6 + (i % 3) * .5 do
				P.leaf(P.side(ax, .025, face % 4, y, 40), .22, .22, .03, o.bloom or rgb(232, 196, 196))
				face = face + 1
				y = y + .22
			end
		end
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- teras saksisi: kare yaprakli calilar + sus otlari
function OBJ.GrassPlanter(cf, par, o)
	o = o or {}
	local k = kit("Planter", cf, par)
	local w, d, h = o.w or 8, o.d or 2.4, o.h or 2.2
	local hw, hd = w / 2, d / 2
	k.b(-hw + .1, hw - .1, 0, .15, -hd + .1, hd - .1, H.charcoal, M.Concrete)
	k.b(-hw, hw, .15, h - .25, -hd, hd, H.stoneD, M.Concrete)
	k.b(-hw - .05, hw + .05, h - .25, h, -hd - .05, -hd + .2, H.stone, M.Concrete)
	k.b(-hw - .05, hw + .05, h - .25, h, hd - .2, hd + .05, H.stone, M.Concrete)
	k.b(-hw - .05, -hw + .2, h - .25, h, -hd + .2, hd - .2, H.stone, M.Concrete)
	k.b(hw - .2, hw + .05, h - .25, h, -hd + .2, hd - .2, H.stone, M.Concrete)
	k.b(-hw + .2, hw - .2, h - .25, h - .2, -hd + .2, hd - .2, rgb(70, 54, 40), M.Ground)
	local sy = h - .2
	local P = plantKit(k)
	-- cali kumeleri: kisa saplar + kare yapraklar
	local n = math.floor((w - .8) / 1.3)
	for i = 0, n - 1 do
		local x = -hw + .7 + i * ((w - 1.4) / math.max(1, n - 1))
		for j = 0, 2 do
			local yaw = j * 120 + i * 37
			local ax = P.stick(P.ground(x + math.sin(RAD(yaw)) * .12, sy, math.cos(RAD(yaw)) * .12, yaw, 18 + j * 6), 1.3 + (j % 2) * .4, .06, PG.stem, M.Wood)
			if ax then leafRun(P, ax, .03, .3, 1.2 + (j % 2) * .4, .13, .36, .3, 30, i + j) end
		end
	end
	return k.m
end

-- =====================================================================================================
-- v3 OBJELERI: yuvarlak / silindir yerine koseli formlar; havada duran parca yok.
-- Salon (koltuk, sehpalar, lambalar, avize), banyo ve yatak odasi mobilyalari (cok detayli), dis alan ekipmanlari.
-- =====================================================================================================

-- ---------------------------------------------------------------------------------------- koseli lounge koltuk (terracotta)
function OBJ.Armchair(cf, par, o)
	o = o or {}
	local k = kit("Armchair", cf, par)
	local col = o.col or rgb(170, 84, 56)
	local pip = o.col2 or rgb(140, 64, 42)
	local wd = H.walnut
	-- kare ayaklar + ceviz alt kasa
	for _, p in ipairs({ { -1.7, -1.6 }, { 1.4, -1.6 }, { -1.7, 1.3 }, { 1.4, 1.3 } }) do
		k.b(p[1], p[1] + .3, .04, .6, p[2], p[2] + .3, wd, M.Wood)
		k.b(p[1] + .05, p[1] + .25, 0, .04, p[2] + .05, p[2] + .25, H.brass, M.Metal)
	end
	k.b(-1.75, 1.75, .6, .85, -1.65, 1.65, wd, M.Wood)
	-- govde + oturma minderi (biyeli)
	k.b(-1.8, 1.8, .85, 1.55, -1.7, 1.7, col, M.Fabric)
	k.b(-1.25, 1.25, 1.55, 2.15, -1.65, .95, col, M.Fabric)
	k.b(-1.25, 1.25, 2.15, 2.19, -1.65, -1.6, pip, M.Fabric)
	k.b(-1.25, 1.25, 1.55, 2.15, -1.69, -1.65, pip, M.Fabric)
	-- kolcaklar: dosemeli + ustu ceviz kapak
	for _, sx in ipairs({ -1, 1 }) do
		local x0, x1 = (sx < 0) and -1.8 or 1.25, (sx < 0) and -1.25 or 1.8
		k.b(x0, x1, 1.55, 2.75, -1.7, 1.25, col, M.Fabric)
		k.b(x0, x1, 2.75, 2.9, -1.72, 1.25, wd, M.Wood)
		k.b(x0, x1, 1.55, 2.75, -1.74, -1.7, pip, M.Fabric)
	end
	-- sirt: govde + egik yastik
	k.b(-1.8, 1.8, 1.55, 3.7, 1.25, 1.7, col, M.Fabric)
	k.b(-1.8, 1.8, 3.7, 3.85, 1.2, 1.75, wd, M.Wood)
	k.b(-1.25, 1.25, 2.15, 3.55, .95, 1.25, col, M.Fabric)
	k.b(-.75, .75, 2.19, 2.95, .65, .95, o.pillow or H.sand, M.Fabric)
	return k.m
end

-- ---------------------------------------------------------------------------------------- dikdortgen traverten orta sehpa (kitap, mum kutusu, tepsi)
function OBJ.DrumTable(cf, par, o)
	o = o or {}
	local k = kit("CoffeeTable", cf, par)
	local w, d = o.w or 5.2, o.d or 3.2
	local hw, hd = w / 2, d / 2
	local col = o.col or rgb(214, 196, 168)
	k.b(-hw + .3, hw - .3, 0, .15, -hd + .3, hd - .3, H.charcoal, M.Wood)
	k.b(-hw + .1, hw - .1, .15, 1.25, -hd + .1, hd - .1, col, M.Limestone)
	k.b(-hw, hw, 1.25, 1.5, -hd, hd, col, M.Limestone)
	k.b(-hw + .1, hw - .1, 1.0, 1.04, -hd + .08, -hd + .1, rgb(190, 172, 146), M.Limestone)
	local y = 1.5
	local bc = { H.taupe, H.ivory, H.walnut }
	for i, c in ipairs(bc) do
		local t = .14
		k.b(-1.9 + i * .04, -.5 - i * .04, y + (i - 1) * t, y + i * t, -.7 + i * .03, .5 - i * .03, c, M.Fabric)
	end
	k.b(-1.5, -.9, y + .42, y + .82, -.4, .2, H.ivory, M.Marble)
	k.b(.3, 1.9, y, y + .08, -.8, .5, H.walnut, M.Wood)
	k.b(.3, 1.9, y + .08, y + .2, -.8, -.74, H.walnut, M.Wood)
	k.b(.3, 1.9, y + .08, y + .2, .44, .5, H.walnut, M.Wood)
	k.b(.5, .9, y + .08, y + .62, -.5, -.1, H.ivory, M.Marble)
	k.b(.62, .78, y + .62, y + .66, -.38, -.22, H.glow, M.Neon)
	k.b(1.1, 1.5, y + .08, y + .5, -.2, .2, H.ivory, M.Marble)
	k.b(1.22, 1.38, y + .5, y + .54, -.08, .08, H.glow, M.Neon)
	return k.m
end

-- ---------------------------------------------------------------------------------------- kare ic ice sehpalar (siyah mermer, pirinc kare profil)
function OBJ.NestTables(cf, par, o)
	o = o or {}
	local k = kit("NestTables", cf, par)
	local top = o.top or H.marbleK
	local function tbl(cx, cz, s2, h)
		local a = s2 / 2
		for _, sx in ipairs({ -1, 1 }) do
			for _, sz in ipairs({ -1, 1 }) do
				local x, z = cx + sx * (a - .12), cz + sz * (a - .12)
				k.b(x - .07, x + .07, 0, h - .3, z - .07, z + .07, H.brass, M.Metal)
			end
		end
		k.b(cx - a + .05, cx + a - .05, h * .3, h * .3 + .08, cz - a + .05, cz - a + .19, H.brass, M.Metal)
		k.b(cx - a + .05, cx + a - .05, h * .3, h * .3 + .08, cz + a - .19, cz + a - .05, H.brass, M.Metal)
		k.b(cx - a, cx + a, h - .3, h - .22, cz - a, cz + a, H.brass, M.Metal)
		k.b(cx - a + .04, cx + a - .04, h - .22, h, cz - a + .04, cz + a - .04, top, M.Marble, { ref = .1 })
		return h
	end
	-- buyuk sehpa ustu kucugun ust kotunun uzerinde, kucuk sehpa yanda (cakismaz)
	local h1 = tbl(0, 0, 3.2, 2.0)
	local h2 = tbl(2.75, -1.2, 2.2, 1.4)
	k.b(-1.0, .2, h1, h1 + .08, -.6, .6, H.walnut, M.Wood)
	k.b(-.85, -.45, h1 + .08, h1 + .48, -.35, .05, rgb(210, 120, 60), M.Fabric)
	k.b(-.35, .05, h1 + .08, h1 + .44, -.1, .3, rgb(214, 172, 66), M.Fabric)
	k.b(.45, 1.3, h1, h1 + .14, -.9, -.1, H.ivory, M.Fabric)
	k.b(.5, 1.25, h1 + .14, h1 + .26, -.85, -.15, H.taupe, M.Fabric)
	k.b(2.55, 2.95, h2, h2 + .5, -1.4, -1.0, H.ivory, M.Marble)
	k.b(2.67, 2.83, h2 + .5, h2 + .54, -1.28, -1.12, H.glow, M.Neon)
	return k.m
end

-- ---------------------------------------------------------------------------------------- kare yan sehpa
function OBJ.SideTable(cf, par, o)
	o = o or {}
	local k = kit("SideTable", cf, par)
	k.b(-.7, .7, 0, .12, -.7, .7, H.marbleW, M.Marble)
	k.b(-.35, .35, .12, 2.12, -.35, .35, H.marbleW, M.Marble)
	k.b(-.9, .9, 2.12, 2.24, -.9, .9, H.brass, M.Metal)
	k.b(-.86, .86, 2.24, 2.32, -.86, .86, H.marbleK, M.Marble)
	if o.vase ~= false then
		k.b(-.1, .4, 2.32, 2.92, -.15, .35, H.ivory, M.Marble)
		k.b(.02, .28, 2.92, 3.12, -.03, .23, H.ivory, M.Marble)
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- koseli lambader (mermer taban, siyah kare profil, sarkan kare abajur)
function OBJ.ArcLamp(cf, par, o)
	o = o or {}
	local k = kit("AngleLamp", cf, par)
	local reach, top = o.reach or 5, o.top or 10
	k.b(-.8, .8, 0, .7, -.8, .8, H.marbleK, M.Marble)
	k.b(-.08, .08, .7, top, -.08, .08, H.black, M.Metal)
	k.b(-.08, .08, top, top + .16, -reach - .08, .08, H.black, M.Metal)
	k.b(-.04, .04, top - 1.2, top, -reach - .04, -reach + .04, H.black, M.Metal, { nc = true })
	k.b(-.75, .75, top - 1.6, top - 1.2, -reach - .75, -reach + .75, H.black, M.Metal)
	local b = k.b(-.6, .6, top - 1.64, top - 1.6, -reach - .6, -reach + .6, H.glow, M.Neon)
	if o.light ~= false then addLight(b, Enum.NormalId.Bottom, 16, .9, H.glow, 120) end
	return k.m
end

-- ---------------------------------------------------------------------------------------- lineer cerceve avize (ic ice dikdortgen pirinc cerceveler + LED; cf = tavan alt yuzu)
function OBJ.RingChandelier(cf, par, o)
	o = o or {}
	local k = kit("LinearChandelier", cf, par, true)
	local rings = o.rings or { { 6.4, 3.2, -6.5 }, { 4.8, 2.4, -7.8 }, { 3.2, 1.6, -9.0 } }
	k.b(-1.2, 1.2, -.12, 0, -.4, .4, H.brass, M.Metal)
	for ri, r in ipairs(rings) do
		local a, b, y = r[1] / 2, r[2] / 2, r[3]
		local t = .16
		k.b(-a, a, y, y + .2, -b, -b + t, H.brass, M.Metal)
		k.b(-a, a, y, y + .2, b - t, b, H.brass, M.Metal)
		k.b(-a, -a + t, y, y + .2, -b + t, b - t, H.brass, M.Metal)
		k.b(a - t, a, y, y + .2, -b + t, b - t, H.brass, M.Metal)
		k.b(-a + .02, a - .02, y - .05, y, -b + .02, -b + t - .02, H.glow, M.Neon)
		k.b(-a + .02, a - .02, y - .05, y, b - t + .02, b - .02, H.glow, M.Neon)
		-- askilar (ince kare cubuk, tavana kadar)
		for _, p in ipairs({ { -a + .08, -b + .08 }, { a - .08, b - .08 } }) do
			local px = p[1] + ((ri == 2) and .3 or 0)
			k.b(px - .02, px + .02, y + .2, -.12 + ((math.abs(px) < 1.2 and math.abs(p[2]) < .4) and 0 or .12), p[2] - .02, p[2] + .02, H.brass, M.Metal)
		end
		local lp = k.b(-.05, .05, y + .05, y + .15, -.05, .05, H.brass, M.Metal, { tr = 1 })
		if o.light ~= false then addLight(lp, nil, 20, .9, H.glow) end
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- kare cam sarkit (cf = tavan alt yuzu)
function OBJ.GlassPendant(cf, par, o)
	o = o or {}
	local k = kit("GlassPendant", cf, par, true)
	local drop = o.drop or 4
	k.b(-.35, .35, -.12, 0, -.35, .35, H.brass, M.Metal)
	k.b(-.025, .025, -.12 - drop, -.12, -.025, .025, H.black, M.Metal)
	local y = -.12 - drop
	k.b(-.2, .2, y - .2, y, -.2, .2, H.brass, M.Metal)
	local g = k.b(-.65, .65, y - 1.5, y - .2, -.65, .65, o.glass or rgb(120, 104, 88), M.Glass, { tr = .35 })
	g:SetAttribute("Unbreakable", true)
	k.b(-.68, .68, y - 1.56, y - 1.5, -.68, .68, H.brass, M.Metal)
	local bulb = k.b(-.25, .25, y - 1.6, y - 1.56, -.25, .25, H.glow, M.Neon)
	if o.light ~= false then addLight(bulb, nil, o.range or 14, o.bright or .7, H.glow) end
	return k.m
end
OBJ.DrumPendant = function(cf, par, o)
	o = o or {}
	local k = kit("BoxPendant", cf, par, true)
	local drop = o.drop or 4
	k.b(-.35, .35, -.2, 0, -.35, .35, H.black, M.Metal)
	k.b(-.025, .025, -.2 - drop, -.2, -.025, .025, H.black, M.Metal)
	local y = -.2 - drop
	k.b(-1.1, 1.1, y - 1.2, y, -1.1, 1.1, H.black, M.Metal)
	local bulb = k.b(-.9, .9, y - 1.24, y - 1.2, -.9, .9, H.glowC, M.Neon)
	if o.light ~= false then addLight(bulb, Enum.NormalId.Bottom, o.range or 14, o.bright or .8, H.glow, 110) end
	return k.m
end

-- ---------------------------------------------------------------------------------------- dikdortgen aplik (z = 0 duvar)
function OBJ.GlobeSconce(cf, par, o)
	o = o or {}
	local k = kit("Sconce", cf, par, true)
	k.b(-.25, .25, -.6, .6, -.06, 0, H.brass, M.Metal)
	k.b(-.08, .08, -.08, .08, -.36, -.06, H.brass, M.Metal)
	local g = k.b(-.4, .4, -.75, .75, -.76, -.36, rgb(250, 244, 232), M.Neon)
	if o.light then addLight(g, nil, 10, .5, H.glow) end
	return k.m
end

-- ---------------------------------------------------------------------------------------- kare abajurlu lambader
function OBJ.FloorLamp(cf, par, o)
	o = o or {}
	local k = kit("FloorLamp", cf, par)
	k.b(-.7, .7, 0, .2, -.7, .7, H.brass, M.Metal)
	k.b(-.07, .07, .2, 7.6, -.07, .07, H.brass, M.Metal)
	k.b(-.15, .15, 7.6, 7.75, -.15, .15, H.brass, M.Metal)
	local b = k.b(-.4, .4, 7.75, 7.8, -.4, .4, H.glow, M.Neon, { nc = true })
	k.b(-1.1, 1.1, 7.8, 9.8, -1.1, 1.1, o.shade or H.linen, M.Fabric, { nc = true })
	if o.light then addLight(b, nil, 14, .7, H.glow) end
	return k.m
end

-- ---------------------------------------------------------------------------------------- kare masa lambasi
function OBJ.TableLamp(cf, par, o)
	o = o or {}
	local k = kit("TableLamp", cf, par, true)
	local bc = o.base or H.ivory
	k.b(-.45, .45, 0, .1, -.45, .45, H.brass, M.Metal)
	k.b(-.32, .32, .1, 1.4, -.32, .32, bc, M.Marble)
	k.b(-.06, .06, 1.4, 1.9, -.06, .06, H.brass, M.Metal)
	k.b(-.4, .4, 1.9, 1.94, -.4, .4, H.brass, M.Metal)
	local s = k.b(-.85, .85, 1.94, 3.1, -.85, .85, o.shade or H.linen, M.Fabric)
	if o.light then addLight(s, nil, 10, .6, H.glow) end
	return k.m
end

-- =====================================================================================================
-- BANYO (cok detayli)
-- =====================================================================================================
local PORC = rgb(246, 246, 244)
local MBLK = H.black

-- kutu armatur: duvar plakasi + yatay agiz + kol (z = 0 duvar, y = agiz ekseni)
local function boxFaucet(k, x, y, reach, plate)
	k.b(x - .3, x + .3, y - .25, y + .25, -.05, 0, MBLK, M.Metal)
	k.b(x - .07, x + .07, y - .06, y + .06, -reach, -.05, MBLK, M.Metal)
	k.b(x - .07, x + .07, y - .2, y - .06, -reach, -reach + .14, MBLK, M.Metal)
	if plate ~= false then
		k.b(x + .45, x + .65, y - .1, y + .1, -.05, 0, MBLK, M.Metal)
		k.b(x + .5, x + .6, y - .04, y + .04, -.3, -.05, MBLK, M.Metal)
	end
end
-- kucuk sise (kare): taban x,z; genislik, yukseklik, renk, kapak
local function bottle(k, x, y, z, w, h, col, cap)
	k.b(x - w / 2, x + w / 2, y, y + h, z - w / 2, z + w / 2, col, M.Marble)
	k.b(x - w / 4, x + w / 4, y + h, y + h + .14, z - w / 4, z + w / 4, cap or MBLK, M.Metal)
end

-- ---------------------------------------------------------------------------------------- cift lavabolu yuzer dolap + genis LED ayna + raf (z = 0 duvar)
function OBJ.FloatVanity(cf, par, o)
	o = o or {}
	local k = kit("FloatVanity", cf, par)
	local w = o.w or 8
	local hw = w / 2
	local cab = o.cab or H.walnut
	local d = 2.3
	-- dolap govdesi: iki yan cekmeceli blok + ortada acik raf
	local mw = 1.8
	k.b(-hw, -mw / 2, 1.2, 3.25, -d + .1, -.05, cab, M.Wood)
	k.b(mw / 2, hw, 1.2, 3.25, -d + .1, -.05, cab, M.Wood)
	k.b(-hw, hw, 1.2, 3.25, -.05, 0, H.walnutD, M.Wood)
	for _, side in ipairs({ -1, 1 }) do
		local a = (side < 0) and -hw or (mw / 2)
		local b2 = (side < 0) and (-mw / 2) or hw
		for r = 0, 1 do
			local y0 = 1.25 + r * 1.0
			k.b(a + .03, b2 - .03, y0, y0 + .95, -d, -d + .1, cab, M.Wood)
			k.b(a + .5, b2 - .5, y0 + .78, y0 + .85, -d - .06, -d, H.brass, M.Metal)
		end
	end
	k.b(-mw / 2, mw / 2, 1.2, 1.3, -d, -.05, cab, M.Wood)
	k.b(-mw / 2, mw / 2, 3.15, 3.25, -d, -.05, cab, M.Wood)
	k.b(-mw / 2, mw / 2, 1.3, 3.15, -.25, -.05, H.walnutD, M.Wood)
	k.b(-mw / 2, mw / 2, 2.25, 2.33, -d + .1, -.25, cab, M.Wood)
	for i = 0, 1 do
		k.b(-.65 + i * .7, -.05 + i * .7, 1.3, 1.85, -1.8, -.4, H.ivory, M.Fabric)
		k.b(-.65 + i * .7, -.05 + i * .7, 2.33, 2.8, -1.8, -.4, H.sand, M.Fabric)
	end
	k.b(-hw + .2, hw - .2, 1.16, 1.2, -d + .4, -.4, H.glow, M.Neon)
	-- kuvars tezgah
	k.b(-hw - .05, hw + .05, 3.25, 3.5, -d - .1, 0, H.stone, M.Marble)
	-- iki dikdortgen canak lavabo (ici bos: taban + dort kenar)
	for _, cx in ipairs({ -hw / 2, hw / 2 }) do
		local bw, bd, bh = 1.0, .75, .55
		local z0, z1 = -1.75, -1.75 + bd * 2
		k.b(cx - bw, cx + bw, 3.5, 3.6, z0, z1, PORC, M.Marble)
		k.b(cx - bw, cx + bw, 3.6, 3.5 + bh, z0, z0 + .08, PORC, M.Marble)
		k.b(cx - bw, cx + bw, 3.6, 3.5 + bh, z1 - .08, z1, PORC, M.Marble)
		k.b(cx - bw, cx - bw + .08, 3.6, 3.5 + bh, z0 + .08, z1 - .08, PORC, M.Marble)
		k.b(cx + bw - .08, cx + bw, 3.6, 3.5 + bh, z0 + .08, z1 - .08, PORC, M.Marble)
		k.b(cx - .08, cx + .08, 3.6, 3.62, (z0 + z1) / 2 - .08, (z0 + z1) / 2 + .08, C.chrome, M.Metal)
		boxFaucet(k, cx, 4.6, .9)
	end
	-- tezgah ustu: sabunluk, dis fircasi kabi, krem kavanozu, kucuk tepsi
	bottle(k, -.55, 3.5, -.5, .3, .6, H.ivory)
	bottle(k, .1, 3.5, -.45, .26, .5, H.charcoal, C.chrome)
	k.b(.4, .9, 3.5, 3.56, -.9, -.3, H.walnut, M.Wood)
	k.b(.48, .68, 3.56, 3.9, -.75, -.55, H.ivory, M.Marble)
	k.b(.7, .84, 3.56, 3.76, -.62, -.45, H.stone, M.Marble)
	-- genis LED ayna (siyah cerceve, arkadan isik)
	local my0, my1 = 6.0, 10.6
	local mw2 = w - .4
	k.b(-mw2 / 2 + .3, mw2 / 2 - .3, my0 + .3, my1 - .3, -.15, 0, H.glow, M.Neon)
	k.b(-mw2 / 2, mw2 / 2, my0, my1, -.27, -.15, MBLK, M.Metal)
	local mir = k.b(-mw2 / 2 + .1, mw2 / 2 - .1, my0 + .1, my1 - .1, -.31, -.27, rgb(206, 214, 218), M.Glass, { ref = .55, name = "Mirror" })
	mir:SetAttribute("Unbreakable", true)
	local led = k.b(-mw2 / 2 + .4, mw2 / 2 - .4, my1 - .5, my1 - .42, -.33, -.31, H.glowC, M.Neon)
	if o.light then addLight(led, nil, 12, .5, H.glowC) end
	-- ayna alti ince raf + parfum / losyon siseleri
	k.b(-mw2 / 2, mw2 / 2, 5.6, 5.72, -.7, 0, MBLK, M.Metal)
	for i, q in ipairs({ { -2.8, .26, .55, H.ivory }, { -2.4, .22, .7, H.marbleK }, { -1.95, .3, .45, H.sand }, { 2.0, .24, .6, H.ivory }, { 2.4, .28, .5, H.clay }, { 2.85, .2, .65, H.charcoal } }) do
		bottle(k, q[1] * hw / 4, 5.72, -.52, q[2], q[3], q[4], (i % 2 == 0) and H.brass or MBLK)
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- asma klozet: gomme rezervuar paneli + raf + kumanda + kagit tutucu + firca
function OBJ.WallToilet(cf, par, o)
	o = o or {}
	local k = kit("WallToilet", cf, par)
	local pw = o.pw or 5
	k.b(-pw / 2, pw / 2, 0, 3.8, -1.0, 0, o.panel or H.tileG, M.Tile)
	k.b(-pw / 2 - .05, pw / 2 + .05, 3.8, 3.95, -1.1, 0, H.stone, M.Marble)
	-- raf ustu: yedek ruloler (kare), kucuk vazo
	k.b(-2.1, -1.5, 3.95, 4.45, -.8, -.2, PORC, M.Fabric)
	k.b(-1.4, -.8, 3.95, 4.45, -.8, -.2, PORC, M.Fabric)
	k.b(1.4, 1.8, 3.95, 4.55, -.7, -.3, H.ivory, M.Marble)
	-- kumanda plakasi (siyah, iki dikdortgen tus)
	k.b(-.7, .7, 4.7, 5.5, -.06, 0, MBLK, M.Metal)
	k.b(-.6, -.04, 4.78, 5.42, -.1, -.06, H.charcoal, M.Metal)
	k.b(.04, .6, 4.78, 5.42, -.1, -.06, H.charcoal, M.Metal)
	-- hazne (asma): kademeli koseli porselen
	k.chb(-.9, .9, .95, 1.45, -3.3, -1.0, .4, PORC, M.Marble)
	k.chb(-.82, .82, 1.45, 2.2, -3.2, -1.0, .38, PORC, M.Marble)
	k.b(-.7, .7, 2.2, 2.25, -3.1, -1.2, H.charcoal, M.Marble)
	k.chb(-.9, .9, 2.25, 2.4, -3.35, -1.1, .42, PORC, M.Marble, { name = "Seat" })
	k.chb(-.88, .88, 2.4, 2.56, -3.3, -1.15, .4, PORC, M.Marble, { name = "Lid" })
	k.b(-.3, .3, 2.56, 2.6, -1.4, -1.2, C.chrome, M.Metal)
	-- yan: kagit tutucu (duvar plakasi + kol + rulo)
	local px = pw / 2 + .6
	k.b(px - .15, px + .15, 3.0, 3.5, -.05, 0, MBLK, M.Metal)
	k.b(px - .05, px + .05, 3.2, 3.3, -.75, -.05, MBLK, M.Metal)
	k.b(px - .25, px + .25, 2.9, 3.2, -.7, -.12, PORC, M.Fabric)
	-- firca kabi (kare, yerde)
	k.b(px - .3, px + .3, 0, .9, -.75, -.15, MBLK, M.Metal)
	k.b(px - .06, px + .06, .9, 1.5, -.51, -.39, MBLK, M.Metal)
	return k.m
end

-- ---------------------------------------------------------------------------------------- dus: mozaik zemin, cam bolme, kare tepe dusu, el dusu, nis, tik oturak
-- yerel: arka duvar +Z (z = d/2), yan duvar +X (x = w/2)
function OBJ.Shower(cf, par, o)
	o = o or {}
	local k = kit("Shower", cf, par)
	local w, d = o.w or 7, o.d or 8
	local hw, hd = w / 2, d / 2
	k.b(-hw, hw, 0, .02, -hd, hd, rgb(70, 72, 74), M.Concrete)
	local ts = .8
	local nx, nz = math.floor(w / ts), math.floor(d / ts)
	local gx, gz = (w - nx * ts) / 2, (d - nz * ts) / 2
	for i = 0, nx - 1 do
		for j = 0, nz - 1 do
			local x0 = -hw + gx + i * ts + .03
			local z0 = -hd + gz + j * ts + .03
			k.b(x0, x0 + ts - .06, .02, .06, z0, z0 + ts - .06, ((i + j) % 2 == 0) and rgb(96, 98, 100) or rgb(84, 86, 88), M.Tile)
		end
	end
	k.b(-hw + .4, hw - .4, .06, .07, hd - .6, hd - .35, rgb(150, 152, 156), M.Metal)
	-- cam bolme (on yuz -Z), giris -X tarafinda
	local gx1 = -hw + 4.2
	local g = k.b(gx1, hw, .06, 12.6, -hd - .04, -hd + .04, rgb(206, 220, 222), M.Glass, { tr = .78, ref = .08, name = "ShowerGlass" })
	g:SetAttribute("Unbreakable", true)
	k.b(gx1 - .1, gx1, .06, 12.6, -hd - .06, -hd + .06, MBLK, M.Metal)
	k.b(gx1, hw, 12.6, 12.7, -hd - .06, -hd + .06, MBLK, M.Metal)
	k.b(gx1, hw, .06, .14, -hd - .06, -hd - .04, MBLK, M.Metal)
	k.b(gx1 - .05, gx1 + .05, 12.7, o.ceil or 14.8, -hd - .05, -hd + .05, MBLK, M.Metal)
	-- kare tepe dusu: duvardan cikan kol + ince kare baslik
	local bz = hd
	k.b(-.05, .05, 11.2, 11.35, bz - 2.0, bz, MBLK, M.Metal)
	k.b(-1.0, 1.0, 11.05, 11.2, bz - 3.0, bz - 1.0, MBLK, M.Metal)
	k.b(-.92, .92, 11.02, 11.05, bz - 2.92, bz - 1.08, rgb(150, 150, 154), M.Metal)
	-- termostatik batarya (kare dugmeler) + el dusu cubugu
	k.b(-.55, .55, 4.0, 5.2, bz - .08, bz, MBLK, M.Metal)
	k.b(-.4, -.1, 4.45, 4.75, bz - .3, bz - .08, H.charcoal, M.Metal)
	k.b(.1, .4, 4.45, 4.75, bz - .3, bz - .08, H.charcoal, M.Metal)
	k.b(1.4, 1.55, 3.6, 8.4, bz - .2, bz - .1, MBLK, M.Metal)
	k.b(1.4, 1.55, 3.6, 3.7, bz - .1, bz, MBLK, M.Metal)
	k.b(1.4, 1.55, 8.3, 8.4, bz - .1, bz, MBLK, M.Metal)
	k.b(1.3, 1.65, 6.6, 7.0, bz - .4, bz - .2, MBLK, M.Metal)
	k.b(.9, 1.3, 6.75, 6.85, bz - .35, bz - .25, MBLK, M.Metal)
	k.b(.76, .94, 6.85, 7.95, bz - .39, bz - .21, MBLK, M.Metal)
	k.b(.6, 1.1, 7.95, 8.15, bz - .55, bz - .05, MBLK, M.Metal)
	-- yan duvar nisi (cerceve + raflar + siseler)
	local nx0 = hw
	k.b(nx0 - .5, nx0, 10.1, 10.2, -1.4, -.2, MBLK, M.Metal)
	k.b(nx0 - .5, nx0, 4.2, 4.3, -1.4, -.2, MBLK, M.Metal)
	k.b(nx0 - .5, nx0, 4.3, 10.1, -1.4, -1.3, MBLK, M.Metal)
	k.b(nx0 - .5, nx0, 4.3, 10.1, -.3, -.2, MBLK, M.Metal)
	k.b(nx0 - .05, nx0, 4.3, 10.1, -1.3, -.3, rgb(30, 30, 32), M.Metal)
	for _, y in ipairs({ 6.2, 8.2 }) do k.b(nx0 - .5, nx0 - .05, y, y + .08, -1.3, -.3, MBLK, M.Metal) end
	for i, p in ipairs({ { 4.3, -1.05, .9 }, { 4.3, -.6, .7 }, { 6.28, -.85, .8 }, { 8.28, -1.0, .6 }, { 8.28, -.55, .9 } }) do
		k.b(nx0 - .45, nx0 - .2, p[1], p[1] + p[3], p[2] - .13, p[2] + .13, (i % 2 == 0) and H.ivory or H.charcoal, M.Marble, { nc = true })
	end
	-- tik oturak (yan duvarda, citali)
	k.b(nx0 - .2, nx0, 2.6, 3.0, .2, 2.8, MBLK, M.Metal)
	for i = 0, 3 do
		local x = nx0 - 1.6 + i * .36
		k.b(x, x + .3, 3.0, 3.15, .2, 2.8, rgb(150, 108, 70), M.Wood)
	end
	k.b(nx0 - 1.6, nx0 - .2, 2.85, 3.0, .3, .45, MBLK, M.Metal)
	k.b(nx0 - 1.6, nx0 - .2, 2.85, 3.0, 2.55, 2.7, MBLK, M.Metal)
	k.b(gx1 - .1, gx1, 7.2, 10.6, -hd + .06, -hd + .16, H.greyL, M.Fabric, { nc = true })
	return k.m
end

-- ---------------------------------------------------------------------------------------- serbest duran dikdortgen kuvet (ICI BOS) + zemin bataryasi + tepsi
function OBJ.Bathtub(cf, par, o)
	o = o or {}
	local k = kit("Bathtub", cf, par)
	local w, d = o.w or 9.0, o.d or 4.2
	local hw, hd = w / 2, d / 2
	local t = .32
	local H2 = 2.6
	-- gizli kaide
	k.b(-hw + .4, hw - .4, 0, .25, -hd + .4, hd - .4, H.charcoal, M.Marble)
	-- taban + dort duvar (ic bos)
	k.b(-hw, hw, .25, .6, -hd, hd, PORC, M.Marble)
	k.b(-hw, hw, .6, H2, -hd, -hd + t, PORC, M.Marble)
	k.b(-hw, hw, .6, H2, hd - t, hd, PORC, M.Marble)
	k.b(-hw, -hw + t, .6, H2, -hd + t, hd - t, PORC, M.Marble)
	k.b(hw - t, hw, .6, H2, -hd + t, hd - t, PORC, M.Marble)
	-- ic taban kaplamasi + gider + bas tarafta egik sirt (kama)
	k.b(-hw + t, hw - t, .6, .62, -hd + t, hd - t, rgb(236, 238, 238), M.Marble)
	k.b(.9, 1.1, .62, .64, -.1, .1, C.chrome, M.Metal)
	TRI(k.m, cf, -hw + t, .62, 1.4, 1.6, -hd + t, hd - t, PORC, M.Marble)
	-- ust kenar bandi (yuvarlatilmis gorunum yerine ince pah bandi)
	k.b(-hw, hw, H2, H2 + .06, -hd, -hd + t, rgb(236, 236, 234), M.Marble)
	k.b(-hw, hw, H2, H2 + .06, hd - t, hd, rgb(236, 236, 234), M.Marble)
	k.b(-hw, -hw + t, H2, H2 + .06, -hd + t, hd - t, rgb(236, 236, 234), M.Marble)
	k.b(hw - t, hw, H2, H2 + .06, -hd + t, hd - t, rgb(236, 236, 234), M.Marble)
	-- zemin bataryasi (kare profil, aralik yok)
	local fx = hw + .8
	k.b(fx - .3, fx + .3, 0, .08, -.3, .3, MBLK, M.Metal)
	k.b(fx - .08, fx + .08, .08, 3.6, -.08, .08, MBLK, M.Metal)
	k.b(fx - 1.2, fx + .08, 3.6, 3.76, -.08, .08, MBLK, M.Metal)
	k.b(fx - 1.2, fx - 1.04, 3.3, 3.6, -.08, .08, MBLK, M.Metal)
	k.b(fx + .08, fx + .4, 3.0, 3.1, -.05, .05, MBLK, M.Metal)
	k.b(fx + .08, fx + .2, 2.2, 2.6, -.12, .12, MBLK, M.Metal)
	k.b(fx + .2, fx + .3, 1.6, 2.6, -.06, .06, MBLK, M.Metal)
	-- kuvet tepsisi (kenarlara oturur) + mum + kitap + havlu
	local tz0, tz1 = -hd, hd
	k.b(-.9, .9, H2 + .06, H2 + .16, tz0, tz1, H.oak, M.Wood)
	k.b(-.6, -.2, H2 + .16, H2 + .5, -.5, -.1, H.ivory, M.Marble)
	k.b(-.48, -.32, H2 + .5, H2 + .54, -.38, -.22, H.glow, M.Neon)
	k.b(.05, .75, H2 + .16, H2 + .3, .0, .9, H.taupe, M.Fabric)
	k.b(-hw - .05, -hw + .6, 1.4, H2 + .06, hd, hd + .06, H.greyL, M.Fabric, { nc = true })
	return k.m
end

-- ---------------------------------------------------------------------------------------- havlu radyatoru (kare profil; z = 0 duvar)
function OBJ.TowelLadder(cf, par, o)
	o = o or {}
	local k = kit("TowelRadiator", cf, par)
	local w, h = o.w or 2.6, o.h or 6
	for _, x in ipairs({ -w / 2, w / 2 - .14 }) do
		k.b(x, x + .14, 1.0, 1.0 + h, -.35, -.21, MBLK, M.Metal)
		k.b(x + .02, x + .12, 1.3, 1.5, -.21, 0, MBLK, M.Metal)
		k.b(x + .02, x + .12, h + .5, h + .7, -.21, 0, MBLK, M.Metal)
	end
	for i = 0, 6 do
		local y = 1.3 + i * (h - .6) / 6
		k.b(-w / 2 + .14, w / 2 - .14, y, y + .1, -.33, -.23, MBLK, M.Metal)
	end
	k.b(-w / 2 + .4, w / 2 - .4, 2.2, 5.2, -.46, -.33, H.ivory, M.Fabric, { nc = true })
	k.b(-w / 2 + .5, w / 2 - .5, 5.2, 5.5, -.46, -.33, H.ivory, M.Fabric, { nc = true })
	return k.m
end

-- ---------------------------------------------------------------------------------------- hasir camasir sepeti + ustunde katli havlular
function OBJ.LaundryBasket(cf, par, o)
	local k = kit("LaundryBasket", cf, par)
	local wc = rgb(196, 170, 128)
	k.b(-.9, .9, 0, .1, -.7, .7, H.walnut, M.Wood)
	k.b(-.85, .85, .1, 2.4, -.65, .65, wc, M.Fabric)
	for i = 0, 5 do k.b(-.86, .86, .3 + i * .35, .36 + i * .35, -.66, -.65, rgb(170, 146, 108), M.Fabric) end
	k.b(-.9, .9, 2.4, 2.55, -.7, .7, wc, M.Fabric)
	k.b(-.25, .25, 2.55, 2.65, -.1, .1, H.walnut, M.Wood)
	k.b(-.6, .6, 2.65, 2.85, -.45, .45, H.ivory, M.Fabric)
	k.b(-.55, .55, 2.85, 3.05, -.4, .4, H.sand, M.Fabric)
	return k.m
end

-- =====================================================================================================
-- YATAK ODASI (cok detayli)
-- =====================================================================================================
-- ---------------------------------------------------------------------------------------- cift kisilik yatak: kanalli baslik, kanat panelleri, okuma LED'i, katmanli nevresim
function OBJ.Bed(cf, par, o)
	o = o or {}
	local k = kit("Bed", cf, par)
	local w, L = o.w or 10, o.L or 12.4
	local hw = w / 2
	local fr = o.frame or H.greige
	local pip = H.taupe
	local z0, z1 = -L / 2, L / 2
	local hz = z1 - .9
	-- gizli kaide + LED
	k.b(-hw + .5, hw - .5, 0, .4, z0 + .5, hz, H.black, M.Wood)
	k.b(-hw + .6, hw - .6, 0, .04, z0 + .3, z0 + .5, H.glow, M.Neon, { nc = true })
	-- dosemeli govde + biye cizgileri
	k.b(-hw, hw, .4, 1.9, z0, hz, fr, M.Fabric)
	for _, py in ipairs({ .4, 1.82 }) do
		k.b(-hw - .03, -hw, py, py + .08, z0, hz, pip, M.Fabric)
		k.b(hw, hw + .03, py, py + .08, z0, hz, pip, M.Fabric)
		k.b(-hw - .03, hw + .03, py, py + .08, z0 - .03, z0, pip, M.Fabric)
	end
	-- baslik: arka panel + dikey kanallar + ceviz cerceve + yan kanatlar
	k.b(-hw - 1.4, hw + 1.4, 0, 7.2, hz + .55, z1, H.walnut, M.Wood)
	local nch = 12
	local cw = (w + 2.6) / nch
	for i = 0, nch - 1 do
		local a = -hw - 1.3 + i * cw
		k.b(a + .03, a + cw - .03, 1.9, 6.8, hz + .1, hz + .55, fr, M.Fabric)
	end
	k.b(-hw - 1.3, hw + 1.3, .4, 1.9, hz + .1, hz + .55, fr, M.Fabric)
	k.b(-hw, hw, .4, 1.9, hz, hz + .1, fr, M.Fabric)
	-- okuma LED'leri (baslik ustunde iki kucuk kutu)
	for _, sx in ipairs({ -1, 1 }) do
		local x = sx * (hw - .6)
		k.b(x - .25, x + .25, 6.8, 7.0, hz + .2, hz + .5, H.brass, M.Metal)
		k.b(x - .18, x + .18, 6.84, 6.96, hz + .16, hz + .2, H.glow, M.Neon)
	end
	-- yatak + carsaf katmani
	local mz1 = hz - .02
	k.b(-hw + .2, hw - .2, 1.9, 2.9, z0 + .2, mz1, H.ivory, M.Fabric)
	k.b(-hw + .2, hw - .2, 2.9, 3.0, z0 + .2, mz1, rgb(250, 248, 244), M.Fabric)
	-- nevresim: ust yuz + yan sarkmalar + kapitone cizgiler + katlanmis ust ucu
	local dz1 = mz1 - 3.4
	local dc = o.duvet or H.ivory
	k.b(-hw + .05, hw - .05, 3.0, 3.25, z0 + .05, dz1, dc, M.Fabric)
	k.b(-hw + .05, -hw + .2, 1.9, 3.0, z0 + .2, dz1, dc, M.Fabric)
	k.b(hw - .2, hw - .05, 1.9, 3.0, z0 + .2, dz1, dc, M.Fabric)
	k.b(-hw + .2, hw - .2, 1.9, 3.0, z0 + .05, z0 + .2, dc, M.Fabric)
	for i = 1, 6 do
		local zz = z0 + .05 + i * (dz1 - z0 - .05) / 7
		k.b(-hw + .1, hw - .1, 3.25, 3.27, zz - .03, zz + .03, H.linen, M.Fabric)
	end
	k.b(-hw + .05, hw - .05, 3.25, 3.42, dz1 - .8, dz1, H.linen, M.Fabric)
	-- orme yatak ortusu (cizgili) + saçak
	local tc = o.throw or H.taupe
	k.b(-hw - .02, hw + .02, 3.27, 3.39, z0 + 1.2, z0 + 3.4, tc, M.Fabric)
	k.b(-hw - .14, -hw - .02, 2.0, 3.39, z0 + 1.2, z0 + 3.4, tc, M.Fabric)
	k.b(hw + .02, hw + .14, 2.0, 3.39, z0 + 1.2, z0 + 3.4, tc, M.Fabric)
	for i = 0, 4 do
		local zz = z0 + 1.35 + i * .45
		k.b(-hw + .1, hw - .1, 3.39, 3.41, zz, zz + .12, H.mocha, M.Fabric)
	end
	-- yastiklar: 2 buyuk dik (euro), 2 uyku, 2 dekoratif, 1 bel
	local pc = o.pillows or { H.ivory, H.sand, H.taupe, H.clay }
	for _, x in ipairs({ -hw + .4, .1 }) do
		k.b(x, x + hw - .5, 3.0, 5.4, mz1 - .7, mz1 - .05, pc[1], M.Fabric)
		k.b(x + .2, x + hw - .7, 3.0, 4.4, mz1 - 1.3, mz1 - .7, rgb(250, 248, 244), M.Fabric)
		k.b(x + .6, x + hw - 1.1, 3.0, 4.3, mz1 - 1.75, mz1 - 1.3, pc[2], M.Fabric)
	end
	k.b(-1.3, 1.3, 3.0, 4.0, mz1 - 2.2, mz1 - 1.75, pc[3], M.Fabric)
	return k.m
end

-- ---------------------------------------------------------------------------------------- komodin: 2 cekmece + acik raf, ustunde lamba, kitap, saat, telefon, bardak
function OBJ.Nightstand(cf, par, o)
	o = o or {}
	local k = kit("Nightstand", cf, par)
	local wc = o.wood or H.oak
	for _, x in ipairs({ -1.15, .95 }) do
		for _, z in ipairs({ -.95, .75 }) do k.b(x, x + .2, 0, .7, z, z + .2, H.walnut, M.Wood) end
	end
	k.b(-1.3, 1.3, .7, .82, -1.1, 1.1, wc, M.Wood)
	k.b(-1.3, -1.18, .82, 3.0, -1.1, 1.1, wc, M.Wood)
	k.b(1.18, 1.3, .82, 3.0, -1.1, 1.1, wc, M.Wood)
	k.b(-1.18, 1.18, .82, 3.0, .98, 1.1, H.walnutD, M.Wood)
	-- alt acik raf: iki kitap yatay
	k.b(-1.0, .4, .82, .98, -.8, .6, H.navy, M.Fabric)
	k.b(-.9, .3, .98, 1.12, -.75, .55, H.sand, M.Fabric)
	-- iki cekmece (yuksekte)
	k.b(-1.18, 1.18, 1.4, 1.5, -1.0, .98, wc, M.Wood)
	for i, y in ipairs({ 1.5, 2.25 }) do
		k.b(-1.16, 1.16, y + .02, y + .72, -1.1, -1.02, wc, M.Wood)
		k.b(-1.16, 1.16, y + .02, y + .72, -1.02, .98, H.walnutD, M.Wood)
		k.b(-.45, .45, y + .55, y + .62, -1.18, -1.1, H.brass, M.Metal)
	end
	k.b(-1.32, 1.32, 3.0, 3.12, -1.12, 1.12, wc, M.Wood)
	-- ustu: kitap yigini, kare dijital saat, telefon, su bardagi
	local y = 3.12
	k.b(.3, 1.1, y, y + .14, -.9, -.2, H.clay, M.Fabric)
	k.b(.35, 1.05, y + .14, y + .26, -.85, -.25, H.ivory, M.Fabric)
	k.b(.45, .95, y + .26, y + .56, -.7, -.5, MBLK, M.Metal)
	k.b(.5, .9, y + .32, y + .5, -.71, -.7, rgb(255, 150, 90), M.Neon)
	k.b(-1.1, -.7, y, y + .03, -.95, -.35, MBLK, M.Metal)
	local g = k.b(-1.15, -.85, y, y + .45, .5, .8, rgb(214, 228, 232), M.Glass, { tr = .5 })
	g:SetAttribute("Unbreakable", true)
	return k.m
end

-- ---------------------------------------------------------------------------------------- sifonyer / sifoniyer (6 cekmece) + ustunde tepsi, parfum, mucevher kutusu, fotograf
function OBJ.Dresser(cf, par, o)
	o = o or {}
	local k = kit("Dresser", cf, par)
	local w = o.w or 8
	local hw = w / 2
	local wc = o.wood or H.oak
	for _, x in ipairs({ -hw + .2, hw - .5 }) do
		for _, z in ipairs({ -1.7, 1.4 }) do k.b(x, x + .3, 0, .8, z, z + .3, H.walnut, M.Wood) end
	end
	k.b(-hw, hw, .8, 4.0, -1.8, 1.8, wc, M.Wood)
	for c = 0, 1 do
		for r = 0, 2 do
			local xa = -hw + .08 + c * (w - .16) / 2
			local xb = xa + (w - .16) / 2 - .06
			local ya = .9 + r * 1.0
			k.b(xa, xb, ya, ya + .94, -1.86, -1.8, wc, M.Wood)
			k.b((xa + xb) / 2 - .5, (xa + xb) / 2 + .5, ya + .72, ya + .8, -1.94, -1.86, H.brass, M.Metal)
		end
	end
	k.b(-hw - .05, hw + .05, 4.0, 4.15, -1.85, 1.85, H.marbleW, M.Marble)
	local y = 4.15
	k.b(-3.2, -1.6, y, y + .08, -1.0, .4, H.brass, M.Metal)
	bottle(k, -2.9, y + .08, -.5, .3, .6, rgb(220, 200, 170), H.brass)
	bottle(k, -2.4, y + .08, -.3, .26, .5, rgb(190, 210, 220), MBLK)
	bottle(k, -1.95, y + .08, -.6, .22, .7, H.ivory, H.brass)
	k.b(-.8, .4, y, y + .5, -.6, .4, H.walnut, M.Wood)
	k.b(-.82, .42, y + .5, y + .6, -.62, .42, H.walnutD, M.Wood)
	k.b(1.4, 2.6, y, y + 1.6, 1.0, 1.15, MBLK, M.Metal)
	k.b(1.5, 2.5, y + .1, y + 1.5, .98, 1.0, rgb(210, 200, 188), M.Fabric)
	k.b(1.9, 2.1, y, y + .4, 1.15, 1.4, MBLK, M.Metal)
	return k.m
end

-- ---------------------------------------------------------------------------------------- yatak ucu banki (kapitone ust, ceviz ayak)
function OBJ.Bench(cf, par, o)
	o = o or {}
	local k = kit("Bench", cf, par)
	local w = o.w or 7
	for _, x in ipairs({ -w / 2 + .3, w / 2 - .5 }) do
		for _, z in ipairs({ -.8, .6 }) do k.b(x, x + .2, 0, 1.2, z, z + .2, H.walnut, M.Wood) end
		k.b(x, x + .2, .3, .42, -.6, .6, H.walnut, M.Wood)
	end
	k.b(-w / 2 + .2, w / 2 - .2, 1.2, 1.4, -.9, .9, H.walnut, M.Wood)
	k.b(-w / 2, w / 2, 1.4, 2.0, -1, 1, o.col or H.taupe, M.Fabric)
	for i = 0, 5 do
		for j = 0, 1 do
			local x = -w / 2 + .6 + i * (w - 1.2) / 5
			local z = -.45 + j * .9
			k.b(x - .05, x + .05, 2.0, 2.03, z - .05, z + .05, H.mocha, M.Fabric)
		end
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- puf (kare)
function OBJ.Pouf(cf, par, o)
	o = o or {}
	local k = kit("Ottoman", cf, par)
	k.b(-1.1, 1.1, 0, .15, -1.1, 1.1, H.walnut, M.Wood)
	k.b(-1.25, 1.25, .15, 1.65, -1.25, 1.25, o.col or H.greige, M.Fabric)
	k.b(-1.2, 1.2, 1.65, 1.7, -1.2, 1.2, H.taupe, M.Fabric)
	return k.m
end

-- ---------------------------------------------------------------------------------------- makyaj / calisma masasi + ayna + tabure + duzenleyiciler (z = 0 duvar)
function OBJ.VanityDesk(cf, par, o)
	o = o or {}
	local k = kit("VanityDesk", cf, par)
	local w = o.w or 7
	local hw = w / 2
	for _, x in ipairs({ -hw, hw - .2 }) do k.b(x, x + .2, 0, 3.0, -2.2, -.2, H.walnut, M.Wood) end
	k.b(-hw + .2, hw - .2, 2.4, 3.0, -2.2, -.2, H.walnut, M.Wood)
	k.b(-hw + .2, hw - .2, 2.4, 3.0, -2.24, -2.2, H.oak, M.Wood)
	k.b(-.8, .8, 2.62, 2.7, -2.3, -2.24, H.brass, M.Metal)
	k.b(-hw - .05, hw + .05, 3.0, 3.15, -2.3, -.1, H.oak, M.Wood)
	-- ayna (ince pirinc cerceve)
	k.b(-2.2, 2.2, 4.0, 9.0, -.12, 0, H.brass, M.Metal)
	local m = k.b(-2.05, 2.05, 4.15, 8.85, -.16, -.12, rgb(206, 214, 218), M.Glass, { ref = .55, name = "Mirror" })
	m:SetAttribute("Unbreakable", true)
	-- duzenleyici kutular + siseler
	k.b(1.6, 2.8, 3.15, 3.55, -1.2, -.4, H.ivory, M.Wood)
	k.b(1.62, 2.78, 3.55, 3.6, -1.18, -.42, H.greige, M.Wood)
	bottle(k, -2.6, 3.15, -.8, .28, .5, rgb(220, 196, 180), H.brass)
	bottle(k, -2.15, 3.15, -.6, .22, .6, H.ivory, MBLK)
	k.b(-.5, .5, 3.15, 3.2, -1.4, -.6, H.walnut, M.Wood)
	return k.m
end
function OBJ.Stool(cf, par, o)
	o = o or {}
	local k = kit("Stool", cf, par)
	for _, p in ipairs({ { -.8, -.8 }, { .65, -.8 }, { -.8, .65 }, { .65, .65 } }) do k.b(p[1], p[1] + .15, 0, 1.7, p[2], p[2] + .15, H.brass, M.Metal) end
	k.b(-.8, .8, .5, .58, -.65, .65, H.brass, M.Metal)
	k.b(-.9, .9, 1.7, 1.8, -.9, .9, H.brass, M.Metal)
	k.b(-.9, .9, 1.8, 2.3, -.9, .9, o.col or rgb(170, 84, 56), M.Fabric)
	return k.m
end

-- ---------------------------------------------------------------------------------------- tek kisilik yatak: cekmeceli platform, baslik paneli, katmanli nevresim (basucu +Z)
function OBJ.SingleBed(cf, par, o)
	o = o or {}
	local k = kit("SingleBed", cf, par)
	local w, L = o.w or 5.6, o.L or 11
	local hw = w / 2
	local z0, z1 = -L / 2, L / 2
	local wc = o.wood or H.oakP
	local hz = z1 - .5
	k.b(-hw, hw, 0, .2, z0 + .1, hz, H.charcoal, M.Wood)
	k.b(-hw, hw, .2, 2.0, z0 + .1, hz, wc, M.Wood)
	-- baslik paneli (dosemeli + ahsap kenar)
	k.b(-hw - .1, hw + .1, 0, 5.6, hz, z1, wc, M.Wood)
	k.b(-hw + .3, hw - .3, 2.6, 5.2, hz - .3, hz, H.greige, M.Fabric)
	-- cekmeceler (-X yuzu)
	local nd = 3
	local dl = (hz - z0 - .1) / nd
	for i = 0, nd - 1 do
		local a = z0 + .1 + i * dl + .06
		local b2 = a + dl - .12
		k.b(-hw - .05, -hw, .35, 1.85, a, b2, wc, M.Wood)
		k.b(-hw - .1, -hw - .05, 1.55, 1.65, a + .8, b2 - .8, H.brass, M.Metal)
	end
	-- yatak + nevresim + cizgiler + yastiklar + ortu
	local mz1 = hz - .32
	k.b(-hw + .1, hw - .1, 2.0, 3.0, z0 + .2, mz1, H.ivory, M.Fabric)
	k.b(-hw, hw, 3.0, 3.2, z0 + .1, mz1 - 2.6, o.duvet or H.ivory, M.Fabric)
	k.b(-hw - .1, -hw, 2.1, 3.2, z0 + .1, mz1 - 2.6, o.duvet or H.ivory, M.Fabric)
	for i = 0, 3 do
		local z = z0 + 2.6 + i * .5
		k.b(-hw, hw, 3.2, 3.22, z, z + .18, H.greyD, M.Fabric)
	end
	k.b(-hw, hw, 3.2, 3.36, mz1 - 3.3, mz1 - 2.6, H.linen, M.Fabric)
	k.b(-hw + .3, hw - .3, 3.0, 4.6, mz1 - .75, mz1 - .05, H.ivory, M.Fabric)
	k.b(-hw + .6, hw - .6, 3.0, 4.2, mz1 - 1.3, mz1 - .75, H.sand, M.Fabric)
	k.b(-hw + .1, hw - .1, 3.22, 3.34, z0 + .6, z0 + 2.2, H.taupe, M.Fabric)
	return k.m
end

-- ---------------------------------------------------------------------------------------- yuzer duvar rafi + kitaplar / objeler (z = 0 duvar)
function OBJ.WallShelf(cf, par, o)
	o = o or {}
	local k = kit("WallShelf", cf, par)
	local w = o.w or 5
	k.b(-w / 2, w / 2, 0, .15, -1.1, 0, o.col or H.walnut, M.Wood)
	local x = -w / 2 + .2
	local pal = { H.navy, H.ivory, H.clay, H.taupe, H.greyD, rgb(52, 84, 70) }
	for i = 1, 7 do
		local bw = .2 + (i % 3) * .05
		k.b(x, x + bw, .15, .15 + 1.0 + (i % 4) * .15, -.95, -.1, pal[(i % #pal) + 1], M.Fabric)
		x = x + bw + .01
	end
	k.b(x + .1, x + .9, .15, .3, -.9, -.2, H.ivory, M.Fabric)
	k.b(x + .3, x + .7, .3, .9, -.7, -.3, H.ivory, M.Marble)
	k.b(w / 2 - 1.2, w / 2 - .3, .15, 1.1, -.25, -.1, MBLK, M.Metal)
	k.b(w / 2 - 1.12, w / 2 - .38, .23, 1.02, -.29, -.25, rgb(214, 206, 192), M.Fabric)
	return k.m
end

-- =====================================================================================================
-- DIS SERVIS ALANI EKIPMANLARI
-- =====================================================================================================
-- ---------------------------------------------------------------------------------------- klima dis unitesi (beton kaide, izgara, duvara giden kare boru kanali) - arka +Z duvar
function OBJ.Condenser(cf, par, o)
	o = o or {}
	local k = kit("ACCondenser", cf, par)
	local cs = rgb(226, 226, 222)
	local back = o.back or 1.6                           -- govde arkasindan duvara mesafe
	k.b(-2.1, 2.1, 0, .3, -1.6, 1.6, H.stoneD, M.Concrete)
	for _, x in ipairs({ -1.6, 1.3 }) do k.b(x, x + .3, .3, .7, -1.2, 1.2, H.charcoal, M.Metal) end
	k.b(-1.8, 1.8, .7, 3.7, -1.2, 1.2, cs, M.Metal)
	-- fan izgarasi: kare cerceve + yatay ve dikey cubuklar + merkez
	local fx = -.4
	k.b(fx - 1.2, fx + 1.2, 1.0, 3.4, -1.26, -1.2, H.greyD, M.Metal)
	for j = 0, 8 do k.b(fx - 1.1, fx + 1.1, 1.1 + j * .27, 1.14 + j * .27, -1.3, -1.26, H.charcoal, M.Metal) end
	for j = 0, 4 do k.b(fx - 1.0 + j * .5, fx - .96 + j * .5, 1.05, 3.35, -1.34, -1.3, H.charcoal, M.Metal) end
	k.b(fx - .25, fx + .25, 1.95, 2.45, -1.38, -1.34, H.charcoal, M.Metal)
	for j = 0, 9 do k.b(1.0, 1.65, 1.0 + j * .26, 1.1 + j * .26, -1.24, -1.2, H.greyL, M.Metal) end
	k.b(-1.85, 1.85, 3.7, 3.8, -1.25, 1.25, cs, M.Metal)
	-- servis paneli + kare boru kanali (gri), arkadaki duvara kadar
	k.b(1.8, 1.84, 1.0, 2.6, -.6, .4, H.greyL, M.Metal)
	k.b(1.84, 2.24, 1.2, 1.6, -.2, .2, H.greyL, M.Metal)
	k.b(2.24, 2.64, 1.2, 2.2, -.2, .2, H.greyL, M.Metal)
	k.b(2.24, 2.64, 2.2, 2.6, -.2, 1.2 + back - .1, H.greyL, M.Metal)
	k.b(2.18, 2.7, 2.14, 2.66, 1.2 + back - .1, 1.2 + back, H.greyD, M.Metal)
	return k.m
end

-- ---------------------------------------------------------------------------------------- hava isleme santrali (kutu, panjur, kanal duvara)
function OBJ.AirHandler(cf, par, o)
	o = o or {}
	local k = kit("AirHandler", cf, par)
	local L = o.L or 10
	local back = o.back or 2
	local cs = rgb(198, 202, 204)
	for _, x in ipairs({ -L / 2 + .5, 0, L / 2 - 1.0 }) do k.b(x, x + .5, 0, .5, -1.8, 1.8, H.charcoal, M.Metal) end
	k.b(-L / 2, L / 2, .5, 4.5, -1.8, 1.8, cs, M.Metal)
	for i = 0, math.floor(L / 2.5) do
		local x = -L / 2 + .2 + i * 2.5
		if x + .08 < L / 2 then k.b(x, x + .08, .5, 4.5, -1.84, -1.8, H.greyL, M.Metal) end
	end
	-- panjurlu giris + kapak menteseleri
	for j = 0, 7 do k.b(-L / 2 + .5, -L / 2 + 3.2, 1.0 + j * .4, 1.2 + j * .4, -1.9, -1.84, H.greyD, M.Metal) end
	k.b(1.0, 3.6, 1.0, 4.0, -1.88, -1.84, rgb(186, 190, 192), M.Metal)
	k.b(3.3, 3.5, 2.3, 2.7, -1.96, -1.88, MBLK, M.Metal)
	-- ust kanal (kare) -> arka duvara
	k.b(-1.4, 1.4, 4.5, 6.3, -1.0, 1.0, H.greyL, M.Metal)
	k.b(-1.4, 1.4, 6.3, 7.5, -1.0, 1.8 + back - .15, H.greyL, M.Metal)
	k.b(-1.5, 1.5, 6.2, 7.6, 1.8 + back - .15, 1.8 + back, H.greyD, M.Metal)
	for j = 0, 3 do
		local z = -.2 + j * 1.1
		if z + .08 < 1.8 + back - .15 then
			k.b(-1.42, -1.4, 6.3, 7.5, z, z + .08, H.greyD, M.Metal)
			k.b(1.4, 1.42, 6.3, 7.5, z, z + .08, H.greyD, M.Metal)
			k.b(-1.42, 1.42, 7.5, 7.52, z, z + .08, H.greyD, M.Metal)
		end
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- gunes paneli dizisi (egik paneller, aluminyum ayaklar)
function OBJ.SolarArray(cf, par, o)
	o = o or {}
	local k = kit("SolarArray", cf, par)
	local n = o.n or 4
	local ang = RAD(25)
	for i = 0, n - 1 do
		local x = -n * 2.1 + i * 4.2 + 2.1
		-- egik panel alt yuzu: y = 1.65 + z * tan(a); ayaklar alcak kenarlarindan panele degecek boyda
		local ta = math.tan(ang)
		local yF, yB = 1.65 + (-1.5) * ta, 1.65 + 1.3 * ta
		k.b(x - 1.8, x - 1.6, .1, yF, -1.5, -1.3, C.alu, M.Metal)
		k.b(x + 1.6, x + 1.8, .1, yF, -1.5, -1.3, C.alu, M.Metal)
		k.b(x - 1.8, x - 1.6, .1, yB, 1.3, 1.5, C.alu, M.Metal)
		k.b(x + 1.6, x + 1.8, .1, yB, 1.3, 1.5, C.alu, M.Metal)
		k.b(x - 1.8, x + 1.8, 0, .1, -1.5, 1.5, C.alu, M.Metal)
		k.br(x, 1.65 + .05 * math.cos(ang), -.05 * math.sin(ang), 3.9, .1, 3.2, ANG(-ang, 0, 0), rgb(30, 44, 72), M.Metal, { ref = .25 })
		k.br(x, 1.65 + .11 * math.cos(ang), -.11 * math.sin(ang), 3.7, .02, 3.0, ANG(-ang, 0, 0), rgb(46, 64, 100), M.Metal, { ref = .3 })
	end
	return k.m
end

-- ---------------------------------------------------------------------------------------- paslanmaz dikdortgen su deposu (ayakli, merdivenli, borulu)
function OBJ.RoofTank(cf, par, o)
	o = o or {}
	local k = kit("RoofTank", cf, par)
	local st = rgb(190, 194, 198)
	for _, x in ipairs({ -2.6, 2.2 }) do
		for _, z in ipairs({ -1.6, 1.2 }) do k.b(x, x + .4, 0, 1.2, z, z + .4, H.charcoal, M.Metal) end
	end
	k.b(-2.7, 2.7, 1.2, 1.4, -1.7, 1.7, H.charcoal, M.Metal)
	k.b(-2.6, 2.6, 1.4, 5.4, -1.6, 1.6, st, M.Metal, { ref = .12 })
	for i = 0, 3 do
		local y = 2.2 + i * .9
		k.b(-2.62, 2.62, y, y + .1, -1.62, -1.6, rgb(160, 164, 168), M.Metal)
		k.b(-2.62, 2.62, y, y + .1, 1.6, 1.62, rgb(160, 164, 168), M.Metal)
		k.b(-2.62, -2.6, y, y + .1, -1.6, 1.6, rgb(160, 164, 168), M.Metal)
		k.b(2.6, 2.62, y, y + .1, -1.6, 1.6, rgb(160, 164, 168), M.Metal)
	end
	k.b(-2.65, 2.65, 5.4, 5.5, -1.65, 1.65, rgb(160, 164, 168), M.Metal)
	k.b(-.6, .6, 5.5, 5.7, -.6, .6, rgb(160, 164, 168), M.Metal)
	-- yan merdiven (kafesli, noclip)
	for _, x in ipairs({ -.6, .5 }) do k.b(x, x + .1, 1.4, 6.6, -1.9, -1.8, H.greyD, M.Metal, { nc = true }) end
	for i = 0, 9 do k.b(-.5, .5, 1.8 + i * .5, 1.86 + i * .5, -1.88, -1.82, H.greyD, M.Metal, { nc = true }) end
	for _, x in ipairs({ -.6, .5 }) do k.b(x, x + .1, 1.4, 1.5, -1.8, -1.6, H.greyD, M.Metal, { nc = true }) end
	-- cikis borusu (kare) zemine
	k.b(2.6, 3.0, 1.8, 2.2, -.2, .2, H.greyL, M.Metal)
	k.b(3.0, 3.4, 0, 2.2, -.2, .2, H.greyL, M.Metal)
	k.b(3.4, 3.6, 1.0, 1.4, -.25, .25, rgb(176, 40, 36), M.Metal)
	return k.m
end

-- ---------------------------------------------------------------------------------------- elektrik panosu (duvara; z = 0)
function OBJ.ElecCabinet(cf, par, o)
	local k = kit("ElecCabinet", cf, par)
	k.b(-1.6, 1.6, 0, .4, -1.4, 0, H.stoneD, M.Concrete)
	k.b(-1.5, 1.5, .4, 6.4, -1.3, 0, rgb(170, 174, 170), M.Metal)
	k.b(-1.45, -.03, .5, 6.3, -1.36, -1.3, rgb(160, 164, 160), M.Metal)
	k.b(.03, 1.45, .5, 6.3, -1.36, -1.3, rgb(160, 164, 160), M.Metal)
	for _, x in ipairs({ -.3, .3 }) do k.b(x - .05, x + .05, 3.0, 3.8, -1.44, -1.36, MBLK, M.Metal) end
	for j = 0, 4 do k.b(-1.2, -.3, 5.2 + j * .18, 5.28 + j * .18, -1.4, -1.36, H.greyD, M.Metal) end
	k.b(-.4, .4, 6.4, 7.0, -.4, 0, H.greyL, M.Metal)
	k.b(-.2, .2, 7.0, 9.0, -.3, -.1, H.greyL, M.Metal)
	return k.m
end

-- ---------------------------------------------------------------------------------------- kablo kanali (duvar boyunca, kare ayaklar; z = 0 duvar)
function OBJ.CableTray(cf, par, o)
	o = o or {}
	local k = kit("CableTray", cf, par)
	local L = o.L or 10
	local y = o.y or 1.6
	local n = math.max(2, math.floor(L / 4) + 1)
	for i = 0, n - 1 do
		local x = -L / 2 + .2 + i * (L - .5) / (n - 1)
		k.b(x, x + .12, y - .12, y, -1.0, 0, H.greyD, M.Metal)
	end
	k.b(-L / 2, L / 2, y, y + .06, -1.0, -.1, H.greyL, M.Metal)
	k.b(-L / 2, L / 2, y + .06, y + .3, -1.0, -.95, H.greyL, M.Metal)
	k.b(-L / 2, L / 2, y + .06, y + .3, -.15, -.1, H.greyL, M.Metal)
	for i = 0, 2 do k.b(-L / 2, L / 2, y + .06, y + .14, -.85 + i * .22, -.73 + i * .22, MBLK, M.Rubber) end
	return k.m
end

-- ---------------------------------------------------------------------------------------- kare egzoz fani (zemin)
function OBJ.ExhaustFan(cf, par, o)
	local k = kit("ExhaustFan", cf, par)
	k.b(-1.4, 1.4, 0, .3, -1.4, 1.4, H.stoneD, M.Concrete)
	k.b(-1.1, 1.1, .3, 2.2, -1.1, 1.1, rgb(176, 180, 184), M.Metal)
	for j = 0, 4 do k.b(-1.14, 1.14, .6 + j * .3, .7 + j * .3, -1.14, -1.1, H.greyD, M.Metal) end
	for j = 0, 4 do k.b(-1.14, 1.14, .6 + j * .3, .7 + j * .3, 1.1, 1.14, H.greyD, M.Metal) end
	k.b(-1.4, 1.4, 2.2, 2.4, -1.4, 1.4, rgb(176, 180, 184), M.Metal)
	k.b(-1.5, 1.5, 2.4, 2.5, -1.5, 1.5, H.greyD, M.Metal)
	return k.m
end

-- ---------------------------------------------------------------------------------------- yildirimlik diregi (kafes kule)
function OBJ.LightMast(cf, par, o)
	local k = kit("LightningMast", cf, par)
	k.b(-.8, .8, 0, .4, -.8, .8, H.stoneD, M.Concrete)
	for _, p in ipairs({ { -.5, -.5 }, { .4, -.5 }, { -.5, .4 }, { .4, .4 } }) do k.b(p[1], p[1] + .1, .4, 8.4, p[2], p[2] + .1, H.greyD, M.Metal) end
	for i = 0, 7 do
		local y = 1.0 + i
		k.b(-.4, .4, y, y + .06, -.5, -.4, H.greyD, M.Metal)
		k.b(-.4, .4, y, y + .06, .4, .5, H.greyD, M.Metal)
	end
	k.b(-.5, .5, 8.4, 8.5, -.5, .5, H.greyD, M.Metal)
	k.b(-.04, .04, 8.5, 11.5, -.04, .04, C.chrome, M.Metal)
	k.b(-.12, .12, 11.5, 11.7, -.12, .12, rgb(200, 40, 36), M.Neon)
	return k.m
end

-- ---------------------------------------------------------------------------------------- yangin dolabi (duvar; z = 0)
function OBJ.HoseCabinet(cf, par, o)
	local k = kit("HoseCabinet", cf, par)
	local rd = rgb(176, 34, 32)
	k.b(-1.3, 1.3, 2.0, 5.6, -.9, 0, rd, M.Metal)
	k.b(-1.2, 1.2, 2.1, 5.5, -.94, -.9, rgb(160, 28, 28), M.Metal)
	local g = k.b(-.9, .9, 2.6, 5.0, -.98, -.94, rgb(200, 210, 214), M.Glass, { tr = .5 })
	g:SetAttribute("Unbreakable", true)
	k.b(.95, 1.1, 3.4, 4.2, -1.02, -.94, C.chrome, M.Metal)
	return k.m
end

-- ---------------------------------------------------------------------------------------- kare pedalli cop kutusu (fircalanmis celik, siyah kapak)
function OBJ.TrashBin(cf, par, o)
	o = o or {}
	local k = kit("PedalBin", cf, par, false, o.s or 1)
	local st = rgb(186, 188, 190)
	k.b(-.75, .75, 0, .14, -.6, .6, H.black, M.Metal)
	k.b(-.72, .72, .14, 2.34, -.57, .57, st, M.Metal, { ref = .12 })
	for _, x in ipairs({ -.4, 0, .4 }) do k.b(x - .01, x + .01, .3, 2.2, -.58, -.57, rgb(170, 172, 176), M.Metal) end
	k.b(-.74, .74, 2.34, 2.42, -.59, .59, C.chrome, M.Metal, { ref = .2 })
	k.b(-.72, .72, 2.42, 2.54, -.57, .57, H.black, M.Metal)
	k.b(-.5, .5, 2.54, 2.58, -.35, .35, H.charcoal, M.Metal)
	k.b(-.28, .28, 2.2, 2.56, .59, .72, H.black, M.Metal)
	k.b(-.35, .35, .03, .14, -.95, -.6, C.chrome, M.Metal)
	k.b(-.3, .3, .14, .17, -.9, -.65, H.black, M.Rubber)
	return k.m
end

-- ---------------------------------------------------------------------------------------- dikdortgen duvar aynasi (ince pirinc / siyah cerceve, arkadan LED; z = 0 duvar, y = alt kenar)
function OBJ.RectMirror(cf, par, o)
	o = o or {}
	local k = kit("WallMirror", cf, par, true)
	local w, h = o.w or 3.6, o.h or 6
	local fr = o.frame or H.brass
	k.b(-w / 2 + .3, w / 2 - .3, .3, h - .3, -.1, 0, H.glow, M.Neon)
	k.b(-w / 2, w / 2, 0, h, -.2, -.1, fr, M.Metal)
	local m = k.b(-w / 2 + .12, w / 2 - .12, .12, h - .12, -.24, -.2, rgb(206, 214, 218), M.Glass, { ref = .55, name = "Mirror" })
	m:SetAttribute("Unbreakable", true)
	if o.light then addLight(m, nil, 10, .5, H.glow) end
	return k.m
end

-- =====================================================================================================
-- DOSEME / YERLESIM
-- yon: 0 = guneye (-Z) bakar, 180 = kuzeye, -90 = doguya (+X), 90 = batiya (-X)
-- =====================================================================================================
local function W(x, y, z, yaw) return CF(x, y, z) * ANG(0, RAD(yaw or 0), 0) end
local function R(base, x, y, z, yaw) return base * CF(x, y, z) * ANG(0, RAD(yaw or 0), 0) end
local FURN = Instance.new("Folder")
FURN.Name = "Furniture"
FURN.Parent = MAP
local function room(name) zone(name, FURN) end
local FR = FH + RUG               -- hali ustu
local MR = MF + RUG               -- asma kat halisi ustu
-- perde seti: pencerenin ic yuzu boyunca tul + iki yanda fon perde. (wall: duvar ic yuzu koordinati, dir: odaya dogru)
local function curtains(axis, wall, dir, a0, a1, h, y0, drapes)
	y0 = y0 or FH
	local yaw
	if axis == "x" then yaw = (dir > 0) and 180 or 0 else yaw = (dir > 0) and -90 or 90 end
	local function at2(a, off)
		local c = wall + dir * off
		if axis == "x" then return W(a, y0, c, yaw) else return W(c, y0, a, yaw) end
	end
	local w = a1 - a0
	OBJ.Curtain(at2((a0 + a1) / 2, .5), cur, { sheer = true, w = w + .8, h = h, mount = (drapes == "wall") and .5 or nil })
	if drapes ~= false and drapes ~= "wall" then
		for _, a in ipairs({ a0 - .2, a1 + .2 }) do
			OBJ.Curtain(at2(a, .82), cur, { w = 2.4, h = h, rail = false, full = true })
		end
	end
end

local SK = .085                   -- supurgelik payi (duvara yaslanan mobilyalar)

-- ------------------------------------------------------------------------------------ SALON: yasam alani (cift yukseklik)
room("Salon")
OBJ.Rug(W(-10, FH, 29.8, 0), cur, { w = 15, d = 17.6, col = H.linen, border = H.greige })
OBJ.LSofa(W(-15, FR, 32, -90), cur, { w = 12, chaise = "R", cl = 4.4 })
OBJ.DrumTable(W(-8.5, FR, 30.5, 90), cur, { w = 5.2, d = 3.2 })
OBJ.Armchair(W(-10.6, FR, 23.6, 180), cur, { pillow = H.sand })
OBJ.Armchair(W(-15.0, FR, 23.6, 180), cur, { pillow = H.clay })
OBJ.TVWall(W(-1 - SK, FH, 33.5, 90), cur, { w = 11, h = 13.4, cw = 9.6 })
OBJ.ArcLamp(W(-18.8, FH, 28.0, -90), cur, { reach = 5 })
OBJ.RingChandelier(W(-9, SH - .4, 31.5, 90), cur)
OBJ.OliveTree(W(-22, FH, 12, 0), cur, { s = 1.05 })
OBJ.FiddleFig(W(-30.2, FH, 38.3, 0), cur, { pot = H.stone, s = 1.15 })
OBJ.FloatConsole(W(-1, FH, 12.5, 90), cur, { w = 7, y0 = 1.6, y1 = 3.4, d = 1.6, wood = H.walnut, n = 2 })
OBJ.Art(W(-1, 7.6, 12.5, 90), cur, { palette = 2, w = 2.2, h = 1.5, frame = H.walnut })
OBJ.Art(W(-1, 21.5, 12.5, 90), cur, { palette = 4, w = 3.2, h = 2.2, frame = H.walnut })
curtains("x", 40, -1, -14, -4, 13.4, nil, "wall")

-- ------------------------------------------------------------------------------------ SALON: asma kat alti yemek alani
room("Dining")
OBJ.Rug(W(-39.5, FH, 22, 0), cur, { w = 14, d = 22, col = H.greige, border = H.taupe })
OBJ.MarbleTable(W(-39.5, FR, 22, 90), cur, { w = 11, d = 4.8 })
for _, z in ipairs({ 18.8, 22, 25.2 }) do
	OBJ.TubChair(W(-43.9, FR, z, -90), cur, { col = H.sand })
	OBJ.TubChair(W(-35.1, FR, z, 90), cur, { col = H.sand })
end
OBJ.TubChair(W(-39.5, FR, 14.5, 180), cur, { col = H.taupe })
OBJ.TubChair(W(-39.5, FR, 29.5, 0), cur, { col = H.taupe })
OBJ.DrumPendant(W(-39.5, CH, 19.5, 0), cur, { drop = 3.2 })
OBJ.DrumPendant(W(-39.5, CH, 24.5, 0), cur, { drop = 3.2, light = false })
OBJ.FloatConsole(W(-48, FH, 20, -90), cur, { w = 7, y0 = 1.6, y1 = 3.6, d = 1.8, wood = H.walnut, n = 3 })
OBJ.Art(W(-48, 8.4, 20, -90), cur, { palette = 1, w = 2.4, h = 1.6, frame = H.black })
OBJ.TableLamp(W(-46.9, FH + 3.75, 17.6, 0), cur, { base = H.charcoal })
-- guney kosede okuma kosesi
OBJ.Armchair(W(-40.5, FH, 2.7, 180), cur, { col = H.greige, pillow = H.ivory })
OBJ.SideTable(W(-37.2, FH, 1.9, 0), cur)
OBJ.FiddleFig(W(-46.6, FH, 1.95, 0), cur, { pot = H.ivory, s = 1.1 })

-- ------------------------------------------------------------------------------------ ASMA KAT (okuma salonu + calisma)
room("Mezzanine")
OBJ.Rug(W(-40, MF, 21, 0), cur, { w = 12, d = 22, col = H.linen, border = H.taupe })
OBJ.BuiltInBookcase(W(-40.7, MF, 40 - SK, 0), cur, { w = 14, h = SH - 1.6 - MF, d = 1.7, wood = H.oak, back = H.walnutD, seed = 9 })
OBJ.LSofa(W(-45.7, MR, 20, -90), cur, { w = 10, col = H.sand })
OBJ.DrumTable(W(-41.6, MR, 20, 90), cur, { w = 4.6, d = 2.8, col = H.marbleW })
OBJ.Armchair(W(-37.4, MR, 17, 90), cur, { pillow = H.sand })
OBJ.Armchair(W(-37.4, MR, 23, 90), cur, { pillow = H.ivory })
OBJ.FloorLamp(W(-46.9, MF, 28, 0), cur, { light = true })
OBJ.HideWardrobe(W(-48 + SK + 1.95, MF, 3, -90), cur, { w = 5.4, d = 3.9, h = 9.4, style = "frame", col = H.oakP, trim = H.walnut })
OBJ.StudyDesk(W(-40, MF, 1.75, 180), cur, { w = 7, d = 3.2 })
OBJ.LeatherChair(W(-40, MF, 4.6, 0), cur)
do
	local base = W(-40, MF, 1.75, 180)
	OBJ.Laptop(R(base, -1.0, 3.08, -.2, 0), cur)
	OBJ.TableLamp(R(base, 2.5, 3.05, .6, 0), cur, { light = true })
	OBJ.Notebook(R(base, 1.0, 3.08, -.3, 10), cur, { col = H.mocha })
end
OBJ.ZZPlant(W(-33.6, MF, 36.4, 0), cur, { s = 1.15 })
OBJ.ZZPlant(W(-33.6, MF, 8.6, 0), cur, { s = 1.0, pot = H.charcoal })

-- ------------------------------------------------------------------------------------ MUTFAK (L tezgah + ada; dogu tarafi koridorlar arasi gecis)
room("Kitchen")
local KS = 1.2
OBJ.KitchenWall(W(9, FH, 18, -90), cur, { s = KS, decor = true,
	segs = { { "pantry", 4.4 }, { "fridge", 3.8 }, { "oven", 2.8 }, { "drawers", 3.33 } },
	cab = H.oakP, cab2 = H.ivory, ceil = (CH - 1.2 - FH) / KS })
OBJ.KitchenWall(W(18.3, FH, 27, 0), cur, { s = KS, decor = true,
	segs = { { "drawers", 1.6 }, { "sink", 3.6 }, { "dish", 1.9 }, { "hob", 3.2 } },
	cab = H.oakP, cab2 = H.ivory, ceil = (CH - 1.2 - FH) / KS })
OBJ.Island(W(19, FH, 15.6, 0), cur, { w = 8, d = 4, s = KS })
for _, x in ipairs({ 16, 19, 22 }) do OBJ.BarStool(W(x, FH, 19.7, 0), cur, { s = KS }) end
OBJ.GlassPendant(W(16.6, CH, 15.6, 0), cur, { drop = 4.6 })
OBJ.GlassPendant(W(21.4, CH, 15.6, 0), cur, { drop = 4.6, light = false })
OBJ.ZZPlant(W(34.8, FH, 18, 0), cur, { s = 1.1 })
OBJ.TrashBin(W(35.0, FH, 26.0, 90), cur)
OBJ.ACUnit(W(21, 11.4, 9, 180), cur)

-- ------------------------------------------------------------------------------------ KORIDOR (iki C / E plan)
room("Corridor")
OBJ.Rug(W(4, FH, 32, 0), cur, { w = 3.6, d = 60, col = H.taupe, border = H.mocha })
OBJ.Rug(W(24.8, FH, 4, 0), cur, { w = 33.6, d = 3.6, col = H.taupe, border = H.mocha })
OBJ.Rug(W(24.8, FH, 32, 0), cur, { w = 33.6, d = 3.6, col = H.taupe, border = H.mocha })
OBJ.Rug(W(20.75, FH, 60, 0), cur, { w = 25.5, d = 3.6, col = H.taupe, border = H.mocha })
OBJ.HideWardrobe(W(37.5, FH, 56 + SK + 1.95, 180), cur, { w = 6.4, d = 3.9, h = 9.4, style = "slat", col = H.oak, slat = H.oak, trim = H.walnut })
OBJ.FloatConsole(W(4.5, FH, 0, 180), cur, { w = 6, y0 = 2.2, y1 = 3.4, d = 1.4, n = 2 })
OBJ.RectMirror(W(4.5, 5.2, 0, 180), cur, { w = 3.2, h = 5, frame = H.black })
OBJ.Art(W(8, 8.2, 18, 90), cur, { palette = 3, w = 1.8, h = 1.3, frame = H.walnut })
OBJ.Art(W(8, 8.2, 51.5, 90), cur, { palette = 1, w = 1.4, h = 1.1, frame = H.black })
OBJ.Art(W(16, 8.2, 28, 180), cur, { palette = 2, w = 1.6, h = 1.2, frame = H.walnut })
OBJ.Art(W(18, 8.2, 36, 0), cur, { palette = 4, w = 1.6, h = 1.2, frame = H.black })
OBJ.Art(W(30, 8.2, 64, 0), cur, { palette = 3, w = 2.0, h = 1.3, frame = H.walnut })
OBJ.SnakePlant(W(42.6, FH, 6.3, 0), cur, { s = 1.15 })
OBJ.SnakePlant(W(42.6, FH, 34.3, 0), cur, { s = 1.15 })
OBJ.ZZPlant(W(1.0, FH, 62.9, 0), cur, { s = 1.0 })

-- ------------------------------------------------------------------------------------ BANYO
room("Bath")
OBJ.Bathtub(W(13.6, FH, 39.1, 0), cur, { w = 9, d = 4.0 })
OBJ.FloatVanity(W(22, FH, 42.6, 90), cur, { w = 8, light = true })
OBJ.Shower(W(18.5, FH, 51, 0), cur, { w = 7, d = 8, ceil = CH - FH })
OBJ.WallToilet(W(11.7, FH, 55, 0), cur, { pw = 4.4 })
OBJ.TowelLadder(W(9, FH, 51.2, -90), cur, { w = 2.6, h = 6 })
OBJ.WallShelf(W(13.6, 5.6, 37, 180), cur, { w = 5, col = H.walnut })
OBJ.BathMat(W(16.6, FH, 42.3, 0), cur)

-- ------------------------------------------------------------------------------------ KUCUK YATAK ODASI
room("SmallBedroom")
OBJ.Rug(W(27.6, FH, 42.55, 0), cur, { w = 7.0, d = 2.9, col = H.greige, border = H.taupe })
OBJ.SingleBed(W(31.8, FH, 49.42, 0), cur, { w = 5.6, L = 10.8, duvet = H.ivory })
OBJ.Nightstand(W(27.53, FH, 55 - SK - 1.12, 0), cur, { wood = H.oakP })
OBJ.TableLamp(W(27.33, FH + 3.12, 55 - SK - 1.12 + .12, 0), cur, { base = H.charcoal, light = true })
OBJ.StudyDesk(W(23 + 1.6, FH, 49, -90), cur, { w = 5, d = 3.2, top = H.oakP })
OBJ.LeatherChair(W(27.4, FH, 49, 90), cur)
do
	local base = W(23 + 1.6, FH, 49, -90)
	OBJ.Laptop(R(base, .4, 3.08, -.1, 0), cur)
end
OBJ.WallShelf(W(23, 7.0, 49, -90), cur, { w = 4.6 })
OBJ.HideWardrobe(W(25.6, FH, 37 + SK + 1.95, 180), cur, { w = 5.0, full = CH - 1.0 - FH, style = "flat", col = H.ivory, trim = H.greige, handle = H.brass })
OBJ.ACUnit(W(31.8, 11.8, 55, 0), cur)
curtains("z", 36, -1, 42, 50, 13.8)

-- ------------------------------------------------------------------------------------ BUYUK YATAK ODASI
room("Master")
OBJ.Rug(W(8.5, FH, 80.7, 0), cur, { w = 19, d = 18.4, col = H.linen, border = H.sand })
OBJ.Bed(W(8.5, FR, 90 - SK - 6.2, 0), cur, { w = 10, L = 12.4 })
for _, x in ipairs({ .73, 16.27 }) do
	OBJ.Nightstand(W(x, FR, 90 - SK - 1.12, 0), cur)
	OBJ.TableLamp(W(x - .2, FR + 3.12, 90 - SK - 1.12 + .12, 0), cur, { light = true })
end
OBJ.Art(W(8.5, 9.8, 90, 0), cur, { palette = 3, w = 2.6, h = 1.2, frame = H.walnut })
OBJ.Bench(W(8.5, FR, 76.3, 0), cur, { w = 7 })
OBJ.HideWardrobe(W(-1.5, FH, 65 + SK + 1.95, 180), cur, { w = 6.4, full = CH - 1.2 - FH, style = "slat", col = H.oak, slat = H.oakL, trim = H.walnut })
OBJ.HideWardrobe(W(25.5, FH, 65 + SK + 1.95, 180), cur, { w = 6.4, full = CH - 1.2 - FH, style = "slat", col = H.oak, slat = H.oakL, trim = H.walnut })
OBJ.VanityDesk(W(6.5, FH, 65, 180), cur, { w = 7 })
OBJ.Stool(W(6.5, FH, 68.6, 0), cur, { col = H.taupe })
OBJ.Armchair(W(-9.4, FH, 82.5, -90), cur, { col = H.greige, pillow = H.ivory })
OBJ.SideTable(W(-10.6, FH, 86.6, 0), cur)
OBJ.FloorLamp(W(-10.8, FH, 79.4, 0), cur)
OBJ.Pouf(W(-5.0, FH, 82.5, 0), cur, { col = H.taupe })
OBJ.FiddleFig(W(28.5, FH, 78.5, 0), cur, { pot = H.stone, s = 1.15 })
OBJ.SnakePlant(W(-10.6, FH, 66.6, 0), cur, { s = 1.1 })
OBJ.ACUnit(W(12, 11.6, 65, 180), cur)
curtains("x", 90, -1, -10, -4, 13.6)
curtains("x", 90, -1, 21, 27, 13.6)
curtains("z", 30, -1, 70, 77, 13.6, nil, false)
curtains("z", 30, -1, 80, 87, 13.6, nil, false)

-- ------------------------------------------------------------------------------------ ANTRE
room("Antre")
OBJ.Rug(W(20, FH, -6.5, 0), cur, { w = 10, d = 9, col = H.greyL, border = H.greyD })
OBJ.FrontDoor(W(20, FH, -12, 180), cur)
OBJ.HideWardrobe(W(6 + SK + 1.95, FH, -8.9, -90), cur, { w = 5.6, full = CH - 1.0 - FH, style = "flat", col = H.oak, trim = H.walnut })
OBJ.FloatConsole(W(6, FH, -3.6, -90), cur, { w = 4.4, y0 = 1.8, y1 = 3.8, d = 1.8, wood = H.oak, n = 2 })
OBJ.RectMirror(W(6, 5.2, -2.8, -90), cur, { w = 2.4, h = 5, light = true })
OBJ.TableLamp(W(7.0, FH + 3.95, -5.0, 0), cur, { base = H.charcoal })
OBJ.Bench(W(34 - SK - 1.0, FH, -6.6, 90), cur, { w = 6, col = H.greige })
OBJ.CoatHooks(W(29.5, 8.0, -12, 180), cur, { w = 4.4 })
OBJ.FiddleFig(W(12.4, FH, -9.6, 0), cur, { pot = H.stone, s = 1.1 })
OBJ.SnakePlant(W(32.8, FH, -11.0, 0), cur, { s = 1.0 })
OBJ.GlobeSconce(W(15.6, 7.5, -12, 180), cur, { light = true })
OBJ.GlobeSconce(W(24.4, 7.5, -12, 180), cur)

-- ------------------------------------------------------------------------------------ TERAS
room("TerraceFurniture")
local TK = rgb(150, 108, 70)
OBJ.Pergola(W(-38, FH, 69, 0), cur, { w = 16, d = 11, h = 11 })
OBJ.TeakSofa(W(-38, FH, 72.2, 0), cur, { w = 9 })
OBJ.TeakSofa(W(-43.6, FH, 67.6, -90), cur, { w = 4, cush = H.sand })
OBJ.TeakSofa(W(-32.4, FH, 67.6, 90), cur, { w = 4, cush = H.sand })
OBJ.TeakTable(W(-38, FH, 67.4, 0), cur, { s2 = 3, h = 1.4, lantern = true, light = true })
OBJ.Lounger(W(-42.4, FH, 48.2, 90), cur)
OBJ.Lounger(W(-42.4, FH, 54.0, 90), cur, { cush = H.sand })
OBJ.TeakTable(W(-44.5, FH, 51.1, 0), cur, { s2 = 2, h = 1.2 })
OBJ.OliveTree(W(-46.4, FH, 44.4, 0), cur, { s = .95 })
OBJ.OliveTree(W(-14.2, FH, 45.6, 0), cur, { s = .95 })
OBJ.GrassPlanter(W(-24, FH, 75.18, 0), cur, { w = 8, d = 2.4 })
OBJ.GrassPlanter(W(-47.18, FH, 59.8, 90), cur, { w = 7, d = 2.4 })
OBJ.WoodTable(W(-7, FH, 50, 90), cur, { w = 10, d = 4.6, top = TK, set = false })
for _, z in ipairs({ 46.7, 50, 53.3 }) do
	OBJ.TubChair(W(-10.9, FH, z, -90), cur, { col = H.linen, leg = TK })
	OBJ.TubChair(W(-3.1, FH, z, 90), cur, { col = H.linen, leg = TK })
end
OBJ.HideWardrobe(W(-7, FH, 62.05, 0), cur, { w = 6.4, h = 8.6, style = "slat", col = TK, slat = rgb(160, 118, 80), trim = rgb(110, 80, 54) })
OBJ.WallLamp(W(-32, 9, 41, 180), cur, { light = true })
OBJ.WallLamp(W(-16, 9, 41, 180), cur)
OBJ.WallLamp(W(-1, 9, 44, 90), cur, { light = true })
OBJ.WallLamp(W(-1, 9, 57, 90), cur)
OBJ.WallLamp(W(-13, 9, 66.5, 90), cur)

-- ------------------------------------------------------------------------------------ DIS SERVIS ALANI (yalnizca cam kirilarak; teknik ekipman)
room("RoofService")
for _, x in ipairs({ -28, -21.5, -15 }) do OBJ.Condenser(W(x, FH, -1 - 1.2 - 1.6, 0), cur, { back = 1.6 }) end
OBJ.CableTray(W(-21.5, FH, -1, 0), cur, { L = 18, y = 6.4 })
OBJ.AirHandler(W(-6, FH, -1 - 1.8 - 2, 0), cur, { L = 10, back = 2 })
OBJ.SolarArray(W(-40, FH, -10.5, 0), cur, { n = 3 })
OBJ.ExhaustFan(W(-46.5, FH, -7, 0), cur)
OBJ.ServiceDoor(W(14, FH, -16, 90), cur, { w = 5.8 })
OBJ.ElecCabinet(W(26, FH, -16.5, -90), cur)
OBJ.HoseCabinet(W(5, FH, -6.5, 90), cur)
OBJ.RoofTank(W(50, FH, -8, 0), cur)
OBJ.RoofTank(W(57.5, FH, -8, 0), cur)
OBJ.CableTray(W(44, FH, -19, 180), cur, { L = 30, y = 3.2 })
for _, z in ipairs({ 12, 18, 40, 46 }) do OBJ.Condenser(W(59.8, FH, z, 90), cur, { back = 1.0 }) end
OBJ.AirHandler(W(58.2, FH, 29, 90), cur, { L = 10, back = 2 })
OBJ.ExhaustFan(W(53, FH, 5, 0), cur)
OBJ.ExhaustFan(W(53, FH, 60, 0), cur)
OBJ.ExhaustFan(W(41, FH, 18, 0), cur)
OBJ.ExhaustFan(W(42.6, FH, 39.6, 0), cur)
OBJ.LightMast(W(58.5, FH, 86.5, 0), cur)
OBJ.RoofTank(W(42, FH, 82, 0), cur)
OBJ.RoofTank(W(51, FH, 82, 0), cur)
OBJ.SolarArray(W(48, FH, 75, 0), cur, { n = 4 })
OBJ.CableTray(W(46.5, FH, 90, 0), cur, { L = 28, y = 3.2 })
OBJ.WallLamp(W(31, 9, 78.5, -90), cur, { light = true })
OBJ.WallLamp(W(45, 10, 7.3, -90), cur)
OBJ.WallLamp(W(-10, 9, -1, 0), cur, { light = true })
OBJ.WallLamp(W(-33.5, 9, -1, 0), cur)
-- parapet ustu celik korkuluk (dikmeler + ust kupeste + ara lama)
do
	local m = model("ParapetRail", cur)
	local OUTP = { { -49, 14, -20, -19 }, { 26, 63, -20, -19 }, { 62, 63, -19, 91 }, { 31, 62, 90, 91 }, { -49, -48, -19, -1 } }
	local y0, y1 = 4.35, 6.6
	for _, r in ipairs(OUTP) do
		local alongX = (r[2] - r[1]) > (r[4] - r[3])
		local a0, a1 = alongX and r[1] or r[3], alongX and r[2] or r[4]
		local c = alongX and (r[3] + r[4]) / 2 or (r[1] + r[2]) / 2
		local inner = alongX and ((r[3] < 0) and 1 or -1) or ((r[1] > 0) and -1 or 1)
		local n = math.max(1, math.floor((a1 - a0 - .6) / 4))
		for i = 0, n do
			local a = a0 + .3 + i * (a1 - a0 - .6) / n
			if alongX then B(m, CF(), a - .08, a + .08, y0, y1, c - .08, c + .08, H.greyD, M.Metal)
			else B(m, CF(), c - .08, c + .08, y0, y1, a - .08, a + .08, H.greyD, M.Metal) end
		end
		local m0, m1 = c + inner * .08, c + inner * .14
		if m1 < m0 then m0, m1 = m1, m0 end
		if alongX then
			B(m, CF(), a0, a1, y1, y1 + .14, c - .12, c + .12, H.greyD, M.Metal)
			B(m, CF(), a0 + .3, a1 - .3, 5.4, 5.5, m0, m1, H.greyD, M.Metal)
		else
			B(m, CF(), c - .12, c + .12, y1, y1 + .14, a0, a1, H.greyD, M.Metal)
			B(m, CF(), m0, m1, 5.4, 5.5, a0 + .3, a1 - .3, H.greyD, M.Metal)
		end
	end
end
-- kare yagmur suzgecleri (parapet diplerinde)
for _, q in ipairs({ { -44, -18.3 }, { -20, -18.3 }, { 6, -18.3 }, { 34, -18.3 }, { 58, -18.3 }, { 61.3, 2 }, { 61.3, 23 }, { 61.3, 52 }, { 61.3, 76 }, { 40, 89.4 }, { 55, 89.4 }, { -47.4, -2.6 } }) do
	local m = model("RoofDrain", cur)
	local x, z = q[1], q[2]
	B(m, CF(), x - .45, x + .45, FH, FH + .03, z - .45, z + .45, H.charcoal, M.Metal)
	for i = 0, 3 do B(m, CF(), x - .35 + i * .2, x - .27 + i * .2, FH + .03, FH + .05, z - .35, z + .35, H.black, M.Metal) end
end
-- yuruyus yolu kare aydinlatma babalari
for i, q in ipairs({ { 48.5, 12 }, { 48.5, 24 }, { 48.5, 44 }, { 48.5, 54 }, { 33.5, 68 }, { 33.5, 78.5 }, { -36, -15.4 }, { -12, -15.4 }, { 36, -15.4 }, { 52, -15.4 }, { 40, -12 } }) do
	local m = model("Bollard", cur)
	local x, z = q[1], q[2]
	B(m, CF(), x - .25, x + .25, FH, FH + 2.2, z - .25, z + .25, H.charcoal, M.Metal)
	local g = B(m, CF(), x - .22, x + .22, FH + 1.6, FH + 2.0, z - .25 - .02, z - .25, H.glowC, M.Neon)
	B(m, CF(), x - .22, x + .22, FH + 1.6, FH + 2.0, z + .25, z + .27, H.glowC, M.Neon)
	B(m, CF(), x - .3, x + .3, FH + 2.2, FH + 2.3, z - .3, z + .3, H.charcoal, M.Metal)
	if i % 4 == 1 then addLight(g, nil, 10, .5, H.glowC) end
end

-- ------------------------------------------------------------------------------------ isik anahtarlari (kapi yanlari) + salon ust duvar tablosu
room("Switches")
local function switchPlate(axis, c, dir, a, y)
	local o0, o1 = c, c + dir * .06
	if o1 < o0 then o0, o1 = o1, o0 end
	local p0, p1 = c + dir * .06, c + dir * .1
	if p1 < p0 then p0, p1 = p1, p0 end
	local m = model("LightSwitch", cur)
	if axis == "x" then
		B(m, CF(), a - .35, a + .35, y - .35, y + .35, o0, o1, H.ivory, M.Marble)
		B(m, CF(), a - .2, a + .2, y - .2, y + .2, p0, p1, H.cream, M.Marble)
	else
		B(m, CF(), o0, o1, y - .35, y + .35, a - .35, a + .35, H.ivory, M.Marble)
		B(m, CF(), p0, p1, y - .2, y + .2, a - .2, a + .2, H.cream, M.Marble)
	end
end
for _, d in ipairs(DOORS) do
	if not d.slide then
		for side = 1, 2 do
			local c = (side == 1) and d.c0 or d.c1
			local dir = (side == 1) and -1 or 1
			local function inside(a)
				local px, pz
				if d.axis == "x" then px, pz = a, c + dir * .5 else px, pz = c + dir * .5, a end
				for _, r in pairs(ROOMS) do
					if px > r[1] + .5 and px < r[2] - .5 and pz > r[3] and pz < r[4] then return true end
				end
				return false
			end
			local a = d.a1 + .25 + .7
			if not inside(a) then a = d.a0 - .25 - .7 end
			if inside(a) then switchPlate(d.axis, c, dir, a, 4.4) end
		end
	end
end


-- =====================================================================================================
-- DIS MEKAN: yalnizca dairenin bulundugu konut kulesi (alt katlar) ve cati ustu ekipmanlari
-- (araba yok; dis yuzeylerde Glass malzemesi kullanilmaz -> GlassBreak sehri kirmaz)
-- =====================================================================================================
if CONFIG.City then (function()
	local EXT = zone("Exterior")
	local GY = -170          -- asfalt ust kotu (sokak seviyesi)
	local SW = GY + .6       -- kaldirim / bina tabani ust kotu
	local seed = 20240611
	local function rnd() seed = (seed * 16807) % 2147483647; return seed / 2147483647 end

	-- cephe cercevesi: x yerel = cephe boyunca, y = dunya y, z = disa dogru (0 = govde yuzu)
	local function F(x0, x1, z0, z1, dir)
		if dir == "S" then return CFrame.fromMatrix(V(x1, 0, z0), V(-1, 0, 0), V(0, 1, 0), V(0, 0, -1)), x1 - x0 end
		if dir == "N" then return CFrame.fromMatrix(V(x0, 0, z1), V(1, 0, 0), V(0, 1, 0), V(0, 0, 1)), x1 - x0 end
		if dir == "E" then return CFrame.fromMatrix(V(x1, 0, z1), V(0, 0, -1), V(0, 1, 0), V(1, 0, 0)), z1 - z0 end
		return CFrame.fromMatrix(V(x0, 0, z0), V(0, 0, 1), V(0, 1, 0), V(-1, 0, 0)), z1 - z0
	end
	local WIN = { C.winDark, rgb(52, 64, 78), rgb(34, 44, 56), rgb(60, 70, 80) }
	local LIT = { C.winLit, rgb(214, 228, 236), rgb(240, 232, 206), rgb(196, 214, 226) }
	local function pane(par, cf, x0, x1, y0, y1, z0, z1, litP)
		if rnd() < (litP or 0) then
			return B(par, cf, x0, x1, y0, y1, z0, z1, LIT[1 + math.floor(rnd() * #LIT)], M.Neon)
		end
		return B(par, cf, x0, x1, y0, y1, z0, z1, WIN[1 + math.floor(rnd() * #WIN)], M.Metal, { ref = .18 })
	end

	-- -------------------------------------------------------------------- cephe tipleri
	-- 1) modern: kat bantlari + serit pencere + payandalar (+ balkon)
	local function modern(par, cf, L, yb, yt, o)
		local gh, fh, bt, d, pw = o.gh or 14, o.fh or 12, o.bt or 3, o.d or .6, o.pw or 1.2
		local col, mat, pc = o.col, o.mat, o.pier or o.col
		local n = math.max(1, math.floor((L - pw) / (o.bay or 6.5)))
		local ww = (L - (n + 1) * pw) / n
		local function px(j) return j * (ww + pw) end
		-- zemin kat
		local gc = o.gcol or C.slate
		B(par, cf, 0, L, yb, yb + 1, 0, d, gc, M.Granite)
		B(par, cf, 0, L, yb + 1, yb + gh - 2.5, 0, .1, WIN[1], M.Metal, { ref = .2 })
		for j = 0, n do B(par, cf, px(j), px(j) + pw, yb + 1, yb + gh - 2.5, .1, d, gc, M.Granite) end
		for j = 0, n - 1 do
			if rnd() < .55 then B(par, cf, px(j) + pw, px(j + 1), yb + 1, yb + gh - 2.5, .1, .12, LIT[2], M.Neon) end
		end
		B(par, cf, 0, L, yb + gh - 2.5, yb + gh, 0, d, gc, M.Granite)
		local nf = math.floor((yt - 2 - (yb + gh)) / fh)
		for i = 0, nf - 1 do
			local y = yb + gh + i * fh
			B(par, cf, 0, L, y, y + bt, 0, d, col, mat)
			B(par, cf, 0, L, y + bt, y + fh, 0, .1, WIN[1 + (i % 2)], M.Metal, { ref = .2 })
			for j = 0, n do B(par, cf, px(j), px(j) + pw, y + bt, y + fh, .1, d, pc, mat) end
			for j = 0, n - 1 do
				local lc = LIT[1 + math.floor(rnd() * 4)]
				local lit = rnd() < (o.lit or .16)
				if o.mull ~= false then
					local xc = px(j) + pw + ww / 2
					B(par, cf, xc - .07, xc + .07, y + bt, y + fh, .1, .26, pc, M.Metal)
					B(par, cf, px(j) + pw, xc - .07, y + bt + (fh - bt) * .7, y + bt + (fh - bt) * .7 + .1, .12, .2, pc, M.Metal)
					B(par, cf, xc + .07, px(j + 1), y + bt + (fh - bt) * .7, y + bt + (fh - bt) * .7 + .1, .12, .2, pc, M.Metal)
					if lit then
						B(par, cf, px(j) + pw, xc - .07, y + bt, y + fh, .1, .12, lc, M.Neon)
						B(par, cf, xc + .07, px(j + 1), y + bt, y + fh, .1, .12, lc, M.Neon)
					end
				elseif lit then
					B(par, cf, px(j) + pw, px(j + 1), y + bt, y + fh, .1, .12, lc, M.Neon)
				end
			end
			if o.balc and i % 2 == 1 and i < nf - 1 then
				for _, j in ipairs(o.balc) do
					if j + 2 <= n and rnd() < .85 then
						local xa, xb = px(j), px(j + 2) + pw
						local ys = y + bt
						local zf = d + 3
						B(par, cf, xa, xb, ys - .45, ys, d, zf, C.concL, M.Concrete)
						B(par, cf, xa, xb, ys - .6, ys - .45, zf - .12, zf, C.concL, M.Concrete)
						local xm = (xa + xb) / 2
						local gl, pc2 = { tr = .4, ref = .1 }, C.steel
						for _, x0 in ipairs({ xa, xm - .06, xb - .12 }) do B(par, cf, x0, x0 + .12, ys, ys + 3.2, zf - .12, zf, pc2, M.Metal) end
						B(par, cf, xa, xa + .12, ys, ys + 3.2, d, d + .12, pc2, M.Metal)
						B(par, cf, xb - .12, xb, ys, ys + 3.2, d, d + .12, pc2, M.Metal)
						B(par, cf, xa + .12, xm - .06, ys + .15, ys + 3.0, zf - .08, zf - .04, C.ice, M.Metal, gl)
						B(par, cf, xm + .06, xb - .12, ys + .15, ys + 3.0, zf - .08, zf - .04, C.ice, M.Metal, gl)
						B(par, cf, xa + .04, xa + .08, ys + .15, ys + 3.0, d + .12, zf - .12, C.ice, M.Metal, gl)
						B(par, cf, xb - .08, xb - .04, ys + .15, ys + 3.0, d + .12, zf - .12, C.ice, M.Metal, gl)
						B(par, cf, xa, xb, ys + 3.2, ys + 3.34, zf - .13, zf, pc2, M.Metal)
						B(par, cf, xa, xa + .12, ys + 3.2, ys + 3.34, d, zf - .13, pc2, M.Metal)
						B(par, cf, xb - .12, xb, ys + 3.2, ys + 3.34, d, zf - .13, pc2, M.Metal)
						local cz = d + 1.5
						if rnd() < .5 then
							local cx = xa + 1.2
							B(par, cf, cx - .55, cx + .55, ys, ys + 1.1, cz - .55, cz + .55, C.slate, M.Concrete)
							B(par, cf, cx - .7, cx + .7, ys + 1.1, ys + 2.3, cz - .7, cz + .7, C.leaf, M.LeafyGrass, { nc = true })
						end
						if rnd() < .55 then
							local cx = xa + 3.4
							B(par, cf, cx - .4, cx + .4, ys + 1.2, ys + 1.3, cz - .4, cz + .4, C.frost, M.Metal)
							B(par, cf, cx - .4, cx + .4, ys + 1.3, ys + 2.4, cz + .32, cz + .4, C.frost, M.Metal)
							for _, c in ipairs({ { -.34, -.34 }, { .28, -.34 }, { -.34, .28 }, { .28, .28 } }) do
								B(par, cf, cx + c[1], cx + c[1] + .06, ys, ys + 1.2, cz + c[2], cz + c[2] + .06, C.dark, M.Metal)
							end
							local tx = xa + 4.9
							B(par, cf, tx - .35, tx + .35, ys, ys + .08, cz - .35, cz + .35, C.dark, M.Metal)
							B(par, cf, tx - .05, tx + .05, ys + .08, ys + 1.6, cz - .05, cz + .05, C.dark, M.Metal)
							B(par, cf, tx - .6, tx + .6, ys + 1.6, ys + 1.66, cz - .6, cz + .6, C.frost, M.Marble)
						end
						if rnd() < .35 then
							B(par, cf, xb - 1.7, xb - .5, ys, ys + 1.5, d + .3, d + 1.0, C.frost, M.Metal)
							B(par, cf, xb - 1.6, xb - .6, ys + .25, ys + 1.25, d + 1.0, d + 1.03, C.dark, M.Metal)
							for q = -1, 1 do B(par, cf, xb - 1.62, xb - .58, ys + .75 + q * .25 - .02, ys + .75 + q * .25 + .02, d + 1.03, d + 1.05, C.lgray, M.Metal) end
						end
					end
				end
			end
		end
		B(par, cf, 0, L, yb + gh + nf * fh, yt, 0, d + .2, o.crown or col, mat)
	end

	-- 2) tugla: delikli pencereler, denizlik / lento, kat kornisi (+ yangin merdiveni)
	local function fireEscape(par, cf, a, W, ys, fh)
		local met = C.deep
		local hs, he = a + 1.5, a + W - 1.5
		local nst = 9
		local run = (he - hs) / nst
		local rise = fh / nst
		for i, y in ipairs(ys) do
			B(par, cf, a, a + W, y - .25, y, 0, 1.6, met, M.Diamond)
			if i == 1 then
				B(par, cf, a, a + W, y - .25, y, 1.6, 3.2, met, M.Diamond)
			else
				B(par, cf, a, hs, y - .25, y, 1.6, 3.2, met, M.Diamond)
				B(par, cf, he, a + W, y - .25, y, 1.6, 3.2, met, M.Diamond)
			end
			B(par, cf, a, a + .12, y, y + 3.1, 3.2, 3.32, met, M.Metal)
			B(par, cf, a + W - .12, a + W, y, y + 3.1, 3.2, 3.32, met, M.Metal)
			B(par, cf, a + .12, a + W - .12, y + 3, y + 3.1, 3.2, 3.32, met, M.Metal)
			B(par, cf, a + .12, a + W - .12, y + 1.5, y + 1.58, 3.2, 3.32, met, M.Metal)
			B(par, cf, a, a + .1, y + 3, y + 3.1, .6, 3.2, met, M.Metal)
			B(par, cf, a + W - .1, a + W, y + 3, y + 3.1, .6, 3.2, met, M.Metal)
			if i > 1 then
				local yU = y
				local down = (i % 2 == 0)
				for s = 1, nst - 1 do
					local t = down and s or (nst - s)
					local xc = hs + t * run
					B(par, cf, xc - run / 2, xc + run / 2, yU - s * rise - .15, yU - s * rise, 1.6, 3.2, met, M.Diamond)
				end
				local yL = ys[i - 1]
				local len = math.sqrt((he - hs) ^ 2 + (yU - yL) ^ 2) - 2
				local ang = math.atan((yU - yL) / (he - hs))
				local rot = down and ANG(0, 0, -ang) or ANG(0, 0, ang)
				BR(par, cf, (hs + he) / 2, (yU + yL) / 2, 3.36, len, .3, .08, rot, met, M.Metal)
			end
		end
		-- asagi sarkan merdiven (ilk sahanliktan)
		local y0 = ys[1]
		local lx = a + 2.2
		B(par, cf, lx, lx + .1, y0 - 7, y0 - .25, 2.4, 2.5, met, M.Metal)
		B(par, cf, lx + 1.6, lx + 1.7, y0 - 7, y0 - .25, 2.4, 2.5, met, M.Metal)
		for r = 1, 6 do B(par, cf, lx + .1, lx + 1.6, y0 - 7 + r * .95, y0 - 7 + r * .95 + .08, 2.4, 2.5, met, M.Metal) end
	end

	local function brick(par, cf, L, yb, yt, o)
		local gh, fh = o.gh or 14, o.fh or 12
		local st = o.stone or C.frost
		B(par, cf, 0, L, yb, yb + .6, 0, .3, C.slate, M.Granite)
		pane(par, cf, 1, L - 1, yb + .6, yb + gh - 3, 0, .15, .6)
		B(par, cf, 0, L, yb + gh - 3, yb + gh - 1.8, 0, .4, st, M.Limestone)
		B(par, cf, 0, 1, yb + .6, yb + gh - 3, 0, .3, C.slate, M.Granite)
		B(par, cf, L - 1, L, yb + .6, yb + gh - 3, 0, .3, C.slate, M.Granite)
		if not o.simple then
			local nm = math.floor((L - 2) / 4.5)
			for q = 1, nm - 1 do
				local x = 1 + q * (L - 2) / nm
				B(par, cf, x - .1, x + .1, yb + .6, yb + gh - 3, .15, .32, C.deep, M.Metal)
			end
		end
		local nf = math.floor((yt - 2.4 - (yb + gh)) / fh)
		local n = math.max(1, math.floor(L / (o.bay or 6.5)))
		local sp = L / n
		local ww, wh = o.ww or 3, fh - 5
		local fe = o.fire
		local ys = {}
		local function feBay(j) return fe and (j == fe or j == fe + 1) end
		-- tente (duz renk seritli, yazisiz)
		if o.awn ~= false and not o.simple then
			local AW = { { C.navyP, C.frost }, { rgb(46, 80, 66), C.frost }, { rgb(120, 50, 56), C.ice }, { C.slate, C.paleBlue } }
			local pal = AW[1 + math.floor(rnd() * #AW)]
			local ya = yb + gh - 2.9
			local th = math.atan(1.2 / 3)
			local sl = math.sqrt(9 + 1.44)
			for j = 0, n - 1 do
				if not feBay(j) and not feBay(j - 1) and (j % 2 == 0) then
					local x0, x1 = j * sp + .3, (j + 1) * sp - .3
					local ns = 6
					local wsx = (x1 - x0) / ns
					for q = 0, ns - 1 do
						BR(par, cf, x0 + (q + .5) * wsx, ya - .6, .42 + 1.5, wsx, .08, sl, ANG(th, 0, 0), (q % 2 == 0) and pal[1] or pal[2], M.Fabric)
					end
					B(par, cf, x0, x1, ya - 1.85, ya - 1.3, 3.36, 3.44, pal[1], M.Fabric)
				end
			end
		end
		for i = 0, nf - 1 do
			local y = yb + gh + i * fh
			ys[#ys + 1] = y
			B(par, cf, 0, L, y, y + .45, 0, .25, st, M.Limestone)
			for j = 0, n - 1 do
				local cx = (j + .5) * sp
				pane(par, cf, cx - ww / 2, cx + ww / 2, y + 2.6, y + 2.6 + wh, 0, .12, o.lit or .2)
				B(par, cf, cx - ww / 2 - .3, cx + ww / 2 + .3, y + 2.25, y + 2.6, 0, .45, st, M.Limestone)
				B(par, cf, cx - ww / 2 - .25, cx + ww / 2 + .25, y + 2.6 + wh, y + 3.2 + wh, 0, .22, st, M.Limestone)
				-- kayit kayitlari (dikey + yatay)
				if not o.simple then B(par, cf, cx - .05, cx + .05, y + 2.6, y + 2.6 + wh, .12, .18, st, M.Wood)
				B(par, cf, cx - ww / 2, cx + ww / 2, y + 2.6 + wh * .55, y + 2.6 + wh * .55 + .1, .18, .24, st, M.Wood) end
				-- pencere tipi klima (rastgele)
				if o.winAC ~= false and not o.simple and not feBay(j) and rnd() < .13 then
					B(par, cf, cx - .6, cx + .6, y + 2.6, y + 3.5, .24, 1.45, C.frost, M.Metal)
					for q = 0, 3 do B(par, cf, cx - .5, cx + .5, y + 2.72 + q * .18, y + 2.8 + q * .18, 1.45, 1.48, C.lgray, M.Metal) end
					B(par, cf, cx - .55, cx - .45, y + 1.7, y + 2.25, 0, 1.2, C.deep, M.Metal)
					B(par, cf, cx + .45, cx + .55, y + 1.7, y + 2.25, 0, 1.2, C.deep, M.Metal)
				end
			end
		end
		B(par, cf, 0, L, yt - 2.2, yt - 1.4, 0, .3, st, M.Limestone)
		B(par, cf, 0, L, yt - 1.4, yt, 0, .8, st, M.Limestone)
		if not o.simple then
			local nd = math.floor((L - 1) / 1.3)
			for q = 0, nd - 1 do
				local x = .65 + q * (L - 1) / nd
				B(par, cf, x, x + .45, yt - 1.75, yt - 1.4, .3, .62, st, M.Limestone)
			end
		end
		if fe and n >= fe + 2 then
			local a = fe * sp + .5
			fireEscape(par, cf, a, 2 * sp - 1, ys, fh)
		end
	end

	-- 3) giydirme cephe: dikey kanatlar + kat cizgileri
	local function curtain(par, cf, L, yb, yt, o)
		local gh, fh = o.gh or 14, o.fh or 12
		local fc = o.fin or C.chrome
		B(par, cf, 0, L, yb, yb + .5, 0, .6, C.slate, M.Granite)
		B(par, cf, 0, L, yb + .5, yb + gh - 1, 0, .08, LIT[2], M.Neon)
		B(par, cf, 0, L, yb + gh - 1, yb + gh, 0, .6, fc, M.Metal)
		local ytop = yt - 1.5
		local n = math.max(1, math.floor(L / (o.sp or 5)))
		local sp = (L - .35) / n
		for j = 0, n do B(par, cf, j * sp, j * sp + .35, yb + gh, ytop, 0, .45, fc, M.Metal) end
		local nf = math.floor((ytop - (yb + gh)) / fh)
		for i = 1, nf do
			local y = yb + gh + i * fh
			if y < ytop - .3 then B(par, cf, 0, L, y - .15, y + .15, .45, .55, fc, M.Metal) end
		end
		for i = 0, nf - 1 do
			local y = yb + gh + i * fh
			for j = 0, n - 1 do
				if rnd() < (o.lit or .14) then
					B(par, cf, j * sp + .35, (j + 1) * sp, y + .2, math.min(y + fh - .2, ytop), 0, .03, LIT[1 + math.floor(rnd() * 4)], M.Neon)
				end
			end
		end
		B(par, cf, 0, L, ytop, yt, 0, .6, fc, M.Metal)
	end

	-- 4) yan / arka cephe: bant + serit cam
	local function plain(par, cf, L, yb, yt, o)
		local gh, fh = o.gh or 14, o.fh or 12
		local nf = math.floor((yt - 2 - (yb + gh)) / fh)
		for i = 0, nf - 1 do
			local y = yb + gh + i * fh
			B(par, cf, 0, L, y + 3, y + fh - 1, 0, .1, WIN[1 + (i % 3)], M.Metal, { ref = .15 })
			local nb = math.floor(L / 7)
			if nb >= 1 then
				for _ = 1, 2 do
					if rnd() < (o.lit or .5) then
						local j = math.floor(rnd() * nb)
						B(par, cf, j * 7 + .5, j * 7 + 6.5, y + 3, y + fh - 1, .1, .12, LIT[1 + math.floor(rnd() * 4)], M.Neon)
						break
					end
				end
			end
		end
	end

	-- -------------------------------------------------------------------- cati elemanlari
	local function waterTank(par, x, z, y, r)
		local m = model("WaterTank", par)
		local cf = CF(x, y, z)
		local h, lg, stl = 3.8, r * .75, C.deep
		local wood, woodD = rgb(104, 76, 56), rgb(78, 56, 42)
		for _, sg in ipairs({ { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }) do
			local lx, lz = sg[1] * lg, sg[2] * lg
			B(m, cf, lx - .4, lx + .4, 0, .08, lz - .4, lz + .4, stl, M.Metal)
			B(m, cf, lx - .25, lx + .25, .08, h, lz - .25, lz + .25, stl, M.Metal)
		end
		for _, sz in ipairs({ -1, 1 }) do
			B(m, cf, -lg + .25, lg - .25, h * .45, h * .45 + .2, sz * lg - .08, sz * lg + .08, stl, M.Metal)
			B(m, cf, sz * lg - .08, sz * lg + .08, h * .45, h * .45 + .2, -lg + .25, lg - .25, stl, M.Metal)
			local y0, y1 = .3, h * .45 - .1
			local L = math.sqrt((2 * lg) ^ 2 + (y1 - y0) ^ 2)
			BR(m, cf, 0, (y0 + y1) / 2, sz * (lg + .28), L, .15, .06, ANG(0, 0, sz * math.atan((y1 - y0) / (2 * lg))), stl, M.Metal)
			B(m, cf, -r - .3, r + .3, h, h + .3, sz * lg - .2, sz * lg + .2, stl, M.Metal)
		end
		for _, f in ipairs({ -.6, -.2, .2, .6 }) do B(m, cf, f * r - .1, f * r + .1, h + .3, h + .45, -r - .3, r + .3, stl, M.Metal) end
		local yb, th = h + .45, 6
		local n, ri, t = 20, r - .14, .14
		local half = ri * math.tan(PI / n) * .96
		for i = 0, n - 1 do
			local a = i * 2 * PI / n
			BR(m, cf, math.sin(a) * (ri + t / 2), yb + th / 2, math.cos(a) * (ri + t / 2), half * 2, th, t, ANG(0, a, 0), (i % 3 == 0) and woodD or wood, M.Wood)
		end
		CY(m, cf, "y", 0, yb, 0, th, 2 * ri - .14, woodD, M.Wood)
		local Rh = r + .06
		local hh = Rh * math.tan(PI / 12) * .96
		for _, hy in ipairs({ 1.0, 3.0, 5.0 }) do
			for i = 0, 11 do
				local a = i * PI / 6 + .13
				BR(m, cf, math.sin(a) * (Rh + .03), yb + hy, math.cos(a) * (Rh + .03), hh * 2, .12, .06, ANG(0, a, 0), stl, M.Metal)
			end
		end
		local yy = yb + th
		CY(m, cf, "y", 0, yy, 0, .2, 2 * r + .5, woodD, M.Wood); yy = yy + .2
		for _, c in ipairs({ { .35, 1.7 }, { .35, 1.2 }, { .35, .7 }, { .3, .3 } }) do
			CY(m, cf, "y", 0, yy, 0, c[1], c[2] * r, stl, M.Metal); yy = yy + c[1]
		end
		BALL(m, cf, 0, yy + .15, 0, .3, stl, M.Metal)
		CY(m, cf, "y", 0, 0, 0, yb, .5, C.steel, M.Metal)
		CY(m, cf, "y", r + .45, 0, 0, yb + 5.4, .2, C.steel, M.Metal)
		B(m, cf, r, r + .35, yb + 5.3, yb + 5.42, -.06, .06, C.steel, M.Metal)
		local lz = r + .3
		B(m, cf, -.6, -.5, 0, yb + th + .9, lz, lz + .1, stl, M.Metal)
		B(m, cf, .5, .6, 0, yb + th + .9, lz, lz + .1, stl, M.Metal)
		for k2 = 1, math.floor((yb + th + .6) / .9) do
			B(m, cf, -.5, .5, k2 * .9, k2 * .9 + .07, lz, lz + .1, stl, M.Metal)
		end
		return m
	end
	local function acUnit(par, x, z, y, yaw)
		local m = model("RoofAC", par)
		local cf = CF(x, y, z) * ANG(0, RAD(yaw or 0), 0)
		B(m, cf, -1.6, 1.6, 0, .3, -1.2, -1, C.deep, M.Metal)
		B(m, cf, -1.6, 1.6, 0, .3, 1, 1.2, C.deep, M.Metal)
		B(m, cf, -1.6, 1.6, .3, 2.6, -1.2, 1.2, C.frost, M.Metal)
		for _, fx in ipairs({ -.75, .75 }) do
			B(m, cf, fx - .72, fx + .72, 2.6, 2.7, -.72, .72, C.dark, M.Metal)
			B(m, cf, fx - .18, fx + .18, 2.73, 2.85, -.18, .18, C.steel, M.Metal)
			for _, zz in ipairs({ -.55, -.3, .3, .55 }) do B(m, cf, fx - .7, fx + .7, 2.7, 2.73, zz - .02, zz + .02, C.dark, M.Metal) end
		end
		B(m, cf, -1.6, 1.6, .6, 2.2, -1.3, -1.2, C.coolGray, M.Metal)
		for q = 0, 5 do B(m, cf, 1.6, 1.64, .6 + q * .28, .72 + q * .28, -1.0, 1.0, C.coolGray, M.Metal) end
		B(m, cf, -2.0, -1.6, .89, 1.11, .49, .71, C.dark, M.Rubber)
		B(m, cf, -2.22, -2.0, 0, 1.11, .49, .71, C.dark, M.Rubber)
		return m
	end
	local function stairHouse(par, x, z, y, yaw, col)
		local m = model("RoofAccess", par)
		local cf = CF(x, y, z) * ANG(0, RAD(yaw or 0), 0)
		B(m, cf, -3, 3, 0, 9, -2.5, 2.5, col, M.Concrete)
		B(m, cf, -3.3, 3.3, 9, 9.5, -2.8, 2.8, C.slate, M.Concrete)
		B(m, cf, -1.2, 1.2, 0, 7, -2.65, -2.5, C.steel, M.Metal)
		B(m, cf, .7, .95, 3.3, 3.45, -2.75, -2.65, C.chrome, M.Metal)
		CY(m, cf, "y", 1.8, 9.5, 1.4, 1.8, .45, C.chrome, M.Metal)
		CY(m, cf, "y", 1.8, 11.3, 1.4, .2, .8, C.chrome, M.Metal)
		B(m, cf, -.35, .35, 7.4, 7.7, -2.7, -2.5, C.dark, M.Metal)
		B(m, cf, -.28, .28, 7.32, 7.4, -2.66, -2.54, LIT[3], M.Neon)
		for q = 0, 4 do B(m, cf, 3.0, 3.06, 4.5 + q * .35, 4.62 + q * .35, -1.2, 1.2, C.slate, M.Metal) end
		B(m, cf, -1.5, 1.5, 0, .25, -3.6, -2.65, C.concL, M.Concrete)
		return m
	end
	local function antenna(par, x, z, y, h)
		local m = model("Antenna", par)
		local cf = CF(x, y, z)
		B(m, cf, -.8, .8, 0, .4, -.8, .8, C.deep, M.Metal)
		B(m, cf, -.25, .25, .4, .4 + h * .6, -.25, .25, C.alu, M.Metal)
		B(m, cf, -.12, .12, .4 + h * .6, .4 + h, -.12, .12, C.alu, M.Metal)
		B(m, cf, -.3, .3, .4 + h, .4 + h + .6, -.3, .3, C.red, M.Neon)
		B(m, cf, .25, 1.4, .4 + h * .45, .4 + h * .45 + .2, -.06, .06, C.alu, M.Metal)
		B(m, cf, 1.4, 1.5, .4 + h * .45 - .5, .4 + h * .45 + .7, -.6, .6, C.frost, M.Metal)
		return m
	end
	local function aviation(par, x, z, y)
		BALL(par, CF(), x, y + .32, z, .6, C.red, M.Neon)
		B(par, CF(), x - .3, x + .3, y, y + .02, z - .3, z + .3, C.deep, M.Metal)
	end
	-- duz renk alanlarindan reklam panosu (yazi / sembol yok)
	local ADS = {
		{ rgb(96, 140, 176), rgb(222, 226, 228), rgb(232, 156, 112) },
		{ rgb(70, 96, 92), rgb(214, 196, 150), rgb(236, 236, 230) },
		{ rgb(120, 112, 150), rgb(236, 210, 190), rgb(70, 74, 96) },
		{ rgb(186, 202, 210), rgb(54, 72, 98), rgb(214, 120, 104) },
		{ rgb(220, 222, 214), rgb(102, 150, 130), rgb(46, 54, 62) },
	}
	local function mix(a, b, t) return Color3.new(a.R + (b.R - a.R) * t, a.G + (b.G - a.G) * t, a.B + (b.B - a.B) * t) end
	local function adFace(m, cf, w, h, z0, pal)
		B(m, cf, -w / 2, w / 2, 0, h, z0, z0 + .2, pal[1], M.Fabric)
		local z1a, z1b, z2a, z2b = z0 - .05, z0, z0 - .1, z0 - .05
		local st = math.floor(rnd() * 4)
		if st == 0 then
			-- gun batimi manzarasi: renk gecisli gokyuzu, gunes, tepeler
			for q = 0, 2 do
				B(m, cf, -w / 2, w / 2, h * (.55 + q * .15), h * (.7 + q * .15), z1a, z1b, mix(pal[1], pal[3], .25 + q * .25), M.Fabric)
			end
			CY(m, cf, "z", w * .22, h * .64, z2a, .05, h * .42, pal[3], M.Fabric)
			TRI(m, cf, -w * .25, 0, -w * .25, h * .5, z1a, z1b, pal[2], M.Fabric)
			TRI(m, cf, -w * .25, 0, w * .25, h * .5, z1a, z1b, pal[2], M.Fabric)
			TRI(m, cf, w * .25, 0, -w * .25, h * .36, z1a, z1b, mix(pal[2], pal[1], .4), M.Fabric)
			TRI(m, cf, w * .25, 0, w * .25, h * .36, z1a, z1b, mix(pal[2], pal[1], .4), M.Fabric)
		elseif st == 1 then
			-- urun silueti (sise) + daire + serit
			for q = 0, 3 do
				B(m, cf, -w / 2 + q * w / 4, -w / 2 + (q + 1) * w / 4, 0, h, z1a, z1b, mix(pal[1], pal[2], q * .12), M.Fabric)
			end
			CY(m, cf, "z", w * .28, h * .52, z2a, .05, h * .6, mix(pal[3], pal[1], .2), M.Fabric)
			B(m, cf, -w * .1, w * .1, h * .12, h * .66, z2a, z2b, pal[3], M.Fabric)
			B(m, cf, -w * .065, w * .065, h * .66, h * .74, z2a, z2b, pal[3], M.Fabric)
			B(m, cf, -w * .03, w * .03, h * .74, h * .86, z2a, z2b, pal[3], M.Fabric)
			B(m, cf, -w * .04, w * .04, h * .86, h * .93, z2a, z2b, C.deep, M.Fabric)
			B(m, cf, -w * .46, -w * .2, h * .18, h * .3, z2a, z2b, pal[3], M.Fabric)
			B(m, cf, -w * .46, -w * .28, h * .36, h * .44, z2a, z2b, mix(pal[3], pal[1], .5), M.Fabric)
		elseif st == 2 then
			for q = 0, 2 do
				local a0, a1 = -w / 2 + w * (.06 + q * .31), -w / 2 + w * (.32 + q * .31)
				B(m, cf, a0, a1, h * .1, h * .9, z1a, z1b, (q == 1) and pal[3] or pal[2], M.Fabric)
				CY(m, cf, "z", (a0 + a1) / 2, h * .55, z2a, .05, math.min(a1 - a0, h * .8) * .6, (q == 1) and pal[2] or pal[3], M.Fabric)
			end
		else
			-- basamakli renk bloklari
			for q = 0, 5 do
				local a0 = -w / 2 + w * (.06 + q * .15)
				B(m, cf, a0, a0 + w * .12, h * .1, h * (.25 + q * .11), z1a, z1b, mix(pal[2], pal[3], q / 5), M.Fabric)
			end
			B(m, cf, -w / 2, w / 2, h * .88, h, z1a, z1b, pal[3], M.Fabric)
		end
	end
	local function roofBillboard(par, x, z, y, yaw, w, h)
		local m = model("Billboard", par)
		local cf = CF(x, y, z) * ANG(0, RAD(yaw), 0)
		local lift = 5
		local pal = ADS[1 + math.floor(rnd() * #ADS)]
		for _, px in ipairs({ -w / 2 + 1, -.25, w / 2 - 1.5 }) do
			local x0 = (px == -.25) and -.25 or px
			B(m, cf, x0, x0 + .5, .06, lift - .3, .3, .8, C.deep, M.Metal)
			B(m, cf, x0, x0 + .5, .06, lift + h, .8, 1.3, C.deep, M.Metal)
		end
		B(m, cf, -w / 2 + 1.5, -.25, lift * .5, lift * .5 + .3, .8, 1.3, C.deep, M.Metal)
		B(m, cf, .25, w / 2 - 1.5, lift * .5, lift * .5 + .3, .8, 1.3, C.deep, M.Metal)
		for _, br in ipairs({ { -w / 2 + 1.25, 0 }, { 0, w / 2 - 1.25 } }) do
			local x0, x1, y0, y1 = br[1], br[2], .4, lift + h * .6
			local L = math.sqrt((x1 - x0) ^ 2 + (y1 - y0) ^ 2)
			BR(m, cf, (x0 + x1) / 2, (y0 + y1) / 2, 1.33, L, .2, .06, ANG(0, 0, math.atan((y1 - y0) / (x1 - x0))), C.deep, M.Metal)
		end
		for _, px in ipairs({ -w / 2 + 1.25, 0, w / 2 - 1.25 }) do B(m, cf, px - .5, px + .5, 0, .06, .2, 1.4, C.dark, M.Metal) end
		local fcf = cf * CF(0, lift, 0)
		B(m, fcf, -w / 2 - .3, w / 2 + .3, -.3, 0, -.2, .8, C.steel, M.Metal)
		B(m, fcf, -w / 2 - .3, w / 2 + .3, h, h + .3, -.2, .8, C.steel, M.Metal)
		B(m, fcf, -w / 2 - .3, -w / 2, 0, h, -.2, .8, C.steel, M.Metal)
		B(m, fcf, w / 2, w / 2 + .3, 0, h, -.2, .8, C.steel, M.Metal)
		B(m, fcf, -w / 2, w / 2, 0, h, .2, .8, C.deep, M.Metal)
		adFace(m, fcf, w, h, 0, pal)
		-- servis yolu + aydinlatma kollari
		B(m, fcf, -w / 2, w / 2, -.5, -.3, -2.4, -.2, C.deep, M.Diamond)
		local rx = { -w / 2 }
		for i = 0, 3 do rx[#rx + 1] = -w / 2 + w * (i + .5) / 4 end
		rx[#rx + 1] = w / 2
		for i = 1, #rx - 1 do
			local a0 = (i == 1) and rx[i] or (rx[i] + .06)
			local a1 = (i == #rx - 1) and rx[i + 1] or (rx[i + 1] - .06)
			B(m, fcf, a0, a1, .95, 1.03, -2.4, -2.3, C.deep, M.Metal)
		end
		for i = 0, 3 do
			local lx = -w / 2 + w * (i + .5) / 4
			B(m, fcf, lx - .06, lx + .06, -.3, 1.6, -2.4, -2.3, C.deep, M.Metal)
			B(m, fcf, lx - .06, lx + .06, 1.6, 1.72, -2.4, -1.2, C.deep, M.Metal)
			B(m, fcf, lx - .35, lx + .35, 1.72, 2, -1.6, -1.0, C.dark, M.Metal)
			B(m, fcf, lx - .3, lx + .3, 2, 2.06, -1.55, -1.05, LIT[2], M.Neon)
		end
		return m
	end
	local function wallBillboard(par, cf, cx, y0, w, h)
		local m = model("WallAd", par)
		local pal = ADS[1 + math.floor(rnd() * #ADS)]
		local fcf = cf * CF(cx, y0, 0) * ANG(0, PI, 0)
		-- fcf: -z disa dogru (gorunen yuz -z'de); govde z 0 .. -1
		B(m, fcf, -w / 2 - .3, w / 2 + .3, -.3, h + .3, -.72, -.12, C.steel, M.Metal)
		adFace(m, fcf, w, h, -.92, pal)
		for i = 0, 2 do
			local lx = -w / 2 + w * (i + .5) / 3
			B(m, fcf, lx - .08, lx + .08, h + .3, h + .46, -2.2, -.12, C.deep, M.Metal)
			B(m, fcf, lx - .3, lx + .3, h - .1, h + .3, -2.3, -1.7, C.dark, M.Metal)
			B(m, fcf, lx - .26, lx + .26, h - .16, h - .1, -2.26, -1.74, LIT[2], M.Neon)
		end
		return m
	end

	-- -------------------------------------------------------------------- bina
	local function parapet(par, b, top, col)
		local x0, x1, z0, z1 = b[1], b[2], b[3], b[4]
		B(par, CF(), x0, x1, top, top + 2.5, z0, z0 + .8, col, M.Concrete)
		B(par, CF(), x0, x1, top, top + 2.5, z1 - .8, z1, col, M.Concrete)
		B(par, CF(), x0, x0 + .8, top, top + 2.5, z0 + .8, z1 - .8, col, M.Concrete)
		B(par, CF(), x1 - .8, x1, top, top + 2.5, z0 + .8, z1 - .8, col, M.Concrete)
	end
	local STY = { modern = modern, brick = brick, curtain = curtain, plain = plain }
	-- cati ek detaylari: dolu alanlar listesi (dunya xz dikdortgenleri) ile cakismadan yerlestirilir
	local function rectFree(occ, x0, x1, z0, z1)
		for _, r in ipairs(occ) do
			if x1 > r[1] - .5 and x0 < r[2] + .5 and z1 > r[3] - .5 and z0 < r[4] + .5 then return false end
		end
		return true
	end
	local function place(occ, b, w, d, tries)
		local ix0, ix1, iz0, iz1 = b[1] + 1.6, b[2] - 1.6, b[3] + 1.6, b[4] - 1.6
		for _ = 1, tries or 25 do
			local x = ix0 + w / 2 + rnd() * math.max(0, ix1 - ix0 - w)
			local z = iz0 + d / 2 + rnd() * math.max(0, iz1 - iz0 - d)
			if x + w / 2 <= ix1 and z + d / 2 <= iz1 and rectFree(occ, x - w / 2, x + w / 2, z - d / 2, z + d / 2) then
				table.insert(occ, { x - w / 2, x + w / 2, z - d / 2, z + d / 2 })
				return x, z
			end
		end
	end
	local function skylight(m, x, z, y, w, d)
		B(m, CF(), x - w / 2, x + w / 2, y, y + .5, z - d / 2, z - d / 2 + .25, C.lgray, M.Metal)
		B(m, CF(), x - w / 2, x + w / 2, y, y + .5, z + d / 2 - .25, z + d / 2, C.lgray, M.Metal)
		B(m, CF(), x - w / 2, x - w / 2 + .25, y, y + .5, z - d / 2 + .25, z + d / 2 - .25, C.lgray, M.Metal)
		B(m, CF(), x + w / 2 - .25, x + w / 2, y, y + .5, z - d / 2 + .25, z + d / 2 - .25, C.lgray, M.Metal)
		B(m, CF(), x - w / 2 + .25, x + w / 2 - .25, y, y + .35, z - d / 2 + .25, z + d / 2 - .25, rgb(60, 78, 92), M.Metal, { ref = .3 })
		for q = 1, 2 do
			local xx = x - w / 2 + q * w / 3
			B(m, CF(), xx - .06, xx + .06, y + .35, y + .45, z - d / 2 + .25, z + d / 2 - .25, C.lgray, M.Metal)
		end
	end
	local function vent(m, x, z, y)
		B(m, CF(), x - .18, x + .18, y, y + 1.4, z - .18, z + .18, C.steel, M.Metal)
		B(m, CF(), x - .35, x + .35, y + 1.4, y + 1.52, z - .35, z + .35, C.steel, M.Metal)
		B(m, CF(), x - .2, x + .2, y + 1.52, y + 1.62, z - .2, z + .2, C.steel, M.Metal)
	end
	local function duct(m, x, z, y, len, alongX)
		local a0, a1 = -len / 2, len / 2
		for q = 0, 2 do
			local p = a0 + .6 + q * (len - 1.2) / 2
			if alongX then B(m, CF(), x + p - .2, x + p + .2, y, y + .6, z - .6, z + .6, C.deep, M.Metal)
			else B(m, CF(), x - .6, x + .6, y, y + .6, z + p - .2, z + p + .2, C.deep, M.Metal) end
		end
		if alongX then B(m, CF(), x + a0, x + a1, y + .6, y + 1.8, z - .7, z + .7, C.ice, M.Metal)
		else B(m, CF(), x - .7, x + .7, y + .6, y + 1.8, z + a0, z + a1, C.ice, M.Metal) end
	end
	local function dish(m, x, z, y)
		B(m, CF(), x - .5, x + .5, y, y + .2, z - .5, z + .5, C.deep, M.Metal)
		CY(m, CF(), "y", x, y + .2, z, 1.6, .15, C.alu, M.Metal)
		local f = CF(x, y + 1.8 + .74, z) * ANG(0, rnd() * 6.28, 0) * ANG(RAD(-30), 0, 0)
		mk(V(.12, 1.5, 1.5), f * ANG(0, PI / 2, 0), C.frost, M.Metal, { shape = "Cyl" }, m)
	end
	local function gravel(m, x, z, y, w, d)
		B(m, CF(), x - w / 2, x + w / 2, y, y + .06, z - d / 2, z + d / 2, ({ C.coolGray, C.mist, C.concL })[1 + math.floor(rnd() * 3)], M.Pebble)
	end
	local function solar(m, x, z, y, nrow)
		for r = 0, nrow - 1 do
			local zz = z - nrow * 1.6 + r * 3.2 + 1.6
			B(m, CF(), x - 3, x - 2.8, y, y + .7, zz - .1, zz + .1, C.deep, M.Metal)
			B(m, CF(), x + 2.8, x + 3, y, y + .7, zz - .1, zz + .1, C.deep, M.Metal)
			B(m, CF(), x - 3, x - 2.8, y, y + 1.29, zz + 1.0, zz + 1.2, C.deep, M.Metal)
			B(m, CF(), x + 2.8, x + 3, y, y + 1.29, zz + 1.0, zz + 1.2, C.deep, M.Metal)
			BR(m, CF(), x, y + 1.1, zz + .55, 6.4, .08, 1.9, ANG(RAD(-28), 0, 0), rgb(30, 44, 72), M.Metal, { ref = .25 })
		end
	end
	local function building(b)
		local m = model(b.name or "Building", EXT)
		local top = GY + b.h
		B(m, CF(), b[1], b[2], SW, top, b[3], b[4], b.col, b.mat)
		for _, dir in ipairs({ "N", "S", "E", "W" }) do
			local sty = (b.faces or {})[dir]
			if sty then
			local cf, L = F(b[1], b[2], b[3], b[4], dir)
			local o = {}
			for k2, v in pairs(b) do o[k2] = v end
			if type(sty) == "table" then
				for k2, v in pairs(sty) do o[k2] = v end
				sty = sty.s
			end
			STY[sty](m, cf, L, SW, top, o)
			end
		end
		if b.parapet ~= false then parapet(m, b, top, b.pcol or C.concL) end
		local cx, cz = (b[1] + b[2]) / 2, (b[3] + b[4]) / 2
		local occ = {}
		local function res(x, z, hw, hd, yaw)
			if yaw and math.abs(math.sin(RAD(yaw))) > .5 then hw, hd = hd, hw end
			table.insert(occ, { x - hw, x + hw, z - hd, z + hd })
		end
		for _, it in ipairs(b.roof or {}) do
			local x, z = cx + it[2], cz + it[3]
			if it[1] == "tank" then res(x, z, (it[4] or 2.6) + .5, (it[4] or 2.6) + .6)
			elseif it[1] == "ac" then res(x, z, 1.7, 1.4, it[4])
			elseif it[1] == "stair" then res(x, z, 3.4, 3.0, it[4])
			elseif it[1] == "ant" then res(x, z, 1.6, 1.6)
			elseif it[1] == "ad" then res(x, z, (it[5] or 26) / 2 + .5, 2.6, it[4]) end
		end
		for _, it in ipairs(b.roof or {}) do
			local x, z = cx + it[2], cz + it[3]
			if it[1] == "tank" then waterTank(m, x, z, top, it[4] or 2.6)
			elseif it[1] == "ac" then acUnit(m, x, z, top, it[4])
			elseif it[1] == "stair" then stairHouse(m, x, z, top, it[4], b.pcol or C.concL)
			elseif it[1] == "ant" then antenna(m, x, z, top, it[4] or 14)
			elseif it[1] == "ad" then roofBillboard(m, x, z, top, it[4], it[5] or 26, it[6] or 10)
			end
		end
		if b.extras then
			local y = top
			for _ = 1, b.extras.sky or 0 do
				local w, d = 4 + rnd() * 3, 3 + rnd() * 2
				local x, z = place(occ, b, w, d)
				if x then skylight(m, x, z, y, w, d) end
			end
			for _ = 1, b.extras.vent or 0 do
				local x, z = place(occ, b, .8, .8)
				if x then vent(m, x, z, y) end
			end
			for _ = 1, b.extras.duct or 0 do
				local ax = rnd() < .5
				local len = 7 + rnd() * 6
				local x, z = place(occ, b, ax and len or 1.5, ax and 1.5 or len)
				if x then duct(m, x, z, y, len, ax) end
			end
			for _ = 1, b.extras.dish or 0 do
				local x, z = place(occ, b, 2.2, 2.2)
				if x then dish(m, x, z, y) end
			end
			if b.extras.solar then
				local nr = b.extras.solar
				local x, z = place(occ, b, 6.6, nr * 3.2 + .4)
				if x then solar(m, x, z, y, nr) end
			end
			for _ = 1, b.extras.gravel or 0 do
				local w, d = 3 + rnd() * 5, 3 + rnd() * 5
				local x, z = place(occ, b, w, d)
				if x then gravel(m, x, z, y, w, d) end
			end
		end
		if b.avi then
			local ab = (b.parapet == false) and (top + 1.2) or (top + 2.5)
			for _, s in ipairs({ { 1, 3 }, { 1, 4 }, { 2, 3 }, { 2, 4 } }) do
				local x = b[s[1]] + ((s[1] == 1) and .4 or -.4)
				local z = b[s[2]] + ((s[2] == 3) and .4 or -.4)
				aviation(m, x, z, ab)
			end
		end
		if b.wallAd then
			local wa = b.wallAd
			local cf, L = F(b[1], b[2], b[3], b[4], wa[1])
			wallBillboard(m, cf, L * (wa[2] or .5), top - (wa[3] or 30), wa[4] or 24, wa[5] or 14)
		end
		return m
	end

	-- -------------------------------------------------------------------- 1) konut kulesi: iki blok (A bati, B dogu)
	do
		local T = model("ResidenceTower", EXT)
		local yb, yt = SW, -1.2
		local nfl = 13
		local gh = 16.2
		local fh = (yt - yb - gh - 2) / nfl
		local o = { gh = gh, fh = fh, bt = 2.6, d = .6, pw = 1.2, bay = 7.0, col = EXTC, mat = M.Limestone, pier = rgb(236, 230, 220),
			gcol = rgb(70, 68, 66), lit = .3, mull = true, balc = { 1, 4, 7, 10 } }
		-- govdeler (cephe derinligi kadar iceride)
		B(T, CF(), -48.4, -13, yb, yt, -19.4, 76.4, EXTC, M.Limestone, { name = "TowerCoreA" })
		B(T, CF(), -13, 62.4, yb, yt, -19.4, 90.4, EXTC, M.Limestone, { name = "TowerCoreB" })
		-- acik yuzler: { x0, x1, z0, z1, yon }
		local faces = {
			{ -49, 63, -19.4, 90.4, "S" },                  -- guney (iki blok birlikte)
			{ -48.4, 62.4, -19.4, 90.4, "E" },
			{ -13, 63, -19.4, 90.4, "N" },                   -- B kuzey
			{ -49, -13.8, -19.4, 76.4, "N" },                -- A kuzey (ic kosede B bati cephesine kadar)
			{ -48.4, -13, -19.4, 76.4, "W" },                -- A bati
			{ -13, 62.4, 76.4, 90.4, "W" },                  -- B bati (A'nin kuzeyinde kalan kisim)
		}
		for _, f in ipairs(faces) do
			local cf, L = F(f[1], f[2], f[3], f[4], f[5])
			local oo = {}
			for k2, v in pairs(o) do oo[k2] = v end
			if f[5] == "E" or f[5] == "W" then oo.balc = (L > 40) and { 2, 6, 10 } or nil end
			if L < 20 then oo.balc = nil end
			modern(T, cf, L, yb, yt, oo)
		end
		local cf = F(-49, 63, -19.4, 90.4, "S")
		B(T, cf, 40, 70, yb + 12, yb + 12.8, .6, 9, C.steel, M.Metal)
		B(T, cf, 40, 70, yb + 11.9, yb + 12, 1.2, 8.4, LIT[2], M.Neon)
		B(T, cf, 40, 70, yb + 12.8, yb + 13.3, 8.6, 9, C.chrome, M.Metal)
		for _, x in ipairs({ 41.5, 68 }) do B(T, cf, x - .3, x + .3, yb, yb + 11.9, 8, 8.6, C.chrome, M.Metal) end
	end
	-- -------------------------------------------------------------------- 2) cati ustu ekipmanlari (cikilamayan catilarda)
	do
		local RM = model("PenthouseRoof", EXT)
		local yA = WH + 1.2
		acUnit(RM, 6, 46, yA, 0)
		acUnit(RM, 30, 18, yA, 90)
		acUnit(RM, 0, 80, yA, 0)
		vent(RM, 16, 60, yA)
		vent(RM, 26, 4, yA)
		vent(RM, 20, -6, yA)
		solar(RM, 14, 76, yA, 2)
		antenna(RM, -40, 6, SH + 1.2, 10)
	end

end)() end


-- =====================================================================================================
-- ISARETLER + KAYIT
-- =====================================================================================================
local org = mk(V(1, 1, 1), CF(), C.white, M.Metal, { nc = true, nq = true, tr = 1, name = "TokiOrigin" }, MAP)
MAP.PrimaryPart = org
MAP:SetAttribute("BuildOrigin", O)
tag(MAP, "TokiMapRoot")
local spf = Instance.new("Folder")
spf.Name = "Spawn"
spf.Parent = MAP
local SPAWNS = { -- 15 dogma noktasi (acik zeminde, R6 icin bosluklu)
	{ -24, 22, 90 }, { -12, 14, 0 }, { -40, 35, 180 }, { -40, 9, 0 }, { -40, 33.5, 180, MF },
	{ 4, 32, 0 }, { 36, 4, 90 }, { 24, 60, 90 }, { 30, 18, 0 }, { 14, 44.5, -90 },
	{ 31, 40.8, 180 }, { 6, 71.5, 180 }, { 23, 80, 90 }, { 20, -6, 180 }, { -26, 54, 0 },
}
for _, s in ipairs(SPAWNS) do
	local p = mk(V(2, 1, 1), CF(s[1], (s[4] or FH) + 3, s[2]) * ANG(0, RAD(s[3]), 0), C.white, M.Metal,
		{ nc = true, nq = true, tr = 1, name = "Spawner" }, spf)
	p.CanTouch = false
end

local parent = CONFIG.ParentTo
local old = parent:FindFirstChild("TokiMap")
if old then old:Destroy() end
MAP.Parent = parent
if not CONFIG.TeleportToLobby then
	-- Command Bar: Ctrl+Z ile geri alinabilsin
	pcall(function() game:GetService("ChangeHistoryService"):SetWaypoint("TokiMap kuruldu") end)
end
print(string.format("[Toki] Harita hazir -> %s.TokiMap | parca: %d | isik: %d", parent:GetFullName(), made, NLIGHT))

-- (yalnizca LocalScript onizlemesi) kapilari istemcide calistir: oyunda bu isi MapRuntimeServer yapar
if CONFIG.TeleportToLobby and RunService:IsClient() then
	local TweenService = game:GetService("TweenService")
	for _, d in ipairs(MAP:GetDescendants()) do
		if d:IsA("Model") and CollectionService:HasTag(d, "TokiDoor") and d:FindFirstChild("DoorPrompt") then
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

