-- Nivel60/Personaje.lua (10.1.0 · F03): el personaje al nivel 60, en una tarjeta de la Guía (modo contenido final).
-- Solo lee datos que la guía ya tiene con su fuente y lo que da el cliente:
--   · Equipo antes de banda: GL.D94.prebanda (lista orientativa de Classic, ya marcada así en Bandas) y tus bolsas,
--     banco registrado y equipo. Se puede fijar la siguiente pieza que te falta como objetivo.
--   · Rangos máximos: R.entrenamiento de la ruta (instructor de Forever) y los hechizos que conoces.
--   · Talentos: puntos sin gastar (UnitCharacterPoints). Las plantillas PvE/PvP quedan pendientes de una fuente
--     verificada para Forever: no se proponen repartos inventados ni se aplica nada sin permiso.
--   · Misiones de clase: GL.CadenasDeClase (MisionesClase.lua), hechas y pendientes.
-- Cada línea abre la pestaña que ya existe (sin ventanas nuevas). No toca la ruta ni el motor. Creado por JKRiveroF.

local _, GL = ...
if type(GL) ~= "table" or not GL.N60 or not GL.N60.Obj then return end
local L = GL.L
local C = GL.colores
local N, O = GL.N60, GL.N60.Obj
local P = {}
N.Personaje = P
local PLANTILLA = BackdropTemplateMixin and "BackdropTemplate" or nil
local GRIS = "|cff8a8d99"
local ROJO = "|cffff7060"

local function Seguro(fn, ...)
  if type(fn) ~= "function" then return nil end
  local ok, a, b = pcall(fn, ...)
  if ok then return a, b end
end
local function Clase() local _, c = Seguro(UnitClass, "player"); return type(c) == "string" and c or nil end
local function Entero(v) return type(v) == "number" and v == v and v >= 0 and v < math.huge and v % 1 == 0 end

-- true (lo tienes), false (no) o nil (el cliente no lo dice)
local function Tengo(id)
  local IsEquippedItem = IsEquippedItem or C_Item and C_Item.IsEquippedItem   -- 10.2.4 (EQ-REAL-001)
  local eq = IsEquippedItem and Seguro(IsEquippedItem, id)
  if eq == true then return true end
  local n = GL.InventarioProfesion975 and Seguro(GL.InventarioProfesion975, id)
  if n == nil then
    local fn = GetItemCount or (C_Item and C_Item.GetItemCount)
    n = Seguro(fn, id, true)
  end
  if not Entero(n) then return nil end
  return n > 0
end
P.Tengo = Tengo

