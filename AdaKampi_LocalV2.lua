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
	{ "camp", -10, -25, 36, 48 }, { "tents", -115, -105, 40, 52 }, { "pav", 50, -40, 34, 46, "camp" },
	{ "cab1", -95, 30, 23, 36 }, { "cab2", -120, 95, 23, 36 }, { "cab3", -55, 118, 23, 36 }, { "cab4", 10, 100, 23, 36 },
	{ "out1", -75, 72, 9, 18 }, { "cave", 106, 98, 40, 50 }, { "caveM", 70, 88, 12, 22, "cave" }, { "caveA", 146, 108, 8, 16, "cave" },
	{ "look", -150, 66, 8, 16 },
}
-- kulubeler (x, z, yaw): on yuzleri patikaya bakar
local CABINS = { { -95, 30, -55 }, { -120, 95, -45 }, { -55, 118, -15 }, { 10, 100, 10 } }
local function cabinFront(i, d)
	local c = CABINS[i]
	local a = math.rad(c[3])
	return { c[1] - math.sin(a) * d, c[2] - math.cos(a) * d }
end
-- PATIKALAR: kontrol noktalari (genislik, noktalar...). Gercek iz bunlarin etrafinda zikzak cizer.
local PATHS = {
	{ 6, { 20, -209 }, { 17, -186 }, { 9, -160 }, { 4, -132 }, { -2, -104 }, { -6, -80 }, { -8, -62 } },
	{ 5, { -36, -10 }, { -58, 4 }, cabinFront(1, 24), cabinFront(1, 16.6) },
	{ 4.5, { -60, 6 }, { -66, 26 }, { -72, 46 }, { -90, 66 }, cabinFront(2, 24), cabinFront(2, 16.6) },
	{ 3.4, { -72, 46 }, { -76, 58 }, { -75, 64 } },
	{ 5, { -32, 8 }, { -40, 34 }, { -45, 60 }, cabinFront(3, 24), cabinFront(3, 16.6) },
	{ 5, { -2, 10 }, { 1, 32 }, { 4, 55 }, cabinFront(4, 24), cabinFront(4, 16.6) },
	{ 4.5, cabinFront(3, 24), { -32, 92 }, { -14, 86 }, cabinFront(4, 24) },
	{ 5, { -38, -50 }, { -60, -68 }, { -82, -86 }, { -98, -96 } },
	{ 5, { 16, -4 }, { 30, 18 }, { 44, 36 }, { 52, 50 }, { 56, 68 }, { 57, 84 } },
	{ 3.4, { -90, 66 }, { -118, 64 }, { -134, 63 }, { -145, 66 } },
}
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
	local n = (vnoise(x / 58, z / 58, 1) - .5) * 15 + (vnoise(x / 23, z / 23, 2) - .5) * 6 + (vnoise(x / 9, z / 9, 5) - .5) * 1.6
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
	for _, f in pairs(FLAT) do
		local d = math.sqrt((x - f.x) ^ 2 + (z - f.z) ^ 2)
		if d < f.r1 then
			local w = 1 - sstep(f.r0, f.r1, d)
			h = h + (f.h - h) * w
		end
	end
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
	for _, f in pairs(FLAT) do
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
	local p = mk(V(sx, sy, sz), cf, col or rpick(RCOL), rpick(RMAT), nil, par)
	if moss then
		local mt = .35
		mk(V(sx * .82, mt, sz * .82), cf * CF(rrk(-.06, .06) * sx, sy / 2 + mt / 2, rrk(-.06, .06) * sz), (rrk() < .5) and I.rockM or rgb(84, 118, 58), M.Grass, nil, par)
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
	local p = mk(size, cf, col or rpick(RCOL), rpick(RMAT), nil, par)
	GREG.add(obbOf(cf, size))
	return p
