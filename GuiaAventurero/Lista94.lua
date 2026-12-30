-- Lista94.lua (9.4): lista con filas de texto y un botón por fila (Llévame, Elegir...), con pestañas y rueda del
-- ratón. La usan Misiones de clase, Bandas, Vuelos por descubrir, Dónde ganar oro y Especialización.
-- GL.CrearLista(padre) pone la lista en un marco; GL.VentanaLista(clave, titulo) la pone en una ventana propia.
-- Cada fila: { texto = "...", detalle = "...", boton = "Llévame", accion = function() end, destino = {m, x, y, n},
-- hecha = true, titulo = true, boton2 = "Mapa", accion2 = function(d) end }. Creado por JKRiveroF.
local _, GL = ...
if type(GL) ~= "table" or not GL.colores then return end
local L = GL.L
local C = GL.colores
local PLANTILLA = BackdropTemplateMixin and "BackdropTemplate" or nil

-- Datos94.lua y DatosBandas94.lua: nombres y textos en inglés si la guía o el cliente lo están (Idioma.lua)
table.insert(GL.alIniciar, 1, function()
  if not (GL.TraducirDatos and GL.D94) then return end
  for _, b in ipairs(GL.D94.bandas or {}) do b.clave = b.clave or b.n end   -- la clave de sus jefes sigue en español
  GL.TraducirDatos(GL.D94)
end)

-- 10.2.4: las filas de antes, pintadas con las piezas comunes (Vista103.lua). «Llévame», «Siguiente» y «Entrada» son
-- ahora la flecha; los demás botones conservan su texto. Una fila de título sin detalle ni botones es un grupo.
local FLECHAS = { ["Llévame"] = true, ["Siguiente"] = true, ["Entrada"] = true, [L"Llévame"] = true, [L"Siguiente"] = true, [L"Entrada"] = true }
function GL.PintarFilas94(c, datos)
  local V = GL.V103
  for _, d in ipairs(datos) do
    local texto, detalle = d.texto or "", d.detalle
    local pulsable = d.alPulsar or d.destino
    if d.titulo and not d.destino and not d.accion and not d.boton2 and not d.icono and not (detalle and detalle ~= "") then
      c:Grupo((texto:gsub("^%[[%+%-]%] ", "")), d.dato or (texto:find("^%[%-%]") and "–") or (texto:find("^%[%+%]") and "+") or nil,
        d.alPulsar and function() d.alPulsar(d) end or nil, d.ayudaTitulo, d.ayudaTexto)
    else
      local signo = texto:match("^%[([%+%-])%] ")
      texto = texto:gsub("^%[[%+%-]%] ", "")
      local etiqueta = d.boton
      local flecha = etiqueta == nil or FLECHAS[etiqueta]
      c:Fila({ nombre = (d.titulo and C.AMARILLO or "") .. texto .. (d.titulo and C.FIN or ""), detalle = detalle,
        dato = d.dato or (signo and (C.GRIS .. (signo == "+" and "+" or "–") .. C.FIN)) or nil, barra = d.barra,
        icono = d.icono, gris = d.gris, borde = d.borde, sello = d.hecha and "hecho" or d.sello, objeto = d.objeto, hechizo = d.hechizo,
        destino = d.destino, accion = d.accion and function() d.accion(d) end or nil, etiqueta = (d.accion or d.destino) and not flecha and etiqueta or nil,
        ayudaBoton = (d.accion and etiqueta) or nil, etiqueta2 = d.boton2, accion2 = d.boton2 and d.accion2 and function() d.accion2(d) end or nil,
        activa = d.activa, sangria = d.sangria, ayudaTitulo = d.ayudaTitulo or V.Limpio(texto), ayudaTexto = d.ayudaTexto,
        alPulsar = pulsable and function() if d.alPulsar then d.alPulsar(d) else V.Viajar(d.destino) end end or nil })
    end
  end
end

