-- Incidencias/Nucleo.lua (10.1.0 · rama «incidencias», previsto para Alpha 21): núcleo del reporte de incidencias.
-- Solo datos y texto, sin interfaz:
--   · las categorías de incidencia y, para cada una, el módulo relacionado y los datos técnicos pertinentes;
--   · el contrato de los proveedores de diagnóstico (GL.Incidencias.RegistrarProveedor), para que cualquier
--     módulo, incluidos los futuros (rutas L44, motores de equipo), aporte datos sin tocar este archivo;
--   · el filtro de privacidad: nunca sale el nombre del personaje, el reino, la hermandad, la cuenta, el BattleTag,
--     correos, direcciones IP ni nada que el jugador haya excluido;
--   · el borrador (un único borrador por personaje, con un tope de letras por campo) y el identificador local;
--   · el texto del informe en cuatro formatos para enviarlo a mano: GitHub Issues, Discord, correo y CurseForge.
-- No hay temporizadores, ni OnUpdate, ni eventos: todo se calcula cuando el jugador lo pide. No instala ningún
-- manejador de errores (lee los que ya apunta GL.Fallo). No hace conexiones ni envía nada. Creado por JKRiveroF.

local _, GL = ...
if type(GL) ~= "table" or not GL.colores then return end
local L = GL.L

local I = GL.Incidencias or {}
GL.Incidencias = I
I.VERSION = 1                -- versión del contrato de proveedores
I.ESQUEMA = 1                -- versión de GuiaAventureroDB.incidencias
I.MAX_LETRAS = 2000          -- por campo de texto del borrador
I.MAX_VALOR = 300            -- por dato técnico
I.MAX_PROVEEDORES = 64       -- tope de proveedores registrados (no se acumulan sin límite)
I.LIMITE_DISCORD = 2000      -- un mensaje de Discord

