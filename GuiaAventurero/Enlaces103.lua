-- Enlaces103.lua (10.2.4): lo que une unas secciones con otras.
--  · GL.FuenteObjeto103(id): qué jefe de qué mazmorra o banda suelta un objeto, según el botín que ya trae la guía.
--  · GL.AbrirFuente103(f): abre su ficha en ese jefe.
--  · Atrás: al pasar de una sección a otra se recuerda la pestaña, lo elegido y la altura; la flecha de la cabecera vuelve.
--  · Al reconectar, la sección abierta vuelve con su pestaña y lo que tenías elegido.
-- No consulta al servidor ni escucha el combate. Creado por JKRiveroF.
local _, GL = ...
if type(GL) ~= "table" or not GL.V103 then return end
local V, C = GL.V103, GL.colores
local T = V.T
local function DB() return type(GuiaAventureroDB) == "table" and GuiaAventureroDB or {} end

------------------------------------------------------------------------
-- De qué jefe sale un objeto
------------------------------------------------------------------------
local indice
local function Indexar()
  indice = {}
  local function Meter(m, banda)
    for i, j in ipairs(GL.JefesVisibles976(m.clave or m.n)) do
      for _, o in ipairs(j.botin or {}) do
        local id = type(o) == "table" and tonumber(o.id)
        if id and not o.mision977 then
          indice[id] = indice[id] or {}
          table.insert(indice[id], { m = m, banda = banda, jefe = j, i = i })
        end
      end
    end
  end
  for _, m in ipairs(GL.TodasMazmorras103 and GL.TodasMazmorras103() or {}) do Meter(m, false) end
  for _, m in ipairs(GL.D94 and GL.D94.bandas or {}) do Meter(m, true) end
end
-- { m, banda, jefe, i } del primer sitio que lo suelta, o nil. Una mazmorra va antes que una banda.
function GL.FuenteObjeto103(id)
  if not indice then
    local ok, err = pcall(Indexar)
    if not ok then indice = {}; GL.Fallo("enlaces", err) end
  end
  local l = id and indice[tonumber(id)]
  return l and l[1], l
end
function GL.NombreJefe103(j) local n, raro = GL.NombreJefeVista103(j); return n .. (raro or "") end
function GL.AbrirFuente103(f)
  if not f then return false end
  if not f.banda then return GL.AbrirMazmorra(f.m.clave or f.m.n, f.jefe.nombreOriginal977 or f.jefe.n, f.jefe.npc) end
  DB().pestanaMaz = "bandas"
  GL.peticionFichaC = { clave = f.m.clave or f.m.n, tab = "jefes", jefe = f.i }
  return GL.AbrirModo("mazmorras")
end
-- La entrada de esa mazmorra o banda, para «Llévame»; nil si no se conocen sus coordenadas
function GL.EntradaFuente103(f)
  local e = f and f.m.e
  if type(e) ~= "table" or type(e.m) ~= "number" or type(e.x) ~= "number" or type(e.y) ~= "number" then return nil end
  local d = { m = e.m, x = e.x, y = e.y, z = f.banda and e.z or f.m.z or f.m.n, n = T("Entrada de ", "Entrance to ") .. f.m.n }
  return V.Valido(d) and d or nil
end

------------------------------------------------------------------------
-- Favoritos: mazmorras (por clave), objetos (por id) y recetas (por profesión y producto). Se guardan por personaje.
------------------------------------------------------------------------
V.ESTRELLA = GL.Icono("★")
local function Favoritos(tipo)
  local db = DB()
  if type(db.favoritos103) ~= "table" then db.favoritos103 = {} end
  if type(db.favoritos103[tipo]) ~= "table" then db.favoritos103[tipo] = {} end
  return db.favoritos103[tipo]
end
function GL.Favoritos103(tipo) return Favoritos(tipo) end
function GL.EsFavorito103(tipo, clave) return clave ~= nil and Favoritos(tipo)[clave] ~= nil end
function GL.CambiarFavorito103(tipo, clave, dato)
  if clave == nil then return end
  local f = Favoritos(tipo)
  if f[clave] ~= nil then f[clave] = nil else f[clave] = dato or true end
  if GL.alFavoritos103 then GL.alFavoritos103() end
