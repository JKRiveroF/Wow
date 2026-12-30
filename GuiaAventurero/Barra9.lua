-- Barra9.lua (9.0): lo que va en la barra lateral y en toda la ventana.
--  · Contadores en los iconos: rojo urgente, amarillo útil, verde oportunidad; al pasar el ratón dice qué es.
--  · Buscador (lupa): misiones, PNJ, objetos de misión, mazmorras y ajustes a la vez, por tipo.
--  · Icono Grupo: solo en grupo; en qué paso va cada compañero con la guía y las misiones que compartís.
--  · Modo daltónico (rojo-verde o azul-amarillo) y el tutorial de la 9.0 (tres pantallas).
--  · /ga memoria: cuánto ocupa el addon y qué secciones están cargadas.
-- Creado por JKRiveroF.

local _, GL = ...
if type(GL) ~= "table" or not GL.colores then return end
local L = GL.L
local C = GL.colores
local PLANTILLA = BackdropTemplateMixin and "BackdropTemplate" or nil
local function DB() return GuiaAventureroDB or {} end
local function Si(k) return DB()[k] ~= false end
local function Num(v) v = (GL.Seguro and GL.Seguro(v)) or v; return type(v) == "number" and v or nil end
local function Nivel() return Num(UnitLevel and UnitLevel("player")) or 1 end
local function Minus(s)
  if GL.NormalizarBusqueda97 then return GL.NormalizarBusqueda97(s) end
  if type(s) ~= "string" then return "" end
  for a,b in pairs({["á"]="a",["é"]="e",["í"]="i",["ó"]="o",["ú"]="u",["ü"]="u",["ñ"]="n",["Á"]="a",["É"]="e",["Í"]="i",["Ó"]="o",["Ú"]="u",["Ü"]="u",["Ñ"]="n"}) do s=s:gsub(a,b) end
  return s:lower():match("^%s*(.-)%s*$")
end
GL.Plano103 = Minus   -- sin mayúsculas ni tildes, también para el buscador de Ajustes

------------------------------------------------------------------------
-- Contadores
------------------------------------------------------------------------
local COL_CONT = { urgente = { 0.85, 0.20, 0.18 }, util = { 0.95, 0.70, 0.10 }, oportunidad = { 0.20, 0.70, 0.30 } }
GL.COLORES_CONTADOR = COL_CONT

local function Contador(b)
  if rawget(b, "gContador") then return b.gContador end
  local i = CreateFrame("Frame", nil, b)
  i:SetSize(15, 13)
  i:SetPoint("TOPRIGHT", b, "TOPRIGHT", 1, 1)
  i:SetFrameLevel((b:GetFrameLevel() or 1) + 6)
  i.fondo = i:CreateTexture(nil, "ARTWORK")
  i.fondo:SetAllPoints()
  i.texto = i:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  i.texto:SetPoint("CENTER", i, "CENTER", 0, 0)
  i:Hide()
  b.gContador = i
  if b.ayudaTexto ~= nil or b.ayudaTitulo ~= nil then b.ayudaBase = b.ayudaTexto or "" end
  return i
end

local function Poner(b, n, tipo, explica)
  if not b then return end
  local i = Contador(b)
  if b.ayudaBase == nil then b.ayudaBase = b.ayudaTexto or "" end
  if not n or n <= 0 or not Si("insignias") then
    i:Hide()
    b.ayudaTexto = b.ayudaBase
    return
  end
  local c = COL_CONT[tipo] or COL_CONT.util
  i.fondo:SetColorTexture(c[1], c[2], c[3], 1)
  i.texto:SetText(n > 9 and "9+" or tostring(n))
  i:SetWidth(n > 9 and 19 or 15)
  i:Show()
  b.ayudaTexto = (b.ayudaBase ~= "" and (b.ayudaBase .. "\n") or "") .. string.format("|cff%02x%02x%02x", c[1] * 255, c[2] * 255, c[3] * 255) .. n .. "|r  " .. (explica or "")
end

local function Boton(clave)
  local ui = GL.ui
  if not ui then return nil end
  for _, lista in ipairs({ ui.modos or {}, ui.lado or {} }) do
    for _, b in ipairs(lista) do if b.clave == clave then return b end end
  end
  return nil
end

local function MaterialesQueFaltan()
  local R = GL.RUTA
  if not (R and R.profesiones and GL.NivelProfesion and GL.BolsasProfesion975) then return 0 end
  local faltan = 0
  for _, prof in ipairs(R.profesiones) do
    local ok, nivel = pcall(GL.NivelProfesion, prof)
    if ok and nivel then
      for _, paso in ipairs(prof.pasos or {}) do
        if nivel >= paso.d and nivel < paso.h then
          for _, m in ipairs(GL.MaterialesTramo975(paso,nivel)) do
            if m.cantidad>0 then
              local tengo = GL.BolsasProfesion975(m.id)
              if tengo~=nil and tengo<m.cantidad then faltan=faltan+1 end
            end
          end
          break
        end
      end
    end
  end
  return faltan
end

local function MazmorrasANivel()
  if not GL.DatosMazmorras then return 0 end
  local ok, datos = pcall(GL.DatosMazmorras)
  if not ok or type(datos) ~= "table" then return 0 end
  local n, nv = 0, Nivel()
  for _, m in ipairs(datos) do if m.min <= nv and nv <= m.max and #(m.misiones or {}) > 0 then n = n + 1 end end
  return n
end

local function T103(es, en) return GL.ingles and en or es end
local cacheCont = { t = -100 }
local function Contadores()
  local ahora = (GetTime and GetTime()) or 0
  local db = DB()
  -- Guía: avisos urgentes (la cuenta la hace la tarjeta de avisos)
  local urg = GL._avisosUrgentes or 0
  Poner(Boton("guia"), (db.modo ~= "guia") and urg or 0, "urgente", urg == 1 and L"aviso urgente en la Guía" or L"avisos urgentes en la Guía")
  if ahora - cacheCont.t > 5 then
    cacheCont.t = ahora
    local okM, mat = pcall(MaterialesQueFaltan)
    cacheCont.mat = okM and mat or 0
    local okZ, maz = pcall(MazmorrasANivel)
    cacheCont.maz = okZ and maz or 0
  end
  -- 9.7.9.1 (Quini: «no se quita el icono del 4 de las profesiones»): como Personaje y Mazmorras, el número se quita al
  -- abrir Profesiones y solo vuelve si cambia (otro material que falte, otro tramo).
  local claveMat = tostring(cacheCont.mat)
  if db.modo == "oficios" then db.oficiosVista = claveMat end
  Poner(Boton("oficios"), (db.oficiosVista == claveMat) and 0 or cacheCont.mat, "util", cacheCont.mat == 1 and L"material que te falta para el tramo de tu profesión" or L"materiales que te faltan para el tramo de tus profesiones")
  local vistaMaz = db.mazVista == Nivel()
  if db.modo == "mazmorras" then db.mazVista = Nivel(); vistaMaz = true end
  Poner(Boton("mazmorras"), vistaMaz and 0 or cacheCont.maz, "oportunidad", cacheCont.maz == 1 and L"mazmorra de tu nivel con misiones" or L"mazmorras de tu nivel con misiones")
  -- 10.2.4: piezas a tu alcance que mejoran lo que llevas, de lo último calculado. El de JcJ cuenta lo suyo: honor,
  -- rango y reputación de campos de batalla.
  if GL.MejorasEquipo103 then
    local n = GL.MejorasEquipo103("equipojce") or 0
    Poner(Boton("equipojce"), db.modo == "equipojce" and 0 or n, "oportunidad", n == 1 and T103("mejora a tu alcance", "upgrade within reach") or T103("mejoras a tu alcance", "upgrades within reach"))
    local j = GL.MejorasEquipo103("equipojcj") or 0
    Poner(Boton("equipojcj"), db.modo == "equipojcj" and 0 or j, "oportunidad", j == 1 and T103("mejora a tu alcance", "upgrade within reach") or T103("mejoras a tu alcance", "upgrades within reach"))
  end
  -- Grupo: compañeros con la guía
  local b = GL._botonGrupo
  if b then
    local n = 0
    for _, c in pairs((GL.Companeros and GL.Companeros()) or {}) do if (((GetTime and GetTime()) or 0) - (c.t or 0)) < 180 then n = n + 1 end end
    Poner(b, n, "oportunidad", n == 1 and L"compañero con la guía" or L"compañeros con la guía")
  end
end

------------------------------------------------------------------------
-- Grupo
------------------------------------------------------------------------
local grupo = { filas = {} }
local function CrearGrupo()
  if grupo.panel or not GL.frame then return end
  local frame = GL.frame
  local p = CreateFrame("Frame", nil, frame)
  p:SetPoint("TOPLEFT", frame, "TOPLEFT", GL.IZQ, -GL.ARRIBA)
  p:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -GL.MARGEN, GL.ABAJO)
  p:Hide()
  grupo.panel = p
  grupo.titulo = GL.Texto(p, "GameFontNormalLarge")
  grupo.titulo:SetPoint("TOPLEFT", p, "TOPLEFT", 0, 0)
  grupo.titulo:SetText(L"Grupo")
  grupo.sub = GL.Texto(p, "GameFontHighlightSmall")
  grupo.sub:SetPoint("TOPLEFT", p, "TOPLEFT", 0, -22)
  grupo.cabMis = GL.Texto(p, "GameFontHighlightSmall")
  grupo.mis = GL.Texto(p, "GameFontHighlightSmall")
  grupo.nota = GL.Texto(p, "GameFontHighlightSmall")
  grupo.nota:SetPoint("BOTTOMLEFT", p, "BOTTOMLEFT", 0, 4)
  grupo.nota:SetPoint("BOTTOMRIGHT", p, "BOTTOMRIGHT", 0, 4)
  grupo.nota:SetText(C.GRIS .. L"Usa «Compartir tu paso con el grupo» (Ajustes › Avisos). Los compañeros sin el addon salen sin paso." .. C.FIN)
  grupo.avisar = GL.CrearBoton(p, L"Enviar mi paso ahora", function() if GL.EnviarGrupo then GL.EnviarGrupo() end end, nil, 20)
  grupo.avisar:SetWidth(150)
  if GL.CompartirMisionesGrupo then   -- 9.4
    grupo.compartir = GL.CrearBoton(p, L"Compartir misiones", function() GL.CompartirMisionesGrupo() end, nil, 20)
    grupo.compartir:SetWidth(150)
    grupo.compartir:SetPoint("LEFT", grupo.avisar, "RIGHT", 6, 0)
    GL.Ayuda(grupo.compartir, L"Compartir misiones", L"Comparte con el grupo las misiones de tu diario que algún compañero con la guía no lleva.")
  end
  local espera = 0
  p:SetScript("OnUpdate", function(_, dt) espera = espera + dt; if espera > 2 then espera = 0; pcall(GL.RefrescarGrupo) end end)
  GL.modos.grupo = { panel = p, refrescar = function() GL.RefrescarGrupo() end }
