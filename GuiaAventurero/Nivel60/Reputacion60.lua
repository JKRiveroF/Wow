-- Nivel60/Reputacion60.lua (10.1.0 · F05): reputaciones al nivel 60, en una tarjeta de la Guía (modo contenido final).
-- Solo lee lo que da el cliente y las fichas que la guía ya tiene con su fuente:
--   · Rango y puntos: GL.LeerReputaciones977 (el mismo lector que la pestaña Reputación). Los puntos que faltan salen
--     del tope del rango que da el propio juego, sin umbrales supuestos; sin datos, «sin datos», no «0».
--   · Cómo subirla y recompensas: GL.DatosReputacion (fichas de Reputacion.lua, con «confirmado» y «pendiente»).
--     Lo que la ficha no confirma se señala; una facción sin ficha dice «sin ficha en la guía».
--   · Facciones de la facción contraria (ficha con lado distinto del tuyo) se apartan; no se proponen.
-- Cada fila abre la ficha que ya existe (GL.AbrirFaccion) y se puede fijar el rango siguiente como objetivo.
-- No toca la ruta ni el motor. Creado por JKRiveroF.

local _, GL = ...
if type(GL) ~= "table" or not GL.N60 or not GL.N60.Obj then return end
local L = GL.L
local C = GL.colores
local N, O = GL.N60, GL.N60.Obj
local R = {}
N.Reputacion = R
local PLANTILLA = BackdropTemplateMixin and "BackdropTemplate" or nil
local GRIS = "|cff8a8d99"
local NARANJA = "|cffff9f40"
local MAX_FILAS = 6

local function Seguro(fn, ...)
  if type(fn) ~= "function" then return nil end
  local ok, a, b, c = pcall(fn, ...)
  if ok then return a, b, c end
end
local function Publico(v) return not (issecretvalue and issecretvalue(v)) end
local function Num(v) return Publico(v) and type(v) == "number" and v == v and math.abs(v) < math.huge end
local function Miles(n) return GL.FormatoMiles and GL.FormatoMiles(n) or tostring(n) end
local function Rango(r) return O.Rango and O.Rango(r) or tostring(r) end

local function Lado()
  local f = UnitFactionGroup and Seguro(UnitFactionGroup, "player")
  return f == "Alliance" and "A" or f == "Horde" and "H" or nil
end

-- Progreso dentro del rango, con los topes que da el juego: actual, total, falta (nil si no los da)
local function Puntos(f)
  if not (Num(f.min) and Num(f.max) and Num(f.valor)) or f.max < f.min or f.valor < f.min or f.valor > f.max then return nil end
  local total, actual = f.max - f.min, f.valor - f.min
  if total <= 0 then return nil end
  return actual, total, f.max - f.valor
end
R.Puntos = Puntos

-- Alpha 8 (A04-029): puntos hasta Exaltado, solo si el propio cliente da los límites estándar de ese rango
-- (0, 3000, 9000, 21000, 42000). Una facción con otros límites (especial o datos raros) no se proyecta.
local ESTANDAR = { [4] = { 0, 3000 }, [5] = { 3000, 9000 }, [6] = { 9000, 21000 }, [7] = { 21000, 42000 } }
local function HastaExaltado(f)
  local u = Num(f.rango) and ESTANDAR[f.rango]
  if not u or not Puntos(f) or f.min ~= u[1] or f.max ~= u[2] then return nil end
  return 42000 - f.valor
end
R.HastaExaltado = HastaExaltado

