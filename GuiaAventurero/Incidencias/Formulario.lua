-- Incidencias/Formulario.lua (10.1.0 · rama «incidencias»): «Reportar incidencia» dentro de la Ayuda.
-- Sin ventanas nuevas ni atajos de teclado: el formulario se pinta dentro de la ventana de informes de siempre
-- (la de /ga informe, /ga depurar y /ga centro), que gana un botón «Reportar incidencia». También se abre con
-- /ga incidencia, que sale en /ga ayuda › Diagnóstico y en los comandos útiles.
--   Paso 1: tipo de incidencia y descripción.
--   Paso 2: pasos para reproducirlo, resultado esperado, resultado observado e información adicional.
--   Paso 3: misión y objeto afectados y datos técnicos (cada uno con su interruptor para excluirlo).
--   Paso 4: el informe en el cuadro de texto de la ventana, editable, en el formato del canal elegido.
-- Nada se calcula en segundo plano: los datos se leen al entrar en el paso 3 y al generar el informe.
-- Creado por JKRiveroF.

local _, GL = ...
if type(GL) ~= "table" or not GL.colores or not GL.Incidencias then return end
local I = GL.Incidencias
local L = GL.L
local C = GL.colores
local PLANTILLA = BackdropTemplateMixin and "BackdropTemplate" or nil
local GRIS, ROJO, TENUE = "|cff8a8d99", "|cffff7070", "|cff5f6270"
local ANCHO = 492             -- ancho útil de la ventana de informes (520 - 2 × 14)
local FILAS = 12              -- datos técnicos visibles a la vez en el paso 3
local ALTO_FILA = 19

local F = { pagina = 1, desde = 0 }
I.formulario = F

local function Ventana() return F.ventana end
local function Mensaje(t) if GL.Mensaje then GL.Mensaje(t) end end
local function Borrador() return I.Borrador() end
local function Categoria() local b = Borrador(); return b and b.categoria end

------------------------------------------------------------------------
-- Piezas
------------------------------------------------------------------------
local function Etiqueta(padre, texto, y, x)
  local t = GL.Texto(padre, "GameFontNormalSmall")
  t:SetPoint("TOPLEFT", padre, "TOPLEFT", x or 0, y)
  t:SetText(texto)
  return t
end