function GL.CrearLista(padre, arriba)
  local lista = CreateFrame("Frame", nil, padre)
  lista:SetPoint("TOPLEFT", padre, "TOPLEFT", 0, -(arriba or 0))
  lista:SetPoint("BOTTOMRIGHT", padre, "BOTTOMRIGHT", 0, 0)
  lista.datos, lista.desde = {}, 0   -- desde: píxeles bajados
  local c = GL.CrearCuerpo103(lista)
  lista.c = c
  c.pozos.fila = c.pozos.fila or {}
  lista.filas = c.pozos.fila
  c.visor:SetAllPoints(lista)
  c.alMover = function(px) lista.desde = px end
  function lista:Pintar()
    local w, alto = math.floor(self:GetWidth() or 0), math.floor(self:GetHeight() or 0)
    if w < 80 or alto < 40 then return end
    c.repintar = function() if self.alRepintar then self.alRepintar() else self:Pintar() end end
    c:Empezar(w, alto, self.desde or 0)
    if self.cabecera and self.cabecera ~= "" then c:Parrafo(self.cabecera, 4) end
    if #self.datos == 0 then c:Parrafo(C.GRIS .. (self.vacio or L"No hay nada que mostrar.") .. C.FIN, 4)
    else GL.PintarFilas94(c, self.datos) end
    c:Terminar()
    self.desde = c.px
  end

  -- 9.8.3 (Quini: la lista de Clase volvía arriba cada poco): el refresco periódico arma una tabla nueva cada vez y
  -- eso ponía el desplazamiento a 0. Ahora solo se vuelve arriba si cambia la lista de verdad: otra clave (si quien
  -- llama la da) o otra cabecera (sin contar los números, que cambian solos). Pintar ya recorta lo que no cabe.
  function lista:Poner(datos, cabecera, vacio, clave)
    local firma = clave ~= nil and ("c:" .. tostring(clave)) or ("t:" .. string.gsub(tostring(cabecera or ""), "%d", ""))
    if firma ~= self.firma then self.desde = 0 end
    self.firma = firma
    self.datos, self.cabecera, self.vacio = datos or {}, cabecera, vacio
    self:Pintar()
  end
  lista:SetScript("OnSizeChanged", function(self) self:Pintar() end)
  return lista
end

-- Pestañas encima de una lista: { { "id", "Etiqueta" }, ... }; al pulsar, alElegir(id).
function GL.CrearPestanas94(padre, lista, alElegir, ancho)
  local botones = {}
  for i, p in ipairs(lista) do
    local b = GL.CrearBoton(padre, p[2], function() alElegir(p[1]) end, nil, 20, "pestana")
    b:SetWidth(ancho or 110)
    b.clave = p[1]
    b.texto:SetJustifyH("CENTER")
    if i == 1 then b:SetPoint("TOPLEFT", padre, "TOPLEFT", 0, 0) else b:SetPoint("LEFT", botones[i - 1], "RIGHT", 4, 0) end
    botones[i] = b
  end
  -- 9.7.4: cada pestaña mide al menos su texto, y si juntas no caben en el ancho del marco se lo reparten
  -- (antes medían siempre 110: «Profesiones» de Oro se salía y «Equipo antes de banda» no cabía)
  local function Colocar(w)
    w = tonumber(w) or 0
    if w < 60 then w = (padre.GetWidth and tonumber(padre:GetWidth())) or 0 end
    local n = #botones
    if n == 0 then return end
    local anchos, suma = {}, 0
    for i, b in ipairs(botones) do
      local tw = b.texto and b.texto.GetStringWidth and tonumber(b.texto:GetStringWidth()) or 0
      anchos[i] = math.max(ancho or 110, math.ceil(tw) + 20); suma = suma + anchos[i]
    end
    local libre = w - 4 * (n - 1)
    if w >= 60 and suma > libre then
      local extra, textos = 0, 0
      for i, b in ipairs(botones) do
        local tw = b.texto and b.texto.GetStringWidth and tonumber(b.texto:GetStringWidth()) or 0
        anchos[i] = math.ceil(tw) + 12; textos = textos + anchos[i]
      end
      if textos > libre or textos == n * 12 then
        for i = 1, n do anchos[i] = libre / n end
      else
        extra = (libre - textos) / n
        for i = 1, n do anchos[i] = anchos[i] + extra end
      end
    end
    -- la primera se queda donde la puso quien creó las pestañas (Mazmorras las lleva a la derecha)
    for i, b in ipairs(botones) do
      b:SetWidth(math.floor(anchos[i]))
      if i > 1 then b:ClearAllPoints(); b:SetPoint("LEFT", botones[i - 1], "RIGHT", 4, 0) end
    end
  end
  botones.Colocar = Colocar
  if padre.HookScript then
    padre:HookScript("OnSizeChanged", function(self, w) Colocar(w) end)
    padre:HookScript("OnShow", function(self) Colocar() end)
  end
  Colocar()
  botones.Marcar = function(id) Colocar(); for _, b in ipairs(botones) do b:SetActivo(b.clave == id) end end
  return botones
