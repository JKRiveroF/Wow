-- Hoy9.lua (9.0): Cuenta › Hoy. Lo que has hecho hoy (o esta semana) con todos tus personajes: XP, niveles,
-- oro, misiones, pasos y XP por hora; un gráfico de XP cada 15 minutos; cada personaje con lo suyo de hoy; y la
-- sesión actual y la anterior (antes en Personaje › Estadísticas), con el botón de compartir en el chat.
-- Los datos se guardan para toda la cuenta y se borran solos a los 8 días.
-- Creado por JKRiveroF.

local _, GL = ...
if type(GL) ~= "table" or not GL.colores then return end
local L = GL.L
local C = GL.colores
local PLANTILLA = BackdropTemplateMixin and "BackdropTemplate" or nil
local BLANCO8 = "Interface\\Buttons\\WHITE8X8"
local function DB() return type(GuiaAventureroDB) == "table" and GuiaAventureroDB or {} end
local function Num(v)
  if issecretvalue and issecretvalue(v) then return nil end
  if GL.Seguro then v = GL.Seguro(v) end
  return type(v) == "number" and v == v and math.abs(v) <= 9007199254740991 and v or nil
end
local function Contador(v, signo)
  v = Num(v)
  return v and (signo or v >= 0) and v or nil
end
local function Texto(v)
  return not (issecretvalue and issecretvalue(v)) and type(v) == "string" and v:find("%S") and v or nil
end
local function Consulta(fn, ...)
  if type(fn) ~= "function" then return nil end
  local ok, v = pcall(fn, ...)
  if ok and not (issecretvalue and issecretvalue(v)) then return v end
end
local function Miles(n) return GL.FormatoMiles(n) end
local function Duracion(seg)
  seg = math.floor((Contador(seg) or 0) + 0.5)
  if seg < 60 then return seg .. " s" end
  local m = math.floor(seg / 60)
  if m < 60 then return m .. L" min" end
  return math.floor(m / 60) .. " h " .. (m % 60) .. L" min"
end
local function FechaValida(v)
  if not Texto(v) then return nil end
  local y,m,d = v:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)$")
  y,m,d = tonumber(y),tonumber(m),tonumber(d)
  if not y or y < 1 or m < 1 or m > 12 or d < 1 then return nil end
  local dias = ({31, (y%4==0 and (y%100~=0 or y%400==0)) and 29 or 28,31,30,31,30,31,31,30,31,30,31})[m]
  return d <= dias and v or nil
end
local function Hoy() return FechaValida(Consulta(date, "%Y-%m-%d")) end
local function Franja()
  local t = Consulta(date, "*t")
  local h,m = type(t)=="table" and Num(t.hour), type(t)=="table" and Num(t.min)
  if not h or not m or h < 0 or h >= 24 or m < 0 or m >= 60 or h%1~=0 or m%1~=0 then return nil end
  return math.floor((h*60+m)/15)
end
local function GUID(v) return Texto(v) and v:match("^Player%-%w+%-%w+$") and v or nil end
local function Identidad()
  local k,n,r,g
  if type(GL.ClavePersonajeCuenta)=="function" then
    local ok; ok,k,n,r,g=pcall(GL.ClavePersonajeCuenta)
    if not ok then return nil end
  end
  -- 9.8.3 (Quini: las cajas de Hoy en 0 y «Esta sesión» sí contaba): Forever puede no dar el reino (Cuenta.lua usa
  -- entonces r = "") y aquí se exigía reino, así que nunca se guardaba el día. Vale sin reino; sin GUID, la clave de Cuenta.
  if not Texto(k) or not Texto(n) then return nil end
  r = Texto(r) or ""
  if GUID(g) then return "guid:"..g,n,r,g end
  return "pj:"..k,n,r,nil
end

------------------------------------------------------------------------
-- Datos
------------------------------------------------------------------------
-- Los registros sin GUID se conservan como históricos independientes.
-- Nunca asociar automáticamente un nombre reutilizado a un GUID nuevo.
local function Archivar(k,v)
  local c = GuiaAventureroCuenta
  if type(c) ~= "table" then return false end
  if c.dias9Recuperacion9794 == nil then c.dias9Recuperacion9794 = {} end
  local a = c.dias9Recuperacion9794
  if type(a) ~= "table" then return false end
  if a[k] == nil then a[k] = v end
  return true
end
local function Dias(escribir)
  if GuiaAventureroCuenta == nil and escribir then GuiaAventureroCuenta = {} end
  if type(GuiaAventureroCuenta) ~= "table" then if escribir then return nil end; return {} end
  local c = GuiaAventureroCuenta
  if type(c.dias9) == "table" then return c.dias9 end
  if not escribir then return {} end
  if c.dias9 ~= nil and not Archivar("dias9",c.dias9) then return nil end
  c.dias9 = {}; return c.dias9
end
local function Limpiar()
  local ahora = Num(Consulta(time))
  local limite = ahora and FechaValida(Consulta(date,"%Y-%m-%d",ahora - 8*86400))
  if not limite then return end
  for k in pairs(Dias()) do if FechaValida(k) and k < limite then Dias()[k] = nil end end
end
local CAMPOS = {"xp","oro","q","pasos","t"}
local function FranjaClave(k)
  local n = type(k)=="string" and tonumber(k) or Num(k)
  return n and n>=0 and n<=95 and n%1==0 and string.format("%d",n) or nil
end
local function Vista(p)
  if type(p) ~= "table" then return nil end
  local v = { b={}, nombre=Texto(p.nombre), clase=Texto(p.clase), guid=GUID(p.guid), reino=Texto(p.reino) }
  for _, k in ipairs(CAMPOS) do v[k] = Contador(p[k],k=="oro") or 0 end
  v.n0,v.n1 = Contador(p.n0),Contador(p.n1)
  if type(p.b)=="table" then
    for k,x in pairs(p.b) do local f=FranjaClave(k); if f and Contador(x) then v.b[f]=(v.b[f] or 0)+x end end
  end
  return v
