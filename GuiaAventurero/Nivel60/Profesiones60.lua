-- Nivel60/Profesiones60.lua (10.1.0 · F05): profesiones al nivel 60, en una tarjeta de la Guía (modo contenido final).
-- Solo lee lo que da el cliente y datos que la guía ya tiene con su fuente:
--   · Nivel y tope: GL.NivelProfesion (el mismo lector que usa la ruta, sin cambiarlo).
--   · Especialización: GL.EstadoEspecialidades975 / GL.AvisoEspecialidades975 (libro de hechizos; «sin confirmar»
--     si el cliente no lo dice).
--   · Recolección al máximo: GL.MisRecolecciones (tramos y zonas de Recoleccion.lua).
--   · Recetas: solo las que el jugador ha visto en la ventana de la profesión (se cuentan al abrirla). Sin abrirla
--     dice «sin leer»; nunca afirma que conoces o te faltan recetas que no ha podido leer.
-- Cada línea abre la profesión que ya existe (sin ventanas nuevas); por debajo de 300 se puede fijar como objetivo.
-- No usa pasos de la ruta (ni el último paso de la subida). No toca la ruta ni el motor. Creado por JKRiveroF.

local _, GL = ...
if type(GL) ~= "table" or not GL.N60 or not GL.N60.Obj then return end
local L = GL.L
local C = GL.colores
local N, O = GL.N60, GL.N60.Obj
local P = {}
N.Profesiones = P
local PLANTILLA = BackdropTemplateMixin and "BackdropTemplate" or nil
local GRIS = "|cff8a8d99"
local MAXIMO = 300

-- Profesiones conocidas: id de habilidad, nombre ES/EN y si es principal. Recolección: tiene tramos de zonas.
P.LISTA = {
  { skill = 171, es = "Alquimia", en = "Alchemy", principal = true },
  { skill = 164, es = "Herrería", en = "Blacksmithing", principal = true },
  { skill = 333, es = "Encantamiento", en = "Enchanting", principal = true },
  { skill = 202, es = "Ingeniería", en = "Engineering", principal = true },
  { skill = 165, es = "Peletería", en = "Leatherworking", principal = true },
  { skill = 197, es = "Sastrería", en = "Tailoring", principal = true },
  { skill = 182, es = "Herboristería", en = "Herbalism", principal = true, recoleccion = true },
  { skill = 186, es = "Minería", en = "Mining", principal = true, recoleccion = true },
  { skill = 393, es = "Desuello", en = "Skinning", principal = true, recoleccion = true },
  { skill = 185, es = "Cocina", en = "Cooking" },
  { skill = 129, es = "Primeros auxilios", en = "First Aid" },
  { skill = 356, es = "Pesca", en = "Fishing" },
}

local function Seguro(fn, ...)
  if type(fn) ~= "function" then return nil end
  local ok, a, b, c = pcall(fn, ...)
  if ok then return a, b, c end
end
local function Publico(v) return not (issecretvalue and issecretvalue(v)) end
local function Entero(v) return Publico(v) and type(v) == "number" and v == v and v >= 0 and v < math.huge and v % 1 == 0 end
local function Texto(v) return Publico(v) and type(v) == "string" and v ~= "" end
local function Nombre(p) return GL.ingles and p.en or p.es end
-- mayúsculas también para las vocales con tilde y la eñe (string.upper no las cambia)
local TILDES = { ["á"] = "Á", ["é"] = "É", ["í"] = "Í", ["ó"] = "Ó", ["ú"] = "Ú", ["ñ"] = "Ñ", ["ü"] = "Ü" }
local function Mayusculas(s)
  s = string.upper(s)
  for k, v in pairs(TILDES) do s = s:gsub(k, v) end
  return s
end
P.Mayusculas = Mayusculas
P.Nombre = Nombre

-- skill a partir del nombre que da el cliente (ES o EN, con los alias de la guía)
local function SkillDeNombre(nombre)
  if not Texto(nombre) then return nil end
  local clave = GL.ClaveProfesion and GL.ClaveProfesion(nombre) or string.lower(nombre)
  if not clave then return nil end
  for _, p in ipairs(P.LISTA) do
    for _, n in ipairs({ p.es, p.en }) do
      local k = GL.ClaveProfesion and GL.ClaveProfesion(n) or string.lower(n)
      if k == clave then return p.skill end
    end
  end
end
P.SkillDeNombre = SkillDeNombre

------------------------------------------------------------------------
-- Recetas vistas en la ventana de la profesión (se guardan por personaje en n60.recetas[skill])
------------------------------------------------------------------------
local function Contar(num, info)
  local n = Seguro(num)
  if not Entero(n) or n == 0 or n > 2000 then return nil end
  local c = 0
  for i = 1, n do
    local nombre, tipo = info(i)
    if Texto(nombre) and tipo ~= "header" and tipo ~= "subheader" then c = c + 1 end
  end
  return c > 0 and c or nil
