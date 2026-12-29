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
local function occFreeCircle(cx, cz, r)
	for x = math.floor(cx - r), math.ceil(cx + r) do
		for z = math.floor(cz - r), math.ceil(cz + r) do
			local dx, dz = x + .5 - cx, z + .5 - cz
			if dx * dx + dz * dz <= r * r and occAt(x + .5, z + .5) > 0 then return false end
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
	for _, t in ipairs(triangulate(GRASS)) do triPrism(gm, t[1], t[2], t[3], -.4, 0, I.grass, M.Grass, { name = "Grass" }) end
end

-- ---------------------------------------------------------------- voksel dag / tepeler
local CELL, LH = 4, 3.5
local HM = {}           -- [ix][iz] = katman sayisi
local CAVE = {}         -- [ix][iz] = magara tavan katmani (o katmana kadar bos)
local function hset(t, ix, iz, v) t[ix] = t[ix] or {}; t[ix][iz] = v end
local function hget(t, ix, iz) return t[ix] and t[ix][iz] end
local function cellInGrass(ix, iz, m)
	local x0, z0 = ix * CELL, iz * CELL
	for _, c in ipairs({ { x0, z0 }, { x0 + CELL, z0 }, { x0, z0 + CELL }, { x0 + CELL, z0 + CELL } }) do
		if not pointInPoly(GRASS, c[1], c[2]) or distToPoly(GRASS, c[1], c[2]) < (m or 3) then return false end
	end
	return true
end
-- { cx, cz, rx, rz, tepe katman, tohum, kenar sertligi }
local HILLS = {
	{ 135, 118, 80, 66, 18, 3, 1.6, "mountain" },
	{ -168, -18, 34, 30, 5, 11, 1.3 },
	{ 110, -152, 26, 22, 3, 12, 1.2 },
	{ 186, -72, 30, 34, 5, 13, 1.4 },
	{ -58, 176, 26, 20, 4, 14, 1.3 },
	{ 190, 92, 22, 20, 4, 15, 1.3 },
	{ -192, -150, 20, 18, 3, 16, 1.2 },
	{ -110, -185, 18, 14, 2, 17, 1.2 },
}
for _, h in ipairs(HILLS) do
	local cx, cz, rx, rz, pk, sd, ex = h[1], h[2], h[3], h[4], h[5], h[6], h[7]
	for ix = math.floor((cx - rx - 8) / CELL), math.ceil((cx + rx + 8) / CELL) do
		breathe(300)
		for iz = math.floor((cz - rz - 8) / CELL), math.ceil((cz + rz + 8) / CELL) do
			local x, z = ix * CELL + CELL / 2, iz * CELL + CELL / 2
			local d = math.sqrt(((x - cx) / rx) ^ 2 + ((z - cz) / rz) ^ 2)
			d = d + (vnoise(x / 22, z / 22, sd) - .5) * .32 + (vnoise(x / 9, z / 9, sd + 7) - .5) * .12
			if d < 1 then
				local hh = math.floor(pk * (1 - d ^ ex) + .35)
				if hh > 0 and cellInGrass(ix, iz, 3) then
					local cur0 = hget(HM, ix, iz) or 0
					if hh > cur0 then hset(HM, ix, iz, hh) end
				end
			end
		end
	end
end
-- magara: giris koridoru (bati -> dogu) + buyuk oda + yan girinti (saklanma)
local CAVE_RECTS = {
	{ 68, 120, 80, 92, 3 },       -- koridor (x0, x1, z0, z1, tavan katmani)
	{ 112, 140, 92, 116, 4 },     -- oda
	{ 140, 148, 104, 112, 3 },    -- yan girinti
}
for _, r in ipairs(CAVE_RECTS) do
	for ix = r[1] / CELL, r[2] / CELL - 1 do
		for iz = r[3] / CELL, r[4] / CELL - 1 do
			local hh = hget(HM, ix, iz)
			if hh and hh > 0 then hset(CAVE, ix, iz, math.max(hget(CAVE, ix, iz) or 0, r[5])) end
		end
	end
end
-- magaranin ustu en az 2 katman kalin olsun (agiz kismi hariç: orada acik yarik)
for ix, col in pairs(CAVE) do
	for iz, top in pairs(col) do
		local hh = hget(HM, ix, iz)
		if ix * CELL >= 88 and hh < top + 2 then hset(HM, ix, iz, top + 2) end
	end
end

local function solid(ix, iz, k)
	local hh = hget(HM, ix, iz)
	if not hh or k >= hh then return false end
	local ct = hget(CAVE, ix, iz)
	if ct and k < ct then return false end
	return true
end
-- katman katman acgozlu dikdortgen birlestirme
local IXMIN, IXMAX, IZMIN, IZMAX = 1e9, -1e9, 1e9, -1e9
local KMAX = 0
for ix, col in pairs(HM) do
	for iz, hh in pairs(col) do
		IXMIN, IXMAX = math.min(IXMIN, ix), math.max(IXMAX, ix)
		IZMIN, IZMAX = math.min(IZMIN, iz), math.max(IZMAX, iz)
		KMAX = math.max(KMAX, hh)
	end
end
local function greedy(test, emit)
	local used = {}
	for iz = IZMIN, IZMAX do
		for ix = IXMIN, IXMAX do
			local t = test(ix, iz)
			if t and not (used[ix] and used[ix][iz]) then
				local w = 1
				while test(ix + w, iz) == t and not (used[ix + w] and used[ix + w][iz]) do w = w + 1 end
				local hgt, ok = 1, true
				while ok do
					for q = 0, w - 1 do
						if test(ix + q, iz + hgt) ~= t or (used[ix + q] and used[ix + q][iz + hgt]) then ok = false break end
					end
					if ok then hgt = hgt + 1 end
				end
				for q = 0, w - 1 do for r = 0, hgt - 1 do used[ix + q] = used[ix + q] or {}; used[ix + q][iz + r] = true end end
				emit(ix, iz, w, hgt, t)
			end
		end
	end