end
-- La estrella de una ficha: def.estrella = V.Estrella("maz", clave)
function V.Estrella(tipo, clave, dato)
  if clave == nil then return nil end
  local si = GL.EsFavorito103(tipo, clave)
  return { si, function() GL.CambiarFavorito103(tipo, clave, dato) end, si and T("Quitar de favoritos", "Remove from favorites") or T("Añadir a favoritos", "Add to favorites"),
    T("Tus favoritos salen en Guía › Ahora.", "Your favorites show in Guide › Now.") }
end
-- Objetos favoritos que suelta una mazmorra o banda
function GL.FavoritosDe103(m)
  local r = {}
  for id in pairs(Favoritos("obj")) do
    local _, l = GL.FuenteObjeto103(id)
    for _, f in ipairs(l or {}) do if (f.m.clave or f.m.n) == (m.clave or m.n) then r[#r + 1] = id; break end end
  end
  return r
end

------------------------------------------------------------------------
-- Atrás, y dónde estabas al reconectar
------------------------------------------------------------------------
-- Una foto es { modo, tab, px, sel }: sel la da y la recibe def.memoria de cada vista, con datos que se pueden guardar.
local pila, volviendo = {}, false
local TOPE = 12
local function Foto()
  local modo = DB().modo
  if type(modo) ~= "string" then return nil end
  local f, v = { modo = modo }, V.vistas[modo]
  if v and v.s then
    f.tab = v.s.tab
    f.px = type(v.s.px) == "table" and tonumber(v.s.px[v.s.tab or "_"]) or nil
    if v.def and v.def.memoria then
      local ok, sel = pcall(v.def.memoria)
      f.sel = ok and sel or nil
    end
  end
  return f
end
GL.Foto103 = Foto
local function Reponer(f)
  local v = V.vistas[f.modo]
  if not (v and v.s) then return end
  if v.def and v.def.memoria and type(f.sel) == "table" then pcall(v.def.memoria, f.sel, f) end
  if f.tab and not (v.def and v.def.reponeTab) then
    v.s.tab = f.tab
    if type(v.s.px) ~= "table" then v.s.px = {} end
    v.s.px[f.tab] = f.px
    if v.def and v.def.alIr then pcall(v.def.alIr, v, f.tab) end
  end
  v.Refrescar()
end
-- La llama AbrirModo cuando ya se ha cambiado de sección, con la foto de la de antes
function GL.Recordar103(f)
  if volviendo or not f or f.modo == DB().modo then return end
  pila[#pila + 1] = f
  if #pila > TOPE then table.remove(pila, 1) end
  if GL.PintarSeccion103 then GL.PintarSeccion103(DB().modo) end
end
function GL.HayAtras103() return pila[#pila] end
function GL.Atras103()
  local f = table.remove(pila)
  if not f then return false end
  volviendo = true
  local ok, r = pcall(GL.AbrirModo, f.modo)
  volviendo = false
  if ok and r then
    local bien, err = pcall(Reponer, f)
    if not bien then GL.Fallo("atrás", err) end
  end
  if GL.PintarSeccion103 then GL.PintarSeccion103(DB().modo) end
  return ok and r
end
-- El botón, a la izquierda del nombre de la sección. Devuelve lo que hay que correr el nombre.
local boton
function GL.PintarAtras103(conXP)
  local ui = GL.ui
  if not (ui and ui.seccion and GL.frame) then return 0 end
  if conXP == nil then local xp = _G.GuiaAventureroBarraXP; conXP = xp and xp:IsShown() end
  local f = pila[#pila]
  if not boton then
    if not f then return 0 end
    boton = GL.CrearBoton(GL.frame, "", function() GL.Atras103() end, nil, 18)
    boton:SetWidth(20)
    local t = boton:CreateTexture(nil, "ARTWORK")
    t:SetTexture("Interface\\AddOns\\GuiaAventurero\\Iconos\\izquierda")
    t:SetVertexColor(0.86, 0.87, 0.93)
    t:SetPoint("TOPLEFT", boton, "TOPLEFT", 4, -3); t:SetPoint("BOTTOMRIGHT", boton, "BOTTOMRIGHT", -4, 3)
    boton:HookScript("OnEnter", function(self)
      local a = pila[#pila]
      if not (a and GameTooltip) then return end
      GameTooltip:SetOwner(self, "ANCHOR_BOTTOMRIGHT")
      GameTooltip:SetText(T("Atrás", "Back"), 1, 0.82, 0)
      GameTooltip:AddLine(T("Vuelve a ", "Back to ") .. GL.NombreSeccion103(a.modo) .. T(", donde lo dejaste.", ", where you left it."), 1, 1, 1, true)
      GameTooltip:Show()
    end)
    boton:HookScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    ui.atras103 = boton
  end
  GL.Mostrar(boton, f ~= nil)
  if not f then return 0 end
  boton:ClearAllPoints()
  boton:SetPoint("TOPLEFT", GL.frame, "TOPLEFT", GL.IZQ, conXP and -25 or -11)
  return 25
end

-- Al salir se apunta la sección abierta; al entrar, vuelve con su pestaña y lo elegido (la sección ya la abre la guía)
local ev = CreateFrame("Frame")
GL.Evento(ev, "PLAYER_LOGOUT")
ev:SetScript("OnEvent", function()
  local ok, f = pcall(Foto)
  if type(GuiaAventureroDB) == "table" then GuiaAventureroDB.vista103 = ok and f or nil end
end)
function GL.Reanudar103()
  local f = DB().vista103
  DB().vista103 = nil
  if type(f) ~= "table" or f.modo ~= DB().modo or type(f.tab) ~= "string" then return end
  if f.modo == "guia" then return end   -- la Guía elige su pestaña por lo que toca ahora
  Reponer(f)
end

------------------------------------------------------------------------
-- Enlaces a la ruta, a una profesión y a una reputación
------------------------------------------------------------------------
-- Dónde se coge una misión según tu ruta: destino, sección, paso e índice; nil si la ruta no pasa por ella
local pasos, entregas, pasosDe
local function LeerPasos()
  if pasosDe ~= GL.RUTA then
    pasos, entregas, pasosDe = {}, {}, GL.RUTA
    for s, sec in ipairs(GL.RUTA and GL.RUTA.secciones or {}) do
      for p, paso in ipairs(sec.pasos or {}) do
        for i, d in ipairs(paso.wp or {}) do
          local id = d.a == "A" and tonumber(d.q)
          if id and not pasos[id] then pasos[id] = { d, s, p, i } end
          local e = d.a == "T" and d.m and tonumber(d.q)
          if e and not entregas[e] then entregas[e] = d end
        end
      end
    end
  end
end
function GL.PasoMision103(q)
  LeerPasos()
  local x = pasos[tonumber(q) or 0]
  if x then return x[1], x[2], x[3], x[4] end
end
-- Dónde se entrega, si tu ruta lo sabe
function GL.EntregaRuta103(q)
  LeerPasos()
  local d = entregas[tonumber(q) or 0]
  return d and V.Valido(d) and d or nil
end
-- Lo que abre un objeto que no sale de un jefe: { texto, función, ayuda } de su profesión o de su reputación, o nil
function GL.EnlaceVia103(id, bando)
  local rutas = GL.N60 and GL.N60.MotoresEquipo and GL.N60.MotoresEquipo.RutasEquipo60
  if not (rutas and id) then return nil end
  for _, o in ipairs(rutas.Leer(id) or {}) do
    if not o.bando or not bando or o.bando == bando then
      if o.via == "fabricar" and o.profesion and GL.AbrirProfesion976 then
        for _, p in ipairs(GL.N60.Profesiones and GL.N60.Profesiones.LISTA or {}) do
          if p.skill == o.profesion and GL.NivelProfesion and GL.NivelProfesion({ skill = p.skill }) then
            return { T(p.es, p.en), function() GL.AbrirProfesion976(p.skill) end, T("Abre tu plan de esta profesión.", "Opens your plan for this profession.") }
          end
        end
      elseif o.faccion and GL.AbrirFaccion then
        return { T("Ver la reputación", "View reputation"), function() if GL.AbrirReputacion103 then GL.AbrirReputacion103(o.faccion) else GL.AbrirFaccion(o.faccion) end end,
          T("Cómo subirla y qué da.", "How to raise it and what it gives.") }
      end
    end
  end
end
-- El mapa de la mazmorra con un jefe elegido
function GL.VerJefeEnMapa103(abrir, j)
  abrir()
  local f = GL._mapaMazmorra and GL._mapaMazmorra()
  if f and j then
    f.jefeSel, f.traer103 = j.n, true
    if f.grande and f.lado103 and f.PintarLado103 then pcall(f.PintarLado103) end
  end
end
