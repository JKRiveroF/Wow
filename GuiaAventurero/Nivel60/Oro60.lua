-- Nivel60/Oro60.lua (10.1.0 · F06): oro, cuenta y colección al nivel 60, en una tarjeta de la Guía (modo contenido
-- final). Solo lee lo que da el cliente y lo que la guía ya tiene guardado; no inventa precios ni beneficios:
--   · Oro: saldo actual (GetMoney) y variación del saldo en esta sesión (GL.SesionActual). Es la variación del saldo,
--     no un beneficio: incluye gastos, compras y correo. Con menos de 5 minutos de sesión no se da ritmo.
--     Metas de ahorro pendientes: GL.MetasAhorro (precios de Ajustes › Datos, que pone el jugador).
--   · Cuenta: GuiaAventureroCuenta.personajes tal como se registró al conectar cada personaje (solo lectura, sin
--     repararlo aquí). Bolsas y banco: solo los que tienen datos registrados; sin registro, «sin datos», no «vacío».
--   · Colección: GL.WH.coleccion con el estado del cliente (GL._coleccion.Estado): aprendido, objeto en las bolsas
--     en posesión (bolsas o banco) sin aprendizaje confirmado, no lo tienes o sin confirmar. Lo que el cliente no confirma no cuenta como «no lo tienes».
-- Cada línea abre la pestaña que ya existe (Oro, Cuenta o Colección). No toca la ruta ni el motor. Creado por JKRiveroF.

local _, GL = ...
if type(GL) ~= "table" or not GL.N60 or not GL.N60.Obj then return end
local L = GL.L
local C = GL.colores
local N, O = GL.N60, GL.N60.Obj
local M = {}
N.Oro = M
local PLANTILLA = BackdropTemplateMixin and "BackdropTemplate" or nil
local GRIS = "|cff8a8d99"
local SESION_MIN = 300                 -- segundos: por debajo no se calcula ritmo por hora
local ESCALONES = { 100, 250, 500, 1000, 2500, 5000, 10000 }   -- oro, como las sugerencias de objetivos

local function Seguro(fn, ...)
  if type(fn) ~= "function" then return nil end
  local ok, a, b = pcall(fn, ...)
  if ok then return a, b end
end
local function Publico(v) return not (issecretvalue and issecretvalue(v)) end
local function Num(v) return Publico(v) and type(v) == "number" and v == v and math.abs(v) < 9007199254740991 and v or nil end
local function Texto(v) return Publico(v) and type(v) == "string" and v ~= "" and v or nil end
local function Moneda(c) return O.Moneda and O.Moneda(c) or tostring(c) end
local function ConSigno(c)
  if GL.DineroConSigno then local ok, t = pcall(GL.DineroConSigno, c); if ok and type(t) == "string" then return t end end
  return (c < 0 and "-" or "+") .. Moneda(math.abs(c))
end

------------------------------------------------------------------------
-- Oro
------------------------------------------------------------------------
function M.Oro()
  local saldo = Num(Seguro(GetMoney))
  if not saldo or saldo < 0 then return { estado = "desconocido" } end
  local r = { estado = "ok", saldo = saldo }
  local s = GL.SesionActual and Seguro(GL.SesionActual)
  if type(s) == "table" and Num(s.t) and Num(s.oro) and s.t >= 0 then
    r.sesion = { t = s.t, oro = s.oro }
    if s.t >= SESION_MIN then r.sesion.hora = s.oro / s.t * 3600 end
  end
  -- metas de ahorro pendientes (precios del jugador en Ajustes › Datos)
  local metas = GL.MetasAhorro and Seguro(GL.MetasAhorro, true)
  r.metas = {}
  if type(metas) == "table" then
    for _, m in ipairs(metas) do
      if type(m) == "table" and not m.hecho and Num(m.o) and m.o > 0 and Texto(m.n) then table.insert(r.metas, m) end
    end
  end
  for _, o in ipairs(ESCALONES) do
    if saldo < o * 10000 then r.escalon = o * 10000; break end
  end
  return r
end

------------------------------------------------------------------------
-- Cuenta (solo lectura de lo registrado)
------------------------------------------------------------------------
function M.Cuenta()
  local c = type(GuiaAventureroCuenta) == "table" and GuiaAventureroCuenta.personajes
  if type(c) ~= "table" then return { estado = "sindatos" } end
  local r = { estado = "ok", n = 0, al60 = 0, oro = 0, conOro = 0, bolsas = 0, banco = 0 }
  for _, p in pairs(c) do
    if type(p) == "table" then
      r.n = r.n + 1
      if Num(p.nivel) and p.nivel >= N.NIVEL_MAX then r.al60 = r.al60 + 1 end
      if Num(p.oro) and p.oro >= 0 then r.oro = r.oro + p.oro; r.conOro = r.conOro + 1 end
      if type(p.mochila) == "table" and Num(p.huecos) and p.huecos > 0 then r.bolsas = r.bolsas + 1 end
      if type(p.banco) == "table" and Num(p.bancoHuecos) and p.bancoHuecos > 0 then r.banco = r.banco + 1 end
    end
  end
  if r.n == 0 then return { estado = "sindatos" } end
  return r
