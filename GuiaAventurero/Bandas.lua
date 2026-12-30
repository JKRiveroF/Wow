-- Bandas.lua (9.4): pestaña Bandas del botón Mazmorras y bandas. Cada banda con su entrada (Llévame) y los
-- pasos para poder entrar (attunement) de tu facción, cada misión con su estado y Llévame; abajo, el equipo
-- antes de banda de tu clase con dónde sale (marcado si ya lo tienes). Mapa: la banda en grande con sus jefes y su
-- botín (DatosBandas94.lua). Datos en Datos94.lua (QuestieDB).
-- Creado por JKRiveroF.
local _, GL = ...
if type(GL) ~= "table" or not GL.colores then return end
local L = GL.L
local C = GL.colores

local function Seguro(f, ...)
  if type(f) ~= "function" then return nil end
  local ok, r, segundo = pcall(f, ...)
  if not ok or (issecretvalue and issecretvalue(r)) then return nil end
  if issecretvalue and issecretvalue(segundo) then segundo = nil end
  return r, segundo
end
local function Lado()
  local f = Seguro(UnitFactionGroup, "player")
  if f == "Horde" then return "H" elseif f == "Alliance" then return "A" end
end
local function Clase() local _, c = Seguro(UnitClass, "player"); return type(c) == "string" and c or nil end
local function ConsultaPaso(fn, q)
  if Seguro(fn, q) == true then return true, q end
  local a = GL.N60 and GL.N60.Accesos
  for _, alt in ipairs(a and a.ALTERNATIVAS[q] or {}) do
    if Seguro(fn, alt) == true then return true, alt end
  end
  return false, q
end
local function Hecha(q) return ConsultaPaso(GL.MisionCompletada, q) end
local function Llevo(q) return ConsultaPaso(GL.MisionEnDiario, q) end
local function Tengo(id)
  local n = Seguro(GL.InventarioProfesion975, id)
  if type(n) ~= "number" or n ~= n or n < 0 or n == math.huge or n % 1 ~= 0 then return nil end
  return n > 0
end
local function IconoEquipo(id)
  local t = Seguro(C_Item and C_Item.GetItemIconByID, id)
  if type(t) ~= "number" and type(t) ~= "string" then t = Seguro(GetItemIcon, id) end
  if type(t) == "number" and t > 0 and t < math.huge and t % 1 == 0 then return t end
  if type(t) == "string" and t ~= "" then return t end
  return "Interface\\Icons\\INV_Misc_QuestionMark"
end
local function EnlaceEquipo(id, nombre)
  local _, enlace = Seguro(C_Item and C_Item.GetItemInfo, id)
  if type(enlace) ~= "string" or enlace == "" then _, enlace = Seguro(GetItemInfo, id) end
  return type(enlace) == "string" and enlace ~= "" and enlace or nombre
end

local function DestinoPaso(p, enDiario)
  local quiero = enDiario and "T" or "A"
  local a = GL.N60 and GL.N60.Accesos
  if a and a.Destino then
    local _, q = Llevo(p.q)
    local d = a.Destino(q, quiero)
    if d then return d end
  end
  for _, w in ipairs(p.wp or {}) do if w.a == quiero then return w end end
end
-- El amuleto tiene que estar con el personaje; el banco no acredita el acceso.
local function AmuletoOnyxia()
  local n = Seguro(GL.BolsasProfesion975, 16309)
  if type(n) == "number" and n == n and n > 0 and n < math.huge and n % 1 == 0 then return true end
  local equipado = Seguro(GetInventoryItemID, "player", 2)
  if equipado == 16309 then return true end
  if n == 0 then return false end
end
local function NotaAcceso(b)
  if b.anuncioForever977 then return L"Disponible desde el 9 de diciembre de 2026; datos de la guía pendientes de validar." .. " " .. L(b.nota or "") end
  if (b.clave or b.n) == "Guarida de Onyxia" or b.ing == "Onyxia's Lair" then
    local a = AmuletoOnyxia()
    return L"Onyxia: disponible desde el 9 de diciembre de 2026. Ambas facciones necesitan llevar el Amuleto de Pirodraco." .. " " ..
      (a == true and L"Amuleto detectado." or (a == false and L"Amuleto no detectado en el inventario." or L"Inventario sin confirmar."))
  end
  return L"Referencia de Classic; disponibilidad y acceso en Forever sin confirmar." .. " " .. (b.nota or "")
end

-- 10.2.1: acceso, preparación, recorrido y enemigos, en la misma ayuda de la fila
local function NotasBanda1021(b)
  local t = GL.NotasInstancia1021 and GL.NotasInstancia1021(b.clave or b.n, "APREO")
  return t and ("\n\n" .. t) or ""
end

