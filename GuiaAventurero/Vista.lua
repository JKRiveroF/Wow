-- Vista.lua (9.1): vista previa de una sección sin mover tu progreso. Se abre con < y > en la pestaña Guía
-- (con Mayús siguen cambiando de sección como antes) o con /ga vista [número].
-- Enseña la zona y los niveles, las zonas por las que pasa, cuántos pasos tiene y el tiempo que llevan (lo que
-- tardaste o tardó otro personaje de la cuenta con esta ruta; si no, una media), los pasos con vuelos, las
-- mazmorras de esos niveles y los primeros pasos. «Ir a esta sección» sí te mueve (como antes < y >).
-- Creado por JKRiveroF.

local _, GL = ...
if type(GL) ~= "table" or not GL.colores then return end
local L = GL.L
local C = GL.colores
local PLANTILLA = BackdropTemplateMixin and "BackdropTemplate" or nil
local MIN_PASO = 240   -- 4 min por paso si no hay ningún tiempo guardado

local function DB() return GuiaAventureroDB or {} end
local function Limpio(t) return (tostring(t or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("%[(.-)%]", "«%1»"):gsub("<(.-)>", "%1")) end
local function Duracion(seg)
  local m = math.floor(seg / 60 + 0.5)
  if m < 60 then return m .. L" min" end
  return math.floor(m / 60) .. " h " .. (m % 60) .. L" min"
end

local function Tiempos()
  return GL.TiemposCuentaRuta and GL.TiemposCuentaRuta() or {}
end

local function Datos(n)
  local R = GL.RUTA
  local s = R and R.secciones[n]
  if not s then return nil end
  local d = { n = n, s = s, zonas = {}, vuelos = {}, mazmorras = {}, pasos = #GL.PasosDeSeccion(n) }
  d.zonas = GL.ZonasTramo(n)
  for _, i in ipairs(GL.PasosDeSeccion(n)) do
    local p = s.pasos[i]
    local t = string.lower(Limpio(p.t))
    if t:find("vuelo", 1, true) then table.insert(d.vuelos, (p.wp and p.wp[1] and p.wp[1].z) or "?") end
  end
  -- tiempo: lo guardado de cada paso; los que faltan, con la media de lo guardado o 4 min
  local g, suma, n2, conocido = Tiempos(), 0, 0, 0
  for _, v in pairs(g) do if type(v) == "table" and type(v.t) == "number" then suma, n2 = suma + v.t, n2 + 1 end end
  local media = n2 >= 3 and suma / n2 or MIN_PASO
  local total = 0
  for _, i in ipairs(GL.PasosDeSeccion(n)) do
    local v = g[n .. ":" .. i]
    if type(v) == "table" and type(v.t) == "number" then total = total + v.t; conocido = conocido + 1 else total = total + media end
  end
  d.tiempo, d.conocido, d.estimado = total, conocido, n2 < 3
  -- 9.2: a tu ritmo (Tiempos.lua), y lo que tardó la cuenta sin corregir para compararlo
  if GL.EstimarSeccion then
    local ok, t2, c2 = pcall(GL.EstimarSeccion, n, 1)
    if ok and type(t2) == "number" then
      d.tiempo, d.conocido = t2, c2
      d.estimado = (c2 == 0 and n2 < 3)
      d.cuenta = (n2 >= 3) and total or nil
      local f = GL.TuRitmoPasos and select(1, GL.TuRitmoPasos())
      d.factor = (type(f) == "number" and f ~= 1) and f or nil
    end
  end
  if GL.DatosMazmorras then
    local ok, lista = pcall(GL.DatosMazmorras)
    if ok and type(lista) == "table" then
      for _, m in ipairs(lista) do
        if type(m.min) == "number" and type(m.max) == "number" and m.min <= (s.max or 60) and m.max >= (s.min or 1) then table.insert(d.mazmorras, m.n) end
      end
    end
  end
  return d
end
GL.DatosSeccion = Datos

-- 10.2.4: la ventana se pinta con las piezas comunes (Vista103.lua). Los pasos salen todos, cada uno con el dibujo de lo que
-- es (coger, hacer, entregar, vuelo...), y debajo de la ficha lo que trae la sección de un vistazo.
local ven, vista, actual = nil, nil, nil
local function I(n) return "Interface\\Icons\\" .. n end
local function Total() return GL.NumSecciones and GL.NumSecciones() or 0 end
local function Ir(delta)
  actual = math.max(1, math.min((actual or 1) + delta, Total()))
  vista.s.px = {}
end
-- La primera frase del paso; si acaba en dos puntos no dice nada, así que sigue con lo que viene detrás
local function Corto(t)
  local uno = t:match("^(.-[%.;])%s") or t
  if #uno > 170 then uno = uno:match("^(.-:)%s") or uno end
  return uno
end
local function Cuerpo(_, c)
  local V, T = GL.V103, GL.V103.T
  local d = Datos(actual)
  if not d then c:Parrafo(L"No hay nada que mostrar."); return end
  local mia = select(2, GL.TramoActual())
  local ritmo = d.estimado and T("Calculado: 4 minutos por paso.", "Estimate: 4 minutes per step.") or T("A tu ritmo.", "At your pace.")
  if not d.estimado and d.cuenta and d.factor then
    ritmo = T("La cuenta tarda ", "Your account takes ") .. Duracion(d.cuenta) .. " · " .. (d.factor < 1 and T("vas más rápido", "you are faster") or T("vas más lento", "you are slower"))
  end
  c:Fila({ icono = I("INV_Misc_PocketWatch_01"), ladoIcono = 26, nombre = L"unos " .. Duracion(d.tiempo), detalle = C.GRIS .. ritmo .. C.FIN, dato = C.AMARILLO .. d.pasos .. L" pasos" .. C.FIN })
  if #d.vuelos > 0 then
    c:Fila({ icono = I("Ability_Mount_Wyvern_01"), ladoIcono = 26, nombre = T("Vuelos", "Flights"), detalle = C.GRIS .. table.concat(d.vuelos, " · ") .. C.FIN, dato = tostring(#d.vuelos),
      ayudaTexto = table.concat(d.vuelos, "\n") })
  end
  if #d.mazmorras > 0 then
    c:Fila({ icono = I("INV_Misc_Key_03"), ladoIcono = 26, nombre = T("Mazmorras de estos niveles", "Dungeons for these levels"), detalle = C.GRIS .. table.concat(d.mazmorras, " · ") .. C.FIN, dato = tostring(#d.mazmorras),
      ayudaTexto = table.concat(d.mazmorras, "\n"), alPulsar = GL.AbrirModo and function() GL.AbrirModo("mazmorras") end or nil })
  end
  local pasos = GL.PasosDeSeccion(actual)   -- en el orden en que se visitan
  c:Grupo(T("Pasos", "Steps"), tostring(#pasos), nil, nil, nil, nil, I("INV_Misc_Note_01"))
  for k, i in ipairs(pasos) do
    local p = d.s.pasos[i]
    local t = Limpio(p.t)
    local _, tipo = GL.TipoPaso(p)
    local aqui = actual == mia and i == DB().paso
    c:Fila({ icono = tipo and tipo.icono, ladoIcono = 20, nombre = C.GRIS .. k .. "  " .. C.FIN .. Corto(t), activa = aqui, dato = aqui and (C.VERDE .. T("aquí", "here") .. C.FIN) or nil,
      ayudaTitulo = tipo and tipo.n or nil, ayudaTexto = t })
  end
end
local function Crear()
  ven = CreateFrame("Frame", "GuiaAventureroVistaPrevia", UIParent, PLANTILLA)
  ven:SetSize(400, 480)
  ven:SetPoint("CENTER", UIParent, "CENTER", -260, 20)
  ven:SetFrameStrata("DIALOG")
  ven:SetMovable(true); ven:EnableMouse(true); ven:SetClampedToScreen(true)
  ven:RegisterForDrag("LeftButton")
  ven:SetScript("OnDragStart", function(self) self:StartMoving() end)
  ven:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
  GL.PorTema(function() GL.Caja(ven, GL.COLOR.fondo, GL.COLOR.borde) end)
  if GL.Sombra then GL.Sombra(ven) end
  if UISpecialFrames then GL.RegistrarCierreEscapeR13("GuiaAventureroVistaPrevia") end
  ven.titulo = GL.Texto(ven, "GameFontNormal")
  ven.cerrar = GL.CrearBoton(ven, "X", function() ven:Hide() end, nil, 20, "cerrar")
  ven.cerrar:SetWidth(20); ven.cerrar:SetPoint("TOPRIGHT", ven, "TOPRIGHT", -7, -7)
  local T = GL.V103.T
  GL.Cabecera103(ven, { icono = I("INV_Misc_Spyglass_03"), titulo = ven.titulo, alto = 34 })
  ven.titulo:SetText(T("Ver una sección", "Look at a section"))
  local p = CreateFrame("Frame", nil, ven)
  p:SetPoint("TOPLEFT", ven, "TOPLEFT", 8, -40); p:SetPoint("BOTTOMRIGHT", ven, "BOTTOMRIGHT", -8, 10)
  vista = GL.CrearVista103(p, {
    ficha = function()
      local s = GL.RUTA.secciones[actual]
      local mia = select(2, GL.TramoActual())
      local h, t
      if GL.HechosSeccionItinerario then h, t = GL.HechosSeccionItinerario(actual) end
      if not h and GL.HechosSeccion103 then h, t = GL.HechosSeccion103(actual) end
      return { lado = 50, icono = I(actual == mia and "INV_Misc_Map_01" or "INV_Misc_Map02"), titulo = GL.TituloTramo(s),
        info = C.GRIS .. T("Sección ", "Section ") .. actual .. T(" de ", " of ") .. Total() .. C.FIN .. (actual == mia and ("  " .. C.VERDE .. T("estás aquí", "you are here") .. C.FIN) or ""),
        gris = table.concat(GL.ZonasTramo(actual), " · "), ayudaTexto = table.concat(GL.ZonasTramo(actual), "\n"), barra = h and t and t > 0 and { h, t } or nil }
    end,
    cuerpo = Cuerpo,
    pie = function()
      local mia = select(2, GL.TramoActual())
      return { { "<", function() Ir(-1) end, L"Sección anterior", actual <= 1, 34 },
        { T("Ir a esta sección", "Go to this section"), function() if GL.IrAPaso then GL.IrAPaso(actual, 1, 1) end; ven:Hide() end, L"Mueve tu progreso al primer paso de esta sección.", actual == mia },
        { ">", function() Ir(1) end, L"Sección siguiente", actual >= Total(), 34 } }
    end })
  vista.modo = "vista previa"
end

GL.VistaPrevia = function(n)
  if not GL.RUTA or Total() == 0 then return end
  if not ven then Crear() end
  actual = math.max(1, math.min(tonumber(n) or select(2, GL.TramoActual()) or 1, Total()))
  vista.s.px = {}
  ven:Show()
  vista.Refrescar()
end
GL._vistaPrevia = function() return ven, vista, actual end   -- pruebas

GL.comandos = GL.comandos or {}
GL.comandos["vista"] = function(orden) GL.VistaPrevia(tonumber(orden)) end

GL._vista = { Datos = Datos, Pintar = function() Pintar() end, Actual = function() return actual end }
