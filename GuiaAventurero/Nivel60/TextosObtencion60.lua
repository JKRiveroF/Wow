-- Nivel60/TextosObtencion60.lua (10.2.4): cómo se consigue un objeto del plan, dicho para el jugador: jefe y mazmorra o banda, misión, vendedor,
-- reputación, profesión y materiales, honor y rango. Lee las vías de RutasEquipo60 y los nombres de OBTENCION60; las referencias de la investigación
-- (auditorías, lotes, identificadores de criatura) se quedan en los datos y no salen en pantalla. No puntúa ni consulta al servidor: si un
-- material aún no tiene el nombre del cliente, se usa el documentado. Creado por JKRiveroF.
local _, GL = ...
if type(GL) ~= "table" or not GL.N60 then return end
local T = {}
GL.N60.TextosObtencion = T
T.MAX_VIAS, T.MAX_JEFES = 4, 4

local function En() return GL.ingles == true end
local function Dato(tabla, id)
  local d = GL.N60 and GL.N60.OBTENCION60
  local s = type(d) == "table" and d[tabla]
  if type(s) ~= "string" or type(id) ~= "number" then return nil end
  local _, fin = s:find(";" .. id .. "=", 1, true)
  return fin and s:sub(fin + 1, s:find(";", fin + 1, true) - 1) or nil
end
local function Idioma(s)
  if not s then return nil end
  local es, en = s:match("^(.-)|(.*)$")
  return (es and (En() and en or es)) or s
end
local function Zona(n)
  local z = n and n > 0 and GL.N60.OBTENCION60.zonas[n]
  if not z then return nil end
  return En() and z[2] or z[1], z[3]
end
local function Clase(tipo, banda)
  if banda or tipo == "b" then return En() and "raid" or "banda" end
  if tipo == "m" then return En() and "dungeon" or "mazmorra" end
end
-- nombre, zona, tipo de zona, es jefe
function T.Criatura(id)
  local s = Dato("criaturas", id)
  if not s then return nil end
  local n, z, j = s:match("^(.*)@(%d+)(j?)$")
  local zona, tipo = Zona(tonumber(z))
  n = Idioma(n)
  local ala, solo = n:match("^([^:]+): (.+)$")     -- «Superior: General Drakkisath»: el ala va con la mazmorra, no con el nombre
  if ala and zona then n, zona = solo, zona .. ": " .. ala end
  return n, zona, tipo, j == "j"
end
-- nombre de un material, sello o marca: el del cliente si ya lo tiene; si no, el documentado
function T.Objeto(id)
  local f = C_Item and C_Item.GetItemNameByID
  if type(f) == "function" and GL.ingles == GL.clienteIngles then
    local ok, n = pcall(f, id)
    if ok and type(n) == "string" and n ~= "" and not (issecretvalue and issecretvalue(n)) then return n end
  end
  return Idioma(Dato("objetos", id))
end
-- título de la misión: el del cliente si lo tiene (sin guardar nada ni pedirlo al servidor); si no, el documentado en inglés
local function Mision(id)
  local en = Dato("misiones", id)
  local f = C_QuestLog and C_QuestLog.GetTitleForQuestID
  if type(f) == "function" and GL.ingles == GL.clienteIngles then
    local ok, n = pcall(f, id)
    if ok and type(n) == "string" and n ~= "" and not (issecretvalue and issecretvalue(n)) then return n, false end
  end
  return en, en ~= nil and not En()
end
local function Miles(n)
  local s, k = tostring(n), nil
  repeat s, k = s:gsub("^(%d+)(%d%d%d)", "%1" .. (En() and "," or ".") .. "%2") until k == 0
  return s
end
local function Faccion(id)
  local d = GL.DatosReputacion and GL.DatosReputacion()
  d = type(d) == "table" and d[id]
  return not En() and d and d.n or Idioma(Dato("facciones", id)) or d and d.n
end
local RANGOS = { [4] = { "Neutral", "Neutral" }, [5] = { "Amistoso", "Friendly" }, [6] = { "Honorable", "Honored" }, [7] = { "Venerado", "Revered" }, [8] = { "Exaltado", "Exalted" } }
local function Rango(n)      -- el nombre que usa el cliente; si no lo da, el habitual
  local v = GL.ingles == GL.clienteIngles and _G["FACTION_STANDING_LABEL" .. tostring(n)]
  return type(v) == "string" and v ~= "" and v or RANGOS[n] and RANGOS[n][En() and 2 or 1] or tostring(n) .. "/8"
end
T.Miles, T.Faccion, T.Rango = Miles, Faccion, Rango   -- 10.2.4: también para el precio de las piezas de JcJ
local function Profesion(skill)
  for _, p in ipairs(GL.N60.Profesiones and GL.N60.Profesiones.LISTA or {}) do if p.skill == skill then return En() and p.en or p.es end end