-- Cuadro de texto de varias líneas con su propio desplazamiento (sin OnUpdate: sigue al cursor al escribir)
local campos = {}
local function CampoTexto(padre, campo, y, alto)
  local caja = CreateFrame("Frame", nil, padre, PLANTILLA)
  caja:SetPoint("TOPLEFT", padre, "TOPLEFT", 0, y)
  caja:SetSize(ANCHO, alto)
  GL.Caja(caja, { 0, 0, 0, 0.5 }, GL.COLOR.botonBorde)
  local sf = CreateFrame("ScrollFrame", nil, caja)
  sf:SetPoint("TOPLEFT", caja, "TOPLEFT", 5, -4)
  sf:SetPoint("BOTTOMRIGHT", caja, "BOTTOMRIGHT", -5, 4)
  local e = CreateFrame("EditBox", nil, sf)
  e:SetMultiLine(true)
  e:SetAutoFocus(false)
  e:SetFontObject(ChatFontNormal or GameFontHighlightSmall)
  e:SetWidth(ANCHO - 10)
  e:SetHeight(alto - 8)
  e:SetMaxLetters(I.MAX_LETRAS)
  sf:SetScrollChild(e)
  e:SetScript("OnCursorChanged", function(_, _, cy, _, ch)
    local v, h = sf:GetVerticalScroll() or 0, sf:GetHeight() or alto
    cy = -(cy or 0); ch = ch or 14
    if cy < v then sf:SetVerticalScroll(cy) elseif cy + ch > v + h then sf:SetVerticalScroll(cy + ch - h) end
  end)
  e:SetScript("OnTextChanged", function(self, usuario) if usuario then I.Poner(campo, self:GetText()) end end)
  e:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
  e:SetScript("OnTabPressed", function(self)
    local orden = F.ordenTab or {}
    for i, x in ipairs(orden) do
      if x == self then local sig = orden[i % #orden + 1]; if sig and sig:IsVisible() then sig:SetFocus() end return end
    end
  end)
  sf:EnableMouseWheel(true)
  sf:SetScript("OnMouseWheel", function(self, d)
    local v = (self:GetVerticalScroll() or 0) - d * 28
    local m = self:GetVerticalScrollRange() or 0
    self:SetVerticalScroll(math.max(0, math.min(m, v)))
  end)
  caja:EnableMouse(true)
  caja:SetScript("OnMouseDown", function() e:SetFocus() end)
  caja.edit, caja.campo = e, campo
  campos[campo] = caja
  return caja
end

-- Cuadro de una línea para un id (solo números)
local function CampoId(padre, campo, x, y)
  local e = CreateFrame("EditBox", nil, padre, PLANTILLA)
  e:SetPoint("TOPLEFT", padre, "TOPLEFT", x, y)
  e:SetSize(92, 20)
  e:SetAutoFocus(false)
  e:SetFontObject(ChatFontNormal or GameFontHighlightSmall)
  e:SetTextInsets(6, 6, 2, 2)
  if e.SetNumeric then e:SetNumeric(true) end
  e:SetMaxLetters(10)
  GL.Caja(e, { 0, 0, 0, 0.5 }, GL.COLOR.botonBorde)
  e:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
  e:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
  e:SetScript("OnTextChanged", function(self, usuario)
    if usuario then I.Poner(campo, self:GetText()); F.PintarDatos() end
  end)
  campos[campo] = e
  return e
end

local function Boton(padre, texto, fn, ancho, alto, estilo)
  local b = GL.CrearBoton(padre, texto, fn, nil, alto or 22, estilo)
  b:SetWidth(ancho)
  return b
end

------------------------------------------------------------------------
-- Construcción (una sola vez, la primera vez que se crea la ventana de informes)
------------------------------------------------------------------------
-- Al crear la ventana de informes solo se añade el botón; el formulario se construye la primera vez que se abre,
-- para que /ga informe, /ga depurar y /ga centro no paguen nada por él.
local function Construir(f)
  F.ventana = f
  f.incBoton = Boton(f, L"Reportar incidencia", function() I.AbrirFormulario(1) end, 150, 24)
  f.incBoton:SetPoint("RIGHT", f.cerrar, "LEFT", -6, 0)
  GL.Ayuda(f.incBoton, L"Reportar incidencia", L"Prepara un informe de un error, un problema o una sugerencia para copiarlo y enviarlo tú.")
end

local function ConstruirFormulario()
  if F.cont then return end
  local f = F.ventana
  -- contenido de los pasos 1 a 3
  local cont = CreateFrame("Frame", nil, f)
  cont:SetPoint("TOPLEFT", f, "TOPLEFT", 14, -58)
  cont:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -14, 44)
  cont:Hide()
  F.cont = cont
  F.paginas = {}
  for i = 1, 3 do
    local p = CreateFrame("Frame", nil, cont)
    p:SetAllPoints(cont)
    p:Hide()
    F.paginas[i] = p
  end

  -- Paso 1: tipo y descripción
  local p1 = F.paginas[1]
  Etiqueta(p1, L"Tipo de incidencia", 0)
  F.cats = {}
  local anchoCat = math.floor((ANCHO - 3) / 2)   -- dos columnas: «Problema con una mazmorra o banda» cabe entero
  for i, c in ipairs(I.CATEGORIAS) do
    local b = Boton(p1, L(c.n), function()
      I.Poner("categoria", c.id)
      F.PintarCategorias()
      F.Aviso("")
    end, anchoCat, 20)
    local col, fila = (i - 1) % 2, math.floor((i - 1) / 2)
    b:SetPoint("TOPLEFT", p1, "TOPLEFT", col * (anchoCat + 3), -16 - fila * 23)
    b.idCat = c.id
    GL.Ayuda(b, L(c.n), L"Módulo" .. ": " .. L(c.modulo))
    F.cats[i] = b
  end
  Etiqueta(p1, L"Descripción del problema", -184)
  CampoTexto(p1, "descripcion", -200, 74)
  -- Alpha 20 (A191-015): filtro del texto libre, activo por defecto; el aviso de siempre queda en su ayuda.
  F.filtro = GL.CrearCasilla(p1, L"Tapar en mi texto nombre, reino, hermandad, correo, BattleTag e IP",
    L"No escribas datos personales: ni el nombre del personaje ni tu cuenta, correo o BattleTag." .. "\n" ..
    L"Con esta opción, el informe los tapa también en lo que escribes. Solo reconoce los de este personaje, correos, BattleTag e IP: revisa el texto antes de enviarlo.",
    function() return I.FiltrarTexto() end,
    function(si) I.PonerFiltro(si) end)
  F.filtro:SetPoint("TOPLEFT", p1, "TOPLEFT", 0, -284)
  F.filtro.texto:SetWidth(ANCHO - 40)
  GL.UnaLinea(F.filtro.texto)

  -- Paso 2: cómo reproducirlo
  local p2 = F.paginas[2]
  Etiqueta(p2, L"Pasos para reproducirlo", 0)
  CampoTexto(p2, "pasos", -16, 72)
  Etiqueta(p2, L"Resultado esperado", -94)
  CampoTexto(p2, "esperado", -110, 48)
  Etiqueta(p2, L"Resultado observado", -164)
  CampoTexto(p2, "observado", -180, 48)
  Etiqueta(p2, L"Información adicional", -234)
  CampoTexto(p2, "adicional", -250, 48)

  -- Paso 3: ids y datos técnicos
  local p3 = F.paginas[3]
  F.etqMision = Etiqueta(p3, L"Misión (id)", -4)
  CampoId(p3, "mision", 90, 0)
  F.etqObjeto = Etiqueta(p3, L"Objeto (id)", -4, 200)
  CampoId(p3, "objeto", 290, 0)
  F.etqIds = GL.Texto(p3, "GameFontHighlightSmall")
  F.etqIds:SetPoint("TOPLEFT", p3, "TOPLEFT", 390, -4)
  F.etqIds:SetWidth(ANCHO - 390)
  GL.UnaLinea(F.etqIds)
  F.etqIds:SetText(GRIS .. L"opcionales" .. C.FIN)
  Etiqueta(p3, L"Datos técnicos que se incluyen", -30)
  local marcas = { { "pertinentes", L"Pertinentes" }, { "todo", L"Todos" }, { "nada", L"Ninguno" } }
  for i = #marcas, 1, -1 do
    local m = marcas[i]
    local b = Boton(p3, m[2], function() I.Marcar(m[1], Categoria()); F.PintarDatos() end, 82, 18)
    b:SetPoint("TOPRIGHT", p3, "TOPRIGHT", -(#marcas - i) * 85, -26)
  end
  F.filas = {}
  for i = 1, FILAS do
    local fila = { }
    fila.casilla = GL.CrearCasilla(p3, "", nil,
      function() local b = Borrador(); return fila.id and b and I.Incluido(b, fila.id, Categoria()) end,
      function() if fila.id then I.Alternar(fila.id, Categoria()); F.PintarDatos() end end)
    fila.casilla:SetPoint("TOPLEFT", p3, "TOPLEFT", 0, -50 - (i - 1) * ALTO_FILA)
    fila.casilla.texto:SetWidth(ANCHO - 40)
    GL.UnaLinea(fila.casilla.texto)
    F.filas[i] = fila
  end
  p3:EnableMouseWheel(true)
  p3:SetScript("OnMouseWheel", function(_, d)
    local total = #(F.datos or {})
    F.desde = math.max(0, math.min(math.max(0, total - FILAS), F.desde - d * 3))
    F.PintarDatos(true)
  end)
  F.posDatos = GL.Texto(p3, "GameFontHighlightSmall", "RIGHT")
  F.posDatos:SetPoint("TOPRIGHT", p3, "TOPRIGHT", 0, -50 - FILAS * ALTO_FILA - 2)
  F.posDatos:SetWidth(200)
  F.nota3 = GL.Texto(p3, "GameFontHighlightSmall")
  F.nota3:SetPoint("TOPLEFT", p3, "TOPLEFT", 0, -50 - FILAS * ALTO_FILA - 2)
  F.nota3:SetWidth(ANCHO - 120)
  F.nota3:SetText(GRIS .. L"Nunca se incluyen: nombre, reino, hermandad, cuenta, BattleTag, chat, amigos, inventario ni guardados." .. C.FIN)

  -- Paso 4: fila de formatos encima del cuadro de texto de la ventana
  local fmt = CreateFrame("Frame", nil, f)
  fmt:SetPoint("TOPLEFT", f, "TOPLEFT", 14, -56)
  fmt:SetPoint("TOPRIGHT", f, "TOPRIGHT", -14, -56)
  fmt:SetHeight(52)
  fmt:Hide()
  F.formatos = fmt
  local et = Etiqueta(fmt, L"Formato", -4)
  et:SetWidth(70)
  F.botFormato = {}
  local anchoF = math.floor((ANCHO - 70 - 9) / 4)
  for i, c in ipairs(I.CANALES) do
    local b = Boton(fmt, L(c.n), function()
      -- Alpha 20 (A191-016): si el jugador editó el texto, el primer clic avisa y el segundo lo regenera
      local f = Ventana()
      local editado = F.ultimo and f and f.editor and f.editor:GetText() ~= F.ultimo.texto
      if editado and F.confirmarFormato ~= c.id then
        F.confirmarFormato = c.id
        F.destino:SetText(ROJO .. L"Has editado el texto: pulsa otra vez el formato para regenerarlo y perder esos cambios." .. C.FIN)
        return
      end
      F.confirmarFormato = nil
      I.Poner("formato", c.id)
      F.MostrarInforme()
    end, anchoF, 20)
    b:SetPoint("TOPLEFT", fmt, "TOPLEFT", 70 + (i - 1) * (anchoF + 3), 0)
    b.canal = c.id
    GL.Ayuda(b, L(c.n), L"Vuelve a generar el texto con el formato de este canal. Si lo has editado a mano, pide confirmación antes de perder los cambios.")
    F.botFormato[i] = b
  end
  F.destino = GL.Texto(fmt, "GameFontHighlightSmall")
  F.destino:SetPoint("TOPLEFT", fmt, "TOPLEFT", 0, -26)
  F.destino:SetWidth(ANCHO)   -- hasta dos líneas: el destino y los avisos

  -- pie del formulario
  F.anterior = Boton(f, L"‹ Anterior", function() F.IrA(F.pagina - 1) end, 100, 24)
  F.anterior:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 14, 12)
  F.siguiente = Boton(f, L"Siguiente ›", function() F.IrA(F.pagina + 1) end, 140, 24, "accion")
  F.siguiente:SetPoint("RIGHT", f.cerrar, "LEFT", -6, 0)
  F.nueva = Boton(f, L"Nueva incidencia", function() I.BorrarBorrador(); I.NuevoBorrador(); I.AbrirFormulario(1) end, 130, 24)
  F.nueva:SetPoint("RIGHT", f.cerrar, "LEFT", -6, 0)
  GL.Ayuda(F.nueva, L"Nueva incidencia", L"Borra este borrador y la última incidencia guardada, y empieza otra con otro identificador. También: /ga incidencia borrar.")
  F.aviso = GL.Texto(f, "GameFontHighlightSmall", "RIGHT")   -- encima de los botones, a lo ancho
  F.aviso:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 14, 42)
  F.aviso:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -14, 42)
  GL.UnaLinea(F.aviso)

  -- el cuadro del informe crece al escribir en él (solo en el paso 4, que es editable)
  f.editor:HookScript("OnTextChanged", function(self, usuario)
    if not (usuario and F.modo == "informe") then return end
    local lineas = 0
    for linea in string.gmatch((self:GetText() or "") .. "\n", "(.-)\n") do lineas = lineas + math.max(1, math.ceil(string.len(linea) / 72)) end
    self:SetHeight(math.max(lineas * 14 + 12, 260))
  end)