end

-- Ventana propia (se puede mover y cerrar con Esc). v.lista es la lista; v.titulo, el título.
local ventanas = {}
local ICONOS_VENTANA = { rangos = "Ability_Hunter_BeastTaming", vuelos = "Ability_Mount_Wyvern_01", especializacion = "Ability_Marksmanship" }
function GL.VentanaLista(clave, titulo, ancho, alto)
  local v = ventanas[clave]
  if v then v.titulo:SetText(titulo or ""); return v end
  v = CreateFrame("Frame", "GuiaAventurero94" .. clave, UIParent, PLANTILLA)
  v:SetWidth(ancho or 420); v:SetHeight((alto or 380) + 14)
  v:SetPoint("CENTER", UIParent, "CENTER", 0, 40)
  v:SetFrameStrata("DIALOG")
  v:SetMovable(true); v:EnableMouse(true); v:RegisterForDrag("LeftButton")
  v:SetScript("OnDragStart", v.StartMoving); v:SetScript("OnDragStop", v.StopMovingOrSizing)
  if v.SetClampedToScreen then v:SetClampedToScreen(true) end
  GL.PorTema(function() GL.Caja(v, GL.COLOR.fondo, GL.COLOR.borde) end)
  v.titulo = GL.Texto(v, "GameFontNormal")
  v.titulo:SetPoint("TOPLEFT", v, "TOPLEFT", 12, -10)
  v.titulo:SetPoint("RIGHT", v, "RIGHT", -34, 0)
  v.titulo:SetText(titulo or "")
  GL.Cabecera103(v, { icono = "Interface\\Icons\\" .. (ICONOS_VENTANA[clave] or "INV_Misc_Note_01"), titulo = v.titulo })   -- 10.2.4
  local cerrar = GL.CrearBoton(v, "X", function() v:Hide() end, nil, 20, "cerrar")
  cerrar:SetWidth(22)
  cerrar.texto:SetJustifyH("CENTER")
  cerrar:SetPoint("TOPRIGHT", v, "TOPRIGHT", -6, -6)
  v.arriba = CreateFrame("Frame", nil, v)   -- pestañas
  v.arriba:SetPoint("TOPLEFT", v, "TOPLEFT", 12, -46)
  v.arriba:SetPoint("TOPRIGHT", v, "TOPRIGHT", -12, -46)
  v.arriba:SetHeight(22)
  v.cuerpo = CreateFrame("Frame", nil, v)
  v.cuerpo:SetPoint("TOPLEFT", v, "TOPLEFT", 12, -46)
  v.cuerpo:SetPoint("BOTTOMRIGHT", v, "BOTTOMRIGHT", -12, 10)
  v.lista = GL.CrearLista(v.cuerpo)
  v.ConPestanas = function(self, si)   -- con pestañas, la lista baja
    self.cuerpo:ClearAllPoints()
    self.cuerpo:SetPoint("TOPLEFT", self, "TOPLEFT", 12, si and -73 or -46)
    self.cuerpo:SetPoint("BOTTOMRIGHT", self, "BOTTOMRIGHT", -12, 10)
  end
  if UISpecialFrames then GL.RegistrarCierreEscapeR13(v:GetName()) end
  v:Hide()
  ventanas[clave] = v
  return v
end