end
-- bosluga giren kayayi dilimle: uzun yatay eksen boyunca ~2 studluk sutunlar, her sutunda bosluga girmeyen
-- dikey parcalar birlestirilir (ust kisim kemer gibi kalir)
local function rockCut(par, cf, size, col)
	if not hitsVoid(cf, size) then return rockAt(par, cf, size, col) end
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
	local t = -2
	while t < CLen + 4 do
		local L = rrk(6.5, 9.5)
		for _, sd in ipairs({ -1, 1 }) do
			local th = rrk(6, 9)
			local hh = rrk(15, 21)
			local x, y, z = along(t + L / 2, sd * (6.5 + .5 + th / 2), CFL - 2 + hh / 2)
			local cf = CF(x, y, z) * ANG(0, yawC + rrk(-.05, .05), 0) * ANG(0, 0, sd * rrk(0, .06))
			if hitsVoid(cf, V(th, hh, L)) then cf = CF(x, y, z) * ANG(0, yawC, 0) end
			rockCut(cv, cf, V(th, hh, L))
		end
		-- tavan (agizdan 12 stud iceriden itibaren)
		if t > 10 then
			local th = rrk(5, 8)
			local x, y, z = along(t + L / 2, 0, CFL + 12 + .5 + th / 2)
			local cf = CF(x, y, z) * ANG(0, yawC + rrk(-.08, .08), 0) * ANG(rrk(-.04, .04), 0, rrk(-.05, .05))
			local sz = V(13 + 2 * 7 + rrk(0, 4), th, L + 1)
			if hitsVoid(cf, sz) then cf = CF(x, y + 1.5, z) * ANG(0, yawC, 0) end
			rockCut(cv, cf, sz)
		end
		t = t + L - .5
	end
	-- oda: dort duvar + tavan izgarasi
	local cx, cz, W2, D2, HH = 127, 104, 15, 13, 16
	for _, sd in ipairs({ -1, 1 }) do
		local z = -D2
		while z < D2 do
			local L = rrk(7, 10)
			local th = rrk(7, 10)
			local hh = rrk(20, 26)
			rockCut(cv, CF(cx + sd * (W2 + .5 + th / 2), CFL - 2 + hh / 2, cz + z + L / 2), V(th, hh, L))
			z = z + L - .4
		end
		local x = -W2 - 9
		while x < W2 + 9 do
			local L = rrk(7, 10)
			local th = rrk(7, 10)
			local hh = rrk(20, 26)
			local cf = CF(cx + x + L / 2, CFL - 2 + hh / 2, cz + sd * (D2 + .5 + th / 2))
			rockCut(cv, cf, V(L, hh, th))
			x = x + L - .4
		end
	end
	for gx = -W2 - 2, W2 + 2, 9 do
		for gz = -D2 - 2, D2 + 2, 9 do
			local th = rrk(6, 9)
			local cf = CF(cx + gx + 4.5, CFL + HH + .5 + th / 2, cz + gz + 4.5) * ANG(rrk(-.05, .05), rrk(0, 6.28), rrk(-.05, .05))
			local sz = V(rrk(10, 14), th, rrk(10, 14))
			if hitsVoid(cf, sz) then cf = cf + V(0, 2, 0) end
			rockCut(cv, cf, sz)
		end
	end
	-- girinti
	for _, q in ipairs({ { 147, 101, 12, 4 }, { 147, 115, 12, 4 }, { 153.5, 108, 4, 18 } }) do
		rockCut(cv, CF(q[1], CFL - 2 + 8, q[2]), V(q[3], 16, q[4]))
	end
	rockCut(cv, CF(148.5, CFL + 11.5 + 3, 108), V(12, 6, 18))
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
				local n = irand(rrk, 3, 4)
				for k = 1, n do
					local q = p + Vector2.new(rrk(-4, 4), rrk(-4, 4))
					local tall = (rrk() < .45) and rrk(22, 34) or rrk(10, 20)
					local sx, sz = rrk(9, 18), rrk(8, 15)
					if pointInPoly(GIN6, q.X, q.Y) and clearOK(q.X, q.Y, math.max(sx, sz) * .7) then
						rock(rg, q.X, q.Y, sx, tall, sz, yaw + rrk(-.4, .4), rrk(-.2, .2), rrk(-.2, .2), 2.5, rrk() < .5)
					end
				end
				t = t + rrk(6, 8.5)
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
		-- kesik uc: acik renk disk + koyu oz (yillik halka gorunumu)
		if axis == "x" then
			CY(m, cf, "x", (sgn > 0) and px or (px - .05), py, pz, .05, LG - .08, endC, M.Wood)
			CY(m, cf, "x", (sgn > 0) and (px + .05) or (px - .07), py, pz, .02, LG * .45, rgb(150, 110, 70), M.Wood)
		else
			CY(m, cf, "z", px, py, (sgn > 0) and pz or (pz - .05), .05, LG - .08, endC, M.Wood)
			CY(m, cf, "z", px, py, (sgn > 0) and (pz + .05) or (pz - .07), .02, LG * .45, rgb(150, 110, 70), M.Wood)
		end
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
	local rz0, rz1 = -hd - PD - .4, hd
	-- veranda direkleri (kutuk) + korkuluk kutukleri + ust kiris
	for _, sx in ipairs({ -1, 1 }) do
		CY(m, cf, "y", sx * (hw - 1.4), FT, -hd - PD + .9, yb - FT, .9, I.logD, M.Wood)
		CY(m, cf, "z", sx * (hw - 1.4), FT + 2.6, -hd - PD + 1.35, PD - 1.35 - OV - .45, .5, I.log, M.Wood)
	end
	TRI(m, cf, 0, yb, -E, Hr, rz0, rz1, I.roofD, M.WoodPlanks)
	TRI(m, cf, 0, yb, E, Hr, rz0, rz1, I.roofD, M.WoodPlanks)
	roofRows(m, cf, E, Hr, yb, rz0, rz1, 1.1, I.roof, I.roofD, M.WoodPlanks, .14, .8)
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
			if not (o.gapBay and o.gapBay.sx == sx and math.abs(zs[i] - o.gapBay.z) < .1) then
				B(m, cf, sx * (hw - .3) - .1, sx * (hw - .3) + .1, DY + 3.0, DY + 3.3, zs[i + 1] + .25, zs[i] - .25, rgb(180, 160, 120), M.Fabric)
			end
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
				if P.put(fr * CF(w0 + l1 / 2, 1.2, off), V(l1, 2.4, 1.3), I.barkD, M.Wood) then
					P.put(fr * CF(w0 + l1 + l2 / 2, .55, off), V(l2, 1.1, 1.0), I.bark, M.Wood)
				end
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
		local L = (21 - 10 * hf) * r(.85, 1.15)
		local th = 1.0 - hf * .35
		local elev = r(14, 34)
		local br = P.stick(P.side(ax[1], ax[2], (b * 3 + seed) % 4, ly, elev), L, th, (b % 2 == 0) and I.bark or I.barkD, M.Wood)
		if br then
			-- yan dallar + yapraklar
			for ti, tp in ipairs({ .3, .48, .64, .8, .94 }) do
				local tl = r(4.5, 7.5)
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
	local pal = { rgb(38, 82, 52), rgb(30, 70, 46), rgb(44, 92, 58), rgb(34, 76, 48) }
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
	local ty = trunkH + layers * SP
	mk(V(2.0 * s, 2.2 * s, 2.0 * s), cf * CF(0, ty + 1.1 * s, 0), pal[1], M.LeafyGrass, { nc = true }, m)
	mk(V(1.0 * s, 1.4 * s, 1.0 * s), cf * CF(0, ty + 2.9 * s, 0) * ANG(0, PI / 4, 0), pal[3], M.LeafyGrass, { nc = true }, m)
	return m
end

