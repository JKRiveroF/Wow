-- VistaOpciones103.lua (10.2.4): Automatismos con interruptores y Novedades en corto.
--  · Automatismos: Automático o Lo hago yo arriba; debajo, un interruptor por cada cosa que la guía hace sola.
--  · Novedades: lo más nuevo en tres líneas con su icono; el resto y las versiones anteriores, plegados.
-- Los datos son los de Opciones.lua y Novedades.lua. Creado por JKRiveroF.
local _, GL = ...
if type(GL) ~= "table" or not GL.PonerVista103 then return end
local V, C, L = GL.V103, GL.colores, GL.L
local T = V.T
local function Ic(n) return "Interface\\Icons\\" .. n end
local function DB() return GuiaAventureroDB or {} end

------------------------------------------------------------------------
-- Automatismos
------------------------------------------------------------------------
local A = GL.Auto103
local ICO = { auto = "Ability_Rogue_Sprint", autoDestino = "Ability_Hunter_SniperShot", autoMisiones = "INV_Misc_Note_01", autoHechizos = "INV_Misc_Book_09", autoRecetas = "INV_Scroll_03", autoVender = "INV_Misc_Coin_02", autoReparar = "Trade_BlackSmithing", autoTalentos = "Ability_Marksmanship" }
local GUIA = { "auto", "autoDestino", "autoTalentos" }   -- los que elige el tutorial
if A then
local ICONO_AUTO = { Pasos = "INV_Misc_Map_01", Misiones = "INV_Misc_Note_01", Instructores = "INV_Misc_Book_09", Vendedor = "INV_Misc_Coin_01", Talentos = "Ability_Marksmanship" }
GL.PonerVista103("automatismos", {
  ficha = function(v)
    local n, total = 0, 0
    for _, g in ipairs(A.AUTOS) do for _, a in ipairs(g[2]) do total = total + 1; if A.Encendido(a[1]) then n = n + 1 end end end
    local todo, nada = true, true
    for _, k in ipairs(GUIA) do if A.Encendido(k) then nada = false else todo = false end end
    local function Modo(si) return function() for _, k in ipairs(GUIA) do A.Poner(k, si) end; if GL.ProgramarSync then GL.ProgramarSync() end; v.Refrescar() end end
    return { icono = Ic("INV_Misc_Gear_01"), titulo = todo and L"Automático" or nada and L"Lo hago yo" or T("A tu medida", "Your own mix"), info = n .. L" de " .. total .. T(" encendidos", " on"),
      gris = todo and L"La guía avanza sola, mueve la flecha al llegar y pone tus talentos al subir de nivel." or nada and L"Tú pulsas «Siguiente», eliges adónde va la flecha y pones los talentos." or T("Cámbialos uno a uno aquí debajo.", "Change them one by one below."),
      barra = { n, total, GL.COLOR.verde },
      boton = { L"Automático", Modo(true), L"La guía avanza y pone los talentos", todo, false }, boton2 = { L"Lo hago yo", Modo(false), L"Tú avanzas y pones los talentos", nada, false } }
  end,
  cuerpo = function(v, c)
    for _, g in ipairs(A.AUTOS) do
      c:Grupo(L(g[1]), nil, nil, nil, nil, nil, Ic(ICONO_AUTO[g[1]] or "INV_Misc_Gear_01"))
      for _, a in ipairs(g[2]) do
        local on = A.Encendido(a[1])
        c:Fila({ icono = Ic(ICO[a[1]] or "INV_Misc_Gear_01"), gris = not on, ladoIcono = 24, alto = 32, nombre = (on and "" or C.GRIS) .. L(a[2]) .. (on and "" or C.FIN), interruptor = on, ayudaTitulo = L(a[2]), ayudaTexto = L(a[3]), alPulsar = function() A.Poner(a[1], not A.Encendido(a[1])); v.Refrescar() end })
        c:Parrafo(C.GRIS .. L(a[3]) .. C.FIN, 10)
      end
    end
    c:Hueco(2)
    c:Botones({ { L"Apagar todos", function() for _, g in ipairs(A.AUTOS) do for _, a in ipairs(g[2]) do A.Poner(a[1], false) end end; v.Refrescar() end, false, L"Apaga los automatismos de esta lista. Los de Ajustes se configuran por separado." } }, 23)
  end,
}) end

