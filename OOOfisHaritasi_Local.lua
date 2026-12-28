--[[
	OFIS HARITASI v2 (GOKDELENIN EN UST KATI)  |  LocalScript
	StarterPlayer > StarterPlayerScripts icine LocalScript olarak koyun; oyuna girince harita sizin istemcinizde kurulur.

	Plan (ust gorunus, kuzey = +Z): koridorlar yan yana duran "U" ve "T" harfleri seklinde.
	  - U (bati): iki dikey kol + altta yatay bar. U'nun ici: toplanti odasi (kuzey) + arsiv (guney).
	    U'nun batisinda: mudur odasi, bilgi islem (sunucu) odasi, depo.
	  - T (dogu): kuzeyde yatay bar + asagi inen govde. Govdenin batisinda kadin WC, erkek WC,
	    fotokopi odasi; dogusunda calisma odasi ve mutfak. Kuzeydogu kosede temizlik dolabi.
	  - Guneyde lobi / resepsiyon (U'nun bari ve T'nin govdesi buraya baglanir), dogusunda cam kapili
	    asansor holu (dekoratif, calismayan asansorler).
	  - Saklanma: kapaklari hep kapali, kapagin icinden gecilerek girilen buyuk dolaplar (istem yok).
	  - Tavan 15 stud: R6 karakter ziplasa da tavana degmez. Kapi bosluklari 5.5 stud.
	Kurallar: kapi onlerinde esya yok, parcalar ic ice gecmez, plastik malzeme yok, yazi / sembol yok.
	Dis camlar kirilabilir (GlassBreak); arkalari gorunmez bariyerle kapali.
	Etiketler: OfficeMapRoot (kok), OfficeDoor (kapilar)
]]