------------------------------------------------------------------------
-- Datos (cada función devuelve una tabla; nunca lanza error)
------------------------------------------------------------------------
-- Equipo antes de banda
function P.EquipoAntesDeBanda()
  local lista = (GL.D94 and GL.D94.prebanda and GL.D94.prebanda[Clase() or ""]) or nil
  if type(lista) ~= "table" or #lista == 0 then return { estado = "sindatos" } end
  local r = { estado = "ok", total = #lista, tengo = 0, desconocidos = 0, faltan = {} }
  for _, o in ipairs(lista) do
    if type(o) == "table" and o.id then
      local si = Tengo(o.id)
      if si then r.tengo = r.tengo + 1
      elseif si == nil then r.desconocidos = r.desconocidos + 1
      else table.insert(r.faltan, o) end
    end
  end
  r.siguiente = r.faltan[1]
  return r
end

-- Rangos máximos: por cada cadena de hechizos del instructor, el rango más alto hasta el 60 y si lo conoces
function P.RangosMaximos()
  local R = GL.RUTA
  -- A06-055: mismo catálogo normalizado que la pestaña Hechizos y el instructor (si existe)
  local ent = R and R.entrenamiento
  if type(GL.EntrenamientoAuditado) == "function" and R then
    local ok, aud = pcall(GL.EntrenamientoAuditado, R)
    if ok and type(aud) == "table" then ent = aud end
  end
  if type(ent) ~= "table" or #ent == 0 then return { estado = "sindatos" } end
  local conocido = GL.HechizoORangoConocido or GL.HechizoConocido
  if type(conocido) ~= "function" then return { estado = "desconocido" } end
  local tope = N.NIVEL_MAX
  local cimas, vistos, instructor, raices = {}, {}, {}, {}
  for _, e in ipairs(ent) do
    if type(e) == "table" and Entero(e.id) then instructor[e.id] = true end
  end
  for _, e in ipairs(ent) do
    if type(e) == "table" and Entero(e.id) and Entero(e.n) and e.n <= tope and not vistos[e.id] then
      local cadena = GL.CadenaDeHechizo and Seguro(GL.CadenaDeHechizo, e.id)
      local clave = (type(cadena) == "table" and cadena[1]) or e.id
      local c = cimas[clave]
      if not c or e.n > c.n or (e.n == c.n and e.id > c.id) then cimas[clave] = e end
      vistos[e.id] = true
    end
  end
  -- Raíz que no vende el instructor (talento, misión o libro): si no está aprendida, la cima no es una
  -- compra pendiente sino un rango bloqueado; si no se puede leer, queda sin confirmar.
  local function Raiz(clave, e)
    local req = {}
    if Entero(clave) and clave ~= e.id and not instructor[clave] then req[#req + 1] = clave end
    if type(e.req) == "table" then
      for _, v in ipairs(e.req) do if Entero(v) and not instructor[v] then req[#req + 1] = v end end
    end
    local estado = "si"
    for _, id in ipairs(req) do
      if raices[id] == nil then
        local ok, si = pcall(conocido, id)
        raices[id] = (ok and si == true) and "si" or ((ok and si == false) and "no" or "duda")
      end
      if raices[id] == "no" then return "no" end
      if raices[id] == "duda" then estado = "duda" end
    end
    return estado
  end
  local r = { estado = "ok", total = 0, faltan = {}, coste = 0, bloqueados = 0 }
  for clave, e in pairs(cimas) do
    r.total = r.total + 1
    local ok, si = pcall(conocido, e.id)
    if ok and si == false then
      local raiz = Raiz(clave, e)
      if raiz == "no" then
        r.bloqueados = r.bloqueados + 1
      elseif raiz == "duda" then
        r.desconocidos = (r.desconocidos or 0) + 1
      else
        table.insert(r.faltan, e)
        if Entero(e.coste) then r.coste = r.coste + e.coste end
      end
    elseif not ok or si == nil then
      r.desconocidos = (r.desconocidos or 0) + 1
    end
  end
  table.sort(r.faltan, function(a, b) if a.n ~= b.n then return a.n > b.n end return a.id < b.id end)
  return r
end

-- Talentos
function P.Talentos()
  local libres = Seguro(UnitCharacterPoints, "player")
  if not Entero(libres) then return { estado = "desconocido" } end
  return { estado = "ok", libres = libres }
end

-- Misiones de clase
function P.MisionesClase()
  if type(GL.CadenasDeClase) ~= "function" then return { estado = "sindatos" } end
  local ok, cadenas = pcall(GL.CadenasDeClase)
  if not ok or type(cadenas) ~= "table" then return { estado = "desconocido" } end
  if #cadenas == 0 then return { estado = "sindatos" } end
  local hecha = GL.MisionCompletada
  if type(hecha) ~= "function" then return { estado = "desconocido" } end
  -- N60-21: triestado estricto. Se usa el contrato A09 de Mazmorras60 (un false solo vale si lo confirman el
  -- diario o la API) si ya está cargado al consultar; si no, solo true y false cuentan, cualquier otro valor es duda.
  local function Estado(q)
    local m = N.Mazmorras and N.Mazmorras.Hecha
    if type(m) == "function" then
      local okM, v = pcall(m, q)
      if okM and v == true then return true elseif okM and v == false then return false end
      return nil
    end
    local okH, si = pcall(hecha, q)
    if not okH then return nil end
    if si == true then return true elseif si == false then return false end
    return nil
  end
  local r = { estado = "ok", total = 0, hechas = 0, pendientes = {}, desconocidas = 0 }
  for _, c in ipairs(cadenas) do
    if type(c) == "table" and type(c.pasos) == "table" and #c.pasos > 0 then
      r.total = r.total + 1
      local pendiente, duda = false, false
      for _, p in ipairs(c.pasos) do
        if type(p) ~= "table" then duda = true
        elseif not p.opcionalInicio then
          local v = Estado(p.q)
          if v == false then pendiente = true; break elseif v == nil then duda = true end
        end
      end
      if pendiente then table.insert(r.pendientes, c)
      elseif duda then r.desconocidas = r.desconocidas + 1
      else r.hechas = r.hechas + 1 end
    end
  end
  return r
end

------------------------------------------------------------------------
-- Tarjeta «NIVEL 60 · PERSONAJE» (solo en modo contenido final)
------------------------------------------------------------------------
local function Abrir(modo, antes)
  return function()
    if antes then pcall(antes) end
    if GL.MostrarVentanaCompletaR10 then pcall(GL.MostrarVentanaCompletaR10) end
    if GL.AbrirModo then pcall(GL.AbrirModo, modo) end
  end
end
local function NombreObjeto(o)
  local GetItemInfo = GetItemInfo or C_Item and C_Item.GetItemInfo   -- A11-D22
  local n = GetItemInfo and Seguro(GetItemInfo, o.id)
  if type(n) == "string" and n ~= "" then return n end
  return GL.ingles and (o.ing or o.n) or o.n or ("#" .. tostring(o.id))
end
local function Moneda(c) return O.Moneda and O.Moneda(c) or tostring(c) end

-- Filas: { etiqueta, texto, boton, accion, boton2, accion2 }
function P.Filas()
  local filas = {}
  -- equipo
  local e = P.EquipoAntesDeBanda()
  if e.estado == "ok" then
    local txt = e.tengo .. "/" .. e.total .. L" piezas de antes de banda (lista orientativa de Classic)"
    if e.desconocidos > 0 then txt = txt .. GRIS .. " · " .. e.desconocidos .. L" sin confirmar|r" end
    local sig = e.siguiente
    table.insert(filas, { etiqueta = L"EQUIPO", texto = txt .. (sig and (GRIS .. L" · falta: |r" .. NombreObjeto(sig)) or ""),
      boton = L"Ver", accion = Abrir("mazmorras", function() GuiaAventureroDB.pestanaMaz = "bandas" end),
      boton2 = sig and L"Fijar" or nil, accion2 = sig and function() O.Anadir({ tipo = "objeto", id = sig.id }, true) end or nil,
      ayuda2 = sig and (L"Fija como objetivo: " .. NombreObjeto(sig) .. (sig.fuente and (" (" .. sig.fuente .. ")") or "")) or nil })
  else
    table.insert(filas, { etiqueta = L"EQUIPO", texto = GRIS .. L"Sin lista de antes de banda para tu clase en la guía." .. "|r",
      boton = L"Ver", accion = function() if GL.AbrirEquipo103 then GL.AbrirEquipo103("plan") end end })
  end
  -- hechizos
  local h = P.RangosMaximos()
  if h.estado == "ok" then
    local n, dudas = #h.faltan, h.desconocidos or 0
    local txt
    if n == 0 and dudas == 0 and (h.bloqueados or 0) == 0 then
      txt = C.VERDE .. L"Todos los rangos máximos hasta el 60 aprendidos" .. C.FIN
    elseif n == 0 then
      -- N60-05: sin éxito definitivo si hay rangos que el juego no confirma
      txt = C.AMARILLO .. L"Ningún rango máximo pendiente confirmado" .. C.FIN
    else
      txt = C.AMARILLO .. n .. L" rangos máximos sin aprender" .. C.FIN
      if h.coste > 0 then txt = txt .. GRIS .. " · " .. Moneda(h.coste) .. (dudas > 0 and L" (solo los confirmados)" or "") .. "|r" end
    end
    if dudas > 0 then txt = txt .. GRIS .. " · " .. dudas .. L" sin confirmar|r" end
    if (h.bloqueados or 0) > 0 then txt = txt .. GRIS .. " · " .. h.bloqueados .. L" bloqueados por talento o misión|r" end
    table.insert(filas, { etiqueta = L"HECHIZOS", texto = txt, boton = L"Ver", accion = Abrir("hechizos") })
  else
    table.insert(filas, { etiqueta = L"HECHIZOS", texto = GRIS .. L"No puedo comprobar tus rangos ahora." .. "|r", boton = L"Ver", accion = Abrir("hechizos") })
  end
  -- talentos
  local t = P.Talentos()
  local ttxt
  if t.estado ~= "ok" then ttxt = GRIS .. L"El juego no da tus puntos de talento ahora." .. "|r"
  elseif t.libres > 0 then ttxt = C.AMARILLO .. t.libres .. L" puntos sin gastar" .. C.FIN
  else ttxt = C.VERDE .. L"Todos los puntos gastados" .. C.FIN end
  ttxt = ttxt .. GRIS .. L" · plantillas PvE/PvP: pendientes de fuente verificada|r"
  table.insert(filas, { etiqueta = L"TALENTOS", texto = ttxt, boton = L"Ver", accion = Abrir("talentos") })
  -- clase
  local m = P.MisionesClase()
  if m.estado == "ok" then
    local pend, dudas = #m.pendientes, m.desconocidas or 0
    local txt = m.hechas .. "/" .. m.total .. L" cadenas de clase"
    if pend > 0 then
      txt = txt .. GRIS .. L" · siguiente: |r" .. tostring(GL.ingles and (m.pendientes[1].ing or m.pendientes[1].titulo) or m.pendientes[1].titulo or "?")
    elseif dudas == 0 then
      txt = txt .. C.VERDE .. L" · todas hechas" .. C.FIN
    end
    if dudas > 0 then txt = txt .. GRIS .. " · " .. dudas .. L" sin confirmar|r" end
    table.insert(filas, { etiqueta = L"CLASE", texto = txt, boton = L"Ver", accion = Abrir("clase") })
  elseif m.estado == "desconocido" then
    table.insert(filas, { etiqueta = L"CLASE", texto = GRIS .. L"No puedo comprobar tus misiones de clase ahora." .. "|r", boton = L"Ver", accion = Abrir("clase") })
  else
    table.insert(filas, { etiqueta = L"CLASE", texto = GRIS .. L"Sin misiones de clase registradas para tu personaje." .. "|r", boton = L"Ver", accion = Abrir("clase") })
  end
  -- Alpha 10 (A01), al final para no mover las demás filas: candidatos provisionales antes de banda comparados con lo que llevas
  if N.Comparador and N.Comparador.Fila then
    local ok, f = pcall(N.Comparador.Fila, Abrir)
    if ok and type(f) == "table" then table.insert(filas, f) end
  end
  return filas
end

local t
local function Fila(i)
  local f = t.filas[i]
  if f then return f end
  f = CreateFrame("Frame", nil, t)
  f:SetHeight(32)
  f.etq = GL.Texto(f, "GameFontNormalSmall")
  f.etq:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -2)
  f.texto = GL.Texto(f, "GameFontHighlightSmall")
  f.texto:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -15)
  if f.texto.SetJustifyH then f.texto:SetJustifyH("LEFT") end
  f.b1 = GL.CrearBoton(f, L"Ver", function(self) if self.accion then self.accion() end end, nil, 18); f.b1:SetWidth(44)
  if GL.Ayuda then GL.Ayuda(f.b1, L"Ver", L"Abre la pestaña con el detalle de esta fila. No cambia nada del personaje.") end   -- 10.1.1 (C16 U-06)
  f.b1:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, -2)
  f.b2 = GL.CrearBoton(f, L"Fijar", function(self) if self.accion then self.accion(); if GL.Refrescar then pcall(GL.Refrescar) end end end, nil, 18); f.b2:SetWidth(44)
  f.b2:SetPoint("RIGHT", f.b1, "LEFT", -4, 0)
  f.texto:SetPoint("RIGHT", f, "RIGHT", 0, 0)
  t.filas[i] = f
  return f
