-- VistaRecetas103.lua (10.2.4): Profesiones › Recetas. Todas las recetas de la profesión en grupos, con buscador y filtros, como en la
-- ventana del juego: cuántas puedes hacer, la probabilidad de subir y, al abrir una, la barra con los niveles en que cambia de color,
-- la tira para fabricarla, sus materiales y, si no la sabes, quién la enseña. Los datos son los de DatosRecetas103.lua.
-- Las que sabes solo las dice el juego con la profesión abierta: se leen al abrirla y se guardan por personaje. Creado por JKRiveroF.
local _, GL = ...
if type(GL) ~= "table" or not GL.V103 or not GL.Fabricar103 then return end
local V, C, L, F = GL.V103, GL.colores, GL.L, GL.Fabricar103
local T = V.T
local R = {}
GL.Recetas103 = R
local function Publico(v)
  if type(issecretvalue) ~= "function" then return true end
  local ok, secreto = pcall(issecretvalue, v)
  return ok and not secreto
end
local function DB() return GuiaAventureroDB or {} end
local function Ic(n) return "Interface\\Icons\\" .. n end

------------------------------------------------------------------------
-- Datos: se leen al entrar en cada profesión, no al cargar
------------------------------------------------------------------------
local leidas, porHechizo, fuentes = {}, {}, {}
-- { sp, skill, item, min, amarillo, gris, mats = { { id, n } }, de, bando }
function R.Lista(skill)
  if leidas[skill] then return leidas[skill] end
  local l = {}
  for trozo in ((GL.RECETAS103 or {})[skill] or ""):gmatch("[^;]+") do
    local sp, item, min, am, gr, mats, de, bando = trozo:match("^(%d+):(%d*):(%d+):(%d*):(%d*):([^:]*):([%dA-Z]*)([ah]?)$")
    if sp then
      local r = { sp = tonumber(sp), skill = skill, item = tonumber(item), min = tonumber(min), amarillo = tonumber(am), gris = tonumber(gr), mats = {}, de = de, bando = bando ~= "" and bando:upper() or nil }
      for id, n in mats:gmatch("(%d+)%*(%d+)") do r.mats[#r.mats + 1] = { tonumber(id), tonumber(n) } end
      l[#l + 1] = r; porHechizo[r.sp] = r
    end
  end
  leidas[skill] = l
  return l
end
function R.Hay(skill) return GL.RECETAS103 and GL.RECETAS103[skill] ~= nil end
function R.Datos(sp, skill)
  if skill and R.Hay(skill) then R.Lista(skill) end
  return porHechizo[sp]
end
local function Nombre(r)
  if r.nombre then return r.nombre end
  local f = C_Spell and C_Spell.GetSpellName or GetSpellInfo
  local ok, n
  if type(f) == "function" then ok, n = pcall(f, r.sp) end
  if ok and Publico(n) and type(n) == "string" and n ~= "" then r.nombre = n; return n end
  return r.item and GL.NombreMaterialR11 and GL.NombreMaterialR11(r.item) or T("Receta ", "Recipe ") .. r.sp
end
R.Nombre = Nombre

-- Probabilidad de subir un punto (0 a 1) y color: 1 naranja, 2 amarillo, 3 verde, 4 gris. nil si no se sabe
function R.Subida(r, nivel)
  if not (r and nivel and r.amarillo and r.gris) then return nil end
  if nivel < r.amarillo then return 1, 1 end
  if nivel >= r.gris then return 0, 4 end
  return (r.gris - nivel) / (r.gris - r.amarillo), nivel < R.Verde(r) and 2 or 3
end
function R.Verde(r) return math.floor((r.amarillo + r.gris) / 2) end
local TONOS = { { 0.86, 0.43, 0.22 }, { 0.86, 0.69, 0.05 }, { 0.22, 0.64, 0.22 }, { 0.42, 0.42, 0.44 } }
local LETRA = { "|cffff8040", "|cffffd100", "|cff40c040", "|cff808080" }
local function Porciento(p, color) return LETRA[color] .. math.floor(p * 100 + 0.5) .. "%" .. C.FIN end

------------------------------------------------------------------------
-- Las que sabes
------------------------------------------------------------------------
local sabidas = {}
local function Sabidas(skill)
  if sabidas[skill] then return sabidas[skill] end
  local g = DB().recetas103
  local texto = type(g) == "table" and g[skill]
  if type(texto) ~= "string" then return nil end
  local t = {}
  for sp in texto:gmatch("%d+") do t[tonumber(sp)] = true end
  sabidas[skill] = t
  return t
end
-- true, false o nil si aún no se han leído
function R.Sabe(r)
  if F.sabe[r.sp] then return true end
  local t = Sabidas(r.skill)
  if t then return t[r.sp] == true end
  if GL.RecetaConocida976 and GL.RecetaConocida976(r.sp) then return true end
end
local function Guardar(skill, t)
  local l = {}
  for sp in pairs(t) do l[#l + 1] = sp end
  table.sort(l)
  local db = DB()
  if type(db.recetas103) ~= "table" then db.recetas103 = {} end
  db.recetas103[skill] = table.concat(l, ",")
  sabidas[skill] = t
end
-- Con la profesión abierta y sus recetas cargadas (lo llama Fabricar103.lua)
function R.Leer(skill)
  if not R.Hay(skill) or not (C_TradeSkillUI and type(C_TradeSkillUI.GetRecipeInfo) == "function") then return end
  local t, n = {}, 0
  for _, r in ipairs(R.Lista(skill)) do
    local ok, i = pcall(C_TradeSkillUI.GetRecipeInfo, r.sp)
    if ok and Publico(i) and type(i) == "table" and Publico(i.learned) and i.learned then t[r.sp] = true; n = n + 1; F.LeerRegenera(r.sp) end
  end
  if n > 0 then Guardar(skill, t); return true end   -- ninguna: aún no están cargadas
end
function R.Aprendida(sp)
  if not (Publico(sp) and type(sp) == "number") then return end
  for skill in pairs(GL.RECETAS103 or {}) do
    local r = R.Datos(sp, skill)
    if r then local t = Sabidas(r.skill); if t then t[sp] = true; Guardar(r.skill, t) end; return end
  end
end
-- La receta aprendida con la que haces un objeto (para los materiales); las transmutaciones no cuentan
local deObjeto = {}
function R.DeObjeto(id)
  if deObjeto[0] ~= sabidas then deObjeto = { [0] = sabidas } end
  for _, skill in ipairs({ 164, 165, 185, 186, 197, 202, 129 }) do
    local t = Sabidas(skill)
    if t then
      if not deObjeto[skill] then
        deObjeto[skill] = {}
        for _, r in ipairs(R.Lista(skill)) do if r.item then deObjeto[skill][r.item] = r end end
      end
      local r = deObjeto[skill][id]
      if r and t[r.sp] then return r.sp end
    end
  end
end

------------------------------------------------------------------------
-- Grupos: por lo que hace la receta; en Encantamiento, por la pieza que se encanta
------------------------------------------------------------------------
local ORDEN = { "INVTYPE_HEAD", "INVTYPE_NECK", "INVTYPE_SHOULDER", "INVTYPE_CLOAK", "INVTYPE_CHEST", "INVTYPE_ROBE", "INVTYPE_WRIST", "INVTYPE_HAND", "INVTYPE_WAIST", "INVTYPE_LEGS", "INVTYPE_FEET", "INVTYPE_FINGER", "INVTYPE_TRINKET", "INVTYPE_BODY", "INVTYPE_TABARD", "INVTYPE_SHIELD", "INVTYPE_HOLDABLE" }
local PUESTO = {}
for i, k in ipairs(ORDEN) do PUESTO[k] = 100 + i end
local RANURAS = { INVTYPE_HEAD = { "Cabeza", "Head" }, INVTYPE_NECK = { "Cuello", "Neck" }, INVTYPE_SHOULDER = { "Hombreras", "Shoulders" }, INVTYPE_CLOAK = { "Capas", "Cloaks" }, INVTYPE_CHEST = { "Pecho", "Chest" }, INVTYPE_ROBE = { "Togas", "Robes" },
  INVTYPE_WRIST = { "Brazales", "Bracers" }, INVTYPE_HAND = { "Guantes", "Gloves" }, INVTYPE_WAIST = { "Cinturones", "Belts" }, INVTYPE_LEGS = { "Leotardos", "Pants" }, INVTYPE_FEET = { "Zapatos", "Boots" }, INVTYPE_FINGER = { "Anillos", "Rings" },
  INVTYPE_TRINKET = { "Abalorios", "Trinkets" }, INVTYPE_BODY = { "Camisas", "Shirts" }, INVTYPE_TABARD = { "Tabardos", "Tabards" }, INVTYPE_SHIELD = { "Escudos", "Shields" }, INVTYPE_HOLDABLE = { "Mano izquierda", "Off-hand" } }
local CLASES = { [0] = { "Consumibles", "Consumables", 30 }, [1] = { "Bolsas", "Bags", 20 }, [2] = { "Armas", "Weapons", 200 }, [5] = { "Componentes", "Materials", 10 }, [6] = { "Munición", "Ammunition", 40 }, [7] = { "Componentes", "Materials", 10 }, [11] = { "Munición", "Ammunition", 40 } }
-- El icono de cada grupo, para reconocerlo de un vistazo
local ICONOS = { INVTYPE_HEAD = "INV_Helmet_08", INVTYPE_NECK = "INV_Jewelry_Necklace_07", INVTYPE_SHOULDER = "INV_Shoulder_23", INVTYPE_CLOAK = "INV_Misc_Cape_02", INVTYPE_CHEST = "INV_Chest_Chain_05",
  INVTYPE_ROBE = "INV_Chest_Cloth_38", INVTYPE_WRIST = "INV_Bracer_07", INVTYPE_HAND = "INV_Gauntlets_05", INVTYPE_WAIST = "INV_Belt_03", INVTYPE_LEGS = "INV_Pants_06", INVTYPE_FEET = "INV_Boots_05",
  INVTYPE_FINGER = "INV_Jewelry_Ring_03", INVTYPE_TRINKET = "INV_Jewelry_Talisman_07", INVTYPE_BODY = "INV_Shirt_White_01", INVTYPE_TABARD = "INV_Shirt_GuildTabard_01", INVTYPE_SHIELD = "INV_Shield_04",
  INVTYPE_HOLDABLE = "INV_Misc_Orb_01", [0] = "INV_Potion_54", [1] = "INV_Misc_Bag_10", [2] = "INV_Sword_04", [5] = "INV_Enchant_DustStrange", [6] = "INV_Ammo_Arrow_02", [7] = "INV_Ingot_03", [11] = "INV_Ammo_Arrow_02",
  arma = "INV_Sword_27", arma2 = "INV_Sword_48", vara = "INV_Wand_07", otras = "INV_Misc_Gear_01" }
-- Los encantamientos se llaman «Encantar pechera - …»: la misma pieza sale con varios nombres
local ENCANTO = { { "2m", "2h", "arma2", "Armas de dos manos", "Two-handed weapons", 60 }, { "dos manos", "two%-hand", "arma2", "Armas de dos manos", "Two-handed weapons", 60 },
  { "^arma", "^weapon", "arma", "Armas", "Weapons", 59 }, { "escudo", "shield", "INVTYPE_SHIELD" }, { "capa", "cloak", "INVTYPE_CLOAK" }, { "bota", "boot", "INVTYPE_FEET", "Botas", "Boots" },
  { "brazal", "bracer", "INVTYPE_WRIST" }, { "guante", "glove", "INVTYPE_HAND" }, { "torso", "chest", "INVTYPE_CHEST" }, { "pech", "chest", "INVTYPE_CHEST" } }
local function Grupo(r)
  if r.grupo then return r.grupo, r.orden, r.icoGrupo end
  local otras = Ic(ICONOS.otras)
  if not r.item then
    local antes = Nombre(r):match("^(.-)%s+%-%s+") or Nombre(r):match("^(.-):%s")
    local g = antes and antes:gsub("^Encantar%s+", ""):gsub("^Enchant%s+", "") or T("Otras", "Other")
    local orden, ico = antes and 50 or 900, otras
    local m = g:lower()
    if antes then for _, e in ipairs(ENCANTO) do
      if m:find(e[1]) or m:find(e[2]) then
        local n = RANURAS[e[3]]
        g, ico, orden = T(e[4] or n[1], e[5] or n[2]), Ic(ICONOS[e[3]]), e[6] or PUESTO[e[3]]
        break
      end
    end end
    g = g:sub(1, 1):upper() .. g:sub(2)
    if r.nombre then r.grupo, r.orden, r.icoGrupo = g, orden, ico end
    return g, orden, ico
  end
  local f = C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant
  if type(f) ~= "function" then return T("Otras", "Other"), 900, otras end
  local ok, _, _, _, ranura, _, clase, sub = pcall(f, r.item)
  if not ok or not Publico(ranura) or not Publico(clase) or not Publico(sub) then return T("Otras", "Other"), 900, otras end
  if clase == 4 and RANURAS[ranura] then r.grupo, r.orden, r.icoGrupo = T(RANURAS[ranura][1], RANURAS[ranura][2]), PUESTO[ranura], Ic(ICONOS[ranura])
  elseif clase == 2 and sub == 19 then r.grupo, r.orden, r.icoGrupo = T("Varitas", "Wands"), 201, Ic(ICONOS.vara)
  elseif CLASES[clase] then r.grupo, r.orden, r.icoGrupo = T(CLASES[clase][1], CLASES[clase][2]), CLASES[clase][3], Ic(ICONOS[clase] or ICONOS.otras)
  elseif clase then r.grupo, r.orden, r.icoGrupo = T("Otras", "Other"), 900, otras end
  return r.grupo or T("Otras", "Other"), r.orden or 900, r.icoGrupo or otras
end

------------------------------------------------------------------------
-- La barra: naranja, amarillo, verde y gris, con tu nivel
------------------------------------------------------------------------
local barras = {}
local function Barra(c, r, nivel, clave)
  if not (r and r.amarillo and r.gris and nivel) then return end
  local b = barras[clave]
  if not b then
    b = CreateFrame("Frame", nil, c.cuerpo)
    b.fondo = V.Tinta(b, "BACKGROUND", 0.06, 0.065, 0.09, 0.6)
    b.tu, b.sube = V.Linea(b), V.Linea(b, nil, "RIGHT")
    b.tramos, b.num = {}, {}
    for i = 1, 4 do
      b.tramos[i] = b:CreateTexture(nil, "ARTWORK"); b.tramos[i]:SetColorTexture(TONOS[i][1], TONOS[i][2], TONOS[i][3], 1)
      if i < 4 then b.num[i] = V.Linea(b, "GameFontHighlightSmall", "CENTER") end
    end
    b.marca = b:CreateTexture(nil, "OVERLAY"); b.marca:SetColorTexture(1, 1, 1, 1)
    b:EnableMouse(true)
    GL.Ayuda(b)
    barras[clave] = b
  end
  local p, color = R.Subida(r, nivel)
  local w = c.ancho - 14
  b.tu:SetText(T("Tú: ", "You: ") .. C.BLANCO .. nivel .. C.FIN)
  b.sube:SetText(LETRA[color] .. math.floor(p * 100 + 0.5) .. T("% de subir", "% to skill up") .. C.FIN)
  V.Pos(b.tu, b, 7, 1, w * 0.4, 16); V.Pos(b.sube, b, 7 + w * 0.4, 1, w * 0.6, 16)
  local verde = R.Verde(r)
  -- cuatro tramos de ancho fijo; dentro de cada uno, tu marca va en proporción
  local cortes = { math.min(r.min, r.amarillo), r.amarillo, verde, r.gris, r.gris + math.max(10, r.gris - verde) }
  local partes = { 0, 0.36, 0.60, 0.84, 1 }
  local x = nivel >= cortes[5] and 1 or 0
  for i = 1, 4 do
    V.Pos(b.tramos[i], b, 7 + w * partes[i], 20, w * (partes[i + 1] - partes[i]), 6)
    if nivel >= cortes[i] and nivel < cortes[i + 1] then x = partes[i] + (partes[i + 1] - partes[i]) * (nivel - cortes[i]) / (cortes[i + 1] - cortes[i]) end
    if i < 4 then b.num[i]:SetText(C.GRIS .. cortes[i + 1] .. C.FIN); V.Pos(b.num[i], b, 7 + w * partes[i + 1] - 20, 27, 40, 13) end
  end
  V.Pos(b.marca, b, 7 + math.min(w - 2, math.max(0, w * x - 1)), 17, 2, 12)
  b.ayudaTitulo = T("Subida de habilidad", "Skill up")
  b.ayudaTexto = T("Naranja hasta ", "Orange until ") .. r.amarillo .. T(", amarillo hasta ", ", yellow until ") .. verde .. T(", verde hasta ", ", green until ") .. r.gris .. T("; después, gris: no sube.", "; then gray: no skill ups.")
  c:Marco(b, 42)
  c:Hueco(3)
  return b
end
R.Barra = Barra

------------------------------------------------------------------------
-- Dónde se aprende
------------------------------------------------------------------------
local function Bando()
  local b = UnitFactionGroup("player")
  return b == "Horde" and "H" or b == "Alliance" and "A" or "N"
end
local function Destinos(n)   -- los de tu bando
  if fuentes[n] then return fuentes[n] end
  local l = {}
  for id in ((GL.RECETAS103_FUENTES or {})[n] or ""):gmatch("-?%d+") do
    local x = GL.RECETAS103_PNJ[tonumber(id)]
    if x and (x[5] == "N" or x[5] == Bando()) then l[#l + 1] = { n = x[1], m = x[2], x = x[3], y = x[4], z = F.NombreMapa(x[2]) } end
  end
  fuentes[n] = l
  return l
end
-- { texto, destino } por cada forma de aprenderla
function R.DondeSeAprende(r)
  local t = {}
  local QUIEN = { T = { "Instructor", "Trainer" }, V = { "Vendedor", "Vendor" }, Q = { "Misión", "Quest" } }
  for tipo, n in r.de:gmatch("([TVQ])(%d+)") do
    local lista = Destinos(tonumber(n))
    local d = F.MasCerca("receta" .. n, lista)
    if d or n == "0" then t[#t + 1] = { T(QUIEN[tipo][1], QUIEN[tipo][2]) .. (d and (": " .. (d.z and (d.z .. " (" .. d.n .. ")") or d.n)) or ""), d } end
  end
  if r.de:find("D") then t[#t + 1] = { T("Botín de enemigos o subasta", "Enemy loot or auction") } end
  if r.de:find("O") then t[#t + 1] = { T("Cofres y objetos del mundo", "Chests and world objects") } end
  if r.de:find("C") then t[#t + 1] = { T("La fabrica otra profesión", "Crafted by another profession") } end
  if r.de:find("E") then t[#t + 1] = { T("Viene con la profesión", "Comes with the profession") } end
  if #t == 0 then t[1] = { r.de:find("X") and T("Sin origen conocido", "Unknown source") or T("Solo de la otra facción", "Other faction only") } end
  return t
end

-- Las filas de «dónde se aprende» de una receta que no sabes (o que aún no se ha leído), con su flecha
function R.Aprender(c, r, nivel, sabe)
  for i, x in ipairs(R.DondeSeAprende(r)) do
    c:Fila({ icono = i == 1 and "Interface\\Icons\\INV_Misc_Book_11" or nil, ladoIcono = 24, sangria = i > 1 and 38 or nil,
      nombre = i == 1 and (sabe == false and C.AMARILLO .. T("Aún no la sabes", "Not learned yet") .. C.FIN or T("Dónde se aprende", "Where to learn it")) or x[1], detalle = i == 1 and x[1] or nil, detalleAncho = true, arribaDato = true,
      dato = (nivel and nivel >= r.min and C.GRIS or "|cffff7070") .. T("habilidad ", "skill ") .. r.min .. C.FIN, destino = x[2] })
  end
end
-- Un resumen para una línea: texto y destino, o nil si la sabes o no se ha leído
function R.PorAprender(sp, skill)
  local r = R.Datos(sp, skill)
  if not r or R.Sabe(r) ~= false then return nil end
  local x = R.DondeSeAprende(r)[1]
  return T("Aprender: ", "Learn: ") .. x[1], x[2]
end
-- Ampliar el límite de la profesión: { límite nuevo, texto, destino, nivel de personaje }, desde la habilidad en que ya se puede
local RANGO = { [150] = { 50, 10 }, [225] = { 125, 20 }, [300] = { 200, 35 } }
function R.Ampliar(skill, nivel, tope)
  if type(nivel) ~= "number" or type(tope) ~= "number" then return nil end
  local nuevo = tope + 75
  local q, ids = RANGO[nuevo], GL.RANGOS103 and GL.RANGOS103[skill] and GL.RANGOS103[skill][nuevo]
  if not q or not ids then return nil end
  local secundaria = skill == 129 or skill == 185 or skill == 356
  local libro, mision = secundaria and nuevo == 225, secundaria and nuevo == 300
  if nivel < (mision and 225 or q[1]) then return nil end
  local lista = {}
  for id in ids:gmatch("%d+") do
    local x = GL.RANGOS103_PNJ[tonumber(id)]
    if x and (x[5] == "N" or x[5] == Bando()) then lista[#lista + 1] = { n = x[1], m = x[2], x = x[3], y = x[4], z = F.NombreMapa(x[2]) } end
  end
  local d = F.MasCerca("rango" .. skill .. ":" .. nuevo, lista)
  if not d then return nil end
  return { nuevo = nuevo, destino = d, personaje = q[2],
    texto = (libro and T("Compra el libro: ", "Buy the book: ") or mision and T("Misión: ", "Quest: ") or T("Instructor: ", "Trainer: ")) .. (d.z and (d.z .. " (" .. d.n .. ")") or d.n) }
end

------------------------------------------------------------------------
-- La pestaña
------------------------------------------------------------------------
local FILTROS = { { "mias", "Mías", "Known", "Las que sabes.", "The ones you know." }, { "crear", "Crear ya", "Craftable", "Las que sabes y tienes materiales.", "Known, and you have the materials." },
  { "suben", "Suben", "Skill up", "Las que sabes y aún te suben la habilidad.", "Known, and they can still raise your skill." }, { "aprender", "Aprender", "Learnable", "Las que no sabes y ya puedes aprender por tu habilidad.", "Unknown, and your skill is high enough to learn them." }, { "todas", "Todas", "All", "Todas las de la profesión.", "Every recipe of the profession." } }
local texto, caja = "", nil
local function Limpio(t)
  local n = GL.Normalizar and GL.Normalizar(t)
  return type(n) == "string" and n or string.lower(t)
end
local TOPE = 120   -- filas como mucho; con más, se pide buscar
function R.Elegir(skill, filtro, nivel, buscar)   -- las recetas que tocan, con sus cuentas
  local sel, bando = {}, Bando()
  local leido = Sabidas(skill) ~= nil
  local b = buscar and buscar ~= "" and Limpio(buscar)
  local cuenta = {}
  local function Tengo(id) if cuenta[id] == nil then cuenta[id] = F.Tengo(id) or 0 end; return cuenta[id] end
  for _, r in ipairs(R.Lista(skill)) do
    local sabe = R.Sabe(r)
    local vale = sabe or ((r.de ~= "X") and (not r.bando or r.bando == bando))   -- sin origen conocido solo salen si las sabes
    if vale and filtro ~= "todas" then
      if filtro == "aprender" then vale = not sabe and nivel and nivel >= r.min and r.de ~= "" else vale = sabe end
    end
    if vale and b then
      if not r.busca then local n = Limpio(Nombre(r)); if r.nombre then r.busca = n end; vale = n:find(b, 1, true) ~= nil
      else vale = r.busca:find(b, 1, true) ~= nil end
    end
    if vale then
      local n = math.huge
      for _, m in ipairs(r.mats) do n = math.min(n, math.floor(Tengo(m[1]) / m[2])) end
      if n == math.huge then n = 0 end
      local p, color = R.Subida(r, nivel)
      local regenera = sabe and F.Regenera(r.sp) or nil
      if regenera == 0 then regenera = nil end
      if filtro == "crear" then vale = n > 0 and not regenera elseif filtro == "suben" then vale = p and p > 0 end
      if vale then sel[#sel + 1] = { r = r, n = n, p = p, color = color, sabe = sabe, regenera = regenera } end
    end
  end
  return sel, leido
end
local function Detalle(c, e, nivel)
  local r = e.r
  Barra(c, r, nivel, "receta")
  if e.sabe == false then
    for _, x in ipairs(R.DondeSeAprende(r)) do
      c:Fila({ nombre = x[1], dato = (nivel and nivel >= r.min and C.GRIS or C.AMARILLO) .. T("habilidad ", "skill ") .. r.min .. C.FIN, destino = x[2], alto = 26, sangria = 10 })
    end
  end
  local receta = F.Receta(r.sp, r.skill)
  if receta then
    if nivel and e.sabe ~= false and F.Disponible() then F.Tira(c, receta, 1) end
    local mats = {}
    for _, m in ipairs(receta.mats) do mats[#mats + 1] = { id = m[1], cantidad = m[2] } end
    F.Materiales(c, mats, 2)
  end
  c:Hueco(4)
end
local function Filtro(s, skill)
  s.filtroRec = s.filtroRec or "mias"
  return Sabidas(skill) == nil and s.filtroRec ~= "todas" and "todas" or s.filtroRec
end
-- El buscador y los filtros: van con el menú de profesiones, siempre a la vista
function R.Fijo(v, c, prof)
  local s = v.s
  local function Arriba() if type(s.px) == "table" then s.px.recetas = nil end end
  if not caja then
    caja = V.CajaBuscar(c.cuerpo, T("Buscar una receta", "Search for a recipe"), function(t) if t ~= texto then texto = t; Arriba(); if v.Programar then v.Programar() end end end)
  end
  c:Marco(caja, 28)
  local leido, filtro = Sabidas(prof.skill) ~= nil, Filtro(s, prof.skill)
  local botones = {}
  for _, f in ipairs(FILTROS) do botones[#botones + 1] = { T(f[2], f[3]), function() s.filtroRec = f[1]; s.plegadas = {}; s.recetaAbierta = nil; Arriba(); v.Refrescar() end, filtro == f[1], T(f[4], f[5]), nil, not leido and f[1] ~= "todas" } end
  c:Botones(botones, 22)
end
function R.Cuerpo(v, c, prof, nivel)
  local skill, s = prof.skill, v.s
  local leido, filtro = Sabidas(skill) ~= nil, Filtro(s, skill)
  if not leido and nivel and F.Disponible() then
    c:Botones({ { F.Abierta(skill) and T("Cargando…", "Loading…") or T("Cargar las que sé", "Load the ones I know"), function() F.Abrir(skill); v.Refrescar() end, nil, T("El juego solo dice cuáles sabes con la profesión abierta. Se abre un momento sin que se vea.", "The game only tells which ones you know while the profession is open. It opens for a moment, out of sight."), "accion" } }, 26)
  end
  local sel = R.Elegir(skill, filtro, nivel, texto)
  if #sel == 0 then c:Parrafo(C.GRIS .. (texto ~= "" and T("Ninguna receta con ese nombre.", "No recipe with that name.") or T("Ninguna por ahora.", "None for now.")) .. C.FIN); return end
  -- por grupos; dentro, primero las de más nivel
  local grupos, porNombre = {}, {}
  for _, e in ipairs(sel) do
    local g, orden, ico = Grupo(e.r)
    if not porNombre[g] then porNombre[g] = { nombre = g, orden = orden, icono = ico }; grupos[#grupos + 1] = porNombre[g] end
    table.insert(porNombre[g], e)
  end
  table.sort(grupos, function(a, b) if a.orden ~= b.orden then return a.orden < b.orden end return a.nombre < b.nombre end)
  s.plegadas = s.plegadas or {}
  local abiertas = #sel <= 60   -- con muchas, los grupos empiezan recogidos
  local filas, fuera = 0, 0
  for _, g in ipairs(grupos) do
    local ver = s.plegadas[g.nombre]
    if ver == nil then ver = abiertas end
    c:Grupo(g.nombre, #g .. GL.TonoTexto103() .. (ver and "   –" or "   +") .. C.FIN, function() s.plegadas[g.nombre] = not ver; v.Refrescar() end, nil, nil, nil, g.icono)
    if ver then
      table.sort(g, function(a, b)
        if a.r.min ~= b.r.min then return a.r.min < b.r.min end   -- arriba, las de menos habilidad
        local x, y = a.r.gris or a.r.min, b.r.gris or b.r.min
        if x ~= y then return x < y end
        return a.r.sp < b.r.sp
      end)
      for _, e in ipairs(g) do
        local r = e.r
        local abierta = s.recetaAbierta == r.sp
        if filas >= TOPE and not abierta then fuera = fuera + 1
        else
          filas = filas + 1
          local q = r.item and V.CalidadObjeto(r.item)
          local nombre = Nombre(r)
          if e.sabe == false then nombre = C.GRIS .. nombre .. C.FIN elseif q and q ~= 1 then nombre = GL.ColorCalidad103(q) .. nombre .. C.FIN end
          c:Fila({ icono = V.IconoObjeto(r.item) or V.IconoHechizo(r.sp) or "Interface\\Icons\\INV_Misc_QuestionMark", objeto = r.item, hechizo = not r.item and r.sp or nil, gris = e.sabe == false, activa = abierta,
            nombre = nombre .. (e.n > 0 and (C.BLANCO .. " [" .. e.n .. "]" .. C.FIN) or ""), dato = e.sabe == false and (nivel or 0) < r.min and (C.GRIS .. r.min .. C.FIN) or e.p and Porciento(e.p, e.color) or nil, alto = e.regenera and 36 or 26, arribaDato = e.regenera and true or nil,
            detalle = e.regenera and ("|TInterface\\Icons\\INV_Misc_PocketWatch_01:12:12:0:0:64:64:5:59:5:59|t |cffff7070" .. T("Disponible en ", "Ready in ") .. F.TextoRegenera(e.regenera) .. C.FIN) or nil,
            alPulsar = function() s.recetaAbierta = not abierta and r.sp or nil; v.Refrescar() end })
          if e.regenera then F.Contar(e.regenera) end
          if abierta then Detalle(c, e, nivel) end
        end
      end
    end
  end
  if fuera > 0 then c:Parrafo(C.GRIS .. T("Y ", "And ") .. fuera .. T(" más. Búscala por su nombre o recoge algún grupo.", " more. Search by name or fold a group.") .. C.FIN) end
end