local verEquipo = false
local bandaBuscada
function GL.AbrirBanda976(nombre)
  if not GL.AbrirModo or not GuiaAventureroDB then return false end
  for _, b in ipairs((GL.D94 and GL.D94.bandas) or {}) do
    if nombre == b.clave or nombre == b.n or nombre == b.ing then
      bandaBuscada = b.clave or b.n; verEquipo = false
      if GL.CrearFichaInstancias then GL.peticionFichaC = { clave = bandaBuscada, tab = "acceso" } end
      GuiaAventureroDB.pestanaMaz = "bandas"; GL.AbrirModo("mazmorras"); return true
    end
  end
  return false
end
-- 9.8.3 (Quini): bandas desplegables como las misiones de Clase; abiertas las que llevas empezadas (o la buscada)
local RefrescarBandas983, bandaAbrir983
local function Abiertas983()
  local db = GuiaAventureroDB
  if type(db) ~= "table" then return {} end
  if type(db.bandasAbiertas983) ~= "table" then db.bandasAbiertas983 = {} end
  return db.bandasAbiertas983
end
local function Filas(solo, equipo)
  local filas = {}
  if equipo or (not solo and verEquipo) then
    local lista = (GL.D94 and GL.D94.prebanda and GL.D94.prebanda[Clase() or ""]) or {}
    local tengo, desconocidos = 0, 0
    for _, o in ipairs(lista) do
      local si = Tengo(o.id)
      if si then tengo = tengo + 1 elseif si == nil then desconocidos = desconocidos + 1 end
      local consejo = ""
      if GL.BotinUtil then
        local ok, util, mejor, _, pendiente, aviso = pcall(GL.BotinUtil, o.id)
        if ok then
          if mejor then consejo = " · " .. L"posible mejora"
          elseif util then consejo = " · " .. L"utilizable" end
          if aviso and GL.AvisoBotin977 then consejo = consejo .. " · " .. GL.AvisoBotin977(aviso) end
          if pendiente then consejo = consejo .. " · " .. L"Datos de botín pendientes de cargar." end
        end
      end
      -- 9.4.2: con el icono de la pieza y su tooltip del juego al pasar el ratón
      local icono = IconoEquipo(o.id)
      table.insert(filas, { hecha = si == true, texto = EnlaceEquipo(o.id, o.n), detalle = (o.fuente or "") .. consejo,
        ayudaTitulo = o.n, ayudaTexto = o.fuente, icono = icono, objeto = o.id })
    end
    return filas, L"Equipo antes de banda para tu clase: lo que conviene tener antes del Núcleo de Magma. Lista orientativa de Classic (en Forever puede cambiar). Tienes " .. tengo .. L" de " .. #lista .. "." .. (desconocidos > 0 and (" " .. L"Existencias sin confirmar: " .. desconocidos .. ".") or "") .. "\n" .. L"El contenido de nivel alto aún sin confirmar se añadirá en próximas versiones."
  end
  local lado = Lado()
  for _, b in ipairs(solo and { solo } or (GL.D94 and GL.D94.bandas) or {}) do
    local pasos
    local comun, especifica
    for _, a in ipairs(b.acceso or {}) do
      if a.lado == nil then comun = a.pasos elseif a.lado == lado then especifica = a.pasos end
    end
    pasos = especifica or comun
    local a = GL.N60 and GL.N60.Accesos
    if pasos and a and a.Pasos then pasos = a.Pasos(b.clave or b.n, lado, pasos) end
    local accesoDesconocido = pasos == nil and #(b.acceso or {}) > 0
    local hechas = 0
    for _, p in ipairs(pasos or {}) do if Hecha(p.q) then hechas = hechas + 1 end end
    local abierta = pasos == nil or hechas == #pasos
    local clave983 = tostring(b.clave or b.n)
    local desplegada = solo ~= nil or Abiertas983()[clave983]
    if bandaAbrir983 == clave983 then desplegada = true end
    if desplegada == nil then
      local empezada = hechas > 0
      for _, p in ipairs(pasos or {}) do if Llevo(p.q) then empezada = true; break end end
      desplegada = empezada and not abierta
    end
    local tienePasos = pasos ~= nil and #pasos > 0
    -- 9.8.3: el título solo con el nombre (no se corta con Mapa y Entrada); jugadores, nivel y pasos en la segunda
    -- línea; la nota de acceso, entera, al pasar el ratón
    table.insert(filas, { titulo = true, hecha = pasos ~= nil and abierta,
      bandaClave = b.clave or b.n, abierta983 = desplegada, clave983 = clave983,
      texto = (tienePasos and (desplegada and "[-] " or "[+] ") or "") .. b.n,
      alPulsar = tienePasos and function() Abiertas983()[clave983] = not desplegada; if RefrescarBandas983 then RefrescarBandas983() end end or nil,
      detalle = b.jugadores .. L" jugadores · nivel " .. b.nivel .. " · " .. ((pasos and (abierta and (C.VERDE .. L"Cadena de acceso completada" .. C.FIN) or (hechas .. "/" .. #pasos .. L" pasos para entrar"))) or (accesoDesconocido and (C.AMARILLO .. L"Requisitos por confirmar para tu facción" .. C.FIN) or (C.GRIS .. L"Sin cadena de acceso registrada" .. C.FIN))),
      destino = b.e and { m = b.e.m, x = b.e.x, y = b.e.y, z = b.e.z, n = L"Entrada de " .. b.n }, boton = L"Entrada",
      -- 9.4.2: con los mapas apagados, el botón enseña el botín de todos sus jefes (lo que antes se veía en el mapa)
      -- 10.2.0: también en las Cavernas del Túmulo y Cima Hyjal (estaba apagado mientras no tenían mapa)
      boton2 = (GL.AbrirMapaBanda and GL.MAPAS_MAZMORRAS) and L"Mapa" or (GL.VerBotin and L"Botín") or nil,
      accion2 = function()
        if GL.MAPAS_MAZMORRAS and GL.AbrirMapaBanda then GL.AbrirMapaBanda(b); return end
        if not GL.VerBotin then return end   -- mapa grande con los jefes
        local clave = b.clave or b.n
        local jefes = (GL.JefesVisibles976 and GL.JefesVisibles976(clave)) or (GL.WH and GL.WH.jefes and GL.WH.jefes[clave]) or {}
        local todos = GL.BotinesDeJefes977(jefes)
        GL.VerBotin(b.n .. L" · todo el botín", todos)
      end,
      ayudaTitulo = b.n, ayudaTexto = b.jugadores .. L" jugadores · nivel " .. b.nivel .. "\n\n" .. NotaAcceso(b) .. NotasBanda1021(b) .. (not solo and tienePasos and ("\n\n" .. (desplegada and L"Pulsa para ocultar sus misiones." or L"Pulsa para ver sus misiones.")) or "") })
    for i, p in ipairs(desplegada and pasos or {}) do
      local hecha, diario = Hecha(p.q), Llevo(p.q)
      local d = DestinoPaso(p, diario)
      local nombre = p.q == 98325 and L(p.n) or p.n
      table.insert(filas, { hecha = hecha, texto = i .. ". " .. nombre .. C.GRIS .. " (" .. p.nivel .. ")" .. C.FIN,
        detalle = hecha and (C.VERDE .. L"hecha" .. C.FIN) or (d and d.patrulla and d.n) or (diario and (C.AMARILLO .. L"En tu diario: comprueba los objetivos antes de entregarla." .. C.FIN)) or
          (d and (L"recógela en " .. (d.z or "?")) or L"empieza con un objeto o dentro de una mazmorra"),
        destino = (not hecha) and d or nil, ayudaTitulo = nombre, ayudaTexto = d and d.n or nil })
    end
  end
  if solo then return filas, NotaAcceso(solo) end
  return filas, L"Bandas de nivel 60: dónde están y qué necesitas para entrar. Llévame te lleva a la siguiente misión." .. "\n" .. L"El contenido de nivel alto aún sin confirmar se añadirá en próximas versiones."
end

GL.FilasFichaBanda = Filas

-- Se crea dentro del panel de Mazmorras (Mazmorras.lua la enseña en la pestaña Bandas).
function GL.CrearVistaBandas(padre)
  local v = CreateFrame("Frame", nil, padre)
  v:SetPoint("TOPLEFT", padre, "TOPLEFT", 0, -22)
  v:SetPoint("BOTTOMRIGHT", padre, "BOTTOMRIGHT", 0, 0)
  v.sub = GL.CrearPestanas94(v, { { "bandas", L"Bandas y acceso" }, { "equipo", L"Equipo antes de banda" } }, function(id)
    verEquipo = (id == "equipo"); v.lista.desde = 0; v.Refrescar()
  end, 150)
  local cuerpo = CreateFrame("Frame", nil, v)
  cuerpo:SetPoint("TOPLEFT", v, "TOPLEFT", 0, -26)
  cuerpo:SetPoint("BOTTOMRIGHT", v, "BOTTOMRIGHT", 0, 0)
  v.lista = GL.CrearLista(cuerpo)
  v.Refrescar = function()
    v.sub.Marcar(verEquipo and "equipo" or "bandas")
    RefrescarBandas983 = v.Refrescar
    bandaAbrir983 = bandaBuscada and tostring(bandaBuscada) or nil
    if bandaAbrir983 then Abiertas983()[bandaAbrir983] = true end
    local filas, cab = Filas()
    bandaAbrir983 = nil
    local desde = v.lista.desde or 0
    if bandaBuscada then
      for i, fila in ipairs(filas) do if fila.bandaClave == bandaBuscada then desde = i - 1; break end end
      bandaBuscada = nil
    end
    v.lista:Poner(filas, C.GRIS .. cab .. C.FIN)
    v.lista.desde = desde; v.lista:Pintar()
  end
  v:Hide()
  return v
end