end
local function Mio()
  local h=Hoy(); local k,n,r,g=Identidad()
  if not h or not k then return nil end
  local dias=Dias(true); if not dias then return nil end
  if type(dias[h]) ~= "table" then
    if dias[h]~=nil and not Archivar(h,dias[h]) then return nil end
    dias[h]={}
  end
  local d=dias[h]; local p=d[k]; local pref=h..":"..k
  if type(p)~="table" or GUID(p.guid)~=g then
    if p~=nil and not Archivar(pref,p) then return nil end
    p={guid=g};d[k]=p
  end
  local function Reparar(campo,valor)
    if p[campo]~=nil and not Archivar(pref..":"..campo,p[campo]) then return false end
    p[campo]=valor;return true
  end
  for _,campo in ipairs(CAMPOS) do
    if not Contador(p[campo],campo=="oro") and not Reparar(campo,0) then return nil end
  end
  local nv=Contador(Consulta(UnitLevel,"player"))
  if not Contador(p.n0) and not Reparar("n0",nv or 1) then return nil end
  if type(p.b)~="table" and not Reparar("b",{}) then return nil end
  -- Normalizar solo la tabla de franjas si contiene datos inválidos o claves numéricas antiguas.
  local cambio=false
  for f,v in pairs(p.b) do if FranjaClave(f)~=f or not Contador(v) then cambio=true;break end end
  if cambio and not Reparar("b",Vista(p).b) then return nil end
  if p.n1~=nil and not Contador(p.n1) and not Reparar("n1",nv or p.n0) then return nil end
  if nv and nv>0 then p.n1=nv end
  p.nombre,p.reino,p.guid=n,r,g
  if type(UnitClass)=="function" then local ok,_,clase=pcall(UnitClass,"player"); if ok and Texto(clase) then p.clase=clase end end
  return p
end

local xpAntes,xpMaxAntes,nivelAntes,oroAntes,claveAnt,identAnterior
local function Contexto()
  local k=Identidad()
  if k~=identAnterior then xpAntes,xpMaxAntes,nivelAntes,oroAntes,claveAnt=nil,nil,nil,nil,nil;identAnterior=k end
  return k
end
local function LeerXP()
  if not Contexto() then return end
  local xp,max,nv=Contador(Consulta(UnitXP,"player")),Contador(Consulta(UnitXPMax,"player")),Contador(Consulta(UnitLevel,"player"))
  if not xp or not max or not nv or xp>max or nv<1 then xpAntes,xpMaxAntes,nivelAntes=nil,nil,nil;return end
  if xpAntes then
    local d=0
    if nv==nivelAntes+1 then d=(xpMaxAntes-xpAntes)+xp elseif nv==nivelAntes and xp>xpAntes then d=xp-xpAntes end
    if d>0 then local p=Mio(); if p then p.xp=p.xp+d; local f=Franja(); if f then f=tostring(f);p.b[f]=(p.b[f] or 0)+d end end end
  end
  xpAntes,xpMaxAntes,nivelAntes=xp,max,nv
end
local function LeerOro()
  if not Contexto() then return end
  local o=Contador(Consulta(GetMoney))
  if not o then oroAntes=nil;return end
  if oroAntes then local p=Mio();if p then p.oro=p.oro+(o-oroAntes) end end
  oroAntes=o
end
local function MirarPaso()
  if not Contexto() then return end
  local db=DB(); local sec,paso=Contador(db.seccion),Contador(db.paso)
  if not sec or not paso then claveAnt=nil;return end
  local clave=sec*1000+paso
  if claveAnt and clave>claveAnt then local p=Mio();if p then p.pasos=p.pasos+1 end end
  claveAnt=clave
end
-- rc2 (Q27): filtro opcional por personaje (id de r.pj); solo cambia lo que se suma para la vista, nunca lo guardado
local function Sumar(dias,filtro)
  local r={xp=0,oro=0,q=0,pasos=0,t=0,b={},pj={}}
  for _,d in ipairs(dias) do
    if type(d)=="table" then for k,p in pairs(d) do
      local v=Vista(p)
      local idF=v and type(k)=="string" and (v.guid and ("guid:"..v.guid) or (k:match("^pj:") and k) or ("historico:"..k))
      if v and type(k)=="string" and (not filtro or idF==filtro) then
        for _,campo in ipairs(CAMPOS) do r[campo]=r[campo]+v[campo] end
        for f,x in pairs(v.b) do r.b[f]=(r.b[f] or 0)+x end
        local id=v.guid and ("guid:"..v.guid) or (k:match("^pj:") and k) or ("historico:"..k)
        local e=r.pj[id]
        if not e then e={xp=0,q=0,t=0,n0=v.n0,n1=v.n1};r.pj[id]=e end
        e.nombre,e.clase,e.reino=v.nombre or k,v.clase or e.clase,v.reino or e.reino
        e.xp,e.q,e.t=e.xp+v.xp,e.q+v.q,e.t+v.t
        if v.n0 then e.n0=math.min(e.n0 or v.n0,v.n0) end
        if v.n1 then e.n1=math.max(e.n1 or v.n1,v.n1) end
      end
    end end
  end
  local k=Identidad();local yo=k and r.pj[k]
  if yo then r.n0,r.n1=yo.n0,yo.n1 end
  return r
