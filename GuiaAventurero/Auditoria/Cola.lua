local addon, GL = ...
-- Se crea exclusivamente al activar la auditoría. Una consulta de objeto por turno.
function GL.CrearColaAuditoria(actualizar)
  if not GL.N60 or not GL.N60.MotoresEquipo then return nil end
  local indice=GL.N60.MotoresEquipo.IndiceInvestigacion60
  if type(indice)~="table" then return nil end
  local ids={}
  for id in pairs(indice) do ids[#ids+1]=id end
  table.sort(ids)
  local v,build,_,interfaz=GetBuildInfo()
  if #ids~=678 or v~="1.60.1" or interfaz~=16001 or not tostring(build):match("^%d+$") then return nil end
  local idioma=GetLocale()
  local key=v.."/"..build.."/"..idioma
  local db=GuiaAventureroAuditoria or {esquema=1,lotes={}}
  if type(db)~="table" or db.esquema~=1 or type(db.lotes)~="table" then return nil end
  local lote=db.lotes[key] or {version=v,build=tostring(build),interfaz=interfaz,idioma=idioma,
      datos={},segundos=0,consultas=0,eventos=0,ms=0,maxMs=0,sesiones=0}
  if type(lote)~="table" or type(lote.datos)~="table" then return nil end
  db.lotes[key]=lote
  db.ultimo=key
  GuiaAventureroAuditoria=db
  local lector=GL.CrearLecturaAuditoria()
  local frame=CreateFrame("Frame")
  local M={lote=lote}
  local actual,proxima,refresco,despertar
  local function tiempo()
    if type(debugprofilestop)=="function" then return debugprofilestop() end
  end
  local function memoria()
    -- Valor de la última muestra disponible. Se evita forzar un barrido de todos los addons.
    local f=C_AddOns and C_AddOns.GetAddOnMemoryUsage or GetAddOnMemoryUsage
    if f then
      local ok,n=pcall(f,addon)
      if ok and type(n)=="number" and n>0 then lote.guiaKiB=n end
    end
  end
  local function anotar(r,motivo)
    local lista=r.errores
    if #lista>=20 then table.remove(lista,1) end
    lista[#lista+1]={tipo=motivo,intento=r.intentos,hora=r.hora}
  end
  local function avisar()
    if actualizar then actualizar() end
  end
  function M.Pausar()
    frame:SetScript("OnUpdate",nil)
    frame:SetScript("OnEvent",nil)
    frame:UnregisterAllEvents()
    M.activa=false
    M.combate=false
    actual=nil
    avisar()
  end
  local function evento(_,nombre,id,exito)
    -- Nunca consultar ni repintar desde estos eventos. Una señal por espera y por ID.
    local r=lote.datos[id]
    if not r or r.estado~="pendiente" or not r.espera or r.senal~=nil then return end
    r.senal=exito==true
    lote.eventos=lote.eventos+1
    if exito==true then
      r.espera=lote.segundos
      despertar=0
    elseif exito==false then anotar(r,nombre) end
  end
  local function elegir()
    local espera
    for _=1,#ids do
      lote.posicion=(lote.posicion or 0)%#ids+1
      local id=ids[lote.posicion]
      local r=lote.datos[id]
      if not r then
        r={id=id,observado={},estado="pendiente",errores={},intentos=0,ronda=0,consultas=0}
        lote.datos[id]=r
      end
      if r.estado=="pendiente" then
        if not r.espera or lote.segundos>=r.espera then
          r.espera,r.senal=nil,nil
          return r
        end
        espera=math.min(espera or r.espera,r.espera)
      end
    end
    if espera then despertar=espera else M.Pausar() end
  end
  local function terminar(r)
    lector.analizar(r,indice[r.id],idioma)
    r.fase=nil
    local incompleta=#r.faltan>0
    if not incompleta then r.estado="completo"
    elseif r.ronda>=(r.observado.enlace and 2 or 4) then
      r.estado=r.observado.enlace and "parcial" or "no_disponible"
    else
      r.espera=lote.segundos+({3,12,30})[r.ronda]
    end
    actual=nil
  end
  local function extras(r)
    if not r.usoConsultado and ((C_Item and C_Item.GetItemSpell) or GetItemSpell) and lector.usoEnTexto(r) then
      r.usoConsultado=true
      r.fase="uso"
    -- Muestra acotada para contrastar fichas accesibles y existencias informadas.
    elseif not r.contado and (lote.muestra or 0)<20 and ((C_Item and C_Item.GetItemCount) or GetItemCount) then
      lote.muestra=(lote.muestra or 0)+1
      r.contado=true
      r.fase="contar"
    else terminar(r) end
  end
  local function procesar()
    if not actual then actual=elegir() end
    local r=actual
    if not r then return end
    if not r.fase then
      r.intentos=r.intentos+1
      r.ronda=r.ronda+1
      r.fase=not r.infoLeida and "info" or not r.statsLeidas and "stats" or "tooltip"
    end
    local fase=r.fase
    lote.consultas=lote.consultas+1
    r.consultas=r.consultas+1
    r.hora=(GetServerTime or time)()
    local ok,motivo=pcall(lector[fase],r)
    if not ok then motivo="error_"..fase end
    if motivo then anotar(r,motivo) end
    if fase=="info" and motivo then
      if motivo=="cache" and C_Item and C_Item.RequestLoadItemDataByID and not r.solicitado then
        r.fase="solicitar"
      else terminar(r) end
    elseif fase=="solicitar" then
      r.solicitado=true
      terminar(r)
    elseif fase=="info" and not r.statsLeidas then r.fase="stats"
    elseif (fase=="info" or fase=="stats") and not r.textoLeido then r.fase="tooltip"
    else extras(r) end
  end
  local function tick(_,dt)
    local combate=(InCombatLockdown and InCombatLockdown()) or (UnitAffectingCombat and UnitAffectingCombat("player")) or false
    if combate~=M.combate then M.combate=combate; avisar() end
    if combate then return end
    lote.segundos=lote.segundos+dt
    if lote.segundos<proxima or lote.segundos<despertar then return end
    proxima=lote.segundos+(lote.intensivo and 0.21 or 1.01)
    local inicio=tiempo()
    local ok=pcall(procesar)
    if not ok then
      lote.error="procesamiento"
      M.Pausar()
      return
    end
    if M.activa and lote.segundos>=refresco then
      refresco=lote.segundos+3
      memoria()
      avisar()
    end
    local fin=tiempo()
    if inicio and fin and fin>=inicio then
      lote.ms=lote.ms+(fin-inicio)
      lote.maxMs=math.max(lote.maxMs,fin-inicio)
      lote.perfilado=true
    end
  end
  function M.Iniciar(intensivo,reintentar)
    if M.activa then return end
    if reintentar then
      for _,r in pairs(lote.datos) do
        if r.estado=="parcial" or r.estado=="no_disponible" then
          r.estado,r.ronda,r.solicitado,r.espera="pendiente",0,nil,nil
        end
      end
    end
    lote.sesiones=lote.sesiones+1
    lote.intensivo=intensivo==true
    lote.error=nil
    M.activa=true
    despertar,refresco=0,0
    proxima=lote.segundos+(lote.intensivo and 0.21 or 1.01)
    frame:SetScript("OnEvent",evento)
    for _,e in ipairs({"GET_ITEM_INFO_RECEIVED","ITEM_DATA_LOAD_RESULT"}) do
      pcall(frame.RegisterEvent,frame,e)
    end
    frame:SetScript("OnUpdate",tick)
    avisar()
  end
  return M
end