end
local function Leer(linea, num, info)
  if type(linea) ~= "function" or type(num) ~= "function" or type(info) ~= "function" then return nil end
  local nombre, rango = Seguro(linea)
  local skill = SkillDeNombre(nombre)
  if not skill then return nil end
  local n = Contar(num, function(i) local a, b, c = Seguro(info, i); return a, (Texto(c) and c) or b end)
  if not n then return nil end
  return skill, n, Entero(rango) and rango or nil
end
-- GetTradeSkillInfo(i) → nombre, tipo ; GetCraftInfo(i) → nombre, subnombre, tipo
function P.LeerVentana()
  local d = N.Datos(); if not d then return nil end
  local skill, n, rango = Leer(GetTradeSkillLine, GetNumTradeSkills, function(i) local a, b = GetTradeSkillInfo(i); return a, nil, b end)
  if not skill then skill, n, rango = Leer(GetCraftDisplaySkillLine, GetNumCrafts, GetCraftInfo) end
  if not skill then return nil end
  if type(d.recetas) ~= "table" then d.recetas = {} end
  d.recetas[skill] = { n = n, nivel = rango }
  return skill, n
end
local function Recetas(skill)
  local d = N.Datos()
  local r = d and type(d.recetas) == "table" and d.recetas[skill]
  if type(r) ~= "table" or not Entero(r.n) or r.n < 1 then return nil end
  return r
end
P.Recetas = Recetas