end
local function RitmoPropio()
  local k=Identidad();if not k then return 0,0 end
  local lista={};for h,d in pairs(Dias()) do if FechaValida(h) and type(d)=="table" then lista[#lista+1]=d end end
  local p=Sumar(lista).pj[k];return p and p.xp or 0,p and p.t or 0
end

------------------------------------------------------------------------
-- 10.1.1 (C17 P-04, Alpha 8): tiempo por sección de la ruta, activo e inactivo por separado
------------------------------------------------------------------------
-- GuiaAventureroDB.seccionesP04[ruta][sección] = { a = segundos activos, i = segundos inactivos }, por personaje y
-- solo de la ruta en curso (la misma clave de ruta que tiempos9). Se suma con el mismo reloj de un segundo de Hoy
-- (sin otro OnUpdate). Inactivo: con la marca de ausente o tras TOPE_INACTIVO segundos sin actividad (moverse,
-- combatir, lanzar, recoger botín, misiones, experiencia, oro); un vuelo cuenta como activo. Solo mientras se sube
-- de nivel (< 60). No cambia la ruta, los pasos ni la experiencia: solo lee la sección actual.
-- Migración: la clave no existía; un valor que no sea una tabla se guarda en reparacionesP04 y se empieza de cero.
-- Las versiones anteriores no leen esta clave (vuelta atrás sin errores).
local TOPE_INACTIVO = 300
local P04 = { ultimaActividad = nil }
local function AhoraP04() local t = Consulta(GetTime); return type(t) == "number" and t == t and t or nil end
local function ClaveRutaP04()
  local R = GL.RUTA; local id = R and (R.claveTiempos or R.id)
  return (type(id) == "string" and id ~= "" and id ~= "?") and id or nil
end
local function DatosP04(escribir)
  local db = GuiaAventureroDB
  if type(db) ~= "table" then return nil end
  local t = db.seccionesP04
  if type(t) == "table" then return t end
  if not escribir then return nil end
  if t ~= nil then
    if type(db.reparacionesP04) ~= "table" then db.reparacionesP04 = {} end
    if db.reparacionesP04.seccionesP04 == nil then db.reparacionesP04.seccionesP04 = t end
  end
  db.seccionesP04 = {}; return db.seccionesP04
end
function GL.ActividadP04() P04.ultimaActividad = AhoraP04() end
-- Suma seg segundos a la sección actual. Devuelve "a", "i" o nil (no se ha contado).
function GL.SumarSeccionP04(seg)
  seg = Num(seg); if not seg or seg <= 0 or seg > 60 then return nil end
  local R, db = GL.RUTA, GuiaAventureroDB
  local s = type(db) == "table" and Contador(R and db.seccion and select(2, GL.TramoActual()))
  local nv = Contador(Consulta(UnitLevel, "player"))
  local ruta = ClaveRutaP04()
  if not ruta or not s or not (R and R.secciones and R.secciones[s]) or not nv or nv >= 60 then return nil end
  local ahora = AhoraP04()
  if P04.ultimaActividad == nil or (ahora and ahora < P04.ultimaActividad) then P04.ultimaActividad = ahora end
  local tipo
  if Consulta(UnitIsAFK, "player") then tipo = "i"
  elseif Consulta(UnitOnTaxi, "player") then tipo = "a"; P04.ultimaActividad = ahora
  elseif ahora and P04.ultimaActividad and ahora - P04.ultimaActividad <= TOPE_INACTIVO then tipo = "a"
  elseif ahora then tipo = "i"
  else return nil end
  local datos = DatosP04(true); if not datos then return nil end
  local porRuta = datos[ruta]
  if type(porRuta) ~= "table" then porRuta = {}; datos[ruta] = porRuta end
  local e = porRuta[s]
  if type(e) ~= "table" then e = { a = 0, i = 0 }; porRuta[s] = e end
  e.a, e.i = Contador(e.a) or 0, Contador(e.i) or 0
  e[tipo] = e[tipo] + seg
  return tipo
end
-- Las max secciones con más tiempo activo de la ruta en curso: { {s, titulo, a, i}, ... }.
function GL.SeccionesLentasP04(max)
  local datos, ruta, R = DatosP04(false), ClaveRutaP04(), GL.RUTA
  local porRuta = datos and ruta and datos[ruta]
  local l = {}
  if type(porRuta) ~= "table" or not (R and R.secciones) then return l end
  for s, e in pairs(porRuta) do
    local sec = type(s) == "number" and R.secciones[s]
    local a, i = type(e) == "table" and Contador(e.a), type(e) == "table" and Contador(e.i)
    if sec and a and a >= 60 then l[#l + 1] = { s = s, titulo = Texto(GL.TituloTramo(sec)) or (L"Sección" .. " " .. s), a = a, i = i or 0 } end
  end
  table.sort(l, function(x, y) if x.a ~= y.a then return x.a > y.a end; return x.s < y.s end)
  while #l > (max or 5) do table.remove(l) end
  return l
end

------------------------------------------------------------------------
-- Pantalla
------------------------------------------------------------------------
local ui
-- Medir después de fijar el ancho: ningún texto ocupa un alto supuesto de una línea.
local function Medir(fs, ancho, minimo)
  fs:SetWidth(math.max(1, ancho))
  if fs.SetWordWrap then fs:SetWordWrap(true) end
  if fs.SetNonSpaceWrap then fs:SetNonSpaceWrap(true) end
  if fs.SetSpacing then fs:SetSpacing(2) end
  return math.max(minimo or 0, math.ceil(fs:GetStringHeight() or 0))
end
local function FilaTexto(fs, padre, x, y, ancho, minimo)
  fs:ClearAllPoints()
  fs:SetPoint("TOPLEFT", padre, "TOPLEFT", x, -y)
  return Medir(fs, ancho, minimo)
end
local function Tesela(padre)
  local t = CreateFrame("Frame", nil, padre, PLANTILLA)
  t:SetHeight(40)
  GL.Caja(t, GL.COLOR.caja, GL.COLOR.cajaBorde)
  t.k = GL.Texto(t, "GameFontHighlightSmall")
  t.k:SetPoint("TOPLEFT", t, "TOPLEFT", 8, -6)
  t.v = GL.Texto(t, "GameFontHighlight")
  t.v:SetPoint("TOPLEFT", t, "TOPLEFT", 8, -20)
  local f, _, o = t.v:GetFont()
  if type(f) == "string" then t.v:SetFont(f, 14, o) end
  return t
end

local function Crear(f)
  ui = { teselas = {}, barras = {}, pj = {} }
  local c = CreateFrame("Frame", nil, f)   -- lo de Hoy y Semana (se oculta en Por nivel)
  c:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -24)
  c:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -8, 0)
  ui.c = c
  ui.desp = GL.Desplazable(c) -- mismo desplazamiento que la guía, sin una ventana nueva
  ui.titulo = GL.Texto(f, "GameFontNormalLarge")
  ui.titulo:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
  ui.sub = GL.Texto(c, "GameFontHighlightSmall")
  ui.sub:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -20)
  ui.modo = {}
  for i, v in ipairs({ { "hoy", L"Hoy" }, { "semana", L"Semana" }, { "nivel", L"Por nivel" } }) do
    local b = GL.CrearBoton(f, v[2], function() DB().hoyModo = v[1]; GL.PintarHoy(f) end, nil, 18, "pestana")
    b:SetWidth(64)
    b.modo = v[1]
    ui.modo[i] = b
  end
  ui.modo[3]:SetWidth(72)
  ui.modo[3]:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, -2)
  ui.modo[2]:SetPoint("RIGHT", ui.modo[3], "LEFT", -4, 0)
  ui.modo[1]:SetPoint("RIGHT", ui.modo[2], "LEFT", -4, 0)
  local nombres = { L"XP ganada", L"Niveles", L"Oro", L"Misiones", L"Pasos", L"XP / hora" }
  for i = 1, 6 do ui.teselas[i] = Tesela(c); ui.teselas[i].k:SetText(C.GRIS .. nombres[i] .. C.FIN) end
  ui.cabGrafico = GL.Texto(c, "GameFontHighlightSmall")
  ui.grafico = CreateFrame("Frame", nil, c, PLANTILLA)
  ui.grafico:SetHeight(64)
  GL.Caja(ui.grafico, { 0, 0, 0, 0.25 }, GL.COLOR.cajaBorde)
  ui.ejes = {}
  for i = 1, 3 do ui.ejes[i] = GL.Texto(c, "GameFontDisableSmall", i == 3 and "RIGHT" or "LEFT") end
  ui.cabPj = GL.Texto(c, "GameFontHighlightSmall")
  ui.cabSesion = GL.Texto(c, "GameFontHighlightSmall")
  ui.sesion = GL.Texto(c, "GameFontHighlightSmall")
  ui.anterior = GL.Texto(c, "GameFontHighlightSmall")
  ui.compartir = GL.CrearBoton(c, L"Compartir en el chat", function() if GL.Compartir then GL.Compartir() end end, nil, 20, "accion")
  if GL.Ayuda then GL.Ayuda(ui.compartir, L"Compartir en el chat", L"Pone tu nivel, tiempo y ritmo en el chat de grupo (o de hermandad si no estás en grupo).") end
  local espera = 0
  f:SetScript("OnUpdate", function(self, dt) espera = espera + dt; if espera >= 2 then espera = 0; pcall(GL.PintarHoy, self) end end)