end

------------------------------------------------------------------------
-- Modos de la ventana: nil (informe de siempre), "form" (pasos 1-3) e "informe" (paso 4)
------------------------------------------------------------------------
function F.Modo(m)
  local f = Ventana()
  if not f then return end
  if m ~= nil then ConstruirFormulario() end
  F.modo = m
  if not F.cont then f.incBoton:Show(); return end   -- formulario aún sin construir: la ventana está como siempre
  local form, inf = m == "form", m == "informe"
  f.caja:ClearAllPoints()
  f.caja:SetPoint("TOPLEFT", f, "TOPLEFT", 14, inf and -110 or -56)
  f.caja:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -14, 46)
  f.caja:SetShown(not form)
  F.cont:SetShown(form)
  F.formatos:SetShown(inf)
  f.incBoton:SetShown(m == nil)
  F.siguiente:SetShown(form)
  F.anterior:SetShown(m ~= nil)
  F.nueva:SetShown(inf)
  F.aviso:SetShown(form)
  f.todo:ClearAllPoints()
  if inf then f.todo:SetPoint("LEFT", F.anterior, "RIGHT", 6, 0) else f.todo:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 14, 12) end
  f.todo:SetShown(not form)
end

function F.Aviso(t) if F.aviso then F.aviso:SetText(t ~= "" and (ROJO .. t .. C.FIN) or "") end end