local CONFIG = {
	Origin = Vector3.new(0, 1200, 0), -- haritanin merkezi (zemin kaplamasi alti)
	Lights = true,                    -- tavan lambalarina isik
	LightEvery = 2,                   -- her N tavan panelinden birine isik (performans)
	YieldEvery = 800,                 -- Studio / istemci donmasin diye arada bir bekler
	ParentTo = workspace,
	City = true,                      -- cevre sehir: gokdelenin alt katlari, sokaklar, komsu binalar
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
local CH = 15       -- tavan alt yuzu (R6 ziplama tepe noktasi ~12.2)
local WH = 15.4     -- duvar ust kotu = tavan dosemesi ust kotu
local NLIGHT = 0     -- gercek isik sayaci
local PL = 6.2       -- tavan ustu havalandirma bosluk yuksekligi (plenum)
local RH = WH + PL  -- cati dosemesi alt kotu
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

local VENT = {
	floor = {{-70.30,-70.10,-50.70,32.30}, {-65.90,-65.70,-50.70,28.50}, {3.70,65.50,-48.80,-48.20}, {3.70,61.00,-48.20,-48.00}, {3.70,14.50,-48.00,-44.20}, {17.50,61.00,-48.00,-44.20}, {-70.10,-65.90,-46.50,-36.50}, {14.50,17.50,-45.00,-44.20}, {61.00,65.50,-44.80,-44.20}, {3.70,8.30,-44.20,21.00}, {43.70,48.30,-44.20,-27.50}, {-37.30,-37.10,-40.00,-23.70}, {-32.90,-32.70,-40.00,-27.50}, {-70.10,-69.50,-36.50,32.30}, {-66.50,-65.90,-36.50,28.50}, {-37.10,-32.90,-35.80,-27.50}, {-69.50,-66.50,-33.50,-6.50}, {-54.30,-37.30,-28.30,-23.70}, {-32.70,3.70,-28.30,-27.50}, {-37.10,-35.50,-27.50,-23.70}, {-32.50,3.70,-27.50,-23.70}, {43.70,44.50,-27.50,32.30}, {47.50,48.30,-27.50,32.30}, {-35.50,-32.50,-24.50,-23.70}, {44.50,47.50,-24.50,32.30}, {-54.30,-49.70,-23.70,32.30}, {-69.50,-66.50,-3.50,28.50}, {48.30,73.70,7.70,7.90}, {48.30,69.50,7.90,12.30}, {69.50,73.70,12.10,12.30}, {-18.30,-18.10,20.00,32.30}, {-13.90,-13.70,20.00,32.30}, {3.70,4.50,21.00,32.30}, {7.50,8.30,21.00,32.30}, {4.50,7.50,24.00,32.30}, {-18.10,-13.90,24.20,32.30}, {-65.70,-54.30,27.70,28.50}, {-49.70,-18.30,27.70,32.30}, {-13.70,3.70,27.70,32.30}, {8.30,43.70,27.70,32.30}, {-69.50,-67.50,28.50,32.30}, {-64.50,-54.30,28.50,32.30}, {-67.50,-64.50,31.50,32.30}},
	roof = {{-70.30,-65.70,-50.70,32.30}, {3.70,65.50,-48.80,-44.20}, {3.70,8.30,-44.20,32.30}, {43.70,48.30,-44.20,32.30}, {-37.30,-32.70,-40.00,-23.70}, {-54.30,-37.30,-28.30,-23.70}, {-32.70,3.70,-28.30,-23.70}, {-54.30,-49.70,-23.70,32.30}, {48.30,73.70,7.70,12.30}, {-18.30,-13.70,20.00,32.30}, {-65.70,-54.30,27.70,32.30}, {-49.70,-18.30,27.70,32.30}, {-13.70,3.70,27.70,32.30}, {8.30,43.70,27.70,32.30}},
	walls = {{-70.60,-65.40,-51.00,-50.70}, {-70.60,-70.30,-50.70,32.60}, {-65.70,-65.40,-50.70,27.70}, {3.40,65.80,-49.10,-48.80}, {3.40,3.70,-48.80,-28.30}, {65.50,65.80,-48.80,-43.90}, {8.30,43.70,-44.20,-43.90}, {48.30,65.50,-44.20,-43.90}, {8.30,8.60,-43.90,27.70}, {43.40,43.70,-43.90,27.70}, {48.30,48.60,-43.90,7.70}, {-37.60,-32.40,-40.30,-40.00}, {-37.60,-37.30,-40.00,-28.30}, {-32.70,-32.40,-40.00,-28.30}, {-54.60,-37.60,-28.60,-28.30}, {-32.40,3.40,-28.60,-28.30}, {-54.60,-54.30,-28.30,27.70}, {-49.70,3.70,-23.70,-23.40}, {-49.70,-49.40,-23.40,27.70}, {3.40,3.70,-23.40,27.70}, {48.60,74.00,7.40,7.70}, {73.70,74.00,7.70,12.60}, {48.30,73.70,12.30,12.60}, {48.30,48.60,12.60,32.60}, {-18.60,-13.40,19.70,20.00}, {-18.60,-18.30,20.00,27.70}, {-13.70,-13.40,20.00,27.70}, {-65.40,-54.60,27.40,27.70}, {-49.40,-18.60,27.40,27.70}, {-13.40,3.40,27.40,27.70}, {8.60,43.40,27.40,27.70}, {-70.30,48.30,32.30,32.60}},
	holes = {{-18.10,-13.90,20.00,24.20,"entry"}, {69.50,73.70,7.90,12.10,"entry"}, {61.00,65.50,-48.25,-44.75,"cab"}, {14.50,17.50,-48.00,-45.00,"grille"}, {44.50,47.50,-27.50,-24.50,"grille"}, {-35.50,-32.50,-27.50,-24.50,"grille"}, {-67.50,-64.50,28.50,31.50,"grille"}, {-69.50,-66.50,-6.50,-3.50,"grille"}, {4.50,7.50,21.00,24.00,"grille"}, {-69.50,-66.50,-36.50,-33.50,"grille"}, {-70.10,-65.90,-50.70,-46.50,"entry"}, {-37.10,-32.90,-40.00,-35.80,"entry"}},
	lights = {{-11.00,30.00}, {-68.00,-9.20}, {-52.00,2.00}, {-23.00,-26.00}, {6.00,-8.25}, {34.60,-46.50}, {46.00,-8.25}, {58.70,10.00}},
	seams = {{1,-57.50,30.00}, {1,-43.50,30.00}, {1,-36.50,30.00}, {1,-29.50,30.00}, {1,-22.50,30.00}, {1,-8.50,30.00}, {1,-1.50,30.00}, {1,12.50,30.00}, {1,19.50,30.00}, {1,26.50,30.00}, {1,33.50,30.00}, {1,40.50,30.00}, {0,-44.90,-68.00}, {0,-37.90,-68.00}, {0,-30.90,-68.00}, {0,-23.90,-68.00}, {0,-16.90,-68.00}, {0,-9.90,-68.00}, {0,4.10,-68.00}, {0,11.10,-68.00}, {0,18.10,-68.00}, {0,25.10,-68.00}, {0,-22.50,-52.00}, {0,-15.50,-52.00}, {0,-8.50,-52.00}, {0,-1.50,-52.00}, {0,5.50,-52.00}, {0,12.50,-52.00}, {0,19.50,-52.00}, {1,-48.50,-26.00}, {1,-41.50,-26.00}, {1,-27.50,-26.00}, {1,-20.50,-26.00}, {1,-13.50,-26.00}, {1,-6.50,-26.00}, {1,0.50,-26.00}, {0,-43.00,6.00}, {0,-36.00,6.00}, {0,-29.00,6.00}, {0,-22.00,6.00}, {0,-15.00,6.00}, {0,-8.00,6.00}, {0,-1.00,6.00}, {0,6.00,6.00}, {0,13.00,6.00}, {0,20.00,6.00}, {1,9.50,-46.50}, {1,23.50,-46.50}, {1,30.50,-46.50}, {1,37.50,-46.50}, {1,51.50,-46.50}, {1,58.50,-46.50}, {0,-43.00,46.00}, {0,-36.00,46.00}, {0,-29.00,46.00}, {0,-22.00,46.00}, {0,-15.00,46.00}, {0,-8.00,46.00}, {0,-1.00,46.00}, {0,6.00,46.00}, {0,13.00,46.00}, {0,20.00,46.00}, {0,25.80,-16.00}, {1,49.50,10.00}, {1,56.50,10.00}, {1,63.50,10.00}, {0,-34.20,-35.00}},
	segs = {{-68.00,30.00,46.00,30.00}, {-68.00,30.00,-68.00,-48.40}, {-52.00,30.00,-52.00,-26.00}, {-52.00,-26.00,6.00,-26.00}, {6.00,30.00,6.00,-46.50}, {6.00,-46.50,63.20,-46.50}, {46.00,30.00,46.00,-46.50}, {-16.00,30.00,-16.00,22.30}, {46.00,10.00,71.40,10.00}, {-35.00,-26.00,-35.00,-37.70}},
}

-- havalandirma bosluklari: dikdortgenden delikleri cikar (x0, x1, z0, z1)
local function cutRect(r, holes, pad)
	local pieces = { { r[1], r[2], r[3], r[4] } }
	for _, h in ipairs(holes) do
		local hx0, hx1, hz0, hz1 = h[1] - pad, h[2] + pad, h[3] - pad, h[4] + pad
		local out = {}
		for _, p in ipairs(pieces) do
			if hx1 <= p[1] or hx0 >= p[2] or hz1 <= p[3] or hz0 >= p[4] then
				table.insert(out, p)
			else
				if hx0 > p[1] then table.insert(out, { p[1], hx0, p[3], p[4] }) end
				if hx1 < p[2] then table.insert(out, { hx1, p[2], p[3], p[4] }) end
				local cx0, cx1 = math.max(p[1], hx0), math.min(p[2], hx1)
				if hz0 > p[3] then table.insert(out, { cx0, cx1, p[3], hz0 }) end
				if hz1 < p[4] then table.insert(out, { cx0, cx1, hz1, p[4] }) end
			end
		end
		pieces = out
	end
	return pieces
end
local function hitsHole(x0, x1, z0, z1, pad)
	for _, h in ipairs(VENT.holes) do
		if x1 > h[1] - pad and x0 < h[2] + pad and z1 > h[3] - pad and z0 < h[4] + pad then return true end
	end
	return false
end
-- tavan parcasi: deliklerden kesilerek olusturulur
local function gB(x0, x1, y0, y1, z0, z1, col, mat, o)
	local first
	for _, p in ipairs(cutRect({ x0, x1, z0, z1 }, VENT.holes, .16)) do
		if p[2] - p[1] > .02 and p[4] - p[3] > .02 then
			local q = B(cur, CF(), p[1], p[2], y0, y1, p[3], p[4], col, mat, o)
			first = first or q
		end
	end
	return first
end


-- =====================================================================================================
-- YAPI: plan verisi (ic olculer). U (bati) ve T (dogu) koridorlari yan yana iki harf gibi durur.
-- =====================================================================================================
local function RS(x0, x1, z0, z1, wall, wmat, floor, fmat, trim, tmat, ceil)
	return { x0, x1, z0, z1, wall = { wall, wmat }, floor = { floor, fmat }, trim = { trim, tmat }, ceil = ceil }
end
local P_, T_ = M.Plaster, M.Tile
local ROOMS = {
	-- koridorlar
	ubar = RS(-57, -1, -51, -41, C.sageP, P_, C.mist, M.Granite, C.slate, M.Granite, "corr"),
	uarmL = RS(-57, -47, -41, 51, C.sageP, P_, C.mist, M.Granite, C.slate, M.Granite, "corr"),
	uarmR = RS(-11, -1, -41, 51, C.sageP, P_, C.mist, M.Granite, C.slate, M.Granite, "corr"),
	tstem = RS(23, 33, -31, 41, C.sageP, P_, C.mist, M.Granite, C.slate, M.Granite, "corr"),
	tbar = RS(0, 56, 41, 51, C.sageP, P_, C.mist, M.Granite, C.slate, M.Granite, "corr"),
	-- giris
	lobby = RS(0, 33, -51, -31, C.ice, P_, C.coolGray, M.Marble, C.deep, M.Marble, "plaster"),
	lgap = RS(-1, 0, -51, -41, C.ice, P_, C.coolGray, M.Marble, C.deep, M.Marble, "none"),
	elev = RS(34, 58, -51, -31, C.paleBlue, P_, C.slate, M.Granite, C.deep, M.Granite, "plaster"),
	-- odalar
	work = RS(34, 74, -6, 40, C.paleBlue, P_, C.carpetB, M.Carpet, C.slate, M.Wood, "grid"),
	kitchen = RS(34, 74, -30, -7, C.tealP, P_, C.tileWh, T_, C.slate, T_, "grid"),
	nook = RS(57, 74, 41, 51, C.concL, M.Concrete, C.concL, M.Concrete, C.slate, M.Metal, "plaster"),
	wcW = RS(0, 22, -30, -9, C.tileL, T_, C.tileWh, T_, C.tileL, T_, "wc"),
	wcM = RS(0, 22, -8, 13, C.tileB, T_, C.tileWh, T_, C.tileB, T_, "wc"),
	copy = RS(0, 22, 14, 40, C.lavP, P_, C.concL, M.Concrete, C.slate, M.Metal, "grid"),
	meeting = RS(-46, -12, 20, 51, C.duskP, P_, C.oakP, M.Planks, C.ashW, M.Wood, "plaster"),
	archive = RS(-46, -12, -40, 19, C.mist, P_, C.concrete, M.Concrete, C.slate, M.Metal, "grid"),
	manager = RS(-74, -58, 18, 51, C.seaP, P_, C.ashW, M.Planks, C.woodD, M.Wood, "plaster"),
	it = RS(-74, -58, -19, 17, C.coolGray, P_, C.carpetG, M.Concrete, C.slate, M.Metal, "grid"),
	storage = RS(-74, -58, -51, -20, C.concL, M.Concrete, C.concrete, M.Concrete, C.slate, M.Metal, "grid"),
}
local SHUT = C.gray
local EXTC, EXTM = C.facade, M.Limestone

local function door(a0, a1, swing, style, double) return { a0, a1, 0, DH, "door", swing = swing, style = style or "ash", double = double } end
local function win(a0, a1) return { a0, a1, 4, 10, "win" } end

-- duvarlar: axis = duvarin uzandigi eksen, band = kalinlik araligi, a = uzunluk araligi; ext = "lo"/"hi" dis yuz
local WALLS = {
	{ name = "Ext_S", axis = "x", band = { -52, -51 }, a = { -75, 75 }, ext = "lo",
		open = { win(-42.5, -37.5), win(-20.5, -15.5), win(3.5, 8.5), win(14, 19), win(24.5, 29.5), win(37.5, 42.5), win(49.5, 54.5) } },
	{ name = "Ext_N", axis = "x", band = { 51, 52 }, a = { -75, 75 }, ext = "hi",
		open = { win(-68.5, -63.5), win(-54.5, -49.5), win(-40.5, -35.5), win(-22.5, -17.5), win(-8.5, -3.5), win(7.5, 12.5), win(25.5, 30.5), win(43.5, 48.5) } },
	{ name = "Ext_W", axis = "z", band = { -75, -74 }, a = { -51, 51 }, ext = "lo",
		open = { win(-38.5, -33.5), win(-3.5, 1.5), win(31.5, 36.5) } },
	{ name = "Ext_E", axis = "z", band = { 74, 75 }, a = { -51, 51 }, ext = "hi",
		open = { win(-26.5, -21.5), win(-15.5, -10.5), win(-.5, 4.5), win(14.5, 19.5), win(29.5, 34.5) } },
	-- bati serit | U sol kol
	{ name = "W_strip", axis = "z", band = { -58, -57 }, a = { -51, 51 },
		open = { door(-49, -43, -1, "slate"), door(-4, 2, -1, "slate"), door(31, 37, -1, "walnut") } },
	{ name = "W_strip_1", axis = "x", band = { 17, 18 }, a = { -74, -58 } },
	{ name = "W_strip_2", axis = "x", band = { -20, -19 }, a = { -74, -58 } },
	-- U ici
	{ name = "U_inL", axis = "z", band = { -47, -46 }, a = { -40, 51 }, open = { door(-13, -7, 1), door(32, 38, 1, "pale") } },
	{ name = "U_inR", axis = "z", band = { -12, -11 }, a = { -40, 51 }, open = { door(-28, -22, -1), door(26, 32, -1, "pale") } },
	{ name = "U_inS", axis = "x", band = { -41, -40 }, a = { -47, -11 }, open = { door(-32, -26, 1) } },
	{ name = "U_inMid", axis = "x", band = { 19, 20 }, a = { -46, -12 } },
	-- U sag kol | orta blok
	{ name = "Mid_W", axis = "z", band = { -1, 0 }, a = { -41, 51 }, open = { door(-23, -17, 1, "pale"), door(24, 30, 1) } },
	{ name = "Mid_S", axis = "x", band = { -31, -30 }, a = { 0, 23 } },
	{ name = "Mid_1", axis = "x", band = { -9, -8 }, a = { 0, 22 } },
	{ name = "Mid_2", axis = "x", band = { 13, 14 }, a = { 0, 22 } },
	{ name = "Mid_N", axis = "x", band = { 40, 41 }, a = { 0, 23 } },
	-- T govde
	{ name = "Stem_W", axis = "z", band = { 22, 23 }, a = { -30, 40 }, open = { door(-1, 5, -1, "pale"), door(24, 30, -1) } },
	{ name = "Stem_E", axis = "z", band = { 33, 34 }, a = { -51, 40 },
		open = { { -46, -36, 0, DH, "entrance" }, door(-22, -16, 1), door(12, 18, 1) } },
	-- dogu blok
	{ name = "E_S", axis = "x", band = { -31, -30 }, a = { 34, 74 } },
	{ name = "E_mid", axis = "x", band = { -7, -6 }, a = { 34, 74 }, open = { door(51, 59, 1, "ash", true) } },
	{ name = "E_N", axis = "x", band = { 40, 41 }, a = { 33, 74 }, open = { door(49, 55, -1) } },
	{ name = "Nook_W", axis = "z", band = { 56, 57 }, a = { 41, 51 }, open = { door(43, 49, 1, "slate") } },
	{ name = "Elev_E", axis = "z", band = { 58, 59 }, a = { -51, -31 },
		open = { { -50, -43, 0, 10, "elevator" }, { -39, -32, 0, 10, "elevator" } } },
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

-- yardimci: duvarin "a" ekseni + kalinlik (c) ekseni koordinatlarindan kutu
local function wallBox(axis, a0, a1, y0, y1, c0, c1, col, mat, o)
	if a1 - a0 < 1e-3 or y1 - y0 < 1e-3 then return nil end
	if axis == "x" then
		return B(cur, CF(), a0, a1, y0, y1, c0, c1, col, mat, o)
	else
		return B(cur, CF(), c0, c1, y0, y1, a0, a1, col, mat, o)
	end
end

local function buildWall(w)
	local c0, c1 = w.band[1], w.band[2]
	local cm = (c0 + c1) / 2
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
			local col, mat
			if w.ext and ((w.ext == "lo" and side == 1) or (w.ext == "hi" and side == 2)) then
				col, mat = EXTC, EXTM
			else
				local r = roomAtFace(w.axis, side, face, m)
				if r then col, mat = r.wall[1], r.wall[2] else col, mat = SHUT, M.Concrete end
			end
			local hole = nil
			for _, op in ipairs(open) do if m > op[1] and m < op[2] then hole = op end end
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
		CY(lm, hcf, "z", hx, hy, f1, .05, .34, C.brass, M.Metal)
		B(lm, hcf, hx - .75, hx + .07, hy - .05, hy + .05, f1 + .05, f1 + .14, C.brass, M.Metal)
		CY(lm, hcf, "z", hx, hy, f0 - .05, .05, .34, C.brass, M.Metal)
		B(lm, hcf, hx - .75, hx + .07, hy - .05, hy + .05, f0 - .14, f0 - .05, C.brass, M.Metal)
	end
	-- mentese kanatlari (yuzeyde)
	for _, y in ipairs({ .9, h / 2, h - 1.1 }) do
		B(lm, hcf, .02, .3, y, y + .45, (phi > 0) and (f0 - .02) or f1, (phi > 0) and f0 or (f1 + .02), C.brass, M.Metal)
	end
	return lm
end

local DOOR_STYLE = {
	ash = { col = C.oakP, mat = M.Wood, trim = C.ashW, tmat = M.Wood },
	slate = { col = C.steel, mat = M.Wood, trim = C.slate, tmat = M.Metal },
	pale = { col = C.paleBlue, mat = M.Wood, trim = C.coolGray, tmat = M.Wood },
	walnut = { col = C.ashW, mat = M.Wood, trim = C.woodD, tmat = M.Wood },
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
	dm:SetAttribute("DoorSound", "Wood")
	local function bx(pa0, pa1, y0, y1, pc0, pc1, col, mat, o)
		if axis == "x" then return B(dm, CF(), pa0, pa1, y0, y1, pc0, pc1, col, mat, o)
		else return B(dm, CF(), pc0, pc1, y0, y1, pa0, pa1, col, mat, o) end
	end
	-- kasa (bosluk icinde, duvar yuzlerine temas)
	local kc = C.slate
	bx(a0, a0 + JT, 0, DH - JT, c0, c1, kc, M.Metal)
	bx(a1 - JT, a1, 0, DH - JT, c0, c1, kc, M.Metal)
	bx(a0, a1, DH - JT, DH, c0, c1, kc, M.Metal)
	-- esik
	bx(a0 + JT, a1 - JT, 0, FH, c0, c1, C.coolGray, M.Marble)
	-- pervazlar (iki yuz, duvar yuzunun disinda)
	for _, s in ipairs({ { c0 - .08, c0 }, { c1, c1 + .08 } }) do
		bx(a0 - .35, a0, FH, DH, s[1], s[2], kc, M.Metal)
		bx(a1, a1 + .35, FH, DH, s[1], s[2], kc, M.Metal)
		bx(a0 - .35, a1 + .35, DH, DH + .35, s[1], s[2], kc, M.Metal)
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
-- INSA: doseme, cati, duvarlar, kapilar, pencereler, zemin kaplamalari, tavanlar
-- =====================================================================================================
zone("Structure")
B(cur, CF(), -75, 75, -1.2, 0, -52, 52, C.concrete, M.Concrete, { name = "Slab" })
B(cur, CF(), -75, 75, RH, RH + 1.2, -52, 52, C.concrete, M.Concrete, { name = "Roof" })
-- plenum dis duvarlari (havalandirma kanallarini disaridan gizler)
B(cur, CF(), -75, 75, WH, RH, -52, -51, EXTC, EXTM, { name = "PlenumWall" })
B(cur, CF(), -75, 75, WH, RH, 51, 52, EXTC, EXTM, { name = "PlenumWall" })
B(cur, CF(), -75, -74, WH, RH, -51, 51, EXTC, EXTM, { name = "PlenumWall" })
B(cur, CF(), 74, 75, WH, RH, -51, 51, EXTC, EXTM, { name = "PlenumWall" })
B(cur, CF(), -75.4, 75.4, WH, WH + .5, -52.4, -52, C.facadeD, M.Limestone)
B(cur, CF(), -75.4, 75.4, WH, WH + .5, 52, 52.4, C.facadeD, M.Limestone)
B(cur, CF(), -75.4, -75, WH, WH + .5, -52, 52, C.facadeD, M.Limestone)
B(cur, CF(), 75, 75.4, WH, WH + .5, -52, 52, C.facadeD, M.Limestone)
-- cati parapeti + kornis
B(cur, CF(), -75, 75, RH + 1.2, RH + 3.2, -52, -51.4, C.facadeD, M.Limestone)
B(cur, CF(), -75, 75, RH + 1.2, RH + 3.2, 51.4, 52, C.facadeD, M.Limestone)
B(cur, CF(), -75, -74.4, RH + 1.2, RH + 3.2, -51.4, 51.4, C.facadeD, M.Limestone)
B(cur, CF(), 74.4, 75, RH + 1.2, RH + 3.2, -51.4, 51.4, C.facadeD, M.Limestone)
B(cur, CF(), -75.6, 75.6, RH + .2, RH + 1.2, -52.6, -52, C.facadeD, M.Limestone)
B(cur, CF(), -75.6, 75.6, RH + .2, RH + 1.2, 52, 52.6, C.facadeD, M.Limestone)
B(cur, CF(), -75.6, -75, RH + .2, RH + 1.2, -52, 52, C.facadeD, M.Limestone)
B(cur, CF(), 75, 75.6, RH + .2, RH + 1.2, -52, 52, C.facadeD, M.Limestone)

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
		if op[5] == "door" then buildDoor(w, op, op.swing, op.double, DOOR_STYLE[op.style]) end
	end
end

zone("Floors")
for name, r in pairs(ROOMS) do
	B(cur, CF(), r[1], r[2], 0, FH, r[3], r[4], r.floor[1], r.floor[2], { name = "Floor_" .. name })
end
zone("Ceilings")
for name, r in pairs(ROOMS) do
	for _, p in ipairs(cutRect({ r[1], r[2], r[3], r[4] }, VENT.holes, 0)) do
		B(cur, CF(), p[1], p[2], CH, WH, p[3], p[4], C.frost, M.Plaster, { name = "Ceiling_" .. name })
	end
end


-- =====================================================================================================
-- GIRIS: asansor holu -> lobi arasi surgulu cam kapi (sunucu "Slide" ile acar). Duvar: Stem_E (x 33..34)
-- =====================================================================================================
zone("Entrance", MAP:FindFirstChild("Structure"))
do
	local c0, c1 = 33, 34
	local a0, a1 = -46, -36
	local function bx(par, pa0, pa1, y0, y1, pc0, pc1, col, mat, o) return B(par, CF(), pc0, pc1, y0, y1, pa0, pa1, col, mat, o) end
	bx(cur, a0, a1, 0, FH, c0, c1, C.deep, M.Granite)
	bx(cur, a0, a0 + .25, FH, DH, c0, c1, C.slate, M.Metal)
	bx(cur, a1 - .25, a1, FH, DH, c0, c1, C.slate, M.Metal)
	bx(cur, a0 + .25, a1 - .25, DH - .7, DH, c0, c1, C.slate, M.Metal)
	local fw = 2.35
	local am = (a0 + a1) / 2
	-- sabit yan camlar (hol tarafi duzlem)
	for s = -1, 1, 2 do
		local p0, p1 = (s < 0) and (a0 + .25) or (a1 - .25 - fw), (s < 0) and (a0 + .25 + fw) or (a1 - .25)
		local fz0, fz1 = 33.6, 33.85
		bx(cur, p0, p1, FH, FH + .45, fz0, fz1, C.alu, M.Metal)
		bx(cur, p0, p1, DH - .95, DH - .7, fz0, fz1, C.alu, M.Metal)
		bx(cur, p0, p0 + .2, FH + .45, DH - .95, fz0, fz1, C.alu, M.Metal)
		bx(cur, p1 - .2, p1, FH + .45, DH - .95, fz0, fz1, C.alu, M.Metal)
		bx(cur, p0 + .2, p1 - .2, FH + .45, DH - .95, 33.68, 33.77, C.glassG, M.Glass, { tr = .55, ref = .1, name = "EntranceGlass" })
	end
	-- surgulu kanatlar (lobi tarafi duzlem)
	local dm = model("EntranceDoor", cur)
	tag(dm, "OfficeDoor")
	dm:SetAttribute("DoorSound", "Sliding")
	local lw = (a1 - a0 - .5 - 2 * fw) / 2
	for s = -1, 1, 2 do
		local p0, p1 = (s < 0) and (am - lw) or (am + .02), (s < 0) and (am - .02) or (am + lw)
		local lz0, lz1 = 33.2, 33.45
		local lm = model("DoorLeaf", dm)
		local y0, y1 = FH + .05, DH - .75
		local hp = mk(V(.1, .1, .1), CF((lz0 + lz1) / 2, (y0 + y1) / 2, (p0 + p1) / 2), C.white, M.Metal, { nc = true, nq = true, tr = 1, name = "Hinge" }, lm)
		lm.PrimaryPart = hp
		lm:SetAttribute("Slide", V(0, 0, s * (fw - .03)))
		bx(lm, p0, p1, y0, y0 + .5, lz0, lz1, C.alu, M.Metal)
		bx(lm, p0, p1, y1 - .25, y1, lz0, lz1, C.alu, M.Metal)
		bx(lm, p0, p0 + .22, y0 + .5, y1 - .25, lz0, lz1, C.alu, M.Metal)
		bx(lm, p1 - .22, p1, y0 + .5, y1 - .25, lz0, lz1, C.alu, M.Metal)
		bx(lm, p0 + .22, p1 - .22, y0 + .5, y1 - .25, 33.28, 33.37, C.glassG, M.Glass, { tr = .55, ref = .1, name = "EntranceGlass" })
		local q0, q1 = p0 + .45, p1 - .45
		bx(lm, q0, q0 + .12, 3.9, 4.1, lz0 - .06, lz0, C.chrome, M.Metal)
		bx(lm, q1 - .12, q1, 3.9, 4.1, lz0 - .06, lz0, C.chrome, M.Metal)
		bx(lm, q0, q1, 3.92, 4.08, lz0 - .14, lz0 - .06, C.chrome, M.Metal)
		bx(lm, q0, q0 + .12, 3.9, 4.1, lz1, lz1 + .06, C.chrome, M.Metal)
		bx(lm, q1 - .12, q1, 3.9, 4.1, lz1, lz1 + .06, C.chrome, M.Metal)
		bx(lm, q0, q1, 3.92, 4.08, lz1 + .06, lz1 + .14, C.chrome, M.Metal)
		bx(lm, p0 + .05, p1 - .05, y0 - .04, y0, lz0 + .05, lz1 - .05, C.black, M.Rubber)
	end
	mk(V(.3, .3, .3), CF(33.5, 4.2, am), C.white, M.Metal, { nc = true, nq = true, tr = 1, name = "DoorPrompt" }, dm)
	-- ray kapaklari + sensor (her iki yuzde)
	bx(cur, a0 + .25, a1 - .25, DH - .7, DH + .35, 32.75, 33, C.alu, M.Metal)
	bx(cur, a0 + .25, a1 - .25, DH - .7, DH + .35, 34, 34.25, C.alu, M.Metal)
	bx(cur, am - .6, am + .6, DH - .9, DH - .7, 32.8, 32.95, C.black, M.Metal)
	BALL(cur, CF(), 32.875, DH - .97, am, .14, C.red, M.Neon)
end

-- =====================================================================================================
-- DEKORATIF ASANSORLER (calismaz): asansor holunun dogu duvari (x 58)
-- =====================================================================================================
zone("Elevators", MAP:FindFirstChild("Structure"))
local function elevator(za, zb, panel)
	local x0, x1 = 58, 59
	local st = C.chrome
	local zm = (za + zb) / 2
	B(cur, CF(), x0, x1, 0, FH, za, zb, C.alu, M.Diamond)
	B(cur, CF(), x0, x1, FH, 10, za, za + .25, st, M.Metal)
	B(cur, CF(), x0, x1, FH, 10, zb - .25, zb, st, M.Metal)
	B(cur, CF(), x0, x1, 9.6, 10, za + .25, zb - .25, st, M.Metal)
	B(cur, CF(), 58.4, 58.6, FH, 9.6, za + .25, zm - .02, C.alu, M.Metal)
	B(cur, CF(), 58.4, 58.6, FH, 9.6, zm + .02, zb - .25, C.alu, M.Metal)
	B(cur, CF(), 58.6, 59, FH, 9.6, za + .25, zb - .25, C.black, M.Metal)
	for _, zz in ipairs({ { za + .25, zm - .02 }, { zm + .02, zb - .25 } }) do
		B(cur, CF(), 58.36, 58.4, 1.6, 1.7, zz[1] + .2, zz[2] - .2, st, M.Metal)
		B(cur, CF(), 58.36, 58.4, 8.2, 8.3, zz[1] + .2, zz[2] - .2, st, M.Metal)
		B(cur, CF(), 58.36, 58.4, 1.7, 8.2, zz[1] + .2, zz[1] + .3, st, M.Metal)
		B(cur, CF(), 58.36, 58.4, 1.7, 8.2, zz[2] - .3, zz[2] - .2, st, M.Metal)
	end
	B(cur, CF(), 57.75, 58, FH, 10, za - .9, za, st, M.Metal)
	B(cur, CF(), 57.75, 58, FH, 10, zb, zb + .9, st, M.Metal)
	B(cur, CF(), 57.75, 58, 10, 11.3, za - .9, zb + .9, st, M.Metal)
	B(cur, CF(), 57.7, 57.75, 10.1, 11.2, za - .8, zb + .8, C.slate, M.Metal)
	B(cur, CF(), 57.6, 57.7, 10.35, 10.95, zm - .6, zm + .6, C.black, M.Metal, { ref = .2, name = "Display" })
	-- cagri paneli (iki yuvarlak dugme)
	if not panel then return end
	B(cur, CF(), 57.85, 58, 3.4, 5.4, zb + 1.2, zb + 1.8, st, M.Metal)
	B(cur, CF(), 57.83, 57.85, 3.5, 5.3, zb + 1.26, zb + 1.74, C.alu, M.Metal)
	for i, y in ipairs({ 4.75, 4.05 }) do
		CY(cur, CF(), "x", 57.77, y, zb + 1.5, .06, .36, C.chrome, M.Metal)
		CY(cur, CF(), "x", 57.73, y, zb + 1.5, .04, .22, C.paleBlue, M.Neon)
	end
end
elevator(-50, -43, true)
elevator(-39, -32, false)

-- =====================================================================================================
-- GECIS KIRISLERI (acik gecislerde tavandan sarkan bulkhead)
-- =====================================================================================================
zone("Bulkheads", MAP:FindFirstChild("Structure"))
local HEADERS = {
	{ -57, -47, -41, -40 }, { -11, -1, -41, -40 }, { -1, 0, -51, -41 }, { 23, 33, -31, -30 }, { 23, 33, 40, 41 },
}
for _, h in ipairs(HEADERS) do B(cur, CF(), h[1], h[2], 12.8, CH, h[3], h[4], C.frost, M.Plaster) end

-- =====================================================================================================
-- SUPURGELIKLER
-- =====================================================================================================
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
	{ "Elev_E", 1, -50.95, -42.1 }, { "Elev_E", 1, -42, -40.6 }, { "Elev_E", 1, -39.9, -31 }, { "E_S", 1, 51.4, 56.6 },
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
			local tc = ROOMS[fc.name].trim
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
-- TAVAN KORNISI (luks gorunum): 3 kademeli profil, ic koselerde z duvarlari geri cekilir
-- =====================================================================================================
zone("Crown", MAP:FindFirstChild("Structure"))
local CROWN = { { CH - .62, CH - .52, .08 }, { CH - .52, CH - .3, .16 }, { CH - .3, CH - .13, .24 } }
for _, w in ipairs(WALLS) do
	for side = 1, 2 do
		local faces, c = roomFaces(w, side)
		for _, fc in ipairs(faces) do
			local segs = { { fc.s0, fc.s1 } }
			if w.axis == "z" then segs = subtract(segs, fc.ra0 - 1, fc.ra0 + .26); segs = subtract(segs, fc.ra1 - .26, fc.ra1 + 1) end
			local n0, n1 = (side == 1) and (c - .25) or c, (side == 1) and c or (c + .25)
			for _, h in ipairs(HEADERS) do
				local ha0, ha1, hn0, hn1
				if w.axis == "x" then ha0, ha1, hn0, hn1 = h[1], h[2], h[3], h[4] else ha0, ha1, hn0, hn1 = h[3], h[4], h[1], h[2] end
				if hn1 > n0 + 1e-4 and hn0 < n1 - 1e-4 then segs = subtract(segs, ha0 - .01, ha1 + .01) end
			end
			for _, s in ipairs(segs) do
				if s[2] - s[1] > .1 then
					for _, pr in ipairs(CROWN) do
						local c0, c1 = (side == 1) and (c - pr[3]) or c, (side == 1) and c or (c + pr[3])
						wallBox(w.axis, s[1], s[2], pr[1], pr[2], c0, c1, C.frost, M.Plaster)
					end
				end
			end
		end
	end
end


-- =====================================================================================================
-- TAVAN AYDINLATMASI: asma tavan izgarasi, gomme spot, lineer armatur, WC panelleri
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
	l.Range = (range or 18) * .7
	l.Brightness = (bright or 1) * .7
	NLIGHT = NLIGHT + 1
	l.Color = col or Color3.fromRGB(255, 244, 226)
	l.Shadows = false
	l.Parent = part
end


local function tgrid(r)
	local x0, x1, z0, z1 = r[1], r[2], r[3], r[4]
	local wa = .12
	local bc, bm = C.frost, M.Metal
	gB(x0, x1, CH - .06, CH, z0, z0 + wa, bc, bm)
	gB(x0, x1, CH - .06, CH, z1 - wa, z1, bc, bm)
	gB(x0, x0 + wa, CH - .06, CH, z0 + wa, z1 - wa, bc, bm)
	gB(x1 - wa, x1, CH - .06, CH, z0 + wa, z1 - wa, bc, bm)
	local nx, nz = math.max(2, math.floor((x1 - x0) / 4 + .5)), math.max(2, math.floor((z1 - z0) / 4 + .5))
	local px, pz = (x1 - x0) / nx, (z1 - z0) / nz
	local bw = .1
	local mains = {}
	for i = 1, nx - 1 do
		local x = x0 + i * px
		gB(x - bw / 2, x + bw / 2, CH - .12, CH, z0 + wa, z1 - wa, bc, bm)
		mains[i] = x
	end
	for i = 0, nx - 1 do
		local a = (i == 0) and (x0 + wa) or (mains[i] + bw / 2)
		local b = (i == nx - 1) and (x1 - wa) or (mains[i + 1] - bw / 2)
		for j = 1, nz - 1 do
			local z = z0 + j * pz
			gB(a, b, CH - .08, CH, z - bw / 2, z + bw / 2, bc, bm)
		end
		for j = 0, nz - 1 do
			local za = (j == 0) and (z0 + wa) or (z0 + j * pz + bw / 2)
			local zb = (j == nz - 1) and (z1 - wa) or (z0 + (j + 1) * pz - bw / 2)
			if (i % 3 == 1) and (j % 3 == 1) and not hitsHole(a, b, za, zb, .2) then
				local fr = .14
				gB(a, b, CH - .05, CH, za, za + fr, C.alu, M.Metal)
				gB(a, b, CH - .05, CH, zb - fr, zb, C.alu, M.Metal)
				gB(a, a + fr, CH - .05, CH, za + fr, zb - fr, C.alu, M.Metal)
				gB(b - fr, b, CH - .05, CH, za + fr, zb - fr, C.alu, M.Metal)
				local d = gB(a + fr, b - fr, CH - .03, CH, za + fr, zb - fr, rgb(236, 242, 248), M.Neon, { name = "LightPanel" })
				addLight(d, Enum.NormalId.Bottom, 20, .9, rgb(232, 240, 255))
			end
		end
	end
end
local function downlight(x, z)
	if hitsHole(x - .7, x + .7, z - .7, z + .7, .2) then return end
	CY(cur, CF(), "y", x, CH - .06, z, .06, 1.3, C.chrome, M.Metal)
	local d = CY(cur, CF(), "y", x, CH - .1, z, .04, .9, rgb(240, 244, 250), M.Neon, { name = "Downlight" })
	addLight(d, nil, 18, .9, rgb(236, 242, 255))
end
local function linear(x0, x1, z0, z1)
	if hitsHole(x0, x1, z0, z1, .2) then return end
	gB(x0, x1, CH - .18, CH, z0, z1, C.slate, M.Metal)
	local d = gB(x0 + .08, x1 - .08, CH - .24, CH - .18, z0 + .08, z1 - .08, rgb(236, 242, 250), M.Neon, { name = "LightStrip" })
	addLight(d, nil, 22, 1.0, rgb(236, 242, 255))
end
local function wcpanel(x, z)
	if hitsHole(x - 1.2, x + 1.2, z - 1.2, z + 1.2, .2) then return end
	gB(x - 1.2, x + 1.2, CH - .05, CH, z - 1.2, z - 1.06, C.alu, M.Metal)
	gB(x - 1.2, x + 1.2, CH - .05, CH, z + 1.06, z + 1.2, C.alu, M.Metal)
	gB(x - 1.2, x - 1.06, CH - .05, CH, z - 1.06, z + 1.06, C.alu, M.Metal)
	gB(x + 1.06, x + 1.2, CH - .05, CH, z - 1.06, z + 1.06, C.alu, M.Metal)
	local d = gB(x - 1.06, x + 1.06, CH - .03, CH, z - 1.06, z + 1.06, rgb(236, 242, 250), M.Neon, { name = "LightPanel" })
	addLight(d, Enum.NormalId.Bottom, 18, .8, rgb(236, 242, 255))
end
for name, r in pairs(ROOMS) do
	local x0, x1, z0, z1 = r[1], r[2], r[3], r[4]
	if r.ceil == "grid" then
		tgrid(r)
	elseif r.ceil == "plaster" then
		local nx, nz = math.max(1, math.floor((x1 - x0) / 8)), math.max(1, math.floor((z1 - z0) / 8))
		for i = 0, nx - 1 do
			for j = 0, nz - 1 do
				downlight(x0 + (i + .5) * (x1 - x0) / nx, z0 + (j + .5) * (z1 - z0) / nz)
			end
		end
	elseif r.ceil == "wc" then
		local nx, nz = math.max(1, math.floor((x1 - x0) / 9)), math.max(1, math.floor((z1 - z0) / 9))
		for i = 0, nx - 1 do
			for j = 0, nz - 1 do wcpanel(x0 + (i + .5) * (x1 - x0) / nx, z0 + (j + .5) * (z1 - z0) / nz) end
		end
	elseif r.ceil == "corr" then
		local alongX = (x1 - x0) > (z1 - z0)
		local L = alongX and (x1 - x0) or (z1 - z0)
		local n = math.floor((L - 4) / 11)
		local s0 = (alongX and x0 or z0) + (L - (n * 11 - 5)) / 2
		local cm = alongX and (z0 + z1) / 2 or (x0 + x1) / 2
		for i = 0, n - 1 do
			local a = s0 + i * 11
			if alongX then linear(a, a + 6, cm - .3, cm + .3) else linear(cm - .3, cm + .3, a, a + 6) end
		end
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
local BX, BZ, BT = 75.45, 52.45, 3
barrier(-BX - BT, BX + BT, -2, 26, -BZ - BT, -BZ, "Barrier_S")
barrier(-BX - BT, BX + BT, -2, 26, BZ, BZ + BT, "Barrier_N")
barrier(-BX - BT, -BX, -2, 26, -BZ, BZ, "Barrier_W")
barrier(BX, BX + BT, -2, 26, -BZ, BZ, "Barrier_E")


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
	local k = kit("Vacuum", cf, par, false, o.s or 1.3)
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
	local k = kit("Mop", cf, par, false, o.s or 1.25)
	for i = 0, 15 do
		local a = i * PI / 8
		local r = (.15 + .6) / 2
		k.br(math.sin(a) * r, .02, math.cos(a) * r, .05, .04, .45, ANG(0, a, 0), (i % 2 == 0) and C.offwhite or C.cream, M.Fabric)
	end
	k.cy("y", 0, .04, 0, .12, .32, C.blue, M.Metal)
	k.cy("y", 0, .16, 0, .14, .14, C.blue, M.Metal)
	local hk = k.at(CF(0, .32, 0) * ANG(RAD(8), 0, 0))
	hk.cy("y", 0, 0, 0, 4.2, .06, C.alu, M.Metal)
	hk.cy("y", 0, 4.2, 0, .8, .08, o.col or C.blue, M.Rubber)
	hk.cy("y", 0, 5.0, 0, .05, .05, C.dark, M.Metal)
	hk.b(-.02, .02, 5.05, 5.2, -.06, .06, C.dark, M.Rubber)
	return k.m
end

-- ---------------------------------------------------------------------------------------- tekerlekli paspas kovasi (sikma aparatli)
function OBJ.MopBucket(cf, par, o)
	o = o or {}
	local k = kit("MopBucket", cf, par, false, o.s or 1.25)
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
	local lk = k.at(CF(0, 1.72, .55) * ANG(RAD(20), 0, 0))
	lk.b(-.04, .04, 0, 1.6, -.04, .04, C.dark, M.Metal)
	lk.b(-.3, .3, 1.6, 1.7, -.05, .05, C.black, M.Rubber)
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
	tag(dm, "OfficeDoor")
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
-- v2 TUVALET OBJELERI (detayli, pah kirilmis porselen formlar)
-- =====================================================================================================
-- klozet (duvar z = 0, -Z'ye bakar), kapak kapali; olcek o.s (vars. 1.2)
function OBJ.Toilet(cf, par, o)
	o = o or {}
	local k = kit("Toilet", cf, par, false, o.s or 1.2)
	local ce = C.porcelain
	local sc = o.seat or C.frost
	k.chb(-.45, .45, 0, .08, -1.85, -.55, .2, ce, M.Marble)
	k.chb(-.38, .38, .08, .85, -1.75, -.6, .18, ce, M.Marble)
	k.chb(-.44, -.38, .2, .7, -1.5, -.9, .02, ce, M.Marble)
	k.chb(.38, .44, .2, .7, -1.5, -.9, .02, ce, M.Marble)
	k.chb(-.6, .6, .85, 1.05, -2.1, -.45, .35, ce, M.Marble)
	k.chb(-.68, .68, 1.05, 1.25, -2.25, -.4, .42, ce, M.Marble)
	k.chb(-.72, .72, 1.25, 1.42, -2.32, -.38, .45, ce, M.Marble)
	k.chb(-.73, .73, 1.42, 1.5, -2.34, -.36, .46, C.tileWh, M.Marble)
	k.chb(-.72, .72, 1.5, 1.6, -2.32, -.42, .45, sc, M.Marble)
	k.chb(-.7, .7, 1.6, 1.68, -2.28, -.44, .43, sc, M.Marble)
	k.b(-.48, -.32, 1.5, 1.66, -.42, -.3, C.chrome, M.Metal)
	k.b(.32, .48, 1.5, 1.66, -.42, -.3, C.chrome, M.Metal)
	k.chb(-.5, .5, .85, 1.5, -.36, -.28, .03, ce, M.Marble)
	k.chb(-.85, .85, 1.5, 3.2, -.28, 0, .1, ce, M.Marble)
	k.chb(-.9, .9, 3.2, 3.32, -.33, 0, .1, ce, M.Marble)
	k.cy("y", 0, 3.32, -.16, .03, .32, C.chrome, M.Metal)
	k.b(-.12, -.005, 3.35, 3.37, -.26, -.06, C.chrome, M.Metal)
	k.b(.005, .12, 3.35, 3.365, -.26, -.06, C.chrome, M.Metal)
	-- su beslemesi: kose valf + esnek hortum
	k.b(.5, .66, .9, 1.06, -.22, -.08, C.chrome, M.Metal)
	k.cy("z", .58, .98, -.08, .08, .12, C.chrome, M.Metal)
	k.cy("x", .66, .98, -.15, .08, .06, C.chrome, M.Metal)
	k.b(.74, .82, .95, 1.01, -.18, -.12, C.dark, M.Metal)
	k.cy("y", .58, 1.06, -.15, .44, .05, C.alu, M.Metal)
	return k.m
end

-- pisuar (duvara asili) + bolme
function OBJ.Urinal(cf, par, o)
	o = o or {}
	local k = kit("Urinal", cf, par, false, o.s or 1.1)
	local ce = C.porcelain
	k.chb(-.7, .7, 2.0, 2.2, -1.25, 0, .35, ce, M.Marble)
	k.chb(-.65, .65, 2.2, 4.0, -1.0, 0, .3, ce, M.Marble)
	k.chb(-.62, .62, 4.0, 4.4, -.85, 0, .28, ce, M.Marble)
	k.b(-.33, .33, 2.3, 3.8, -1.02, -1.0, C.tileWh, M.Marble)
	k.cy("y", 0, 2.2, -1.12, .02, .2, C.chrome, M.Metal)
	k.cy("y", 0, 2.22, -1.12, .01, .12, C.alu, M.Metal)
	-- yikama valfi
	k.cy("y", 0, 4.4, -.3, .3, .1, C.chrome, M.Metal)
	k.cy("y", 0, 4.7, -.3, .08, .14, C.chrome, M.Metal)
	k.cy("y", 0, 4.78, -.3, .3, .1, C.chrome, M.Metal)
	k.chb(-.13, .13, 5.08, 5.45, -.42, -.18, .05, C.chrome, M.Metal)
	k.cy("z", 0, 5.3, -.18, .14, .1, C.chrome, M.Metal)
	k.cy("z", 0, 5.3, -.04, .04, .2, C.chrome, M.Metal)
	k.b(.13, .35, 5.24, 5.3, -.33, -.27, C.chrome, M.Metal)
	k.b(-.06, .06, 5.32, 5.38, -.43, -.42, C.dustyR, M.Neon)
	k.b(-.11, -.07, 5.2, 5.26, -.43, -.42, C.black, M.Metal)
	k.cy("x", .65, 3.9, -.5, .03, .1, C.chrome, M.Metal)
	k.cy("x", -.68, 3.9, -.5, .03, .1, C.chrome, M.Metal)
	if o.divider ~= false then
		k.b(1.0, 1.06, 1.6, 5.4, -2.0, -.08, o.col or C.tileB, M.Glass, { tr = .35, ref = .05 })
		k.b(1.0, 1.06, 5.4, 5.48, -2.0, -.08, C.chrome, M.Metal)
		k.b(1.0, 1.06, 1.52, 1.6, -2.0, -.08, C.chrome, M.Metal)
		k.b(1.0, 1.06, 1.52, 5.48, -2.06, -2.0, C.chrome, M.Metal)
		for _, y in ipairs({ 2.3, 4.4 }) do
			k.b(.92, 1.0, y, y + .4, -.15, 0, C.chrome, M.Metal)
			k.b(1.06, 1.14, y, y + .4, -.15, 0, C.chrome, M.Metal)
		end
	end
	return k.m
end

-- lavabo tezgahi + tezgah alti sifonlar + arkadan aydinlatmali ayna
function OBJ.Vanity(cf, par, o)
	o = o or {}
	local k = kit("Vanity", cf, par)
	local W = o.w or 3
	local n = o.n or 2
	local top = o.top or C.slate
	k.b(-W, W, 2.9, 3.1, -2, 0, top, M.Granite)
	k.cy("x", -W, 3.0, -2.1, 2 * W, .2, top, M.Granite)
	k.b(-W, W, 3.1, 3.6, -.1, 0, top, M.Granite)
	k.b(-W + .3, W - .3, 2.5, 2.9, -2, -1.9, top, M.Granite)
	for _, x in ipairs({ -W + .5, 0, W - .5 }) do
		k.b(x - .05, x + .05, 1.8, 2.9, -.15, 0, C.chrome, M.Metal)
		k.b(x - .05, x + .05, 2.75, 2.9, -1.8, -.15, C.chrome, M.Metal)
	end
	for i = 1, n do
		local x = -W + (2 * W) * (i - .5) / n
		-- canak (oval kademeli)
		k.cy("y", x, 3.1, -1.1, .05, .7, C.porcelain, M.Marble)
		k.cy("y", x, 3.15, -1.1, .1, 1.0, C.porcelain, M.Marble)
		k.cy("y", x, 3.25, -1.1, .15, 1.12, C.porcelain, M.Marble)
		k.cy("y", x, 3.4, -1.1, .08, 1.2, C.porcelain, M.Marble)
		k.cy("y", x, 3.48, -1.1, .02, 1.0, rgb(200, 214, 220), M.Marble)
		k.cy("y", x, 3.5, -1.1, .005, .14, C.chrome, M.Metal)
		-- batarya
		k.cy("y", x, 3.1, -.35, .06, .26, C.chrome, M.Metal)
		k.cy("y", x, 3.16, -.35, .84, .12, C.chrome, M.Metal)
		k.cy("z", x, 3.9, -.75, .34, .09, C.chrome, M.Metal)
		k.cy("y", x, 3.78, -.72, .07, .07, C.alu, M.Metal)
		k.b(x - .02, x + .02, 4.0, 4.04, -.42, -.12, C.chrome, M.Metal)
		-- tezgah alti sifon
		k.cy("y", x, 2.2, -1.1, .7, .1, C.chrome, M.Metal)
		k.cy("y", x, 1.95, -1.1, .25, .16, C.chrome, M.Metal)
		k.cy("z", x, 2.03, -1.02, 1.02, .08, C.chrome, M.Metal)
	end
	for i = 1, n + 1 do
		local x = -W + (2 * W) * (i - 1) / n
		x = math.clamp(x, -W + .35, W - .35)
		k.chb(x - .13, x + .13, 3.1, 3.5, -.58, -.32, .05, o.soap or C.tileB, M.Marble)
		k.cy("y", x, 3.5, -.45, .05, .1, C.chrome, M.Metal)
		k.cy("y", x, 3.55, -.45, .07, .12, C.chrome, M.Metal)
		k.b(x - .02, x + .02, 3.58, 3.61, -.62, -.51, C.chrome, M.Metal)
	end
	local mr = k.b(-W + .2, W - .2, 4.4, 7.4, -.14, -.06, rgb(206, 218, 224), M.Glass, { ref = .45, tr = .05, name = "Mirror" })
	mr:SetAttribute("Unbreakable", true)
	k.b(-W + .25, W - .25, 4.45, 7.35, -.06, 0, C.dark, M.Metal)
	k.b(-W + .1, W - .1, 4.38, 4.4, -.12, -.08, C.frost, M.Neon)
	k.b(-W + .1, W - .1, 7.4, 7.42, -.12, -.08, C.frost, M.Neon)
	return k.m
end

-- el kurutma makinesi (duvar z = 0; cf govde ortasi)
function OBJ.HandDryer(cf, par, o)
	o = o or {}
	local k = kit("HandDryer", cf, par)
	k.b(-.55, .55, -.65, .65, -.03, 0, C.dark, M.Metal)
	k.chb(-.5, .5, -.6, .6, -.6, -.03, .12, C.frost, M.Metal)
	k.b(-.36, .36, -.55, .55, -.62, -.6, C.chrome, M.Metal)
	for i = 0, 5 do
		local y = .1 + i * .07
		k.b(-.3, .3, y, y + .04, -.63, -.62, C.dark, M.Metal)
	end
	k.cy("y", 0, -.72, -.32, .12, .25, C.chrome, M.Metal)
	k.cy("y", 0, -.76, -.32, .04, .18, C.dark, M.Metal)
	k.b(-.04, .04, -.4, -.36, -.63, -.62, C.paleBlue, M.Neon)
	for _, s in ipairs({ -1, 1 }) do
		for i = 0, 3 do
			local y = -.3 + i * .15
			local x0 = (s < 0) and -.53 or .5
			k.b(x0, x0 + .03, y, y + .08, -.45, -.18, C.dark, M.Metal)
		end
	end
	k.b(-.2, .2, -.66, -.6, -.6, -.46, C.alu, M.Metal)
	return k.m
end

-- kagit havlu dispenseri (duvar z = 0)
function OBJ.TowelDispenser(cf, par, o)
	o = o or {}
	local k = kit("TowelDispenser", cf, par)
	k.b(-.65, .65, -.85, .85, -.03, 0, C.dark, M.Metal)
	k.chb(-.6, .6, -.8, .8, -.5, -.03, .1, C.frost, M.Metal)
	k.b(-.35, .35, -.2, .4, -.52, -.5, C.slate, M.Metal, { tr = .3 })
	for i = 0, 5 do
		local x = -.3 + i * .1
		k.b(x, x + .09, -.95, -.8, -.35, -.2, C.paper, M.Fabric)
	end
	k.cy("z", 0, .6, -.53, .03, .12, C.chrome, M.Metal)
	k.b(-.45, .45, -.83, -.8, -.5, -.36, C.alu, M.Metal)
	for i = 0, 2 do k.b(.42, .5, -.1 + i * .12, -.04 + i * .12, -.51, -.5, (i == 0) and C.mossP or C.coolGray, M.Metal) end
	k.b(-.55, .55, .8, .83, -.45, -.1, C.alu, M.Metal)
	for _, x in ipairs({ -.45, 0, .45 }) do k.cy("z", x, .7, -.52, .02, .05, C.chrome, M.Metal) end
	return k.m
end

-- cift rulo tuvalet kagitligi + sabunluk (duvar z = 0; cf kutu ortasi)
function OBJ.PaperHolder(cf, par, o)
	o = o or {}
	local k = kit("PaperHolder", cf, par, true)
	k.b(-.75, .75, -.45, .45, -.03, 0, C.dark, M.Metal)
	k.chb(-.7, .7, -.4, .4, -.38, -.03, .08, C.chrome, M.Metal)
	k.b(-.66, .66, -.36, -.3, -.4, -.38, C.alu, M.Metal)
	for _, x in ipairs({ -.35, .35 }) do
		k.cy("x", x - .25, -.55, -.2, .5, .3, C.paper, M.Fabric)
		k.cy("x", x - .27, -.55, -.2, .02, .12, C.alu, M.Metal)
		k.cy("x", x + .25, -.55, -.2, .02, .12, C.alu, M.Metal)
		k.b(x - .2, x + .2, -.95, -.55, -.36, -.35, C.paper, M.Fabric)
		k.b(x - .3, x - .27, -.6, -.4, -.22, -.18, C.chrome, M.Metal)
		k.b(x + .27, x + .3, -.6, -.4, -.22, -.18, C.chrome, M.Metal)
	end
	k.cy("z", 0, 0, -.41, .03, .1, C.slate, M.Metal)
	k.b(-.1, .1, .25, .32, -.39, -.38, C.mossP, M.Metal)
	return k.m
end

-- pedalli hijyen kovasi
function OBJ.SanitaryBin(cf, par, o)
	o = o or {}
	local k = kit("SanitaryBin", cf, par, false, o.s or 1)
	local col = o.col or C.frost
	k.chb(-.42, .42, 0, .06, -.32, .32, .1, C.dark, M.Rubber)
	k.chb(-.4, .4, .06, 1.3, -.3, .3, .12, col, M.Metal)
	k.chb(-.42, .42, 1.3, 1.38, -.32, .32, .12, col, M.Metal)
	k.chb(-.36, .36, 1.38, 1.42, -.26, .26, .1, C.alu, M.Metal)
	k.cy("x", -.42, 1.3, .35, .84, .06, C.alu, M.Metal)
	k.b(-.15, .15, .04, .1, -.48, -.32, C.chrome, M.Metal)
	k.b(-.1, .1, .1, .14, -.46, -.36, C.black, M.Rubber)
	k.b(-.3, .3, .5, .56, -.31, -.3, C.slate, M.Metal)
	return k.m
end

-- WC kabin bolmeleri: ic ice gecmeyen paneller + SABIT, icinden gecilebilen kapilar (acilip kapanmaz)
local function stallSet(xb, xf, bounds, wallFirst, wallLast, pc, dc, toiletYawSign)
	local s = (xf > xb) and 1 or -1
	local fi0, fi1 = math.min(xf, xf - s * .1), math.max(xf, xf - s * .1)
	local pb0, pb1 = math.min(xb, xf - s * .1), math.max(xb, xf - s * .1)
	local TOP = 9.4
	for j = 1, #bounds do
		local isWall = (j == 1 and wallFirst) or (j == #bounds and wallLast)
		if not isWall then
			local b = bounds[j]
			local lo, hi = b - .05, b + .05
			if j == 1 then lo, hi = b, b + .1 elseif j == #bounds then lo, hi = b - .1, b end
			B(cur, CF(), pb0 + ((s > 0) and .1 or 0), pb1 - ((s < 0) and .1 or 0), .9, TOP, lo, hi, pc, M.Metal)
		end
	end
	local zA, zB = bounds[1], bounds[#bounds]
	B(cur, CF(), fi0, fi1, TOP, TOP + .15, zA + (wallFirst and .1 or 0), zB - (wallLast and .1 or 0), C.chrome, M.Metal)
	for j = 1, #bounds - 1 do
		local z0, z1 = bounds[j], bounds[j + 1]
		local zl0 = z0 + ((j == 1 and wallFirst) and .1 or .1)
		local zr1 = z1 - ((j == #bounds - 1 and wallLast) and .1 or .1)
		if j == 1 and not wallFirst then zl0 = z0 + .1 end
		for _, p in ipairs({ { zl0, z0 + .75 }, { z1 - .75, zr1 } }) do
			B(cur, CF(), fi0, fi1, FH + .4, TOP, p[1], p[2], pc, M.Metal)
			B(cur, CF(), fi0 - .03, fi1 + .03, FH, FH + .4, p[1] + .02, p[2] - .02, C.chrome, M.Metal)
		end
		-- sabit kapi: carpismasiz (icinden gecilir), uzun
		local dz0, dz1 = z0 + .8, z1 - .8
		local dm = model("StallDoor", cur)
		local function db(a0, a1, y0, y1, c0, c1, col, mat)
			local p = B(dm, CF(), a0, a1, y0, y1, c0, c1, col, mat, { nc = true })
			return p
		end
		db(fi0, fi1, FH + .7, TOP - .1, dz0, dz1, dc, M.Metal)
		local outer0, outer1 = (s > 0) and fi1 or (fi0 - .04), (s > 0) and (fi1 + .04) or fi0
		local inner0, inner1 = (s > 0) and (fi0 - .02) or fi1, (s > 0) and fi0 or (fi1 + .02)
		db(outer0, outer1, FH + 1.0, FH + 1.12, dz0 + .3, dz1 - .3, C.chrome, M.Metal)
		db(outer0, outer1, TOP - .5, TOP - .38, dz0 + .3, dz1 - .3, C.chrome, M.Metal)
		local hz = (s > 0) and (dz1 - .5) or (dz0 + .5)
		local o2a, o2b = (s > 0) and (fi1 + .04) or (fi0 - .08), (s > 0) and (fi1 + .08) or (fi0 - .04)
		db(outer0, outer1, 4.3, 4.6, hz - .12, hz + .12, C.alu, M.Metal)
		db(o2a, o2b, 4.42, 4.48, hz - .3, hz + .3, C.chrome, M.Metal)
		db(inner0, inner1, 4.3, 4.6, hz - .12, hz + .12, C.alu, M.Metal)
		db(inner0, inner1, 6.6, 6.8, dz0 + 1.0, dz0 + 1.2, C.chrome, M.Metal)
		for _, y in ipairs({ FH + 1.6, TOP - 1.4 }) do
			local hzz = (s > 0) and (dz0 + .05) or (dz1 - .3)
			db(outer0, outer1, y, y + .4, hzz, hzz + .25, C.chrome, M.Metal)
		end
		-- klozet, kagitlik, hijyen kovasi
		local zc = (z0 + z1) / 2
		OBJ.Toilet(CF(xb, FH, zc) * ANG(0, RAD(toiletYawSign * 90), 0), cur)
		local face = (j + 1 == #bounds) and (wallLast and z1 or (z1 - .1)) or (z1 - .05)
		OBJ.PaperHolder(CF(xb + s * 3.4, 3.6, face), cur)
		OBJ.SanitaryBin(CF(xb + s * .65, FH, z0 + .75) * ANG(0, RAD(-toiletYawSign * 90), 0), cur, { s = .9 })
	end
end


-- =====================================================================================================
-- v2 BITKILER: her biri farkli tur, buyuk boy
-- =====================================================================================================
-- canli yesil palet (v5)
local PG = { g1 = rgb(52, 156, 66), g2 = rgb(98, 188, 76), g3 = rgb(30, 124, 58), gy = rgb(146, 192, 70), stem = rgb(84, 134, 62), rib = rgb(160, 212, 128) }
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
		lf.b(-.22, .22, .2, 1.55, -.02, .02, col, M.Fabric)
		lf.tri(0, .2, -.22, -.2, -.02, .02, col, M.Fabric)
		lf.tri(0, .2, .22, -.2, -.02, .02, col, M.Fabric)
		lf.tri(0, 1.55, -.22, .35, -.02, .02, col, M.Fabric)
		lf.tri(0, 1.55, .22, .35, -.02, .02, col, M.Fabric)
		for _, sx in ipairs({ -1, 1 }) do
			local x0, x1 = sx * .3, sx * .95
			lf.b(math.min(x0, x1), math.max(x0, x1), .45, 1.25, -.02, .02, col, M.Fabric)
			lf.tri(x1, 1.25, -sx * .65, .3, -.02, .02, col, M.Fabric)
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
		leafPlate(lf, 1.25 - (i / n) * .4, .8 - (i / n) * .2, .03, (i % 3 == 0) and PG.g3 or PG.g2, M.Fabric, nil, true)
	end
	k.ball(0, top + 5.0 + .12, 0, .24, PG.g2, M.Fabric)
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
		leafPlate(lf, 2.0, .62, .03, (i % 2 == 0) and PG.g1 or PG.g3, M.Fabric, PG.stem)
	end
	-- cicek (gaga): orta sapin ucunda
	local tip = stalk(k, 0, top + .04, 0, 0, 0, 3.0, .07, PG.stem)
	local fl = k.at(tip * CF(0, .04, 0))
	fl.b(-.05, .05, 0, .12, -.05, .05, PG.gy, M.Fabric)
	fl.tri(-.05, .12, .7, .12, -.04, .04, PG.stem, M.Fabric)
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
	k.chb(-.45, .45, top, top + H, -.45, .45, .2, col, M.Fabric)
	k.cy("y", 0, top + H, 0, .12, .72, col, M.Fabric)
	k.cy("y", 0, top + H + .12, 0, .08, .48, col, M.Fabric)
	-- dikey kaburgalar (kol baglantilarinda kesik)
	local function ribZ(z0, z1, y0, y1) k.b(-.04, .04, top + y0, top + y1, z0, z1, rib, M.Fabric) end
	ribZ(-.47, -.45, .2, 4.4); ribZ(.45, .47, .2, 4.4)
	k.b(-.47, -.45, top + .2, top + 1.75, -.04, .04, rib, M.Fabric)
	k.b(-.47, -.45, top + 2.35, top + 4.4, -.04, .04, rib, M.Fabric)
	k.b(.45, .47, top + .2, top + 2.55, -.04, .04, rib, M.Fabric)
	k.b(.45, .47, top + 3.1, top + 4.4, -.04, .04, rib, M.Fabric)
	-- kollar
	k.b(-1.25, -.47, top + 1.8, top + 2.3, -.2, .2, col, M.Fabric)
	k.chb(-1.25, -.8, top + 2.3, top + 3.6, -.22, .22, .08, col, M.Fabric)
	k.cy("y", -1.025, top + 3.6, 0, .08, .36, col, M.Fabric)
	k.b(.47, 1.1, top + 2.6, top + 3.05, -.2, .2, col, M.Fabric)
	k.chb(.65, 1.1, top + 3.05, top + 4.0, -.22, .22, .08, col, M.Fabric)
	k.cy("y", .875, top + 4.0, 0, .08, .36, col, M.Fabric)
	-- diken noktalari (kaburgalarin uzerinde)
	for j = 0, 6 do
		local y = top + .5 + j * .6
		k.b(-.02, .02, y, y + .05, -.5, -.47, sp, M.Fabric)
		k.b(-.02, .02, y + .3, y + .35, .47, .5, sp, M.Fabric)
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
				lk.b(x0, x1, -.05, .05, -.01, .01, (j % 2 == 0) and PG.g2 or PG.g1, M.Fabric)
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
					leafPlate(lf, .62, .15, .02, (s2 % 4 == 1) and PG.g1 or PG.g2, M.Fabric, nil, nil, .14)
				end
			end
			y = y + .05
		end
		for j = 0, 2 do
			local a = ({ .25, PI - .25, (i % 2 == 0) and 0 or PI })[j + 1]
			local lf = k.at(CF(x, y, z) * ANG(0, a, 0) * ANG(RAD((j == 2) and 25 or 50), 0, 0))
			leafPlate(lf, .7, .16, .02, PG.g2, M.Fabric, nil, nil, .12)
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
			fk.b(-wr, wr, 0, L, 0, t, PG.g3, M.Fabric)
			if si > 1 then
				for j = 0, 2 do
					local yj = .05 + j * L / 3
					local ll = (si == 2) and (.14 + j * .025) or (.22 - j * .05)
					local col = ((i + j) % 2 == 0) and PG.g2 or PG.g1
					fk.tri(-wr, yj, -ll, .17, 0, t, col, M.Fabric)
					fk.tri(wr, yj, ll, .17, 0, t, col, M.Fabric)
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
		k.at(f0).cy("y", 0, 0, 0, L, .07, PG.g3, M.Fabric)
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
		lk.b(-.06, .06, 0, h, -.012, .012, (i % 3 == 0) and PG.g3 or PG.g1, M.Fabric)
		lk.b(.06, .075, .1, h - .1, -.012, .012, PG.gy, M.Fabric)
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
					leafPlate(lf, ({ .9, 1.15, 1.25 })[t + 1], .16, .02, ({ PG.g2, PG.g1, PG.gy })[t + 1], M.Fabric, nil, nil, ({ .2, .12, .12 })[t + 1])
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
-- DOSEME / YERLESIM (v2)
-- yon: 0 = guneye (-Z) bakar, 180 = kuzeye, -90 = doguya (+X), 90 = batiya (-X)
-- =====================================================================================================
local function W(x, y, z, yaw) return CF(x, y, z) * ANG(0, RAD(yaw or 0), 0) end
local function R(base, x, y, z, yaw) return base * CF(x, y, z) * ANG(0, RAD(yaw or 0), 0) end
local FURN = Instance.new("Folder")
FURN.Name = "Furniture"
FURN.Parent = MAP
local function room(name) zone(name, FURN) end
local SK = .1 -- supurgelik kalinligi

-- ---------------------------------------------------------------------------------------- is istasyonu (masa 5.6 genis)
local CHAIR_COLS = { C.denim, C.slate, C.navyP, C.seaP, C.mossP, C.duskP }
local PANEL_COLS = { C.denim, C.seaP, C.mossP, C.duskP }
local MUG_COLS = { C.frost, C.tileB, C.seaP, C.coolGray, C.navyP, C.dustyR }
local function workstation(x, z, yaw, idx, pod)
	local base = W(x, FH, z, yaw)
	OBJ.Desk(base, cur, { panel = PANEL_COLS[(pod % #PANEL_COLS) + 1], ped = (idx % 2 == 0) and C.coolGray or C.mist })
	OBJ.Monitor(R(base, 0, 3, .75), cur, { theme = (idx % 4) + 1 })
	OBJ.Keyboard(R(base, 0, 3, -.6), cur, { accent = C.slate, key = C.deep, base = C.coolGray })
	OBJ.Mouse(R(base, 1.65, 3, -.6), cur, { pad = pick({ C.navyP, C.slate, C.deep, C.mossP }, idx + 1), accent = C.paleBlue })
	OBJ.PC(R(base, 1.75, 0, .2), cur, { led = C.paleBlue, col = C.deep })
	local jx = ((idx * 37) % 7 - 3) * .1
	local jy = ((idx * 53) % 41) - 20
	OBJ.Chair(R(base, jx, 0, -3.4, 180 + jy), cur, { col = pick(CHAIR_COLS, idx + pod + 1) })
	local v = idx % 6
	local mc = pick(MUG_COLS, idx + 1)
	if v == 0 then
		OBJ.Mug(R(base, -1.55, 3, -1.05, 20), cur, { col = mc, band = C.slate })
		OBJ.PaperStack(R(base, -2.3, 3, -.45, 6), cur)
		OBJ.PenCup(R(base, -2.35, 3, 1.25, 10), cur, { col = C.slate })
		OBJ.Phone(R(base, 2.2, 3, 1.05, -8), cur)
		OBJ.Stapler(R(base, 2.4, 3, -.95, 15), cur, { col = C.navyP })
	elseif v == 1 then
		OBJ.Notebook(R(base, -2.1, 3, -.6, -12), cur, { col = pick({ C.navyP, C.mossP, C.slate }, idx + 1) })
		OBJ.Binders(R(base, -2.05, 3, 1.1, 0), cur, { n = 4, shift = idx })
		OBJ.DeskLamp(R(base, 2.3, 3, 1.15, 0), cur, { col = C.slate })
		OBJ.Mug(R(base, 2.35, 3, -1.05, -30), cur, { col = mc, band = C.frost })
	elseif v == 2 then
		OBJ.PaperStack(R(base, -2.2, 3, -.35, -4), cur)
		OBJ.Succulent(R(base, -2.35, 3, 1.3, 0), cur, { pot = pick({ C.frost, C.tileB, C.coolGray }, idx + 1) })
		OBJ.PenCup(R(base, 2.35, 3, 1.25, -15), cur, { col = C.navyP })
		OBJ.Calculator(R(base, 2.45, 3, -.75, 0), cur, { accent = C.paleBlue })
	elseif v == 3 then
		OBJ.Scissors(R(base, -2.0, 3, -1.3, 25), cur, { col = C.slate })
		OBJ.Notebook(R(base, -2.2, 3, -.1, 5), cur, { col = C.slate })
		OBJ.PenCup(R(base, -2.35, 3, 1.25, 0), cur, { col = C.mist })
		OBJ.Phone(R(base, 2.2, 3, 1.05, 4), cur, { col = C.deep })
		OBJ.Mug(R(base, 2.35, 3, -.9, 60), cur, { col = mc, drink = C.tea, band = C.frost })
	elseif v == 4 then
		OBJ.PaperStack(R(base, -2.2, 3, -.6, -8), cur)
		OBJ.Pen(R(base, -2.1, 3, -1.45, 10), cur, { col = C.navyP })
		OBJ.Binders(R(base, -2.05, 3, 1.1, 0), cur, { n = 4, shift = idx + 2 })
		OBJ.Succulent(R(base, 2.35, 3, 1.3, 0), cur, { pot = C.frost })
		OBJ.Stapler(R(base, 2.4, 3, -.9, -10), cur, { col = C.slate })
	else
		OBJ.Mug(R(base, -1.55, 3, -1.05, 200), cur, { col = mc, band = C.slate })
		OBJ.Notebook(R(base, -2.3, 3, -.45, -6), cur, { col = C.duskP })
		OBJ.DeskLamp(R(base, -2.3, 3, 1.15, 0), cur, { col = C.coolGray })
		OBJ.PenCup(R(base, 2.35, 3, 1.25, 0), cur, { col = C.slate })
		OBJ.Calculator(R(base, 2.45, 3, -.75, 0), cur, { col = C.deep, accent = C.paleBlue })
	end
	if idx % 3 == 0 then OBJ.TrashBin(R(base, -.3, 0, .6), cur, { s = .7, col = C.slate }) end
end
-- duvar radyatoru (pencere alti)
local function rad(x, z, yaw, w) OBJ.Radiator(W(x, FH, z, yaw), cur, { w = w or 2.6, col = C.frost }) end

-- =====================================================================================================
-- LOBI / RESEPSIYON
-- =====================================================================================================
room("Lobby")
do
	local rc = W(16, FH, -45, 180)
	OBJ.Reception(rc, cur)
	for _, x in ipairs({ 12.5, 19.5 }) do OBJ.Pendant(CF(x, CH - .12, -45), cur, { drop = 2.2 }) end
	OBJ.Monitor(R(rc, -2.2, 3, -.25, 180), cur, { theme = 1 })
	OBJ.Monitor(R(rc, 1.6, 3, -.25, 180), cur, { theme = 3 })
	OBJ.Keyboard(R(rc, -2.2, 3, .55, 180), cur, { key = C.deep, base = C.coolGray })
	OBJ.Mouse(R(rc, -3.85, 3, .55, 180), cur, { pad = C.slate })
	OBJ.Phone(R(rc, 3.4, 3, .3, 180), cur)
	OBJ.PenCup(R(rc, 4.6, 3, -.4, 0), cur, { col = C.slate })
	OBJ.PaperStack(R(rc, -5.05, 3, .4, 80), cur)
	OBJ.Succulent(R(rc, -5.2, 3.95, -1.35, 0), cur, { pot = C.frost })
	OBJ.Succulent(R(rc, 5.2, 3.95, -1.35, 0), cur, { pot = C.tileB })
	OBJ.Mug(R(rc, .1, 3, 1.0, 0), cur, { col = C.frost, band = C.slate })
	OBJ.Chair(R(rc, -1, 0, 3.0, 0), cur, { col = C.slate })
	OBJ.PC(R(rc, -1.0, 0, -.2, 180), cur, { col = C.deep, led = C.paleBlue })
	OBJ.TrashBin(R(rc, 3.2, 0, 0), cur, { s = .95, col = C.slate })
	-- bekleme
	OBJ.Sofa(W(7.5, FH, -31 - 1.45 - SK - .05, 0), cur, { col = C.seaP, cush = C.paleBlue, pillow = C.frost, pillow2 = C.duskP })
	OBJ.CoffeeTable(W(7.5, FH, -36.6), cur)
	OBJ.Sofa(W(2.6, FH, -37.2, -90), cur, { n = 1, col = C.slate, cush = C.coolGray })
	OBJ.Sofa(W(12.6, FH, -37.2, 90), cur, { n = 1, col = C.slate, cush = C.coolGray })
	OBJ.Wardrobe(W(17.8, FH, -31 - 2.0, 0), cur, { col = C.ice, trim = C.coolGray, coat = C.navyP })
	OBJ.Topiary(W(26.5, FH, -48.4), cur, { pot = C.deep, s = 1.1 })
	OBJ.UmbrellaStand(W(31.6, FH, -33.6), cur, { col = C.chrome })
	OBJ.FiddleFig(W(2.0, FH, -33.0), cur, { pot = C.frost, s = 1.2 })
	OBJ.EntranceMat(W(30.5, FH, -41), cur, { w = 2.2, d = 4.2, col = C.slate })
	OBJ.Art(W(0, FH + 7.2, -36.5, -90), cur, { palette = 1, w = 2.2, h = 1.5 })
	OBJ.Art(W(11.25, FH + 6.8, -51, 180), cur, { palette = 3, w = 1.4, h = 1 })
	OBJ.Clock(W(7.5, FH + 10.2, -31, 0), cur, { frame = C.slate, face = C.frost })
	OBJ.Extinguisher(W(0, FH, -40.2, -90), cur)
	OBJ.ACUnit(W(23, FH + 12.3, -51, 180), cur, { drop = 2 })
	for _, x in ipairs({ 6, 16.5, 27 }) do rad(x, -51, 180) end
end

-- =====================================================================================================
-- ASANSOR HOLU
-- =====================================================================================================
room("ElevatorHall")
do
	OBJ.Bench(W(46, FH, -31 - 1.1, 0), cur, { col = C.slate })
	OBJ.Bamboo(W(36.8, FH, -32.6, 0), cur, { pot = C.deep, s = 1.15 })
	OBJ.Monstera(W(46, FH, -46.5), cur, { pot = C.frost, s = 1.05 })
	OBJ.Art(W(46, FH + 7, -51, 180), cur, { palette = 2, w = 2.2, h = 1.5 })
	OBJ.TrashBin(W(56.6, FH, -32.4), cur, { col = C.slate })
	for _, x in ipairs({ 40, 52 }) do rad(x, -51, 180) end
	-- yangin merdiveni kapisi (dekoratif, sabit)
	local fd = model("FireExitDoor", cur)
	local fx0, fx1 = 51.5, 56.5
	B(fd, CF(), fx0, fx0 + .3, FH, 9.2, -31.25, -31, C.slate, M.Metal)
	B(fd, CF(), fx1 - .3, fx1, FH, 9.2, -31.25, -31, C.slate, M.Metal)
	B(fd, CF(), fx0, fx1, 9.2, 9.5, -31.25, -31, C.slate, M.Metal)
	B(fd, CF(), fx0 + .3, fx1 - .3, FH, 9.2, -31.15, -31, C.steel, M.Metal)
	B(fd, CF(), fx0 + .32, (fx0 + fx1) / 2 - .02, FH + .05, 9.15, -31.2, -31.15, C.steel, M.Metal)
	B(fd, CF(), (fx0 + fx1) / 2 + .02, fx1 - .32, FH + .05, 9.15, -31.2, -31.15, C.steel, M.Metal)
	B(fd, CF(), fx0 + .75, fx1 - .75, 3.9, 4.1, -31.32, -31.2, C.chrome, M.Metal)
	B(fd, CF(), fx0 + .6, fx0 + .75, 3.8, 4.2, -31.26, -31.2, C.dark, M.Metal)
	B(fd, CF(), fx1 - .75, fx1 - .6, 3.8, 4.2, -31.26, -31.2, C.dark, M.Metal)
	B(fd, CF(), fx0 + 1, fx0 + 2, 6.5, 8.2, -31.21, -31.2, C.ice, M.Metal, { tr = .3 })
	B(fd, CF(), fx1 - 2, fx1 - 1, 6.5, 8.2, -31.21, -31.2, C.ice, M.Metal, { tr = .3 })
end

-- =====================================================================================================
-- U KORIDORLARI
-- =====================================================================================================
room("U_Corridor")
do
	for _, x in ipairs({ -40, -18 }) do rad(x, -51, 180) end
	OBJ.Bench(W(-29, FH, -51 + 1.1, 180), cur, { col = C.slate })
	OBJ.Art(W(-42, FH + 7, -41, 0), cur, { palette = 4, w = 1.6, h = 1.1 })
	OBJ.Art(W(-18, FH + 7, -41, 0), cur, { palette = 1, w = 1.6, h = 1.1 })
	-- sol kol
	rad(-52, 51, 0)
	OBJ.ArecaPalm(W(-52, FH, 47.2), cur, { pot = C.frost, s = 1.0 })
	OBJ.Bench(W(-57 + 1.1, FH, 15, -90), cur, { col = C.denim })
	OBJ.Art(W(-57, FH + 7, 22, -90), cur, { palette = 2, w = 1.6, h = 1.1 })
	OBJ.Art(W(-47, FH + 7, 10, 90), cur, { palette = 3, w = 1.6, h = 1.1 })
	OBJ.Extinguisher(W(-47, FH, 20, 90), cur)
	OBJ.TrashBin(W(-48.25, FH, 24), cur, { col = C.slate })
	-- sag kol
	rad(-6, 51, 0)
	OBJ.WaterDispenser(W(-1 - .9, FH, 8, 90), cur, { col = C.frost })
	OBJ.TrashBin(W(-1.8, FH, 11), cur, { s = 1.0, col = C.navyP })
	OBJ.Bench(W(-11 + 1.1, FH, 8, -90), cur, { col = C.denim })
	OBJ.FernStand(W(-6, FH, 48.2), cur, { pot = C.deep, s = 1.15 })
	OBJ.Art(W(-11, FH + 7, -6, -90), cur, { palette = 4, w = 1.6, h = 1.1 })
	OBJ.Art(W(-1, FH + 7, -35, 90), cur, { palette = 2, w = 1.6, h = 1.1 })
	OBJ.Clock(W(-1, FH + 10, 40, 90), cur, { frame = C.slate })
end

-- =====================================================================================================
-- T KORIDORLARI
-- =====================================================================================================
room("T_Corridor")
do
	OBJ.WaterDispenser(W(33 - .9, FH, 32.5, 90), cur, { col = C.frost })
	OBJ.TrashBin(W(31.75, FH, 35.5), cur, { col = C.slate })
	OBJ.Bench(W(23 + 1.1, FH, -18, -90), cur, { col = C.slate })
	OBJ.Cactus(W(25.0, FH, -27.6, 90), cur, { pot = C.frost, s = 1.15 })
	OBJ.Art(W(23, FH + 7, 10, -90), cur, { palette = 3, w = 1.6, h = 1.1 })
	OBJ.Art(W(33, FH + 7, -4, 90), cur, { palette = 1, w = 1.6, h = 1.1 })
	OBJ.Extinguisher(W(23, FH, 34, -90), cur)
	for _, x in ipairs({ 10, 28, 46 }) do rad(x, 51, 0) end
	OBJ.Bench(W(19, FH, 51 - 1.1, 0), cur, { col = C.denim })
	OBJ.Bench(W(37, FH, 51 - 1.1, 0), cur, { col = C.denim })
	OBJ.ZZPlant(W(2.6, FH, 47.5), cur, { pot = C.frost, s = 1.3 })
	OBJ.Art(W(10, FH + 7, 41, 180), cur, { palette = 2, w = 1.8, h = 1.2 })
	OBJ.Art(W(40, FH + 7, 41, 180), cur, { palette = 4, w = 1.8, h = 1.2 })
	OBJ.Clock(W(16, FH + 10.2, 41, 180), cur, { frame = C.slate })
end

-- =====================================================================================================
-- CALISMA ODASI (16 masa)
-- =====================================================================================================
room("WorkRoom")
do
	local idx, pod = 0, 0
	for _, cz in ipairs({ 5, 25.5 }) do
		for _, cx in ipairs({ 44.5, 63.5 }) do
			workstation(cx - 2.86, cz - 1.86, 0, idx, pod); idx = idx + 1
			workstation(cx + 2.86, cz - 1.86, 0, idx, pod); idx = idx + 1
			workstation(cx - 2.86, cz + 1.86, 180, idx, pod); idx = idx + 1
			workstation(cx + 2.86, cz + 1.86, 180, idx, pod); idx = idx + 1
			local dc = pick({ C.seaP, C.mossP, C.duskP, C.tealP }, pod + 1)
			OBJ.Divider(W(cx - 2.86, FH + 3, cz), cur, { w = 2.7, col = dc })
			OBJ.Divider(W(cx + 2.86, FH + 3, cz, 180), cur, { w = 2.7, col = dc })
			pod = pod + 1
		end
	end
	OBJ.Wardrobe(W(37.5, FH, 40 - 2.0, 0), cur, { col = C.paleBlue })
	OBJ.Wardrobe(W(70.5, FH, 40 - 2.0, 0), cur, { col = C.paleBlue })
	OBJ.FilingCabinet(W(44, FH, 40 - 1.27 - SK, 0), cur, { col = C.slate })
	OBJ.FilingCabinet(W(46.2, FH, 40 - 1.27 - SK, 0), cur, { col = C.coolGray })
	OBJ.Printer(W(61, FH, 40 - 1.0 - SK, 0), cur, { col = C.frost })
	OBJ.PaperBoxes(W(64.2, FH, 38.5, 0), cur)
	for _, z in ipairs({ 2, 17, 32 }) do rad(74, z, 90) end
	OBJ.SnakePlant(W(36, FH, -4.5), cur, { pot = C.deep, s = 1.6 })
	OBJ.TrashBin(W(72.6, FH, -4.6), cur, { col = C.slate })
	OBJ.Whiteboard(W(34, FH + 6.5, 27, -90), cur)
	OBJ.CorkBoard(W(34, FH + 6.5, 2, -90), cur)
	OBJ.Clock(W(44, FH + 10, -6, 180), cur, { frame = C.slate })
	OBJ.ACUnit(W(40, FH + 12.3, -6, 180), cur, { drop = 2 })
	OBJ.ACUnit(W(68, FH + 12.3, -6, 180), cur, { drop = 2 })
	OBJ.CoatRack(W(37, FH, 8), cur, { coat = C.navyP, col = C.slate })
	OBJ.TrashBin(W(35, FH, 20.5), cur, { col = C.slate })
end

-- =====================================================================================================
-- MUTFAK / DINLENME
-- =====================================================================================================
room("Kitchen")
do
	local kr = W(58, FH, -30 + SK, 180)
	OBJ.KitchenRun(kr, cur, { l = 16, sink = -2 })
	OBJ.Microwave(R(kr, 5, 3.05, -1.0, 0), cur, { col = C.frost })
	OBJ.Pitcher(R(kr, 2.0, 3.05, -1.2, 0), cur)
	OBJ.Mug(R(kr, 3.0, 3.05, -1.3, 40), cur, { col = C.frost })
	OBJ.Mug(R(kr, 3.5, 3.05, -1.1, 140), cur, { col = C.seaP })
	OBJ.Fridge(W(68.6, FH, -30 + SK, 180), cur)
	OBJ.CoffeeStation(W(44, FH, -30 + SK + 1.0, 180), cur, { col = C.slate })
	OBJ.Mug(R(W(44, FH, -30 + SK + 1.0, 180), .9, 3, -.5, 30), cur, { col = C.frost })
	for _, t in ipairs({ { 44.5, -18.5 }, { 60, -18.5 } }) do
		OBJ.DiningTable(W(t[1], FH, t[2]), cur, { r = 1.7 })
		OBJ.Pendant(CF(t[1], CH - .12, t[2]), cur, { drop = 2.8 })
		OBJ.CafeChair(W(t[1], FH, t[2] + 2.5, 0), cur)
		OBJ.CafeChair(W(t[1], FH, t[2] - 2.5, 180), cur)
		OBJ.CafeChair(W(t[1] + 2.5, FH, t[2], 90), cur, { seat = C.seaP })
		OBJ.CafeChair(W(t[1] - 2.5, FH, t[2], -90), cur, { seat = C.seaP })
		OBJ.Mug(W(t[1] + .5, FH + 3, t[2] - .3, 15), cur, { col = C.frost })
	end
	OBJ.Wardrobe(W(39, FH, -7 - 2.0, 0), cur, { col = C.tealP })
	OBJ.Wardrobe(W(68.5, FH, -7 - 2.0, 0), cur, { col = C.tealP })
	for _, z in ipairs({ -24, -13 }) do rad(74, z, 90) end
	OBJ.Clock(W(34, FH + 10, -12, -90), cur, { frame = C.slate })
	OBJ.Art(W(34, FH + 7, -26, -90), cur, { palette = 3, w = 1.6, h = 1.1 })
end

-- =====================================================================================================
-- FOTOKOPI / MALZEME ODASI
-- =====================================================================================================
room("CopyRoom")
do
	for i, x in ipairs({ 4, 11, 18 }) do
		local b = W(x, FH, 40 - 1.03 - SK, 0)
		OBJ.Shelving(b, cur, { col = C.steel })
		for j, y in ipairs({ .4, 2.2, 4.0, 5.8 }) do
			if (i + j) % 2 == 0 then
				OBJ.ArchiveBoxes(R(b, 0, y, 0, 0), cur, { lids = { C.kraft, C.frost, C.kraft } })
			else
				OBJ.Binders(R(b, -1.9, y, 0, 0), cur, { n = 6, shift = i + j, small = false })
				OBJ.Binders(R(b, .5, y, 0, 0), cur, { n = 6, shift = i + j + 3, small = false })
			end
		end
	end
	OBJ.Printer(W(5, FH, 14 + 1.0 + SK, 180), cur, { col = C.frost })
	OBJ.Printer(W(10.5, FH, 14 + 1.0 + SK, 180), cur, { col = C.coolGray })
	OBJ.Wardrobe(W(18.4, FH, 14 + 2.0, 180), cur, { col = C.lavP })
	OBJ.Shredder(W(1.2, FH, 33.5, -90), cur)
	local tb = W(11, FH, 34, 0)
	OBJ.Desk(tb, cur, { w = 3, pedestal = false, top = C.frost })
	OBJ.PaperStack(R(tb, -1.5, 3, 0, 10), cur)
	OBJ.PaperStack(R(tb, .2, 3, .3, -6), cur)
	OBJ.Stapler(R(tb, 1.6, 3, -.6, 20), cur, { col = C.slate })
	OBJ.Scissors(R(tb, 2.2, 3, .8, -30), cur, { col = C.slate })
	OBJ.PaperBoxes(W(18.6, FH, 34.5, 90), cur)
	OBJ.TrashBin(W(8, FH, 15.2), cur, { col = C.slate })
end

-- =====================================================================================================
-- TOPLANTI ODASI
-- =====================================================================================================
room("Meeting")
do
	local t = W(-29, FH, 35.5, 90)
	OBJ.MeetingTable(t, cur, { l = 9, d = 3, top = C.oakP })
	for _, z in ipairs({ 31.85, 39.15 }) do OBJ.Pendant(CF(-29, CH - .12, z), cur, { drop = 2.4 }) end
	for i, z in ipairs({ 28.2, 31.85, 35.5, 39.15, 42.8 }) do
		OBJ.Chair(W(-34.5, FH, z, -90 + ((i * 7) % 9) - 4), cur, { col = C.duskP })
		OBJ.Chair(W(-23.5, FH, z, 90 + ((i * 5) % 9) - 4), cur, { col = C.duskP })
	end
	OBJ.Chair(W(-29, FH, 23.4, 180), cur, { col = C.slate })
	OBJ.Chair(W(-29, FH, 47.6, 0), cur, { col = C.slate })
	OBJ.Laptop(R(t, -5.5, 3, -1.6, 0), cur, { theme = 2 })
	OBJ.Laptop(R(t, 3.2, 3, 1.7, 180), cur, { theme = 3, col = C.deep })
	OBJ.Notebook(R(t, -2.2, 3, 1.8, 10), cur, { col = C.navyP })
	OBJ.Notebook(R(t, 6.0, 3, -1.8, 170), cur, { col = C.slate })
	OBJ.Pen(R(t, -1.3, 3, 1.9, 75), cur, { col = C.slate })
	OBJ.Pitcher(R(t, 0, 3, -1.0, 0), cur)
	OBJ.Mug(R(t, -1.0, 3, -1.1, 0), cur, { col = C.frost })
	OBJ.Mug(R(t, 1.0, 3, -1.15, 90), cur, { col = C.frost })
	OBJ.WallTV(W(-29, FH + 7.2, 51, 0), cur, { drop = 6.6 })
	OBJ.Projector(W(-29, CH, 28, 180), cur)
	OBJ.Whiteboard(W(-29, FH + 6.5, 20, 180), cur)
	local sb = W(-46 + .9 + SK, FH, 45, -90)
	OBJ.Sideboard(sb, cur, { col = C.slate, top = C.oakP })
	OBJ.Pitcher(R(sb, -1.8, 3, 0, 0), cur)
	for i = 0, 2 do OBJ.Mug(R(sb, -.6 + i * .6, 3, .1, 90), cur, { col = C.frost }) end
	OBJ.Wardrobe(W(-12 - 2.0, FH, 44, 90), cur, { col = C.duskP })
	OBJ.Dracaena(W(-43.2, FH, 23.0), cur, { pot = C.frost, s = 1.2 })
	for _, x in ipairs({ -38, -20 }) do rad(x, 51, 0) end
	OBJ.Clock(W(-46, FH + 10, 27, -90), cur, { frame = C.slate })
	OBJ.ACUnit(W(-40, FH + 12.3, 20, 180), cur, { drop = 2 })
end

-- =====================================================================================================
-- ARSIV
-- =====================================================================================================
room("Archive")
do
	local SY = { .4, 2.2, 4.0, 5.8, 7.6 }
	local i = 0
	for _, z in ipairs({ -30, -20, -10, 0, 10 }) do
		for _, x in ipairs({ -35.7, -29.5, -23.3 }) do
			i = i + 1
			local b = W(x, FH, z, 0)
			OBJ.Shelving(b, cur, { col = (i % 2 == 0) and C.steel or C.navyP })
			for j, y in ipairs(SY) do
				if (i * 3 + j) % 4 == 0 then
					OBJ.Binders(R(b, -1.9, y, 0, 0), cur, { n = 6, shift = i + j, small = false })
					OBJ.ArchiveBoxes(R(b, .9, y, 0, 0), cur, { lids = { C.kraft, C.kraft, C.kraft } })
				elseif (i + j) % 5 ~= 0 then
					OBJ.ArchiveBoxes(R(b, 0, y, 0, 0), cur, { lids = { pick({ C.kraft, C.frost }, i + j), C.kraft, pick({ C.slate, C.kraft }, i * j) } })
				end
			end
		end
	end
	local d = W(-40, FH, 16, 0)
	OBJ.Desk(d, cur, { panel = C.slate })
	OBJ.Monitor(R(d, 0, 3, .75), cur, { theme = 2 })
	OBJ.Keyboard(R(d, 0, 3, -.6), cur, { key = C.deep, base = C.coolGray })
	OBJ.Mouse(R(d, 1.65, 3, -.6), cur, { pad = C.slate })
	OBJ.PC(R(d, 1.75, 0, .2), cur, { col = C.deep, led = C.paleBlue })
	OBJ.Chair(R(d, 0, 0, -3.4, 175), cur, { col = C.slate })
	OBJ.Binders(R(d, -2.05, 3, 1.1), cur, { n = 4 })
	OBJ.Wardrobe(W(-20, FH, 19 - 2.0, 0), cur, { col = C.mist })
	OBJ.StepLadder(W(-43.5, FH, -25, 90), cur, { cap = C.slate })
	OBJ.PaperBoxes(W(-15.5, FH, 4.6, 90), cur)
	OBJ.Clock(W(-46, FH + 10.5, 5, -90), cur, { frame = C.slate })
end

-- =====================================================================================================
-- MUDUR ODASI
-- =====================================================================================================
room("Manager")
do
	local d = W(-67, FH, 25, 90)
	OBJ.ExecDesk(d, cur, { col = C.ashW, inlay = C.slate })
	OBJ.Pendant(CF(-67, CH - .12, 25), cur, { drop = 2.5 })
	OBJ.Laptop(R(d, -.6, 3.11, -.6, 0), cur, { theme = 4 })
	OBJ.DeskLamp(R(d, 3.6, 3.1, 1.25, 0), cur, { col = C.chrome })
	OBJ.Phone(R(d, 2.8, 3.11, -.6, 10), cur, { col = C.deep })
	OBJ.PenCup(R(d, -3.7, 3.1, 1.2, 0), cur, { col = C.slate })
	OBJ.Notebook(R(d, 1.4, 3.11, -.9, -15), cur, { col = C.navyP })
	OBJ.Pen(R(d, .2, 3.11, -1.3, 20), cur, { col = C.slate })
	OBJ.Mug(R(d, -2.6, 3.11, -.9, 140), cur, { col = C.frost })
	OBJ.Binders(R(d, -3.95, 3.1, .05, 0), cur, { n = 3, shift = 4 })
	OBJ.Chair(R(d, 0, 0, -3.25, 180), cur, { exec = true, col = C.slate })
	OBJ.Chair(W(-61.5, FH, 22.8, 90), cur, { col = C.seaP })
	OBJ.Chair(W(-61.5, FH, 27.2, 90), cur, { col = C.seaP })
	OBJ.Bookshelf(W(-74 + .8 + SK, FH, 45, -90), cur, { seed = 23, back = C.navyP })
	OBJ.Bookshelf(W(-74 + .8 + SK, FH, 25, -90), cur, { seed = 14, back = C.slate })
	OBJ.Sofa(W(-71.5, FH, 39, -90), cur, { n = 1, col = C.slate })
	OBJ.SnakePlant(W(-72.6, FH, 49.6), cur, { pot = C.deep, s = 1.4, seed = 9 })
	OBJ.CoffeeTable(W(-67.3, FH, 39, 90), cur)
	OBJ.Sofa(W(-63.1, FH, 39, 90), cur, { n = 1, col = C.slate })
	OBJ.Wardrobe(W(-58 - 2.0, FH, 46.5, 90), cur, { col = C.ashW, trim = C.woodD })
	OBJ.CoatRack(W(-60.5, FH, 19.6), cur, { coat = C.deep, col = C.woodD })
	rad(-66, 51, 0); rad(-74, 34, -90)
	OBJ.Art(W(-66, FH + 7, 18, 180), cur, { palette = 4, w = 2.2, h = 1.5 })
	OBJ.Clock(W(-58, FH + 10, 26, 90), cur, { frame = C.woodD })
	OBJ.ACUnit(W(-66, FH + 12.3, 18, 180), cur, { drop = 2 })
	OBJ.TrashBin(W(-71.4, FH, 20.0), cur, { s = 1.0, col = C.slate })
end

-- =====================================================================================================
-- BILGI ISLEM (SUNUCU) ODASI
-- =====================================================================================================
room("ITRoom")
do
	for _, x in ipairs({ -72.4, -70.0, -67.6, -65.2, -62.8 }) do OBJ.ServerRack(W(x, FH, -19 + 1.2 + SK, 180), cur) end
	local d = W(-66, FH, 17 - 1.86 - SK, 0)
	OBJ.Desk(d, cur, { w = 3.5, panel = C.slate })
	OBJ.Monitor(R(d, -1.35, 3, .75, 8), cur, { theme = 4 })
	OBJ.Monitor(R(d, 1.35, 3, .75, -8), cur, { theme = 2 })
	OBJ.Keyboard(R(d, 0, 3, -.6), cur, { key = C.deep, base = C.coolGray })
	OBJ.Mouse(R(d, 1.65, 3, -.6), cur, { pad = C.deep })
	OBJ.PC(R(d, 2.4, 0, .2), cur, { col = C.deep, led = C.paleBlue })
	OBJ.Chair(R(d, 0, 0, -3.4, 170), cur, { col = C.deep })
	OBJ.Wardrobe(W(-74 + 2.0, FH, 5, -90), cur, { col = C.coolGray })
	OBJ.FilingCabinet(W(-58 - 1.27 - SK, FH, 10, 90), cur, { col = C.deep })
	OBJ.FilingCabinet(W(-58 - 1.27 - SK, FH, 12.2, 90), cur, { col = C.slate })
	OBJ.PowerStrip(R(d, -1.0, 0, 1.3, 0), cur)
	rad(-74, -1, -90)
	OBJ.ACUnit(W(-66, FH + 12.3, 17, 0), cur, { drop = 2 })
end

-- =====================================================================================================
-- DEPO
-- =====================================================================================================
room("Storage")
do
	for i, x in ipairs({ -70.8, -64.6 }) do
		local b = W(x, FH, -20 - 1.03 - SK, 0)
		OBJ.Shelving(b, cur, { col = C.steel })
		for j, y in ipairs({ .4, 2.2, 4.0, 5.8 }) do
			OBJ.ArchiveBoxes(R(b, 0, y, 0, 0), cur, { lids = { C.kraft, C.kraft, C.frost } })
		end
	end
	OBJ.Wardrobe(W(-74 + 2.0, FH, -46, -90), cur, { col = C.concL, trim = C.slate })
	OBJ.CleaningCart(W(-62.4, FH, -27.5, 90), cur, { col = C.slate })
	OBJ.Vacuum(W(-70.5, FH, -26, -90), cur, { col = C.slate })
	OBJ.StepLadder(W(-60.8, FH, -36, 0), cur, { cap = C.slate })
	OBJ.PaperBoxes(W(-70.6, FH, -38.2, 0), cur)
	rad(-74, -36, -90)
end

-- =====================================================================================================
-- TEMIZLIK DOLABI (kuzeydogu)
-- =====================================================================================================
room("Closet")
do
	OBJ.Wardrobe(W(74 - 2.0, FH, 46, 90), cur, { col = C.concL, trim = C.slate })
	OBJ.CleaningCart(W(66.5, FH, 42.3, 0), cur, { col = C.slate })
	OBJ.MopBucket(W(65, FH, 49.2, 0), cur)
	OBJ.Mop(W(68.2, FH, 49.9, 0), cur, { col = C.slate })
end

-- =====================================================================================================
-- TUVALETLER
-- =====================================================================================================
room("WomenWC")
do
	stallSet(22, 15, { -30, -23.6, -17.2, -10.8 }, true, false, C.lavP, C.duskP, 1)
	OBJ.Vanity(W(6.5, FH, -9, 0), cur, { w = 3, n = 2, top = C.slate, soap = C.lavP })
	OBJ.HandDryer(W(0, FH + 4.6, -12.2, -90), cur)
	OBJ.TowelDispenser(W(0, FH + 4.8, -27, -90), cur)
	OBJ.TrashBin(W(11.2, FH, -10.6), cur, { s = 1.0, col = C.chrome })
	OBJ.MopBucket(W(2.6, FH, -27.6, 0), cur)
	OBJ.Mop(W(5.4, FH, -28.9, 180), cur, { col = C.slate })
end
room("MenWC")
do
	stallSet(0, 7, { .2, 6.6, 13 }, false, true, C.tileB, C.navyP, -1)
	for _, x in ipairs({ 4, 7.5, 11 }) do OBJ.Urinal(W(x, FH, -8, 180), cur, { col = C.tileB }) end
	OBJ.Vanity(W(22, FH, 9.5, 90), cur, { w = 3, n = 2, top = C.deep, soap = C.tileB })
	OBJ.HandDryer(W(22, FH + 4.6, -5, 90), cur)
	OBJ.TowelDispenser(W(15, FH + 4.8, -8, 180), cur)
	OBJ.TrashBin(W(20.8, FH, -6.8), cur, { s = 1.0, col = C.chrome })
end


-- =====================================================================================================
-- DIS MEKAN: ofisin bulundugu gokdelen (alt katlar), sokaklar, elektrik direkleri ve cevre binalar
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
						CY(par, cf, "x", xa, ys + 3.27, zf - .06, xb - xa, .14, pc2, M.Metal)
						CY(par, cf, "z", xa + .06, ys + 3.27, d, zf - .13 - d, .14, pc2, M.Metal)
						CY(par, cf, "z", xb - .06, ys + 3.27, d, zf - .13 - d, .14, pc2, M.Metal)
						local cz = d + 1.5
						if rnd() < .5 then
							local cx = xa + 1.2
							CY(par, cf, "y", cx, ys, cz, 1.1, 1.1, C.slate, M.Concrete)
							BALL(par, cf, cx, ys + 1.1 + .8, cz, 1.6, C.leaf, M.LeafyGrass, { nc = true })
						end
						if rnd() < .55 then
							local cx = xa + 3.4
							B(par, cf, cx - .4, cx + .4, ys + 1.2, ys + 1.3, cz - .4, cz + .4, C.frost, M.Metal)
							B(par, cf, cx - .4, cx + .4, ys + 1.3, ys + 2.4, cz + .32, cz + .4, C.frost, M.Metal)
							for _, c in ipairs({ { -.34, -.34 }, { .28, -.34 }, { -.34, .28 }, { .28, .28 } }) do
								B(par, cf, cx + c[1], cx + c[1] + .06, ys, ys + 1.2, cz + c[2], cz + c[2] + .06, C.dark, M.Metal)
							end
							local tx = xa + 4.9
							CY(par, cf, "y", tx, ys, cz, .08, .7, C.dark, M.Metal)
							CY(par, cf, "y", tx, ys + .08, cz, 1.52, .1, C.dark, M.Metal)
							CY(par, cf, "y", tx, ys + 1.6, cz, .06, 1.2, C.frost, M.Marble)
						end
						if rnd() < .35 then
							B(par, cf, xb - 1.7, xb - .5, ys, ys + 1.5, d + .3, d + 1.0, C.frost, M.Metal)
							CY(par, cf, "z", xb - 1.1, ys + .75, d + 1.0, .03, 1.0, C.dark, M.Metal)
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
			CY(m, cf, "y", fx, 2.6, 0, .1, 1.5, C.dark, M.Metal)
			CY(m, cf, "y", fx, 2.7, 0, .12, .35, C.steel, M.Metal)
			for _, zz in ipairs({ -.55, -.3, .3, .55 }) do B(m, cf, fx - .7, fx + .7, 2.7, 2.73, zz - .02, zz + .02, C.dark, M.Metal) end
		end
		B(m, cf, -1.6, 1.6, .6, 2.2, -1.3, -1.2, C.coolGray, M.Metal)
		for q = 0, 5 do B(m, cf, 1.6, 1.64, .6 + q * .28, .72 + q * .28, -1.0, 1.0, C.coolGray, M.Metal) end
		CY(m, cf, "x", -2.0, 1.0, .6, .4, .22, C.dark, M.Rubber)
		CY(m, cf, "y", -2.11, 0, .6, .89, .22, C.dark, M.Rubber)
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
		CY(m, cf, "y", 0, .4, 0, h * .6, .5, C.alu, M.Metal)
		CY(m, cf, "y", 0, .4 + h * .6, 0, h * .4, .25, C.alu, M.Metal)
		BALL(m, cf, 0, .4 + h + .3, 0, .6, C.red, M.Neon)
		B(m, cf, .25, 1.4, .4 + h * .45, .4 + h * .45 + .2, -.06, .06, C.alu, M.Metal)
		CY(m, cf, "x", 1.4, .4 + h * .45 + .1, 0, .1, 1.2, C.frost, M.Metal)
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
		CY(m, CF(), "y", x, y, z, 1.4, .35, C.steel, M.Metal)
		CY(m, CF(), "y", x, y + 1.4, z, .12, .7, C.steel, M.Metal)
		CY(m, CF(), "y", x, y + 1.52, z, .1, .4, C.steel, M.Metal)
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

	-- -------------------------------------------------------------------- 1) bizim gokdelen (alt katlar)
	do
		local T = model("OfficeTower", EXT)
		local yb, yt = SW, -1.2
		B(T, CF(), -74.4, 74.4, yb, yt, -51.4, 51.4, C.facade, M.Limestone, { name = "TowerCore" })
		local nfl = 11
		local gh = 16.2
		local fh = (yt - yb - gh - 2) / nfl
		local o = { gh = gh, fh = fh, bt = 3.6, d = .6, pw = 1.3, bay = 6.5, col = C.facade, mat = M.Limestone, pier = C.ice,
			gcol = C.slate, crown = C.facadeD, lit = .2, mull = false }
		for _, f in ipairs({ { -75, 75, -51.4, 51.4, "S" }, { -75, 75, -51.4, 51.4, "N" }, { -74.4, 74.4, -51.4, 51.4, "E" }, { -74.4, 74.4, -51.4, 51.4, "W" } }) do
			local cf, L = F(f[1], f[2], f[3], f[4], f[5])
			modern(T, cf, L, yb, yt, o)
		end
		-- giris sacagi (guney)
		local cf = F(-75, 75, -51.4, 51.4, "S")
		B(T, cf, 60, 90, yb + 12, yb + 12.8, .6, 9, C.steel, M.Metal)
		B(T, cf, 60, 90, yb + 11.9, yb + 12, 1.2, 8.4, LIT[2], M.Neon)
		B(T, cf, 60, 90, yb + 12.8, yb + 13.3, 8.6, 9, C.chrome, M.Metal)
		for _, x in ipairs({ 61.5, 88 }) do CY(T, cf, "y", x, yb, 8, 11.9, .6, C.chrome, M.Metal) end
	end

	-- -------------------------------------------------------------------- 2) zemin: asfalt, kaldirimlar, cizgiler
	local G = model("Ground", EXT)
	B(G, CF(), -520, 520, GY - 2, GY, -520, 520, rgb(58, 60, 64), M.Asphalt, { name = "Asphalt" })
	local XS = { { -510, -400 }, { -370, -280 }, { -250, -120 }, { -90, 90 }, { 120, 250 }, { 280, 370 }, { 400, 510 } }
	local ZS = { { -510, -400 }, { -370, -257 }, { -227, -97 }, { -67, 67 }, { 97, 227 }, { 257, 370 }, { 400, 510 } }
	for ix, xs in ipairs(XS) do
		for iz, zs in ipairs(ZS) do
			if not (ix == 4 and iz == 4) then
				B(G, CF(), xs[1], xs[2], GY, SW, zs[1], zs[2], C.concL, M.Pavement)
			end
		end
	end
	-- bizim blok: kaldirim + giris meydani (kule tabani bu plakaya oturur)
	B(G, CF(), -90, 90, GY, SW - .6 + .6, -67, 67, C.concL, M.Pavement, { name = "Plaza" })
	-- yol cizgileri (orta kesik cizgi) + yaya gecitleri
	local function dashes(axis, c, a0, a1)
		local p = a0 + 12
		while p + 4 <= a1 - 12 do
			if axis == "z" then B(G, CF(), c - .2, c + .2, GY, GY + .04, p, p + 4, C.frost, M.Concrete)
			else B(G, CF(), p, p + 4, GY, GY + .04, c - .2, c + .2, C.frost, M.Concrete) end
			p = p + 10
		end
	end
	for _, c in ipairs({ -105, 105 }) do
		for _, zs in ipairs({ { -227, -97 }, { -67, 67 }, { 97, 227 } }) do dashes("z", c, zs[1], zs[2]) end
	end
	for _, c in ipairs({ -82, 82 }) do
		for _, xs in ipairs({ { -250, -120 }, { -90, 90 }, { 120, 250 } }) do dashes("x", c, xs[1], xs[2]) end
	end
	local function zebra(axis, c0, c1, a0, a1)
		local p = a0 + 1
		while p + 1.4 <= a1 - 1 do
			if axis == "x" then B(G, CF(), p, p + 1.4, GY, GY + .04, c0, c1, C.frost, M.Concrete)
			else B(G, CF(), c0, c1, GY, GY + .04, p, p + 1.4, C.frost, M.Concrete) end
			p = p + 2.8
		end
	end
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			local xr0, xr1 = (sx < 0) and -120 or 90, (sx < 0) and -90 or 120
			local zr0, zr1 = (sz < 0) and -97 or 67, (sz < 0) and -67 or 97
			-- x yonlu yolu kesen gecit (blok kenari boyunca)
			if sz < 0 then zebra("x", -65, -59, xr0, xr1) else zebra("x", 59, 65, xr0, xr1) end
			if sx < 0 then zebra("z", -88, -82, zr0, zr1) else zebra("z", 82, 88, zr0, zr1) end
		end
	end

	-- -------------------------------------------------------------------- 3) elektrik direkleri + teller
	local P = model("UtilityPoles", EXT)
	local PH = 30
	local function pole(x, z, arms, tr, lampDir)
		local m = model("Pole", P)
		CY(m, CF(), "y", x, SW, z, PH, .9, rgb(92, 78, 66), M.Wood)
		local tops = {}
		for ai, ax in ipairs(arms) do
			local y = SW + PH - 3 - (ai - 1) * 2.2
			local cf = CF(x, y, z) * ANG(0, (ax == "x") and 0 or PI / 2, 0)
			B(m, cf, -3.2, -.46, 0, .35, -.18, .18, rgb(80, 66, 56), M.Wood)
			B(m, cf, .46, 3.2, 0, .35, -.18, .18, rgb(80, 66, 56), M.Wood)
			local t = {}
			for _, ox in ipairs({ -2.7, -1.3, 1.3, 2.7 }) do
				CY(m, cf, "y", ox, .35, 0, .12, .08, C.dark, M.Metal)
				CY(m, cf, "y", ox, .47, 0, .06, .3, C.lgray, M.Marble)
				CY(m, cf, "y", ox, .53, 0, .1, .18, C.lgray, M.Marble)
				CY(m, cf, "y", ox, .63, 0, .06, .3, C.lgray, M.Marble)
				CY(m, cf, "y", ox, .69, 0, .06, .16, C.lgray, M.Marble)
				t[#t + 1] = cf * CF(ox, .75, 0)
			end
			tops[ax] = t
		end
		if tr then
			CY(m, CF(), "y", x + 1.2, SW + PH - 10, z, 2.4, 1.4, C.steel, M.Metal)
			B(m, CF(), x + .46, x + .5, SW + PH - 9.4, SW + PH - 8.6, z - .2, z + .2, C.deep, M.Metal)
			CY(m, CF(), "y", x + 1.2, SW + PH - 7.6, z, .3, .5, C.dark, M.Metal)
			CY(m, CF(), "y", x + 1.2, SW + PH - 7.3, z, .1, 1.5, C.steel, M.Metal)
			CY(m, CF(), "y", x + .9, SW + PH - 7.2, z, .4, .14, C.lgray, M.Marble)
			CY(m, CF(), "y", x + 1.5, SW + PH - 7.2, z, .4, .14, C.lgray, M.Marble)
			for q = 0, 3 do B(m, CF(), x + 1.9, x + 2.0, SW + PH - 9.8 + q * .5, SW + PH - 9.6 + q * .5, z - .3, z + .3, C.steel, M.Metal) end
		elseif lampDir then
			local cf = CF(x, SW + PH - 9, z) * lampDir
			B(m, cf, -.12, .12, 0, .22, -4.2, -.46, C.dark, M.Metal)
			B(m, cf, -.4, .4, -.25, 0, -4.6, -3.3, C.dark, M.Metal)
			B(m, cf, -.32, .32, -.3, -.25, -4.5, -3.4, LIT[3], M.Neon)
		end
		return tops
	end
	local function wire(a, b)
		local pa, pb = a.Position, b.Position
		local d = (pb - pa).Magnitude
		local mid = (pa + pb) / 2
		mk(V(.08, .08, d), CF(mid + V(0, .07, 0), pb + V(0, .07, 0)), C.black, M.Metal, { nc = true, nq = true }, P)
	end
	-- bizim blok cevresi (kaldirim cizgisi)
	local px0, px1, pz0, pz1 = -86, 86, -63.5, 63.5
	local route = {}
	local function addLine(xa, za, xb, zb, nseg)
		for i = 0, nseg - 1 do route[#route + 1] = { xa + (xb - xa) * i / nseg, za + (zb - za) * i / nseg } end
	end
	addLine(px0, pz0, px1, pz0, 5); addLine(px1, pz0, px1, pz1, 4); addLine(px1, pz1, px0, pz1, 5); addLine(px0, pz1, px0, pz0, 4)
	local tops = {}
	for i, p in ipairs(route) do
		local prev = route[(i - 2) % #route + 1]
		local nxt = route[i % #route + 1]
		local d1 = (math.abs(p[1] - prev[1]) > .1) and "x" or "z"
		local d2 = (math.abs(p[1] - nxt[1]) > .1) and "x" or "z"
		-- kol hatta dik: x yonlu hat -> kol z boyunca
		local function armFor(d) return (d == "x") and "z" or "x" end
		local arms = { armFor(d2) }
		if d1 ~= d2 then arms[2] = armFor(d1) end
		local ld
		if d1 == d2 then
			if math.abs(p[2] - pz0) < .1 then ld = ANG(0, 0, 0)
			elseif math.abs(p[2] - pz1) < .1 then ld = ANG(0, PI, 0)
			elseif math.abs(p[1] - px0) < .1 then ld = ANG(0, -PI / 2, 0)
			else ld = ANG(0, PI / 2, 0) end
		end
		tops[i] = { t = pole(p[1], p[2], arms, i % 4 == 2, (i % 2 == 1) and ld or nil), d1 = armFor(d1), d2 = armFor(d2) }
	end
	for i = 1, #route do
		local j = i % #route + 1
		local ax = tops[i].d2
		local ta, tb = tops[i].t[ax], tops[j].t[ax]
		if ta and tb then
			for k2 = 1, 4 do
				-- kollar ayni yonde degilse ters sirali eslesir
				wire(ta[k2], tb[k2])
			end
		end
	end

	-- sokak lambalari (karsi kaldirimlar)
	local SL = model("StreetLights", EXT)
	local function streetLamp(x, z, yaw)
		local m = model("StreetLamp", SL)
		local cf = CF(x, SW, z) * ANG(0, RAD(yaw), 0)
		CY(m, cf, "y", 0, 0, 0, .2, 1.3, C.deep, M.Metal)
		CY(m, cf, "y", 0, .2, 0, 1.0, 1, C.deep, M.Metal)
		B(m, cf, -.25, .25, .4, .9, -.52, -.5, C.dark, M.Metal)
		CY(m, cf, "y", 0, 1.2, 0, .3, .7, C.deep, M.Metal)
		CY(m, cf, "y", 0, 1.5, 0, 13.7, .45, C.deep, M.Metal)
		CY(m, cf, "y", 0, 15.2, 0, .2, .6, C.deep, M.Metal)
		CY(m, cf, "y", 0, 15.4, 0, 1.8, .45, C.deep, M.Metal)
		B(m, cf, -.3, .3, 17.2, 17.5, -4.6, .3, C.deep, M.Metal)
		B(m, cf, -.55, .55, 16.85, 17.2, -4.9, -3.3, C.dark, M.Metal)
		B(m, cf, -.45, .45, 16.79, 16.85, -4.8, -3.4, LIT[3], M.Neon)
	end
	for x = -78, 78, 39 do
		streetLamp(x, -98.5, 180); streetLamp(x, 98.5, 0)
	end
	for z = -52, 52, 34.6 do
		streetLamp(-121.5, z, -90); streetLamp(121.5, z, 90)
	end
	-- meydan agaclari (direklerin arasinda)
	local TR = model("PlazaTrees", EXT)
	for _, p in ipairs({ { -81.5, -47 }, { -81.5, -16 }, { -81.5, 16 }, { -81.5, 47 }, { 81.5, -47 }, { 81.5, -16 }, { 81.5, 16 }, { 81.5, 47 }, { -34, 59 }, { 0, 59 }, { 34, 59 } }) do
		OBJ.Tree(CF(p[1], SW, p[2]) * ANG(0, p[1] * .1, 0), TR, { s = .9, rot = p[2] * .05 })
	end

	-- -------------------------------------------------------------------- 4) cevre binalar
	local CITY = {
		-- yakin halka (bize bakan cephe cok detayli)
		{ name = "S_Brick", -84, -4, -150, -103, h = 125, col = rgb(150, 136, 130), mat = M.Brick, faces = { N = { s = "brick", fire = 4 }, E = "plain", W = "plain" },
			roof = { { "tank", -22, 8, 3 }, { "tank", -12, 12, 2.4 }, { "ad", 14, -4, 180, 28, 11 }, { "ac", -28, -12 }, { "ac", -20, -14, 90 }, { "stair", 28, 14, 0 } } },
		{ name = "S_Tower", 4, 84, -165, -103, h = 225, col = C.facade, mat = M.Limestone, pier = C.ice, faces = { N = { s = "modern", balc = { 1, 5, 9 } }, W = "plain", E = "plain" },
			roof = { { "stair", -20, 0, 0 }, { "ant", 10, 6, 22 }, { "ac", 22, -10 }, { "ac", 22, 10 } }, avi = true },
		{ name = "N_Tower", -84, -8, 103, 160, h = 200, col = rgb(196, 200, 204), mat = M.Concrete, pier = C.frost, faces = { S = { s = "modern", balc = { 2, 6 } }, E = "plain", W = "plain" },
			roof = { { "stair", 0, 0, 90 }, { "ant", -20, 10, 18 }, { "tank", 20, 6, 2.8 } }, avi = true, wallAd = { "E", .5, 40, 30, 16 } },
		{ name = "N_Brick", 0, 84, 103, 150, h = 110, col = rgb(122, 118, 122), mat = M.Brick, faces = { S = { s = "brick", fire = 2, stone = C.ice }, W = "plain", E = "plain" },
			roof = { { "tank", -26, 10, 3.2 }, { "tank", 28, 12, 2.6 }, { "ad", 0, -6, 0, 32, 12 }, { "ac", 12, 12 }, { "ac", -10, 14, 90 }, { "stair", 30, -10, 90 } } },
		{ name = "E_Brick", 126, 180, -61, -4, h = 145, col = rgb(168, 160, 150), mat = M.Brick, faces = { W = { s = "brick", fire = 2 }, N = "plain", S = "plain" },
			roof = { { "tank", 10, -14, 3 }, { "ad", -8, 6, 90, 30, 11 }, { "ac", 14, 16 }, { "stair", 16, -2, 0 } } },
		{ name = "E_Glass", 126, 175, 4, 61, h = 240, col = rgb(78, 98, 116), mat = M.Metal, fin = C.chrome, faces = { W = "curtain", N = "curtain", S = "curtain" },
			roof = { { "stair", 0, 0, 0 }, { "ant", 10, 14, 20 } }, avi = true },
		{ name = "W_Tower", -180, -126, -61, -6, h = 255, col = rgb(176, 184, 190), mat = M.Concrete, pier = C.frost, faces = { E = { s = "modern", balc = { 1, 4 } }, N = "plain", S = "plain" },
			roof = { { "stair", 0, 0, 0 }, { "ant", -12, 10, 24 } }, avi = true },
		{ name = "W_Brick", -175, -126, 2, 61, h = 135, col = rgb(140, 146, 150), mat = M.Brick, faces = { E = { s = "brick", fire = 3, stone = C.frost }, N = "plain", S = "plain" },
			roof = { { "tank", -10, 12, 3.2 }, { "tank", -12, -14, 2.4 }, { "ad", 10, 2, -90, 30, 12 }, { "ac", 0, 20 }, { "stair", -16, -2, 0 } } },
		-- arka siralar + kose bloklari (orta detay)
		{ name = "S_Back1", -84, -10, -221, -158, h = 170, col = rgb(92, 112, 128), mat = M.Metal, fin = C.frost, faces = { N = "curtain" }, roof = { { "stair", 0, 0, 0 } } },
		{ name = "S_Back2", 0, 84, -221, -173, h = 270, col = rgb(186, 186, 180), mat = M.Limestone, faces = { N = "plain" }, roof = { { "ant", 0, 0, 26 } }, avi = true },
		{ name = "N_Back1", -84, -20, 168, 221, h = 290, col = rgb(70, 88, 104), mat = M.Metal, fin = C.chrome, faces = { S = "curtain" }, roof = { { "ant", 0, 0, 30 } }, avi = true },
		{ name = "N_Back2", -2, 84, 158, 221, h = 160, col = rgb(150, 140, 136), mat = M.Brick, faces = { S = { s = "brick" } }, roof = { { "tank", 0, 0, 3 }, { "ac", 20, 10 } } },
		{ name = "E_Back", 188, 244, -61, 61, h = 300, col = rgb(190, 194, 196), mat = M.Concrete, pier = C.ice, faces = { W = "modern" }, roof = { { "ant", 0, 20, 30 }, { "stair", 0, -10, 90 } }, avi = true },
		{ name = "W_Back", -244, -190, -61, 61, h = 190, col = rgb(84, 104, 118), mat = M.Metal, fin = C.ice, faces = { E = "curtain" }, roof = { { "stair", 0, 0, 90 } } },
		{ name = "SW_1", -244, -190, -221, -103, h = 230, col = rgb(170, 176, 180), mat = M.Concrete, faces = { E = "plain", N = "plain" }, roof = { { "ant", 0, 0, 20 } }, avi = true },
		{ name = "SW_2", -180, -126, -200, -103, h = 100, col = rgb(136, 128, 126), mat = M.Brick, faces = { N = { s = "brick" }, E = { s = "brick" } }, roof = { { "tank", 0, 10, 3 }, { "ac", -10, -10 } } },
		{ name = "SE_1", 126, 186, -221, -103, h = 190, col = rgb(180, 186, 190), mat = M.Limestone, pier = C.frost, faces = { N = "modern", W = "plain" }, roof = { { "stair", 0, 0, 0 }, { "tank", 14, 20, 3 } } },
		{ name = "SE_2", 196, 244, -221, -130, h = 330, col = rgb(66, 84, 100), mat = M.Metal, fin = C.frost, faces = { N = "curtain", W = "curtain" }, roof = { { "ant", 0, 0, 34 } }, avi = true },
		{ name = "NW_1", -244, -180, 103, 221, h = 150, col = rgb(156, 150, 146), mat = M.Brick, faces = { E = { s = "brick" }, S = { s = "brick" } }, roof = { { "tank", 0, 0, 3.2 }, { "tank", 10, 30, 2.6 }, { "ac", -10, -30 } } },
		{ name = "NW_2", -170, -126, 103, 190, h = 260, col = rgb(186, 190, 194), mat = M.Concrete, pier = C.ice, faces = { E = "modern", S = "plain" }, roof = { { "ant", 0, 0, 22 } }, avi = true },
		{ name = "NE_1", 126, 190, 103, 170, h = 215, col = rgb(96, 116, 130), mat = M.Metal, fin = C.chrome, faces = { W = "curtain", S = "curtain" }, roof = { { "stair", 0, 0, 0 } }, avi = true },
		{ name = "NE_2", 200, 244, 103, 221, h = 120, col = rgb(144, 140, 140), mat = M.Brick, faces = { W = { s = "brick" }, S = { s = "brick" } }, roof = { { "tank", 0, -20, 3 }, { "ad", 0, 20, 90, 26, 10 } } },
	}
	local EXTRAS = {
		S_Brick = { sky = 2, vent = 5, duct = 2, dish = 1, gravel = 3 },
		N_Brick = { sky = 2, vent = 4, duct = 1, dish = 2, solar = 3, gravel = 2 },
		E_Brick = { sky = 1, vent = 4, duct = 2, dish = 1, gravel = 3 },
		W_Brick = { sky = 2, vent = 5, duct = 1, solar = 2, gravel = 2 },
		SW_2 = { sky = 1, vent = 3, gravel = 3 }, NW_1 = { vent = 3, duct = 1, solar = 2 },
		NE_2 = { sky = 1, vent = 3, dish = 1, gravel = 2 }, N_Back2 = { vent = 3, duct = 2, gravel = 2 },
		S_Back1 = { vent = 2, duct = 2 },
	}
	for i, b in ipairs(CITY) do
		b.extras = EXTRAS[b.name]
		if i > 8 then b.simple = true; b.mull = false end
		building(b)
	end

	-- -------------------------------------------------------------------- sokak mobilyasi
	local SF = model("StreetFurniture", EXT)
	-- meydan banklari
	for _, p in ipairs({ { 80, 0, -90 }, { 80, 31.75, -90 }, { 80, -31.75, -90 }, { -80, 0, 90 }, { -80, 31.75, 90 }, { -80, -31.75, 90 },
		{ 17.2, 58.5, 180 }, { -17.2, 58.5, 180 } }) do
		OBJ.Bench(CF(p[1], SW, p[2]) * ANG(0, RAD(p[3]), 0), SF, { col = C.slate })
	end
	-- yangin muslukleri
	local function hydrant(x, z)
		local m = model("Hydrant", SF)
		CY(m, CF(), "y", x, SW, z, .2, .9, C.deep, M.Metal)
		CY(m, CF(), "y", x, SW + .2, z, 1.6, .6, rgb(168, 52, 48), M.Metal)
		CY(m, CF(), "y", x, SW + 1.8, z, .15, .72, rgb(168, 52, 48), M.Metal)
		CY(m, CF(), "y", x, SW + 1.95, z, .25, .42, rgb(168, 52, 48), M.Metal)
		CY(m, CF(), "y", x, SW + 2.2, z, .1, .14, C.chrome, M.Metal)
		CY(m, CF(), "x", x + .3, SW + 1.2, z, .25, .26, C.chrome, M.Metal)
		CY(m, CF(), "x", x - .55, SW + 1.2, z, .25, .26, C.chrome, M.Metal)
	end
	hydrant(85, 40); hydrant(-85, -40); hydrant(40, 64.5); hydrant(-60, -64.5)
	-- trafik isiklari (kose direkleri, yola uzanan kol)
	local function signal(x, z, armDir)
		local m = model("TrafficSignal", SF)
		CY(m, CF(), "y", x, SW, z, .8, .8, C.deep, M.Metal)
		CY(m, CF(), "y", x, SW + .8, z, 14.2, .5, C.deep, M.Metal)
		local f = CF(x, SW + 15, z) * ANG(0, armDir, 0)
		B(m, f, -.3, .3, 0, .3, -10, .3, C.deep, M.Metal)
		B(m, f, -.45, .45, -2.7, 0, -9.3, -8.7, C.dark, M.Metal)
		B(m, f, -.65, .65, -2.9, .0, -8.7, -8.62, C.black, M.Metal)
		for i, c in ipairs({ C.red, rgb(60, 50, 30), rgb(30, 54, 40) }) do
			local yy = -.45 - (i - 1) * .85
			CY(m, f, "z", 0, yy, -9.36, .06, .6, c, (i == 1) and M.Neon or M.Metal)
			B(m, f, -.36, .36, yy + .3, yy + .36, -9.66, -9.3, C.dark, M.Metal)
		end
		B(m, CF(), x - .8, x - .25, SW + 8, SW + 9.6, z - .4, z + .4, C.dark, M.Metal)
		B(m, CF(), x - .85, x - .8, SW + 8.9, SW + 9.4, z - .3, z + .3, rgb(236, 230, 214), M.Neon)
	end
	signal(88.6, 65.6, 0); signal(-88.6, -65.6, PI); signal(88.6, -65.6, PI / 2); signal(-88.6, 65.6, -PI / 2)
	-- rogar kapaklari
	for _, p in ipairs({ { 108, -30 }, { 108, 30 }, { -102, -20 }, { -102, 40 }, { -40, 85 }, { 40, 79 }, { -30, -79 }, { 50, -85 } }) do
		CY(SF, CF(), "y", p[1], GY, p[2], .04, 2.2, C.dark, M.Metal)
	end
	-- otobus duragi (yazisiz)
	do
		local m = model("BusShelter", SF)
		local x0, x1, z0, z1 = -31, -23, -101.6, -99
		for _, x in ipairs({ x0, x1 - .2 }) do
			B(m, CF(), x, x + .2, SW, SW + 7.5, z0, z0 + .2, C.deep, M.Metal)
			B(m, CF(), x, x + .2, SW, SW + 7.5, z1 - .2, z1, C.deep, M.Metal)
		end
		B(m, CF(), x0 - .3, x1 + .3, SW + 7.5, SW + 7.8, z0 - .3, z1 + .4, C.deep, M.Metal)
		B(m, CF(), x0 - .2, x1 + .2, SW + 7.42, SW + 7.5, z0 + .3, z1 - .3, LIT[2], M.Neon)
		B(m, CF(), x0 + .2, x1 - .2, SW + .4, SW + 7.2, z0 + .05, z0 + .15, C.ice, M.Metal, { tr = .4 })
		B(m, CF(), x0 + .05, x0 + .15, SW + .4, SW + 7.2, z0 + .2, z1 - .9, C.ice, M.Metal, { tr = .4 })
		B(m, CF(), x0 + 1.5, x1 - 1.5, SW + 1.5, SW + 1.7, z0 + .3, z0 + 1.2, C.alu, M.Metal)
		for _, x in ipairs({ x0 + 1.8, x1 - 1.9 }) do B(m, CF(), x, x + .1, SW, SW + 1.5, z0 + .6, z0 + .8, C.deep, M.Metal) end
		B(m, CF(), x1 - 1.2, x1 - .4, SW + .4, SW + 6.4, z0 + .15, z0 + .35, C.paleBlue, M.Neon)
	end
	-- giris saksilari
	for _, sx in ipairs({ -1, 1 }) do
		local m = model("Planter", SF)
		local cx, cz = sx * 22, -58
		B(m, CF(), cx - 2.5, cx + 2.5, SW, SW + 1.6, cz - 1.5, cz + 1.5, C.deep, M.Granite)
		B(m, CF(), cx - 2.6, cx + 2.6, SW + 1.6, SW + 1.8, cz - 1.6, cz + 1.6, C.brass, M.Metal)
		B(m, CF(), cx - 2.3, cx + 2.3, SW + 1.8, SW + 1.84, cz - 1.3, cz + 1.3, C.soil, M.Ground)
		for q = -1, 1 do
			BALL(m, CF(), cx + q * 1.4, SW + 1.84 + .6, cz, 1.2, (q == 0) and C.leaf2 or C.leaf, M.LeafyGrass, { nc = true })
		end
	end

	-- uzak halka: sade kuleler (kat bantlari + rastgele isikli pencereler)
	local FAR = model("FarCity", EXT)
	local FCOL = { { rgb(170, 176, 180), M.Concrete }, { rgb(84, 100, 116), M.Metal }, { rgb(150, 142, 136), M.Brick }, { rgb(190, 190, 184), M.Limestone }, { rgb(110, 124, 136), M.Metal } }
	for ix, xs in ipairs(XS) do
		for iz, zs in ipairs(ZS) do
			if ix == 1 or ix == 2 or ix == 6 or ix == 7 or iz == 1 or iz == 2 or iz == 6 or iz == 7 then
				local x0, x1, z0, z1 = xs[1] + 6, xs[2] - 6, zs[1] + 6, zs[2] - 6
				local split = (x1 - x0 > 70) and (rnd() < .7)
				local parts = split and { { x0, (x0 + x1) / 2 - 3, z0, z1 }, { (x0 + x1) / 2 + 3, x1, z0, z1 } } or { { x0, x1, z0, z1 } }
				for _, q in ipairs(parts) do
					local fc = FCOL[1 + math.floor(rnd() * #FCOL)]
					local h = 90 + math.floor(rnd() * 260)
					local b = { name = "Far", q[1], q[2], q[3], q[4], h = h, col = fc[1], mat = fc[2], parapet = false, faces = {}, avi = h > 250 }
					-- merkeze bakan cepheler
					local cx, cz = (q[1] + q[2]) / 2, (q[3] + q[4]) / 2
					if math.abs(cx) > 270 then b.faces[(cx > 0) and "W" or "E"] = "plain" end
					if math.abs(cz) > 250 then b.faces[(cz > 0) and "S" or "N"] = "plain" end
					b.lit = .6
					local bm = building(b)
					bm.Parent = FAR
					-- tepe kornisi
					local top = GY + h
					B(bm, CF(), q[1], q[2], top, top + 1.2, q[3], q[4], C.coolGray, M.Concrete)
				end
			end
		end
	end
end)() end


-- =====================================================================================================
-- HAVALANDIRMA KANALLARI (tavan ustu labirent). R6: 5 stud boy, 4 stud omuz genisligi
--   ic olcu: 4.6 genis x 5.6 yuksek. Girisler: toplanti odasi + calisma odasi (duvar dibi, gorunmez
--   tirmanma merdiveni = seffaf TrussPart). Asansor kabinine yalnizca kanaldan inilir.
-- =====================================================================================================
zone("Vents")
;(function()
	local Y0, YF, YC, YT = WH, WH + .2, WH + 5.8, WH + 6.1
	local HW = 2.3
	local GALV, GALVD, SEAM = rgb(150, 156, 162), rgb(112, 118, 124), rgb(132, 138, 144)
	for _, r in ipairs(VENT.floor) do B(cur, CF(), r[1], r[2], Y0, YF, r[3], r[4], GALVD, M.Diamond, { name = "VentFloor" }) end
	for _, r in ipairs(VENT.roof) do B(cur, CF(), r[1], r[2], YC, YT, r[3], r[4], GALVD, M.Diamond, { name = "VentTop" }) end
	for _, r in ipairs(VENT.walls) do B(cur, CF(), r[1], r[2], Y0, YT, r[3], r[4], GALVD, M.Diamond, { name = "VentWall" }) end
	local lampAt = {}
	-- ek yeri bantlari (duvar + tavan ic yuzleri)
	for _, s in ipairs(VENT.seams) do
		local p, c = s[2], s[3]
		local near = false
		for _, q in ipairs(lampAt) do
			if s[1] == 1 and math.abs(q[2] - c) < 1 and q[1] > p - .6 and q[1] < p + .75 then near = true end
			if s[1] == 0 and math.abs(q[1] - c) < 1 and q[2] > p - .6 and q[2] < p + .75 then near = true end
		end
		if not near then
			if s[1] == 1 then
				B(cur, CF(), p, p + .15, YF, YC, c - HW, c - HW + .04, SEAM, M.Diamond)
				B(cur, CF(), p, p + .15, YF, YC, c + HW - .04, c + HW, SEAM, M.Diamond)
				B(cur, CF(), p, p + .15, YC - .04, YC, c - HW + .04, c + HW - .04, SEAM, M.Diamond)
			else
				B(cur, CF(), c - HW, c - HW + .04, YF, YC, p, p + .15, SEAM, M.Diamond)
				B(cur, CF(), c + HW - .04, c + HW, YF, YC, p, p + .15, SEAM, M.Diamond)
				B(cur, CF(), c - HW + .04, c + HW - .04, YC - .04, YC, p, p + .15, SEAM, M.Diamond)
			end
		end
	end

	local function truss(x0, z0, ybot, h)
		local t = Instance.new("TrussPart")
		t.Size = V(2, h, 2)
		t.CFrame = O * CF(x0 + 1, ybot + h / 2, z0 + 1)
		t.Anchored = true
		t.Transparency = 1
		t.CastShadow = false
		t.Name = "VentLadder"
		t.Parent = cur
		made = made + 1
		return t
	end
	-- yere dusmus izgara kapak (cf zeminde)
	local function fallenCover(cf, w)
		local m = model("FallenVentCover", cur)
		local h = w / 2
		B(m, cf, -h, h, 0, .12, -h, -h + .16, C.frost, M.Metal)
		B(m, cf, -h, h, 0, .12, h - .16, h, C.frost, M.Metal)
		B(m, cf, -h, -h + .16, 0, .12, -h + .16, h - .16, C.frost, M.Metal)
		B(m, cf, h - .16, h, 0, .12, -h + .16, h - .16, C.frost, M.Metal)
		local n = 8
		local sp = (w - .32) / n
		for i = 0, n - 1 do
			local z = -h + .16 + i * sp + sp * .25
			B(m, cf, -h + .16, h - .16, 0, .07, z, z + sp * .5, C.ice, M.Metal)
		end
		for _, c in ipairs({ { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }) do
			CY(m, cf, "y", c[1] * (h - .08), .12, c[2] * (h - .08), .02, .08, C.dark, M.Metal)
		end
		return m
	end
	local function screws(cf)
		for _, p in ipairs({ { .3, .2 }, { -.6, .9 }, { 1.1, -.4 } }) do
			CY(cur, cf, "y", p[1], 0, p[2], .05, .07, C.chrome, M.Metal)
		end
	end
	local function dust(x0, x1, z0, z1)
		B(cur, CF(), x0, x1, FH, FH + .01, z0, z1, rgb(150, 150, 146), M.Fabric, { tr = .45, nc = true })
	end
	-- tavan acikliginin oda tarafi cercevesi (duvar tarafi haric)
	local function frame(h, skip)
		local x0, x1, z0, z1 = h[1], h[2], h[3], h[4]
		local f, y0 = .15, CH - .06
		if skip ~= "z0" then B(cur, CF(), x0 - f, x1 + f, y0, CH, z0 - f, z0, C.lgray, M.Metal) end
		if skip ~= "z1" then B(cur, CF(), x0 - f, x1 + f, y0, CH, z1, z1 + f, C.lgray, M.Metal) end
		local za, zb = (skip == "z0") and z0 or z0, (skip == "z1") and z1 or z1
		if skip ~= "x0" then B(cur, CF(), x0 - f, x0, y0, CH, za, zb, C.lgray, M.Metal) end
		if skip ~= "x1" then B(cur, CF(), x1, x1 + f, y0, CH, za, zb, C.lgray, M.Metal) end
	end
	-- kanal tabanindaki izgaralar (odaya bakar, ustunden yurunur)
	local function liner(h, skip)
		local x0, x1, z0, z1, t = h[1], h[2], h[3], h[4], .12
		if skip ~= "z0" then B(cur, CF(), x0, x1, CH, WH, z0, z0 + t, C.dark, M.Metal) end
		if skip ~= "z1" then B(cur, CF(), x0, x1, CH, WH, z1 - t, z1, C.dark, M.Metal) end
		local za, zb = (skip == "z0") and z0 or (z0 + t), (skip == "z1") and z1 or (z1 - t)
		if skip ~= "x0" then B(cur, CF(), x0, x0 + t, CH, WH, za, zb, C.dark, M.Metal) end
		if skip ~= "x1" then B(cur, CF(), x1 - t, x1, CH, WH, za, zb, C.dark, M.Metal) end
	end
	local function screws4(h)
		local f = .075
		for _, c in ipairs({ { h[1] - f, h[3] - f }, { h[2] + f, h[3] - f }, { h[1] - f, h[4] + f }, { h[2] + f, h[4] + f } }) do
			CY(cur, CF(), "y", c[1], CH - .08, c[2], .02, .07, C.chrome, M.Metal)
		end
	end
	for _, h in ipairs(VENT.holes) do
		if h[5] == "grille" then
			-- kanal tabaninda uzerinde yurunen cubuklar
			local x = h[1] + .1
			while x + .1 <= h[2] - .05 do
				B(cur, CF(), x, x + .1, Y0 + .06, YF, h[3], h[4], C.dark, M.Metal)
				x = x + .3
			end
			-- tavan acikligi: kaplama + egik panjur kanatlari + cerceve + vidalar
			liner(h)
			local zl = h[4] - h[3] - .26
			local sx = h[1] + .12 + .2
			while sx + .2 <= h[2] - .12 do
				BR(cur, CF(), sx, CH + .2, (h[3] + h[4]) / 2, .25, .03, zl, ANG(0, 0, RAD(35)), C.frost, M.Metal)
				sx = sx + .3
			end
			B(cur, CF(), (h[1] + h[2]) / 2 - .04, (h[1] + h[2]) / 2 + .04, CH + .02, CH + .06, h[3] + .12, h[4] - .12, C.lgray, M.Metal)
			frame(h)
			screws4(h)
		end
	end
	-- giris 1: toplanti odasi (guney duvari z = 20)
	do
		local h = VENT.holes[1]
		frame(h, "z0")
		liner(h, "z0")
		truss(-17, 20.25, FH, 18)
		fallenCover(CF(-20.9, FH, 22.7) * ANG(0, RAD(23), 0), 3.8)
		screws(CF(-19.6, FH, 24.6))
		dust(-14.6, -13.6, 24.6, 25.4)
		for i, sc in ipairs({ { -16.8, 3.0 }, { -15.3, 5.4 }, { -16.4, 8.1 }, { -15.1, 10.6 }, { -16.2, 12.6 } }) do
			B(cur, CF(), sc[1], sc[1] + .5, sc[2], sc[2] + .12, 20, 20.01, rgb(90, 92, 98), M.Fabric, { tr = .5, nc = true })
		end
	end
	-- giris 2: calisma odasi (dogu dis duvari x = 74)
	do
		local h = VENT.holes[2]
		frame(h, "x1")
		liner(h, "x1")
		truss(71.65, 9, FH, 18)
		fallenCover(CF(71.0, FH, 13.6) * ANG(0, RAD(10), 0), 3.0)
		screws(CF(68.0, FH, 14.8))
		dust(69.0, 69.9, 16.2, 16.9)
		for i, sc in ipairs({ { 9.4, 3.2 }, { 10.6, 5.6 }, { 9.6, 8.3 }, { 10.8, 10.9 }, { 9.8, 12.8 } }) do
			B(cur, CF(), 73.99, 74, sc[2], sc[2] + .12, sc[1], sc[1] + .5, rgb(90, 92, 98), M.Fabric, { tr = .5, nc = true })
		end
	end

	-- gorunur servis merdiveni (duvara monte; tirmanma = icindeki gorunmez truss)
	local function wallLadder(xc, zw, dir, ytop)
		local function Z(a, b) if dir > 0 then return zw + a, zw + b else return zw - b, zw - a end end
		local m = model("ServiceLadder", cur)
		for _, sx in ipairs({ -.8, .68 }) do
			local z0, z1 = Z(.32, .44)
			B(m, CF(), xc + sx, xc + sx + .12, FH + .06, ytop, z0, z1, C.slate, M.Metal)
			for _, y in ipairs({ 2.0, 7.0, 12.0 }) do
				local a0, a1 = Z(0, .32)
				B(m, CF(), xc + sx + .03, xc + sx + .09, y, y + .12, a0, a1, C.slate, M.Metal)
			end
			local f0, f1 = Z(.26, .5)
			B(m, CF(), xc + sx - .04, xc + sx + .16, FH, FH + .06, f0, f1, C.black, M.Rubber)
		end
		local y = FH + .9
		while y < ytop - .3 do
			local z0, z1 = Z(.34, .42)
			B(m, CF(), xc - .68, xc + .68, y, y + .08, z0, z1, C.alu, M.Metal)
			y = y + .9
		end
	end
	-- giris 3: depo (guney dis duvari z = -51) - gorunur merdivenli
	do
		local h = VENT.holes[11]
		frame(h, "z0")
		liner(h, "z0")
		truss(-69, -50.7, FH, 18)
		wallLadder(-68, -51, 1, YF + 1.2)
		fallenCover(CF(-67.0, FH, -44.2) * ANG(0, RAD(18), 0), 3.4)
		screws(CF(-64.2, FH, -42.5))
		dust(-63.8, -62.8, -40.8, -40.0)
	end
	-- giris 4: arsiv (guney duvari z = -40) - gorunur merdivenli
	do
		local h = VENT.holes[12]
		frame(h, "z0")
		liner(h, "z0")
		truss(-36, -39.75, FH, 18)
		wallLadder(-35, -40, 1, YF + 1.2)
		fallenCover(CF(-39.6, FH, -37.4) * ANG(0, RAD(-12), 0), 3.4)
		screws(CF(-38.0, FH, -34.2))
		dust(-41.4, -40.4, -34.6, -33.8)
	end

	-- ------------------------------------------------------------------ asansor kabini (kapilar kapali; tavan kapagindan girilir)
	local cz0, cz1 = -49.9, -43.1
	local cx0, cx1 = 59, 65.5
	local cab = model("ElevatorCab", cur)
	B(cab, CF(), cx0, cx1 + .3, 0, FH, cz0 - .3, cz1 + .3, C.deep, M.Granite)
	B(cab, CF(), cx1, cx1 + .3, FH, 10.1, cz0 - .3, cz1 + .3, C.coolGray, M.Metal)
	B(cab, CF(), cx0, cx1, FH, 10.1, cz0 - .3, cz0, C.coolGray, M.Metal)
	B(cab, CF(), cx0, cx1, FH, 10.1, cz1, cz1 + .3, C.coolGray, M.Metal)
	local hatch = VENT.holes[3]
	for _, p in ipairs(cutRect({ cx0, cx1, cz0, cz1 }, { hatch }, 0)) do
		B(cab, CF(), p[1], p[2], 9.8, 10.1, p[3], p[4], C.frost, M.Metal)
	end
	-- ic kapi kanatlari (paslanmaz)
	B(cab, CF(), 59, 59.08, FH, 9.6, -49.75, -46.52, C.chrome, M.Metal, { ref = .15 })
	B(cab, CF(), 59, 59.08, FH, 9.6, -46.48, -43.25, C.chrome, M.Metal, { ref = .15 })
	-- supurgelik / tekmelik
	B(cab, CF(), cx1 - .04, cx1, FH, FH + .5, cz0, cz1, C.chrome, M.Metal)
	B(cab, CF(), 59.08, cx1 - .04, FH, FH + .5, cz0, cz0 + .04, C.chrome, M.Metal)
	B(cab, CF(), 59.08, cx1 - .04, FH, FH + .5, cz1 - .04, cz1, C.chrome, M.Metal)
	-- ahsap panelli yan duvarlar + ayna (arka duvar)
	for _, s in ipairs({ { cz0, cz0 + .04 }, { cz1 - .04, cz1 } }) do
		for i = 0, 1 do
			local a0 = 60.4 + i * 2.35
			B(cab, CF(), a0, a0 + 2.2, 1.2, 8.8, s[1], s[2], rgb(120, 92, 70), M.Wood)
		end
	end
	B(cab, CF(), cx1 - .04, cx1, 4.0, 8.8, cz0 + .4, cz1 - .4, rgb(196, 206, 214), M.Metal, { ref = .45 })
	-- kupeste (tutamak)
	B(cab, CF(), cx1 - .3, cx1 - .2, 3.2, 3.3, cz0 + .4, cz1 - .4, C.brass, M.Metal)
	for _, z in ipairs({ cz0 + .8, cz1 - .8 }) do B(cab, CF(), cx1 - .2, cx1 - .04, 3.22, 3.28, z - .04, z + .04, C.brass, M.Metal) end
	for _, s in ipairs({ { cz0 + .2, cz0 + .3, cz0 + .04, cz0 + .2 }, { cz1 - .3, cz1 - .2, cz1 - .2, cz1 - .04 } }) do
		B(cab, CF(), 60.6, 64.9, 3.2, 3.3, s[1], s[2], C.brass, M.Metal)
		for _, x in ipairs({ 61.2, 64.2 }) do B(cab, CF(), x - .04, x + .04, 3.22, 3.28, s[3], s[4], C.brass, M.Metal) end
	end
	-- kontrol paneli (yazisiz dugmeler)
	local pz = cz1 - .04
	B(cab, CF(), 59.3, 60.1, 3.4, 6.6, pz - .06, cz1, C.chrome, M.Metal)
	B(cab, CF(), 59.4, 60.0, 6.0, 6.4, pz - .08, pz - .06, C.black, M.Metal, { ref = .2 })
	for r = 0, 4 do
		for c2 = 0, 1 do
			CY(cab, CF(), "z", 59.55 + c2 * .3, 3.9 + r * .4, pz - .1, .04, .18, C.alu, M.Metal)
		end
	end
	CY(cab, CF(), "z", 59.7, 5.85, pz - .1, .04, .14, rgb(190, 50, 46), M.Metal)
	for i = 0, 3 do B(cab, CF(), 59.45 + i * .14, 59.5 + i * .14, 3.5, 3.7, pz - .07, pz - .06, C.black, M.Metal) end
	-- tavan isigi + kapak cercevesi + dusmus kapak
	local lp = B(cab, CF(), 59.4, 60.7, 9.74, 9.8, cz0 + .5, cz1 - .5, rgb(255, 240, 214), M.Neon)
	if CONFIG.Lights then
		local l = Instance.new("PointLight")
		l.Range = 9.8; l.Brightness = .56; l.Color = Color3.fromRGB(255, 236, 206); l.Shadows = false
		NLIGHT = NLIGHT + 1
		l.Parent = lp
	end
	B(cab, CF(), hatch[1] - .15, hatch[2], 9.72, 9.8, hatch[3] - .15, hatch[3], C.lgray, M.Metal)
	B(cab, CF(), hatch[1] - .15, hatch[2], 9.72, 9.8, hatch[4], hatch[4] + .15, C.lgray, M.Metal)
	B(cab, CF(), hatch[1] - .15, hatch[1], 9.72, 9.8, hatch[3], hatch[4], C.lgray, M.Metal)
	fallenCover(CF(61.0, FH, -48.0) * ANG(0, RAD(12), 0), 2.6)
	-- kanaldan kabine inen dikey tup
	local tz0, tz1, tx0, tx1 = hatch[3], hatch[4], hatch[1], hatch[2]
	B(cab, CF(), tx0 - .3, tx0, 10.1, Y0, tz0 - .3, tz1 + .3, GALV, M.Metal)
	B(cab, CF(), tx1, tx1 + .3, 10.1, Y0, tz0 - .3, tz1 + .3, GALV, M.Metal)
	B(cab, CF(), tx0, tx1, 10.1, Y0, tz0 - .3, tz0, GALV, M.Metal)
	B(cab, CF(), tx0, tx1, 10.1, Y0, tz1, tz1 + .3, GALV, M.Metal)
	truss(63.5, -47.5, FH, 18)
end)()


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
local SPAWNS = { -- 15 dogma noktasi (her biri acik zeminde, R6 icin 1.5 stud bosluklu)
	{ 15.8, -36.7, 180 }, { 46, -40, 90 }, { 52, -12, 180 }, { 54, 15, 0 }, { 44, 15, 0 },
	{ 28, 0, 0 }, { 11, 27, 0 }, { -6, 0, 0 }, { -52, 0, 0 }, { -30, -46, 90 },
	{ -20, 45, 180 }, { -22, -35, 0 }, { -66, 34, 90 }, { -66, 0, 90 }, { -66, -30, 90 },
}
for _, s in ipairs(SPAWNS) do
	local p = mk(V(2, 1, 1), CF(s[1], FH + 3, s[2]) * ANG(0, RAD(s[3]), 0), C.white, M.Metal,
		{ nc = true, nq = true, tr = 1, name = "Spawner" }, spf)
	p.CanTouch = false
end

local parent = CONFIG.ParentTo
local old = parent:FindFirstChild("OfficeMap")
if old then old:Destroy() end
MAP.Parent = parent
print(string.format("[Ofis] Harita hazir -> %s.OfficeMap | parca: %d | isik: %d", parent:GetFullName(), made, NLIGHT))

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