end

local function Tarjeta(panel, y, ancho)
  if t then t:Hide() end
  if not N.TarjetaVisible("personaje") then return 0 end
  if not t then
    t = CreateFrame("Frame", nil, panel, PLANTILLA)
    t.titulo = GL.Texto(t, "GameFontNormalSmall")
    t.titulo:SetPoint("TOPLEFT", t, "TOPLEFT", 10, -7)
    t.plegar = GL.CrearBoton(t, "–", function()
      local d = N.Datos(); if d then d.personajePlegado = not d.personajePlegado end
      if GL.Refrescar then pcall(GL.Refrescar) end
    end, nil, 18)
    t.plegar:SetWidth(22)
    t.plegar:SetPoint("TOPRIGHT", t, "TOPRIGHT", -4, -4)
    if GL.Ayuda then GL.Ayuda(t.plegar, L"Plegar", L"Deja solo la línea de arriba.") end
    t.filas = {}
  end
  t:SetParent(panel)
  local a = GL.COLOR.acento
  GL.Caja(t, GL.COLOR.caja, { a[1], a[2], a[3], 0.35 })
  t.titulo:SetText(C.AMARILLO .. L"NIVEL 60 · PERSONAJE" .. C.FIN)
  local d = N.Datos() or {}
  t.plegar.texto:SetText(d.personajePlegado and "+" or "–")
  for _, f in ipairs(t.filas) do f:Hide() end
  local h = 26
  if not d.personajePlegado then
    local ok, filas = pcall(P.Filas)
    if not ok then if GL.Fallo then GL.Fallo("N60 personaje", filas) end; filas = {} end
    for i, x in ipairs(filas) do
      local f = Fila(i)
      f.etq:SetText((x.etiqueta or ""))
      f.texto:SetText(x.texto or "")
      f.b1.texto:SetText(x.boton or L"Ver"); f.b1.accion = x.accion
      GL.Mostrar(f.b2, x.boton2 ~= nil)
      if x.boton2 then f.b2.texto:SetText(x.boton2); f.b2.accion = x.accion2; if GL.Ayuda then GL.Ayuda(f.b2, L"Fijar objetivo", x.ayuda2) end end
      f.texto:ClearAllPoints()
      f.texto:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -15)
      f.texto:SetPoint("RIGHT", f, "RIGHT", -(x.boton2 and 96 or 48), 0)
      local alto = 15 + math.max(12, GL.Alto(f.texto, x.texto or "", 12, ancho - 20 - (x.boton2 and 96 or 48))) + 4
      f:SetHeight(alto)
      f:ClearAllPoints()
      f:SetPoint("TOPLEFT", t, "TOPLEFT", 10, -h)
      f:SetPoint("TOPRIGHT", t, "TOPRIGHT", -10, -h)
      f:Show()
      h = h + alto
    end
    h = h + 4
  end
  t:ClearAllPoints()
  t:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -y)
  t:SetPoint("TOPRIGHT", panel, "TOPRIGHT", 0, -y)
  t:SetHeight(h)
  t:Show()
  return h
end
P.Tarjeta = Tarjeta
P.TarjetaFrame = function() return t end
-- justo después de la tarjeta del objetivo
do
  local pos = #GL.tarjetasGuia + 1
  for i, f in ipairs(GL.tarjetasGuia) do if N.Ventanas and f == N.Ventanas.Tarjeta then pos = i + 1 end end
  table.insert(GL.tarjetasGuia, pos, Tarjeta)
end