end

------------------------------------------------------------------------
-- Colección
------------------------------------------------------------------------
M.CATEGORIAS = { "monturas", "mascotas", "juguetes" }
local ETQ = { monturas = "Monturas", mascotas = "Mascotas", juguetes = "Juguetes" }
local function Lado()
  local f = Texto(Seguro(UnitFactionGroup, "player"))
  return f == "Alliance" and "A" or (f == "Horde" and "H" or nil)
end
-- el mismo filtro que la pestaña Colección: facción (salvo mascotas), clase y raza
local function Aplica(e, cat, lado, raza, clase)
  -- Una restricción conocida que no se cumple prevalece sobre un dato que falta.
  local incierto = false
  if cat ~= "mascotas" and e.lado then
    if not lado then incierto = true elseif e.lado ~= lado then return false end
  end
  if e.clase977 then
    if not clase then incierto = true elseif e.clase977 ~= clase then return false end
  end
  if e.razaClase977 then
    if not raza then incierto = true elseif e.razaClase977 ~= raza then return false end
  end
  if e.razasClase977 then
    if not raza or type(e.razasClase977) ~= "table" then incierto = true
    elseif not e.razasClase977[raza] then return false end
  end
  if incierto then return nil end
  return true
end
-- Raza como la lee la pestaña Colección: GL.Raza o el token de UnitRace (2.º retorno), con Skyborne (N60-11)
function M.Raza()
  local r = GL.Raza and Seguro(GL.Raza)
  if Texto(r) then return r end
  if type(UnitRace) ~= "function" then return nil end
  local ok, _, token, id = pcall(UnitRace, "player")
  if not ok then return nil end
  id, token = Num(id), Texto(token)
  if id == 95 or id == 96 or (token and token:lower():find("skyborne", 1, true)) then return "Skyborne" end
  return Texto(token)
end
function M.Coleccion()
  local datos = GL.WH and GL.WH.coleccion
  local estado = GL._coleccion and GL._coleccion.Estado
  if type(datos) ~= "table" or type(estado) ~= "function" then return { estado = "sindatos" } end
  local lado = Lado()
  local raza = M.Raza()
  local _, clase = Seguro(UnitClass, "player")
  clase = Texto(clase)
  local r = { estado = "ok", perfilParcial = not (lado and raza and clase), sinFiltro = 0 }
  for _, cat in ipairs(M.CATEGORIAS) do
    local x = { total = 0, aprendido = 0, objeto = 0, ausente = 0, desconocido = 0, fuentePendiente = 0, sinFiltro = 0 }
    -- Alpha 8: una categoría sin datos queda sin datos ella sola; no borra el recuento de las demás.
    local lista = datos[cat]
    if type(lista) ~= "table" then
      -- A07: una categoría ausente no es un catálogo vacío; el conjunto queda «parcial»
      x.sinDatos = true
      r.categoriasSinDatos = (r.categoriasSinDatos or 0) + 1
      r.estado = "parcial"
      lista = {}
    end
    for _, e in ipairs(lista) do
      if type(e) == "table" then
        local aplica = Aplica(e, cat, lado, raza, clase)
        if aplica == nil then
          x.sinFiltro = x.sinFiltro + 1
          r.sinFiltro = r.sinFiltro + 1
        elseif aplica then
          x.total = x.total + 1
          local s = Texto(Seguro(estado, e, cat))
          if s ~= "aprendido" and s ~= "objeto" and s ~= "ausente" then s = "desconocido" end
          x[s] = x[s] + 1
          if e.pendienteObtencion977 or e.tipoJugueteSinConfirmar977 or e.temporal977 then
            x.fuentePendiente = x.fuentePendiente + 1
          end
        end
      end
    end
    r[cat] = x
  end
  if (r.categoriasSinDatos or 0) >= #M.CATEGORIAS then return { estado = "sindatos" } end
  return r
end

------------------------------------------------------------------------
-- Filas de la tarjeta
------------------------------------------------------------------------
local function Abrir(modo)
  return function()
    if GL.MostrarVentanaCompletaR10 then pcall(GL.MostrarVentanaCompletaR10) end
    if GL.AbrirModo then pcall(GL.AbrirModo, modo) end
  end