end

local function Miembros()
  local l = {}
  local n = Num(GetNumGroupMembers and GetNumGroupMembers()) or 0
  local raid = IsInRaid and IsInRaid()
  for i = 1, math.max(0, raid and n or (n - 1)) do
    local u = raid and ("raid" .. i) or ("party" .. i)
    local nombre = UnitName and UnitName(u)
    if nombre and nombre ~= (UnitName and UnitName("player")) then table.insert(l, { u = u, n = nombre, nivel = Num(UnitLevel and UnitLevel(u)) }) end
  end
  return l
end

function GL.RefrescarGrupo()
  local p = grupo.panel
  if not p or not p:IsShown() then return end
  local db = DB()
  local comp = (GL.Companeros and GL.Companeros()) or {}
  local ahora = (GetTime and GetTime()) or 0
  local miembros = Miembros()
  local con = 0
  for _, m in ipairs(miembros) do local c = comp[m.n]; if c and ahora - (c.t or 0) < 180 then con = con + 1 end end
  grupo.sub:SetText(C.GRIS .. (con + 1) .. L" de " .. (#miembros + 1) .. L" lleváis Guía del Aventurero" .. C.FIN)
  for _, f in ipairs(grupo.filas) do f:Hide() end
  local function Fila(i)
    local f = grupo.filas[i]
    if not f then
      f = CreateFrame("Frame", nil, p, PLANTILLA)
      f:SetHeight(34)
      GL.Caja(f, GL.COLOR.caja, GL.COLOR.cajaBorde)
      f.nivel = GL.Texto(f, "GameFontNormal")
      f.nivel:SetPoint("LEFT", f, "LEFT", 8, 0)
      f.nombre = GL.Texto(f, "GameFontHighlight")
      f.nombre:SetPoint("TOPLEFT", f, "TOPLEFT", 36, -5)
      f.paso = GL.Texto(f, "GameFontHighlightSmall")
      f.paso:SetPoint("TOPLEFT", f, "TOPLEFT", 36, -19)
      f.paso:SetPoint("RIGHT", f, "RIGHT", -46, 0)
      f.ir = GL.CrearBoton(f, L"Ir", function(self) local fila = self:GetParent(); if GL.IrACompanero then GL.IrACompanero(fila.unidad, fila.quien) end end, nil, 16, "accion")   -- 9.4
      f.ir:SetWidth(34)
      f.ir.texto:SetJustifyH("CENTER")
      f.ir:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -6, 4)
      GL.Ayuda(f.ir, L"Ir", L"La flecha te lleva a donde está tu compañero.")
      if f.paso.SetWordWrap then f.paso:SetWordWrap(false) end
      f.rel = GL.Texto(f, "GameFontHighlightSmall", "RIGHT")
      f.rel:SetPoint("TOPRIGHT", f, "TOPRIGHT", -8, -6)
      grupo.filas[i] = f
    end
    return f
  end
  local y = 42
  local function Pintar(i, nombre, nivel, s, pp, rel, tu, unidad, otro)
    local f = Fila(i)
    f.unidad, f.quien = unidad, nombre
    GL.Mostrar(f.ir, unidad ~= nil and GL.IrACompanero ~= nil)
    f.nivel:SetText(C.AMARILLO .. (nivel or "?") .. C.FIN)
    f.nombre:SetText(C.BLANCO .. nombre .. C.FIN .. (tu and (C.GRIS .. L" (tú)" .. C.FIN) or ""))
    local texto = C.GRIS .. (otro and (GL.ingles and "Different or unknown route" or "Ruta distinta o desconocida") or L"sin el addon") .. C.FIN
    if s and pp and GL.RUTA and GL.RUTA.secciones[s] then
      local paso = GL.RUTA.secciones[s].pasos[pp]
      local t = paso and (paso.t or ""):gsub("%[(.-)%]", "«%1»"):gsub("<(.-)>", "%1") or ""
      t = t:match("^(.-[%.:])%s") or t
      texto = C.GRIS .. GL.TituloTramo(GL.RUTA.secciones[s]) .. " · " .. C.FIN .. t
    end
    f.paso:SetText(texto)
    -- Alpha 10 (U-07): si la línea del paso no cabe, sigue debajo (hasta tres líneas) y la fila crece lo justo
    local anchoP = (tonumber(p:GetWidth()) or 0) - 36 - 46
    local medir = f.paso.GetUnboundedStringWidth or f.paso.GetStringWidth
    local envolver = anchoP > 40 and (tonumber(medir(f.paso)) or 0) > anchoP
    local extra = 0
    if f.paso.SetWordWrap then f.paso:SetWordWrap(envolver) end
    if envolver then
      if f.paso.SetMaxLines then f.paso:SetMaxLines(3) end
      f.paso:SetWidth(anchoP)
      extra = math.max(0, math.ceil(GL.Alto(f.paso, texto, 12, anchoP)) - 10)
    end
    f:SetHeight(34 + extra)
    f.rel:SetText(rel or "")
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", p, "TOPLEFT", 0, -y)
    f:SetPoint("TOPRIGHT", p, "TOPRIGHT", 0, -y)
    f:Show()
    y = y + 38 + extra
  end
  Pintar(1, (UnitName and UnitName("player")) or "?", Nivel(), db.seccion, db.paso, nil, true)
  for i, m in ipairs(miembros) do
    local c = comp[m.n]
    if c and ahora - (c.t or 0) >= 180 then c = nil end
    local rel
    if c and c.s and c.s == db.seccion then
      local d = GL.DistanciaPasos(c.s, c.p)
      if not d then rel = nil
      elseif d > 0 then rel = C.AMARILLO .. L"va " .. d .. (d == 1 and L" paso" or L" pasos") .. L" por delante" .. C.FIN
      elseif d < 0 then rel = C.GRIS .. L"va " .. (-d) .. (d == -1 and L" paso" or L" pasos") .. L" por detrás" .. C.FIN
      else rel = C.VERDE .. L"mismo paso" .. C.FIN end
    elseif c and c.s then
      rel = C.GRIS .. L"sección " .. c.s .. C.FIN
    end
    Pintar(i + 1, m.n, m.nivel, c and c.s, c and c.p, rel, nil, m.u, c and not c.s)
  end
  -- misiones que compartís y las que tienen ellos y tú no
  local mias = (GL.MisMisionesGrupo and GL.MisMisionesGrupo()) or {}
  local tengo = {}
  for _, q in ipairs(mias) do tengo[q.id] = q.n or tostring(q.id) end
  local l = {}
  for _, q in ipairs(mias) do
    local quien = {}
    for nombre, c in pairs(comp) do if c.qs and c.qs[q.id] then table.insert(quien, nombre) end end
    if #quien > 0 then table.insert(l, C.AMARILLO .. "• " .. (q.n or q.id) .. C.FIN .. C.GRIS .. L"  también: " .. table.concat(quien, ", ") .. C.FIN) end
  end
  for _, q in ipairs(mias) do
    local faltan = {}
    for nombre, c in pairs(comp) do if c.qs and not c.qs[q.id] then table.insert(faltan, nombre) end end
    if #faltan > 0 and #l < 8 then table.insert(l, "• " .. (q.n or q.id) .. C.GRIS .. L"  la puedes compartir con " .. table.concat(faltan, ", ") .. C.FIN) end
  end
  y = y + 6
  grupo.cabMis:ClearAllPoints()
  grupo.cabMis:SetPoint("TOPLEFT", p, "TOPLEFT", 0, -y)
  grupo.cabMis:SetText(C.GRIS .. L"MISIONES QUE COMPARTÍS" .. C.FIN)
  y = y + 16
  if #l == 0 then l[1] = C.GRIS .. L"Ninguna por ahora." .. C.FIN end
  while #l > 8 do table.remove(l) end
  local txt = table.concat(l, "\n")
  grupo.mis:ClearAllPoints()
  grupo.mis:SetPoint("TOPLEFT", p, "TOPLEFT", 2, -y)
  grupo.mis:SetPoint("RIGHT", p, "RIGHT", -2, 0)
  grupo.mis:SetText(txt)
  y = y + ((GL.Alto and GL.Alto(grupo.mis, txt, 12, (p:GetWidth() or 360) - 4)) or #l * 14) + 8
  GL.Mostrar(grupo.avisar, db.grupo ~= false)
  grupo.avisar:ClearAllPoints()
  grupo.avisar:SetPoint("TOPLEFT", p, "TOPLEFT", 0, -y)
end

local function MirarGrupo()
  local b = GL._botonGrupo
  if not b then return end
  local en = GL.EnGrupo and GL.EnGrupo()
  GL.Mostrar(b, en and true or false)
  if not en and DB().modo == "grupo" and GL.AbrirModo then GL.AbrirModo(DB().modoGuia or "guia") end
end

------------------------------------------------------------------------
-- Buscador
------------------------------------------------------------------------
local busca = { filas = {}, pagina = 1, filtro = 1 }
local function HabilitarBusca(b, si)
  if not b then return end
  if b.SetEnabled then b:SetEnabled(si) elseif si and b.Enable then b:Enable() elseif not si and b.Disable then b:Disable() end
  if b.SetAlpha then b:SetAlpha(si and 1 or 0.45) end
end
local function ControlesBusca(b, pendiente, pagina, paginas, capacidad)
  local disponible = not pendiente and capacidad > 0
  HabilitarBusca(b.prev, disponible and pagina > 1)
  HabilitarBusca(b.next, disponible and pagina < paginas)
end
local FILTROS_CATALOGO = { false, "Banda", "Jefe", "Botín", "Profesión", "Receta", "Material", "Misión" }
local TIPOS = { { "todo", "Todo" }, { "mision", "Misiones" }, { "pnj", "PNJ" }, { "mazmorra", "Mazmorras" }, { "ajuste", "Ajustes" }, { "catalogo", "Catálogo" } }

local function Resultados(texto, filtroCatalogo)
  local r = { mision = {}, pnj = {}, mazmorra = {}, ajuste = {}, catalogo = {} }
  local t = Minus(texto)
  if #t < 3 and not tonumber(t) then return r end
  if GL.Catalogo976 then r.catalogo=GL.Catalogo976(texto,100,filtroCatalogo) end
  -- 10.2.4: las dos secciones de equipo también se encuentran por su nombre
  for _, x in ipairs(GL.LATERAL_EQUIPO103 or {}) do
    if #t >= 3 and Minus(x[2] .. " " .. (GL.ingles and "equipment pve pvp" or "pve pvp")):find(t, 1, true) then table.insert(r.ajuste, { n = x[2], d = L"Sección", modo = x[1] }) end
  end
  for _, x in ipairs(GL.CAMPOS103 or {}) do
    if #t >= 3 and Minus(x.es .. " " .. x.en .. " " .. T103("campo de batalla", "battleground")):find(t, 1, true) then
      table.insert(r.ajuste, { n = GL.ingles and x.en or x.es, d = T103("Campo de batalla", "Battleground"), campo = x.clave }) end
  end
  local R = GL.RUTA
  local vistos = {}
  local id = tonumber(t)
  local function coincide(nombre)
    return type(nombre)=="string" and (Minus(nombre):find(t,1,true) or Minus(L(nombre)):find(t,1,true))
  end
  for s, sec in ipairs((R and R.secciones) or {}) do
    for p, paso in ipairs(sec.pasos or {}) do
      for i, wp in ipairs(paso.wp or {}) do
        local n = wp.n or ""
        local mision = n:match("^[^:]+: (.-) %(") or n:match("^[^:]+: (.*)$")
        local pnj = n:match("%((.-)%)$")
        local porMision = id and id==tonumber(wp.q)
        local porPNJ = id and id==tonumber(wp.npc)
        local alias = wp.q and GL.misionesIngles and GL.misionesIngles[wp.q]
        if wp.q and mision and (porMision or coincide(mision) or coincide(alias)) then
          if not vistos["q" .. wp.q] then vistos["q" .. wp.q] = true; table.insert(r.mision, { n = mision, d = GL.TituloTramo(sec) .. L" · paso " .. p, s = s, p = p, i = i }) end
        end
        local quien = pnj or ((wp.npc or not wp.q) and n) or nil
        if quien and (porPNJ or coincide(quien)) and not vistos["n" .. quien] then
          vistos["n" .. quien] = true
          table.insert(r.pnj, { n = quien, d = tostring(wp.z) .. " · " .. string.format("%.1f, %.1f", wp.x or 0, wp.y or 0), wp = wp })
        end
      end
    end
  end
  local okM, datos = pcall(function() return GL.TodasMazmorras103 and GL.TodasMazmorras103() end)
  for _, m in ipairs((okM and datos) or {}) do
    if coincide(m.n) then table.insert(r.mazmorra, { n = m.n, d = L"niveles " .. m.min .. "-" .. m.max, m = m }) end
    for _, j in ipairs((GL.JefesVisibles976 and GL.JefesVisibles976(m.clave or m.n)) or (GL.WH and GL.WH.jefes and GL.WH.jefes[m.clave or m.n]) or {}) do
      if coincide(j.n) or (id and id==tonumber(j.npc)) then
        local visto, raro = GL.NombreJefeVista103(j, true)
        table.insert(r.mazmorra, { n = visto .. (raro or ""), d = L"jefe de " .. m.n, m = m, jefe = j.n, id = j.npc })
      end
    end
  end
  for _, pe in ipairs(GL.PESTANAS_AJUSTES or {}) do
    for _, k in ipairs(pe.claves) do
      local etiqueta = not (GL.AJUSTES_QUITADOS and GL.AJUSTES_QUITADOS[k]) and GL.EtiquetaAjuste and GL.EtiquetaAjuste(k)
      if etiqueta and Minus(etiqueta):find(t, 1, true) then table.insert(r.ajuste, { n = etiqueta, d = L"Ajustes › " .. L(pe.nombre), pestana = pe.id, clave = k }) end
    end
  end
  return r
end

-- Un temporizador rechazado no debe dejar deshabilitados los resultados.
local function ProgramarBusca(g)
  local pendiente = true
  local function Ejecutar()
    if not pendiente then return end
    pendiente = false
    if g == busca.generacion and busca.pendiente then GL.RefrescarBuscador() end
  end
  if C_Timer and type(C_Timer.After) == "function" then
    local ok, resultado = pcall(C_Timer.After, 0.18, Ejecutar)
    if ok and resultado ~= false then return end
  end
  Ejecutar()
end

local function CrearBuscador()
  if busca.panel or not GL.frame then return end
  local frame = GL.frame
  local p = CreateFrame("Frame", nil, frame)
  p:SetPoint("TOPLEFT", frame, "TOPLEFT", GL.IZQ, -GL.ARRIBA)
  p:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -GL.MARGEN, GL.ABAJO)
  p:Hide()
  busca.panel = p
  local caja = CreateFrame("EditBox", nil, p, PLANTILLA)
  caja:SetHeight(24)
  caja:SetPoint("TOPLEFT", p, "TOPLEFT", 0, 0)
  caja:SetPoint("TOPRIGHT", p, "TOPRIGHT", 0, 0)
  caja:SetAutoFocus(false)
  caja:SetFontObject(ChatFontNormal or GameFontHighlightSmall)
  caja:SetTextInsets(8, 8, 0, 0)
  GL.Caja(caja, { 0, 0, 0, 0.4 }, GL.COLOR.acento)
  local pista = GL.Texto(caja, "GameFontDisableSmall")
  pista:SetPoint("LEFT", caja, "LEFT", 8, 0)
  pista:SetText(L"Busca misiones, PNJ, jefes o ajustes")
  caja:SetScript("OnTextChanged", function(self)
    GL.Mostrar(pista, (self:GetText() or "") == "" and not self:HasFocus())
    busca.pagina=1; busca.pendiente=true; ControlesBusca(busca,true,1,1,0); if busca.estado then busca.estado:SetText("") end; for _,f in ipairs(busca.filas) do f.e=nil; f:Hide() end; busca.generacion=(busca.generacion or 0)+1; local g=busca.generacion
    ProgramarBusca(g)
  end)
  caja:SetScript("OnEditFocusGained", function() pista:Hide() end)
  caja:SetScript("OnEditFocusLost", function(self) GL.Mostrar(pista, (self:GetText() or "") == "") end)
  caja:SetScript("OnEscapePressed", function(self) self:SetText(""); self:ClearFocus() end)
  caja:SetScript("OnEnterPressed", function(self) self:ClearFocus(); busca.generacion=(busca.generacion or 0)+1; GL.RefrescarBuscador() end)
  busca.caja = caja
  busca.tipos = {}
  for i, t in ipairs(TIPOS) do
    local b = GL.CrearBoton(p, L(t[2]), function() busca.tipo = t[1]; busca.pagina=1; GL.RefrescarBuscador() end, nil, 18, "pestana")
    b.tipo = t[1]
    busca.tipos[i] = b
  end
  busca.botonFiltro = GL.CrearBoton(p, L"Todo", function()
    busca.filtro = busca.filtro % #FILTROS_CATALOGO + 1
    busca.pagina = 1; GL.RefrescarBuscador()
  end, nil, 20)
  busca.botonFiltro:Hide()
  -- 9.7.4: las cinco pestañas se reparten el ancho del panel (antes, al abrirlo, medían 70 y «Ajustes» se salía)
  local function ColocarTipos(w)
    w = tonumber(w) or 0
    if w < 100 then w = (p.GetWidth and p:GetWidth()) or 0 end
    if w < 100 and GL.frame and GL.frame.GetWidth then w = (GL.frame:GetWidth() or 0) - 80 end
    if w < 100 then w = 300 end
    -- Dos filas en paneles estrechos: cada etiqueta conserva espacio suficiente.
    local cols = w < 480 and 3 or #TIPOS
    local bw = math.max(1, math.floor((w-4*(cols-1))/cols))
    for i,b in ipairs(busca.tipos) do
      b:SetWidth(bw); b:ClearAllPoints()
      b:SetPoint("TOPLEFT",p,"TOPLEFT",((i-1)%cols)*(bw+4),-30-math.floor((i-1)/cols)*22)
    end
    busca.inicio=58+((cols<#TIPOS) and 22 or 0)
    local filtro = busca.tipo == "catalogo"
    busca.botonFiltro:ClearAllPoints()
    busca.botonFiltro:SetPoint("TOPLEFT",p,"TOPLEFT",0,-busca.inicio)
    busca.botonFiltro:SetWidth(w)
    GL.Mostrar(busca.botonFiltro, filtro)
    if filtro then busca.inicio=busca.inicio+26 end
    if busca.vacio then
      busca.vacio:ClearAllPoints(); busca.vacio:SetPoint("TOPLEFT",p,"TOPLEFT",2,-busca.inicio)
      busca.vacio:SetWidth(math.max(1,w-4))
    end
    pista:SetWidth(math.max(60, w - 16))
  end
  busca.ColocarTipos = ColocarTipos
  p:SetScript("OnSizeChanged", function(self, w)
    ColocarTipos(w)
    if busca.estado and (p.IsVisible and p:IsVisible() or not p.IsVisible and p:IsShown()) then GL.RefrescarBuscador(true) end
  end)
  p:SetScript("OnShow", function(self)
    ColocarTipos(self:GetWidth())
    if busca.estado and busca.pendiente then GL.RefrescarBuscador() end
  end)
  if pista.SetWordWrap then pista:SetWordWrap(false) end
  pista:SetJustifyH("LEFT")
  ColocarTipos()
  busca.vacio = GL.Texto(p, "GameFontHighlightSmall")
  busca.vacio:SetPoint("TOPLEFT", p, "TOPLEFT", 2, -58)
  if busca.vacio.SetWordWrap then busca.vacio:SetWordWrap(true) end
  busca.tipo = "todo"
  busca.prev = GL.CrearBoton(p, L"Anterior", function() busca.pagina=math.max(1,busca.pagina-1); GL.RefrescarBuscador() end,nil,20)
  busca.next = GL.CrearBoton(p, L"Siguiente", function() busca.pagina=busca.pagina+1; GL.RefrescarBuscador() end,nil,20)
  busca.prev:SetWidth(78); busca.next:SetWidth(78)
  busca.prev:SetPoint("BOTTOMLEFT",p,"BOTTOMLEFT",0,0); busca.next:SetPoint("BOTTOMRIGHT",p,"BOTTOMRIGHT",0,0)
  busca.estado = GL.Texto(p,"GameFontHighlightSmall")
  busca.estado:SetPoint("LEFT",busca.prev,"RIGHT",4,0); busca.estado:SetPoint("RIGHT",busca.next,"LEFT",-4,0)
  busca.estado:SetJustifyH("CENTER")
  p:EnableMouseWheel(true); p:SetScript("OnMouseWheel",function(_,delta) if busca.pendiente or delta==0 or (busca.capacidadVisible or 0)<=0 then return end; local nueva=math.max(1,math.min(busca.paginas or 1,busca.pagina+(delta<0 and 1 or -1))); if nueva~=busca.pagina then busca.pagina=nueva; GL.RefrescarBuscador() end end)
  ColocarTipos(p:GetWidth())
  GL.modos.buscar = { panel = p, refrescar = function() GL.RefrescarBuscador() end }
end

local function AbrirResultado(e)   -- 10.2.4: con nombre propio, lo usan la lista de siempre y la vista nueva
  if not e then return end
  if e.s and GL.IrAPaso then GL.IrAPaso(e.s, e.p, e.i)
  elseif e.wp and GL.SeguirDesvio then GL.SeguirDesvio(e.wp); if GL.AbrirModo then GL.AbrirModo("guia") end
  elseif e.m and GL.AbrirMazmorra then GL.AbrirMazmorra(e.m.n,e.jefe,e.id)
  elseif e.zonaJefe and GL.AbrirMazmorra and GL.AbrirMazmorra(e.zonaJefe,e.jefe,e.id) then return
  elseif e.banda and GL.AbrirBanda976 and GL.AbrirBanda976(e.banda) then return
  -- 10.1.1 (C17 P-06): botín y material abren su pestaña (la mazmorra en su jefe, la profesión aprendida); si no se puede, como antes
  elseif GL.DestinoCatalogo976 and GL.AbrirDestino976 and GL.AbrirDestino976(GL.DestinoCatalogo976(e)) then return
  elseif e.objetos and GL.VerBotin then GL.VerBotin(e.n,e.objetos)
  elseif e.informe and GL.MostrarInforme then GL.MostrarInforme(e.informe)
  elseif e.skill and GL.AbrirProfesion976 then GL.AbrirProfesion976(e.skill)
  elseif e.banda and GL.AbrirModo then DB().pestanaMaz="bandas"; GL.AbrirModo("mazmorras")
  elseif e.campo then GL.AbrirCampo103(e.campo)
  elseif e.modo and GL.AbrirModo then GL.AbrirModo(e.modo)
  elseif e.pestana then DB().pestanaAjustes = e.pestana; DB().ajusteBuscado = e.clave; if GL.AbrirModo then GL.AbrirModo("opciones") end end
end

local function FilaBusca(i)
  local f = busca.filas[i]
  if f then return f end
  f = CreateFrame("Button", nil, busca.panel)
  f:SetHeight(30)
  local brillo = f:CreateTexture(nil, "HIGHLIGHT")
  brillo:SetAllPoints()
  brillo:SetColorTexture(1, 1, 1, 0.06)
  f.n = GL.Texto(f, "GameFontHighlight")
  f.n:SetPoint("TOPLEFT", f, "TOPLEFT", 6, -3)
  f.d = GL.Texto(f, "GameFontHighlightSmall")
  f.d:SetPoint("TOPLEFT", f, "TOPLEFT", 6, -17)
  f.ir = GL.Texto(f, "GameFontHighlightSmall", "RIGHT")
  f.ir:SetPoint("RIGHT", f, "RIGHT", -6, 0)
  -- Reserva el ancho de la acción sin desplazar verticalmente ninguna línea.
  if GL.UnaLinea then GL.UnaLinea(f.ir) end
  f.ir:SetJustifyV("MIDDLE")
  if GL.UnaLinea then GL.UnaLinea(f.n); GL.UnaLinea(f.d) end
  f:SetScript("OnEnter",function(self)
    if not self.e or not GameTooltip then return end
    GameTooltip:SetOwner(self,"ANCHOR_RIGHT"); GameTooltip:SetText(self.e.n or "",1,1,1,1,true); GameTooltip:AddLine(self.e.d or "",1,1,1,true); GameTooltip:Show()
  end)
  local function CerrarTooltipPropio(self)
    if not GameTooltip then return end
    local ok, propio
    if type(GameTooltip.IsOwned) == "function" then
      ok, propio = pcall(GameTooltip.IsOwned, GameTooltip, self)
      if ok and (propio == true or propio == 1) then GameTooltip:Hide() end
    elseif type(GameTooltip.GetOwner) == "function" then
      ok, propio = pcall(GameTooltip.GetOwner, GameTooltip)
      if ok and propio == self then GameTooltip:Hide() end
    end
  end
  f:SetScript("OnLeave", CerrarTooltipPropio)
  f:SetScript("OnHide", CerrarTooltipPropio)
  f:SetScript("OnClick", function(self) AbrirResultado(self.e) end)
  busca.filas[i] = f
  return f
end

local IR = { mision = "Ir al paso", pnj = "Flecha ➜", mazmorra = "Ver", ajuste = "Abrir", catalogo="Ver" }
local CAB = { mision = "MISIONES", pnj = "PNJ Y LUGARES", mazmorra = "MAZMORRAS Y JEFES", ajuste = "AJUSTES", catalogo="Catálogo" }
-- Conserva el primer resultado visible al cambiar la capacidad de una página.
local function PaginaBusca(pagina, anterior, capacidad, cantidad, redimensionar)
  pagina = math.max(1, pagina or 1)
  local paginas = math.max(1, math.ceil(cantidad / math.max(1, capacidad)))
  if capacidad <= 0 then return pagina, paginas end
  if redimensionar and anterior and anterior > 0 then
    pagina = math.floor((pagina - 1) * anterior / capacidad) + 1
  end
  return math.min(paginas, pagina), paginas
end
function GL.RefrescarBuscador(redimensionar)
  local p = busca.panel
  if not p or not busca.estado then return end
  if (p.IsVisible and not p:IsVisible()) or (not p.IsVisible and not p:IsShown()) then
    busca.pendiente=true
    return
  end
  if busca.ColocarTipos then pcall(busca.ColocarTipos, p:GetWidth()) end
  busca.pendiente=false
  busca.generacion=(busca.generacion or 0)+1
  local texto = busca.caja:GetText() or ""
  local t=Minus(texto)
  local valido=#t>=3 or tonumber(t)~=nil
  local filtro=FILTROS_CATALOGO[busca.filtro]
  local r = Resultados(texto, busca.tipo=="catalogo" and filtro or nil)
  local total = #r.mision + #r.pnj + #r.mazmorra + #r.ajuste + #r.catalogo
  for _, b in ipairs(busca.tipos) do
    b:SetActivo(b.tipo == busca.tipo)
    local n = (b.tipo == "todo") and total or #(r[b.tipo] or {})
    local nombre = ({ todo = L"Todo", mision = L"Misiones", pnj = L"PNJ", mazmorra = L"Mazmorras", ajuste = L"Ajustes", catalogo=L"Catálogo" })[b.tipo]
    b.texto:SetText(nombre .. (valido and (" " .. n .. (b.tipo=="catalogo" and n==100 and "+" or "")) or ""))
  end
  for _, f in ipairs(busca.filas) do f:Hide(); f.e=nil end
  local lista={}
  busca.botonFiltro.texto:SetText(L"Categoría del catálogo" .. ": " .. (filtro and L(filtro) or L"Todo") .. "  ›")
  -- Intercala categorías en Todo: el catálogo no oculta todas las misiones de ruta.
  local tipos={"mision","pnj","mazmorra","ajuste","catalogo"}
  if busca.tipo=="todo" then
    local max=0; for _,tipo in ipairs(tipos) do max=math.max(max,#r[tipo]) end
    for k=1,max do for _,tipo in ipairs(tipos) do if r[tipo][k] then lista[#lista+1]={tipo=tipo,e=r[tipo][k]} end end end
  else for _,e in ipairs(r[busca.tipo] or {}) do lista[#lista+1]={tipo=busca.tipo,e=e} end end
  local inicio=busca.inicio or 58
  local capacidad=math.max(0,math.floor(((p:GetHeight() or 400)-inicio-28)/32))
  local paginas
  busca.pagina, paginas = PaginaBusca(busca.pagina, busca.capacidad, capacidad, #lista, redimensionar)
  if capacidad > 0 then busca.capacidad = capacidad end
  busca.paginas = paginas
  busca.capacidadVisible = capacidad
  ControlesBusca(busca,false,busca.pagina,paginas,capacidad)
  busca.estado:SetText(#lista>0 and capacidad>0 and (busca.pagina.."/"..paginas.." · "..#lista..(busca.tipo=="catalogo" and #lista==100 and "+" or "")) or "")
  if not valido then busca.vacio:SetText(C.GRIS..L"Escribe al menos 3 letras."..C.FIN); return end
  if #lista==0 then busca.vacio:SetText(C.GRIS..(total==0 and L"Sin coincidencias." or L"Sin coincidencias en esta categoría.")..C.FIN); return end
  if capacidad==0 then busca.vacio:SetText(C.GRIS..L"Amplía la ventana para ver resultados."..C.FIN); return end
  busca.vacio:SetText("")
  local primero=(busca.pagina-1)*capacidad+1
  for k=primero,math.min(#lista,primero+capacidad-1) do
    local entrada=lista[k]; local tipo,e=entrada.tipo,entrada.e
    local pos=k-primero; local y=inicio+pos*32; local f=FilaBusca(pos+1); f.e=e
    f.n:SetText((tipo=="mision" and C.AMARILLO or C.BLANCO)..e.n..C.FIN)
    f.d:SetText(C.GRIS..(e.d or L(CAB[tipo]))..C.FIN)
    f.ir:SetText(C.AZUL..L(IR[tipo])..C.FIN)
    local anchoAccion = (f.ir.GetStringWidth and f.ir:GetStringWidth()) or 74
    local anchoFila = math.max(1, p:GetWidth() or 0)
    local margen = math.min(math.ceil(math.max(0,anchoAccion))+12, math.max(12, math.floor(anchoFila * 0.4)))
    f.ir:SetWidth(math.max(1, margen - 12))
    f.n:ClearAllPoints(); f.n:SetPoint("TOPLEFT",f,"TOPLEFT",6,-3); f.n:SetPoint("TOPRIGHT",f,"TOPRIGHT",-margen,-3)
    f.d:ClearAllPoints(); f.d:SetPoint("TOPLEFT",f,"TOPLEFT",6,-17); f.d:SetPoint("TOPRIGHT",f,"TOPRIGHT",-margen,-17)
    f:ClearAllPoints(); f:SetPoint("TOPLEFT",p,"TOPLEFT",0,-y); f:SetPoint("TOPRIGHT",p,"TOPRIGHT",0,-y); f:Show()
  end
end

GL.Busca103 = { Resultados = Resultados, Abrir = AbrirResultado, TIPOS = TIPOS, FILTROS = FILTROS_CATALOGO, IR = IR, CAB = CAB }   -- 10.2.4
GL.Miembros103 = Miembros

function GL.AbrirBuscador976(q)
  if not GL.AbrirModo or not GL.frame then return false end
  if not busca.caja then CrearBuscador() end
  if not busca.caja then return false end
  if (DB().franja or DB().compacto) and GL.PonerTamano then GL.PonerTamano("completo") end
  GL.frame:Show(); if DB() then DB().oculto=false end
  GL.AbrirModo("buscar"); busca.tipo="todo"; busca.filtro=1; busca.pagina=1; busca.caja:SetText(tostring(q or "")); GL.RefrescarBuscador(); return true
end

------------------------------------------------------------------------
-- Modo daltónico
------------------------------------------------------------------------
local ORIGINAL
local PALETAS = {
  rojoverde = { verde = { 0.30, 0.62, 1 }, rojo = { 1, 0.42, 0.80 }, amarillo = { 1, 0.82, 0.20 }, azul = { 0.30, 0.62, 1 } },
  azulamarillo = { verde = { 0.25, 0.85, 0.35 }, rojo = { 1, 0.30, 0.30 }, amarillo = { 1, 0.45, 0.72 }, azul = { 0.10, 0.80, 0.75 } },
}
local function Hex(c) return string.format("|cff%02x%02x%02x", c[1] * 255, c[2] * 255, c[3] * 255) end
local function Copiar(t) local r = {}; for k, v in pairs(t) do r[k] = v end; return r end

function GL.AplicarDaltonico()
  if not ORIGINAL then
    ORIGINAL = { verdeTexto = C.VERDE, verde = Copiar(GL.COLOR.verde or {}), dist = { cerca = Copiar(GL.COLORES_DIST.cerca), medio = Copiar(GL.COLORES_DIST.medio), lejos = Copiar(GL.COLORES_DIST.lejos) },
      xpDesc = GL.COLORES_XP and Copiar(GL.COLORES_XP.descansada), xpDescT = GL.COLORES_XP and GL.COLORES_XP.descansadaTexto,
      cont = { urgente = Copiar(COL_CONT.urgente), oportunidad = Copiar(COL_CONT.oportunidad) } }
  end
  local modo = DB().daltonico
  local p = PALETAS[modo or ""]
  local function En(t, c) if t and c then t[1], t[2], t[3] = c[1], c[2], c[3] end end
  if not p then
    C.VERDE = ORIGINAL.verdeTexto
    En(GL.COLOR.verde, ORIGINAL.verde)
    for k, v in pairs(ORIGINAL.dist) do En(GL.COLORES_DIST[k], v) end
    if GL.COLORES_XP and ORIGINAL.xpDesc then En(GL.COLORES_XP.descansada, ORIGINAL.xpDesc); GL.COLORES_XP.descansadaTexto = ORIGINAL.xpDescT end
    En(COL_CONT.urgente, ORIGINAL.cont.urgente); En(COL_CONT.oportunidad, ORIGINAL.cont.oportunidad)
    GL.colorCerca, GL.COLORES_AVISO = nil, nil
  else
    C.VERDE = Hex(p.verde)
    GL.colorCerca = Hex(p.verde)
    En(GL.COLOR.verde, p.verde)
    En(GL.COLORES_DIST.cerca, p.verde); En(GL.COLORES_DIST.medio, p.amarillo); En(GL.COLORES_DIST.lejos, p.rojo)
    if GL.COLORES_XP then En(GL.COLORES_XP.descansada, p.azul); GL.COLORES_XP.descansadaTexto = Hex(p.azul) end
    En(COL_CONT.urgente, p.rojo); En(COL_CONT.oportunidad, p.verde)
    GL.COLORES_AVISO = {
      { fondo = { p.rojo[1], p.rojo[2], p.rojo[3], 0.10 }, borde = { p.rojo[1], p.rojo[2], p.rojo[3], 0.70 } },
      { fondo = { p.amarillo[1], p.amarillo[2], p.amarillo[3], 0.07 }, borde = { p.amarillo[1], p.amarillo[2], p.amarillo[3], 0.55 } },
      { fondo = { 0.60, 0.62, 0.70, 0.07 }, borde = { 0.60, 0.62, 0.70, 0.40 } },
    }
    for i = 1, 3 do GL.COLORES_AVISO[i].icono = ({ "Interface\\DialogFrame\\UI-Dialog-Icon-AlertNew", "Interface\\GossipFrame\\AvailableQuestIcon", "Interface\\GossipFrame\\GossipGossipIcon" })[i] end
  end
  if GL.RefrescarBarraXP then pcall(GL.RefrescarBarraXP) end
  if GL.Refrescar then pcall(GL.Refrescar) end
end

------------------------------------------------------------------------
-- Tutorial 9.0: estilo de ruta, tamaño de la ventana y color
------------------------------------------------------------------------
local tuto
local SIN_OPCIONES = function() return {} end

-- 9.7.9.8: el tutorial marca en amarillo lo que explica (un marco que parpadea y una etiqueta con su nombre),
-- para que se sepa qué botón es cada cosa. Cada pantalla dice qué marcar con una lista { marco, etiqueta, lado }.
local AMARILLO = { 1, 0.82, 0 }
local marcas = {}
local function Marca(k)
  local m = marcas[k]
  if m then return m end
  m = CreateFrame("Frame", nil, UIParent)
  m:SetFrameStrata("FULLSCREEN_DIALOG")
  m:EnableMouse(false)
  m.lineas = {}
  for j = 1, 4 do
    local t = m:CreateTexture(nil, "OVERLAY")
    t:SetColorTexture(AMARILLO[1], AMARILLO[2], AMARILLO[3], 1)
    m.lineas[j] = t
  end
  m.lineas[1]:SetPoint("TOPLEFT", m, "TOPLEFT"); m.lineas[1]:SetPoint("TOPRIGHT", m, "TOPRIGHT"); m.lineas[1]:SetHeight(2)
  m.lineas[2]:SetPoint("BOTTOMLEFT", m, "BOTTOMLEFT"); m.lineas[2]:SetPoint("BOTTOMRIGHT", m, "BOTTOMRIGHT"); m.lineas[2]:SetHeight(2)
  m.lineas[3]:SetPoint("TOPLEFT", m, "TOPLEFT"); m.lineas[3]:SetPoint("BOTTOMLEFT", m, "BOTTOMLEFT"); m.lineas[3]:SetWidth(2)
  m.lineas[4]:SetPoint("TOPRIGHT", m, "TOPRIGHT"); m.lineas[4]:SetPoint("BOTTOMRIGHT", m, "BOTTOMRIGHT"); m.lineas[4]:SetWidth(2)
  m.brillo = m:CreateTexture(nil, "BACKGROUND")
  m.brillo:SetPoint("TOPLEFT", m, "TOPLEFT", -4, 4)
  m.brillo:SetPoint("BOTTOMRIGHT", m, "BOTTOMRIGHT", 4, -4)
  m.brillo:SetColorTexture(AMARILLO[1], AMARILLO[2], AMARILLO[3], 0.18)
  m.cartel = CreateFrame("Frame", nil, m)
  m.cartel:SetFrameStrata("FULLSCREEN_DIALOG")
  m.cartel.fondo = m.cartel:CreateTexture(nil, "BACKGROUND")
  m.cartel.fondo:SetAllPoints()
  m.cartel.fondo:SetColorTexture(AMARILLO[1], AMARILLO[2], AMARILLO[3], 0.95)
  m.cartel.texto = GL.Texto(m.cartel, "GameFontNormalSmall")
  m.cartel.texto:SetPoint("CENTER", m.cartel, "CENTER", 0, 0)
  m.cartel.texto:SetTextColor(0.08, 0.08, 0.08)
  -- parpadeo suave: el marco va de medio a todo cada segundo y pico
  m.t = 0
  m:SetScript("OnUpdate", function(self, dt)
    self.t = (self.t + (tonumber(dt) or 0)) % 1.2
    local a = 0.55 + 0.45 * math.abs(1 - self.t / 0.6)
    for _, l in ipairs(self.lineas) do l:SetAlpha(a) end
    self.brillo:SetAlpha(a)
  end)
  marcas[k] = m
  return m
end

local function QuitarMarcas()
  for _, m in ipairs(marcas) do m:Hide() end
end
GL.TutorialQuitarMarcas = QuitarMarcas

-- lado: "derecha" (barra lateral), "abajo" o "abajo2" (una fila más abajo, para que no se pisen), "arriba"
local function PonerMarcas(lista)
  QuitarMarcas()
  local n = 0
  for _, e in ipairs(lista or {}) do
    local f = e[1]
    if f and f.IsVisible and f:IsVisible() then
      n = n + 1
      local m = Marca(n)
      m:ClearAllPoints()
      m:SetPoint("TOPLEFT", f, "TOPLEFT", -3, 3)
      m:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 3, -3)
      local c = m.cartel
      if e[2] and e[2] ~= "" then
        local lado = e[3] or "derecha"
        local flecha = (lado == "derecha" and "< ") or ((lado == "arriba" or lado == "arriba2") and "v ") or "^ "
        c.texto:SetText(flecha .. e[2])
        local w = tonumber(c.texto.GetStringWidth and c.texto:GetStringWidth()) or (#e[2] * 6)
        c:SetSize(w + 12, 16)
        c:ClearAllPoints()
        if lado == "derecha" then c:SetPoint("LEFT", m, "RIGHT", 4, 0)
        elseif lado == "arriba" then c:SetPoint("BOTTOM", m, "TOP", 0, 4)
        elseif lado == "arriba2" then c:SetPoint("BOTTOM", m, "TOP", 0, 22)
        elseif lado == "abajo2" then c:SetPoint("TOP", m, "BOTTOM", 0, -22)
        else c:SetPoint("TOP", m, "BOTTOM", 0, -4) end
        c:Show()
      else
        c:Hide()
      end
      m:Show()
    end
  end
  return n
end
GL._PonerMarcasTuto = PonerMarcas   -- pruebas

local function UI() return GL.ui or {} end
local function Lateral(clave)
  for _, b in ipairs(GL.botonesLaterales or {}) do if b.clave == clave then return b end end
end
local function MarcasBarra()
  local l = {}
  local u = UI()
  for _, b in ipairs(GL.botonesLaterales or {}) do
    local nombre = b.etiqueta
    if b == u.botonCompacto then nombre = L"Tamaño" elseif b == u.botonOpciones then nombre = L"Ajustes" end
    table.insert(l, { b, nombre, "derecha" })
  end
  return l
end
-- A12-01/05/07: estado por personaje y automatismos independientes.
function GL.TutorialPendienteR12()
  local db = GuiaAventureroDB
  if type(db) ~= "table" then return false end
  if type(db.tutorialR12) == "boolean" then return db.tutorialR12 end
  -- Respetar la exclusión antigua de toda la cuenta hasta que el personaje la cambie.
  return not (type(GuiaAventureroCuenta) == "table" and GuiaAventureroCuenta.tutorial == false)
end
local ICO = "Interface\\Icons\\"
local AUTOS_TUTO = {
  { "auto", "Avance automático de pasos", "INV_Misc_Map_01" },
  { "autoDestino", "Siguiente destino al llegar", "INV_Misc_Spyglass_03" },
  { "autoTalentos", "Poner los talentos de la guía al subir de nivel", "Ability_Marksmanship" },
  { "autoHechizos", "Aprender los hechizos recomendados", "INV_Misc_Book_09" },
  { "autoMisiones", "Aceptar y entregar las misiones de la guía", "INV_Misc_Note_01" },
  { "autoRecetas", "Aprender las recetas de la guía", "INV_Scroll_03" },
  { "autoVender", "Vender lo gris", "INV_Misc_Coin_02" },
  { "autoReparar", "Reparar automáticamente con mi oro", "Trade_BlackSmithing" },
}
local function AutoTutoActivo(k)
  if k == "autoVender" or k == "autoReparar" then return DB()[k] == true end
  return DB()[k] ~= false
end
local function OpcionesAutoTuto()
  local l = {}
  for _, e in ipairs(AUTOS_TUTO) do
    local k, nombre = e[1], e[2]
    local on = AutoTutoActivo(k)
    l[#l+1] = { L(nombre), on and L"Encendido" or L"Apagado", function()
      local v = not AutoTutoActivo(k)
      DB()[k] = v
      if GL.NotificarAutomatismo then GL.NotificarAutomatismo(k, v) end
      if v and (k == "auto" or k == "autoDestino") and GL.ProgramarSync then GL.ProgramarSync() end
      local m = GL.modos and GL.modos.automatismos
      if m and m.panel and m.panel:IsShown() and m.refrescar then m.refrescar() end
    end, function() return AutoTutoActivo(k) end, nil, ICO .. e[3] }
  end
  return l
end
-- 10.2.4: lo que hay en la guía, con su dibujo; pulsar una casilla lo abre
local ESTILO_ICONO = { rapida = "INV_Misc_Map_01", normal = "INV_Misc_Note_01", completa = "INV_Misc_Book_09", mazmorras = "INV_Misc_Key_03" }
local function PartesTuto()
  local function En(es, en) return GL.ingles and en or es end
  local l = {}
  local function Pon(es, en, des, den, icono, modo)
    l[#l + 1] = { En(es, en), En(des, den), function() if GL.AbrirModo then GL.AbrirModo(modo) end end, nil, nil, ICO .. icono }
  end
  Pon("Equipo JcE y JcJ", "PvE and PvP gear", "Qué mejorar y dónde se consigue", "What to upgrade and where to get it", "INV_Chest_Plate06", "equipojce")
  Pon("Profesiones", "Professions", "Todas las recetas, y fabricar desde aquí", "Every recipe, and crafting from here", "INV_Scroll_03", "oficios")
  Pon("Mazmorras y bandas", "Dungeons and raids", "Jefes, botín, misiones y mapa", "Bosses, loot, quests and map", "INV_Misc_Key_03", "mazmorras")
  Pon("Reputación", "Reputation", "Qué te da cada facción y cómo subirla", "What each faction gives and how to raise it", "INV_Misc_Note_01", "reputacion")
  return l
end
local function PiesGuia(etiquetas)   -- los botones de abajo de la pestaña Guía: Atrás, Mi nivel, Siguiente y ?
  local v = GL.Vista103 and GL.Vista103("guia")
  local n = v and v.pies or {}
  local r = {}
  for i = 1, 4 do if etiquetas[i] then r[#r + 1] = { n[i], etiquetas[i], i % 2 == 0 and "arriba2" or "arriba" } end end
  return r
end
local function TamanoActualTuto()
  local db = DB()
  return db.franja and "franja" or (db.compacto and "compacto") or "completo"
end
local Colocar
local function VistaPreviaTuto(t)
  if GL.PonerTamano then GL.PonerTamano(t); if Colocar then Colocar() end end
end

local PANTALLAS = {
  -- 9.4.2: primero, cómo se usa la guía (pantallas que solo explican); después, lo que puedes elegir
  -- 9.7.9.8: el cuarto campo dice qué se marca en amarillo mientras se lee la pantalla
  { "Tu ruta", { "La pestaña |cffffd100Guía|r te dice qué toca ahora y dónde. Pulsa una fila para ver más, y su flecha para que te lleve hasta allí.",
    "The |cffffd100Guide|r tab tells you what to do now and where. Click a row to see more, and its arrow to be taken there." }, SIN_OPCIONES,
    function() return { { Lateral("guia"), L"Guía", "derecha" } } end },
  { "Moverte por la ruta", { "Pulsa |cffffd100Siguiente|r o activa el avance automático. |cffffd100Mi nivel|r te lleva al paso que te toca. Pulsa |cffffd100?|r para ver qué falta.",
    "Click |cffffd100Next|r or enable automatic advancement. |cffffd100My level|r takes you to your step. Click |cffffd100?|r to see what is missing." }, SIN_OPCIONES,
    function() return PiesGuia({ L"paso anterior", L"tu paso", L"salta el paso", L"¿qué falta?" }) end },
  { "La flecha", "La |cffffd100flecha|r de la pantalla te lleva a cada sitio y te dice a cuántos metros está. El botón marcado arriba a la derecha de la ventana la enseña o la esconde.", SIN_OPCIONES,
    function() return { { _G.GuiaAventureroFlecha, L"La flecha", "arriba" }, { UI().botonFlecha, L"Flecha sí / no", "arriba" } } end },
  { "La barra de la izquierda", { "Cada icono abre una parte de la guía. Prueba con estas. Al entrar en una mazmorra o en un campo de batalla, su mapa se abre solo.",
    "Each icon opens a part of the guide. Try these. When you enter a dungeon or a battleground, its map opens by itself." }, PartesTuto, MarcasBarra },
  { "Lo que hace la guía sola", { "Elige qué activar. En las rutas de facción del 1 al 59 aceptas y entregas a mano. Reparar usa tu oro. Mayús al abrir el vendedor evita el gasto.",
    "Choose what to enable. Accept and turn in faction route quests manually at levels 1–59. Repairs use your gold. Hold Shift when opening a vendor to skip repairs." }, OpcionesAutoTuto,
    function() local l = PiesGuia({ nil, nil, L"Siguiente" }); l[#l + 1] = { UI().botonOpciones, L"Ajustes", "derecha" }; return l end },
  { "Estilo de ruta", "Cuántas misiones extra mete la guía.", function()
      local l = {}
      for _, e in ipairs(GL.ESTILOS_RUTA or {}) do table.insert(l, { L(e.n), L(e.d), function() DB().estiloRuta = e.id end, function() return (DB().estiloRuta or "normal") == e.id end, nil, ICO .. (ESTILO_ICONO[e.id] or "INV_Misc_Map_01") }) end
      return l
    end },
  { "Tamaño de la ventana", "Lo puedes cambiar luego con el botón marcado, abajo en la barra de la izquierda, o con doble clic en el retrato.", function()
      return {
        { L"Completa", L"Todo a la vista", function() VistaPreviaTuto("completo") end, function() return TamanoActualTuto() == "completo" end },
        { L"Compacta", L"XP y el paso", function() VistaPreviaTuto("compacto") end, function() return TamanoActualTuto() == "compacto" end },
        { L"Franja", L"Lo mínimo", function() VistaPreviaTuto("franja") end, function() return TamanoActualTuto() == "franja" end },
      }
    end,
    function() return { { UI().botonCompacto, L"Tamaño", "derecha" } } end },
  -- 9.4.2: el color se elige en Ajustes › Aspecto (el tutorial, más corto)
  -- { L"Color de acento", L"Morado, dorado, el color de tu clase o verde.", function()
  --     local l = {}
  --     for _, id in ipairs({ "morado", "dorado", "clase", "verde" }) do
  --       local t = GL.BuscarTema and GL.BuscarTema(id)
  --       if t then table.insert(l, { t.nombre, nil, function() if GL.CambiarTema then GL.CambiarTema(id) end end, function() return GL.temaActivo == id end, t }) end
  --     end
  --     return l
  --   end },
}

local ICONOS_TUTO = { "INV_Misc_Map_01", "INV_Misc_Note_01", "Ability_Hunter_SniperShot", "INV_Misc_Book_09", "INV_Gizmo_02", "INV_Misc_Map02", "INV_Misc_Spyglass_03" }
local function PintarTuto()
  local i = tuto.i
  local pt = PANTALLAS[i]
  tuto.paso:SetText(C.GRIS .. L"Paso " .. i .. L" de " .. #PANTALLAS .. " · " .. string.lower(L(pt[1])) .. C.FIN)
  -- A12-02/03: rejilla con altura medida y desplazamiento si la pantalla es pequeña.
  local wInterior = math.max(100, tuto:GetWidth() - 42)
  tuto.contenido:SetWidth(wInterior)
  local desc = type(pt[2]) == "table" and pt[2][GL.ingles and 2 or 1] or L(pt[2])
  if GL.Cabecera103 then GL.Cabecera103(tuto, { icono = ICO .. (ICONOS_TUTO[i] or "INV_Misc_Map_01"), titulo = tuto.titulo, sub = tuto.paso, alto = 46, margen = 10 }) end
  tuto.desc:SetWidth(wInterior - 4)
  tuto.desc:SetText(desc)
  local hDesc = math.ceil(GL.Alto(tuto.desc, desc, 14, wInterior - 4))
  local y = math.max(18, hDesc) + 10
  for _, b in ipairs(tuto.opciones) do b:Hide() end
  local ops = pt[3]()
  local cols = i == 7 and 3 or 2
  local w = math.floor((wInterior - (cols - 1) * 6) / cols)
  local fila = {}
  local function ColocarFila()
    local h = 0
    for _, b in ipairs(fila) do h = math.max(h, b.altoNecesario) end
    for k, b in ipairs(fila) do
      b:SetHeight(h)
      if i == 7 then
        b.n:ClearAllPoints()
        b.n:SetPoint("TOP", b, "TOP", 0, -math.max(8, (h - b.altoTexto) / 2))
      end
      b:ClearAllPoints()
      b:SetPoint("TOPLEFT", tuto.contenido, "TOPLEFT", (k - 1) * (w + 6), -y)
      b:Show()
    end
    y = y + h + 6
    fila = {}
  end
  for k, o in ipairs(ops) do
    local b = tuto.opciones[k]
    if not b then
      b = CreateFrame("Button", nil, tuto.contenido, PLANTILLA)
      b.n = GL.Texto(b, "GameFontHighlight", "CENTER")
      b.d = GL.Texto(b, "GameFontHighlightSmall", "CENTER")
      b.ico = b:CreateTexture(nil, "ARTWORK")
      b.muestra = b:CreateTexture(nil, "ARTWORK")
      b.muestra:SetHeight(3)
      b.muestra:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 6, 5)
      b.muestra:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -6, 5)
      tuto.opciones[k] = b
    end
    b:SetWidth(w)
    local n, d = L(o[1]), o[2] and (C.GRIS .. L(o[2]) .. C.FIN) or ""
    local sitio = o[6] and 38 or 0   -- 10.2.4: con dibujo a la izquierda, el texto va a su lado
    local wt = w - 12 - sitio
    if o[6] then GL.V103.Icono(b.ico, o[6]); b.ico:ClearAllPoints(); b.ico:SetPoint("LEFT", b, "LEFT", 7, 0); b.ico:SetSize(28, 28); b.ico:Show() else b.ico:Hide() end
    b.n:SetJustifyH(o[6] and "LEFT" or "CENTER"); b.d:SetJustifyH(o[6] and "LEFT" or "CENTER")
    b.n:SetWidth(wt); b.d:SetWidth(wt)
    b.n:SetText(n); b.d:SetText(d)
    if b.n.SetWordWrap then b.n:SetWordWrap(true); b.d:SetWordWrap(true) end
    b.n:ClearAllPoints(); b.n:SetPoint("TOP", b, "TOP", sitio / 2, -8)
    b.d:ClearAllPoints(); b.d:SetPoint("TOP", b.n, "BOTTOM", 0, -4)
    local hn = math.ceil(GL.Alto(b.n, n, 14, wt))
    local hd = d ~= "" and math.ceil(GL.Alto(b.d, d, 12, wt)) or 0
    b.altoTexto = hn + 4 + hd
    b.altoNecesario = math.max(i == 7 and 62 or 48, 8 + b.altoTexto + 12)
    local elegido = o[4] and o[4]()
    local a = (o[5] and o[5].acento) or GL.COLOR.acento
    GL.Caja(b, elegido and { a[1], a[2], a[3], 0.18 } or GL.COLOR.caja, elegido and { a[1], a[2], a[3], 1 } or GL.COLOR.cajaBorde)
    if o[5] then b.muestra:SetColorTexture(a[1], a[2], a[3], 1); b.muestra:Show() else b.muestra:Hide() end
    if o[6] then b.ico:SetAlpha((not o[4] or elegido) and 1 or 0.45); if b.ico.SetDesaturated then b.ico:SetDesaturated(o[4] ~= nil and not elegido) end end
    b:SetScript("OnClick", function() o[3](); PintarTuto() end)
    fila[#fila+1] = b
    if #fila == cols or k == #ops then ColocarFila() end
  end
  tuto.contenido:SetHeight(math.max(1, y + 2))
  local maxAlto = math.max(180, (tonumber(UIParent:GetHeight()) or 600) - 32)
  tuto:SetHeight(math.min(maxAlto, math.max(180, y + 122)))
  if tuto.ultimoPaso ~= i then tuto.scroll:SetVerticalScroll(0) end
  tuto.ultimoPaso = i
  GL.Mostrar(tuto.atras, i > 1)
  if tuto.siguiente.texto then tuto.siguiente.texto:SetText(i == #PANTALLAS and L"Empezar" or L"Siguiente ›") end
  local ac = GL.COLOR.acento
  tuto.raya:SetColorTexture(ac[1], ac[2], ac[3], 1)
  -- 9.7.9.8: marca en amarillo lo que explica esta pantalla
  local ok, lista = pcall(pt[4] or SIN_OPCIONES)
  PonerMarcas(ok and lista or nil)
end

-- 9.7.9.8: el tutorial va al lado de la ventana de la guía, no encima, para que se vea lo que está marcado
Colocar = function()
  tuto:ClearAllPoints()
  local modo = TamanoActualTuto()
  local f = (modo == "franja" and _G.GuiaAventureroFranja) or (modo == "compacto" and _G.GuiaAventureroCompacto) or GL.frame
  if f and f.IsVisible and f:IsVisible() then
    local function Esc(x) return tonumber(x and x.GetEffectiveScale and x:GetEffectiveScale()) or 1 end
    local k = Esc(f) / Esc(UIParent)
    local der = (tonumber(f:GetRight()) or 0) * k
    local izq = (tonumber(f:GetLeft()) or 0) * k
    local ancho = tonumber(UIParent:GetWidth()) or 0
    local wt = (tonumber(tuto:GetWidth()) or 400) + 30
    if ancho > 0 and der + wt <= ancho then tuto:SetPoint("LEFT", f, "RIGHT", 24, 0); return end
    if izq >= wt then tuto:SetPoint("RIGHT", f, "LEFT", -24, 0); return end
  end
  tuto:SetPoint("CENTER", UIParent, "CENTER", 0, 120)
end

local function Terminar(completado)
  if completado == true and type(GuiaAventureroDB) == "table" then DB().tutorialR12 = false end
  tuto:Hide()
  QuitarMarcas()
  DB().tamanoElegido = nil -- descartar un borrador de versiones anteriores
end

function GL.Tutorial9(i)
  if not tuto then
    tuto = CreateFrame("Frame", "GuiaAventureroTutorial", UIParent, PLANTILLA)
    tuto:SetSize(480, 230)
    tuto:SetClampedToScreen(true)
    tuto:SetFrameStrata("DIALOG")
    tuto:EnableMouse(true)
    tuto:SetScript("OnHide", function() QuitarMarcas() end)   -- 9.7.9.8: que no se queden marcas sueltas
    GL.Caja(tuto, GL.COLOR.fondo, GL.COLOR.borde)
    tuto.raya = tuto:CreateTexture(nil, "ARTWORK")
    tuto.raya:SetHeight(2)
    tuto.raya:SetPoint("TOPLEFT", tuto, "TOPLEFT", 1, -1)
    tuto.raya:SetPoint("TOPRIGHT", tuto, "TOPRIGHT", -1, -1)
    tuto.titulo = GL.Texto(tuto, "GameFontNormalLarge")
    tuto.titulo:SetPoint("TOPLEFT", tuto, "TOPLEFT", 10, -10)
    tuto.titulo:SetText(L"Bienvenido a la Guía del Aventurero")
    tuto.paso = GL.Texto(tuto, "GameFontHighlightSmall")
    tuto.paso:SetPoint("TOPLEFT", tuto, "TOPLEFT", 10, -32)
    tuto.scroll = CreateFrame("ScrollFrame", nil, tuto, "UIPanelScrollFrameTemplate")
    tuto.scroll:SetPoint("TOPLEFT", tuto, "TOPLEFT", 10, -56)
    tuto.scroll:SetPoint("BOTTOMRIGHT", tuto, "BOTTOMRIGHT", -32, 60)
    tuto.contenido = CreateFrame("Frame", nil, tuto.scroll)
    tuto.scroll:SetScrollChild(tuto.contenido)
    tuto.desc = GL.Texto(tuto.contenido, "GameFontHighlightSmall")
    tuto.desc:SetPoint("TOPLEFT", tuto.contenido, "TOPLEFT", 0, 0)
    if tuto.desc.SetWordWrap then tuto.desc:SetWordWrap(true) end
    tuto.opciones = {}
    tuto.atras = GL.CrearBoton(tuto, L"‹ Atrás", function() tuto.i = math.max(1, tuto.i - 1); PintarTuto() end, nil, 22)
    tuto.atras:SetWidth(90)
    tuto.atras:SetPoint("BOTTOMLEFT", tuto, "BOTTOMLEFT", 10, 30)
    tuto.siguiente = GL.CrearBoton(tuto, L"Siguiente ›", function()
      if tuto.i >= #PANTALLAS then Terminar(true) else tuto.i = tuto.i + 1; PintarTuto() end
    end, nil, 22, "accion")
    tuto.siguiente:SetWidth(110)
    tuto.siguiente:SetPoint("BOTTOMRIGHT", tuto, "BOTTOMRIGHT", -10, 30)
    tuto.saltar = GL.CrearBoton(tuto, L"Saltar", function() Terminar(false) end, nil, 22)
    tuto.saltar:SetWidth(80)
    tuto.saltar:SetPoint("RIGHT", tuto.siguiente, "LEFT", -6, 0)
    tuto.nunca = GL.CrearBoton(tuto, L"No volver a mostrarlo en este personaje", function()
      Terminar(true)
    end, nil, 18)
    tuto.nunca:SetPoint("BOTTOMLEFT", tuto, "BOTTOMLEFT", 10, 6)
    tuto.nunca:SetPoint("BOTTOMRIGHT", tuto, "BOTTOMRIGHT", -10, 6)
    if GL.Ayuda then GL.Ayuda(tuto.nunca, L"No volver a mostrarlo", L"Con /ga tutorial lo puedes ver igual. También en Ajustes › General.") end
  end
  tuto:SetWidth(math.max(320, math.min(480, (tonumber(UIParent:GetWidth()) or 512) - 32)))
  tuto.i = math.max(1, math.min(math.floor(tonumber(i) or 1), #PANTALLAS))
  tuto.ultimoPaso = nil
  Colocar()
  tuto:Show()
  PintarTuto()
end

------------------------------------------------------------------------
-- /ga memoria
------------------------------------------------------------------------
local SECCIONES = { { "guia", "Guía" }, { "talentos", "Talentos" }, { "equipojce", "Equipo JcE" }, { "equipojcj", "Equipo JcJ" }, { "oficios", "Profesiones" }, { "exploracion", "Exploración" },
  { "mazmorras", "Mazmorras y bandas" }, { "reputacion", "Reputación" }, { "biblioteca", "Biblioteca" }, { "cuenta", "Cuenta" }, { "coleccion", "Colección" } }
-- 9.7.9.1: mide dos veces, antes y después de recoger la basura de Lua, para distinguir lo que la guía usa de verdad
-- de lo que el juego aún no ha limpiado (sin tener que escribir un /run, que el juego avisa como script personalizado).
local function MemoriaGuia()
  if not (UpdateAddOnMemoryUsage and GetAddOnMemoryUsage) then return nil end
  pcall(UpdateAddOnMemoryUsage)
  local ok, v = pcall(GetAddOnMemoryUsage, "GuiaAventurero")
  return ok and Num(v) or nil
end
local function TextoKB(kb)
  return (kb >= 1024) and GL.FormatoDecimal(string.format("%.1f MB", kb / 1024)) or (math.floor(kb) .. " KB")
end
function GL.TextoMemoria()
  local kb = MemoriaGuia()
  local limpia
  if kb and collectgarbage then
    pcall(collectgarbage, "collect")
    limpia = MemoriaGuia()
  end
  local cargadas, sin = {}, {}
  for _, s in ipairs(SECCIONES) do
    if s[1] == "guia" or s[1] == "talentos" or s[1] == "oficios" or GL.modos[s[1]] then table.insert(cargadas, L(s[2])) else table.insert(sin, L(s[2])) end
  end
  local mem = kb and TextoKB(kb) or L"el juego no lo dice"
  if kb and limpia then mem = mem .. L" (en uso de verdad, tras limpiar: " .. TextoKB(limpia) .. ")" end
  local txt = L"memoria: " .. mem .. L". Cargadas: " .. table.concat(cargadas, ", ") .. "."
  if #sin > 0 then txt = txt .. L" Sin cargar todavía: " .. table.concat(sin, ", ") .. "." end
  if GL.ContinenteActual then txt = txt .. L" Opcionales cargadas: " .. GL.ContinenteActual() .. "." end
  if GetAddOnCPUUsage and GetCVar and GetCVar("scriptProfile") == "1" then
    local ok, ms = pcall(GetAddOnCPUUsage, "GuiaAventurero")
    if ok and Num(ms) then txt = txt .. L" CPU: " .. math.floor(ms) .. L" ms desde que cargó." end
  end
  return txt
end
GL.comandos = GL.comandos or {}
GL.comandos["memoria"] = function() if GL.Mensaje then GL.Mensaje(GL.TextoMemoria()) end end

------------------------------------------------------------------------
-- Ajustes y arranque
------------------------------------------------------------------------
GL.ajustesInterfaz = GL.ajustesInterfaz or {}
table.insert(GL.ajustesInterfaz, { "daltonico", "Colores para daltónicos",
  "Cambia los verdes y rojos (distancia, flecha, avisos, contadores y la barra de XP) por colores que se distinguen mejor. Lo urgente lleva además «!».",
  function() return DB().daltonico or "no" end, function(v) DB().daltonico = (v ~= "no") and v or nil; GL.AplicarDaltonico() end,
  pestana = "aspecto", opciones = { { "no", "No" }, { "rojoverde", "Rojo-verde" }, { "azulamarillo", "Azul-amarillo" } } })
table.insert(GL.ajustesInterfaz, { "cargarAlAbrir", "Cargar cada sección al abrirla",
  "Reputación, Biblioteca, Colección, Grupo y Buscar se crean al abrirlos por primera vez. /ga memoria dice cuánto ocupa.",
  function() return Si("cargarAlAbrir") end, function(v) DB().cargarAlAbrir = v end, pestana = "datos" })

GL.perezosos = GL.perezosos or {}
GL.perezosos.grupo = CrearGrupo
GL.perezosos.buscar = CrearBuscador

table.insert(GL.alIniciar, function()
  local ui = GL.ui
  if not (ui and GL.BotonLateral and GL.frame) then return end
  if GL.LADO then GL.LADO.grupo = true; GL.LADO.buscar = true end
  local x = GL.LAT_X or (GL.RAIL - 36) / 2
  -- Grupo: tras los iconos de abajo de la raya; solo se ve en grupo
  local bg = GL.BotonLateral("grupo", L"Grupo", "Interface\\Icons\\INV_Misc_GroupLooking", L"En qué paso va cada compañero y qué misiones compartís.", function()
    if DB().modo == "grupo" then GL.AbrirModo(DB().modoGuia or "guia") else GL.AbrirModo("grupo") end
  end)
  bg:SetPoint("TOPLEFT", GL.frame, "TOPLEFT", x, ui.yLateral or -300)
  table.insert(ui.lado, bg)
  GL._botonGrupo = bg
  -- Buscar: abajo, encima del de tamaño
  local bb = GL.BotonLateral("buscar", L"Buscar", "Interface\\Icons\\Spell_Holy_MindVision", L"Misiones, PNJ, mazmorras, jefes y ajustes.", function()
    if DB().modo == "buscar" then GL.AbrirModo(DB().modoGuia or "guia") else GL.AbrirModo("buscar"); if busca.caja then busca.caja:SetFocus() end end
  end)
  bb:SetPoint("BOTTOMLEFT", GL.frame, "BOTTOMLEFT", x, 6 + 2 * (GL.LAT_PASO or 34))   -- 10.0.1: encima de tamaño y opciones
  -- 9.5: Buscar llevaba el mismo catalejo que Exploración. Ahora una lupa (la de las cajas de búsqueda del juego);
  -- si el cliente no la trae, se queda el ojo de Visión mental.
  if bb.icono and bb.icono.SetTexture then
    local ok, puesto = pcall(bb.icono.SetTexture, bb.icono, "Interface\\Common\\UI-Searchbox-Icon")
    if not ok or puesto == false then bb.icono:SetTexture("Interface\\Icons\\Spell_Holy_MindVision") else bb.icono:SetTexCoord(0, 1, 0, 1) end
  end
  table.insert(ui.lado, bb)
  if not Si("cargarAlAbrir") or DB().modo == "grupo" then CrearGrupo() end
  if not Si("cargarAlAbrir") or DB().modo == "buscar" then CrearBuscador() end
  MirarGrupo()
  if DB().daltonico then pcall(GL.AplicarDaltonico) end
  local f = CreateFrame("Frame")
  f:RegisterEvent("GROUP_ROSTER_UPDATE")
  f:RegisterEvent("CHAT_MSG_ADDON")
  f:SetScript("OnEvent", function(_, evento, prefijo)
    if evento == "CHAT_MSG_ADDON" then
      if issecretvalue and issecretvalue(prefijo) then return end
      if prefijo ~= "GuiaAventurero" then return end
    elseif evento ~= "GROUP_ROSTER_UPDATE" then return end
    if evento == "GROUP_ROSTER_UPDATE" then pcall(MirarGrupo) end
    pcall(Contadores)
    if DB().modo == "grupo" and grupo.panel and grupo.panel:IsVisible() then pcall(GL.RefrescarGrupo) end
  end)
end)
GL.trasRefrescar = GL.trasRefrescar or {}
table.insert(GL.trasRefrescar, function() pcall(Contadores) end)
GL._barra9 = { Resultados = Resultados, Contadores = Contadores, CrearBuscador = CrearBuscador }

-- (el fundido al cambiar de pestaña ya lo hace Detalles.lua desde la 8.9.1: ajuste «fundido»)
