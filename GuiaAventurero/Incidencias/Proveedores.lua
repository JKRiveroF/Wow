-- Incidencias/Proveedores.lua (10.1.0 · rama «incidencias»): proveedores de diagnóstico de serie.
-- Cada uno lee lo que ya existe en el juego o en la guía, en el momento en que el jugador abre los datos técnicos
-- o genera el informe. Todos son defensivos: si una API o un módulo no está, el dato sale «no disponible».
-- Ninguno lee el nombre del personaje, el reino, la hermandad, la cuenta, el chat, los amigos ni el inventario.
-- Los módulos futuros (rutas L44, motores de equipo) se añaden con GL.Incidencias.RegistrarProveedor sin tocar
-- este archivo; ver CONTRATO_PROVEEDORES.md. Creado por JKRiveroF.

local _, GL = ...
if type(GL) ~= "table" or not GL.colores or not GL.Incidencias then return end
local I = GL.Incidencias
local L = GL.L
local Llamar = I.Llamar

local function DB() return type(GuiaAventureroDB) == "table" and GuiaAventureroDB or nil end
local function Num(v) if type(v) == "number" and v == v and v ~= math.huge and v ~= -math.huge then return v end return nil end
local function Txt(v) if type(v) == "string" and v ~= "" then return v end return nil end
local function Unir(...)
  local t = {}
  for i = 1, select("#", ...) do local v = select(i, ...); if v ~= nil and v ~= "" then t[#t + 1] = tostring(v) end end
  return #t > 0 and table.concat(t, " · ") or nil
end
local function Reg(id, orden, etiqueta, fn, extra)
  local p = { orden = orden, etiqueta = etiqueta, Obtener = fn }
  if extra then for k, v in pairs(extra) do p[k] = v end end
  I.RegistrarProveedor(id, p)
end

-- 1. Versión del addon
Reg("addon", 10, "Versión del addon", function()
  local leer = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
  local toc = leer and Llamar(leer, "GuiaAventurero", "Version")
  local v = Txt(GL.VERSION)
  if v and toc and toc ~= v then return v .. " (toc " .. toc .. ")" end
  return v or Txt(toc)
end)

-- 2. Versión y build del cliente
Reg("cliente", 20, "Cliente (versión y build)", function()
  local version, build, _, interfaz = Llamar(GetBuildInfo)
  if not version then return nil end
  return tostring(version) .. " (build " .. tostring(build or "?") .. (Num(interfaz) and (", " .. L"interfaz" .. " " .. interfaz) or "") .. ")"
end)

-- 3. Idioma: el del cliente y el de la guía
Reg("idioma", 30, "Idioma", function()
  local cliente = Txt(Llamar(GetLocale))
  return Unir(cliente and (L"cliente" .. " " .. cliente), L"guía" .. " " .. (GL.ingles and "en" or "es"))
end)

-- 4-7. Nivel, clase, raza y facción (sin nombre)
Reg("personaje", 40, "Nivel, clase, raza y facción", function()
  local nivel = Num(Llamar(UnitLevel, "player"))
  local _, clase = Llamar(UnitClass, "player")
  local raza = GL.Raza and Llamar(GL.Raza)
  local fac = Llamar(UnitFactionGroup, "player")
  if not (nivel or clase or raza or fac) then return nil end
  return Unir(nivel and (L"nivel" .. " " .. nivel), clase, raza, fac)
end)

-- 8. Especialización elegida en la guía
Reg("especializacion", 50, "Especialización", function()
  local R = GL.EquipoRecomendaciones   -- selector JcE/JcJ, si está
  if R and type(R.Especializacion) == "function" then
    local rama, nombre = Llamar(R.Especializacion)
    if rama then return Txt(nombre) or rama end
  end
  local db = DB()
  local rama = db and Txt(db.especializacion)
  if not rama then return nil end
  local _, clase = Llamar(UnitClass, "player")
  for _, e in ipairs((GL.ESPECIALIZACIONES and GL.ESPECIALIZACIONES[clase or ""]) or {}) do
    if e.rama == rama then return (GL.ingles and e.nombreEN) or L(e.rama) end
  end
  return L(rama)
end)

-- 9-10. Zona, subzona y continente
Reg("zona", 60, "Zona, subzona y continente", function()
  local zona = Txt(Llamar(GetRealZoneText)) or Txt(Llamar(GetZoneText))
  local sub = Txt(Llamar(GetSubZoneText))
  local continente
  if C_Map and C_Map.GetBestMapForUnit and C_Map.GetMapInfo then
    local id = Num(Llamar(C_Map.GetBestMapForUnit, "player"))
    local vueltas = 0
    while id and vueltas < 8 do
      vueltas = vueltas + 1
      local info = Llamar(C_Map.GetMapInfo, id)
      if type(info) ~= "table" then break end
      if info.mapType == 2 or (Enum and Enum.UIMapType and info.mapType == Enum.UIMapType.Continent) then continente = Txt(info.name); break end
      id = Num(info.parentMapID)
    end
  end
  if not (zona or sub or continente) then return nil end
  return Unir(zona, sub ~= zona and sub or nil, continente and (L"continente" .. " " .. continente) or nil)
end)

-- 11. Coordenadas actuales (mapa y x, y en %)
Reg("coordenadas", 70, "Coordenadas actuales", function()
  if not GL.PosicionJugador then return nil end
  local m, x, y = Llamar(GL.PosicionJugador)
  if not (Num(x) and Num(y)) then return nil end
  return string.format("%.1f, %.1f", x * 100, y * 100) .. (Num(m) and (" · " .. L"mapa" .. " " .. m) or "")
end)

-- 12. Ruta seleccionada
Reg("ruta", 80, "Ruta seleccionada", function()
  local R = GL.RUTA
  local db = DB()
  if not R then
    -- Alpha 20.1 (A191-020): si el protector de guardados detuvo la carga, decir por qué. Va como valor
    -- (Recopilar solo conserva la nota cuando hay valor); son códigos fijos, sin datos del jugador.
    local e, mo = Txt(GL.estadoIdentidadesL31), Txt(GL.motivoMigracionL31)
    if e then return L"ninguna ruta cargada" .. " · " .. L"sello de guardado" .. ": " .. e .. (mo and (" · " .. L"migración" .. ": " .. mo) or "") end
    return nil, L"ninguna ruta cargada"
  end
  local elegida = db and Txt(db.rutaElegida)
  return tostring(R.id or "?") .. (elegida and elegida ~= R.id and (" (" .. L"elegida" .. " " .. elegida .. ")") or "")
end)

-- 13. Identificador del paso actual: ruta:sección/paso/destino y el rango de niveles de la sección
local function Paso()
  local db = DB()
  if not (db and GL.RUTA and GL.PasoActual) then return nil end
  local ok, s, p = pcall(GL.PasoActual)
  if not ok then return nil end
  return db, s, p
end
Reg("paso", 90, "Identificador del paso actual", function()
  local db, s, p = Paso()
  if not db then return nil end
  local sec, pas, des = Num(db.seccion), Num(db.paso), Num(db.destino)
  if not sec then return nil end
  local id = tostring(GL.RUTA.id or "?") .. ":S" .. sec .. "/P" .. tostring(pas or "?") .. "/D" .. tostring(des or "?")
  local rango = type(s) == "table" and Num(s.min) and (s.min .. "-" .. tostring(s.max or "?")) or nil
  local estado = p and GL.EstadoPaso and Llamar(GL.EstadoPaso, p)
  return id, Unir(rango and (L"niveles" .. " " .. rango), estado and (L"estado" .. " " .. tostring(estado)))
end)

-- 14. Misión afectada: la que escribe el jugador; si no, la del destino actual del paso
Reg("mision", 100, "Misión afectada", function(ctx)
  local q = I.IdNum(ctx and ctx.mision)
  local origen = L"indicada por el jugador"
  local nombre
  if not q then
    local db, _, p = Paso()
    if db and type(p) == "table" and type(p.wp) == "table" then
      local d = p.wp[Num(db.destino) or 1] or p.wp[1]
      if type(d) == "table" and I.IdNum(d.q) then q, nombre, origen = d.q, Txt(d.n), L"del paso actual" end
    end
  end
  if not q then return nil end
  if not nombre and C_QuestLog and C_QuestLog.GetTitleForQuestID then nombre = Txt(Llamar(C_QuestLog.GetTitleForQuestID, q)) end
  return tostring(q) .. (nombre and (" · " .. L(nombre)) or ""), origen
end)

-- 15. Modalidad de leveo: estado de nivel 60, estilo de ruta y automático o a mano
Reg("modoLeveo", 110, "Modalidad de leveo", function()
  local db = DB()
  if not db then return nil end
  local partes = {}
  local N = GL.N60
  if N and type(N.Estado) == "function" then
    local e = Llamar(N.Estado)
    local nombres = { leveo = "leveo", ruta60 = "nivel 60 siguiendo la ruta", final60 = "nivel 60, contenido final" }
    if e then partes[#partes + 1] = L(nombres[e] or e) end
  end
  local estilo = Txt(db.estiloRuta) or "normal"
  for _, e in ipairs(GL.ESTILOS_RUTA or {}) do if e.id == estilo then estilo = L(e.n) .. " [" .. e.id .. "]" end end
  partes[#partes + 1] = L"estilo" .. " " .. estilo
  if db.auto ~= nil then partes[#partes + 1] = db.auto and L"avance automático" or L"avance a mano" end
  return table.concat(partes, " · ")
end)

-- 16. Modalidad de equipo JcE/JcJ (solo si está el selector; si no, no disponible)
Reg("modoEquipo", 120, "Modalidad de equipo JcE/JcJ", function()
  local R = GL.EquipoRecomendaciones
  if not (R and type(R.Modalidad) == "function") then return nil, L"selector JcE/JcJ no instalado" end
  local m = Llamar(R.Modalidad)
  local f = type(R.Fase) == "function" and Llamar(R.Fase) or nil
  local nombres = { pve = "JcE", pvp = "JcJ", prebanda = "Pre-banda", bis = "BiS" }
  if not m then return nil end
  return L(nombres[m] or m) .. (f and (" · " .. L(nombres[f] or f)) or "")
end)

-- 17. Objeto afectado: el que escribe el jugador (nombre del juego si ya está en la caché)
Reg("objeto", 130, "Objeto afectado", function(ctx)
  local id = I.IdNum(ctx and ctx.objeto)
  if not id then return nil end
  local GetItemInfo = GL.NombreObjetoCliente or GetItemInfo   -- 10.2.4 (EQ-REAL-001)
  local nombre = GetItemInfo and Txt((Llamar(GetItemInfo, id)))
  return tostring(id) .. (nombre and (" · " .. nombre) or "")
end)

-- 18. Módulo relacionado: el de la categoría y la pestaña abierta
Reg("modulo", 140, "Módulo relacionado", function(ctx)
  local c = I.Categoria(ctx and ctx.categoria)
  local db = DB()
  local modo = db and Txt(db.modo)
  return Unir(c and L(c.modulo), modo and (L"pestaña" .. " " .. modo)), nil
end, { categorias = { "todas" } })

-- 19. Questie: si está cargado, su versión y si la guía convive con él
Reg("questie", 150, "Questie", function()
  local estado = GL.QuestieEstado97 and Llamar(GL.QuestieEstado97)
  if estado == nil then
    local fn = (C_AddOns and C_AddOns.IsAddOnLoaded) or IsAddOnLoaded
    estado = fn and Llamar(fn, "Questie")
    if estado == 1 then estado = true elseif estado == 0 then estado = false end
  end
  if estado == nil then return nil end
  if not estado then return L"no cargado" end
  local leer = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
  local version = leer and Txt(Llamar(leer, "Questie", "Version"))
  local conv = GL.QuestieConvivencia976 and Llamar(GL.QuestieConvivencia976)
  return Unir(L"cargado", version and ("v" .. version), conv ~= nil and (conv and L"convivencia activa" or L"convivencia apagada") or nil)
end)

-- 20. Último error apuntado por la propia guía (GL.Fallo y los errores al cargar). Solo el último, recortado.
Reg("ultimoError", 160, "Último error registrado por la guía", function()
  local juego = type(GL.erroresJuego) == "table" and GL.erroresJuego or {}
  local carga = type(GL.erroresCarga) == "table" and GL.erroresCarga or {}
  local e = juego[#juego]
  if type(e) == "table" and e.texto then
    return tostring(e.hora or "?") .. " " .. tostring(e.texto) .. ((Num(e.veces) or 1) > 1 and (" (x" .. e.veces .. ")") or ""),
      (#juego + #carga) .. " " .. L"en esta sesión"
  end
  if type(carga[#carga]) == "string" then return L"al cargar" .. ": " .. carga[#carga], #carga .. " " .. L"en esta sesión" end
  return L"ninguno en esta sesión"
end)

-- 21. Rendimiento y memoria (una lectura en el momento; sin recoger basura ni medir en segundo plano)
Reg("rendimiento", 170, "Rendimiento y memoria", function()
  local partes = {}
  if UpdateAddOnMemoryUsage and GetAddOnMemoryUsage then
    pcall(UpdateAddOnMemoryUsage)
    local kb = Num(Llamar(GetAddOnMemoryUsage, "GuiaAventurero"))
    if kb then partes[#partes + 1] = L"memoria de la guía" .. " " .. string.format("%.1f MB", kb / 1024) end
  end
  local total = collectgarbage and Num(collectgarbage("count"))
  if total then partes[#partes + 1] = L"Lua total" .. " " .. string.format("%.1f MB", total / 1024) end
  local fps = GetFramerate and Num(Llamar(GetFramerate))
  if fps then partes[#partes + 1] = string.format("%.0f fps", fps) end
  if GetNetStats then
    local _, _, casa, mundo = Llamar(GetNetStats)
    if Num(casa) or Num(mundo) then partes[#partes + 1] = L"latencia" .. " " .. tostring(Num(casa) or "?") .. "/" .. tostring(Num(mundo) or "?") .. " ms" end
  end
  local perfil = type(GL.perfilInicioR12) == "table" and GL.perfilInicioR12.fin
  if type(perfil) == "table" and Num(perfil.ms) then partes[#partes + 1] = L"inicio" .. " " .. string.format("%.0f ms", perfil.ms) end
  if GetAddOnCPUUsage and GetCVar and Llamar(GetCVar, "scriptProfile") == "1" then
    local ms = Num(Llamar(GetAddOnCPUUsage, "GuiaAventurero"))
    if ms then partes[#partes + 1] = "CPU " .. math.floor(ms) .. " ms" end
  end
  return #partes > 0 and table.concat(partes, " · ") or nil
end)

-- 22. Interfaz: escala, tamaño de pantalla y vista de la guía (ayuda con los problemas de interfaz)
Reg("interfaz", 180, "Interfaz (escala y vista)", function()
  local partes = {}
  local escala = UIParent and UIParent.GetEffectiveScale and Num(Llamar(UIParent.GetEffectiveScale, UIParent))
  if escala then partes[#partes + 1] = L"escala" .. " " .. string.format("%.2f", escala) end
  local w = UIParent and UIParent.GetWidth and Num(Llamar(UIParent.GetWidth, UIParent))
  local h = UIParent and UIParent.GetHeight and Num(Llamar(UIParent.GetHeight, UIParent))
  if w and h then partes[#partes + 1] = math.floor(w + 0.5) .. "x" .. math.floor(h + 0.5) end
  local db = DB()
  if db then
    partes[#partes + 1] = L"vista" .. " " .. (db.franja and L"franja" or db.compacto and L"compacta" or L"completa")
    if Num(db.escala) then partes[#partes + 1] = L"tamaño de la guía" .. " " .. math.floor(db.escala * 100 + 0.5) .. "%" end
    if Txt(db.tema) then partes[#partes + 1] = L"tema" .. " " .. db.tema end
  end
  return #partes > 0 and table.concat(partes, " · ") or nil
end)