local TITULO = function() return C.BLANCO .. L"Reportar incidencia" .. C.FIN .. GRIS .. "  ·  " .. C.FIN .. C.AMARILLO .. L"Guía del Aventurero" .. C.FIN end
local AYUDAS = {
  "Paso 1 de 4 · Elige el tipo y describe el problema.",
  "Paso 2 de 4 · Cómo reproducirlo. Es opcional, pero ayuda mucho.",
  "Paso 3 de 4 · Revisa los datos técnicos y quita los que no quieras enviar.",
  "Paso 4 de 4 · Revisa y edita el texto. Ctrl+C lo copia; la guía no envía nada.",
}

function F.PintarCategorias()
  local sel = Categoria()
  for _, b in ipairs(F.cats or {}) do b:SetActivo(b.idCat == sel) end
end

function F.PintarCampos()
  local b = Borrador()
  if not b then return end
  for _, k in ipairs(I.CAMPOS) do
    local c = campos[k]
    if c and c.edit:GetText() ~= b[k] then c.edit:SetText(b[k] or "") end
  end
  for _, k in ipairs({ "mision", "objeto" }) do
    local e = campos[k]
    local v = b[k] and tostring(b[k]) or ""
    if e and e:GetText() ~= v then e:SetText(v) end
  end
end