------------------------------------------------------------------------
-- Datos
------------------------------------------------------------------------
local function Recoleccion(skill)
  if type(GL.MisRecolecciones) ~= "function" then return nil end
  local lista = Seguro(GL.MisRecolecciones)
  if type(lista) ~= "table" then return nil end
  for _, r in ipairs(lista) do
    if type(r) == "table" and r.prof and r.prof.skill == skill and r.tramo then
      local zonas = {}
      for i, z in ipairs(r.zonas or {}) do if i <= 3 and Texto(z.nombre) then zonas[#zonas + 1] = z.nombre end end
      return { que = L(r.tramo.que or ""), zonas = zonas }
    end
  end
end

-- { estado = "ok", lista = { ... }, principales = n } ; estado "desconocido" si no hay lector de profesiones
function P.Lista()
  if type(GL.NivelProfesion) ~= "function" then return { estado = "desconocido", lista = {}, principales = 0 } end
  local r = { estado = "ok", lista = {}, principales = 0, errores = 0 }
  for _, p in ipairs(P.LISTA) do
    local ok, nivel, tope = pcall(GL.NivelProfesion, { skill = p.skill, nombre = p.es })
    if not ok then r.errores = r.errores + 1 end   -- N60-14: un error no es «no la tienes»
    if ok and Entero(nivel) and nivel > 0 then
      tope = Entero(tope) and tope >= nivel and tope or nil
      local e = { p = p, skill = p.skill, nombre = Nombre(p), nivel = nivel, tope = tope, principal = p.principal }
      if nivel >= MAXIMO then e.estado = "max"
      elseif tope and nivel >= tope then e.estado = "tope"
      else e.estado = "subiendo" end
      if GL.EstadoEspecialidades975 then
        local est = Seguro(GL.EstadoEspecialidades975, p.skill)
        if est and (est == "aprendida" or est == "conflicto" or e.estado == "max") then
          e.espec = GL.AvisoEspecialidades975 and Seguro(GL.AvisoEspecialidades975, p.skill) or nil
        end
      end
      if p.recoleccion then e.recoleccion = Recoleccion(p.skill)
      elseif p.principal then e.recetas = Recetas(p.skill) end
      if p.principal then r.principales = r.principales + 1 end
      table.insert(r.lista, e)
    end
  end
  -- N60-10: el lector devuelve nil tanto si no tienes la profesión como si no la ha podido leer. Sin ninguna
  -- encontrada, solo se afirma «ninguna» si el cliente ha dado una lista de habilidades válida.
  if #r.lista == 0 and (r.errores > 0 or not P.ListaValida()) then r.estado = "desconocido"
  elseif r.errores > 0 or (#r.lista > 0 and
    (C_SkillInfo or GetNumSkillLines or GetProfessions) and not P.ListaValida()) then r.parcial = true end
  return r
end

-- Una fila válida no demuestra que la lista completa sea legible (N60-10).
function P.ListaValida()
  local moderna = C_SkillInfo and type(C_SkillInfo.GetNumSkillLines) == "function" and
    type(C_SkillInfo.GetSkillLineInfo) == "function"
  if moderna or (type(GetNumSkillLines) == "function" and type(GetSkillLineInfo) == "function") then
    local n = Seguro(moderna and C_SkillInfo.GetNumSkillLines or GetNumSkillLines)
    if not Entero(n) or n == 0 or n > 1000 then return false end
    local leida = false
    for i = 1, n do
      local nombre, cabecera, plegada, rango
      if moderna then
        local info = Seguro(C_SkillInfo.GetSkillLineInfo, i)
        if not Publico(info) or type(info) ~= "table" then return false end
        nombre, cabecera, plegada, rango = info.name, info.isHeader, info.isCollapsed, info.rank
      else
        local ok
        ok, nombre, cabecera, plegada, rango = pcall(GetSkillLineInfo, i)
        -- La tercera respuesta clásica es isExpanded. La moderna es isCollapsed.
        if not ok or not Publico(plegada) then return false end
        plegada = plegada == false or plegada == 0
      end
      if not Texto(nombre) or not Publico(cabecera) or not Publico(plegada) then return false end
      if cabecera == true or cabecera == 1 then
        if plegada == true or plegada == 1 then return false end
      else
        -- La API clásica puede dar solo un nombre en líneas ajenas a las profesiones.
        if not Publico(rango) or (rango ~= nil and not Entero(rango)) then return false end
        if not rango or rango == 0 then
          if moderna or SkillDeNombre(nombre) then return false end
        end
        leida = true
      end
    end
    if not leida then return false end
  elseif not (type(GetProfessions) == "function" and type(GetProfessionInfo) == "function") then
    return false
  end
  if type(GetProfessions) == "function" and type(GetProfessionInfo) == "function" then
    local indices = { pcall(GetProfessions) }
    if not indices[1] then return false end
    for i = 2, 7 do
      local id = indices[i]
      if not Publico(id) then return false end
      if id ~= nil then
        if not Entero(id) or id == 0 then return false end
        local nombre, _, rango = Seguro(GetProfessionInfo, id)
        if not Texto(nombre) or not Entero(rango) or rango == 0 then return false end
      end
    end
  end
  return true
end

local function Abrir(skill)
  return function()
    if GL.MostrarVentanaCompletaR10 then pcall(GL.MostrarVentanaCompletaR10) end
    if not (GL.AbrirProfesion976 and Seguro(GL.AbrirProfesion976, skill)) and GL.AbrirModo then pcall(GL.AbrirModo, "oficios") end
  end
end
local function AbrirOficios()
  if GL.MostrarVentanaCompletaR10 then pcall(GL.MostrarVentanaCompletaR10) end
  if GL.AbrirModo then pcall(GL.AbrirModo, "oficios") end
end

-- Filas: { etiqueta, texto, accion, fijar, ayuda2 }
function P.Filas()
  local filas = {}
  if N.PlanProf and N.PlanProf.LibranzasActivas then
    for _, v in ipairs(N.PlanProf.LibranzasActivas()) do
      local nombre = Seguro(GetItemInfo, v.producto)
      table.insert(filas, { etiqueta = L"LIBRANZA" .. " #" .. v.q,
        texto = L"Producto solicitado" .. " · " .. (Texto(nombre) and nombre or ("#" .. v.producto)) ..
          " · " .. L"Documento" .. " #" .. v.objeto, accion = AbrirOficios })
    end
  end
  local r = P.Lista()
  if r.estado ~= "ok" then
    table.insert(filas, { etiqueta = L"PROFESIONES", texto = GRIS .. L"No puedo leer tus profesiones ahora." .. "|r", accion = AbrirOficios })
    return filas   -- sin «no tienes»
  end
  if r.parcial then
    table.insert(filas, { etiqueta = L"PROFESIONES", texto = GRIS .. L"Lectura parcial: alguna profesión no se ha podido leer ahora." .. "|r", accion = AbrirOficios })
  elseif r.principales == 0 then
    table.insert(filas, { etiqueta = L"PROFESIONES", texto = GRIS .. L"No tienes profesiones principales. En Profesiones puedes ver qué aprender y dónde." .. "|r", accion = AbrirOficios })
  end
  for _, e in ipairs(r.lista) do
    local cab = Mayusculas(e.nombre) .. "  " .. GRIS .. e.nivel .. "/" .. (e.tope or "?") .. "|r"
    local partes = {}
    if e.estado == "max" then
      table.insert(partes, C.VERDE .. L"Al máximo" .. C.FIN)
    elseif e.estado == "tope" then
      table.insert(partes, C.AMARILLO .. L"En el tope de tu rango: aprende el siguiente con un instructor" .. C.FIN)
    else
      table.insert(partes, C.AMARILLO .. (MAXIMO - e.nivel) .. L" puntos hasta 300" .. C.FIN .. GRIS .. L" · plan de subida en Profesiones|r")
    end
    if e.espec then table.insert(partes, GRIS .. e.espec .. "|r") end
    if e.recoleccion then
      local z = #e.recoleccion.zonas > 0 and (" · " .. table.concat(e.recoleccion.zonas, ", ")) or ""
      table.insert(partes, GRIS .. e.recoleccion.que .. z .. "|r")
    elseif e.principal then
      if e.recetas then
        table.insert(partes, GRIS .. e.recetas.n .. L" recetas vistas en la ventana de la profesión (ábrela para actualizar)" .. "|r")
      else
        table.insert(partes, GRIS .. L"Recetas sin leer: abre la ventana de la profesión una vez." .. "|r")
      end
    end
    if e.principal and not e.recoleccion and N.PlanProf and N.PlanProf.Linea then   -- Alpha 13 (A05)
      local ok, linea = pcall(N.PlanProf.Linea, e.skill)
      if ok and linea then table.insert(partes, linea) end
    end
    local fila = { etiqueta = cab, texto = table.concat(partes, "\n"), accion = Abrir(e.skill) }
    if e.estado ~= "max" then
      fila.fijar = function() O.Anadir({ tipo = "profesion", skill = e.skill, nombre = e.nombre, meta = MAXIMO }, true) end
      fila.ayuda2 = L"Fija como objetivo: " .. e.nombre .. " 300"
    end
    table.insert(filas, fila)
  end
  return filas
end

------------------------------------------------------------------------
-- Tarjeta «NIVEL 60 · PROFESIONES»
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
  f.b1:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, -2)
  f.b2 = GL.CrearBoton(f, L"Fijar", function(self) if self.accion then self.accion(); if GL.Refrescar then pcall(GL.Refrescar) end end end, nil, 18); f.b2:SetWidth(44)
  f.b2:SetPoint("RIGHT", f.b1, "LEFT", -4, 0)
  t.filas[i] = f
  return f