-- { estado = "ok"|"desconocido", lista = { entradas sin exaltado, ordenadas }, exaltadas = n, total = n }
function R.Lista()
  if type(GL.LeerReputaciones977) ~= "function" then return { estado = "desconocido", lista = {}, exaltadas = 0, total = 0 } end
  local lista, ok, completa = Seguro(GL.LeerReputaciones977)
  if type(lista) ~= "table" or (ok == false and #lista == 0) then return { estado = "desconocido", lista = {}, exaltadas = 0, total = 0 } end
  local fichas = GL.DatosReputacion and Seguro(GL.DatosReputacion) or nil
  if type(fichas) ~= "table" then fichas = {} end
  local r = { estado = (ok == false or completa == false) and "parcial" or "ok", lista = {}, exaltadas = 0, total = 0, contrarias = 0 }
  local lado = Lado()
  if not lado then r.estado = "parcial" end
  for _, f in ipairs(lista) do
    if type(f) == "table" and Num(f.rango) and f.rango % 1 == 0 and f.rango >= 1 and f.rango <= 8 then
      local ficha = f.id and fichas[f.id] or nil
      if ficha and (ficha.lado == "A" or ficha.lado == "H") and ficha.lado ~= lado then
        if lado then r.contrarias = r.contrarias + 1 end
      else
        r.total = r.total + 1
        if f.rango >= 8 then
          r.exaltadas = r.exaltadas + 1
        else
          local actual, total, falta = Puntos(f)
          table.insert(r.lista, { f = f, id = f.id, nombre = f.nombre, rango = f.rango, ficha = ficha,
            actual = actual, totalRango = total, falta = falta, frac = actual and (actual / total) or nil,
            hastaExaltado = HastaExaltado(f) })
        end
      end
    else
      r.estado = "parcial"
    end
  end
  -- primero las que tienen ficha en la guía, luego las más cerca del rango siguiente
  table.sort(r.lista, function(a, b)
    local fa, fb = a.ficha and not a.ficha.pendiente and 1 or 0, b.ficha and not b.ficha.pendiente and 1 or 0
    if fa ~= fb then return fa > fb end
    local pa, pb = a.frac or -1, b.frac or -1
    if pa ~= pb then return pa > pb end
    return tostring(a.nombre) < tostring(b.nombre)
  end)
  return r
end

function R.Detalle(e)
  local partes = {}
  if e.falta then
    table.insert(partes, C.AMARILLO .. Miles(e.falta) .. L" puntos para " .. Rango(e.rango + 1) .. C.FIN)
    if e.hastaExaltado and e.rango < 7 then table.insert(partes, GRIS .. Miles(e.hastaExaltado) .. L" hasta " .. Rango(8) .. "|r") end
    -- Alpha 12 (A04): entregas que permite tu material (solo con la entrega en el diario y las bolsas legibles)
    local okP, pl = pcall(function() return N.PlanRep and N.PlanRep.Plan(e, 8) end)
    if okP and type(pl) == "table" and pl.plan and pl.plan.posibles ~= nil and pl.plan.necesarias > 0 then
      table.insert(partes, GRIS .. string.format(L"material para %s de %s entregas", Miles(pl.plan.posibles), Miles(pl.plan.necesarias)) .. "|r")
    end
  else
    table.insert(partes, GRIS .. L"Puntos sin datos del juego" .. "|r")
  end
  local ficha = e.ficha
  if not ficha then
    table.insert(partes, GRIS .. L"sin ficha en la guía" .. "|r")
  elseif ficha.pendiente then
    table.insert(partes, NARANJA .. L"ficha pendiente de confirmar" .. "|r")
  else
    local rec = type(ficha.recompensas) == "table" and ficha.recompensas[1]
    if type(rec) == "string" and rec ~= "" then table.insert(partes, GRIS .. L"Recompensas: " .. rec .. "|r") end
    if not ficha.confirmado then table.insert(partes, NARANJA .. L"datos sin confirmar en Forever" .. "|r") end
  end
  return table.concat(partes, GRIS .. " · |r")
end

-- Entregas repetibles: estimación a reputación base, no acredita desbloqueo ni cuenta misiones completadas.
local ENTREGAS = {
  [72] = { q=7796, lado="A" }, [47] = { q=7806, lado="A" },
  [54] = { q=7812, lado="A" }, [69] = { q=7801, lado="A" },
  [76] = { q=7832, lado="H" }, [530] = { q=7837, lado="H" },
  [81] = { q=7825, lado="H" }, [68] = { q=7819, lado="H" },
  [2758] = { q=93459, cantidad=5, rep=200, objeto=258771 },
}
function R.EstimarEntrega(e)
  if type(e) ~= "table" or not Num(e.id) or not Num(e.rango) or e.rango % 1 ~= 0 or e.rango < 4 or e.rango >= 8
    or not Num(e.falta) or e.falta < 0 or e.falta > 1000000 then return nil end
  local d = ENTREGAS[e.id]
  if not d or (d.lado and d.lado ~= Lado()) then return nil end
  local rep, cantidad = d.rep or 50, d.cantidad or 20
  local entregas = math.ceil(e.falta / rep)
  return { q=d.q, objeto=d.objeto or 14047, rep=rep, cantidad=cantidad, entregas=entregas, materiales=entregas*cantidad }
end

-- Alpha 12 (A04): la entrega como método del planificador. Disponible solo si la misión está en tu diario.
function R.Metodo(e)
  if type(e) ~= "table" or not Num(e.id) then return nil end
  local d = ENTREGAS[e.id]
  if not d or (d.lado and d.lado ~= Lado()) then return nil end
  local enDiario = GL.MisionEnDiario and Seguro(GL.MisionEnDiario, d.q)
  return { ganancia = d.rep or 50, disponible = enDiario == true or nil, periodicidad = "repetible", q = d.q,
    costes = { [d.objeto or 14047] = d.cantidad or 20 } }
end

local Ayuda
function R.Ayuda(e) return Ayuda(e) end
Ayuda = function(e)
  local l = {}
  local ficha = e.ficha
  if ficha and type(ficha.subir) == "table" and #ficha.subir > 0 then
    table.insert(l, L"Cómo subirla:")
    for i, s in ipairs(ficha.subir) do if i <= 4 and type(s) == "string" then table.insert(l, "· " .. s) end end
  end
  if ficha and type(ficha.recompensas) == "table" and #ficha.recompensas > 0 then
    table.insert(l, L"Recompensas:")
    for i, s in ipairs(ficha.recompensas) do if i <= 4 and type(s) == "string" then table.insert(l, "· " .. s) end end
  end
  local est = R.EstimarEntrega(e)
  if est and est.entregas > 0 then
    local material = est.objeto == 14047 and L"Paño rúnico" or L"Orejas de cultista Al’Aketh"
    table.insert(l, L"Estimación al siguiente rango: " .. Miles(est.entregas) .. L" entregas; " .. Miles(est.materiales) .. " × " .. material)
    table.insert(l, L"Reputación base; requiere desbloquear la misión. No incluye bonificaciones.")
  end
  -- Alpha 12 (A04): plan hasta Exaltado con un único método
  local okP, pl = pcall(function() return N.PlanRep and N.PlanRep.Plan(e, 8) end)
  if okP and type(pl) == "table" and pl.deficit and pl.deficit > 0 then
    if pl.plan then
      local p = pl.plan
      local t = L"Hasta Exaltado: " .. Miles(p.necesarias) .. L" entregas"
      if p.posibles ~= nil then t = t .. L"; con lo que llevas en las bolsas, " .. Miles(p.posibles) .. (p.restante > 0 and (L" (faltarían " .. Miles(p.restante) .. L" puntos)") or "") end
      table.insert(l, t)
    elseif pl.estado == "metodo_desconocido_o_no_disponible" then
      table.insert(l, L"Plan hasta Exaltado: la entrega no está en tu diario; disponibilidad sin confirmar.")
    end
  end
  if #l == 0 then table.insert(l, L"La guía no tiene ficha de esta facción.") end
  return table.concat(l, "\n")
end

------------------------------------------------------------------------
-- Tarjeta «NIVEL 60 · REPUTACIONES»
------------------------------------------------------------------------
local t
local function Abrir(id)
  if GL.MostrarVentanaCompletaR10 then pcall(GL.MostrarVentanaCompletaR10) end
  if id and GL.AbrirFaccion then pcall(GL.AbrirFaccion, id) elseif GL.AbrirModo then pcall(GL.AbrirModo, "reputacion") end
end
local function Fila(i)
  local f = t.filas[i]
  if f then return f end
  f = CreateFrame("Frame", nil, t)
  f.nombre = GL.Texto(f, "GameFontHighlightSmall")
  f.nombre:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -2)
  if GL.UnaLinea then GL.UnaLinea(f.nombre) end
  f.barra = GL.CrearBarra(f, 0.25, 0.55, 0.95)
  f.barra:SetHeight(12)
  f.detalle = GL.Texto(f, "GameFontHighlightSmall")
  if f.detalle.SetJustifyH then f.detalle:SetJustifyH("LEFT") end
  f.ver = GL.CrearBoton(f, L"Ver", function(self) Abrir(self.id) end, nil, 18)
  f.ver:SetWidth(44)
  f.ver:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, -2)
  f.fijar = GL.CrearBoton(f, L"Fijar", function(self)
    if self.e then O.Anadir({ tipo = "reputacion", id = self.e.id, meta = self.e.rango + 1, nombre = self.e.nombre }, true) end
    if GL.Refrescar then pcall(GL.Refrescar) end
  end, nil, 18)
  f.fijar:SetWidth(44)
  f.fijar:SetPoint("RIGHT", f.ver, "LEFT", -4, 0)
  f.nombre:SetPoint("RIGHT", f.fijar, "LEFT", -6, 0)
  t.filas[i] = f
  return f