end
local function Lista(t, ultima)
  if #t < 2 then return t[1] or "" end
  return table.concat(t, ", ", 1, #t - 1) .. ultima .. t[#t]
end
local function Coste(honor, marca, cuantas)
  local t = (En() and "%s honor" or "%s de honor"):format(Miles(honor))
  if marca and cuantas and cuantas > 0 then t = t .. (En() and " and %d × %s" or " y %d × %s"):format(cuantas, T.Objeto(marca) or (En() and "battleground marks" or "marcas de campo de batalla")) end
  return t
end
-- Compra con honor: { rango, texto } de la pieza; una épica se hace con la azul de su ranura y un sello
function T.Honor(id)
  local s = Dato("sellos", id)
  if s then
    local r, azul, sello, honor = s:match("^(%d+)%.(%d+)%.(%d+)%.(%d+)$")
    azul, sello = tonumber(azul), tonumber(sello)
    local h, m, c = (Dato("honor", azul) or ""):match("^%d+%.(%d+)%.(%d+)%.(%d+)$")
    local primera = T.Objeto(azul) or (En() and "the blue piece" or "la pieza azul")
    return tonumber(r), (En() and "%s (no rank needed%s) plus %s (%s)" or "%s (sin rango%s) más %s (%s)"):format(primera, h and (": " .. Coste(h, tonumber(m), tonumber(c))) or "",
      T.Objeto(sello) or (En() and "its seal" or "su sello"), Coste(honor)), azul
  end
  local r, h, m, c = (Dato("honor", id) or ""):match("^(%d+)%.(%d+)%.(%d+)%.(%d+)$")
  if r then return tonumber(r), Coste(h, tonumber(m), tonumber(c)) end
end
function T.Materiales(receta)
  local s = Dato("recetas", receta)
  if not s then return nil end
  local t = {}
  for id, n in s:gmatch("(%d+)%*(%d+)") do t[#t + 1] = n .. " × " .. (T.Objeto(tonumber(id)) or ("ID " .. id)) end
  return #t > 0 and table.concat(t, ", ") or nil
end

-- Las facciones de campos de batalla van por parejas: la base anota una sola para piezas que venden los dos bandos.
local PAREJA = { [729] = 730, [889] = 890, [510] = 509 }      -- Horda = Alianza
local function FaccionDe(id, bando)
  for h, a in pairs(PAREJA) do if id == h or id == a then return bando == "Horde" and h or bando == "Alliance" and a or id end end
  return id
end
-- ¿pide una reputación que solo recoge una fuente? Entonces no se puede decir que llegar a la pieza sea fácil.
function T.ReputacionPorConfirmar(id) return (Dato("reputacion", id) or ""):find("k", 1, true) ~= nil end

-- Líneas de obtención de un objeto para un bando. Devuelve { texto, … }, y cuántas vías se han callado por falta de sitio.
-- Las vías del otro bando no salen; si solo hay de esas, se dice.
function T.Lineas(id, faccion)
  local rutas = GL.N60.MotoresEquipo and GL.N60.MotoresEquipo.RutasEquipo60
  if not (rutas and GL.N60.OBTENCION60) then return nil end
  local en, vias, r = En(), rutas.Leer(id), {}
  if not vias then return {}, 0 end
  local botin, grupos, ajenas = {}, {}, 0
  for _, o in ipairs(vias) do
    if o.bando and (faccion == "Alliance" or faccion == "Horde") and o.bando ~= faccion then ajenas = ajenas + 1
    elseif o.via == "botin" then
      local n, zona, tipo, jefe = T.Criatura(o.fuente)
      local k = (zona or "?") .. (o.banda and "*" or "") .. (jefe and "j" or "")
      if not grupos[k] then grupos[k] = { zona = zona, clase = Clase(tipo, o.banda), jefe = jefe, n = {} }; botin[#botin + 1] = grupos[k] end
      if n then table.insert(grupos[k].n, n) end
    elseif o.via == "mision" then
      local n, ing
      if o.fuente then n, ing = Mision(o.fuente) end
      r[#r + 1] = (en and "Quest: " or "Misión: ") .. (n or (en and "reward from a quest container" or "recompensa dentro de un contenedor de misión")) .. (ing and " (nombre en inglés)" or "")
        .. (o.previas and (en and ". Needs an earlier quest" or ". Pide antes otra misión") or "") .. (o.banda and (en and ". Goes through a raid" or ". Pasa por una banda") or "") .. "."
    elseif o.via == "vendedor" then
      local n, zona = T.Criatura(o.fuente)
      local t = (en and "Vendor: " or "Vendedor: ") .. (n and (n .. (zona and " (" .. zona .. ")" or "")) or o.faccion and (en and "the faction's quartermaster" or "el intendente de la facción") or (en and "not named in the sources" or "sin nombre en las fuentes"))
      if o.faccion then t = t .. (en and ". Reputation: %s, %s" or ". Reputación: %s, %s"):format(Faccion(o.faccion) or "?", Rango(o.rango)) end
      if o.moneda then t = t .. (en and ". Gold is not enough: it asks for a special currency or item" or ". No basta con oro: pide una moneda u objeto especial") end
      r[#r + 1] = t .. "."
    elseif o.via == "mejorar" then
      r[#r + 1] = (en and "Reputation: %s, %s. It upgrades the previous piece." or "Reputación: %s, %s. Mejora la pieza anterior."):format(o.faccion and Faccion(o.faccion) or "?", o.rango and Rango(o.rango) or "?")
    elseif o.via == "fabricar" then
      local p = o.profesion and Profesion(o.profesion)
      r[#r + 1] = (en and "Profession: %s%s." or "Profesión: %s%s."):format(p or (en and "crafted" or "fabricado"), o.habilidad and (" " .. o.habilidad) or "")
        .. (o.ligado and (en and " Only for yourself: it binds when crafted." or " Solo para ti: se liga al fabricarla.") or (en and " Another player can craft it for you." or " Te la puede fabricar otro jugador."))
      local m = T.Materiales(o.fuente)
      if m then r[#r + 1] = (en and "Materials: " or "Materiales: ") .. m .. "." .. (o.banda and (en and " Some come from raids." or " Alguno sale de banda.") or "") end
    elseif o.via == "canje" then
      local n, ing
      if o.fuente then n, ing = Mision(o.fuente) end
      r[#r + 1] = (en and "Raid token: %s" or "Sello de banda: %s"):format(o.sello and T.Objeto(o.sello) or "?") .. (n and (en and ". Hand in at the quest " or ". Se entrega en la misión ") .. n .. (ing and " (nombre en inglés)" or "") or "") .. "."
    elseif o.via == "jcj" then
      local rango, texto = T.Honor(id)
      rango = rango or o.rangoJcJ
      if rango or texto then
        r[#r + 1] = (en and "PvP quartermasters (%s)" or "Intendentes JcJ (%s)"):format(faccion == "Horde" and "Orgrimmar" or faccion == "Alliance" and (en and "Stormwind" or "Ventormenta") or (en and "capital city" or "capital"))
          .. (rango and rango > 0 and (en and ". PvP rank %d" or ". Rango JcJ %d"):format(rango) or (en and ". No rank needed" or ". Sin rango")) .. (texto and ": " .. texto or "") .. "."
      end
    end
  end
  local b = {}
  for _, g in ipairs(botin) do
    local lugar = g.zona and (" (" .. g.zona .. (g.clase and ", " .. g.clase or "") .. ")") or g.clase and (" (" .. g.clase .. ")") or ""
    if #g.n > 0 then
      local n, mas = {}, #g.n - T.MAX_JEFES
      for i = 1, math.min(#g.n, T.MAX_JEFES) do n[i] = g.n[i] end
      b[#b + 1] = (g.jefe and (en and "Boss: " or "Jefe: ") or (en and "Dropped by: " or "Lo suelta: ")) .. Lista(n, mas > 0 and ", " or en and " or " or " o ") .. (mas > 0 and (en and " and %d more" or " y %d más"):format(mas) or "") .. lugar .. "."
    else
      local z, que = (Dato("lugares", id) or ""):match("^(%d+)@(.*)$")
      local zona, tipo = Zona(tonumber(z))
      if zona then
        local clase = Clase(tipo, g.clase == "banda" or g.clase == "raid")
        b[#b + 1] = (en and "Loot: " or "Botín: ") .. ((que == "Trash" or que == "") and (en and "common enemies" or "enemigos comunes") or que) .. " (" .. zona .. (clase and ", " .. clase or "") .. ")."
      else b[#b + 1] = g.clase and (en and "Raid loot; the sources do not say who drops it." or "Botín de banda; las fuentes no dicen quién lo suelta.") or (en and "World drop: no single enemy drops it." or "Botín del mundo: no lo suelta un enemigo concreto.") end
    end
  end
  for i = #b, 1, -1 do table.insert(r, 1, b[i]) end
  for i = 1, #r do r[i] = r[i]:gsub("([!?])%.", "%1") end      -- «For The Horde!» ya trae su signo
  for f, x, k in (Dato("reputacion", id) or ""):gmatch("(%d+)%.(%d+)(k?)") do
    r[#r + 1] = (k == "k" and (en and "Unconfirmed: in Classic it asked for %s, %s." or "Sin confirmar en Forever: en Classic pedía %s, %s.") or (en and "Reputation: %s, %s." or "Reputación: %s, %s.")):format(Faccion(FaccionDe(tonumber(f), faccion)) or "?", Rango(tonumber(x)))
  end
  if #r == 0 and ajenas > 0 then r[1] = en and "Only the other faction can get it." or "Solo la consigue el otro bando." end
  local callan = #r - T.MAX_VIAS - 1
  if callan > 0 then for i = #r, T.MAX_VIAS + 2, -1 do r[i] = nil end else callan = 0 end
  return r, callan
end