end
local ROCKS = { I.rockA, I.rockB, I.rockC, I.rockD }
local CAP = 0.4
do
	local rk = model("RockTiers", TER)
	local rr = lcg(77)
	for k = 0, KMAX - 1 do
		local y0, y1 = k * LH, (k + 1) * LH
		greedy(function(ix, iz) return solid(ix, iz, k) and 1 or nil end, function(ix, iz, w, hgt)
			B(rk, CF(), ix * CELL, (ix + w) * CELL, y0, y1, iz * CELL, (iz + hgt) * CELL, ROCKS[irand(rr, 1, #ROCKS)], (rr() < .5) and M.Slate or M.Rock)
			regBox(CF((ix + w / 2) * CELL, (y0 + y1) / 2, (iz + hgt / 2) * CELL), V(w * CELL, LH, hgt * CELL))
		end)
		-- acik ust yuzler: alt katmanlarda cim, yukarida yosunlu kaya / kaya
		greedy(function(ix, iz)
			if solid(ix, iz, k) and not solid(ix, iz, k + 1) then
				if k + 1 >= (hget(HM, ix, iz) or 0) then
					if k < 7 then return "g" elseif k < 11 then return "m" else return "r" end
				end
				return "c"   -- magara tavaninin altinda kalan ust yuz (magara tabani degil): kaya
			end
			return nil
		end, function(ix, iz, w, hgt, t)
			local col, mat = I.grass, M.Grass
			if t == "m" then col, mat = I.rockM, M.Grass elseif t == "r" then col, mat = I.rockC, M.Slate elseif t == "c" then col, mat = I.rockB, M.Slate end
			B(rk, CF(), ix * CELL, (ix + w) * CELL, y1, y1 + CAP, iz * CELL, (iz + hgt) * CELL, col, mat)
			regBox(CF((ix + w / 2) * CELL, y1 + CAP / 2, (iz + hgt / 2) * CELL), V(w * CELL, CAP, hgt * CELL))
		end)
	end
	-- magara tabani: cakil plakalari (cim zeminin ustunde)
	greedy(function(ix, iz) local ct = hget(CAVE, ix, iz) if ct and (hget(HM, ix, iz) or 0) > 0 then return 1 end return nil end, function(ix, iz, w, hgt)
		B(rk, CF(), ix * CELL, (ix + w) * CELL, 0, .12, iz * CELL, (iz + hgt) * CELL, I.gravel, M.Pebble, { name = "CaveFloor" })
	end)
end
-- tepe ust kotu (yerel x, z): kademeli yuzeyin ustu (cim kapakli). Magara ici: 0.12
local function groundY(x, z)
	local ix, iz = math.floor(x / CELL), math.floor(z / CELL)
	local hh = hget(HM, ix, iz)
	if not hh or hh == 0 then return 0 end
	local ct = hget(CAVE, ix, iz)
	if ct and ct >= hh then return .12 end
	return hh * LH + CAP
end
-- dolu izgaraya isle
for ix, col in pairs(HM) do
	for iz, hh in pairs(col) do
		if hh > 0 then
			for x = ix * CELL, ix * CELL + CELL - 1 do for z = iz * CELL, iz * CELL + CELL - 1 do occSet(x + .5, z + .5, 5) end end
		end
	end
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
		return P.put(f * CF(flip and (-t / 2) or (t / 2), L / 2, 0), V(t, L, W), col, mat or M.Grass)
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

-- =====================================================================================================
-- YAPILAR: kapi, kutuk kulube, kanvas duvar cadiri, A cadir, tuvalet kulubesi
-- Yerel cerceve: y = 0 zemin, on yuz -Z
-- =====================================================================================================
local DOORS = {}
-- menteseli ahsap kapi: aciklik x -w/2..w/2, y 0..h, kapi duzlemi z = 0 (kalinlik t), sw = +1 -> +Z'ye acilir
local function leafDoor(par, cf, w, h, t, sw, col)
	local dm = model("Door", par)
	tag(dm, "IslandDoor")
	dm:SetAttribute("DoorSound", "Wood")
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
		B(lm, hcf, i * pw, (i + 1) * pw, y0, y1, -t / 2, t / 2, (i % 2 == 0) and (col or I.plank) or I.plankD, M.WoodPlanks)
	end
	-- ic yuzde uc kusak + capraz destek tahtasi (z +t/2 ... ), dis yuzde demir mentese kayislari + halka kol
	local zi = sw * t / 2
	local zi0, zi1 = math.min(zi, zi + sw * .18), math.max(zi, zi + sw * .18)
	for _, yy in ipairs({ .25 * h, .5 * h, .78 * h }) do B(lm, hcf, .15, lw - .15, yy - .3, yy + .3, zi0, zi1, I.plankD, M.Wood) end
	local zo = -sw * t / 2
	local zo0, zo1 = math.min(zo, zo - sw * .06), math.max(zo, zo - sw * .06)
	for _, yy in ipairs({ .2 * h, .8 * h }) do B(lm, hcf, 0, lw * .55, yy - .18, yy + .18, zo0, zo1, I.iron, M.Metal) end
	local hx = lw - .6
	B(lm, hcf, hx - .2, hx + .2, h * .48 - .2, h * .48 + .2, zo0, zo1, I.iron, M.Metal)
	local zh0, zh1 = math.min(zo - sw * .06, zo - sw * .2), math.max(zo - sw * .06, zo - sw * .2)
	B(lm, hcf, hx - .06, hx + .06, h * .48 - .45, h * .48 - .2, zh0, zh1, I.iron, M.Metal)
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
local function roofRows(par, cf, E, Hr, yb, z0, z1, rw, colA, colB, mat, th)
	local Ls = math.sqrt(E * E + Hr * Hr)
	for _, sgn in ipairs({ -1, 1 }) do
		local s2 = Vector2.new(-sgn * E, Hr) / Ls          -- saçaktan sirta
		local n2 = Vector2.new(sgn * Hr, E) / Ls            -- disa dogru normal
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
	local FT, LG, NCo, T, OV = 1.0, .9, 12, 1.0, .8
	local hw, hd = W / 2, D / 2
	local yb = FT + NCo * LG
	-- tas temel
	B(m, cf, -hw - .3, hw + .3, 0, FT, -hd - .3, hd + .3, I.stone, M.Cobble)
	-- giris basamaklari (temelin onunde)
	B(m, cf, -2.6, 2.6, 0, FT / 2, -hd - .3 - 1.8, -hd - .3, I.stoneD, M.Slate)
	B(m, cf, -2.6, 2.6, FT / 2, FT, -hd - .3 - .9, -hd - .3, I.stoneD, M.Slate)
	-- acikliklar: { a0, a1, y0, y1 } (her duvar kendi a ekseninde)
	local DW, DHt = 5, 8 * LG + .0
	local sill, wtop = FT + 4 * LG, FT + 7 * LG
	local dTop = FT + 9 * LG
	local OP = {
		front = { { -DW / 2, DW / 2, FT, dTop }, { -hw + 3.2, -hw + 6.2, sill, wtop }, { hw - 6.2, hw - 3.2, sill, wtop } },
		back = { { -hw + 3.2, -hw + 6.2, sill, wtop }, { hw - 6.2, hw - 3.2, sill, wtop } },
		left = { { -2, 2, sill, wtop } },
		right = { { -2, 2, sill, wtop } },
	}
	local cols = { I.log, I.logD, I.logL, I.log }
	for k = 0, NCo - 1 do
		local y0, y1 = FT + k * LG, FT + (k + 1) * LG
		local ins = (k % 2 == 1) and .06 or 0
		local col = cols[k % 4 + 1]
		-- on / arka (x boyunca, uclarda tasma)
		splitRun(-hw - OV, hw + OV, y0, y1, OP.front, function(a, b2) B(m, cf, a, b2, y0, y1, -hd + ins, -hd + T - ins, col, M.Wood) end)
		splitRun(-hw - OV, hw + OV, y0, y1, OP.back, function(a, b2) B(m, cf, a, b2, y0, y1, hd - T + ins, hd - ins, cols[(k + 1) % 4 + 1], M.Wood) end)
		-- yanlar (z boyunca, on/arka ic yuzleri arasinda) + koselerde dis tasma kutuk uclari
		for _, sx in ipairs({ -1, 1 }) do
			local x0, x1 = (sx < 0) and (-hw + ins) or (hw - T + ins), (sx < 0) and (-hw + T - ins) or (hw - ins)
			splitRun(-hd + T, hd - T, y0, y1, (sx < 0) and OP.left or OP.right, function(a, b2) B(m, cf, x0, x1, y0, y1, a, b2, cols[(k + 2) % 4 + 1], M.Wood) end)
			B(m, cf, x0, x1, y0, y1, -hd - OV, -hd + ins, cols[(k + 3) % 4 + 1], M.Wood)
			B(m, cf, x0, x1, y0, y1, hd - ins, hd + OV, cols[(k + 3) % 4 + 1], M.Wood)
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
	local function window(wcf, w)
		local hh = wtop - sill
		B(m, wcf, -w / 2, -w / 2 + .2, sill, wtop, 0, T, I.logD, M.Wood)
		B(m, wcf, w / 2 - .2, w / 2, sill, wtop, 0, T, I.logD, M.Wood)
		B(m, wcf, -w / 2 + .2, w / 2 - .2, wtop - .2, wtop, 0, T, I.logD, M.Wood)
		B(m, wcf, -w / 2 + .2, w / 2 - .2, sill, sill + .2, -.35, T, I.plankD, M.Wood)
		B(m, wcf, -w / 2 + .2, w / 2 - .2, sill + .2, wtop - .2, T / 2 - .05, T / 2 + .05, I.glass, M.Glass, { tr = .45, ref = .1 })
		B(m, wcf, -.05, .05, sill + .2, wtop - .2, T / 2 - .12, T / 2 - .05, I.logD, M.Wood)
		B(m, wcf, -w / 2 + .2, -.05, sill + hh / 2 - .05, sill + hh / 2 + .05, T / 2 - .12, T / 2 - .05, I.logD, M.Wood)
		B(m, wcf, .05, w / 2 - .2, sill + hh / 2 - .05, sill + hh / 2 + .05, T / 2 - .12, T / 2 - .05, I.logD, M.Wood)
		for _, sx in ipairs({ -1, 1 }) do
			local xa = (sx < 0) and (-w / 2 - 1.5) or (w / 2)
			B(m, wcf, xa, xa + 1.5, sill - .1, wtop + .1, -.12, 0, I.canvasG, M.WoodPlanks)
		end
	end
	for _, xc in ipairs({ -hw + 4.7, hw - 4.7 }) do
		window(cf * CF(xc, 0, -hd), 3)
		window(cf * CF(xc, 0, hd) * ANG(0, PI, 0), 3)
	end
	window(cf * CF(-hw, 0, 0) * ANG(0, PI / 2, 0), 4)
	window(cf * CF(hw, 0, 0) * ANG(0, -PI / 2, 0), 4)
	-- cati: iki dik ucgen kama (beşik cati) + ahsap kiremit siralari + saçak / alin tahtalari
	local E, Hr = hw + 1.6, (hw + 1.6) * .62
	local rz0, rz1 = -hd - 1.6, hd
	TRI(m, cf, 0, yb, -E, Hr, rz0, rz1, I.roofD, M.WoodPlanks)
	TRI(m, cf, 0, yb, E, Hr, rz0, rz1, I.roofD, M.WoodPlanks)
	roofRows(m, cf, E, Hr, yb, rz0, rz1, 1.1, I.roof, I.roofD, M.WoodPlanks, .14)
	for _, sx in ipairs({ -1, 1 }) do
		B(m, cf, (sx < 0) and (-E - .2) or E, (sx < 0) and -E or (E + .2), yb - .6, yb, rz0, rz1, I.logD, M.Wood)
	end
	-- tas baca (arka, disarida) + ic ocak
	local bz = hd
	B(m, cf, -2.2, 2.2, 0, FT, bz + .3, bz + 3.4, I.stoneD, M.Cobble)
	B(m, cf, -2.0, 2.0, FT, yb - 2, bz, bz + 3.2, I.stone, M.Cobble)
	B(m, cf, -1.5, 1.5, yb - 2, yb + Hr + 2.5, bz, bz + 2.6, I.stone, M.Cobble)
	B(m, cf, -1.8, 1.8, yb + Hr + 2.5, yb + Hr + 3.0, bz - .3, bz + 2.9, I.stoneD, M.Slate)
	local fz = hd - T
	B(m, cf, -2.6, 2.6, FT + .2, FT + .5, fz - 2.0, fz, I.stoneD, M.Slate)
	B(m, cf, -2.6, -1.6, FT + .5, FT + 5.2, fz - 1.6, fz, I.stone, M.Cobble)
	B(m, cf, 1.6, 2.6, FT + .5, FT + 5.2, fz - 1.6, fz, I.stone, M.Cobble)
	B(m, cf, -2.6, 2.6, FT + 5.2, FT + 6.2, fz - 1.8, fz, I.stoneD, M.Slate)
	B(m, cf, -1.6, 1.6, FT + .5, FT + 5.2, fz - .4, fz, rgb(40, 34, 30), M.Slate)
	for i = 0, 2 do B(m, cf, -1.2 + i * .8, -.8 + i * .8, FT + .5, FT + .85, fz - 1.4, fz - .5, I.barkD, M.Wood) end
	local em = B(m, cf, -1.2, 1.2, FT + .85, FT + .95, fz - 1.3, fz - .6, I.ember, M.Neon)
	addLight(em, nil, 14, .8, I.glow)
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

-- -------------------------------------------------------------------------------- ISKELE (kiyidan denize; -Z yonunde uzanir) + sandal
function OBJ.Dock(cf, par, o)
	o = o or {}
	local m = model("Dock", par)
	local L, W = o.l or 52, o.w or 9
	local hw = W / 2
	local DY = .9
	local landZ = o.land or 6          -- kumun ustundeki kisim (z 0 .. -landZ)
	local function post(x, z, top)
		local onLand = z > -landZ
		if onLand then
			B(m, cf, x - .4, x + .4, -.4, top, z - .4, z + .4, I.logD, M.Wood)
		else
			B(m, cf, x - .4, x + .4, (o.bottom and o.bottom(x, z)) or -22, -1.45, z - .4, z + .4, I.barkD, M.Wood)
			B(m, cf, x - .4, x + .4, -1.25, top, z - .4, z + .4, I.logD, M.Wood)
		end
	end
	local zs = {}
	for i = 0, math.floor(L / 6) do zs[#zs + 1] = -1 - i * 6 end
	for _, z in ipairs(zs) do
		for _, sx in ipairs({ -1, 1 }) do post(sx * (hw - .4), z, DY - .6) end
		B(m, cf, -hw, hw, DY - .6, DY - .3, z - .3, z + .3, I.plankD, M.Wood)
	end
	-- kirisler (iki yanda boylamasina) - kaziklarin ic yuzune temasli
	for _, sx in ipairs({ -1, 1 }) do
		for i = 1, #zs - 1 do
			B(m, cf, sx * (hw - .8) - (sx > 0 and .4 or 0), sx * (hw - .8) + (sx < 0 and .4 or 0), DY - .6, DY - .3, zs[i + 1] + .3, zs[i] - .3, I.plankD, M.Wood)
		end
	end
	-- doseme tahtalari (enine)
	local n = math.floor((-zs[#zs] + .3) / .8)
	for i = 0, n - 1 do
		local z1 = -i * .8
		B(m, cf, -hw, hw, DY - .3, DY, z1 - .76, z1, (i % 3 == 0) and I.plankD or I.plank, M.WoodPlanks)
	end
	-- korkuluk dikmeleri + halat (tahta kusak) + uc babalari
	for i, z in ipairs(zs) do
		if i > 1 then
			for _, sx in ipairs({ -1, 1 }) do B(m, cf, sx * (hw - .3) - .25, sx * (hw - .3) + .25, DY, DY + 3.6, z - .25, z + .25, I.logD, M.Wood) end
		end
	end
	for _, sx in ipairs({ -1, 1 }) do
		for i = 2, #zs - 1 do
			B(m, cf, sx * (hw - .3) - .1, sx * (hw - .3) + .1, DY + 3.0, DY + 3.3, zs[i + 1] + .25, zs[i] - .25, rgb(180, 160, 120), M.Fabric)
		end
	end
	local zl = -n * .8
	-- kiyi basamagi (kumdan iskeleye)
	B(m, cf, -hw, hw, -.4, .25, 0, 1.6, I.plankD, M.Wood)
	return m, { L = n * .8, W = W, zEnd = zl }
end
function OBJ.Rowboat(cf, par)
	local m = model("Rowboat", par)
	local wl = -1.25
	B(m, cf, -2.2, 2.2, wl, wl + .4, -5, 5, I.plankD, M.Wood)
	for _, sx in ipairs({ -1, 1 }) do B(m, cf, (sx < 0) and -2.6 or 2.2, (sx < 0) and -2.2 or 2.6, wl, wl + 2.0, -5, 5, I.plank, M.WoodPlanks) end
	B(m, cf, -2.2, 2.2, wl + .4, wl + 2.0, 4.7, 5, I.plank, M.WoodPlanks)
	TRI(m, cf * ANG(0, -PI / 2, 0), 5, wl, 3.2, 2.0, -2.6, 2.6, I.plank, M.WoodPlanks)
	B(m, cf, -2.2, 2.2, wl + 1.2, wl + 1.5, -1, .2, I.plankD, M.Wood)
	B(m, cf, -2.2, 2.2, wl + 1.2, wl + 1.5, 2.6, 3.8, I.plankD, M.Wood)
	for _, sx in ipairs({ -1, 1 }) do B(m, cf, sx * 1.0 - .12, sx * 1.0 + .12, wl + 1.5, wl + 1.74, -3.5, 3.5, I.plankD, M.Wood) end
	return m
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
local function trunkSegs(P, segs, col, force)
	local y = 0
	local axes = {}
	for i, sg in ipairs(segs) do
		local w, h = sg[1], sg[2]
		if not P.put(CF(0, y + h / 2, 0), V(w, h, w), (i % 2 == 0) and I.bark or I.barkD, M.Wood, force) then return nil end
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
	for i = (o.hollow and 2 or 1), 2 do
		local ax = axes[i]
		for f = 0, 3 do
			if not (o.hollow and f == 1) then
				for _, off in ipairs({ -ax[2] * .45, ax[2] * .35 }) do
					local hh = ax[3] * r(.55, .9)
					local fr = ax[1] * ANG(0, f * PI / 2, 0)
					P.put(fr * CF(ax[2] + .12, hh / 2 + r(0, ax[3] - hh), off), V(.24, hh, .5), I.barkL, M.Wood)
				end
			end
		end
	end
	-- kokler: her yuzde iki kademeli kok (ici bos agacta on yuz bos)
	local w0 = axes[1][2]
	for f = 0, 3 do
		if not (o.hollow and f == 1) then
			for _, off in ipairs({ -w0 * .5, w0 * .5 }) do
				local l1, l2 = r(1.8, 2.8), r(1.6, 2.6)
				local fr = ANG(0, f * PI / 2, 0)
				P.put(fr * CF(w0 + l1 / 2, 1.2, off), V(l1, 2.4, 1.3), I.barkD, M.Wood)
				P.put(fr * CF(w0 + l1 + l2 / 2, .55, off), V(l2, 1.1, 1.0), I.bark, M.Wood)
			end
		end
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
		local L = (14 - 7 * hf) * r(.85, 1.15)
		local th = 1.0 - hf * .35
		local elev = r(14, 34)
		local br = P.stick(P.side(ax[1], ax[2], (b * 3 + seed) % 4, ly, elev), L, th, (b % 2 == 0) and I.bark or I.barkD, M.Wood)
		if br then
			-- yan dallar + yapraklar
			for ti, tp in ipairs({ .42, .66, .9 }) do
				local tl = r(3.6, 5.6)
				local tw = P.stick(P.side(br, th / 2, (b + ti) % 4, L * tp, r(20, 40)), tl, th * .5, I.barkL, M.Wood)
				if tw then P.leafRun(tw, th * .25, .5, tl - .4, .62, 2.1, 1.9, .3, r(4, 12), b + ti) end
			end
			P.leafRun(br, th / 2, L * .45, L - .3, .75, 2.2, 2.0, .32, r(6, 14), b)
		end
	end
	-- tepe: yukari dogru dallar
	local ax = axes[#axes]
	for f = 0, 3 do
		local bl = r(4, 6)
		local br = P.stick(P.side(ax[1], ax[2], f, ax[3] - 1.4, r(55, 70)), bl, .6, I.bark, M.Wood)
		if br then P.leafRun(br, .3, .6, bl - .4, .55, 2.0, 1.8, .3, 18, f) end
	end
	return k.m
end

-- -------------------------------------------------------------------------------- CAM (kozalakli)
function OBJ.Conifer(cf, par, s, seed)
	local k = kit("Conifer", cf, par, false, s)
	local P = plantKit(k)
	local r = lcg(seed)
	local H = r(16, 22)
	local segs = { { 1.2, H * .3 }, { .95, H * .3 }, { .7, H * .25 }, { .45, H * .15 } }
	local tot = 0
	for _, sg in ipairs(segs) do tot = tot + sg[2] end
	if not P.test(CF(0, tot / 2 + 1.5, 0), V(2.4, tot - 3, 2.4)) then k.m:Destroy() return nil end
	local axes, top = trunkSegs(P, segs, nil, true)
	if not axes then k.m:Destroy() return nil end
	local y = 3.2
	local lvl = 0
	while y < top - 1.2 do
		local t = (y - 3.2) / (top - 4.4)
		local L = 6.2 - 4.6 * t
		local W = 3.8 - 2.4 * t
		for f = 0, 3 do
			local yy = y + ((f % 2 == 1) and .55 or 0)
			local si = 1
			for i, ax in ipairs(axes) do if yy >= ax[4] and yy < ax[4] + ax[3] then si = i end end
			local ax = axes[si]
			local ly = math.clamp(yy - ax[4], .2, ax[3] - .5)
			P.leaf(P.side(ax[1], ax[2], f, ly, -14 + ((lvl + f) % 3) * 4), L * r(.9, 1.08), W, .38, I.pine[(lvl + f) % #I.pine + 1], nil, true)
		end
		y = y + 1.55
		lvl = lvl + 1
	end
	P.put(CF(0, top + .9, 0), V(.35, 1.8, .35), I.pine[1], M.Grass)
	return k.m
end

-- -------------------------------------------------------------------------------- CALI (orta kutu + yuzlerine temasli yan kutular + ust)
function OBJ.Bush(cf, par, s, seed)
	local k = kit("Bush", cf, par, false, s)
	local r = lcg(seed)
	local w, h = r(1.8, 2.6), r(1.4, 2.2)
	local hw = w / 2
	local col = function() return I.leaf[irand(r, 1, #I.leaf)] end
	k.b(-hw, hw, 0, h, -hw, hw, col(), M.Grass)
	for f = 0, 3 do
		local lw = r(.7, 1.3)
		local sw = r(.5, .95) * hw
		local sh = h * r(.45, .8)
		local fr = ANG(0, f * PI / 2, 0)
		local off = r(-hw + sw, hw - sw)
		local c = fr * CF(hw + lw / 2, sh / 2, off)
		k.br(c.X, c.Y, c.Z, lw, sh, 2 * sw, fr, col(), M.Grass)
	end
	local tw = hw * r(.55, .8)
	k.b(-tw + r(-.1, .1), tw, h, h + h * r(.3, .5), -tw, tw + r(-.1, .1), col(), M.Grass)
	return k.m, (hw + 1.4) * s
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
function OBJ.Flower(cf, par, col, hh)
	local m = model("Flower", par)
	local nc = { nc = true }
	B(m, cf, -.04, .04, 0, hh, -.04, .04, rgb(66, 128, 52), M.Grass, nc)
	B(m, cf, -.09, .09, hh, hh + .14, -.09, .09, rgb(250, 206, 60), M.Fabric, nc)
	B(m, cf, .09, .3, hh + .03, hh + .08, -.08, .08, col, M.Fabric, nc)
	B(m, cf, -.3, -.09, hh + .03, hh + .08, -.08, .08, col, M.Fabric, nc)
	B(m, cf, -.08, .08, hh + .03, hh + .08, .09, .3, col:Lerp(Color3.new(1, 1, 1), .2), M.Fabric, nc)
	B(m, cf, -.08, .08, hh + .03, hh + .08, -.3, -.09, col:Lerp(Color3.new(1, 1, 1), .2), M.Fabric, nc)
	B(m, cf, .04, .34, hh * .35, hh * .35 + .04, -.07, .07, rgb(72, 134, 58), M.Grass, nc)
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

-- =====================================================================================================
-- YERLESIM: yapilar, kamp, iskele, patikalar (1 studluk izgara, acgozlu birlestirme), agaclar, calilar,
-- kayalar, egreltiler, cicekler, otlar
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
local function claim(x, z, w, d, yaw, h, v, pad)
	occRect(x, z, w, d, yaw, v or 3, pad or 1)
	regBox(W(x, z, yaw, h / 2), V(w, h, d))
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

-- ---------------------------------------------------------------- KAMP MERKEZI
local CAMP = { -10, -25 }
local TENTC = { -115, -105 }
folder("Camp")
OBJ.Flagpole(W(-40, -4, -60), cur)
claim(-40, -4, 3.2, 3.2, -60, 30, 3)
OBJ.Woodpile(W(14, 4, 200), cur, { l = 8 })
claim(14, 4, 8.8, 3.6, 200, 4.4, 3)
OBJ.AxeStump(W(6, 8, 0), cur)
claim(6, 8, 6, 3.2, 0, 4.5, 3)

-- ---------------------------------------------------------------- YEMEK KAMERIYESI + MUTFAK
folder("Dining")
OBJ.Pavilion(W(50, -42, 0), cur, { l = 52, w = 18 })
claim(50, -42, 55, 21.5, 0, 22, 3)
OBJ.Grill(W(88, -38, -90), cur)
claim(88, -38, 3.2, 6.2, -90, 7.6, 3)
for i, q in ipairs({ { 86, -48, 10 }, { 89.4, -50.5, 35 }, { 92, -29, -15 } }) do
	OBJ.Crate(W(q[1], q[2], q[3]), cur, { s = 2.4 })
	claim(q[1], q[2], 2.4, 2.4, q[3], 2.4, 3)
end
for _, q in ipairs({ { 92.5, -45 }, { 94.6, -42.4 }, { 84, -26 } }) do
	OBJ.Barrel(W(q[1], q[2], 0), cur)
	claim(q[1], q[2], 2.1, 2.1, 0, 3.4, 3)
end
for _, q in ipairs({ { 58, -12, 12 }, { 76, -16, -18 } }) do
	OBJ.PicnicTable(W(q[1], q[2], q[3]), cur)
	claim(q[1], q[2], 7, 6.2, q[3], 3.3, 3)
end

-- ---------------------------------------------------------------- KUTUK KULUBELER
folder("Cabins")
local CABINS = { { -95, 30, -55 }, { -120, 95, -45 }, { -55, 118, -15 }, { 10, 100, 10 } }
local CABIN_FUR = {}
for i, c in ipairs(CABINS) do
	local cf = W(c[1], c[2], c[3])
	local m, info = OBJ.LogCabin(cf, cur, { w = 22, d = 16 })
	m.Name = "LogCabin" .. i
	claim(c[1], c[2], 26, 26, c[3], 22, 3)
	CABIN_FUR[i] = { cf = cf, info = info, m = m }
	OBJ.CabinInterior(cf, m, { seed = i * 7, yb = info.yb })
end

-- ---------------------------------------------------------------- CADIR ALANI
folder("Tents")
for _, t in ipairs({ { -145, -85, -55, I.canvas }, { -90, -140, 145, I.canvasG } }) do
	local _, info = OBJ.WallTent(W(t[1], t[2], t[3]), cur, { w = 16, d = 13, col = t[4] })
	claim(t[1], t[2], 17, 15, t[3], 18, 3)
end
for i, t in ipairs({ { -138, -112, -110, true, I.canvasO }, { -127, -134, -155, false, I.canvasB }, { -108, -132, 165, false, I.canvasO },
	{ -92, -110, 100, false, I.canvasG }, { -98, -84, 40, true, I.canvasB }, { -122, -80, -15, false, I.canvasO } }) do
	OBJ.ATent(W(t[1], t[2], t[3]), cur, { hide = t[4], col = t[5], w = 8, l = 10, h = 6.6 })
	claim(t[1], t[2], 9.2, 12, t[3], 7, 3)
end
folder("Outhouses")
for _, q in ipairs({ { -75, 72, -30 }, { -152, -140, 60 } }) do
	OBJ.Outhouse(W(q[1], q[2], q[3]), cur)
	claim(q[1], q[2], 6.4, 6.4, q[3], 10, 3)
end

-- ---------------------------------------------------------------- OTOBUS + ISKELE + SANDAL
folder("Transport")
OBJ.CampBus(W(50, -135, 180), cur)
claim(50, -135, 11.4, 40.6, 180, 14, 3)
local DOCKX, DOCKZ = 20, -211.4
local _, dinfo = OBJ.Dock(W(DOCKX, DOCKZ, 0), cur, { l = 52, w = 9, land = 6, bottom = function(x, z)
	local wx, wz = DOCKX + x, DOCKZ + z
	for _, c in ipairs({ { -.4, -.4 }, { .4, -.4 }, { -.4, .4 }, { .4, .4 } }) do
		if pointInPoly(SHELF, wx + c[1], wz + c[2]) then return -6.5 end
	end
	return -22
end })
regBox(W(DOCKX, DOCKZ - 26, 0, 2), V(10, 6, 54))
OBJ.Rowboat(W(DOCKX + 8, DOCKZ - 40, 8), cur)

-- ---------------------------------------------------------------- MAGARA ICI + ZIRVE
folder("CaveProps")
do
	local cy = .12
	local crys = { { 116, 96, 4.0 }, { 118.5, 97.5, 2.6 }, { 136, 112, 5.0 }, { 134, 114, 3.0 }, { 138, 95, 3.6 }, { 114, 113, 4.4 }, { 96, 82, 2.4 }, { 104, 90, 3.0 } }
	for i, q in ipairs(crys) do
		local m = model("Crystal", cur)
		local w = .5 + (i % 3) * .2
		local g = B(m, CF(), q[1] - w, q[1] + w, cy, cy + q[3], q[2] - w, q[2] + w, (i % 2 == 0) and rgb(110, 200, 230) or rgb(150, 120, 230), M.Neon, { tr = .15 })
		B(m, CF(), q[1] - w * .5, q[1] + w * .5, cy + q[3], cy + q[3] + q[3] * .35, q[2] - w * .5, q[2] + w * .5, rgb(200, 230, 255), M.Neon, { tr = .2 })
		B(m, CF(), q[1] - w - .5, q[1] - w, cy, cy + q[3] * .45, q[2] - .3, q[2] + .3, rgb(120, 180, 220), M.Neon, { tr = .2 })
		if i % 3 == 1 then addLight(g, nil, 18, .9, rgb(140, 190, 255)) end
	end
	OBJ.Crate(W(126, 112, 20, cy), cur, { s = 2.2 })
	OBJ.Crate(W(128.6, 113, -5, cy), cur, { s = 1.8 })
	OBJ.Barrel(W(123, 113.4, 0, cy), cur)
	local lp = OBJ.LanternPost(W(122, 94, 180, cy), cur, { light = true })
	-- sarkit (tavandan) + dikit (tabandan): ust uste kucelen kutular
	local function ceilAt(x, z)
		local ix, iz = math.floor(x / CELL), math.floor(z / CELL)
		local ct = hget(CAVE, ix, iz)
		if ct and (hget(HM, ix, iz) or 0) > ct then return ct * LH end
		return nil
	end
	local rk = lcg(9)
	for _, q in ipairs({ { 120, 104 }, { 130, 100 }, { 126.5, 108 }, { 133, 106.5 }, { 117, 109 }, { 101, 86 }, { 110, 85 }, { 92, 87 } }) do
		local cyy = ceilAt(q[1], q[2])
		if cyy then
			local m = model("Stalactite", cur)
			local y = cyy
			for i, d in ipairs({ { 1.0, 1.6 }, { .65, 1.4 }, { .35, 1.1 } }) do
				local w = d[1] * rk(.85, 1.15)
				B(m, CF(), q[1] - w, q[1] + w, y - d[2], y, q[2] - w, q[2] + w, ({ I.rockB, I.rockA, I.rockC })[i], M.Slate)
				y = y - d[2]
			end
		end
	end
	for _, q in ipairs({ { 130, 96 }, { 114.5, 100.5 }, { 126, 99 }, { 136.5, 100 }, { 108, 88.5 } }) do
		local m = model("Stalagmite", cur)
		local y = cy
		for i, d in ipairs({ { .8, 1.3 }, { .55, 1.2 }, { .3, 1.0 } }) do
			local w = d[1] * rk(.85, 1.15)
			B(m, CF(), q[1] - w, q[1] + w, y, y + d[2], q[2] - w, q[2] + w, ({ I.rockA, I.rockB, I.rockC })[i], M.Slate)
			y = y + d[2]
		end
	end
	-- yan girintinin agzinda gecilebilir yosun perdesi (saklanma)
	local mc = model("HideMoss", cur)
	local r = lcg(5)
	for i = 0, 7 do
		local z0 = 104 + i
		B(mc, CF(), 139.7, 140, cy + r(0, 1.2), 10.5, z0, z0 + 1, (i % 2 == 0) and rgb(56, 96, 52) or rgb(70, 112, 60), M.Grass, { nc = true, name = "HideMoss" })
	end
end
-- zirve: en yuksek hucreye tas kule + bayrak
do
	local bx, bz, by = 0, 0, -1
	for ix, col in pairs(HM) do
		for iz, hh in pairs(col) do
			if not hget(CAVE, ix, iz) and hh * LH > by then by, bx, bz = hh * LH, ix * CELL + CELL / 2, iz * CELL + CELL / 2 end
		end
	end
	local k = kit("SummitCairn", W(bx, bz, 20, by + CAP), cur)
	k.b(-1.6, 1.6, 0, 1.0, -1.6, 1.6, I.rockB, M.Slate)
	k.b(-1.2, 1.2, 1.0, 1.9, -1.1, 1.3, I.rockA, M.Rock)
	k.b(-.8, .8, 1.9, 2.6, -.8, .8, I.rockC, M.Slate)
	k.b(-.15, .15, 2.6, 9, -.15, .15, I.plankD, M.Wood)
	k.b(.15, 3.4, 7.2, 9, -.03, .03, rgb(196, 64, 48), M.Fabric)
end

-- ---------------------------------------------------------------- PATIKALAR (1 stud izgara) + ACIKLIKLAR
folder("Paths")
local PATHS = {
	{ 9, { 20, -209 }, { 16, -185 }, { 8, -150 }, { 2, -115 }, { -4, -80 }, { -8, -58 } },
	{ 6, { 6, -135 }, { 43, -135 } },
	{ 5, { -30, -5 }, { -55, 12 }, { -80, 22 }, { -87, 24.5 } },
	{ 5, { -55, 12 }, { -80, 55 }, { -105, 80 }, { -112, 87 } },
	{ 5, { -35, 8 }, { -45, 60 }, { -52, 107 } },
	{ 5, { -2, 10 }, { 4, 55 }, { 8.5, 89 } },
	{ 5, { -35, -45 }, { -70, -78 }, { -95, -95 } },
	{ 5, { 16, -8 }, { 40, 30 }, { 58, 70 }, { 72, 86 } },
	{ 3.4, { -135, -100 }, { -170, -84 } },
	{ 3.4, { -118, 82 }, { -150, 70 } },
	{ 3.4, { -60, 128 }, { -118, 148 } },
	{ 3.4, { -60, 60 }, { -75, 70 } },
	{ 3.4, { -125, -125 }, { -148, -138 } },
}
local CLEAR = { { CAMP[1], CAMP[2], 34 }, { TENTC[1], TENTC[2], 30 } }
local CLEAR_RECT = { { 22, 78, -54, -30 } }
do
	-- yarim studluk izgara (kenarlar ince basamakli), dolu izgaraya 1 studluk hucrelerle bakar
	local RS = .5
	local NX, NZ = math.floor(GW / RS), math.floor(GHt / RS)
	local TYPE = {}
	local function key(ix, iz) return iz * NX + ix end
	local function setT(x, z, t)
		local ix, iz = math.floor((x - GX0) / RS), math.floor((z - GZ0) / RS)
		if ix < 0 or iz < 0 or ix >= NX or iz >= NZ then return end
		-- hucrenin dort kosesi de bos olmali
		local h = RS / 2
		if occAt(x - h + .01, z - h + .01) > 0 or occAt(x + h - .01, z - h + .01) > 0 or occAt(x - h + .01, z + h - .01) > 0 or occAt(x + h - .01, z + h - .01) > 0 then return end
		local kk = key(ix, iz)
		if (TYPE[kk] or 0) < t then TYPE[kk] = t end
	end
	local function noiseW(x, z) return (vnoise(x / 5, z / 5, 31) - .5) * 1.4 end
	for _, p in ipairs(PATHS) do
		local w = p[1]
		for i = 2, #p - 1 do
			local a, b = Vector2.new(p[i][1], p[i][2]), Vector2.new(p[i + 1][1], p[i + 1][2])
			local x0, x1 = math.min(a.X, b.X) - w, math.max(a.X, b.X) + w
			local z0, z1 = math.min(a.Y, b.Y) - w, math.max(a.Y, b.Y) + w
			local ab = b - a
			for x = x0, x1, RS do
				breathe((z1 - z0) / RS * 2)
				for z = z0, z1, RS do
					local cx, cz = (math.floor((x - GX0) / RS) + .5) * RS + GX0, (math.floor((z - GZ0) / RS) + .5) * RS + GZ0
					local pq = Vector2.new(cx, cz)
					local t = math.clamp((pq - a):Dot(ab) / ab:Dot(ab), 0, 1)
					local d = (pq - (a + ab * t)).Magnitude
					if d <= w / 2 + noiseW(cx, cz) * ((w > 4) and 1 or .5) then setT(cx, cz, 1) end
				end
			end
		end
	end
	for _, c in ipairs(CLEAR) do
		for x = c[1] - c[3] - 3, c[1] + c[3] + 3, RS do
			breathe(200)
			for z = c[2] - c[3] - 3, c[2] + c[3] + 3, RS do
				local cx, cz = (math.floor((x - GX0) / RS) + .5) * RS + GX0, (math.floor((z - GZ0) / RS) + .5) * RS + GZ0
				local dx, dz = cx - c[1], cz - c[2]
				local d = math.sqrt(dx * dx + dz * dz) + (vnoise(cx / 7, cz / 7, 41) - .5) * 5
				if d <= c[3] then setT(cx, cz, 2) end
			end
		end
	end
	local COL = { [1] = { I.dirt, M.Ground }, [2] = { I.dirtL, M.Ground } }
	local used = {}
	for iz = 0, NZ - 1 do
		breathe(NX)
		for ix = 0, NX - 1 do
			local kk = key(ix, iz)
			local t = TYPE[kk]
			if t and not used[kk] then
				local w = 1
				while ix + w < NX and TYPE[key(ix + w, iz)] == t and not used[key(ix + w, iz)] do w = w + 1 end
				local hgt, ok = 1, true
				while ok and iz + hgt < NZ do
					for q = 0, w - 1 do
						local k2 = key(ix + q, iz + hgt)
						if TYPE[k2] ~= t or used[k2] then ok = false break end
					end
					if ok then hgt = hgt + 1 end
				end
				for q = 0, w - 1 do for r2 = 0, hgt - 1 do used[key(ix + q, iz + r2)] = true end end
				local x0, z0 = GX0 + ix * RS, GZ0 + iz * RS
				B(cur, CF(), x0, x0 + w * RS, 0, .08, z0, z0 + hgt * RS, COL[t][1], COL[t][2], { name = (t == 1) and "Path" or "Clearing", noshadow = true })
			end
		end
	end
	for kk, t in pairs(TYPE) do
		local ix, iz = kk % NX, math.floor(kk / NX)
		occSet(GX0 + (ix + .5) * RS, GZ0 + (iz + .5) * RS, 1)
	end
end

-- aciklik ustundeki objeler (plakalarin ustunde, y = .08)
OBJ.Bonfire(W(CAMP[1], CAMP[2], 0, .08), FOLD.Camp, { s = 1.4 })
claim(CAMP[1], CAMP[2], 23, 23, 0, 15, 3)
for i = 0, 7 do
	local a = i * 45 + 22.5
	local x, z = CAMP[1] + 18.5 * math.sin(RAD(a)), CAMP[2] + 18.5 * math.cos(RAD(a))
	OBJ.LogBench(W(x, z, a, .08), FOLD.Camp, { l = 7 })
	claim(x, z, 7, 1.6, a, 2, 3)
end
do
	local k = kit("TentFirePit", W(TENTC[1], TENTC[2], 0, .08), FOLD.Tents)
	k.ring(0, 0, 2.6, 1.0, 0, .9, 12, I.stoneD, M.Slate)
	k.b(-1.8, 1.8, 0, .08, -1.8, 1.8, rgb(52, 46, 42), M.Slate)
	k.b(-1.4, 1.4, .08, .6, -.4, .4, I.barkD, M.Wood)
	k.b(-.4, .4, .6, 1.12, -1.4, 1.4, I.bark, M.Wood)
	local f = k.b(-.35, .35, 1.12, 2.4, -.35, .35, I.fire, M.Neon, { tr = .1 })
	local fi = Instance.new("Fire") fi.Size = 5 fi.Heat = 8 fi.Parent = f
	addLight(f, nil, 26, 1.2, rgb(255, 150, 70))
	claim(TENTC[1], TENTC[2], 8, 8, 0, 3, 3)
	for i = 0, 3 do
		local a = i * 90 + 45
		local x, z = TENTC[1] + 7.5 * math.sin(RAD(a)), TENTC[2] + 7.5 * math.cos(RAD(a))
		OBJ.LogBench(W(x, z, a, .08), FOLD.Tents, { l = 5 })
		claim(x, z, 5, 1.6, a, 2, 3)
	end
end

-- ---------------------------------------------------------------- FENERLER + TABELALAR (patika kenarinda)
folder("Lamps")
local lampN = 0
for _, q in ipairs({ { 12, -182, 90 }, { 2, -150, 90 }, { -4, -112, 90 }, { -11, -78, 90 }, { -26, -2, 30 }, { -66, 22, -20 },
	{ 34, 24, -60 }, { 52, 72, -50 }, { -84, -78, 40 }, { 28, -58, 0 }, { -42, 58, 90 }, { 10, 56, -90 }, { 30, -135, 180 } }) do
	if occFreeCircle(q[1], q[2], .9) then
		lampN = lampN + 1
		OBJ.LanternPost(W(q[1], q[2], q[3]), cur, { light = (lampN % 2 == 1) })
		claim(q[1], q[2], 1.6, 1.6, q[3], 8, 3)
	end
end
for _, q in ipairs({ { -24, -60, 30 }, { -60, 4, 0 }, { 26, 8, -40 } }) do
	if occFreeCircle(q[1], q[2], 1) then
		OBJ.Signpost(W(q[1], q[2], q[3]), cur)
		claim(q[1], q[2], 1, 1, q[3], 8, 3)
	end
end

-- ---------------------------------------------------------------- DEV AGACLAR
folder("Trees")
local GIANTS = { { -160, 65, 1.0, 101 }, { -130, 150, .95, 102 }, { -185, -80, 1.0, 103 }, { -55, -165, 1.05, 104 }, { 150, -118, 1.0, 105 },
	{ 196, 4, .95, 106 }, { 40, 175, 1.0, 108 }, { 125, -62, .9, 109 }, { -88, -28, .95, 110 }, { -48, -118, .9, 111 }, { 205, -140, 1, 112 }, { -200, 10, 1, 113 }, { 100, 185, 1, 114 }, { 150, 40, 1, 115 } }
local nGiant = 0
local function tryGiant(x, z, s, sd, hollow)
	s = s * 1.42
	for tries = 0, 10 do
		local ox = (tries == 0) and 0 or (lcg(sd + tries)(-12, 12))
		local oz = (tries == 0) and 0 or (lcg(sd + tries * 7)(-12, 12))
		if occFreeCircle(x + ox, z + oz, 8.5 * s) then
			local m = OBJ.GiantTree(W(x + ox, z + oz, (sd * 37) % 90), cur, s, sd, { hollow = hollow })
			if m then
				occCircle(x + ox, z + oz, 8 * s, 4)
				nGiant = nGiant + 1
				return true
			end
		end
	end
	return false
end
tryGiant(-20, 62, 1.0, 107, true)
for _, g in ipairs(GIANTS) do tryGiant(g[1], g[2], g[3], g[4]) end

-- ---------------------------------------------------------------- CAMLAR (orman kusaklari)
local ZONES = { { -150, 60, 125, 205 }, { -205, -140, -70, 140 }, { -210, -20, -205, -150 }, { 115, 220, -195, 60 }, { 40, 110, 150, 205 }, { -40, 40, 30, 80 } }
do
	local r = lcg(2024)
	local placed, tries = 0, 0
	while placed < 85 and tries < 3000 do
		tries = tries + 1
		breathe(400)
		local zn = ZONES[irand(r, 1, #ZONES)]
		local x, z = r(zn[1], zn[2]), r(zn[3], zn[4])
		if occFreeCircle(x, z, 4.5) then
			local s = r(.9, 1.45)
			local m = OBJ.Conifer(W(x, z, r(0, 90)), cur, s, 3000 + tries)
			if m then
				placed = placed + 1
				occCircle(x, z, 3, 4)
				occCircle(x, z, 7 * s, 2)
			end
		end
	end
	print("[Ada] cam", placed, tries)
end

-- ---------------------------------------------------------------- CALILAR, KAYALAR, EGRELTILER, CICEKLER, OTLAR
folder("Plants")
do
	local r = lcg(555)
	local function inIsland(x, z) return pointInPoly(GRASS, x, z) end
	-- kayalar (cim ustu + kumsal ustu)
	local nR, tries = 0, 0
	while nR < 34 and tries < 2500 do
		tries = tries + 1
		breathe(400)
		local x, z = r(-230, 235), r(-222, 218)
		local s = r(.8, 1.5)
		local yaw = r(0, 90)
		if inIsland(x, z) then
			if occFreeCircle(x, z, 4.2 * s + .8) and GREG.free(obbOf(W(x, z, yaw, 3 * s), V(7 * s, 6 * s, 7 * s))) then
				local m, rad = OBJ.Rocks(W(x, z, yaw), cur, s, 900 + tries)
				regBox(W(x, z, yaw, 3 * s), V(7.5 * s, 6 * s, 7.5 * s))
				occCircle(x, z, rad, 3)
				nR = nR + 1
			end
		elseif pointInPoly(insetPoly(OUTER, 4), x, z) and not pointInPoly(insetPoly(GRASS, -5), x, z) then
			-- kumsal: tamamen kum ustunde
			if GREG.free(obbOf(W(x, z, yaw, 3 * s - .4), V(7 * s, 6 * s, 7 * s))) and not (math.abs(x - DOCKX) < 12 and z < -195) then
				OBJ.Rocks(W(x, z, yaw, -.4), cur, s * .8, 900 + tries)
				regBox(W(x, z, yaw, 3 * s - .4), V(7.5 * s, 6 * s, 7.5 * s))
				nR = nR + 1
			end
		end
	end
	-- calilar: agaclarin ve yapilarin cevresinde + daginik
	local nB = 0
	tries = 0
	while nB < 230 and tries < 9000 do
		tries = tries + 1
		breathe(400)
		local x, z = r(-225, 225), r(-210, 210)
		local s = r(.75, 1.3)
		if occFreeCircle(x, z, 2.7 * s + .8) then
			local m, rad = OBJ.Bush(W(x, z, r(0, 90)), cur, s, 1200 + tries)
			occCircle(x, z, rad, 2)
			nB = nB + 1
		end
	end
	-- egreltiler
	local nF = 0
	tries = 0
	while nF < 150 and tries < 8000 do
		tries = tries + 1
		breathe(400)
		local x, z = r(-225, 225), r(-210, 210)
		if occFreeCircle(x, z, 3.0) and GREG.free(obbOf(W(x, z, 0, 1), V(4.4, 2, 4.4))) then
			OBJ.Fern(W(x, z, r(0, 90)), cur, 2000 + tries)
			occCircle(x, z, 2.2, 2)
			nF = nF + 1
		end
	end
	-- cicek obekleri
	local nP = 0
	tries = 0
	while nP < 80 and tries < 6000 do
		tries = tries + 1
		breathe(400)
		local gx, gz = r(-220, 220), r(-205, 205)
		if occFreeCircle(gx, gz, 2.4) then
			local col = FLOWER[irand(r, 1, #FLOWER)]
			for _ = 1, irand(r, 3, 5) do
				local x, z = gx + r(-1.6, 1.6), gz + r(-1.6, 1.6)
				if occFreeCircle(x, z, 1.1) then
					OBJ.Flower(W(x, z, r(0, 90)), cur, col, r(.8, 1.4))
					occCircle(x, z, .8, 2)
				end
			end
			nP = nP + 1
		end
	end
	-- ot obekleri (yogun)
	local nT = 0
	tries = 0
	while nT < 1500 and tries < 25000 do
		tries = tries + 1
		breathe(400)
		local x, z = r(-228, 228), r(-215, 215)
		if occFreeCircle(x, z, 1.8) then
			OBJ.Tuft(W(x, z, 0), cur, 5000 + tries, (r() < .25) and 1.5 or 1)
			occCircle(x, z, .75, 2)
			nT = nT + 1
		end
	end
	print(string.format("[Ada] kaya %d cali %d egrelti %d cicek obegi %d ot %d", nR, nB, nF, nP, nT))
end
print(string.format("[Ada] dev agac %d", nGiant))

-- =====================================================================================================
-- GORUNMEZ BARIYERLER: kiyinin hemen disinda (denize girilmez), iskele cevresinde
-- =====================================================================================================
do
	local BAR = Instance.new("Folder")
	BAR.Name = "Barriers"
	BAR.Parent = MAP
	local function wall(a, b, name)
		local d = b - a
		local L = d.Magnitude
		local mid = (a + b) / 2
		local cfw = CFrame.lookAt(V(mid.X, 39, mid.Y), V(b.X, 39, b.Y))
		local p = mk(V(2, 82, L + 3), cfw, C.white, M.Metal, { tr = 1, nq = true, noshadow = true, name = name or "Barrier" }, BAR)
		p.CanTouch = false
		return p
	end
	local OUT2 = insetPoly(OUTER, -2.5)
	local n = #OUT2
	for i = 1, n do
		local a, b = OUT2[i], OUT2[i % n + 1]
		-- iskelenin gectigi kenari bol
		local da, db = a.X - DOCKX, b.X - DOCKX
		if a.Y < -150 and b.Y < -150 and ((a.X - DOCKX) * (b.X - DOCKX) < 0) then
			local t0 = (DOCKX - 6.5 - a.X) / (b.X - a.X)
			local t1 = (DOCKX + 6.5 - a.X) / (b.X - a.X)
			wall(a, a + (b - a) * t0)
			wall(a + (b - a) * t1, b)
		else
			wall(a, b)
		end
	end
	local z0, z1 = DOCKZ - 3, DOCKZ + (dinfo.zEnd or -52) - 2
	for _, sx in ipairs({ -1, 1 }) do wall(Vector2.new(DOCKX + sx * 5.6, z0), Vector2.new(DOCKX + sx * 5.6, z1), "Barrier_Dock") end
	wall(Vector2.new(DOCKX - 6, z1), Vector2.new(DOCKX + 6, z1), "Barrier_DockEnd")
end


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
	{ -10, -1, 180 }, { 7, -13, 225 }, { 11, -33, 270 }, { 2, -47, 315 }, { -22, -49, 0 }, { -33, -38, 45 }, { -34, -16, 90 }, { -27, -4, 135 },
	{ 50, -25, 180 }, { -108, -96, 0 }, { 4, -92, 0 }, { -62, 38, 180 }, { 38, 20, 200 }, { -72, 58, 150 }, { 22, -62, 30 },
}
for _, s in ipairs(SPAWNS) do
	local p = mk(V(2, 1, 1), CF(s[1], (s[4] or 0) + 3, s[2]) * ANG(0, RAD(s[3]), 0), C.white, M.Metal,
		{ nc = true, nq = true, tr = 1, name = "Spawner" }, spf)
	p.CanTouch = false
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
		local L = game:GetService("Lighting")
		L.ClockTime = 15.2
		L.GeographicLatitude = 34
		L.Brightness = 2.4
		L.ExposureCompensation = .05
		L.Ambient = Color3.fromRGB(70, 84, 70)
		L.OutdoorAmbient = Color3.fromRGB(124, 146, 120)
		L.ColorShift_Top = Color3.fromRGB(255, 238, 206)
		L.ColorShift_Bottom = Color3.fromRGB(60, 84, 56)
		L.EnvironmentDiffuseScale = .7
		L.EnvironmentSpecularScale = .6
		L.GlobalShadows = true
		L.ShadowSoftness = .3
		for _, c in ipairs(L:GetChildren()) do
			if c:IsA("Atmosphere") or c:IsA("ColorCorrectionEffect") or c:IsA("BloomEffect") or c:IsA("SunRaysEffect") or c:IsA("DepthOfFieldEffect") then c:Destroy() end
		end
		local a = Instance.new("Atmosphere")
		a.Density, a.Offset, a.Glare, a.Haze = .3, .2, .18, 1.3
		a.Color, a.Decay = Color3.fromRGB(196, 216, 188), Color3.fromRGB(100, 130, 96)
		a.Parent = L
		local cc = Instance.new("ColorCorrectionEffect")
		cc.Brightness, cc.Contrast, cc.Saturation = .01, .08, .14
		cc.TintColor = Color3.fromRGB(242, 255, 238)
		cc.Parent = L
		local bl = Instance.new("BloomEffect")
		bl.Intensity, bl.Size, bl.Threshold = .32, 22, 1.8
		bl.Parent = L
		local sr = Instance.new("SunRaysEffect")
		sr.Intensity, sr.Spread = .05, .45
		sr.Parent = L
	end

	local plr = Players.LocalPlayer
	local ch = plr and (plr.Character or plr.CharacterAdded:Wait())
	local hrp = ch and ch:WaitForChild("HumanoidRootPart", 10)
	if hrp then hrp.CFrame = O * CF(SPAWNS[1][1], 3.2, SPAWNS[1][2]) * ANG(0, RAD(SPAWNS[1][3]), 0) end
end