end

function M.Filas()
  local filas = {}
  -- oro
  local o = M.Oro()
  if o.estado ~= "ok" then
    table.insert(filas, { etiqueta = L"ORO", texto = GRIS .. L"No puedo leer tu oro ahora." .. "|r", accion = Abrir("oro") })
  else
    local l = { L"Saldo: " .. Moneda(o.saldo) }
    if o.sesion then
      local s = L"Esta sesión: " .. ((o.sesion.oro >= 0) and C.VERDE or "|cffff7070") .. ConSigno(o.sesion.oro) .. "|r"
      if o.sesion.hora then s = s .. GRIS .. " (" .. ConSigno(math.floor(o.sesion.hora)) .. L" por hora)|r"
      else s = s .. GRIS .. L" (sesión corta: sin ritmo por hora)|r" end
      table.insert(l, s .. GRIS .. L" · variación del saldo, no beneficio|r")
    else
      table.insert(l, GRIS .. L"Sin datos de esta sesión." .. "|r")
    end
    if #o.metas > 0 then
      local n = {}
      for _, m in ipairs(o.metas) do table.insert(n, m.n) end
      table.insert(l, C.AMARILLO .. L"Pendiente: " .. table.concat(n, ", ") .. C.FIN .. GRIS .. L" (precios de Ajustes › Datos)|r")
    end
    local fila = { etiqueta = L"ORO", texto = table.concat(l, "\n"), accion = Abrir("oro") }
    if o.escalon then
      fila.fijar = function() O.Anadir({ tipo = "oro", meta = o.escalon }, true) end
      fila.ayuda2 = L"Fija como objetivo: " .. Moneda(o.escalon) .. L" (saldo, no beneficio)"
    end
    table.insert(filas, fila)
  end
  -- cuenta
  local c = M.Cuenta()
  if c.estado ~= "ok" then
    table.insert(filas, { etiqueta = L"CUENTA", texto = GRIS .. L"Aún no hay personajes registrados en la cuenta." .. "|r", accion = Abrir("cuenta") })
  else
    local t = c.n .. (c.n == 1 and L" personaje registrado · " or L" personajes registrados · ") .. c.al60 .. L" al 60"
    if c.conOro > 1 then t = t .. "\n" .. L"Oro registrado en la cuenta: " .. Moneda(c.oro) .. GRIS .. L" (último dato de cada personaje)|r" end
    t = t .. "\n" .. GRIS .. L"Bolsas registradas: " .. c.bolsas .. "/" .. c.n .. L" · banco registrado: " .. c.banco .. "/" .. c.n .. "|r"
    table.insert(filas, { etiqueta = L"CUENTA", texto = t, accion = Abrir("cuenta") })
  end
  -- colección
  local k = M.Coleccion()
  if k.estado ~= "ok" and k.estado ~= "parcial" then
    table.insert(filas, { etiqueta = L"COLECCIÓN", texto = GRIS .. L"Sin datos de colección en la guía." .. "|r", accion = Abrir("coleccion") })
  else
    local l = {}
    for _, cat in ipairs(M.CATEGORIAS) do
      local x = k[cat]
      if x and x.total > 0 then
        local s = L(ETQ[cat]) .. ": " .. x.aprendido .. "/" .. x.total
        local extra = {}
        if x.objeto > 0 then table.insert(extra, x.objeto .. L" en posesión (bolsas o banco), aprendizaje sin confirmar") end
        if x.desconocido > 0 then table.insert(extra, x.desconocido .. L" sin confirmar") end
        if x.fuentePendiente > 0 then table.insert(extra, x.fuentePendiente .. L" con fuente o disponibilidad por confirmar") end
        if #extra > 0 then s = s .. GRIS .. " (" .. table.concat(extra, ", ") .. ")|r" end
        table.insert(l, s)
      end
    end
    if (k.categoriasSinDatos or 0) > 0 then
      table.insert(l, GRIS .. L"Alguna categoría de colección no tiene datos en la guía." .. "|r")
    end
    if k.perfilParcial or k.sinFiltro > 0 then
      table.insert(l, GRIS .. L"Perfil incompleto: el recuento puede ser parcial." .. "|r")
    elseif #l == 0 then l[1] = GRIS .. L"Nada de colección para tu personaje en la guía." .. "|r" end
    table.insert(filas, { etiqueta = L"COLECCIÓN", texto = table.concat(l, "\n"), accion = Abrir("coleccion") })
  end
  return filas
end