end

local function Tarjeta(panel, y, ancho)
  if t then t:Hide() end
  if not N.TarjetaVisible("reputaciones") then return 0 end
  if not t then
    t = CreateFrame("Frame", nil, panel, PLANTILLA)
    t.titulo = GL.Texto(t, "GameFontNormalSmall")
    t.titulo:SetPoint("TOPLEFT", t, "TOPLEFT", 10, -7)
    t.plegar = GL.CrearBoton(t, "–", function()
      local d = N.Datos(); if d then d.repPlegado = not d.repPlegado end
      if GL.Refrescar then pcall(GL.Refrescar) end
    end, nil, 18)
    t.plegar:SetWidth(22)
    t.plegar:SetPoint("TOPRIGHT", t, "TOPRIGHT", -4, -4)
    if GL.Ayuda then GL.Ayuda(t.plegar, L"Plegar", L"Deja solo la línea de arriba.") end
    t.resumen = GL.Texto(t, "GameFontDisableSmall")
    t.mas = GL.Texto(t, "GameFontDisableSmall")
    t.filas = {}
  end
  t:SetParent(panel)
  local a = GL.COLOR.acento
  GL.Caja(t, GL.COLOR.caja, { a[1], a[2], a[3], 0.35 })
  t.titulo:SetText(C.AMARILLO .. L"NIVEL 60 · REPUTACIONES" .. C.FIN)
  local d = N.Datos() or {}
  t.plegar.texto:SetText(d.repPlegado and "+" or "–")
  for _, f in ipairs(t.filas) do f:Hide() end
  t.resumen:Hide(); t.mas:Hide()
  local h = 26
  if not d.repPlegado then
    local ok, r = pcall(R.Lista)
    if not ok then if GL.Fallo then GL.Fallo("N60 reputacion", r) end; r = { estado = "desconocido", lista = {}, exaltadas = 0, total = 0 } end
    t.resumen:ClearAllPoints(); t.resumen:SetPoint("TOPLEFT", t, "TOPLEFT", 10, -h)
    t.resumen:SetPoint("RIGHT", t, "RIGHT", -10, 0)
    if r.estado == "desconocido" then
      t.resumen:SetText(L"El juego no da tus reputaciones ahora.")
    elseif r.estado == "parcial" then
      t.resumen:SetText(L"Reputaciones: lectura parcial; cifras incompletas.")
    elseif r.total == 0 then
      t.resumen:SetText(L"Aún no tienes reputaciones registradas.")
    else
      t.resumen:SetText(r.total .. L" facciones · " .. r.exaltadas .. L" en exaltado · " .. #r.lista .. L" por subir")
    end
    t.resumen:Show()
    h = h + 18
    for i = 1, math.min(#r.lista, MAX_FILAS) do
      local e = r.lista[i]
      local f = Fila(i)
      f.ver.id = e.id
      f.fijar.e = e
      GL.Mostrar(f.fijar, e.id ~= nil)
      if GL.Ayuda then
        GL.Ayuda(f.ver, tostring(e.nombre), Ayuda(e))
        GL.Ayuda(f.fijar, L"Fijar objetivo", L"Fija como objetivo: " .. tostring(e.nombre) .. ": " .. Rango(e.rango + 1))
      end
      f.nombre:SetText(tostring(e.nombre) .. GRIS .. "  ·  " .. Rango(e.rango) .. "|r")
      local yy = 17
      f.barra:ClearAllPoints()
      f.barra:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -yy)
      f.barra:SetPoint("RIGHT", f.fijar, "LEFT", -6, 0)
      if e.actual then
        f.barra:SetValue(e.frac or 0)
        f.barra:SetStatusBarColor(0.25, 0.55, 0.95, 0.95)
        f.barra.texto:SetText(Miles(e.actual) .. " / " .. Miles(e.totalRango))
      else
        f.barra:SetValue(0)
        f.barra:SetStatusBarColor(0.45, 0.45, 0.5, 0.95)
        f.barra.texto:SetText(L"sin datos")
      end
      yy = yy + 15
      local det = R.Detalle(e)
      f.detalle:ClearAllPoints()
      f.detalle:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -yy)
      f.detalle:SetPoint("RIGHT", f, "RIGHT", 0, 0)
      f.detalle:SetText(det)
      local alto = yy + math.max(12, GL.Alto(f.detalle, det, 12, ancho - 20)) + 6
      f:SetHeight(alto)
      f:ClearAllPoints()
      f:SetPoint("TOPLEFT", t, "TOPLEFT", 10, -h)
      f:SetPoint("TOPRIGHT", t, "TOPRIGHT", -10, -h)
      f:Show()
      h = h + alto
    end
    if #r.lista > MAX_FILAS then
      t.mas:ClearAllPoints(); t.mas:SetPoint("TOPLEFT", t, "TOPLEFT", 10, -h)
      t.mas:SetText("+" .. (#r.lista - MAX_FILAS) .. L" más en Reputación"); t.mas:Show()
      h = h + 16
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
R.Tarjeta = Tarjeta
R.TarjetaFrame = function() return t end
do   -- después de profesiones (o de la última tarjeta de nivel 60 que haya)
  local pos
  for i, f in ipairs(GL.tarjetasGuia) do
    for _, m in ipairs({ N.Profesiones, N.Mazmorras, N.Personaje, N.Ventanas }) do
      if m and f == m.Tarjeta then pos = math.max(pos or 0, i + 1) end
    end
  end
  table.insert(GL.tarjetasGuia, pos or (#GL.tarjetasGuia + 1), Tarjeta)
end

-- cambios de reputación: refresco como mucho una vez por segundo
local ev = CreateFrame("Frame")
for _, e in ipairs({ "UPDATE_FACTION" }) do
  if GL.EventoOpcional then GL.EventoOpcional(ev, e) else pcall(ev.RegisterEvent, ev, e) end
end
local espera = false
ev:SetScript("OnEvent", function()
  if espera or not N.Activo() then return end
  espera = true
  local function Hacer() espera = false; if N.Activo() and GL.Refrescar and GL.frame and GL.frame:IsShown() then pcall(GL.Refrescar) end end
  if C_Timer and C_Timer.After then C_Timer.After(1, Hacer) else Hacer() end
end)
