-- VistaCuenta103.lua (10.2.4): Cuenta, Colección, Grupo y Buscar con la ficha de Mazmorras y bandas.
--  · Cuenta: lo de hoy de un vistazo, un personaje por fila y sus bolsas en cuadrícula, y buscar un objeto en todos.
--  · Colección: la cuadrícula entera, en gris lo que te falta, y arriba dónde se consigue lo que pulses.
--  · Grupo: la cara de cada compañero, por qué paso va y las misiones que compartís.
--  · Buscar: cada resultado con el icono de lo que es y lo que pasa al pulsarlo.
-- Los datos son los de Cuenta.lua, Hoy9.lua, Coleccion.lua y Barra9.lua. Creado por JKRiveroF.
local _, GL = ...
if type(GL) ~= "table" or not GL.PonerVista103 then return end
local V, C, L = GL.V103, GL.colores, GL.L
local T = V.T
local FLECHA = GL.Icono("→", 240, 235, 255) .. "  "
local function DB() return GuiaAventureroDB or {} end
local function Ic(n) return "Interface\\Icons\\" .. n end
local function Num(v) return type(v) == "number" and not (issecretvalue and issecretvalue(v)) and v == v and v or nil end
local function ArribaDelTodo(v) if type(v.s.px) == "table" then v.s.px[v.s.tab or ""] = nil end end
local function Lento(v, cada, fn)   -- repintar cada tanto solo a la vista y fuera de combate
  local espera = 0
  v.panel:SetScript("OnUpdate", function(_, dt)
    espera = espera + dt
    if espera >= cada then espera = 0; if not (InCombatLockdown and InCombatLockdown()) and (not fn or fn()) then v.Refrescar() end end
  end)
end
-- Caja de texto con lupa, igual que la de Biblioteca
local function Caja(padre, pistaTexto, alCambiar)
  local marco = CreateFrame("Frame", nil, padre)
  local e = CreateFrame("EditBox", nil, marco, BackdropTemplateMixin and "BackdropTemplate" or nil)
  e:SetPoint("TOPLEFT", marco, "TOPLEFT", 0, 0); e:SetPoint("BOTTOMRIGHT", marco, "BOTTOMRIGHT", 0, 6)
  e:SetAutoFocus(false); e:SetFontObject(ChatFontNormal or GameFontHighlightSmall); e:SetTextInsets(24, 8, 0, 0)
  if GL.PorTema then GL.PorTema(function() GL.Caja(e, { 0, 0, 0, 0.4 }, GL.COLOR.botonBorde) end) else GL.Caja(e, { 0, 0, 0, 0.4 }, GL.COLOR.botonBorde) end
  local lupa = e:CreateTexture(nil, "ARTWORK"); lupa:SetSize(14, 14); lupa:SetPoint("LEFT", e, "LEFT", 6, 0); lupa:SetTexture("Interface\\Common\\UI-Searchbox-Icon")
  local pista = GL.Texto(e, "GameFontDisableSmall"); pista:SetPoint("LEFT", e, "LEFT", 25, 0); pista:SetText(pistaTexto)
  e:SetScript("OnTextChanged", function(self)
    local t = (self:GetText() or ""):gsub("^%s+", ""):gsub("%s+$", "")
    GL.Mostrar(pista, t == "" and not self:HasFocus())
    alCambiar(t)
  end)
  e:SetScript("OnEditFocusGained", function() pista:Hide() end)
  e:SetScript("OnEditFocusLost", function(self) GL.Mostrar(pista, (self:GetText() or "") == "") end)
  e:SetScript("OnEscapePressed", function(self) self:SetText(""); self:ClearFocus() end)
  e:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
  marco.e = e
  marco.Poner = function(t) e:SetText(t); GL.Mostrar(pista, t == "" and not e:HasFocus()) end
  return marco
end
V.CajaBuscar = Caja
local CLASES = "Interface\\GLUES\\CHARACTERCREATE\\UI-CHARACTERCREATE-CLASSES"
local function IconoClase(clase)
  local c = type(CLASS_ICON_TCOORDS) == "table" and clase and CLASS_ICON_TCOORDS[clase]
  if type(c) == "table" then return CLASES, { c[1] + 0.02, c[2] - 0.02, c[3] + 0.02, c[4] - 0.02 } end
  return Ic("INV_Misc_GroupLooking"), nil
end