------------------------------------------------------------------------
-- Tarjeta «NIVEL 60 · ORO, CUENTA Y COLECCIÓN»
------------------------------------------------------------------------
local t
local function Fila(i)
  local f = t.filas[i]
  if f then return f end
  f = CreateFrame("Frame", nil, t)
  f.etq = GL.Texto(f, "GameFontNormalSmall")
  f.etq:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -2)
  f.texto = GL.Texto(f, "GameFontHighlightSmall")
  if f.texto.SetJustifyH then f.texto:SetJustifyH("LEFT") end
  f.b1 = GL.CrearBoton(f, L"Ver", function(self) if self.accion then self.accion() end end, nil, 18); f.b1:SetWidth(44)
  if GL.Ayuda then GL.Ayuda(f.b1, L"Ver", L"Abre la pestaña con el detalle de esta fila. No cambia nada del personaje.") end   -- 10.1.1 (C16 U-06)
  f.b1:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, -2)
  f.b2 = GL.CrearBoton(f, L"Fijar", function(self) if self.accion then self.accion(); if GL.Refrescar then pcall(GL.Refrescar) end end end, nil, 18); f.b2:SetWidth(44)
  f.b2:SetPoint("RIGHT", f.b1, "LEFT", -4, 0)
  t.filas[i] = f
  return f
end

local function Tarjeta(panel, y, ancho)
  if t then t:Hide() end
  if not N.TarjetaVisible("oro") then return 0 end
  if not t then
    t = CreateFrame("Frame", nil, panel, PLANTILLA)
    t.titulo = GL.Texto(t, "GameFontNormalSmall")
    t.titulo:SetPoint("TOPLEFT", t, "TOPLEFT", 10, -7)
    t.plegar = GL.CrearBoton(t, "–", function()
      local d = N.Datos(); if d then d.oroPlegado = not d.oroPlegado end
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
  t.titulo:SetText(C.AMARILLO .. L"NIVEL 60 · ORO, CUENTA Y COLECCIÓN" .. C.FIN)
  local d = N.Datos() or {}
  t.plegar.texto:SetText(d.oroPlegado and "+" or "–")
  for _, f in ipairs(t.filas) do f:Hide() end
  local h = 26
  if not d.oroPlegado then
    local ok, filas = pcall(M.Filas)
    if not ok then if GL.Fallo then GL.Fallo("N60 oro", filas) end; filas = {} end
    for i, x in ipairs(filas) do
      local f = Fila(i)
      f.etq:SetText(x.etiqueta or "")
      f.texto:SetText(x.texto or "")
      f.b1.accion = x.accion
      GL.Mostrar(f.b2, x.fijar ~= nil)
      if x.fijar then f.b2.accion = x.fijar; if GL.Ayuda then GL.Ayuda(f.b2, L"Fijar objetivo", x.ayuda2) end end
      local der = x.fijar and 96 or 48
      f.texto:ClearAllPoints()
      f.texto:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -15)
      f.texto:SetPoint("RIGHT", f, "RIGHT", -der, 0)
      local alto = 15 + math.max(12, GL.Alto(f.texto, x.texto or "", 12, ancho - 20 - der)) + 4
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
M.Tarjeta = Tarjeta
M.TarjetaFrame = function() return t end
do   -- la última de las tarjetas de nivel 60
  local pos
  for i, f in ipairs(GL.tarjetasGuia) do
    for _, m in ipairs({ N.Reputacion, N.Profesiones, N.Mazmorras, N.Personaje, N.Ventanas }) do
      if m and f == m.Tarjeta then pos = math.max(pos or 0, i + 1) end
    end
  end
  table.insert(GL.tarjetasGuia, pos or (#GL.tarjetasGuia + 1), Tarjeta)
end

-- oro y bolsas: refresco como mucho una vez cada 2 s con la Guía abierta
local ev = CreateFrame("Frame")
for _, e in ipairs({ "PLAYER_MONEY", "BAG_UPDATE_DELAYED", "NEW_MOUNT_ADDED", "COMPANION_LEARNED", "NEW_PET_ADDED", "PET_JOURNAL_LIST_UPDATE", "PET_JOURNAL_PET_DELETED", "COMPANION_UPDATE", "NEW_TOY_ADDED", "TOYS_UPDATED", "SPELLS_CHANGED" }) do
  if GL.EventoOpcional then GL.EventoOpcional(ev, e) else pcall(ev.RegisterEvent, ev, e) end
end
local espera = false
ev:SetScript("OnEvent", function()
  if espera or not N.Activo() then return end
  espera = true
  local function Hacer() espera = false; if N.Activo() and GL.Refrescar and GL.frame and GL.frame:IsShown() and GuiaAventureroDB and GuiaAventureroDB.modo == "guia" then pcall(GL.Refrescar) end end
  if C_Timer and C_Timer.After then C_Timer.After(2, Hacer) else Hacer() end
end)