------------------------------------------------------------------------
-- Novedades
------------------------------------------------------------------------
local N = GL.Novedades103
local abierta, cuantas = nil, 8
local function Grupos(c, n)
  for _, g in ipairs(n.grupos) do
    local t = {}
    if g.t then t[1] = GL.TonoTexto103() .. g.t .. C.FIN end
    for i = 1, #g do t[#t + 1] = C.GRIS .. "·" .. C.FIN .. " " .. (GL.Simbolos and GL.Simbolos(g[i]) or g[i]) end
    c:Parrafo(table.concat(t, "\n"), 10)
  end
end
if N then GL.PonerVista103("novedades", {
  crear = function(v)
    v.panel:HookScript("OnShow", function() abierta, cuantas = nil, 8; if type(v.s.px) == "table" then v.s.px["_"] = nil end end)
  end,
  ficha = function()
    local n = N.Lista[1]
    return { icono = Ic("INV_Misc_Book_09"), titulo = T("Guía del Aventurero", "Adventurer's Guide"), info = T("Versión ", "Version ") .. n.v, gris = N.Ver(n).resumen, ayudaTitulo = T("Creado por JKRiveroF", "Created by JKRiveroF"), ayudaTexto = L"versión " .. GL.VERSION }
  end,
  cuerpo = function(v, c)
    local n = N.Ver(N.Lista[1])
    c:Grupo(T("Lo más nuevo", "What's new"))
    for _, d in ipairs(n.destacados or {}) do
      c:Fila({ icono = Ic(d[1]), nombre = d[2], alto = 36, ladoIcono = 26, ayudaTitulo = d[2], ayudaTexto = d[3] })
      c:Parrafo(C.GRIS .. d[3] .. C.FIN, 10)
    end
    local function Plegado(clave, nombre, detalle, dentro)
      c:Fila({ nombre = nombre, detalle = detalle, detalleAncho = true, dato = GL.TonoTexto103() .. (abierta == clave and "–" or "+") .. C.FIN, arribaDato = true, activa = abierta == clave, alto = detalle and 36 or 26, ayudaTexto = detalle, alPulsar = function() abierta = abierta ~= clave and clave or nil; v.Refrescar() end })
      if abierta == clave then Grupos(c, dentro) end
    end
    Plegado("todo", T("Todos los cambios de esta versión", "Every change in this version"), nil, n)
    c:Grupo(T("Versiones anteriores", "Previous versions"), tostring(#N.Lista - 1))
    local puestas = 0
    for i = 2, #N.Lista do
      local x = N.Lista[i]
      if GL.ingles and not x.en then c:Parrafo(C.GRIS .. "Older versions: only in Spanish, in NOVEDADES.txt." .. C.FIN); puestas = nil; break end
      if puestas >= cuantas then break end
      puestas = puestas + 1
      Plegado(x.v, x.v, N.Ver(x).resumen, N.Ver(x))
    end
    if puestas and puestas < #N.Lista - 1 then c:Botones({ { T("Ver más versiones", "Show more versions"), function() cuantas = cuantas + 20; v.Refrescar() end } }, 23) end
    c:Parrafo(C.GRIS .. T("Creado por JKRiveroF", "Created by JKRiveroF") .. C.FIN)
  end,
}) end

------------------------------------------------------------------------
-- Ajustes: categorías con su icono arriba, y debajo una fila por ajuste con su icono y su interruptor
------------------------------------------------------------------------
local J = GL.Ajustes103
local CATEGORIA = { basico = "INV_Misc_Note_01", general = "INV_Misc_Gear_01", aspecto = "INV_Misc_Gem_Variety_02", paso = "INV_Misc_Map_01", flecha = "Ability_Hunter_SniperShot",
  avisos = "Spell_Holy_BorrowedTime", efectos = "Spell_Holy_MagicalSentry", datos = "INV_Misc_Book_09" }
local ICONO = {
  idioma = "INV_Misc_Book_11", escala = "INV_Misc_Spyglass_03", alphaVentana = "Spell_Magic_LesserInvisibilty", alphaRaton = "Spell_Nature_Invisibilty", tamano = "INV_Misc_Note_02",
  bloqueada = "INV_Misc_Key_03", discretoCombate = "Ability_Stealth", minimapa = "INV_Misc_Map02", sonidos = "INV_Misc_Drum_01", bienvenida = "INV_Misc_Food_15", xpEnCombate = "Ability_DualWield",
  imanes = "INV_Misc_StoneTablet_05", rangosBarras = "INV_Misc_Book_08", rangosAuto = "INV_Misc_Book_07", modoMazmorra = "INV_Misc_Key_14", mapaModoMazmorra = "INV_Misc_Map_01", modoCampo = "INV_BannerPVP_02",
  tema = "INV_Misc_Gem_Variety_01", marco = "INV_Misc_StoneTablet_02", estiloVentana = "INV_Misc_StoneTablet_08", fuentePaso = "INV_Inscription_Tradeskill01", fuenteContorno = "INV_Feather_05",
  barraXP = "Spell_Holy_InnerFire", degradado = "INV_Fabric_Purple_01", retratoCabecera = "INV_Misc_Head_Human_01", escudo = "INV_Shield_06", insignias = "INV_Misc_Bell_01", ayudasEstilo = "INV_Misc_QuestionMark",
  compactoEstilo = "INV_Misc_Note_02", daltonico = "INV_Misc_Eye_01", muneco = "INV_Chest_Plate06", tarjetaTramo = "Trade_BlackSmithing", recoleccion = "Trade_Herbalism",
  tamTexto = "INV_Feather_05", estiloRuta = "INV_Misc_Map_01", recompensa = "INV_Misc_Coin_02", retrato = "INV_Misc_Head_Dwarf_01", autoSeguimiento = "INV_Misc_Note_01", recalcular = "INV_Misc_PocketWatch_01",
  llegada60 = "Spell_Holy_BlessingOfStrength", farmeo = "INV_Sword_27", iconosPaso = "INV_Misc_PocketWatch_02", resumenSeccion = "INV_Scroll_03", calidad = "INV_Misc_Gem_Sapphire_02",
  flecha = "INV_Misc_Spyglass_02", verFlecha = "Ability_Hunter_SniperShot", estiloFlecha = "INV_Misc_PocketWatch_01", pines = "INV_Misc_Map_01", rutaMapa = "Ability_Rogue_Sprint", flechaColor = "INV_Misc_Gem_Variety_02",
  anillo = "INV_Jewelry_Ring_03", flechaCrece = "Spell_Nature_EnchantArmor", alturaFlecha = "INV_Misc_Lantern_01", brilloFlecha = "Spell_Holy_HolyBolt", marca = "INV_Misc_Rune_01", marcaPantalla = "INV_Misc_Gem_Topaz_01",
  minimapaDestinos = "INV_Misc_Map02", objetoMision = "INV_Misc_Bag_10", seccionMapa = "INV_Misc_Map_01", zonasMision = "INV_Misc_Map02",
  avisos = "INV_Misc_Bell_01", instructor = "INV_Misc_Book_09", comparador = "INV_Chest_Chain_05", avisoMejora = "Ability_Warrior_BattleShout", autoReparar = "Trade_BlackSmithing", ahorro = "Ability_Mount_RidingHorse",
  reservaOro = "INV_Misc_Coin_02", barraBuffs = "Spell_Holy_WordFortitude", grupo = "INV_Misc_GroupLooking", infoContextual = "INV_Misc_Note_01", materialesRutaR3 = "INV_Fabric_Linen_01", paradaRutaR17 = "INV_Misc_Rune_01",
  pildoras = "INV_Misc_Bell_01", avisosFuera = "INV_Misc_Bell_01", avisoObjetivo = "Spell_ChargePositive", avisoObjetivoTam = "Spell_ChargePositive",
  animaciones = "Spell_Nature_WispSplode", celebracion = "Spell_Holy_SummonLightwell", confeti = "INV_Misc_MissileSmall_Purple", brilloBarra = "Spell_Holy_HolyBolt", atenuar = "Spell_Shadow_Twilight",
  tarjetaSeccion = "INV_Misc_Note_02", xpFlotante = "Spell_Holy_InnerFire",
  pEquitacion = "Ability_Mount_RidingHorse", pMontura = "Ability_Mount_WhiteTiger", pDoble = "INV_Misc_Book_08", copiar = "INV_Misc_GroupLooking", traspaso = "INV_Letter_15", editor = "INV_Scroll_03",
  respaldo = "INV_Box_01", tutorial = "INV_Misc_Book_11", cargarAlAbrir = "INV_Misc_PocketWatch_02",
}
GL.IconoAjuste103 = function(k) return Ic(ICONO[k] or "INV_Misc_Gear_01") end
local texto, caja, marcado, masAjustes = "", nil, nil, {}
-- Las piezas con título propio (tema, copiar, editor…): el título pasa a la fila con icono y ellas suben a su sitio
local PIEZA = { tema = { 14 }, copiar = { 14 }, traspaso = { 14 }, editor = { 14 }, respaldo = { 0, true } }

local function Etiqueta(ctl, k) return (GL.EtiquetaAjuste and GL.EtiquetaAjuste(k)) or rawget(ctl, "etiqueta") or k end
local function Poner(v, c, ctl, k)
  local ico, nombre = Ic(ICONO[k] or "INV_Misc_Gear_01"), Etiqueta(ctl, k)
  local activa = marcado == k
  if rawget(ctl, "bola") then   -- interruptor
    local on = ctl.leerRC2() and true or false
    c:Fila({ icono = ico, gris = not on, ladoIcono = 24, alto = 32, nombre = (on and "" or C.GRIS) .. nombre .. (on and "" or C.FIN), interruptor = on, activa = activa, ver = activa, ayudaTitulo = nombre, ayudaTexto = ctl.ayuda103,
      alPulsar = function() ctl.escribirRC2(not on); if ctl.Actualizar then ctl.Actualizar() end; v.Refrescar() end })
  elseif rawget(ctl, "deslizador") then   -- el nombre y el valor en la fila, y la barra dentro
    local y, m = c.y, ctl.deslizador
    local valor
    ctl.alPintar103 = function(t) valor = t; if ctl.fila103 then ctl.fila103.dato:SetText(t) end end
    ctl.fila103 = nil
    ctl.Actualizar()
    local f = c:Fila({ icono = ico, ladoIcono = 24, alto = 40, nombre = nombre, detalle = " ", dato = (valor or "") .. "      ", arribaDato = true, activa = activa, ver = activa, ayudaTitulo = nombre, ayudaTexto = "" })
    f.dato:SetText(valor or "")
    ctl.fila103 = f
    local fin = c.y
    c.y = y + 21
    c:Marco(m, 14, 38, c.ancho - 48)
    m:SetFrameLevel(f:GetFrameLevel() + 3)
    if m:GetThumbTexture() then m:GetThumbTexture():SetVertexColor(GL.TonoMarca103()) end
    c.y = fin
  elseif rawget(ctl, "opciones103") or k == "estiloRuta" and GL._estilosRuta then
    c:Fila({ icono = ico, ladoIcono = 24, alto = 32, nombre = nombre, activa = activa, ver = activa, ayudaTitulo = nombre, ayudaTexto = "" })
    local l, elegido = {}, nil
    if k == "estiloRuta" then
      elegido = DB().estiloRuta or "normal"
      for _, e in ipairs(GL._estilosRuta) do l[#l + 1] = { L(e.n), function() DB().estiloRuta = e.id; ctl.Actualizar(); if GL.Refrescar then GL.Refrescar() end; v.Refrescar() end, e.id == elegido, L(e.d), nil, nil, marcaTema = true } end
    else elegido = ctl.leerRC2() end
    for _, o in ipairs(ctl.opciones103 or {}) do l[#l + 1] = { L(o[2]), function() ctl.escribirRC2(o[1]); if ctl.Actualizar then ctl.Actualizar() end; v.Refrescar() end, o[1] == elegido, nil, nil, nil, marcaTema = true } end
    c:Botones(l, 22)
  else
    local p = PIEZA[k]
    if ctl.Actualizar then ctl.Actualizar() end
    if p then
      c:Fila({ icono = ico, ladoIcono = 24, alto = 32, nombre = (ctl.titulo103 or nombre):gsub("\n.*", ""), activa = activa, ver = activa, ayudaTexto = "" })
      if p[2] then ctl.titulo103 = nombre; ctl.texto:SetText((tostring(ctl.texto:GetText() or ""):match("\n(.*)") or "")) else ctl.texto:SetAlpha(0) end
      c.y = c.y - p[1]
    else c:Hueco(6) end
    c:Marco(ctl, (ctl.altoFila or 40))
    if not p and ctl.Actualizar then ctl.Actualizar() end   -- la auditoría solo se pinta cuando ya se ve
  end
  if activa then marcado = nil end
end

if J then
  function J.Buscar(clave)   -- desde el buscador o un aviso: su categoría, y la fila marcada
    for _, t in ipairs(J.PESTANAS) do for i, k in ipairs(t.claves) do if k == clave then DB().pestanaAjustes = t.id; if i > (t.basicas or 99) then masAjustes[t.id] = true end end end end
    marcado, texto = clave, ""
  end
  local function Lista(t)
    local puestas, orden = {}, {}
    for i, k in ipairs(t.claves) do orden[k] = i end
    if t.id == "datos" and J.Auditoria then J.Auditoria() end
    local lista = J.Controles()
    local enOtra = {}
    if t.id == "general" then for _, p in ipairs(J.PESTANAS) do for _, k in ipairs(p.claves) do enOtra[k] = true end end end
    for i, ctl in ipairs(lista) do
      local k = rawget(ctl, "claveOpcion")
      if not J.QUITADOS[k or ""] and not rawget(ctl, "oculto") and (orden[k or ""] or (t.id == "general" and k and not enOtra[k])) then puestas[#puestas + 1] = { ctl = ctl, k = k, o = orden[k] or 100 + i } end
    end
    table.sort(puestas, function(a, b) return a.o < b.o end)
    return puestas
  end
  local function Todas()
    local l = {}
    for _, t in ipairs(J.PESTANAS) do for _, x in ipairs(Lista(t)) do l[#l + 1] = x end end
    return l
  end
  GL.PonerVista103("opciones", {
    crear = function(v)
      v.panel:HookScript("OnHide", function() if texto ~= "" then texto = ""; if caja then caja.Poner("") end end end)
    end,
    antes = function(v)
      local b = DB().ajusteBuscado
      if b then DB().ajusteBuscado = nil; J.Buscar(b); if caja then caja.Poner("") end; if type(v.s.px) == "table" then v.s.px["_"] = nil end end
    end,
    fijo = function(v, c)
      local l = { { "basico", L(J.BASICO.nombre), Ic(CATEGORIA.basico), L(J.BASICO.desc) } }
      for _, t in ipairs(J.PESTANAS) do l[#l + 1] = { t.id, L(t.nombre), Ic(CATEGORIA[t.id] or CATEGORIA.general), L(t.desc) } end
      c:Fichas(l, texto == "" and J.Elegida().id or nil, function(id)
        DB().pestanaAjustes = id
        if texto ~= "" then texto = ""; caja.Poner("") end
        if type(v.s.px) == "table" then v.s.px["_"] = nil end
        v.Refrescar()
      end, 4)
      if not caja then caja = V.CajaBuscar(c.cuerpo, T("Buscar un ajuste", "Search a setting"), function(t) if t ~= texto then texto = t; if type(v.s.px) == "table" then v.s.px["_"] = nil end; v.Programar() end end) end
      c:Marco(caja, 30)
    end,
    pie = function()
      if texto ~= "" then return nil end
      local t = J.Elegida()
      local r = { { T("Restablecer «", "Reset “") .. L(t.nombre) .. T("»", "”"), function()
        local l = {}
        for _, x in ipairs(Lista(t)) do l[#l + 1] = x.ctl end
        J.Restablecer(t, l)
      end, L"Vuelve a los valores de serie solo los ajustes de esta pestaña. Pide confirmación. No toca el idioma, los datos copiados ni la copia de seguridad." } }
      if t.id == "basico" or t.id == "general" then r[2] = { T("Restablecer ventana", "Reset window"), J.Ventana, L"Restablecer posición y tamaño de la ventana" } end
      return r
    end,
    cuerpo = function(v, c)
      if texto ~= "" then
        local busca, n = GL.Plano103(texto), 0
        for _, x in ipairs(Todas()) do
          if GL.Plano103(Etiqueta(x.ctl, x.k)):find(busca, 1, true) then n = n + 1; Poner(v, c, x.ctl, x.k) end
        end
        if n == 0 then c:Parrafo(C.GRIS .. T("Ningún ajuste con ese nombre.", "No setting with that name.") .. C.FIN) end
        return
      end
      local t = J.Elegida()
      local l, resto = Lista(t), {}
      for _, x in ipairs(l) do if x.o > (t.basicas or 99) then resto[#resto + 1] = x else Poner(v, c, x.ctl, x.k) end end
      if #resto > 0 then
        local ver = masAjustes[t.id]
        c:Hueco(3)
        c:Grupo(T("Más ajustes", "More settings"), #resto .. GL.TonoTexto103() .. (ver and "   –" or "   +") .. C.FIN, function() masAjustes[t.id] = not ver; v.Refrescar() end, nil, nil, nil, Ic(CATEGORIA[t.id]))
        if ver then for _, x in ipairs(resto) do Poner(v, c, x.ctl, x.k) end end
      end
    end,
  })
end
