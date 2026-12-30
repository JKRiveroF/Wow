-- VistaEncantos103.lua (10.2.4): los encantamientos que te tocan, en Equipo JcE y en Equipo JcJ.
--  · Equipo actual: una fila por ranura con lo que da el que toca, y si ya lo llevas, si llevas otro o si no llevas ninguno.
--    En el muñeco, las piezas que se quedan cortas llevan el sello de encantar.
--  · Nivel 60: debajo de cada pieza, el suyo.
--  · Al pulsar uno se abren sus materiales, con los que tienes y dónde salen los que faltan.
-- Qué toca lo dicen las listas de DatosEncantos103.lua; aquí solo se compara. Creado por JKRiveroF.
local _, GL = ...
if type(GL) ~= "table" or not (GL.V103 and GL.Equipo103 and GL.ENCANTOS103) then return end
local V, E, C = GL.V103, GL.Equipo103, GL.colores
local T, Leer = V.T, E.Leer
local N = {}
GL.Encantos103 = N

local SELLO = "Interface\\Icons\\Trade_Engraving"
-- ranura del personaje → lista; las de armas dependen de lo que lleves en la mano
local RANURA = { [1] = "head", [2] = "neck", [3] = "shoulder", [15] = "back", [5] = "chest", [9] = "wrist", [10] = "hands", [7] = "legs", [8] = "feet" }
local ORDEN = { 1, 2, 3, 15, 5, 9, 10, 7, 8, 16, 17, 18 }
local POR_TIPO = {
  INVTYPE_HEAD = "head", INVTYPE_NECK = "neck", INVTYPE_SHOULDER = "shoulder", INVTYPE_CLOAK = "back", INVTYPE_CHEST = "chest", INVTYPE_ROBE = "chest", INVTYPE_WRIST = "wrist",
  INVTYPE_HAND = "hands", INVTYPE_LEGS = "legs", INVTYPE_FEET = "feet", INVTYPE_WEAPON = "w1h", INVTYPE_WEAPONMAINHAND = "w1h", INVTYPE_WEAPONOFFHAND = "w1h", INVTYPE_2HWEAPON = "w2h",
  INVTYPE_SHIELD = "shield", INVTYPE_HOLDABLE = "held", INVTYPE_RANGED = "rng", INVTYPE_RANGEDRIGHT = "rng",
}
-- Los arcanos no se fabrican: se canjean. [clave] = { quién, materiales, oro }
local LYDROS = { n = T("Tradicionalista Lydros", "Lorekeeper Lydros"), z = T("La Masacre", "Dire Maul"), m = 1444, x = 59.2, y = 45.1 }
local MATHREDIS = { n = T("Mathredis Fuegostelar", "Mathredis Firestar"), z = T("Las Estepas Ardientes", "Burning Steppes"), m = 1428, x = 65, y = 23.6 }
local VORACIDAD = { MATHREDIS, { { 11737, 1 }, { 11754, 1 }, { 11951, 4 }, { 11563, 4 } }, 30 }
local CANJE = {
  i11642 = { MATHREDIS, { { 11733, 1 }, { 11754, 1 }, { 11952, 4 }, { 8411, 1 } }, 30 }, i11645 = VORACIDAD, i11647 = VORACIDAD,
  i18329 = { LYDROS, { { 18332, 1 }, { 18335, 1 }, { 14344, 2 }, { 12938, 2 } } }, i18330 = { LYDROS, { { 18333, 1 }, { 18335, 1 }, { 14344, 4 }, { 12753, 2 } } },
}

-- { clave, sp o item, en = id del encantamiento, nivel, mascara, cerrado, icono, efecto }
local leidos = {}
local function Encanto(k)
  if leidos[k] == nil then
    local en, niv, mas, cerrado, ico, es, ing = (GL.ENCANTOS103[k] or ""):match("^(%d+):(%d+):(%d+):(!?):([^|]+)|([^|]*)|([^|]*)$")
    leidos[k] = en and { clave = k, sp = k:sub(1, 1) == "s" and tonumber(k:sub(2)) or nil, item = k:sub(1, 1) == "i" and tonumber(k:sub(2)) or nil,
      en = tonumber(en), nivel = tonumber(niv), mascara = tonumber(mas), cerrado = cerrado == "!", icono = "Interface\\Icons\\" .. ico, efecto = T(es, ing) } or false
  end
  return leidos[k] or nil
end
N.Encanto = Encanto
local otros
local function NombrePorId(id)
  if not otros then
    otros = {}
    for i, es, ing in (GL.ENCANTOS_NOMBRE103 or ""):gmatch("(%d+)=([^=;]*)=([^;]*)") do otros[tonumber(i)] = T(es, ing) end
    for k in pairs(GL.ENCANTOS103) do local e = Encanto(k); if e then otros[e.en] = e.efecto end end
  end
  return otros[id]