end

local function Tarjeta(panel, y, ancho)
  if t then t:Hide() end
  if not N.TarjetaVisible("profesiones") then return 0 end
  if not t then
    t = CreateFrame("Frame", nil, panel, PLANTILLA)
    t.titulo = GL.Texto(t, "GameFontNormalSmall")
    t.titulo:SetPoint("TOPLEFT", t, "TOPLEFT", 10, -7)
    t.plegar = GL.CrearBoton(t, "–", function()
      local d = N.Datos(); if d then d.profPlegado = not d.profPlegado end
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
  t.titulo:SetText(C.AMARILLO .. L"NIVEL 60 · PROFESIONES" .. C.FIN)
  local d = N.Datos() or {}
  t.plegar.texto:SetText(d.profPlegado and "+" or "–")
  for _, f in ipairs(t.filas) do f:Hide() end
  local h = 26
  if not d.profPlegado then
    local ok, filas = pcall(P.Filas)
    if not ok then if GL.Fallo then GL.Fallo("N60 profesiones", filas) end; filas = {} end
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
P.Tarjeta = Tarjeta
P.TarjetaFrame = function() return t end
do   -- después de mazmorras (o de personaje / objetivo)
  local pos = #GL.tarjetasGuia + 1
  for i, f in ipairs(GL.tarjetasGuia) do
    if (N.Mazmorras and f == N.Mazmorras.Tarjeta) or (N.Personaje and f == N.Personaje.Tarjeta) or (N.Ventanas and f == N.Ventanas.Tarjeta) then pos = i + 1 end
  end
  table.insert(GL.tarjetasGuia, pos, Tarjeta)
end

-- Al abrir la ventana de una profesión se cuentan sus recetas; los cambios de habilidad refrescan (máx. 1/s).
local ev = CreateFrame("Frame")
for _, e in ipairs({ "TRADE_SKILL_SHOW", "TRADE_SKILL_LIST_UPDATE", "CRAFT_SHOW", "CRAFT_UPDATE", "SKILL_LINES_CHANGED" }) do
  if GL.EventoOpcional then GL.EventoOpcional(ev, e) else pcall(ev.RegisterEvent, ev, e) end
end
local espera = false
ev:SetScript("OnEvent", function(_, e)
  if e ~= "SKILL_LINES_CHANGED" then pcall(P.LeerVentana) end
  if espera or not N.Activo() then return end
  espera = true
  local function Hacer() espera = false; if N.Activo() and GL.Refrescar and GL.frame and GL.frame:IsShown() then pcall(GL.Refrescar) end end
  if C_Timer and C_Timer.After then C_Timer.After(1, Hacer) else Hacer() end
end)