-- Paso 3: lista de datos (se lee al entrar; desplazar solo vuelve a pintar)
function F.PintarDatos(soloDesplazar)
  if not F.filas or F.pagina ~= 3 then return end
  local b = Borrador()
  local cat = Categoria() or "otros"
  if not soloDesplazar or not F.datos then
    F.datos = I.Recopilar({ categoria = cat, mision = b and b.mision, objeto = b and b.objeto })
  end
  local c = I.Categoria(cat)
  local pide = {}
  if c and c.mision then pide[#pide + 1] = L"la misión" end
  if c and c.objeto then pide[#pide + 1] = L"el objeto" end
  F.etqIds:SetText(GRIS .. (#pide > 0 and (L"útil aquí" .. ": " .. table.concat(pide, ", ")) or L"opcionales") .. C.FIN)
  local total = #F.datos
  F.desde = math.max(0, math.min(F.desde or 0, math.max(0, total - FILAS)))
  for i, fila in ipairs(F.filas) do
    local e = F.datos[F.desde + i]
    fila.id = e and e.id
    if e then
      local si = b and I.Incluido(b, e.id, cat)
      local valor = e.valor or (e.error and (L"error al leerlo" .. ": " .. e.error)) or (L"no disponible" .. (e.nota and (" (" .. e.nota .. ")") or ""))
      local col = si and (e.valor and C.BLANCO or GRIS) or TENUE
      fila.casilla.texto:SetText(col .. L(e.etiqueta) .. ":" .. C.FIN .. " " .. (si and e.valor and GRIS or TENUE) .. valor .. C.FIN ..
        (e.pertinente and "" or (TENUE .. "  · " .. L"no pertinente" .. C.FIN)))
      GL.Ayuda(fila.casilla, L(e.etiqueta), valor .. "\n" .. (si and L"Se incluye en el informe." or L"No se incluye en el informe."))
      fila.casilla.Actualizar()
      fila.casilla:Show()
    else
      fila.casilla:Hide()
    end
  end
  if total > FILAS then
    F.posDatos:SetText(GRIS .. (F.desde + 1) .. "-" .. math.min(total, F.desde + FILAS) .. " " .. L"de" .. " " .. total .. " · " .. L"rueda del ratón" .. C.FIN)
  else F.posDatos:SetText("") end
end

function F.IrA(n)
  if F.modo == "informe" and n == 3 then I.AbrirFormulario(3); return end
  local b = Borrador()
  if n > F.pagina and F.pagina == 1 then
    if not (b and b.categoria) then F.Aviso(L"Elige el tipo de incidencia."); return end
    if not (b.descripcion and b.descripcion:match("%S")) then F.Aviso(L"Describe el problema en una o dos frases."); return end
  end
  if n < 1 then return end
  if n >= 4 then F.MostrarInforme(); return end
  F.pagina = n
  F.Aviso("")
  for i, p in ipairs(F.paginas) do p:SetShown(i == n) end
  F.anterior:SetShown(n > 1)
  F.siguiente.texto:SetText(n == 3 and L"Generar informe" or L"Siguiente ›")
  local f = Ventana()
  f.titulo:SetText(TITULO())
  f.ayuda:SetText(GRIS .. L(AYUDAS[n]) .. C.FIN)
  f.conOpciones = true   -- la próxima vez que se enseñe un informe normal, se repone el título de siempre
  F.ordenTab = n == 1 and { campos.descripcion.edit } or n == 2 and { campos.pasos.edit, campos.esperado.edit, campos.observado.edit, campos.adicional.edit } or { campos.mision, campos.objeto }
  if n == 1 then F.PintarCategorias(); if F.filtro then F.filtro.Actualizar() end end
  if n == 3 then F.desde = 0; F.PintarDatos() end
end

-- Paso 4: el informe en el cuadro de texto de la ventana, editable
function F.MostrarInforme()
  local b = Borrador()
  if not b then return end
  local formato = b.formato or "github"
  local texto, info = I.Informe(formato, b)
  F.ultimo = { texto = texto, info = info, formato = formato }
  GL.MostrarInforme(texto, { editable = true, incidencia = true, titulo = TITULO(), ayuda = GRIS .. L(AYUDAS[4]) .. C.FIN })
  for _, bt in ipairs(F.botFormato) do bt:SetActivo(bt.canal == formato) end
  F.confirmarFormato = nil
  -- Alpha 20 (A191-014): sin un destino oficial configurado no se muestra ninguno; el informe se copia a mano.
  local destino = I.DestinoCanal(formato)
  local partes = { destino and (L"Destino" .. ": " .. C.BLANCO .. destino .. C.FIN) or L"Cópialo y envíalo por el canal que uses." }
  if info.superaDiscord then partes[#partes + 1] = ROJO .. L"Discord admite 2000 letras" .. " (" .. info.largo .. "): " .. L"envíalo en dos mensajes" .. C.FIN end
  local avisos = {}
  for _, k in ipairs(I.CAMPOS) do for _, a in ipairs(I.AvisosPrivacidad(b[k])) do avisos[a] = true end end
  if I.FiltrarTexto(b) then
    if avisos.nombre or avisos.correo or avisos.battletag or avisos.ip then partes[#partes + 1] = C.AMARILLO .. L"datos personales de tu texto tapados en el informe" .. C.FIN end
  else
    if avisos.nombre then partes[#partes + 1] = ROJO .. L"tu texto incluye el nombre del personaje" .. C.FIN end
    if avisos.correo or avisos.battletag or avisos.ip then partes[#partes + 1] = ROJO .. L"tu texto incluye un correo, un BattleTag o una IP" .. C.FIN end
  end
  F.destino:SetText(GRIS .. table.concat(partes, "  ·  ") .. C.FIN)
  F.pagina = 4
end

------------------------------------------------------------------------
-- Enganches con la ventana de informes
------------------------------------------------------------------------
GL.alCrearInforme = GL.alCrearInforme or {}
GL.alMostrarInforme = GL.alMostrarInforme or {}
table.insert(GL.alCrearInforme, Construir)
table.insert(GL.alMostrarInforme, function(_, opciones)
  F.Modo(opciones and opciones.incidencia and "informe" or nil)
end)

function I.AbrirFormulario(pagina)
  if not GL.MostrarInforme then return false end
  if not Ventana() then GL.MostrarInforme("") end   -- crea la ventana de siempre
  local f = Ventana()
  if not f then return false end
  if not f:IsShown() then f:Show() end
  F.Modo("form")
  if f.editor and f.editor.ClearFocus then f.editor:ClearFocus() end
  F.PintarCampos()
  F.IrA(pagina or 1)
  return true
end

GL.comandos = GL.comandos or {}
GL.comandos["incidencia"] = function(orden)
  orden = tostring(orden or ""):lower()
  if orden == "borrar" or orden == "delete" then   -- Alpha 20 (A191-013)
    Mensaje(I.BorrarBorrador() and L"borrador de incidencia borrado." or L"no hay borrador de incidencia.")
    return
  end
  if orden == "nueva" or orden == "new" then I.BorrarBorrador(); I.NuevoBorrador() end
  local ok, err = pcall(I.AbrirFormulario, 1)
  if not ok or not err then Mensaje(L"no se pudo abrir el formulario de incidencias" .. (ok and "" or (": " .. tostring(err)))) end
end
GL.COMANDOS_SIN_VENTANA = GL.COMANDOS_SIN_VENTANA or {}
GL.COMANDOS_SIN_VENTANA["incidencia"] = true