end
local listas = {}
local function Lista(ranura, pvp)
  local R = GL.EquipoRecomendaciones
  local rama = R and R.EspPlan and R.EspPlan()
  local _, clase = UnitClass("player")
  if not rama then return nil end
  local clave = tostring(clase) .. ":" .. rama
  local todo = pvp and GL.ENCANTOS_PVP103 or GL.ENCANTOS_PVE103
  local k = (pvp and "J" or "E") .. clave
  if not listas[k] then
    listas[k] = {}
    for r, l in (todo[clave] or ""):gmatch("(%w+)=([^;]+)") do
      local t = {}
      for c in l:gmatch("[^,]+") do t[#t + 1] = Encanto(c) end
      listas[k][r] = t
    end
  end
  return listas[k][ranura]
end
-- La lista que le toca a un objeto y su subclase (las miras solo van en arcos y armas de fuego, no en varitas)
local function DeObjeto(id)
  local f = C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant
  if not (id and type(f) == "function") then return nil end
  local ok, _, _, _, tipo, _, _, sub = pcall(f, id)
  if not ok or issecretvalue and (issecretvalue(tipo) or issecretvalue(sub)) then return nil end
  return POR_TIPO[tipo], type(sub) == "number" and sub or nil
end
local function Cabe(e, sub)
  if e.mascara == 0 then return true end
  return sub ~= nil and math.floor(e.mascara / 2 ^ sub) % 2 == 1
end
-- El que toca: el primero de la lista que ya se puede conseguir a ese nivel. Segundo valor: su puesto, para comparar
function N.Toca(ranura, sub, nivel, pvp)
  for i, e in ipairs(Lista(ranura, pvp) or {}) do
    if not e.cerrado and e.nivel <= nivel and Cabe(e, sub) then return e, i end
  end
end
local function Puesto(r)
  local enlace = Leer(GetInventoryItemLink, "player", r)
  if type(enlace) ~= "string" then return nil end
  local e = enlace:match("item:%-?%d+:(%-?%d*)")
  return tonumber(enlace:match("item:(%d+)")), e and (tonumber(e) or 0) or nil
end
local function IdPuesto(r) return (Puesto(r)) end
-- Cómo está una ranura: { r, toca, listo, lleva = texto } o nil si no hay nada que encantar
function N.Estado(r, pvp)
  local id, en = Puesto(r)
  if not id then return nil end
  local ranura, sub = DeObjeto(id)
  ranura = RANURA[r] or ranura
  local toca, puesto = nil, nil
  if ranura then toca, puesto = N.Toca(ranura, sub, Leer(UnitLevel, "player") or 60, pvp) end
  if not toca or not en then return nil end
  local s = { r = r, toca = toca }
  for i, e in ipairs(Lista(ranura, pvp)) do if e.en == en and i <= puesto then s.listo, s.lleva = true, e.efecto end end
  if not s.listo and en > 0 then s.lleva = NombrePorId(en) or T("otro", "another one") end
  return s
end
function N.Estados(pvp)
  local l, listos = {}, 0
  for _, r in ipairs(ORDEN) do
    local s = N.Estado(r, pvp)
    if s then l[#l + 1] = s; if s.listo then listos = listos + 1 end end
  end
  return l, listos
end

local function Nombre(e)
  if e.item then return V.Limpio(GL.NombreMaterialR11 and GL.NombreMaterialR11(e.item) or "") end
  local RC = GL.Recetas103
  local r = RC and RC.Datos(e.sp, 333)
  return r and RC.Nombre(r) or ""
end
-- Lo que hace falta para tenerlo: quién lo pone y sus materiales
local function Detalle(c, e)
  local F, RC = GL.Fabricar103, GL.Recetas103
  if not F then return end
  local mats, canje = nil, CANJE[e.clave]
  if canje then
    c:Fila({ icono = "Interface\\Icons\\INV_Misc_Book_11", ladoIcono = 24, sangria = 22, nombre = canje[1].n, detalle = canje[1].z .. (canje[3] and T("  ·  y ", "  ·  plus ") .. canje[3] .. T(" de oro", " gold") or ""), destino = canje[1] })
    mats = canje[2]
  elseif e.sp and RC then
    local r = RC.Datos(e.sp, 333)
    if not r then return end
    mats = r.mats
    local soy = GL.NivelProfesion and GL.NivelProfesion({ skill = 333 })
    if soy and RC.Sabe(r) then c:Fila({ icono = SELLO, ladoIcono = 24, sangria = 22, alto = 30, sello = "hecho", nombre = T("Lo sabes hacer tú", "You can do it yourself") })
    else
      c:Fila({ icono = SELLO, ladoIcono = 24, sangria = 22, alto = 30, nombre = T("Te lo pone un encantador", "An enchanter does it for you"), dato = C.GRIS .. T("habilidad ", "skill ") .. r.min .. C.FIN })
      if soy then RC.Aprender(c, r, soy, RC.Sabe(r)) end
    end
  elseif e.item then mats = { { e.item, 1 } } end
  local l = {}
  for i, m in ipairs(mats or {}) do l[i] = { id = m[1], cantidad = m[2] } end
  if #l > 0 then F.Materiales(c, l, 2) end
end

-- La fila de un encantamiento. s: cómo está la ranura (nil en Nivel 60, donde solo se dice cuál toca)
local function Fila(c, v, clave, e, s, detalle, sangria)
  local abierto = v.s.encanto == clave
  local dato
  if s and not s.listo then dato = s.lleva and (C.AMARILLO .. T("Llevas ", "You have ") .. s.lleva .. C.FIN) or ("|cffff7070" .. T("Sin encantar", "Not enchanted") .. C.FIN) end
  -- en Equipo actual, el icono de la pieza y delante del texto el de lo que da; en Nivel 60 la pieza ya está justo encima
  local id = s and not sangria and IdPuesto(s.r)
  local q = id and V.CalidadObjeto(id)
  c:Fila({ icono = id and V.IconoObjeto(id) or e.icono, borde = q and GL.RGBCalidad103(q) or nil, ladoIcono = sangria and 20 or 28, alto = sangria and 27 or nil, sangria = sangria, sello = s and s.listo and "hecho" or nil,
    nombre = (id and ("|T" .. e.icono .. ":15:15:0:0:64:64:5:59:5:59|t ") or "") .. (s and s.listo and C.VERDE or C.BLANCO) .. (s and s.listo and s.lleva or e.efecto) .. C.FIN, detalle = detalle and (detalle .. (dato and ("  ·  " .. C.FIN .. dato) or "")) or nil,
    activa = abierto, objeto = e.item, hechizo = e.sp, ayudaTitulo = Nombre(e), ayudaTexto = T("Clic: sus materiales y dónde se consiguen.", "Click: its materials and where to get them."),
    alPulsar = function() v.s.encanto = v.s.encanto ~= clave and clave or nil; v.Refrescar() end })
  if abierto then Detalle(c, e) end
end
local function Caja() local R = GL.EquipoRecomendaciones; return R and R.Caja and R.Caja() or GuiaAventureroDB end
-- Plegado hasta que lo abras: antes del 60 las piezas duran poco
local function Abierto()
  local a = (Caja() or {}).encantos103
  if a == nil then return (Leer(UnitLevel, "player") or 60) >= 60 end
  return a == true
end
-- Equipo actual: el grupo entero
function N.Grupo(c, v, pvp)
  local l, listos = N.Estados(pvp)
  if #l == 0 then return end
  local abierto = Abierto()
  c:Grupo(T("Encantamientos", "Enchants"), (listos == #l and C.VERDE or C.BLANCO) .. listos .. C.FIN .. C.GRIS .. T(" de ", " of ") .. #l .. (abierto and "  –" or "  +") .. C.FIN,
    function() Caja().encantos103 = not abierto; v.Refrescar() end, T("Encantamientos", "Enchants"), abierto and T("Clic: recoger.", "Click: hide.") or T("Clic: ver el que toca en cada pieza.", "Click: show the one for each item."), nil, SELLO)
  if not abierto then return end
  for _, s in ipairs(l) do Fila(c, v, "r" .. s.r, s.toca, s, C.GRIS .. E.Hueco(s.r)) end
end
-- Nivel 60: debajo de la pieza x del plan
local PLAN = { cabeza = "head", cuello = "neck", hombros = "shoulder", espalda = "back", pecho = "chest", munecas = "wrist", manos = "hands", piernas = "legs", pies = "feet" }
function N.DePieza(c, v, x, pvp)
  local id = x.e and type(x.e.id) == "number" and x.e.id
  local ranura, sub
  if id then ranura, sub = DeObjeto(id) end   -- sin objetivo todavía, las de armadura llevan el mismo
  ranura = PLAN[x.ranura] or ranura
  local e = ranura and N.Toca(ranura, sub, 60, pvp)
  if not e then return end
  local s
  if x.tengo == "equipado" then   -- esa misma pieza, puesta: si ya va bien encantada
    for _, r in ipairs(ORDEN) do if IdPuesto(r) == id then s = N.Estado(r, pvp); break end end
    if s and not s.listo then s = nil end
  end
  Fila(c, v, "p" .. x.ranura .. e.clave, e, s, nil, 26)
end
-- El sello de encantar en las ranuras del muñeco que aún no llevan el suyo
function N.Muneco(m, pvp)
  local falta = {}
  if Abierto() then for _, s in ipairs((N.Estados(pvp))) do if not s.listo then falta[s.r] = s end end end
  for r, b in pairs(m.ranuras) do
    if falta[r] and not b.encanto then
      b.encanto = b:CreateTexture(nil, "OVERLAY")
      b.encanto:SetSize(12, 12)
      b.encanto:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", -2, -2)
      b.encanto:SetTexture(SELLO)
      b.encanto:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    end
    if b.encanto then GL.Mostrar(b.encanto, falta[r] ~= nil) end
  end
end