------------------------------------------------------------------------
-- Categorías. id estable (va en el informe entre corchetes), nombre en español (se traduce con L),
-- módulo relacionado y datos pertinentes (ids de proveedor). «mision» y «objeto»: el formulario pide ese id.
------------------------------------------------------------------------
local BASE = { "addon", "cliente", "idioma" }
local function Con(...)
  local t = {}
  for _, k in ipairs(BASE) do t[#t + 1] = k end
  for i = 1, select("#", ...) do t[#t + 1] = (select(i, ...)) end
  return t
end
I.CATEGORIAS = {
  { id = "lua", n = "Error de Lua", modulo = "Núcleo de la guía",
    datos = Con("personaje", "zona", "ruta", "paso", "modoLeveo", "questie", "ultimoError", "rendimiento", "interfaz") },
  { id = "mision", n = "Error de misión", modulo = "Misiones y pasos de la ruta", mision = true,
    datos = Con("personaje", "zona", "coordenadas", "ruta", "paso", "mision", "modoLeveo", "questie", "ultimoError") },
  { id = "ruta", n = "Error de ruta de leveo", modulo = "Rutas de leveo", mision = true,
    datos = Con("personaje", "zona", "coordenadas", "ruta", "paso", "mision", "modoLeveo", "questie", "ultimoError") },
  { id = "coordenadas", n = "Coordenadas incorrectas", modulo = "Flecha, mapa y coordenadas", mision = true,
    datos = Con("personaje", "zona", "coordenadas", "ruta", "paso", "mision", "questie") },
  { id = "mazmorra", n = "Problema con una mazmorra o banda", modulo = "Mazmorras y bandas", objeto = true,
    datos = Con("personaje", "especializacion", "zona", "coordenadas", "objeto", "modoEquipo", "ultimoError") },
  { id = "equipo", n = "Error de equipo", modulo = "Equipo y comparador", objeto = true,
    datos = Con("personaje", "especializacion", "objeto", "modoEquipo", "modoLeveo", "ultimoError") },
  { id = "profesion", n = "Error de profesión", modulo = "Profesiones", objeto = true,
    datos = Con("personaje", "zona", "coordenadas", "objeto", "ultimoError") },
  { id = "talentos", n = "Error de talentos o hechizos", modulo = "Talentos y hechizos",
    datos = Con("personaje", "especializacion", "modoLeveo", "ultimoError") },
  { id = "interfaz", n = "Problema de interfaz", modulo = "Interfaz y ventanas",
    datos = Con("personaje", "interfaz", "modoLeveo", "questie", "ultimoError") },
  { id = "rendimiento", n = "Problema de rendimiento", modulo = "Rendimiento",
    datos = Con("personaje", "zona", "questie", "rendimiento", "interfaz", "ultimoError") },
  { id = "traduccion", n = "Error de traducción", modulo = "Traducciones (ES/EN)", mision = true, objeto = true,
    datos = Con("zona", "ruta", "paso", "mision", "objeto") },
  { id = "sugerencia", n = "Sugerencia", modulo = "Sugerencias",
    datos = Con("personaje") },
  { id = "otros", n = "Otros", modulo = "Sin clasificar", mision = true, objeto = true,
    datos = Con("personaje", "zona", "ruta", "paso", "modoLeveo", "questie", "ultimoError") },
}
local PORID = {}
for _, c in ipairs(I.CATEGORIAS) do PORID[c.id] = c end
function I.Categoria(id) return PORID[id] end

------------------------------------------------------------------------
-- Canales. Ningún destino viene escrito en el código: no hay enlaces oficiales en el addon.
-- Se configuran en el .toc (## X-Incidencias-GitHub: …, X-Incidencias-Discord, X-Incidencias-Correo,
-- X-Incidencias-CurseForge) o con I.ConfigurarCanal(id, destino). Sin destino: «pendiente de configurar».
------------------------------------------------------------------------
I.CANALES = {
  { id = "github", n = "GitHub Issues", meta = "X-Incidencias-GitHub" },
  { id = "discord", n = "Discord", meta = "X-Incidencias-Discord" },
  { id = "correo", n = "Correo electrónico", meta = "X-Incidencias-Correo" },
  { id = "curseforge", n = "CurseForge", meta = "X-Incidencias-CurseForge" },
}
local destinos = {}
local function Metadato(campo)
  local leer = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
  if type(leer) ~= "function" then return nil end
  local ok, v = pcall(leer, "GuiaAventurero", campo)
  if ok and type(v) == "string" and v:match("%S") then return (v:gsub("^%s+", ""):gsub("%s+$", "")) end
  return nil
end
function I.Canal(id)
  for _, c in ipairs(I.CANALES) do if c.id == id then return c end end
  return nil
end
function I.ConfigurarCanal(id, destino)
  if not I.Canal(id) then return false end
  if destino ~= nil and (type(destino) ~= "string" or not destino:match("%S") or #destino > 200) then return false end
  destinos[id] = destino
  return true
end
-- destino configurado o nil (pendiente)
function I.DestinoCanal(id)
  local c = I.Canal(id)
  if not c then return nil end
  if destinos[id] ~= nil then return destinos[id] end
  return Metadato(c.meta)
end

------------------------------------------------------------------------
-- Privacidad
------------------------------------------------------------------------
-- Proveedores que nunca se aceptan, se registren como se registren (por id o por la marca privado = true)
I.PROHIBIDOS = { nombre = true, personajeNombre = true, reino = true, cuenta = true, battletag = true, correo = true,
  email = true, ip = true, hermandad = true, amigos = true, chat = true, susurros = true, inventario = true,
  bolsas = true, banco = true, guardados = true, savedvariables = true, contrasena = true, password = true }

local function Publico(v)
  if type(issecretvalue) ~= "function" then return true end
  local ok, secreto = pcall(issecretvalue, v)
  return ok and not secreto
end
local function Llamar(fn, ...)
  if type(fn) ~= "function" then return nil end
  local r = { pcall(fn, ...) }
  if not r[1] then return nil end
  for i = 2, #r do if not Publico(r[i]) then r[i] = nil end end
  return unpack(r, 2, 6)
end
I.Llamar = Llamar

local function Escapar(t) return (t:gsub("[%(%)%.%%%+%-%*%?%[%]%^%$]", "%%%1")) end

-- Nombres que no deben salir: se leen en el momento (no se guardan) y solo sirven para taparlos.
local function Privados()
  local l = {}
  local nombre, reinoNombre = Llamar(UnitName, "player")
  local reino = Llamar(GetRealmName)
  local hermandad = Llamar(GetGuildInfo, "player")
  local candidatos = { nombre, reinoNombre, reino, hermandad }   -- puede haber huecos (nil): no vale ipairs
  for i = 1, 4 do
    local v = candidatos[i]
    if type(v) == "string" and #v >= 2 then l[#l + 1] = v end
  end
  return l
end
I.Privados = Privados

-- Alpha 20 (A191-011): patrón de un nombre sin distinguir mayúsculas, también en letras latinas con tilde
-- (UTF-8 de dos bytes \195\128-\195\190: la minúscula es la mayúscula + 0x20). Todo lo demás se escapa.
local function SinMayusculas(n)
  local out, i = {}, 1
  while i <= #n do
    local c = n:sub(i, i)
    local b = c:byte()
    if c:match("%a") then
      out[#out + 1] = "[" .. c:lower() .. c:upper() .. "]"
      i = i + 1
    elseif b == 195 and i < #n then
      local b2 = n:byte(i + 1)
      local otro
      if b2 >= 0x80 and b2 <= 0x9E and b2 ~= 0x97 then otro = b2 + 0x20
      elseif b2 >= 0xA0 and b2 <= 0xBE and b2 ~= 0xB7 then otro = b2 - 0x20 end
      out[#out + 1] = otro and ("\195[" .. string.char(b2, otro) .. "]") or Escapar(n:sub(i, i + 1))
      i = i + 2
    else
      out[#out + 1] = Escapar(c)
      i = i + 1
    end
  end
  return table.concat(out)
end
I.SinMayusculas = SinMayusculas

-- Alpha 20 (A191-012): una IPv4 válida (cuatro partes de 0 a 255) se tapa siempre, salvo que sea un número de
-- versión por contexto: el campo es de versión (addon, cliente) o la precede «versión», «version», «build», «toc»,
-- «cliente», «client» o «v». No hay exención por el primer número (1.1.1.1 y 0.0.0.0 también son IP).
local CONTEXTO_VERSION = { "versi\195\179n", "versi\195\147n", "version", "build", "toc", "cliente", "client", "v" }
local function VersionPorContexto(s, ini)
  local antes = s:sub(math.max(1, ini - 24), ini - 1):lower():gsub("[%s:=%(\"'\194\171]+$", "")
  for _, k in ipairs(CONTEXTO_VERSION) do
    if #antes >= #k and antes:sub(-#k) == k then
      local previo = antes:sub(-#k - 1, -#k - 1)
      if previo == "" or not previo:match("[%w\128-\255]") then return true end
    end
  end
  return false
end
local function TaparIPv4(v, esVersion)
  return (v:gsub("()(%d+%.%d+%.%d+%.%d+)()", function(ini, ip, fin)
    local antes, despues = v:sub(ini - 1, ini - 1), v:sub(fin, fin + 1)
    if antes:match("[%d%.]") or despues:match("^%.%d") then return nil end   -- parte de una secuencia más larga
    for n in ip:gmatch("%d+") do if #n > 3 or tonumber(n) > 255 then return nil end end
    if esVersion or VersionPorContexto(v, ini) then return nil end
    return "[ip]"
  end))
end
-- IPv6 básica: con «::» y al menos un grupo, o la forma completa de ocho grupos. Sin «::», las horas
-- (12:30:45) y las rutas de error («archivo.lua:12:») no llegan a ocho grupos y no se tocan.
local function TaparIPv6(v)
  return (v:gsub("()([%x:]+)()", function(ini, t, fin)
    local _, puntos = t:gsub(":", "")
    if puntos < 2 then return nil end
    local grupos = 0
    for g in t:gmatch("%x+") do
      if #g > 4 then return nil end
      grupos = grupos + 1
    end
    if not ((t:find("::", 1, true) and grupos >= 1) or (puntos == 7 and grupos == 8)) then return nil end
    if v:sub(ini - 1, ini - 1):match("[%w\128-\255]") or v:sub(fin, fin):match("[%w\128-\255]") then return nil end
    return "[ip]"
  end))
end

-- Tapa correos, IP, BattleTag y nombres privados sin cambiar nada más del texto (saltos de línea incluidos).
-- opciones.version = true: el texto es un campo de versión (no se tapan versiones de cuatro partes).
function I.Anonimizar(v, privados, opciones)
  if type(v) ~= "string" or v == "" then return v end
  v = v:gsub("[%w%._%%%+%-]+@[%w%.%-]+%.%a%a+", "[correo]")
  v = TaparIPv4(v, opciones and opciones.version)
  v = TaparIPv6(v)
  v = v:gsub("[%a\128-\255][%w\128-\255]+#%d%d%d%d+", "[battletag]")
  -- palabra entera: un personaje llamado «Mago» no tapa la clase «Mago» dentro de otra palabra
  for _, n in ipairs(privados or Privados()) do
    v = v:gsub("%f[%w\128-\255]" .. SinMayusculas(n) .. "%f[^%w\128-\255]", "[personaje]")
  end
  return v
end

-- Quita colores, códigos y saltos, tapa nombres, correos, BattleTag e IP, y corta a «max» letras.
function I.Limpiar(v, max, privados, opciones)
  if v == nil then return nil end
  if type(v) ~= "string" then v = tostring(v) end
  v = v:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", ""):gsub("|H.-|h(.-)|h", "%1"):gsub("|n", " ")
  v = v:gsub("[\r\n\t]+", " "):gsub("%s%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
  v = I.Anonimizar(v, privados, opciones)
  max = max or I.MAX_VALOR
  if #v > max then
    v = v:sub(1, max)
    -- no cortar una letra UTF-8 por la mitad
    while #v > 0 do
      local b = v:byte(#v)
      if b < 0x80 then break end
      if b >= 0xC0 then v = v:sub(1, #v - 1); break end
      v = v:sub(1, #v - 1)
    end
    v = v .. "…"
  end
  return v
end

-- ¿Contiene el texto libre algo que el jugador quizá no quiera compartir? Con el filtro activo se tapa al generar
-- el informe; el aviso sigue sirviendo para que lo revise (y es lo único que hay si desactiva el filtro).
function I.AvisosPrivacidad(texto)
  local avisos = {}
  if type(texto) ~= "string" or texto == "" then return avisos end
  for _, n in ipairs(Privados()) do
    if texto:find("%f[%w\128-\255]" .. SinMayusculas(n) .. "%f[^%w\128-\255]") then avisos[#avisos + 1] = "nombre"; break end
  end
  if texto:find("[%w%._%%%+%-]+@[%w%.%-]+%.%a%a+") then avisos[#avisos + 1] = "correo" end
  if texto:find("[%a\128-\255][%w\128-\255]+#%d%d%d%d+") then avisos[#avisos + 1] = "battletag" end
  if TaparIPv6(TaparIPv4(texto)) ~= texto then avisos[#avisos + 1] = "ip" end
  return avisos
end

------------------------------------------------------------------------
-- Proveedores de diagnóstico (contrato: ver CONTRATO_PROVEEDORES.md)
--   I.RegistrarProveedor(id, {
--     etiqueta = "Texto en español" (se traduce con L), orden = número (menor, antes),
--     Obtener = function(ctx) return valor, nota end,   -- valor: texto o número; nil = no disponible
--     Disponible = function(ctx) return true/false end,  -- opcional: si es false, ni se pregunta
--     categorias = { "mision", ... } o nil,             -- opcional: también pertinente en esas categorías
--     privado = false,                                  -- true: se rechaza (no se aceptan datos personales)
--   })
-- ctx = { categoria = id, mision = id o nil, objeto = id o nil, idioma = "esES"|"enUS", version = I.VERSION }
------------------------------------------------------------------------
local proveedores, orden = {}, {}
I.proveedores = proveedores
function I.RegistrarProveedor(id, p)
  if type(id) ~= "string" or not id:match("^[%w_%.%-]+$") or #id > 40 then return false, "id" end
  if type(p) ~= "table" or type(p.Obtener) ~= "function" then return false, "Obtener" end
  if p.privado or I.PROHIBIDOS[id] or I.PROHIBIDOS[id:lower()] then return false, "privado" end
  if not proveedores[id] then
    if #orden >= I.MAX_PROVEEDORES then return false, "tope" end
    orden[#orden + 1] = id
  end
  proveedores[id] = { id = id, etiqueta = type(p.etiqueta) == "string" and p.etiqueta or id, orden = tonumber(p.orden) or 500,
    Obtener = p.Obtener, Disponible = type(p.Disponible) == "function" and p.Disponible or nil,
    categorias = type(p.categorias) == "table" and p.categorias or nil }
  return true
end
function I.QuitarProveedor(id)
  if not proveedores[id] then return false end
  proveedores[id] = nil
  for i = #orden, 1, -1 do if orden[i] == id then table.remove(orden, i) end end
  return true
end
function I.ListaProveedores()
  local l = {}
  for _, id in ipairs(orden) do l[#l + 1] = proveedores[id] end
  table.sort(l, function(a, b) if a.orden ~= b.orden then return a.orden < b.orden end return a.id < b.id end)
  return l
end

-- ¿Es pertinente el proveedor para la categoría?
function I.Pertinente(id, categoria)
  local c = PORID[categoria]
  if c then for _, k in ipairs(c.datos) do if k == id then return true end end end
  local p = proveedores[id]
  if p and p.categorias then for _, k in ipairs(p.categorias) do if k == categoria or k == "todas" then return true end end end
  return false
end

-- Proveedores cuyo valor es una versión (Alpha 20, A191-012): sus números de cuatro partes no son IP.
local VERSIONES = { addon = true, cliente = true }

-- Consulta todos los proveedores. Devuelve una lista ordenada de
-- { id, etiqueta, valor (texto limpio o nil), nota, pertinente, error }
function I.Recopilar(ctx)
  ctx = ctx or {}
  ctx.version = I.VERSION
  ctx.idioma = ctx.idioma or (GL.ingles and "enUS" or "esES")
  local privados = Privados()
  local out = {}
  for _, p in ipairs(I.ListaProveedores()) do
    local e = { id = p.id, etiqueta = p.etiqueta, pertinente = I.Pertinente(p.id, ctx.categoria) }
    local disponible = true
    if p.Disponible then
      local ok, si = pcall(p.Disponible, ctx)
      disponible = ok and si and true or false
    end
    if disponible then
      local ok, valor, nota = pcall(p.Obtener, ctx)
      if not ok then
        e.error = I.Limpiar(valor, 120, privados)
      elseif valor ~= nil and Publico(valor) and (type(valor) == "string" or type(valor) == "number" or type(valor) == "boolean") then
        local v = I.Limpiar(valor, I.MAX_VALOR, privados, VERSIONES[p.id] and { version = true } or nil)
        if v and v ~= "" then e.valor = v end
        if type(nota) == "string" and Publico(nota) then e.nota = I.Limpiar(nota, 120, privados) end
      end
    end
    out[#out + 1] = e
  end
  return out
end

------------------------------------------------------------------------
-- Borrador guardado (GuiaAventureroDB.incidencias). Se crea solo cuando el jugador abre el formulario.
-- Un único borrador, con un tope de letras por campo. Lo que no se reconoce se arregla sin tocar el resto.
------------------------------------------------------------------------
I.CAMPOS = { "descripcion", "pasos", "esperado", "observado", "adicional" }
-- corta a I.MAX_LETRAS bytes sin partir una letra UTF-8
local function Texto(v)
  if type(v) ~= "string" then return "" end
  if #v <= I.MAX_LETRAS then return v end
  local i = I.MAX_LETRAS + 1
  while i > 1 and v:byte(i) and v:byte(i) >= 0x80 and v:byte(i) < 0xC0 do i = i - 1 end
  return v:sub(1, i - 1)
end
local function IdNum(v)
  if type(v) == "string" then v = tonumber((v:gsub("%s", ""))) end
  if type(v) == "number" and v == v and v >= 1 and v <= 2147483647 and v % 1 == 0 then return v end
  return nil
end
I.IdNum = IdNum
local memoria = {}   -- si los guardados no cargaron, el borrador vive solo en esta sesión
function I.Datos(crear)
  local db = GuiaAventureroDB
  if type(db) ~= "table" then db = memoria end
  local t = db.incidencias
  if type(t) ~= "table" then
    if not crear then return nil end
    t = {}
    db.incidencias = t
  end
  if t.esquema ~= I.ESQUEMA then t.esquema = I.ESQUEMA end
  if type(t.contador) ~= "number" or t.contador ~= t.contador or t.contador < 0 or t.contador > 999999 or t.contador % 1 ~= 0 then t.contador = 0 end
  if type(t.borrador) ~= "table" then t.borrador = {} end
  local b = t.borrador
  if b.categoria ~= nil and not PORID[b.categoria] then b.categoria = nil end
  for _, k in ipairs(I.CAMPOS) do b[k] = Texto(b[k]) end
  b.mision, b.objeto = IdNum(b.mision), IdNum(b.objeto)
  if type(b.excluidos) ~= "table" then b.excluidos = {} end
  if type(b.incluidos) ~= "table" then b.incluidos = {} end
  -- solo claves de texto y valores true, con tope
  for _, k in ipairs({ "excluidos", "incluidos" }) do
    local n = 0
    for id, v in pairs(b[k]) do
      n = n + 1
      if type(id) ~= "string" or v ~= true or n > I.MAX_PROVEEDORES then b[k][id] = nil end
    end
  end
  if b.formato ~= nil and not I.Canal(b.formato) then b.formato = nil end
  if b.id ~= nil and (type(b.id) ~= "string" or #b.id > 40) then b.id = nil end
  if b.fecha ~= nil and (type(b.fecha) ~= "string" or #b.fecha > 40) then b.fecha = nil end
  if b.sinFiltro ~= nil and b.sinFiltro ~= true then b.sinFiltro = nil end   -- Alpha 20: solo true (el jugador lo quitó)
  if t.ultima ~= nil and (type(t.ultima) ~= "table" or type(t.ultima.id) ~= "string") then t.ultima = nil end
  return t
end
function I.Borrador() local t = I.Datos(true); return t and t.borrador end
function I.NuevoBorrador()
  local t = I.Datos(true)
  if not t then return nil end
  t.borrador = { excluidos = {}, incluidos = {} }
  return I.Datos(true).borrador
end
-- Alpha 20 (A191-013): borra el borrador y la última incidencia generada de este personaje. Solo toca
-- GuiaAventureroDB.incidencias (el contador del identificador no es un dato personal y se conserva).
function I.BorrarBorrador()
  local t = I.Datos(false)
  if not t then return false end
  t.borrador = nil
  t.ultima = nil
  return true
end
-- Alpha 20 (A191-015): el texto libre se filtra por defecto; el jugador puede desactivarlo en el formulario.
function I.FiltrarTexto(b)
  b = b or I.Borrador()
  return not (b and b.sinFiltro)
end
function I.PonerFiltro(si)
  local b = I.Borrador()
  if not b then return false end
  b.sinFiltro = (not si) or nil
  return true
end

function I.Poner(campo, valor)
  local b = I.Borrador()
  if not b then return false end
  if campo == "categoria" then
    if valor ~= nil and not PORID[valor] then return false end
    b.categoria = valor
  elseif campo == "mision" or campo == "objeto" then
    b[campo] = IdNum(valor)
  elseif campo == "formato" then
    if not I.Canal(valor) then return false end
    b.formato = valor
  else
    local ok = false
    for _, k in ipairs(I.CAMPOS) do if k == campo then ok = true end end
    if not ok then return false end
    b[campo] = Texto(valor)
  end
  return true
end

-- ¿Se incluye el dato? Por defecto, los pertinentes. El jugador puede quitar uno pertinente o añadir otro.
function I.Incluido(b, id, categoria)
  if b.excluidos[id] then return false end
  if b.incluidos[id] then return true end
  return I.Pertinente(id, categoria)
end
function I.Alternar(id, categoria)
  local b = I.Borrador()
  if not b or type(id) ~= "string" then return nil end
  local ahora = I.Incluido(b, id, categoria)
  b.excluidos[id], b.incluidos[id] = nil, nil
  local pertinente = I.Pertinente(id, categoria)
  if ahora then
    if pertinente then b.excluidos[id] = true end
  else
    if not pertinente then b.incluidos[id] = true end
  end
  I.Datos(true)
  return not ahora
end
function I.Marcar(modo, categoria)   -- "todo" | "nada" | "pertinentes"
  local b = I.Borrador()
  if not b then return end
  b.excluidos, b.incluidos = {}, {}
  if modo == "pertinentes" then return end
  for _, p in ipairs(I.ListaProveedores()) do
    local pert = I.Pertinente(p.id, categoria)
    if modo == "todo" and not pert then b.incluidos[p.id] = true end
    if modo == "nada" and pert then b.excluidos[p.id] = true end
  end
end

-- Identificador local: GA-AAAAMMDD-HHMM-NNN. Sin datos del jugador. Se asigna al generar el primer informe
-- del borrador y se conserva mientras no se empiece otra incidencia.
local function Fecha(formato)
  local ok, v = pcall(date, formato)
  return ok and type(v) == "string" and v or nil
end
function I.Identificador()
  local t = I.Datos(true)
  if not t then return "GA-?" end
  local b = t.borrador
  if not b.id then
    t.contador = (t.contador % 999) + 1
    b.id = "GA-" .. (Fecha("%Y%m%d-%H%M") or "00000000-0000") .. "-" .. string.format("%03d", t.contador)
    b.fecha = Fecha("%Y-%m-%d %H:%M") or "?"
  end
  return b.id, b.fecha
end

------------------------------------------------------------------------
-- Informe
------------------------------------------------------------------------
local SIN = "(sin rellenar)"
local function Bloque(v, privados)
  v = type(v) == "string" and v:gsub("\r", ""):gsub("^%s+", ""):gsub("%s+$", "") or ""
  -- el texto del jugador no lleva códigos de color ni enlaces del juego
  v = v:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", ""):gsub("|H.-|h(.-)|h", "%1"):gsub("||", "|")
  if privados then v = I.Anonimizar(v, privados) end   -- Alpha 20 (A191-015): filtro del texto libre
  return v ~= "" and v or L(SIN)
end

-- Datos del informe ya decididos: lo incluido con valor, lo incluido sin dato y lo excluido.
function I.Preparar(b)
  b = b or I.Borrador()
  if not b then return nil end
  local cat = PORID[b.categoria] or PORID.otros
  local ctx = { categoria = cat.id, mision = b.mision, objeto = b.objeto }
  local datos = I.Recopilar(ctx)
  local r = { categoria = cat, incluidos = {}, sinDato = {}, excluidos = {} }
  for _, e in ipairs(datos) do
    if I.Incluido(b, e.id, cat.id) then
      if e.valor then r.incluidos[#r.incluidos + 1] = e else r.sinDato[#r.sinDato + 1] = e end
    else
      r.excluidos[#r.excluidos + 1] = e
    end
  end
  return r, datos
end

local function Etiqueta(e) return L(e.etiqueta) end

-- formato: "github" | "discord" | "correo" | "curseforge" (por defecto, texto plano como CurseForge)
function I.Informe(formato, b)
  b = b or I.Borrador()
  if not b then return "" end
  local r = I.Preparar(b)
  local id, fecha = I.Identificador()
  local cat = r.categoria
  local nombreCat = L(cat.n)
  local privados = I.FiltrarTexto(b) and Privados() or nil
  local titulo = "[" .. nombreCat .. "] " .. GL.Cortar(Bloque(b.descripcion, privados):gsub("\n.*", ""), 70)
  local secciones = {
    { L"Descripción", Bloque(b.descripcion, privados) },
    { L"Pasos para reproducir", Bloque(b.pasos, privados) },
    { L"Resultado esperado", Bloque(b.esperado, privados) },
    { L"Resultado observado", Bloque(b.observado, privados) },
  }
  local tecnica = {}
  for _, e in ipairs(r.incluidos) do
    tecnica[#tecnica + 1] = { Etiqueta(e), e.valor .. (e.nota and (" (" .. e.nota .. ")") or "") }
  end
  local sinDato = {}
  for _, e in ipairs(r.sinDato) do sinDato[#sinDato + 1] = Etiqueta(e) end
  local excluidos = {}
  for _, e in ipairs(r.excluidos) do if I.Pertinente(e.id, cat.id) then excluidos[#excluidos + 1] = Etiqueta(e) end end
  local adicional = Bloque(b.adicional, privados)
  local pie = privados and L"Generado por la Guía del Aventurero a petición del jugador. No incluye el nombre del personaje, el reino, la cuenta ni el BattleTag. Revísalo antes de enviarlo."
    or L"Generado por la Guía del Aventurero a petición del jugador. Los datos técnicos van filtrados; el texto escrito por el jugador va sin filtrar. Revísalo antes de enviarlo."
  local o = {}
  local function A(t) o[#o + 1] = t end
  formato = I.Canal(formato) and formato or "curseforge"

  if formato == "github" then
    A("**" .. L"Título sugerido" .. ":** " .. titulo)
    A("")
    A("| " .. L"Incidencia" .. " | " .. L"Fecha" .. " | " .. L"Categoría" .. " | " .. L"Módulo" .. " |")
    A("|---|---|---|---|")
    A("| " .. id .. " | " .. fecha .. " | " .. nombreCat .. " `" .. cat.id .. "` | " .. L(cat.modulo) .. " |")
    for _, s in ipairs(secciones) do A(""); A("### " .. s[1]); A(s[2]) end
    A(""); A("### " .. L"Información técnica")
    for _, t in ipairs(tecnica) do A("- **" .. t[1] .. ":** " .. t[2]) end
    if #tecnica == 0 then A("- " .. L"ninguna") end
    if #sinDato > 0 then A("- _" .. L"No disponible" .. ":_ " .. table.concat(sinDato, ", ")) end
    if #excluidos > 0 then A("- _" .. L"Excluido por el jugador" .. ":_ " .. table.concat(excluidos, ", ")) end
    A(""); A("### " .. L"Información adicional"); A(adicional)
    A(""); A("---"); A("_" .. pie .. "_")
  elseif formato == "discord" then
    A("**" .. L"Incidencia" .. " " .. id .. "** · " .. nombreCat .. " `" .. cat.id .. "` · " .. fecha)
    A("**" .. L"Módulo" .. ":** " .. L(cat.modulo))
    for _, s in ipairs(secciones) do A("**" .. s[1] .. ":** " .. s[2]) end
    A("**" .. L"Información adicional" .. ":** " .. adicional)
    A("```")
    for _, t in ipairs(tecnica) do A(t[1] .. ": " .. t[2]) end
    if #sinDato > 0 then A(L"No disponible" .. ": " .. table.concat(sinDato, ", ")) end
    if #excluidos > 0 then A(L"Excluido por el jugador" .. ": " .. table.concat(excluidos, ", ")) end
    A("```")
  else
    if formato == "correo" then
      A(L"Asunto" .. ": [" .. L"Guía del Aventurero" .. "] " .. titulo .. " (" .. id .. ")")
      A("")
    end
    A(L"GUÍA DEL AVENTURERO · INCIDENCIA" .. " " .. id)
    A(L"Fecha" .. ": " .. fecha)
    A(L"Categoría" .. ": " .. nombreCat .. " [" .. cat.id .. "]")
    A(L"Módulo" .. ": " .. L(cat.modulo))
    for _, s in ipairs(secciones) do A(""); A(GL.Mayusculas(s[1]) .. ":"); A(s[2]) end
    A(""); A(L"INFORMACIÓN TÉCNICA" .. ":")
    for _, t in ipairs(tecnica) do A("- " .. t[1] .. ": " .. t[2]) end
    if #tecnica == 0 then A("- " .. L"ninguna") end
    if #sinDato > 0 then A("- " .. L"No disponible" .. ": " .. table.concat(sinDato, ", ")) end
    if #excluidos > 0 then A("- " .. L"Excluido por el jugador" .. ": " .. table.concat(excluidos, ", ")) end
    A(""); A(L"INFORMACIÓN ADICIONAL" .. ":"); A(adicional)
    A(""); A("-- " .. pie)
  end
  local texto = table.concat(o, "\n")
  local t = I.Datos(true)
  if t then t.ultima = { id = id, fecha = fecha, categoria = cat.id } end
  local letras = 0
  for i = 1, #texto do local c = texto:byte(i); if c < 0x80 or c >= 0xC0 then letras = letras + 1 end end
  return texto, { id = id, fecha = fecha, categoria = cat.id, largo = letras, incluidos = #tecnica,
    excluidos = #excluidos, sinDato = #sinDato, superaDiscord = formato == "discord" and letras > I.LIMITE_DISCORD }
end