end

local function ColorClase(clase)
  local c=Texto(clase) and (Consulta(C_ClassColor and C_ClassColor.GetClassColor,clase) or (RAID_CLASS_COLORS and RAID_CLASS_COLORS[clase]))
  if type(c)=="table" and Num(c.r) and Num(c.g) and Num(c.b) then
    local function Canal(v) return math.floor(math.max(0,math.min(1,v))*255+0.5) end
    return string.format("|cff%02x%02x%02x",Canal(c.r),Canal(c.g),Canal(c.b))
  end
  return C.BLANCO
end

-- 10.1.1 (C18, Alpha 7, refactorización): partes de GL.PintarHoy con nombre propio. Los bloques no cambian.
-- Título, alto de la cabecera y botones de modo; devuelve el modo, si es la semana y el alto de la cabecera.
local function PintarCabeceraHoy(f, W)
  local modoHoy = DB().hoyModo or "hoy"
  local semana = modoHoy == "semana"
  ui.titulo:SetText(modoHoy == "nivel" and L"Por nivel" or (semana and L"Esta semana" or L"Hoy"))
  local anchoTitulo = ui.titulo:GetStringWidth() or 0
  local cabecera = (anchoTitulo + 216 + 8 > W) and 46 or 24
  if ui.cabecera ~= cabecera then
    ui.cabecera = cabecera
    ui.modo[3]:ClearAllPoints()
    ui.modo[3]:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, cabecera == 46 and -24 or -2)
    local sf = ui.desp.sf
    sf:ClearAllPoints()
    sf:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -cabecera)
    sf:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -8, 0)
  end
  for _, b in ipairs(ui.modo) do b:SetActivo(b.modo == modoHoy) end
  return modoHoy, semana, cabecera
end

-- Días del periodo (hoy, o los 7 de la semana) y sus etiquetas.
local function LeerPeriodoHoy(semana)
  local dias = Dias()
  local lista, etiquetas = {}, {}
  local ahora=Num(Consulta(time))
  if semana and ahora then
    for i = 6, 0, -1 do
      local k = FechaValida(Consulta(date,"%Y-%m-%d",ahora-i*86400))
      table.insert(lista, k and dias[k] or {})
      table.insert(etiquetas, Texto(Consulta(date,"%d/%m",ahora-i*86400)) or "—")
    end
  else
    table.insert(lista, dias[Hoy()] or {})
  end
  return lista, etiquetas
end