-- -------------------------------------------------------------------------------- CALI (orta kutu + yuzlerine temasli yan kutular + ust)
function OBJ.Bush(cf, par, s, seed)
	local k = kit("Bush", cf, par, true, s)
	local r = lcg(seed)
	local w, h = r(1.8, 2.8), r(1.4, 2.4)
	local hw = w / 2
	local col = function() return I.leaf[irand(r, 1, #I.leaf)] end
	k.b(-hw, hw, 0, h, -hw, hw, col(), M.LeafyGrass)
	local n = irand(r, 1, 3)
	for f = 0, n - 1 do
		local lw = r(.7, 1.3)
		local sw = r(.5, .95) * hw
		local sh = h * r(.45, .8)
		local fr = ANG(0, f * PI / 2, 0)
		local off = r(-hw + sw, hw - sw)
		local c = fr * CF(hw + lw / 2, sh / 2, off)
		k.br(c.X, c.Y, c.Z, lw, sh, 2 * sw, fr, col(), M.LeafyGrass)
	end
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
function OBJ.Flower(cf, par, col, hh, kind)
	local m = model("Flower", par)
	local nc = { nc = true }
	kind = kind or 1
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

-- -------------------------------------------------------------------------------- BUYUK TEKNE (iskeleye bagli; pruva -Z)
function OBJ.Boat(cf, par, o)
	local m = model("Boat", par)
	local wl = -1.25
	local hull, hullD, red, deckC = rgb(232, 228, 214), rgb(36, 66, 92), rgb(150, 44, 38), rgb(176, 132, 88)
	local L, Wd, BOW = 46, 13, 9
	local hw = Wd / 2
	local z0 = -L / 2 + BOW
	local function w2(x, z) local p = cf * V(x, 0, z) return Vector2.new(p.X, p.Z) end
	local tiers = { { wl, wl + 1.0, hw - 1.8, hullD, 3 }, { wl + 1.0, wl + 2.4, hw - .8, hullD, 1.6 }, { wl + 2.4, wl + 2.7, hw - .5, red, 1.0 }, { wl + 2.7, wl + 4.6, hw, hull, 0 } }
	for _, t in ipairs(tiers) do
		local sh = t[5]
		B(m, cf, -t[3], t[3], t[1], t[2], z0, L / 2 - sh * .5, t[4], M.Metal)
		-- pruva: iki yarim ucgen (sivri burun)
		triPrism(m, w2(-t[3], z0), w2(t[3], z0), w2(0, -L / 2 + sh * .8), t[1], t[2], t[4], M.Metal)
	end
	local DY = wl + 4.6
	-- guverte: tahta seritler (boyuna)
	local nS = 12
	for i = 0, nS - 1 do
		local x0 = -hw + .4 + i * (Wd - .8) / nS
		B(m, cf, x0, x0 + (Wd - .8) / nS - .04, DY, DY + .12, z0, L / 2 - .4, (i % 2 == 0) and deckC or rgb(160, 118, 78), M.WoodPlanks)
	end
	-- guverte bordasi: kupeste (yan duvar) + ustte ahsap tirabzan
	local G0, G1 = (o and o.gap or 0) - 1.75, (o and o.gap or 0) + 1.75     -- iskele tarafinda binis acikligi
	for _, sx in ipairs({ -1, 1 }) do
		local xa, xb = sx > 0 and hw - .4 or -hw, sx > 0 and hw or -hw + .4
		local xa2, xb2 = sx > 0 and hw - .5 or -hw, sx > 0 and hw or -hw + .5
		local runs = (sx < 0) and { { z0, G0 }, { G1, L / 2 - .4 } } or { { z0, L / 2 - .4 } }
		for _, rn in ipairs(runs) do
			B(m, cf, xa, xb, DY, DY + 1.5, rn[1], rn[2], hull, M.Metal)
			B(m, cf, xa2, xb2, DY + 1.5, DY + 1.7, rn[1], rn[2], I.plankD, M.Wood)
		end
		if sx < 0 then
			-- aciklik esigi (guverte seviyesinde)
			B(m, cf, -hw, -hw + .4, DY, DY + .12, G0, G1, I.plankD, M.Wood)
		end
	end
	B(m, cf, -hw + .4, hw - .4, DY, DY + 1.5, L / 2 - .4, L / 2, hull, M.Metal)
	B(m, cf, -hw, hw, DY + 1.5, DY + 1.7, L / 2 - .4, L / 2, I.plankD, M.Wood)
	-- pruva guvertesi (ucgen) + pruva kupestesi
	triPrism(m, w2(-hw + .4, z0), w2(hw - .4, z0), w2(0, -L / 2 + 1.2), DY, DY + .12, deckC, M.WoodPlanks)
	-- pruva korkulugu: direkler + iki egik boru
	for _, sx in ipairs({ -1, 1 }) do
		local a = Vector3.new(sx * (hw - .2), 0, z0)
		local b = Vector3.new(0, 0, -L / 2 + 1.0)
		for k = 0, 3 do
			local p = a:Lerp(b, (k + .5) / 4.3)
			B(m, cf, p.X - .1, p.X + .1, DY + .12, DY + 2.2, p.Z - .1, p.Z + .1, rgb(200, 200, 205), M.Metal)
		end
		local mid = a:Lerp(b, .5)
		local dir = (b - a)
		local c2 = cf * CF(mid.X, DY + 2.27, mid.Z) * CFrame.lookAt(V(), dir)
		mk(V(.14, .14, dir.Magnitude * .9), c2, rgb(200, 200, 205), M.Metal, nil, m)
	end
	-- capa ve zincir deligi (pruva)
	B(m, cf, -.6, .6, DY + .12, DY + .5, -L / 2 + 4.6, -L / 2 + 5.8, rgb(60, 60, 64), M.Metal)
	-- dumen evi (kabin): kic tarafta
	local cz0, cz1 = 4, 15
	local cw = 4.4
	local CH = 7
	local glass = rgb(150, 190, 210)
	for _, sx in ipairs({ -1, 1 }) do
		local xa, xb = sx > 0 and cw - .4 or -cw, sx > 0 and cw or -cw + .4
		B(m, cf, xa, xb, DY + .12, DY + 3, cz0, cz1, hull, M.Metal)
		B(m, cf, xa, xb, DY + 5.2, DY + CH, cz0, cz1, hull, M.Metal)
		B(m, cf, xa, xb, DY + 3, DY + 5.2, cz0, cz0 + .8, hull, M.Metal)
		B(m, cf, xa, xb, DY + 3, DY + 5.2, cz1 - .8, cz1, hull, M.Metal)
		B(m, cf, xa, xb, DY + 3, DY + 5.2, cz0 + 5.1, cz0 + 5.9, hull, M.Metal)
		B(m, cf, xa + .15, xb - .15, DY + 3, DY + 5.2, cz0 + .8, cz0 + 5.1, glass, M.Glass, { tr = .45 })
		B(m, cf, xa + .15, xb - .15, DY + 3, DY + 5.2, cz0 + 5.9, cz1 - .8, glass, M.Glass, { tr = .45 })
	end
	-- on duvar: genis cam
	B(m, cf, -cw + .4, cw - .4, DY + .12, DY + 3, cz0, cz0 + .4, hull, M.Metal)
	B(m, cf, -cw + .4, cw - .4, DY + 5.4, DY + CH, cz0, cz0 + .4, hull, M.Metal)
	B(m, cf, -cw + .4, -.3, DY + 3, DY + 5.4, cz0 + .1, cz0 + .3, glass, M.Glass, { tr = .45 })
	B(m, cf, -.3, .3, DY + 3, DY + 5.4, cz0, cz0 + .4, hull, M.Metal)
	B(m, cf, .3, cw - .4, DY + 3, DY + 5.4, cz0 + .1, cz0 + .3, glass, M.Glass, { tr = .45 })
	-- arka duvar: kapi boslugu (acik gecis, 4 genis)
	B(m, cf, -cw + .4, -2, DY + .12, DY + CH, cz1 - .4, cz1, hull, M.Metal)
	B(m, cf, 2, cw - .4, DY + .12, DY + CH, cz1 - .4, cz1, hull, M.Metal)
	B(m, cf, -2, 2, DY + 6.2, DY + CH, cz1 - .4, cz1, hull, M.Metal)
	-- cati + saçak + radar + korna
	B(m, cf, -cw - .5, cw + .5, DY + CH, DY + CH + .35, cz0 - 1, cz1 + .5, rgb(210, 206, 196), M.Metal)
	B(m, cf, -.2, .2, DY + CH + .35, DY + CH + 2.4, cz0 + 4, cz0 + 4.4, rgb(70, 70, 76), M.Metal)
	B(m, cf, -1.6, 1.6, DY + CH + 2.4, DY + CH + 2.6, cz0 + 3.95, cz0 + 4.45, rgb(70, 70, 76), M.Metal)
	CY(m, cf, "y", -2.6, DY + CH + .35, cz0 + 8, 1.0, .6, red, M.Metal)
	CY(m, cf, "y", -2.6, DY + CH + 1.35, cz0 + 8, .3, .9, rgb(40, 40, 44), M.Metal)
	-- kabin ici: dumen konsolu, dumen tekerlegi, koltuk, harita masasi
	B(m, cf, -2.8, 2.8, DY + .12, DY + 2.6, cz0 + .4, cz0 + 1.6, rgb(70, 74, 80), M.Metal)
	B(m, cf, -2.6, 2.6, DY + 2.6, DY + 2.7, cz0 + .4, cz0 + 1.6, rgb(30, 32, 36), M.Slate)
	B(m, cf, -1.4, -.4, DY + 2.7, DY + 2.75, cz0 + .7, cz0 + 1.3, rgb(60, 140, 90), M.Neon)
	B(m, cf, .6, 1.6, DY + 2.7, DY + 2.75, cz0 + .7, cz0 + 1.3, rgb(80, 120, 170), M.Neon)
	B(m, cf, -.1, .1, DY + 1.6, DY + 2.4, cz0 + 1.6, cz0 + 1.9, rgb(50, 50, 54), M.Metal)
	local wc = cf * CF(0, DY + 2.0, cz0 + 1.9)
	mk(V(.14, .42, .42), wc * CF(0, 0, .07) * ANG(0, PI / 2, 0), rgb(90, 60, 36), M.Wood, { shape = "Cyl" }, m)
	for q = 0, 7 do
		mk(V(.5, .12, .12), wc * ANG(0, 0, q * PI / 4) * CF(.21 + .25, 0, .07), rgb(120, 80, 48), M.Wood, nil, m)
	end
	B(m, cf, -1.0, 1.0, DY + .12, DY + 1.8, cz0 + 4.6, cz0 + 5.8, rgb(60, 44, 36), M.Fabric)
	B(m, cf, -1.0, 1.0, DY + 1.8, DY + 3.6, cz0 + 5.8, cz0 + 6.2, rgb(60, 44, 36), M.Fabric)
	B(m, cf, cw - 2.6, cw - .4, DY + .12, DY + 2.8, cz1 - 3.2, cz1 - 1.2, I.plankD, M.Wood)
	B(m, cf, cw - 2.5, cw - .5, DY + 2.8, DY + 2.82, cz1 - 3.1, cz1 - 1.3, rgb(220, 206, 170), M.Fabric)
	local lamp = B(m, cf, -.4, .4, DY + CH - .4, DY + CH, cz0 + 7.6, cz0 + 8.4, rgb(255, 236, 200), M.Neon)
	addLight(lamp, nil, 14, .7, rgb(255, 220, 170))
	-- direk + bom + halatlar
	CY(m, cf, "y", 0, DY + .12, -6, 18, .8, rgb(220, 216, 206), M.Metal)
	CY(m, cf, "z", 0, DY + 3, -5.6, 8, .45, I.plankD, M.Wood)
	for _, sx in ipairs({ -1, 1 }) do
		local a = cf * V(sx * .445, DY + 17.6, -6)
		local b = cf * V(sx * (hw - .25), DY + 1.75, -6.8)
		mk(V(.08, .08, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), rgb(200, 190, 160), M.Fabric, { nc = true }, m)
	end
	do
		local a = cf * V(0, DY + 17.6, -6.442)
		local b = cf * V(0, DY + 2.3, -L / 2 + 1.6)
		mk(V(.08, .08, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), rgb(200, 190, 160), M.Fabric, { nc = true }, m)
	end
	B(m, cf, -.8, .8, DY + 18.12, DY + 18.5, -6.4, -5.6, rgb(255, 240, 200), M.Neon)
	-- bayrak (kicta) + seyir fenerleri
	CY(m, cf, "y", 0, DY + 1.7, L / 2 - .2, 5, .2, rgb(200, 200, 205), M.Metal)
	B(m, cf, -.02, .02, DY + 5.2, DY + 6.5, L / 2 - .1, L / 2 + 2, rgb(40, 90, 150), M.Fabric, { nc = true })
	B(m, cf, -hw - .1, -hw, DY + 1.0, DY + 1.4, z0 + 1, z0 + 1.6, rgb(220, 40, 40), M.Neon)
	B(m, cf, hw, hw + .1, DY + 1.0, DY + 1.4, z0 + 1, z0 + 1.6, rgb(40, 200, 80), M.Neon)
	-- can simidi (kabin yan duvarinda, 8 parcali halka)
	for _, sx in ipairs({ -1, 1 }) do
		local rc = cf * CF(sx * (cw + .175), DY + 1.6, cz0 + 8.5) * ANG(0, PI / 2, 0)
		for q = 0, 7 do
			local a = q * PI / 4
			mk(V(.52, .3, .35), rc * CF(math.cos(a) * .85, math.sin(a) * .85, 0) * ANG(0, 0, a + PI / 2), (q % 2 == 0) and rgb(240, 110, 40) or rgb(240, 240, 240), M.Plastic, nil, m)
		end
	end
	-- usturmaca (iskele tarafi +X): silindirler
	for i = 0, 3 do
		CY(m, cf, "y", -hw - .35, wl + 1.6, z0 + 4 + i * 8, 1.6, .7, rgb(30, 30, 34), M.Plastic)
	end
	-- kic: motor kapagi + iki koltuk + halat bobini
	B(m, cf, -2, 2, DY + .12, DY + 1.3, cz1 + 1.5, cz1 + 4.5, rgb(200, 196, 186), M.Metal)
	for _, sx in ipairs({ -1, 1 }) do
		B(m, cf, sx * (hw - 2.6) - .8, sx * (hw - 2.6) + .8, DY + .12, DY + 1.3, cz1 + 3, cz1 + 5, rgb(40, 90, 150), M.Fabric)
	end
	for k = 0, 2 do CY(m, cf, "y", -hw + 2.3, DY + .12 + k * .28, z0 + 3, .28, 1.6 - k * .3, rgb(210, 190, 140), M.Fabric) end
	-- guverte bari: kasalar
	B(m, cf, 2.2, 4.2, DY + .12, DY + 1.8, -2, 0, I.plank, M.WoodPlanks)
	B(m, cf, 2.5, 3.9, DY + 1.8, DY + 3.0, -1.8, -.4, I.plankD, M.WoodPlanks)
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
	local fy = 1.0 + 6.2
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

-- -------------------------------------------------------------------------------- KANO (kumsalda, ters cevrilmis degil: ici bos govde + oturaklar + kurek)
function OBJ.Canoe(cf, par, col)
	local m = model("Canoe", par)
	local L, Wd = 12, 2.6
	local hw = Wd / 2
	local y0 = 0
	B(m, cf, -hw + .4, hw - .4, y0, y0 + .2, -L / 2 + 2, L / 2 - 2, col, M.Wood)
	for _, sx in ipairs({ -1, 1 }) do
		B(m, cf, sx > 0 and hw - .2 or -hw, sx > 0 and hw or -hw + .2, y0 + .2, y0 + 1.1, -L / 2 + 2, L / 2 - 2, col, M.Wood)
		B(m, cf, sx > 0 and hw - .25 or -hw, sx > 0 and hw or -hw + .25, y0 + 1.1, y0 + 1.22, -L / 2 + 2, L / 2 - 2, I.plankD, M.Wood)
	end
	-- uclar: iki egik kama (sivri burun), dolu
	for _, e in ipairs({ -1, 1 }) do
		local zc = e * (L / 2 - 1)
		for _, sx in ipairs({ -1, 1 }) do
			mk(V(hw, 1.1, 2), cf * CF(sx * hw / 2, y0 + .55, zc) * ANG(0, (e > 0) and 0 or PI, 0) * ANG(0, 0, 0), col, M.Wood, { shape = "Wedge" }, m)
		end
	end
	for _, z in ipairs({ -2.6, 2.6 }) do B(m, cf, -hw + .2, hw - .2, y0 + .7, y0 + .85, z - .35, z + .35, I.plank, M.WoodPlanks) end
	B(m, cf, -.12, .12, y0 + .2, y0 + .32, -3.6, 1.8, I.plankD, M.Wood)
	B(m, cf, -.3, .3, y0 + .2, y0 + .3, 1.8, 3.4, I.plankD, M.Wood)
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
OBJ.Flagpole(W(-38, -30, -60, YC), cur)
claim(-38, -30, 3.2, 3.2, -60, 30, 3, 1, YC)
OBJ.Woodpile(W(16, -40, 200, YC), cur, { l = 8 })
claim(16, -40, 8.8, 3.6, 200, 4.4, 3, 1, YC)
OBJ.AxeStump(W(4, -48, 0, YC + .01), cur)
claim(4, -48, 9, 5.5, 0, 4.5, 3, 1, YC)
OBJ.Signpost(W(-30, -46, 30, YC), cur)
claim(-30, -46, 1.4, 1.4, 30, 8, 3, 1, YC)

-- ---------------------------------------------------------------- YEMEK KAMERIYESI (uzun ahsap masa) + MUTFAK
folder("Dining")
local YP = flatY("pav")
OBJ.Pavilion(W(50, -42, 0, YP), cur, { l = 52, w = 18 })
claim(50, -42, 55, 21.5, 0, 22, 3, 1, YP)
OBJ.Grill(W(74, -26, -90, YP), cur)
claim(74, -26, 3.2, 6.2, -90, 7.6, 3, 1, YP)
for i, q in ipairs({ { 72, -54.5, 10 }, { 75, -56.2, 35 }, { 70, -21, -15 } }) do
	OBJ.Crate(W(q[1], q[2], q[3], YP), cur, { s = 2.4 })
	claim(q[1], q[2], 2.4, 2.4, q[3], 2.4, 3, 1, YP)
end
for _, q in ipairs({ { 68, -58 }, { 80, -46 }, { 65.5, -20 } }) do
	OBJ.Barrel(W(q[1], q[2], 0, YP), cur)
	claim(q[1], q[2], 2.1, 2.1, 0, 3.4, 3, 1, YP)
end
for _, q in ipairs({ { 40, -14, 12 }, { 60, -16, -18 } }) do
	OBJ.PicnicTable(W(q[1], q[2], q[3], YP), cur)
	claim(q[1], q[2], 7, 6.2, q[3], 3.3, 3, 1, YP)
end

-- ---------------------------------------------------------------- KUTUK KULUBELER (silindir kutuk duvarlar)
folder("Cabins")
for i, c in ipairs(CABINS) do
	local y = flatY("cab" .. i)
	local cf = W(c[1], c[2], c[3], y)
	local m, info = OBJ.LogCabin(cf, cur, { w = 22, d = 16 })
	m.Name = "LogCabin" .. i
	local cc = cabinFront(i, 2.45)
	claim(cc[1], cc[2], 25.8, 26.9, c[3], 24, 3, .3, y)
	OBJ.CabinInterior(cf, m, { seed = i * 7, yb = info.yb })
	OBJ.CabinExtras(cf, m, {})
end

-- ---------------------------------------------------------------- CADIR ALANI
folder("Tents")
local function polar(a, r) return TENTC[1] + math.cos(RAD(a)) * r, TENTC[2] + math.sin(RAD(a)) * r end
for i, t in ipairs({ { 150, 26, I.canvas }, { 300, 26, I.canvasG } }) do
	local x, z = polar(t[1], t[2])
	local yaw = yawTo(x, z, TENTC[1], TENTC[2])
	OBJ.WallTent(W(x, z, yaw, YT), cur, { w = 16, d = 13, col = t[3] })
	claim(x, z, 17, 15, yaw, 18, 3, 1, YT)
end
for i, t in ipairs({ { 0, false, I.canvasO }, { 75, true, I.canvasB }, { 110, false, I.canvasO }, { 200, true, I.canvasG }, { 245, false, I.canvasB } }) do
	local x, z = polar(t[1], 22)
	local yaw = yawTo(x, z, TENTC[1], TENTC[2])
	local tm = OBJ.ATent(W(x, z, yaw, YT), cur, { hide = t[2], col = t[3], w = 8, l = 10, h = 6.6 })
	OBJ.ATentDecor(W(x, z, yaw, YT), tm, { w = 8, l = 10 })
	claim(x, z, 9.2, 12, yaw, 7, 3, 1, YT)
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
	claim(-75, 72, 6.4, 6.4, yaw, 10, 3, 1, y1)
	local yaw2 = yawTo(-142, -125, TENTC[1], TENTC[2])
	OBJ.Outhouse(W(-142, -125, yaw2, YT + .01), cur)
	claim(-142, -125, 6.4, 6.4, yaw2, 10, 3, 1, YT)
end

-- ---------------------------------------------------------------- ISKELE + BUYUK TEKNE + SANDAL
folder("Harbor")
local DOCKX, DOCKZ = 20, -211.4
local _, dinfo = OBJ.Dock(W(DOCKX, DOCKZ, 0), cur, { l = 52, w = 9, land = 6, gapBay = { sx = 1, z = -25 }, bottom = function(x, z)
	local wx, wz = DOCKX + x, DOCKZ + z
	for _, c in ipairs({ { -.4, -.4 }, { .4, -.4 }, { -.4, .4 }, { .4, .4 } }) do
		if pointInPoly(SHELF, wx + c[1], wz + c[2]) then return -6.5 end
	end
	return -22
end })
regBox(W(DOCKX, DOCKZ - 26, 0, 2), V(10, 6, 54))
local BOATX, BOATZ = DOCKX + 4.5 + 7.25, DOCKZ - 30
OBJ.Boat(W(BOATX, BOATZ, 0), cur, { gap = 2.5 })
-- binis rampasi: iskele guvertesinde oturan kama + su boslugunu gecen kopru tahtasi (dikmelerin arasindan)
do
	local m = model("Gangway", cur)
	local gz = BOATZ + 2.5
	local xe = DOCKX + 4.5
	local top = 3.35 + .12
	TRI(m, CF(), xe, .9, -7.5, top - .9, gz - 1.5, gz + 1.5, I.plankD, M.WoodPlanks)
	B(m, CF(), xe, BOATX - 6.5, top - .3, top, gz - 1.5, gz + 1.5, I.plank, M.WoodPlanks)
	-- kama ustunde kaymaz citalar (ince seritler, egime yaslanmis)
	local ang = math.atan2(top - .9, 7.5)
	for k = 1, 5 do
		local t = k / 6
		local x = xe - 7.5 + 7.5 * t
		local y = .9 + (top - .9) * t
		mk(V(.3, .1, 2.6), CF(x, y + .05 / math.cos(ang), gz) * ANG(0, 0, ang), I.plankD:Lerp(Color3.new(0, 0, 0), .2), M.Wood, nil, m)
	end
end
OBJ.Rowboat(W(DOCKX - 11.5, DOCKZ - 38, -8), cur)
-- kumsalda kanolar (iskelenin batisinda, kum ustunde)
for i, q in ipairs({ { -14, -214, 78, rgb(176, 70, 46) }, { -30, -215.5, 96, rgb(60, 110, 150) }, { -46, -215, 84, rgb(200, 160, 60) } }) do
	OBJ.Canoe(W(q[1], q[2], q[3], -.4), cur, q[4])
	regBox(W(q[1], q[2], q[3], .6), V(2.8, 1.4, 12.4))
end
-- iskele babasi -> tekne halatlari (iki adet, cikissiz)
for _, dz in ipairs({ -13, -37 }) do
	local a = V(DOCKX + 4.48, 4.0, DOCKZ + dz)
	local b = V(BOATX - 6.53, 4.3, DOCKZ + dz)
	mk(V(.12, .12, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), rgb(196, 180, 140), M.Fabric, { nc = true }, cur)
end

-- ---------------------------------------------------------------- MAGARA ICI
folder("CaveProps")
do
	local cy = CFL
	local rk = lcg(9)
	-- kristal kumeleri: birbirine giren egik prizmalar (magara icinde izinli)
	local CRY = { { 118, 95, 1.3, "b" }, { 136, 113, 1.6, "p" }, { 138, 95, 1.2, "b" }, { 114, 112, 1.4, "p" }, { 96, 84, 1.0, "b" }, { 104, 99, .9, "p" },
		{ 130, 92.5, 1.0, "g" }, { 124, 115, 1.1, "b" }, { 148, 110, .9, "p" }, { 86, 91, .8, "g" } }
	local PAL = { b = { rgb(110, 200, 236), rgb(160, 226, 250), rgb(80, 160, 220) }, p = { rgb(160, 120, 236), rgb(200, 160, 250), rgb(130, 90, 210) }, g = { rgb(120, 230, 170), rgb(170, 250, 210), rgb(80, 190, 140) } }
	for i, q in ipairs(CRY) do
		local m = model("CrystalCluster", cur)
		local pal = PAL[q[4]]
		local s = q[3]
		-- taban kayasi (kumenin oturdugu dusuk yigin)
		B(m, CF(), q[1] - 1.6 * s, q[1] + 1.6 * s, cy, cy + .5 * s, q[2] - 1.4 * s, q[2] + 1.4 * s, I.rockD, M.Slate)
		local n = irand(rk, 5, 8)
		local first
		for k = 1, n do
			local a = rk(0, 2 * PI)
			local rr = (k == 1) and 0 or rk(.4, 1.3) * s
			local hgt = ((k == 1) and rk(4.5, 6) or rk(1.6, 4)) * s
			local w = ((k == 1) and .9 or rk(.35, .65)) * s
			local tilt = (k == 1) and rk(-.1, .1) or rk(.25, .6)
			local base = CF(q[1] + math.cos(a) * rr, cy + .3 * s, q[2] + math.sin(a) * rr) * ANG(0, -a, 0) * ANG(0, 0, -tilt) * ANG(0, rk(0, 1.5), 0)
			local col = pal[(k % 3) + 1]
			local p = mk(V(w, hgt, w), base * CF(0, hgt / 2, 0), col, M.Neon, { tr = .12 }, m)
			-- sivri uc: iki kama (piramit sapka)
			mk(V(w, w * 1.1, w / 2), base * CF(0, hgt + w * .55, -w / 4), col, M.Glass, { shape = "Wedge", tr = .2 }, m)
			mk(V(w, w * 1.1, w / 2), base * CF(0, hgt + w * .55, w / 4) * ANG(0, PI, 0), col, M.Glass, { shape = "Wedge", tr = .2 }, m)
			first = first or p
		end
		if i % 2 == 1 then addLight(first, nil, 20, 1.0, pal[2]) end
		-- yerde kucuk kirik kristal parcalari
		for k = 1, 4 do
			local a = rk(0, 2 * PI)
			local rr = rk(2.0, 3.2) * s
			local w = rk(.2, .35)
			mk(V(w, w * 2, w), CF(q[1] + math.cos(a) * rr, cy, q[2] + math.sin(a) * rr) * ANG(rk(-.5, .5), rk(0, 3), rk(-.5, .5)), pal[1], M.Neon, { tr = .15 }, m)
		end
	end
	-- madenci kampi: kasalar, varil, fener, yatak rulosu, kazma, ray + maden arabasi
	OBJ.Crate(W(126, 112.5, 20, cy), cur, { s = 2.2 })
	OBJ.Crate(W(128.8, 113.2, -5, cy), cur, { s = 1.8 })
	OBJ.Barrel(W(123, 113.6, 0, cy), cur)
	OBJ.LanternPost(W(121, 94, 180, cy), cur, { light = true })
	do
		local m = model("Bedroll", cur)
		CY(m, CF(), "x", 131, cy + .45, 97.5, 4.4, .9, rgb(120, 60, 48), M.Fabric)
		B(m, CF(), 131, 135.4, cy, cy + .08, 96.6, 99.6, rgb(90, 70, 56), M.Fabric)
		B(m, CF(), 135.6, 136.8, cy, cy + .5, 97, 98.2, rgb(220, 210, 190), M.Fabric)
	end
	do
		local m = model("MineCart", cur)
		local rc = W(100, 93.5, yawTo(100, 93.5, 116, 98) - 90, cy)
		for _, sx in ipairs({ -1.3, 1.3 }) do B(m, rc, -9, 9, 0, .2, sx - .12, sx + .12, rgb(110, 100, 92), M.Metal) end
		for i = -8, 8, 2 do B(m, rc, i - .4, i + .4, -.12, .02, -1.9, 1.9, I.plankD, M.Wood) end
		local ccf = rc * CF(3, 0, 0)
		for _, sx in ipairs({ -1, 1 }) do for _, wx in ipairs({ -1.2, 1.2 }) do
			CY(m, ccf, "z", wx, .55, sx * 1.3 + (sx > 0 and .02 or -.38), .36, .7, rgb(50, 50, 54), M.Metal)
		end end
		B(m, ccf, -1.9, 1.9, .9, 1.1, -1.25, 1.25, rgb(96, 76, 60), M.Metal)
		for _, sx in ipairs({ -1, 1 }) do B(m, ccf, -1.9, 1.9, 1.1, 2.6, sx > 0 and 1.05 or -1.25, sx > 0 and 1.25 or -1.05, rgb(110, 88, 66), M.Metal) end
		for _, sx in ipairs({ -1, 1 }) do B(m, ccf, sx > 0 and 1.7 or -1.9, sx > 0 and 1.9 or -1.7, 1.1, 2.6, -1.05, 1.05, rgb(110, 88, 66), M.Metal) end
		for k, q in ipairs({ { -.8, -.4, .7 }, { .6, .3, .8 }, { -.1, .4, .6 } }) do
			B(m, ccf, q[1] - q[3] / 2, q[1] + q[3] / 2, 1.1, 1.1 + q[3], q[2] - q[3] / 2, q[2] + q[3] / 2, rgb(140, 200, 240), M.Neon, { tr = .15 })
		end
		local kz = rc * CF(-5.5, 0, -2.6)
		B(m, kz, -.1, .1, 0, .1, -1.6, 1.6, rgb(130, 92, 58), M.Wood)
		B(m, kz, -.12, .12, .1, .26, 1.0, 1.6, rgb(80, 80, 86), M.Metal)
	end
	-- sarkitlar (tavana gomulu, magara icinde izinli) + dikitler
	local function stal(x, z, top, len, down)
		local m = model(down and "Stalactite" or "Stalagmite", cur)
		local y = top
		local segs = { { 1.4, .34 }, { 1.0, .28 }, { .7, .22 }, { .42, .16 } }
		for i, d in ipairs(segs) do
			local w = d[1] * rk(.85, 1.15)
			local hh = len * d[2]
			local ox, oz = rk(-.12, .12), rk(-.12, .12)
			if down then
				B(m, CF(), x + ox - w, x + ox + w, y - hh, y, z + oz - w, z + oz + w, ({ I.rockB, I.rockA, I.rockC, I.rockA })[i], M.Slate)
				y = y - hh
			else
				B(m, CF(), x + ox - w, x + ox + w, y, y + hh, z + oz - w, z + oz + w, ({ I.rockA, I.rockB, I.rockC, I.rockB })[i], M.Slate)
				y = y + hh
			end
		end
	end
	for _, q in ipairs({ { 120, 104, 5 }, { 131, 100, 6.5 }, { 126.5, 108, 4 }, { 134, 107, 5.5 }, { 117, 108, 3.5 }, { 139, 101, 4 }, { 122, 99, 3 } }) do
		stal(q[1], q[2], CFL + 18.5, q[3] + 2, true)
	end
	for _, q in ipairs({ { 92, 88.4 }, { 100, 90.8 }, { 108, 92.2 } }) do stal(q[1], q[2] + 6.5, CFL + 14, 4.5, true) end
	for _, q in ipairs({ { 130, 106, 3.4 }, { 115, 101, 2.6 }, { 136.5, 100, 3.0 }, { 112, 109, 2.2 } }) do stal(q[1], q[2], cy, q[3], false) end
	-- yan girintinin agzinda gecilebilir yosun perdesi (saklanma)
	local mc = model("HideMoss", cur)
	local r = lcg(5)
	for i = 0, 6 do
		local z0 = 103.05 + i * (9.9 / 7)
		B(mc, CF(), 143.1, 143.4, cy + r(0, 1.2), cy + 11.5, z0, z0 + 9.9 / 7, (i % 2 == 0) and rgb(56, 96, 52) or rgb(70, 112, 60), M.Grass, { nc = true, name = "HideMoss" })
	end
	occCircle(110, 100, 46, 6)
	occCircle(70, 88, 10, 6)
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
			local n = math.max(1, math.floor(L / 2.2 + .5))
			local sl = L / n
			for j = 0, n - 1 do
				local c = a + d * ((j + .5) * sl)
				local ww = t.w * (.86 + .22 * vnoise(c.X / 6, c.Y / 6, 33))
				k = k + 1
				-- ardisik seritler farkli yukseklikte: kesisen yuzeyler ust uste binmez (titreme yok)
				local cn = vnoise(c.X / 9, c.Y / 9, 61)
				local col = I.dirt:Lerp(I.dirtL, math.clamp(cn * 1.4 - .2, 0, 1))
				strip(c.X, c.Y, d, sl, ww, col, (k % 2 == 0) and .14 or .18)
				local q = a + d * (j * sl)
				occCircle(q.X, q.Y, ww / 2 + .4, 1)
			end
			occCircle(b.X, b.Y, t.w / 2 + .4, 1)
			-- donus noktasinda kose yamasi (aci ortalamasi)
			if i < #t.pts - 1 then
				local d2 = (t.pts[i + 2] - b).Unit
				local dm = (d + d2)
				if dm.Magnitude > .1 then strip(b.X, b.Y, dm.Unit, t.w * .7, t.w * .9, I.dirt:Lerp(I.dirtL, .4), .22, "PathJoint") end
			end
		end
		-- kenar taslari (seyrek, patikanin iki yaninda; zemine gomulu)
		for i = 1, #t.pts - 1, 2 do
			local a, b = t.pts[i], t.pts[i + 1]
			local d = (b - a).Unit
			local nrm = Vector2.new(-d.Y, d.X)
			for _, sd in ipairs({ -1, 1 }) do
				if pr() < .45 then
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
-- duz alan aciklik zeminleri (yarim studluk izgara, acgozlu birlestirme): kamp ve cadir alani
do
	local RS = .5
	local function clearing(cxc, czc, R, y, col)
		local cells = {}
		local n = math.floor(R / RS) + 6
		for ix = -n, n do
			breathe(n)
			for iz = -n, n do
				local x, z = cxc + (ix + .5) * RS, czc + (iz + .5) * RS
				local dd = math.sqrt((x - cxc) ^ 2 + (z - czc) ^ 2) + (vnoise(x / 7, z / 7, 41) - .5) * 5
				local h = RS / 2
				if dd <= R and occAt(x - h + .01, z - h + .01) == 0 and occAt(x + h - .01, z - h + .01) == 0 and occAt(x - h + .01, z + h - .01) == 0 and occAt(x + h - .01, z + h - .01) == 0 then
					cells[ix * 10000 + iz] = true
				end
			end
		end
		local used = {}
		for iz = -n, n do
			for ix = -n, n do
				local kk = ix * 10000 + iz
				if cells[kk] and not used[kk] then
					local w = 1
					while cells[(ix + w) * 10000 + iz] and not used[(ix + w) * 10000 + iz] do w = w + 1 end
					local hg, ok = 1, true
					while ok do
						for q = 0, w - 1 do
							local k2 = (ix + q) * 10000 + iz + hg
							if not cells[k2] or used[k2] then ok = false break end
						end
						if ok then hg = hg + 1 end
					end
					for q = 0, w - 1 do for r2 = 0, hg - 1 do used[(ix + q) * 10000 + iz + r2] = true end end
					local x0, z0 = cxc + ix * RS, czc + iz * RS
					B(cur, CF(), x0, x0 + w * RS, y, y + .06, z0, z0 + hg * RS, col, M.Ground, { name = "Clearing", noshadow = true })
				end
			end
		end
		for kk in pairs(cells) do
			local ix, iz = math.floor((kk + 5000) / 10000), 0
			iz = kk - ix * 10000
			occSet(cxc + (ix + .5) * RS, czc + (iz + .5) * RS, 1)
		end
	end
	clearing(CAMP[1], CAMP[2], 31, YC, I.dirtL)
	clearing(TENTC[1], TENTC[2], 30, YT, I.dirtL)
end
-- aciklik ustundeki objeler (dirt plakalarin ustunde)
OBJ.Bonfire(W(CAMP[1], CAMP[2], 0, YC + .06), FOLD.Camp, { s = 1.4 })
claim(CAMP[1], CAMP[2], 27, 27, 0, 17, 3, 1, YC)
for i = 0, 9 do
	local a = i * 36 + 18
	local x, z = CAMP[1] + 19.5 * math.sin(RAD(a)), CAMP[2] + 19.5 * math.cos(RAD(a))
	OBJ.LogBench(W(x, z, a, YC + .06), FOLD.Camp, { l = 7 })
	claim(x, z, 7.2, 1.8, a, 2.6, 3, 1, YC)
end
do
	local k = kit("TentFirePit", W(TENTC[1], TENTC[2], 0, YT + .06), FOLD.Tents)
	k.ring(0, 0, 2.6, 1.0, 0, .9, 12, I.stoneD, M.Slate)
	k.b(-1.8, 1.8, 0, .08, -1.8, 1.8, rgb(52, 46, 42), M.Slate)
	k.cy("x", -1.4, .08 + .4, -.75, 2.8, .8, I.barkD, M.Wood)
	k.cy("x", -1.4, .08 + .4, .75, 2.8, .8, I.bark, M.Wood)
	k.cy("z", -.75, .88 + .4, -1.4, 2.8, .8, I.bark, M.Wood)
	k.cy("z", .75, .88 + .4, -1.4, 2.8, .8, I.barkD, M.Wood)
	local f = k.b(-.3, .3, .08, 2.6, -.3, .3, I.fire, M.Neon, { tr = .1 })
	local fi = Instance.new("Fire") fi.Size = 5 fi.Heat = 8 fi.Parent = f
	addLight(f, nil, 26, 1.2, rgb(255, 150, 70))
	claim(TENTC[1], TENTC[2], 8, 8, 0, 3, 3, 1, YT)
	for i = 0, 3 do
		local a = i * 90 + 45
		local x, z = TENTC[1] + 7.5 * math.sin(RAD(a)), TENTC[2] + 7.5 * math.cos(RAD(a))
		OBJ.LogBench(W(x, z, a, YT + .06), FOLD.Tents, { l = 5 })
		claim(x, z, 5.2, 1.8, a, 2.6, 3, 1, YT)
	end
end


-- ---------------------------------------------------------------- FENERLER + TABELALAR (patika kenarinda, zemine gomulu)
folder("Lamps")
local lampN = 0
local function lampAt(x, z, yaw, light)
	if occFreeCircle(x, z, .9) then
		local gy = groundMin(x, z, .7)
		lampN = lampN + 1
		OBJ.LanternPost(W(x, z, yaw, gy - .3), cur, { light = light })
		claim(x, z, 1.6, 1.6, yaw, 8, 3, 1, gy)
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
			if lampAt(q.X, q.Y, math.deg(math.atan2(-d.X, -d.Y)), (lampN % 2 == 0)) then acc = acc + 1 end
		end
	end
end
for _, q in ipairs({ { -26, 20, 20 }, { -1, -60, 0 }, { -96, -90, 50 }, { 54, 76, 0 } }) do
	if occFreeCircle(q[1], q[2], 1) then
		local gy = groundMin(q[1], q[2], .6)
		OBJ.Signpost(W(q[1], q[2], q[3], gy - .3), cur)
		claim(q[1], q[2], 4.2, 4.2, q[3], 8, 3, 1, gy)
	end
end
-- seyir noktasi: bank + durbun (bati sirtinin onu)
do
	local y = flatY("look")
	OBJ.LogBench(W(-152, 64, 70, y), cur, { l = 6 })
	claim(-152, 64, 6.2, 1.8, 70, 2.6, 3, 1, y)
	local k = kit("Telescope", W(-156, 71, 60, y), cur)
	k.b(-.15, .15, .2, 3.6, -.15, .15, rgb(60, 60, 64), M.Metal)
	k.b(-.5, .5, 0, .2, -.5, .5, rgb(60, 60, 64), M.Metal)
	k.b(-.3, .3, 3.6, 4.2, -1.2, .8, rgb(40, 70, 110), M.Metal)
	claim(-156, 71, 2.6, 2.6, 60, 4.4, 3, 1, y)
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
				occCircle(px, pz, 8 * s, 4)
				nGiant = nGiant + 1
				return true
			end
		end
	end
	return false
end
tryGiant(-26, 70, 1.0, 107, true)
for _, g in ipairs(GIANTS) do tryGiant(g[1], g[2], g[3], g[4]) end

-- ---------------------------------------------------------------- CAMLAR (otel tipi, orman kusaklari + sirt yamaclari)
do
	local r = lcg(2024)
	local GIN = insetPoly(GRASS, 6)
	local placed, tries = 0, 0
	while placed < 150 and tries < 6000 do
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
				occCircle(x, z, 9 * s, 2)
			end
		end
	end
	print("[Ada] cam", placed, tries)
end

-- ---------------------------------------------------------------- KAYA OBEKLERI, CALILAR, EGRELTILER, CICEKLER, OTLAR
folder("Plants")
do
	local r = lcg(555)
	local GIN = insetPoly(GRASS, 3)
	local function onIsland(x, z) return pointInPoly(GIN, x, z) end
	-- kaya obekleri (birbirine giren 2-4 dev blok)
	local nR, tries = 0, 0
	while nR < 46 and tries < 3000 do
		tries = tries + 1
		breathe(400)
		local x, z = r(-230, 235), r(-222, 218)
		local s = r(.9, 1.7)
		if onIsland(x, z) and occFreeCircle(x, z, 4 * s + 1) and trailDist(x, z) > 6 * s and GREG.free(obbOf(W(x, z, 0, groundY(x, z) + 3 * s), V(12 * s, 6 * s, 12 * s))) then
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
		if onIsland(x, z) and occFreeCircle(x, z, 2.4 * s + .6) then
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
		if onIsland(x, z) and occFreeCircle(x, z, 1.8) then
			local gy = groundMin(x, z, 1.2)
			OBJ.Mushrooms(W(x, z, r(0, 90), gy - .05), cur, 9000 + tries)
			occCircle(x, z, 1.4, 2)
			nM = nM + 1
		end
	end
	print("[Ada] kutuk", nS, "devrik", nL, "mantar", nM)
	-- calilar (noclip, 2-4 parca)
	local nB = 0
	tries = 0
	while nB < 420 and tries < 14000 do
		tries = tries + 1
		breathe(400)
		local x, z = r(-225, 225), r(-215, 215)
		local s = r(.8, 1.5)
		if onIsland(x, z) and occFreeCircle(x, z, 2.2 * s + .6) then
			local gy = groundMin(x, z, 1.2 * s)
			local m, rad = OBJ.Bush(W(x, z, r(0, 90), gy - .25), cur, s, 1200 + tries)
			occCircle(x, z, rad, 2)
			nB = nB + 1
		end
	end
	-- egreltiler
	local nF = 0
	tries = 0
	while nF < 220 and tries < 9000 do
		tries = tries + 1
		breathe(400)
		local x, z = r(-225, 225), r(-215, 215)
		local gy = groundMin(x, z, 2)
		if onIsland(x, z) and occFreeCircle(x, z, 3.0) and GREG.free(obbOf(W(x, z, 0, gy + 1), V(4.4, 2, 4.4))) then
			OBJ.Fern(W(x, z, r(0, 90), gy - .1), cur, 2000 + tries)
			occCircle(x, z, 2.2, 2)
			nF = nF + 1
		end
	end
	-- cicek obekleri
	local nP = 0
	tries = 0
	while nP < 140 and tries < 8000 do
		tries = tries + 1
		breathe(400)
		local gx, gz = r(-220, 220), r(-210, 210)
		if onIsland(gx, gz) and occFreeCircle(gx, gz, 2.4) then
			local col = FLOWER[irand(r, 1, #FLOWER)]
			for _ = 1, irand(r, 4, 7) do
				local x, z = gx + r(-2, 2), gz + r(-2, 2)
				if occFreeCircle(x, z, 1.0) then
					local gy = groundMin(x, z, .5)
					OBJ.Flower(W(x, z, r(0, 90), gy - .1), cur, col, r(.8, 1.5), irand(r, 1, 3))
					occCircle(x, z, .7, 2)
				end
			end
			nP = nP + 1
		end
	end
	-- ot obekleri (yogun)
	local nT = 0
	tries = 0
	while nT < 2400 and tries < 40000 do
		tries = tries + 1
		breathe(400)
		local x, z = r(-228, 228), r(-215, 215)
		if onIsland(x, z) and occFreeCircle(x, z, 1.6) then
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
			local t1 = (BOATX + 9.5 - a.X) / (b.X - a.X)
			wall(a, a + (b - a) * t0)
			wall(a + (b - a) * t1, b)
		else
			wall(a, b)
		end
	end
	local z0, z1 = DOCKZ - 3, DOCKZ + (dinfo.zEnd or -52) - 2
	-- iskele + tekne tek bir kapali alan: bati duvari iskelenin yaninda, dogu duvari teknenin otesinde
	wall(Vector2.new(DOCKX - 5.6, z0), Vector2.new(DOCKX - 5.6, z1), "Barrier_Dock")
	wall(Vector2.new(BOATX + 8.2, DOCKZ - 6), Vector2.new(BOATX + 8.2, z1), "Barrier_Dock")
	-- iskele ile tekne kici arasindaki su boslugu (kiyi tarafi)
	wall(Vector2.new(DOCKX + 5.6, DOCKZ - 5.5), Vector2.new(BOATX + 8.2, DOCKZ - 5.5), "Barrier_Dock")
	wall(Vector2.new(DOCKX - 6, z1), Vector2.new(BOATX + 8.2, z1), "Barrier_DockEnd")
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
	{ -10.0, 0.5, 0 }, { 5.0, -4.4, 36 }, { 14.3, -17.1, 72 }, { -10.0, -50.5, 180 }, { -25.0, -45.6, 216 }, { -34.3, -32.9, 252 }, { -34.3, -17.1, 288 }, { -25.0, -4.4, 324 },
	{ 46, -24, 180 }, { -106, -112, 0 }, { -3, -96, 0 }, { -66, 26, 180 }, { 31, 18, 200 }, { -72, 46, 150 }, { -36, 20, 30 },
}
for _, s in ipairs(SPAWNS) do
	local p = mk(V(2, 1, 1), CF(s[1], groundY(s[1], s[2]) + 3, s[2]) * ANG(0, RAD(s[3]), 0), C.white, M.Metal,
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
	if hrp then hrp.CFrame = O * CF(SPAWNS[1][1], groundY(SPAWNS[1][1], SPAWNS[1][2]) + 3.2, SPAWNS[1][2]) * ANG(0, RAD(SPAWNS[1][3]), 0) end
end