------------------------------------------------------------------------
-- Cuenta
------------------------------------------------------------------------
local K, H = GL.Cuenta103, GL.Hoy103
local cue, abierto, banco, textoObj, cajaObj, pjs = nil, nil, false, "", nil, {}
local function Oro(n) return GL.Dinero and GL.Dinero(n or 0) or tostring(n or 0) end
local function OroSigno(n) return ((n or 0) >= 0 and C.VERDE .. "+" or "|cffff7070-") .. Oro(math.abs(n or 0)) .. C.FIN end
local function Nombre(k) return (k:gsub("%-.*$", "")) end
local function PjFicha(e)
  local p = e.p
  local tex, coords = IconoClase(p.clase)
  local prof = {}
  local puesta = {}
  for _, pr in ipairs(p.profesiones or {}) do if not puesta[pr.n] then puesta[pr.n] = true; prof[#prof + 1] = pr.n .. " " .. (tonumber(pr.r) or 0) end end
  return { icono = tex, coords = coords, titulo = K.Color(p.clase) .. Nombre(e.k) .. C.FIN .. C.GRIS .. "  " .. T("nivel ", "level ") .. (p.nivel or "?") .. C.FIN, info = Oro(p.oro) .. ((p.zona and p.zona ~= "") and (C.GRIS .. "  ·  " .. p.zona .. C.FIN) or ""),
    gris = #prof > 0 and table.concat(prof, "  ·  ") or L"Sin profesiones guardadas", ayudaTitulo = e.k,
    ayudaTexto = (p.tiempo and (K.Duracion(p.tiempo) .. L" jugadas" .. "\n") or "") .. (GL.QoL and (L"bolsas: " .. (p.mochila and GL.QoL.Antiguedad(p.mochilaFecha) or L"sin datos") .. "\n" .. L"banco: " .. (p.banco and GL.QoL.Antiguedad(p.bancoFecha) or L"sin datos")) or "") }
end
-- La experiencia de hoy, de cuarto en cuarto de hora: una columna por tramo y la hora debajo
local columnas
local function Grafico(c, r)
  local b, ultimo = r.b, H.Franja()
  if type(b) ~= "table" or not ultimo then return end
  local primero
  for k, v in pairs(b) do local n = tonumber(k); if n and v > 0 and (not primero or n < primero) then primero = n end end
  if not primero then return end
  primero = math.max(0, math.min(primero, ultimo - 7), ultimo - 31)
  if not columnas then
    local f = CreateFrame("Frame", nil, c.cuerpo)
    f.fondo = V.Tinta(f, "BACKGROUND", 0.06, 0.065, 0.09, 0.6); f.fondo:SetAllPoints()
    f.col, f.ejes = {}, { V.Linea(f, "GameFontDisableSmall"), V.Linea(f, "GameFontDisableSmall", "CENTER"), V.Linea(f, "GameFontDisableSmall", "RIGHT") }
    columnas = f
  end
  local n, max = ultimo - primero + 1, 1
  for i = primero, ultimo do max = math.max(max, b[tostring(i)] or 0) end
  local paso = (c.ancho - 12) / n
  local red, g, a = GL.TonoMarca103()
  for i = 1, n do
    local t = columnas.col[i]
    if not t then t = columnas:CreateTexture(nil, "ARTWORK"); columnas.col[i] = t end
    local x = b[tostring(primero + i - 1)] or 0
    t:SetColorTexture(red, g, a, x > 0 and (i == n and 1 or 0.75) or 0.18)
    t:ClearAllPoints(); t:SetPoint("BOTTOMLEFT", columnas, "BOTTOMLEFT", 6 + (i - 1) * paso, 18)
    t:SetSize(math.max(2, paso - 2), math.max(2, math.floor(48 * x / max))); t:Show()
  end
  for i = n + 1, #columnas.col do columnas.col[i]:Hide() end
  local function Hora(q) return string.format("%d:%02d", math.floor(q / 4), (q % 4) * 15) end
  for i, e in ipairs(columnas.ejes) do
    e:ClearAllPoints(); e:SetPoint(({ "BOTTOMLEFT", "BOTTOM", "BOTTOMRIGHT" })[i], columnas, ({ "BOTTOMLEFT", "BOTTOM", "BOTTOMRIGHT" })[i], ({ 6, 0, -6 })[i], 3)
    e:SetWidth(60); e:SetText(Hora(({ primero, math.floor((primero + ultimo) / 2), ultimo })[i]))
  end
  c:Grupo(T("Cuándo la has ganado", "When you earned it"), "XP", nil, nil, nil, nil, Ic("INV_Misc_PocketWatch_01"))
  c:Marco(columnas, 74, 0, c.ancho); c:Hueco(4)
end
local function CuerpoHoy(v, c)
  local semana = DB().hoyModo == "semana"
  c:Botones({ { L"Hoy", function() DB().hoyModo = nil; v.Refrescar() end, not semana }, { T("Esta semana", "This week"), function() DB().hoyModo = "semana"; v.Refrescar() end, semana } }, 23)
  c:Hueco(4)
  local r = H.Leer(semana)
  local ses = H.Sesion()
  local function Dato(icono, nombre, valor, detalle) c:Fila({ icono = Ic(icono), ladoIcono = 22, nombre = nombre, dato = valor, detalle = detalle, alto = detalle and 34 or 28 }) end
  Dato("Spell_Holy_BorrowedTime", T("Jugado", "Played"), C.BLANCO .. H.Duracion(r.t) .. C.FIN)
  if (Num(UnitLevel and UnitLevel("player")) or 1) < 60 or r.xp > 0 then
    Dato("INV_Misc_Book_11", T("Experiencia", "Experience"), C.BLANCO .. H.Miles(r.xp) .. C.FIN .. (r.t >= 300 and (C.GRIS .. "  ·  " .. H.Miles(math.floor(r.xp / r.t * 3600)) .. T(" por hora", " per hour") .. C.FIN) or ""))
  end
  if r.n0 and r.n1 and r.n1 > r.n0 then Dato("Spell_ChargePositive", T("Niveles", "Levels"), C.VERDE .. r.n0 .. " " .. GL.Icono("→") .. " " .. r.n1 .. C.FIN) end
  Dato("INV_Misc_Coin_01", L"Oro", OroSigno(r.oro))
  Dato("INV_Misc_Note_01", L"Misiones", C.BLANCO .. r.q .. C.FIN .. (r.pasos > 0 and (C.GRIS .. "  ·  " .. r.pasos .. (r.pasos == 1 and T(" paso de la guía", " guide step") or T(" pasos de la guía", " guide steps")) .. C.FIN) or ""))
  local subir = GL.TextoSubirNivelRC2 and GL.TextoSubirNivelRC2(ses) or ""
  if subir ~= "" then c:Parrafo(subir) end
  if semana then   -- la semana, día a día, con su barra
    local dias, etiquetas = H.Dias()
    local filas, max = {}, 1
    for i, d in ipairs(dias) do local x = H.Sumar(d); filas[i] = x; max = math.max(max, x.xp) end
    if r.t > 0 or r.xp > 0 then c:Grupo(T("Día a día", "Day by day"), "XP") end
    for i = #filas, 1, -1 do
      local x = filas[i]
      if x.t > 0 or x.xp > 0 then c:Fila({ nombre = etiquetas[i], detalle = H.Duracion(x.t) .. "  ·  " .. x.q .. (x.q == 1 and T(" misión", " quest") or T(" misiones", " quests")), dato = H.Miles(x.xp), barra = { x.xp, max }, alto = 34 }) end
    end
  end
  if not semana then Grafico(c, r) end
  local l = {}
  for _, e in pairs(r.pj) do l[#l + 1] = e end
  if #l > 1 then
    table.sort(l, function(a, b) if a.xp ~= b.xp then return a.xp > b.xp end return tostring(a.nombre) < tostring(b.nombre) end)
    c:Grupo(T("Por personaje", "By character"))
    for _, e in ipairs(l) do
      local tex, co = IconoClase(e.clase)
      c:Fila({ icono = tex, coords = co, nombre = K.Color(e.clase) .. tostring(e.nombre) .. C.FIN, detalle = H.Duracion(e.t) .. "  ·  " .. e.q .. (e.q == 1 and T(" misión", " quest") or T(" misiones", " quests")), dato = H.Miles(e.xp) .. " XP" })
    end
  end
  local an = DB().sesionAnterior
  if not semana and type(an) == "table" and Num(an.t) and Num(an.xp) and Num(an.oro) and Num(an.q) then
    c:Grupo(L"Sesión anterior", an.fin and date and date("%d/%m", an.fin) or nil, nil, nil, nil, nil, Ic("INV_Misc_PocketWatch_02"))
    c:Fila({ icono = Ic("Spell_Holy_BorrowedTime"), ladoIcono = 24, nombre = H.Duracion(an.t) .. "  ·  " .. H.Miles(an.xp) .. " XP", detalle = an.q .. (an.q == 1 and T(" misión", " quest") or T(" misiones", " quests")), dato = OroSigno(an.oro), alto = 36 })
  end
  c:Hueco(5)
  c:Botones({ { L"Compartir en el chat", function() if GL.Compartir then GL.Compartir() end end } }, 24)
end
-- Nivel a nivel: cuánto te ha llevado cada uno
local function CuerpoNiveles(v, c)
  local e = DB().estadisticas
  local lista, t, q, xp, max = {}, 0, 0, 0, 1
  for n, d in pairs(type(e) == "table" and type(e.niveles) == "table" and e.niveles or {}) do
    if tonumber(n) and type(d) == "table" then
      local x = { n = tonumber(n), t = Num(d.t) or 0, q = Num(d.q) or 0, xp = Num(d.xp) or 0 }
      lista[#lista + 1] = x
      t, q, xp, max = t + x.t, q + x.q, xp + x.xp, math.max(max, x.t)
    end
  end
  table.sort(lista, function(a, b) return a.n > b.n end)
  local function Dato(icono, nombre, valor) c:Fila({ icono = Ic(icono), ladoIcono = 22, nombre = nombre, dato = C.BLANCO .. valor .. C.FIN, alto = 28 }) end
  c:Grupo(T("Desde que usas la guía", "Since you started the guide"), nil, nil, nil, nil, nil, Ic("INV_Misc_Book_09"))
  Dato("Spell_Holy_BorrowedTime", L"Tiempo jugado", H.Duracion(t))
  Dato("INV_Misc_Note_01", L"Misiones entregadas", tostring(q))
  if t >= 60 and xp > 0 then Dato("INV_Misc_Book_11", L"Ritmo medio", H.Miles(math.floor(xp / t * 3600)) .. L" XP/h") end
  Dato("Ability_Creature_Cursed_02", L"Muertes", tostring(type(e) == "table" and Num(e.muertes) or 0))
  local actual = Num(UnitLevel and UnitLevel("player"))
  if #lista > 0 then c:Grupo(T("Nivel a nivel", "Level by level"), T("tiempo", "time"), nil, nil, nil, nil, Ic("Spell_ChargePositive")) end
  for _, x in ipairs(lista) do
    local aqui = x.n == actual
    c:Fila({ nombre = (aqui and C.AMARILLO or C.BLANCO) .. T("Nivel ", "Level ") .. x.n .. C.FIN .. (aqui and (C.GRIS .. "  " .. L"en curso" .. C.FIN) or ""), activa = aqui, arribaDato = true, alto = 38, dato = H.Duracion(x.t),
      detalle = x.q .. (x.q == 1 and T(" misión", " quest") or T(" misiones", " quests")) .. (x.t >= 60 and x.xp > 0 and ("  ·  " .. H.Miles(math.floor(x.xp / x.t * 3600)) .. L" XP/h") or ""),
      barra = { x.t, max, aqui and { 1, 0.82, 0.2 } or nil } })
  end
end
local function CuerpoPjs(v, c)
  local nombres = { nivel = L"nivel", oro = L"oro", tiempo = L"tiempo jugado" }
  local botones = {}
  for _, o in ipairs(K.ORDENES) do botones[#botones + 1] = { T("Por ", "By ") .. nombres[o], function() if GL.QoL then GL.QoL.PonerPref("ordenPersonajes", o ~= "nivel" and o or nil) end; v.Refrescar() end, K.Orden() == o } end
  c:Botones(botones, 22)
  c:Hueco(3)
  for _, e in ipairs(pjs) do
    local p = e.p
    local tex, co = IconoClase(p.clase)
    local abre = abierto == e.k
    local yo = e.k == K.Yo()
    c:Fila({ icono = tex, coords = co, nombre = K.Color(p.clase) .. Nombre(e.k) .. C.FIN .. (yo and (C.GRIS .. L" (tú)" .. C.FIN) or ""), detalle = T("Nivel ", "Level ") .. (p.nivel or "?") .. ((p.zona and p.zona ~= "") and ("  ·  " .. p.zona) or ""), dato = Oro(p.oro), arribaDato = true, activa = abre, detalleAncho = true,
      ayudaTitulo = e.k, ayudaTexto = yo and L"Este personaje." or L"Clic derecho: quitarlo de la lista (si ya no existe o sale repetido). Vuelve a salir si conectas con él.",
      alPulsar = function(_, boton)
        if boton == "RightButton" then if GL.OlvidarPersonaje(e.k) and abierto == e.k then abierto = nil end else abierto = not abre and e.k or nil end
        v.Refrescar()
      end })
    if abre then
      c:Botones({ { L"Mochila " .. (p.huecos and ((p.usados or 0) .. "/" .. p.huecos) or ""), function() banco = false; v.Refrescar() end, not banco }, { L"Banco " .. (p.bancoHuecos and ((p.bancoUsados or 0) .. "/" .. p.bancoHuecos) or ""), function() banco = true; v.Refrescar() end, banco } }, 22)
      local m = (banco and p.banco) or (not banco and p.mochila) or {}
      local celdas = {}
      for _, o in ipairs(m) do
        local id = o.l and tonumber(o.l:match("item:(%d+)"))
        local q = id and V.CalidadObjeto(id)
        celdas[#celdas + 1] = { icono = o.i or V.IconoObjeto(id) or Ic("INV_Misc_QuestionMark"), objeto = id, borde = q and q > 1 and GL.RGBCalidad103(q) or nil, texto = (o.c or 1) > 1 and tostring(o.c) or nil, ayudaTitulo = o.l,
          alPulsar = function() if IsShiftKeyDown and IsShiftKeyDown() and ChatEdit_InsertLink then ChatEdit_InsertLink(o.l) end end }
      end
      c:Rejilla(celdas, 32, 5)
      if #m == 0 then c:Parrafo(C.GRIS .. (banco and L"Abre el banco con este personaje para guardarlo." or T("Conecta con este personaje para ver su mochila.", "Log in with this character to see its bags.")) .. C.FIN) end
      c:Hueco(4)
    end
  end
  local total = 0
  for _, e in ipairs(pjs) do total = total + (e.p.oro or 0) end
  if #pjs > 1 then c:Grupo(T("Oro de toda la cuenta", "Gold on the whole account"), Oro(total)) end
  c:Parrafo(C.GRIS .. (#pjs == 0 and L"Aún no hay personajes guardados." or T("Conecta una vez con cada personaje para que salga aquí.", "Log in once with each character to list it here.")) .. C.FIN)
end
local function CuerpoObjeto(v, c)
  if not cajaObj then cajaObj = Caja(c.cuerpo, L"Buscar un objeto en todos tus personajes...", function(t) if t ~= textoObj then textoObj = t; v.Programar() end end) end
  c:Marco(cajaObj, 30, 0, c.ancho)
  if textoObj == "" then
    c:Parrafo(L"Escribe el nombre de un objeto: busca en las bolsas y el banco de todos tus personajes.")
    -- mientras tanto, lo último que se guardó de cada uno
    for _, e in ipairs(pjs) do
      local tex, co = IconoClase(e.p.clase)
      c:Fila({ icono = tex, coords = co, ladoIcono = 24, nombre = K.Color(e.p.clase) .. Nombre(e.k) .. C.FIN, detalle = GL.QoL and (L"bolsas: " .. (e.p.mochila and GL.QoL.Antiguedad(e.p.mochilaFecha) or L"sin datos") .. "  ·  " .. L"banco: " .. (e.p.banco and GL.QoL.Antiguedad(e.p.bancoFecha) or L"sin datos")) or nil, alto = 34 })
    end
    return
  end
  local res = GL.BuscarEnCuenta(textoObj)
  c:Grupo(L"Resultados de «" .. textoObj .. "»", tostring(#res), nil, nil, nil, nil, "Interface\\Icons\\INV_Misc_Spyglass_03")
  for i = 1, math.min(40, #res) do
    local o, partes, n = res[i], {}, 0
    for cl, k in pairs(o.donde) do
      local quien, sitio = cl:match("^(.-)|(.*)$")
      partes[#partes + 1] = Nombre(quien) .. " (" .. (sitio == "banco" and T("banco", "bank") or T("bolsas", "bags")) .. ") " .. k
      n = n + k
    end
    table.sort(partes)
    local id = o.l and tonumber(o.l:match("item:(%d+)"))
    c:Fila({ icono = o.i or V.IconoObjeto(id) or Ic("INV_Misc_QuestionMark"), objeto = id, nombre = o.l and o.l:match("|c%x+") and (o.l:match("|c%x+") .. o.n .. C.FIN) or o.n, detalle = table.concat(partes, "  ·  "), dato = "×" .. n, arribaDato = true, detalleAncho = true })
  end
  if #res == 0 then c:Parrafo(L"Ningún personaje lo tiene (o aún no se ha visto su banco).") end
  if #res > 40 then c:Parrafo(C.GRIS .. L"Y " .. (#res - 40) .. L" objetos más: escribe más letras." .. C.FIN) end
end
local PEST = { hoy = "hoy", personajes = "personajes", buscar = "buscar", niveles = "niveles" }
if K and H then GL.PonerVista103("cuenta", {
  crear = function(v)
    cue = v
    v.s.tab = PEST[DB().vistaCuenta or "hoy"] or "hoy"
    v.panel:HookScript("OnShow", function() v.s.tab = PEST[DB().vistaCuenta or "hoy"] or "hoy" end)
    Lento(v, 5, function() return v.s.tab == "hoy" end)
  end,
  antes = function() K.Guardar(); pjs = K.Lista() end,
  alIr = function(_, tab) DB().vistaCuenta = PEST[tab] or "hoy" end,
  ficha = function(v)
    local e
    for _, x in ipairs(pjs) do if x.k == (v.s.tab == "personajes" and abierto or K.Yo()) then e = x end end
    if not e then for _, x in ipairs(pjs) do if x.k == K.Yo() then e = x end end end
    e = e or pjs[1]
    if e then return PjFicha(e) end
    return { icono = Ic("INV_Misc_GroupLooking"), titulo = L"Cuenta", info = L"Aún no hay personajes guardados." }
  end,
  tabs = function() return { { "hoy", L"Hoy" }, { "personajes", L"Personajes" .. " " .. #pjs }, { "buscar", L"Buscar objeto" }, { "niveles", T("Por nivel", "By level"), T("Lo que te ha llevado cada nivel.", "How long each level took.") } } end,
  cuerpo = function(v, c, tab) if tab == "personajes" then CuerpoPjs(v, c) elseif tab == "buscar" then CuerpoObjeto(v, c) elseif tab == "niveles" then CuerpoNiveles(v, c) else CuerpoHoy(v, c) end end,
}) end

------------------------------------------------------------------------
-- Colección
------------------------------------------------------------------------
local Q = GL.Coleccion103
local col, elegidoQ, listaQ, estQ, soloFaltan = nil, nil, {}, { estados = {}, tengo = 0 }, false
if Q then GL.PonerVista103("coleccion", {
  crear = function(v)
    col = v
    v.s.tab = Q.Tipo()
    v.panel:HookScript("OnShow", Q.Invalidar)
    Lento(v, 10, function() Q.Invalidar(); return true end)
  end,
  antes = function(v)
    if v.s.tab ~= Q.Tipo() then Q.Tipo(v.s.tab); elegidoQ = nil end
    listaQ = Q.Lista()
    estQ = Q.Estados(listaQ)
    local vale = false
    for _, e in ipairs(listaQ) do if e == elegidoQ then vale = true end end
    if not vale then elegidoQ = nil end
  end,
  ficha = function()
    local e = elegidoQ
    if not e then
      local f = { icono = Ic(({ monturas = "Ability_Mount_RidingHorse", mascotas = "INV_Box_PetCarrier_01", juguetes = "INV_Misc_Toy_01" })[Q.Tipo()] or "Ability_Mount_RidingHorse"), titulo = L(({ monturas = "Monturas", mascotas = "Mascotas", juguetes = "Juguetes" })[Q.Tipo()]) }
      f.info = C.VERDE .. estQ.tengo .. C.FIN .. T(" de ", " of ") .. #listaQ .. T(" en tu colección", " in your collection")
      f.gris = (estQ.desconocidos or 0) > 0 and (estQ.desconocidos .. " " .. L"sin confirmar") or T("Pulsa una para ver dónde se consigue.", "Click one to see where to get it.")
      f.barra = #listaQ > 0 and { estQ.tengo, #listaQ, GL.COLOR.verde } or nil
      return f
    end
    local estado = estQ.estados[e]
    local texto = Q.Texto(e, estado)
    local d = Q.Destino(e)
    if d then d.n = Q.Nombre(e) end
    local lineas = {}
    for x in (texto .. "\n"):gmatch("(.-)\n") do local y = V.Limpio(x); if y:find("%S") then lineas[#lineas + 1] = x end end
    return { icono = Q.Icono(e), objeto = e.id, hechizo = e.hechizo, titulo = Q.Nombre(e, true), info = estado == "aprendido" and (C.VERDE .. T("La tienes", "You have it") .. C.FIN) or estado == "objeto" and (C.AMARILLO .. L"en posesión" .. C.FIN) or (estado == "ausente" and T("Te falta", "Missing")) or (C.AMARILLO .. L"sin confirmar" .. C.FIN),
      gris = lineas[2] or lineas[1], apagado = estado == "ausente", ayudaTitulo = Q.Nombre(e), ayudaTexto = texto,
      boton = d and V.Valido(d) and { V.EnRuta(d) and T("Volver a mi paso", "Resume guide") or FLECHA .. T("Llévame", "Take me"), function() V.Viajar(d) end, d.n } or nil }
  end,
  tabs = function() return { { "monturas", L"Monturas" }, { "mascotas", L"Mascotas" }, { "juguetes", L"Juguetes" } } end,
  cuerpo = function(v, c)
    if elegidoQ then c:Parrafo(Q.Texto(elegidoQ, estQ.estados[elegidoQ])) end
    c:Botones({ { T("Todas ", "All ") .. #listaQ, function() soloFaltan = false; v.Refrescar() end, not soloFaltan }, { T("Me faltan ", "Missing ") .. (#listaQ - estQ.tengo), function() soloFaltan = true; v.Refrescar() end, soloFaltan } }, 22)
    c:Hueco(3)
    local celdas = {}
    for paso = 1, 2 do   -- primero las que tienes
      for _, e in ipairs(listaQ) do
        local estado = estQ.estados[e]
        local tengo = estado == "aprendido"
        if (paso == 1) == tengo and not (soloFaltan and tengo) then
          celdas[#celdas + 1] = { icono = Q.Icono(e), gris = estado == "ausente" or estado == "desconocido", sello = tengo and "hecho" or nil, borde = estado == "objeto" and { 0.85, 0.67, 0.2 } or nil, activa = e == elegidoQ, objeto = e.id, hechizo = not e.id and e.hechizo or nil,
            ayudaTitulo = Q.Nombre(e), ayudaTexto = T("Clic: dónde se consigue.", "Click: where to get it."), alPulsar = function() elegidoQ = elegidoQ ~= e and e or nil; ArribaDelTodo(v); v.Refrescar() end }
        end
      end
    end
    c:Rejilla(celdas, 42, 7)
    if #celdas == 0 then c:Parrafo(soloFaltan and T("Las tienes todas.", "You have them all.") or T("No hay nada en esta lista para tu personaje.", "Nothing on this list for your character.")) end
  end,
  eventos = { "GET_ITEM_INFO_RECEIVED", "NEW_MOUNT_ADDED", "NEW_PET_ADDED", "NEW_TOY_ADDED", "UPDATE_FACTION" },
}) end

------------------------------------------------------------------------
-- Grupo
------------------------------------------------------------------------
local gru, elegidoG, miembros, comp, con = nil, nil, {}, {}, 0
local function PasoDe(s, p)
  local sec = s and p and GL.RUTA and GL.RUTA.secciones[s]
  local paso = sec and sec.pasos and sec.pasos[p]
  if not paso then return nil end
  local t = (paso.t or ""):gsub("%[(.-)%]", "«%1»"):gsub("<(.-)>", "%1")
  return t:match("^(.-[%.:])%s") or t, GL.TituloTramo(sec)
end
local function RelacionPaso(c)
  local db = DB()
  if c and c.s and c.s == db.seccion then
    local d = GL.DistanciaPasos(c.s, c.p)
    if not d then return nil end
    if d > 0 then return C.AMARILLO .. L"va " .. d .. (d == 1 and L" paso" or L" pasos") .. L" por delante" .. C.FIN end
    if d < 0 then return C.GRIS .. L"va " .. (-d) .. (d == -1 and L" paso" or L" pasos") .. L" por detrás" .. C.FIN end
    return C.VERDE .. L"mismo paso" .. C.FIN
  elseif c and c.s then return C.GRIS .. L"sección " .. c.s .. C.FIN end
end
local function ClaseDe(u) local ok, _, cl = pcall(UnitClass or function() end, u); return ok and type(cl) == "string" and not (issecretvalue and issecretvalue(cl)) and cl or nil end
GL.PonerVista103("grupo", {
  crear = function(v) gru = v; Lento(v, 2) end,
  antes = function()
    miembros = GL.Miembros103 and GL.Miembros103() or {}
    comp = (GL.Companeros and GL.Companeros()) or {}
    local ahora = (GetTime and GetTime()) or 0
    con = 1
    for _, m in ipairs(miembros) do local c = comp[m.n]; m.c = c and ahora - (c.t or 0) < 180 and c or nil; if m.c then con = con + 1 end end
  end,
  ficha = function()
    return { icono = Ic("INV_Misc_GroupLooking"), titulo = #miembros == 0 and T("Vas en solitario", "You are on your own") or (T("Grupo de ", "Group of ") .. (#miembros + 1)), info = con .. L" de " .. (#miembros + 1) .. L" lleváis Guía del Aventurero",
      gris = DB().grupo == false and T("Tu paso no se comparte (Ajustes › Avisos)", "Your step is not shared (Settings › Alerts)") or T("Tu paso se comparte con el grupo", "Your step is shared with the group"),
      boton = #miembros > 0 and GL.CompartirMisionesGrupo and { L"Compartir misiones", function() GL.CompartirMisionesGrupo() end, L"Comparte con el grupo las misiones de tu diario que algún compañero con la guía no lleva." } or nil,
      boton2 = DB().grupo ~= false and #miembros > 0 and GL.EnviarGrupo and { T("Enviar mi paso", "Send my step"), function() GL.EnviarGrupo() end, L"Enviar mi paso ahora" } or nil }
  end,
  cuerpo = function(v, c)
    c:Grupo(T("Por dónde va cada uno", "Where everyone is"))
    local db = DB()
    local mio, tramo = PasoDe(db.seccion, db.paso)
    local tex, co = IconoClase(ClaseDe("player"))
    c:Fila({ icono = tex, coords = co, retrato = "player", ladoIcono = 36, alto = 44, nombre = tostring(UnitName and UnitName("player") or "?") .. C.GRIS .. L" (tú)" .. C.FIN, detalle = mio, detalleAncho = true, arribaDato = true, dato = C.GRIS .. T("nivel ", "level ") .. (Num(UnitLevel and UnitLevel("player")) or "?") .. C.FIN, ayudaTexto = (tramo and (tramo .. "\n") or "") .. (mio or "") })
    for _, m in ipairs(miembros) do
      local texto, tr = PasoDe(m.c and m.c.s, m.c and m.c.p)
      tex, co = IconoClase(ClaseDe(m.u))
      local rel = RelacionPaso(m.c)
      local distinta = m.c and not texto and T("Ruta distinta o desconocida", "Different or unknown route")
      c:Fila({ icono = tex, coords = co, retrato = m.u, ladoIcono = 36, alto = 44, nombre = tostring(m.n) .. C.GRIS .. "  " .. (m.nivel or "?") .. C.FIN, detalle = texto or (C.GRIS .. (distinta or L"sin el addon") .. C.FIN), detalleAncho = true, arribaDato = true, dato = rel,
        accion = GL.IrACompanero and function() GL.IrACompanero(m.u, m.n) end or nil, ayudaBoton = L"Ir", ayudaBotonTexto = L"La flecha te lleva a donde está tu compañero.", ayudaTexto = texto and ((tr or "") .. "\n" .. texto) or distinta or T("No lleva la guía, o no comparte su paso.", "Doesn't have the guide, or isn't sharing the step.") })
    end
    local mias = (GL.MisMisionesGrupo and GL.MisMisionesGrupo()) or {}
    local juntos, solo = {}, {}
    for _, q in ipairs(mias) do
      local quien, faltan = {}, {}
      for _, m in ipairs(miembros) do
        if m.c and m.c.qs then
          local l = m.c.qs[q.id] and quien or faltan
          l[#l + 1] = m.n
        end
      end
      if #quien > 0 then juntos[#juntos + 1] = { q, quien } end
      if #faltan > 0 then solo[#solo + 1] = { q, faltan } end
    end
    c:Grupo(T("Misiones que compartís", "Quests you share"), #juntos > 0 and tostring(#juntos) or nil)
    for _, x in ipairs(juntos) do c:Fila({ icono = "Interface\\GossipFrame\\ActiveQuestIcon", coords = { 0, 1, 0, 1 }, ladoIcono = 16, nombre = tostring(x[1].n or x[1].id), detalle = L"  también: ":gsub("^%s+", "") .. table.concat(x[2], ", "), alto = 34 }) end
    if #juntos == 0 then c:Parrafo(C.GRIS .. (#miembros == 0 and T("Cuando entres en un grupo, aquí verás qué misiones lleváis a la vez y por qué paso va cada uno.", "Once you join a group, you'll see here which quests you share and where everyone is.") or L"Ninguna por ahora.") .. C.FIN) end
    if #solo > 0 then
      c:Grupo(T("Puedes compartir", "You can share"), tostring(#solo))
      for i = 1, math.min(12, #solo) do local x = solo[i]; c:Fila({ icono = "Interface\\GossipFrame\\AvailableQuestIcon", coords = { 0, 1, 0, 1 }, ladoIcono = 16, nombre = tostring(x[1].n or x[1].id), detalle = T("le falta a ", "missing for ") .. table.concat(x[2], ", "), alto = 34 }) end
    end
  end,
  eventos = { "GROUP_ROSTER_UPDATE" },
})

------------------------------------------------------------------------
-- Buscar
------------------------------------------------------------------------
local S = GL.Busca103
local bus, texto, cajaB, res, filtro = nil, "", nil, nil, nil
local GRUPOS = { { "mision", T("Misiones", "Quests"), "INV_Misc_Note_01" }, { "pnj", T("Personajes y lugares", "NPCs and places"), "INV_Misc_GroupLooking" }, { "mazmorra", T("Mazmorras y jefes", "Dungeons and bosses"), "INV_Misc_Key_10" },
  { "catalogo", T("Objetos y recetas", "Items and recipes"), "INV_Misc_Bag_10" }, { "ajuste", T("Ajustes", "Settings"), "INV_Misc_Gear_01" } }
local ICATA = { Banda = "INV_Misc_Key_10", Jefe = "INV_Misc_Head_Dragon_01", ["Botín"] = "INV_Box_02", ["Profesión"] = "Trade_BlackSmithing", Receta = "INV_Scroll_03", Material = "INV_Fabric_Linen_01", ["Misión"] = "INV_Misc_Note_01" }
local ultimo
if S then GL.PonerVista103("buscar", {
  crear = function(v)
    bus = v
    v.s.tab = "todo"
    v.panel:HookScript("OnShow", function() if cajaB and texto == "" then cajaB.e:SetFocus() end end)
    GL.AbrirBuscador976 = function(q)
      if not (GL.AbrirModo and GL.frame) then return false end
      if (DB().franja or DB().compacto) and GL.PonerTamano then GL.PonerTamano("completo") end
      GL.frame:Show(); DB().oculto = false
      GL.AbrirModo("buscar")
      v.s.tab, texto = "todo", tostring(q or "")
      if cajaB then cajaB.Poner(texto) end
      v.Refrescar()
      return true
    end
  end,
  memoria = function(m)
    if not m then return { t = texto, f = filtro } end
    texto, filtro = tostring(m.t or ""), m.f
    if cajaB then cajaB.Poner(texto) end
  end,
  antes = function(v)
    if texto ~= ultimo or not res then
      ultimo = texto
      res = S.Resultados(texto, nil)
      res.n = 0
      -- el catálogo repite los jefes y las misiones que ya salen arriba con su ficha o su paso
      local ya, limpio = {}, {}
      for _, k in ipairs({ "mision", "mazmorra" }) do for _, e in ipairs(res[k] or {}) do ya[tostring(e.n)] = true end end
      for _, e in ipairs(res.catalogo or {}) do if not (ya[tostring(e.n)] and (e.tipo == "Jefe" or e.tipo == "Misión" or e.tipo == "Banda")) then limpio[#limpio + 1] = e end end
      res.catalogo = limpio
      for _, g in ipairs(GRUPOS) do res.n = res.n + #(res[g[1]] or {}) end
    end
  end,
  cuerpo = function(v, c)
    if not cajaB then
      cajaB = Caja(c.cuerpo, L"Busca misiones, PNJ, jefes o ajustes", function(t) if t ~= texto then texto = t; filtro = nil; ArribaDelTodo(v); v.Programar() end end)
      if texto ~= "" then cajaB.Poner(texto) end
    end
    c:Marco(cajaB, 32, 0, c.ancho)
    local valido = #texto >= 3 or tonumber(texto) ~= nil
    if not valido then
      c:Grupo(T("Qué puedes buscar", "What you can search"))
      for _, x in ipairs({ { "INV_Misc_Note_01", T("Una misión", "A quest"), T("Te lleva a su paso en la guía", "Takes you to its step in the guide") }, { "INV_Misc_GroupLooking", T("Un personaje", "An NPC"), T("La flecha te lleva hasta él", "The arrow takes you there") },
        { "INV_Misc_Key_10", T("Una mazmorra o un jefe", "A dungeon or a boss"), T("Abre su ficha con el botín", "Opens its card with the loot") }, { "INV_Misc_Bag_10", T("Un objeto o una receta", "An item or a recipe"), T("Dice de dónde sale", "Tells where it comes from") },
        { "INV_Misc_Gear_01", T("Un ajuste", "A setting"), T("Lo abre en Opciones", "Opens it in Options") } }) do
        c:Fila({ icono = Ic(x[1]), nombre = x[2], detalle = x[3] })
      end
      c:Parrafo(C.GRIS .. L"Escribe al menos 3 letras." .. C.FIN)
      return
    end
    if res.n == 0 then
      c:Parrafo(C.BLANCO .. T("No encuentro «", "Nothing found for \"") .. texto .. T("».", "\".") .. C.FIN .. "\n" .. T("Prueba con menos letras, con una sola palabra o con el número de la misión.", "Try fewer letters, a single word or the quest number."))
      return
    end
    local b = { { T("Todo ", "All ") .. res.n, function() filtro = nil; ArribaDelTodo(v); v.Refrescar() end, filtro == nil } }
    for _, g in ipairs(GRUPOS) do local n = #(res[g[1]] or {}); if n > 0 then b[#b + 1] = { ({ mision = L"Misiones", pnj = L"PNJ", mazmorra = T("Mazm.", "Dung."), catalogo = T("Objetos", "Items"), ajuste = L"Ajustes" })[g[1]] .. " " .. n, function() filtro = g[1]; ArribaDelTodo(v); v.Refrescar() end, filtro == g[1] } end end
    if #b > 2 then
      if #b > 4 then local b2 = {}; while #b > 3 do table.insert(b2, 1, table.remove(b)) end; c:Botones(b, 22); c:Hueco(3); c:Botones(b2, 22) else c:Botones(b, 22) end
      c:Hueco(3)
    end
    for _, g in ipairs(GRUPOS) do
      local l = res[g[1]] or {}
      if #l > 0 and (not filtro or filtro == g[1]) then
        local tope = filtro and 100 or 6
        c:Grupo(g[2], tostring(#l) .. (g[1] == "catalogo" and #l == 100 and "+" or ""), #l > tope and function() filtro = g[1]; ArribaDelTodo(v); v.Refrescar() end or nil)
        for i = 1, math.min(tope, #l) do
          local e = l[i]
          local icono = g[3]
          local objeto
          if g[1] == "mazmorra" then icono = e.jefe and "INV_Misc_Head_Dragon_01" or icono
          elseif g[1] == "catalogo" then
            icono = ICATA[e.tipo or ""] or icono
            if e.id and (e.tipo == "Botín" or e.tipo == "Material" or (e.objetos and #e.objetos == 1)) then objeto = tonumber(e.id) end
          end
          c:Fila({ icono = objeto and V.IconoObjeto(objeto) or Ic(icono), objeto = objeto, nombre = e.n, detalle = e.d or L(S.CAB[g[1]]), destino = e.wp, dato = not e.wp and (GL.TonoTexto103() .. L(S.IR[g[1]]) .. C.FIN) or nil, arribaDato = true, detalleAncho = true, ayudaTitulo = e.n, ayudaTexto = e.d,
            alPulsar = function() S.Abrir(e) end })
        end
        if #l > tope then c:Fila({ nombre = GL.TonoTexto103() .. T("Ver los ", "Show all ") .. #l .. C.FIN, alto = 24, alPulsar = function() filtro = g[1]; ArribaDelTodo(v); v.Refrescar() end }) end
      end
    end
  end,
}) end