-- Filtro de personaje (rc2, Q27): devuelve los totales del periodo ya filtrados.
local function PintarFiltroHoy(f, c, W, lista, r)
  -- rc2 (Q27): consultar un personaje concreto o todos (preferencia guardada; si ya no está, todos)
  local QoL = GL.QoL
  local filtro = QoL and QoL.Pref("filtroPjHoy", nil, "string")
  local todos = r
  if filtro and r.pj[filtro] then r = Sumar(lista, filtro) else filtro = nil end
  if not ui.filtroPj then
    ui.filtroPj = GL.CrearBoton(c, L"Personaje: todos", function()
      local ids = {}
      for id in pairs(ui.pjDisponibles or {}) do ids[#ids + 1] = id end
      table.sort(ids)
      local actual = QoL and QoL.Pref("filtroPjHoy", nil, "string")
      local sig
      if not actual then sig = ids[1] else for i, id in ipairs(ids) do if id == actual then sig = ids[i + 1] end end end
      if QoL then QoL.PonerPref("filtroPjHoy", sig) end
      GL.PintarHoy(f)
    end, nil, 18, "pestana")
    if GL.Ayuda then GL.Ayuda(ui.filtroPj, L"Filtrar por personaje", L"Clic: el siguiente personaje con datos en este periodo; al final, todos. Solo cambia lo que ves: no borra ni mezcla estadísticas.") end
  end
  ui.pjDisponibles = todos.pj
  local nombreF = filtro and todos.pj[filtro] and todos.pj[filtro].nombre
  ui.filtroPj.texto:SetText(L"Personaje" .. ": " .. (nombreF or L"todos"))
  ui.filtroPj:SetWidth(math.min(W, math.max(120, math.ceil(ui.filtroPj.texto:GetStringWidth() or 0) + 16)))
  if ui.filtroPj.SetActivo then ui.filtroPj:SetActivo(filtro ~= nil) end
  return r, QoL
end

-- Teselas de cifras del periodo; devuelve la altura siguiente.
local function PintarTeselasHoy(c, W, r, y)
  -- Teselas: 3 columnas si caben; 2 (o 1) en ventanas muy estrechas.
  local columnas = W >= 288 and 3 or (W >= 190 and 2 or 1)
  local tw = math.floor((W - (columnas - 1) * 6) / columnas)
  local valores = {
    Miles(r.xp),
    (r.n0 and r.n1) and (r.n0 == r.n1 and tostring(r.n1) or (r.n0 .. " " .. GL.Icono("→") .. " " .. r.n1)) or "—",
    (GL.DineroConSigno and GL.DineroConSigno(r.oro)) or tostring(r.oro),
    tostring(r.q), tostring(r.pasos),
    (r.t >= 300) and Miles(r.xp / r.t * 3600) or "—",
  }
  for inicio = 1, #ui.teselas, columnas do
    local alto = 40
    local ultimo = math.min(#ui.teselas, inicio + columnas - 1)
    for i = inicio, ultimo do
      local t = ui.teselas[i]
      t:ClearAllPoints()
      t:SetPoint("TOPLEFT", c, "TOPLEFT", (i - inicio) * (tw + 6), -y)
      t:SetWidth(tw)
      local altoK = Medir(t.k, tw - 16, 10)
      t.v:ClearAllPoints()
      t.v:SetPoint("TOPLEFT", t, "TOPLEFT", 8, -(6 + altoK + 4))
      t.v:SetText((i == 1 and GL.TonoTexto103() or C.BLANCO) .. valores[i] .. C.FIN)
      local altoV = Medir(t.v, tw - 16, 14)
      alto = math.max(alto, 6 + altoK + 4 + altoV + 6)
    end
    for i = inicio, ultimo do ui.teselas[i]:SetHeight(alto) end
    y = y + alto + 6
  end
  y = y + 6
  return y
end

-- Gráfico de XP (plegable, rc2 Q36); devuelve la altura siguiente.
local function PintarGraficoHoy(f, c, W, semana, lista, etiquetas, r, QoL, y)
  -- gráfico
  ui.cabGrafico:ClearAllPoints()
  ui.cabGrafico:SetPoint("TOPLEFT", c, "TOPLEFT", 0, -y)
  ui.cabGrafico:SetText(C.GRIS .. (semana and L"XP POR DÍA" or L"XP POR CADA 15 MIN") .. C.FIN)
  -- rc2 (Q36): el gráfico se puede plegar (se recuerda); las cifras de arriba siguen a la vista
  local plegados = QoL and QoL.LeerGrupoPref("plegados") or {}
  local plegado = plegados.graficoHoy == true
  if not ui.plegarGrafico then
    ui.plegarGrafico = GL.CrearBoton(c, "", function()
      local pl = GL.QoL and GL.QoL.GrupoPref("plegados")
      if pl then pl.graficoHoy = (pl.graficoHoy ~= true) or nil end
      GL.PintarHoy(f)
    end, nil, 14)
    ui.plegarGrafico:SetWidth(20)
    -- 10.1.1 (C16 U-05): zona de clic de 20 × 20 con el mismo dibujo de 20 × 14 (3 px más arriba y abajo)
    if ui.plegarGrafico.SetHitRectInsets then pcall(ui.plegarGrafico.SetHitRectInsets, ui.plegarGrafico, 0, 0, -3, -3) end
    if GL.Ayuda then GL.Ayuda(ui.plegarGrafico, L"Plegar o desplegar", L"Oculta o muestra el gráfico. Las cifras de arriba siguen a la vista. Se recuerda.") end
  end
  ui.plegarGrafico.texto:SetText(plegado and "+" or "–")
  ui.plegarGrafico:ClearAllPoints(); ui.plegarGrafico:SetPoint("TOPRIGHT", c, "TOPRIGHT", 0, -y + 1); ui.plegarGrafico:Show()
  y = y + Medir(ui.cabGrafico, W - 24, 12) + 4
  if plegado then
    ui.grafico:Hide()
    for _, b in ipairs(ui.barras) do b:Hide() end
    for _, e in ipairs(ui.ejes) do e:SetText("") end
  else
  ui.grafico:Show()
  ui.grafico:ClearAllPoints()
  ui.grafico:SetPoint("TOPLEFT", c, "TOPLEFT", 0, -y)
  ui.grafico:SetPoint("TOPRIGHT", c, "TOPRIGHT", 0, -y)
  local valoresG, etiq = {}, {}
  if semana then
    for i, d in ipairs(lista) do valoresG[i] = Sumar({ d }).xp; etiq[i] = etiquetas[i] end
  else
    local primero, ultimo = nil, Franja() or 0
    for k, v in pairs(r.b) do local n = tonumber(k); if n and v > 0 and (not primero or n < primero) then primero = n end end
    primero = primero or ultimo
    if ultimo - primero > 31 then primero = ultimo - 31 end
    if ultimo - primero < 7 then primero = math.max(0, ultimo - 7) end
    for n = primero, ultimo do
      table.insert(valoresG, r.b[tostring(n)] or 0)
      table.insert(etiq, string.format("%d:%02d", math.floor(n / 4), (n % 4) * 15))
    end
  end
  local maxV = 1
  for _, v in ipairs(valoresG) do if v > maxV then maxV = v end end
  local nB = #valoresG
  local gw = W - 8
  local bw = math.max(2, math.floor(gw / math.max(1, nB)) - 2)
  local a = GL.COLOR.acento
  for i = 1, math.max(nB, #ui.barras) do
    local b = ui.barras[i]
    if i <= nB then
      if not b then b = ui.grafico:CreateTexture(nil, "ARTWORK"); b:SetTexture(BLANCO8); ui.barras[i] = b end
      local h = math.max(1, math.floor(54 * valoresG[i] / maxV))
      b:ClearAllPoints()
      b:SetPoint("BOTTOMLEFT", ui.grafico, "BOTTOMLEFT", 4 + (i - 1) * (bw + 2), 4)
      b:SetSize(bw, h)
      local ultima = (i == nB)
      b:SetVertexColor(a[1], a[2], a[3], ultima and 1 or (valoresG[i] > 0 and 0.7 or 0.15))
      b:Show()
    elseif b then
      b:Hide()
    end
  end
  y = y + 64 + 2
  if nB > 0 then
    ui.ejes[1]:ClearAllPoints(); ui.ejes[1]:SetPoint("TOPLEFT", c, "TOPLEFT", 2, -y); ui.ejes[1]:SetText(etiq[1] or "")
    ui.ejes[2]:ClearAllPoints(); ui.ejes[2]:SetPoint("TOP", c, "TOP", 0, -y); ui.ejes[2]:SetText(etiq[math.floor((nB + 1) / 2)] or "")
    ui.ejes[3]:ClearAllPoints(); ui.ejes[3]:SetPoint("TOPRIGHT", c, "TOPRIGHT", -2, -y); ui.ejes[3]:SetText(etiq[nB] or "")
  end
  y = y + 18
  end   -- rc2 (Q36): fin del gráfico desplegado
  return y
end

-- Personajes del periodo; devuelve la altura siguiente.
local function PintarPersonajesHoy(c, W, r, semana, y)
  -- personajes
  local pjs = {}
  for _, p in pairs(r.pj) do if (p.xp or 0) > 0 or (p.q or 0) > 0 or (p.t or 0) > 0 then table.insert(pjs, p) end end
  table.sort(pjs, function(x, z) return (x.xp or 0) > (z.xp or 0) end)
  ui.cabPj:ClearAllPoints()
  ui.cabPj:SetPoint("TOPLEFT", c, "TOPLEFT", 0, -y)
  ui.cabPj:SetText(C.GRIS .. (semana and L"POR PERSONAJE, ESTA SEMANA" or L"POR PERSONAJE, HOY") .. C.FIN)
  y = y + Medir(ui.cabPj, W, 12) + 4
  for _, t in ipairs(ui.pj) do t:Hide() end
  for i = 1, math.min(#pjs, 5) do
    local p = pjs[i]
    local t = ui.pj[i]
    if not t then t = GL.Texto(ui.c, "GameFontHighlightSmall"); ui.pj[i] = t end
    t:ClearAllPoints()
    t:SetPoint("TOPLEFT", c, "TOPLEFT", 4, -y)
    local niv = (p.n0 and p.n1 and p.n1 > p.n0) and (p.n0 .. " " .. GL.Icono("→") .. " " .. p.n1) or tostring(p.n1 or "?")
    t:SetText(ColorClase(p.clase) .. (p.nombre or "?") .. (p.reino and (" - "..p.reino) or "") .. C.FIN .. C.GRIS .. L"  nivel " .. niv .. "  ·  " .. C.FIN ..
      GL.TonoTexto103() .. Miles(p.xp) .. " XP" .. C.FIN .. C.GRIS .. "  ·  " .. (p.q or 0) .. L" misiones  ·  " .. Duracion(p.t or 0) .. C.FIN)
    t:Show()
    y = y + Medir(t, W - 8, 12) + 4
  end
  if #pjs == 0 then
    local t = ui.pj[1] or GL.Texto(ui.c, "GameFontHighlightSmall"); ui.pj[1] = t
    t:ClearAllPoints(); t:SetPoint("TOPLEFT", c, "TOPLEFT", 4, -y)
    t:SetText(C.GRIS .. L"Aún nada: se apunta mientras juegas." .. C.FIN); t:Show()
    y = y + Medir(t, W - 8, 12) + 4
  end
  y = y + 8
  return y
end

-- Esta sesión, experiencia que falta y sesión anterior; devuelve la sesión anterior y la altura siguiente.
local function PintarSesionHoy(c, W, se, y)
  -- sesión (antes en Estadísticas)
  ui.cabSesion:ClearAllPoints()
  ui.cabSesion:SetPoint("TOPLEFT", c, "TOPLEFT", 0, -y)
  ui.cabSesion:SetText(C.GRIS .. L"ESTA SESIÓN" .. C.FIN)
  y = y + Medir(ui.cabSesion, W, 12) + 4
  ui.sesion:ClearAllPoints()
  ui.sesion:SetPoint("TOPLEFT", c, "TOPLEFT", 4, -y)
  if se then
    ui.sesion:SetText(Duracion(se.t) .. C.GRIS .. "  ·  " .. C.FIN .. Miles(se.xp) .. " XP" ..
      (se.t >= 60 and (C.GRIS .. " (" .. Miles(se.xp / se.t * 3600) .. "/h)" .. C.FIN) or "") .. C.GRIS .. "  ·  " .. C.FIN ..
      ((se.oro >= 0) and C.VERDE or "|cffff7070") .. ((GL.DineroConSigno and GL.DineroConSigno(se.oro)) or se.oro) .. C.FIN ..
      C.GRIS .. "  ·  " .. C.FIN .. se.q .. (se.q == 1 and L" misión" or L" misiones"))
  else
    ui.sesion:SetText(C.GRIS .. "—" .. C.FIN)
  end
  y = y + Medir(ui.sesion, W - 8, 12) + 6
  -- rc2 (Q24/Q25): experiencia que falta y tiempo estimado al ritmo de esta sesión (N/D sin datos; nada al nivel máximo)
  if not ui.subir then ui.subir = GL.Texto(c, "GameFontHighlightSmall") end
  ui.subir:ClearAllPoints(); ui.subir:SetPoint("TOPLEFT", c, "TOPLEFT", 4, -y)
  ui.subir:SetText(GL.TextoSubirNivelRC2 and GL.TextoSubirNivelRC2(se) or "")
  if (ui.subir:GetText() or "") ~= "" then ui.subir:Show(); y = y + Medir(ui.subir, W - 8, 12) + 6 else ui.subir:Hide() end
  local an = Vista(DB().sesionAnterior)
  if an then an.fin=Contador(DB().sesionAnterior.fin) end
  ui.anterior:ClearAllPoints()
  ui.anterior:SetPoint("TOPLEFT", c, "TOPLEFT", 4, -y)
  ui.anterior:SetText(an and (C.GRIS .. L"Sesión anterior" .. (an.fin and (" (" .. (Texto(Consulta(date,"%d/%m",an.fin)) or "—") .. ")") or "") .. ": " ..
    Duracion(an.t) .. ", " .. Miles(an.xp) .. L" XP, " .. ((GL.DineroConSigno and GL.DineroConSigno(an.oro or 0)) or "") .. ", " .. (an.q or 0) .. L" misiones" .. C.FIN) or "")
  if an then y = y + Medir(ui.anterior, W - 8, 12) + 4 end
  return an, y
end

-- Oro neto de esta sesión frente a la anterior (rc2 Q26, rc3 RC2-REAL-002); devuelve la altura siguiente.
local function PintarComparacionHoy(c, W, se, an, y)
  -- rc2 (Q26): oro neto de esta sesión frente a la anterior, con sus duraciones
  if not ui.comparar then ui.comparar = GL.Texto(c, "GameFontHighlightSmall") end
  ui.comparar:ClearAllPoints(); ui.comparar:SetPoint("TOPLEFT", c, "TOPLEFT", 4, -y)
  -- rc3 (RC2-REAL-002): en tres filas (sesión actual, anterior y diferencia), con la etiqueta en su columna y el valor
  -- en la suya, que se parte en líneas si no cabe. Mismos datos y cálculos que en rc2; solo cambia la presentación.
  ui.cmp = ui.cmp or {}
  if an and se and Num(an.oro) and Num(se.oro) then
    local D = GL.DineroConSigno or function(v) return tostring(v) end
    local function ColorOro(v) return (v > 0 and C.VERDE) or (v < 0 and "|cffff7070") or C.BLANCO end
    local dif = se.oro - an.oro
    ui.comparar:SetText(C.GRIS .. L"Oro neto por sesión" .. C.FIN)
    ui.comparar:Show()
    y = y + Medir(ui.comparar, W - 8, 12) + 3
    local filas = {
      { L"Sesión actual", Duracion(se.t) .. C.GRIS .. " · " .. C.FIN .. ColorOro(se.oro) .. D(se.oro) .. C.FIN },
      { L"Sesión anterior", Duracion(an.t) .. C.GRIS .. " · " .. C.FIN .. ColorOro(an.oro) .. D(an.oro) .. C.FIN },
      { L"Diferencia", ColorOro(dif) .. D(dif) .. C.FIN },
    }
    local wE = math.min(120, math.max(60, math.floor((W - 8) * 0.38)))
    for i, f in ipairs(filas) do
      local par = ui.cmp[i]
      if not par then
        par = { k = GL.Texto(c, "GameFontHighlightSmall"), v = GL.Texto(c, "GameFontHighlightSmall") }
        ui.cmp[i] = par
      end
      par.k:ClearAllPoints(); par.k:SetPoint("TOPLEFT", c, "TOPLEFT", 12, -y)
      par.v:ClearAllPoints(); par.v:SetPoint("TOPLEFT", c, "TOPLEFT", 12 + wE + 6, -y)
      par.k:SetText(C.GRIS .. f[1] .. C.FIN); par.v:SetText(f[2])
      par.k:Show(); par.v:Show()
      local hK = Medir(par.k, wE, 12)
      local hV = Medir(par.v, math.max(40, W - 8 - 8 - wE - 6), 12)
      y = y + math.max(hK, hV) + 2
    end
    y = y + 6
  else
    ui.comparar:SetText(""); ui.comparar:Hide()
    for _, par in ipairs(ui.cmp) do par.k:Hide(); par.v:Hide() end
    if an then y = y + 4 end
  end
  return y
end

-- 10.1.1 (C17 P-04): las 5 secciones más lentas de la ruta (tiempo activo, con el inactivo aparte). Sin datos, nada.
local function PintarSeccionesHoy(c, W, y)
  if not ui.cabSecciones then ui.cabSecciones = GL.Texto(c, "GameFontHighlightSmall"); ui.secciones = GL.Texto(c, "GameFontHighlightSmall") end
  local l = GL.SeccionesLentasP04(5)
  if #l == 0 then ui.cabSecciones:Hide(); ui.secciones:Hide(); return y end
  ui.cabSecciones:ClearAllPoints(); ui.cabSecciones:SetPoint("TOPLEFT", c, "TOPLEFT", 0, -y)
  ui.cabSecciones:SetText(C.GRIS .. L"SECCIONES MÁS LENTAS (TIEMPO ACTIVO)" .. C.FIN); ui.cabSecciones:Show()
  y = y + Medir(ui.cabSecciones, W, 12) + 4
  local t = {}
  for k, e in ipairs(l) do
    t[k] = e.titulo .. C.GRIS .. "  ·  " .. C.FIN .. Duracion(e.a) .. (e.i >= 60 and (C.GRIS .. L"  ·  inactivo " .. Duracion(e.i) .. C.FIN) or "")
  end
  ui.secciones:ClearAllPoints(); ui.secciones:SetPoint("TOPLEFT", c, "TOPLEFT", 4, -y)
  ui.secciones:SetText(table.concat(t, "\n")); ui.secciones:Show()
  return y + Medir(ui.secciones, W - 8, 12) + 6
end

-- 10.2.4: lo que usa la vista nueva (VistaCuenta103.lua). Totales de hoy o de la semana, por personaje si se pide
GL.Hoy103 = { Duracion = Duracion, Miles = Miles,
  Leer = function(semana, filtro) local lista = LeerPeriodoHoy(semana); return Sumar(lista, filtro), Sumar(lista) end,
  Dias = function() return LeerPeriodoHoy(true) end, Sumar = function(d) return Sumar({ d }) end, Sesion = function() return Vista(Consulta(GL.SesionActual)) end, Franja = Franja }

function GL.PintarHoy(f)
  if not ui then Crear(f) end
  local W = f:GetWidth() or 360
  if W < 100 then W = 360 end
  local modoHoy, semana, cabecera = PintarCabeceraHoy(f, W)
  -- 9.0: Por nivel es lo que era Personaje › Estadísticas (el resumen y la tabla de cada nivel)
  local est = GL.modos and GL.modos.estadisticas
  if modoHoy == "nivel" and est and est.panel then
    ui.c:Hide()
    ui.titulo:SetText(L"Por nivel")
    if est.panel:GetParent() ~= f then est.panel:SetParent(f) end
    est.panel:ClearAllPoints()
    est.panel:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -cabecera - 2)
    est.panel:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 0, 0)
    est.panel:Show()
    if est.refrescar then pcall(est.refrescar) end
    return
  end
  if est and est.panel and est.panel:GetParent() == f then est.panel:Hide() end
  ui.c:Show()
  local c = ui.c
  W = math.max(1, W - 8)
  c:SetWidth(W)
  local lista, etiquetas = LeerPeriodoHoy(semana)
  local r = Sumar(lista)
  local QoL
  r, QoL = PintarFiltroHoy(f, c, W, lista, r)
  local se = Vista(Consulta(GL.SesionActual))
  ui.sub:SetText(C.GRIS .. (se and (L"Sesión de " .. Duracion(se.t)) or "") .. (r.t > 0 and (L"  ·  jugado " .. (semana and L"en la semana " or L"hoy ") .. Duracion(r.t)) or "") .. C.FIN)
  ui.filtroPj:ClearAllPoints(); ui.filtroPj:SetPoint("TOPLEFT", c, "TOPLEFT", 0, 0); ui.filtroPj:Show()
  local y = FilaTexto(ui.sub, c, 0, 22, W, 12) + 22 + 8
  y = PintarTeselasHoy(c, W, r, y)
  y = PintarGraficoHoy(f, c, W, semana, lista, etiquetas, r, QoL, y)
  y = PintarPersonajesHoy(c, W, r, semana, y)
  local an
  an, y = PintarSesionHoy(c, W, se, y)
  y = PintarComparacionHoy(c, W, se, an, y)
  y = PintarSeccionesHoy(c, W, y)
  ui.compartir:ClearAllPoints()
  ui.compartir:SetPoint("TOPLEFT", c, "TOPLEFT", 0, -y)
  ui.compartir:SetPoint("TOPRIGHT", c, "TOPRIGHT", 0, -y)
  ui.desp:Ajustar(y + 28)
end

------------------------------------------------------------------------
-- Eventos
------------------------------------------------------------------------
table.insert(GL.alIniciar, function()
  pcall(Limpiar);pcall(Mio);pcall(LeerXP);pcall(LeerOro);pcall(MirarPaso)
  local f=CreateFrame("Frame")
  for _,e in ipairs({"PLAYER_XP_UPDATE","PLAYER_LEVEL_UP","PLAYER_MONEY","QUEST_TURNED_IN","PLAYER_ENTERING_WORLD","PLAYER_LOGOUT"}) do pcall(f.RegisterEvent,f,e) end
  local reloj,acumulado,registro,dia,ident=0,0,Mio(),Hoy(),Identidad()
  local function Volcar()
    if registro and acumulado>0 then registro.t=(Contador(registro.t) or 0)+acumulado end
    acumulado=0
  end
  -- 10.1.1 (C17 P-04): actividad del jugador (solo apunta la hora; no calcula nada)
  local act=CreateFrame("Frame")
  for _,e in ipairs({"PLAYER_STARTED_MOVING","PLAYER_REGEN_DISABLED","UNIT_SPELLCAST_SUCCEEDED","LOOT_OPENED","QUEST_ACCEPTED","QUEST_TURNED_IN","PLAYER_XP_UPDATE","PLAYER_MONEY","PLAYER_ENTERING_WORLD"}) do pcall(act.RegisterEvent,act,e) end
  act:SetScript("OnEvent",function(_,evento,unidad) if evento~="UNIT_SPELLCAST_SUCCEEDED" or unidad=="player" then GL.ActividadP04() end end)
  GL.ActividadP04()
  f:SetScript("OnEvent",function(_,evento)
    if evento=="PLAYER_LOGOUT" then Volcar();return end
    if evento=="PLAYER_ENTERING_WORLD" then
      Volcar();registro,dia,ident=nil,nil,nil;reloj=0
      xpAntes,xpMaxAntes,nivelAntes,oroAntes,claveAnt=nil,nil,nil,nil,nil
      pcall(LeerXP);pcall(LeerOro);pcall(MirarPaso);return
    end
    if evento=="PLAYER_MONEY" then pcall(LeerOro)
    elseif evento=="QUEST_TURNED_IN" then pcall(function() local p=Mio();if p then p.q=p.q+1 end end)
    else pcall(LeerXP) end
  end)
  f:SetScript("OnUpdate",function(_,dt)
    dt=Contador(dt);if not dt or dt>60 then return end
    reloj=reloj+dt;if reloj<1 then return end
    pcall(GL.SumarSeccionP04,reloj)   -- 10.1.1 (C17 P-04)
    local h,k=Hoy(),Identidad()
    if h~=dia or k~=ident then
      Volcar();registro,dia,ident=nil,h,k
      if h and k then registro=Mio();pcall(Limpiar) end
    elseif registro then acumulado=acumulado+reloj;if acumulado>=30 then Volcar() end
    elseif h and k then registro=Mio() end
    reloj=0
  end)
end)
GL.trasRefrescar=GL.trasRefrescar or {}
table.insert(GL.trasRefrescar,function() pcall(MirarPaso) end)
-- rc2 (Q24/Q25): texto de lo que falta para subir de nivel. se = sesión actual (GL.SesionActual) o nil.
local NIVEL_MAXIMO = 60
function GL.TextoSubirNivelRC2(se)
  local xp,max,nv=Contador(Consulta(UnitXP,"player")),Contador(Consulta(UnitXPMax,"player")),Contador(Consulta(UnitLevel,"player"))
  if not nv then return "" end
  local tope = Contador(Consulta(GetMaxPlayerLevel)) or NIVEL_MAXIMO
  if nv >= math.min(tope, NIVEL_MAXIMO) then return C.GRIS .. L"Nivel máximo: sin estimación de subida." .. C.FIN end
  if not xp or not max or max <= 0 or xp > max then return "" end
  local falta = max - xp
  local eta
  if type(se)=="table" and Num(se.t) and Num(se.xp) and se.t >= 300 and se.xp > 0 then eta = falta / (se.xp / se.t) end
  return C.GRIS .. L"Te faltan " .. C.FIN .. Miles(falta) .. " XP" .. C.GRIS .. L" para el nivel " .. (nv + 1) .. " · " .. C.FIN ..
    (eta and ("~" .. Duracion(eta) .. C.GRIS .. L" al ritmo de esta sesión" .. C.FIN) or (C.GRIS .. L"tiempo N/D (pocos datos de esta sesión)" .. C.FIN))
end
GL._hoyUI=function() return ui end   -- pruebas (rc2)
GL._hoy={Sumar=Sumar,Dias=Dias,Mio=Mio,RitmoPropio=RitmoPropio,Limpiar=Limpiar,FechaValida=FechaValida,LeerXP=LeerXP,LeerOro=LeerOro,MirarPaso=MirarPaso}

-- rc2: textos nuevos del bloque Cuenta (Q24–Q27)
if GL.AnadirIngles then GL.AnadirIngles({
  ["Personaje: todos"] = "Character: all", ["Personaje"] = "Character", ["todos"] = "all",
  ["Filtrar por personaje"] = "Filter by character",
  ["Clic: el siguiente personaje con datos en este periodo; al final, todos. Solo cambia lo que ves: no borra ni mezcla estadísticas."] =
    "Click: the next character with data in this period; at the end, all. It only changes what you see: it does not delete or merge statistics.",
  ["Nivel máximo: sin estimación de subida."] = "Maximum level: no level-up estimate.",
  [" para el nivel "] = " to level ", [" al ritmo de esta sesión"] = " at this session's pace",
  ["tiempo N/D (pocos datos de esta sesión)"] = "time N/A (not enough data this session)",
  ["Plegar o desplegar"] = "Collapse or expand",
  ["Oculta o muestra el gráfico. Las cifras de arriba siguen a la vista. Se recuerda."] = "Hides or shows the chart. The figures above stay visible. It is remembered.",
  ["Oro neto: esta sesión "] = "Net gold: this session ", ["Oro neto por sesión"] = "Net gold per session",
  ["SECCIONES MÁS LENTAS (TIEMPO ACTIVO)"] = "SLOWEST SECTIONS (ACTIVE TIME)", ["  ·  inactivo "] = "  ·  idle ", ["Sección"] = "Section",
  ["Sesión actual"] = "Current session", ["Diferencia"] = "Difference", [" · anterior "] = " · previous ", [" · diferencia "] = " · difference ",
}) end
