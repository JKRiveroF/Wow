-- Integración funcional E-F02. No crea UI, no escribe SavedVariables, no hace HTTP.
-- GL.EquipoUtil es la autoridad de lectura; Valoracion60 es la única puntuación nueva.
-- El comparador anterior se conserva exclusivamente como candidato orientativo pre-banda.
-- Alpha 20 (A191-001/009): el proveedor declara Disponible(); con una build no acreditada se aparta y el selector
-- usa el siguiente (Pre-banda: el comparador de R60). La build exigida no cambia: no se declara compatibilidad
-- desconocida. (A191-008): cada objetivo indica si sus restricciones están comprobadas o no.
local M={VERSION=1}
local function txt(s)return type(s)=='string' and s~='' end
local function id(n)return type(n)=='number' and n>0 and n<2147483648 and n%1==0 end
local function safe(f,...)if type(f)~='function' then return nil end;local ok,a,b=pcall(f,...);if ok then if type(issecretvalue)=='function' and (issecretvalue(a) or issecretvalue(b)) then return nil end;return a,b end end
local function result(estado,motivo,elementos,nota)
 elementos=elementos or {};return {estado=estado,motivo=motivo,elementos=elementos,total=#elementos,nota=nota}
end
local function copy(t) local r={};for k,v in pairs(t or {})do r[k]=v end;return r end
local function snapshot(t,seen) if type(t)~='table' then return t end;seen=seen or {};if seen[t] then return seen[t] end;local r={};seen[t]=r;for k,v in pairs(t)do r[k]=snapshot(v,seen)end;return r end
local function currentBuild(api)
 local version,build=safe(api.GetBuildInfo)
 if version~='1.60.1' or not tonumber(build) or not id(tonumber(build)) then return nil end
 return version..'.'..tostring(tonumber(build))
end
local function profile(GL,api,ctx,coordinator)
 if type(ctx)~='table' then return nil,'contexto' end
 local modo=coordinator.Modo(ctx);if not modo then return nil,'modalidad' end
 local _,cl=safe(api.UnitClass,'player');local fac=safe(api.UnitFactionGroup,'player');local nivel=safe(api.UnitLevel,'player')
 -- 10.1.0 planificación: el nivel real (1..60) sigue siendo el del cliente; solo cambia el tope con que se filtran objetivos.
 local plan=ctx.planificacion==true
 if not txt(cl) or cl~=ctx.clase or (fac~='Alliance' and fac~='Horde') or fac~=ctx.faccion or nivel~=ctx.nivel or type(nivel)~='number' or (not plan and nivel~=60) or (plan and (nivel<1 or nivel>60 or nivel%1~=0)) then return nil,'personaje' end
 if not txt(ctx.especializacion) then return nil,'especializacion' end
 local datos=GL.N60.EQUIPO60;local c=datos and datos[cl]
 if type(c)~='table' or type(c[ctx.especializacion])~='table' then return nil,'especializacion' end
 return modo
end
local function loc(ctx,es,en) return ctx.idioma=='enUS' and en or es end
function M.Nuevo(GL,api,autoridad)
 if type(GL)~='table' or type(GL.N60)~='table' or type(api)~='table' then return nil,'dependencias' end
 local mods=GL.N60.MotoresEquipo
 if type(mods)~='table' then return nil,'modulos' end
 local names={'Elegibilidad60','AdaptadorEquipo60','Valoracion60','Conjuntos60','Efectos60','ContextoLimites60','ObtencionEquipo60','CoberturaEfectos60','ProveedorEvidencias60','NombreEquipo60','CoordinadorEquipo60','IndiceInvestigacion60','CatalogoAcreditado60'}
 for _,k in ipairs(names) do if type(mods[k])~='table' then return nil,k end end
 local K=mods.CoordinadorEquipo60;local index=mods.IndiceInvestigacion60
 local blocked=mods.CatalogoAcreditado60.BloqueoPrebanda
 autoridad=autoridad or mods.CatalogoAcreditado60
 if type(autoridad)~='table' or autoridad.version~=1 or type(autoridad.porBuild)~='table' then return nil,'autoridad' end
 local P, current, d, bdata=nil,nil,nil,nil
 local I={}
 local function dependencias()
  local b=currentBuild(api);if not b then return nil end
  if d and current==b then return d,bdata end
  local a=autoridad.porBuild[b];if type(a)~='table' then a={} end
  local sellos={};for i,v in pairs(index)do if v.grupo=='no_equipable' then sellos[i]=true end end
  local adapt=mods.AdaptadorEquipo60.Nuevo(GL.EquipoUtil,api,mods.Elegibilidad60,a.restricciones or {},sellos,b)
  current,bdata=b,a
  d={build=b,A=adapt,E=mods.Elegibilidad60,C=mods.Conjuntos60,V=mods.Valoracion60,L=mods.ContextoLimites60,O=mods.ObtencionEquipo60,F=mods.CoberturaEfectos60,X=mods.Efectos60,membresia=a.membresia or {},reglas=a.conjuntos or {}}
  return d,a
 end
 function I.Investigar(i)
  local dep=dependencias();if not dep then return {estado='pendiente',motivo='build',aptoRanking=false,aptoAlta=false}end
  -- Index is initialised only on explicit query; it never scores.
  if not P then P=mods.ProveedorEvidencias60.Nuevo(index,true) end
  if not P then return {estado='pendiente',motivo='indice',aptoRanking=false,aptoAlta=false} end
  local t=copy(dep);t.P=P;return K.Investigar(t,i)
 end
 function I.Nombre(i,locale)
  local v=index[i];local doc=v and {id=i,nombre_en=v.nombre,fuente=v.fuente_cambio}
  return mods.NombreEquipo60.Resolver(i,locale,{GetLocale=api.GetLocale,InfoObjeto=GL.EquipoUtil and GL.EquipoUtil.InfoObjeto},doc)
 end
 -- Informational fallback only: exact build + ID + documented complete static variant.
 -- It cannot feed the ranker or override an observed client value.
 function I.Lectura(i)
  local dep,a=dependencias();if not dep or not id(i) then return {estado='pendiente',motivo='contexto'} end
  local x=dep.A.Leer(i);if x.estado=='ok' then return x end
  local s=a.respaldo and a.respaldo[i]
  if type(s)=='table' and s.id==i and s.build==dep.build and s.confirmada==true and txt(s.fuente) and txt(s.nombre) then
   if x.datos then x.respaldo=snapshot(s);x.aptoRanking=false;return x end
   return {estado='provisional',motivo='respaldo_estatico',datos=snapshot(s),aptoRanking=false}
  end
  return x
 end
 local function legacy(ctx)
  local cmp=GL.N60.Comparador
  local s=cmp and safe(cmp.Resumen)
  if type(s)~='table' or s.estado~='ok' or type(s.lista)~='table' then return result('pendiente','comparador') end
  local rows,seen={},{}
  for _,x in ipairs(s.lista) do
   if type(x)=='table' and id(x.id) and not seen[x.id] and not blocked(index,x.id) and type(x.r)=='table' and x.r.estado=='mejora' then
    seen[x.id]=true
    rows[#rows+1]={id=x.id,ranura=x.familia,estado='provisional',detalle=loc(ctx,'Candidato anterior orientativo; obtención y mejora no certificadas.','Legacy provisional candidate; acquisition and improvement unverified.')}
   end
  end
  if #rows==0 then return result('pendiente','sin_candidato_acreditado') end
  return result('ok','provisional',rows,loc(ctx,'Candidatos anteriores provisionales; obtención y mejora sin certificar. No es BiS.','Legacy provisional candidates; acquisition and improvement unverified. Not BiS.'))
 end
 -- EF02: objetivos documentales, NO ranking, NO pesos y NO acceso certificado.
 -- Se consulta el mismo adaptador que en la ruta acreditada. No se repiten sus lecturas
 -- ni se usa ilvl para escoger una mejora. Solo se acepta un enlace de objeto completo
 -- devuelto por el cliente, con nombre coherente, ranura, armadura, nivel y stats observados.
 local tipos={cabeza={INVTYPE_HEAD=true},hombros={INVTYPE_SHOULDER=true},pecho={INVTYPE_CHEST=true,INVTYPE_ROBE=true},munecas={INVTYPE_WRIST=true},manos={INVTYPE_HAND=true},cintura={INVTYPE_WAIST=true},piernas={INVTYPE_LEGS=true},pies={INVTYPE_FEET=true}}
 -- EXP-MOTOR-01 (experimental, no integrado en Beta 2): contrato ampliado SOLO para JcE banda.
 -- Botín directo de banda (tipo='botin_directo') exige grupo 'banda' en el índice; nunca se etiqueta como Tier.
 -- Ranuras no armadura: clase/subclase declaradas en el catálogo y comprobadas contra el cliente.
 -- Armas, escudos y reliquias solo si la clase tiene la subclase en subclasesPermitidas (dato acreditado).
 local LIMITE_PVE,LIMITE_DIRECTO=12,8
 local extra={
  cuello={t={INVTYPE_NECK=true},clase=4,sub={[0]=true}},espalda={t={INVTYPE_CLOAK=true},clase=4,sub={[1]=true}},
  anillo={t={INVTYPE_FINGER=true},clase=4,sub={[0]=true}},abalorio={t={INVTYPE_TRINKET=true},clase=4,sub={[0]=true}},
  sostener={t={INVTYPE_HOLDABLE=true},clase=4,sub={[0]=true}},escudo={t={INVTYPE_SHIELD=true},clase=4,sub={[6]=true},perm=true},
  reliquia={t={INVTYPE_RELIC=true},clase=4,sub={[7]=true,[8]=true,[9]=true},perm=true},
  dos_manos={t={INVTYPE_2HWEAPON=true},clase=2,perm=true},una_mano={t={INVTYPE_WEAPON=true},clase=2,perm=true},
  mano_principal={t={INVTYPE_WEAPONMAINHAND=true},clase=2,perm=true},mano_secundaria={t={INVTYPE_WEAPONOFFHAND=true},clase=2,perm=true,dual=true},
  distancia={t={INVTYPE_RANGED=true,INVTYPE_RANGEDRIGHT=true,INVTYPE_THROWN=true},clase=2,perm=true}}
 local function encaja(c,d,ctx,dep)
  if tipos[c.ranura] then return d.claseObjeto==4 and d.subclase==c.armadura and tipos[c.ranura][d.tipoRanura]==true end
  local r=c.tipo=='botin_directo' and extra[c.ranura];if not r then return false end
  if not r.t[d.tipoRanura] or d.claseObjeto~=r.clase or c.claseObjeto~=d.claseObjeto or c.subclase~=d.subclase then return false end
  if r.sub and not r.sub[d.subclase] then return false end
  if r.perm then local pm=mods.CatalogoAcreditado60.subclasesPermitidas;pm=type(pm)=='table' and pm[ctx.clase];if type(pm)~='table' or pm[d.claseObjeto..':'..d.subclase]~=true then return false end end
  if r.dual then local p=dep.A.Perfil(ctx.especializacion);if p.estado~='ok' or p.datos.dual~=true then return false end end
  return true
 end
 local function objetivos(ctx,dep,modo)
  local cat=mods.CatalogoAcreditado60.provisionales
  local list=type(cat)=='table' and cat[modo] and cat[modo][ctx.clase]
  if type(list)~='table' then return result('pendiente','evidencia_insuficiente') end
  local rows,seen={},{};local locale=safe(api.GetLocale)
  local english=locale=='enUS' or locale=='enGB'
  if locale~='esES' and locale~='esMX' and not english then return result('pendiente','idioma_cliente') end
  -- EXP-01-H2: cada ID se lee como máximo una vez por consulta, aunque se rechace o no esté en caché.
  local leidos,directos,leidoId=0,0,{}
  -- Planificación de nivel 60: se filtra y se evalúa el uso con nivel 60 en una COPIA local del perfil.
  -- El nivel real no se toca y cada fila dice si ya se puede equipar (equipableAhora).
  local plan=ctx.planificacion==true
  local tope=plan and 60 or ctx.nivel
  local faltan,faltanRanuras=0,{}   -- objetos sin datos en la caché del cliente (la lista puede estar incompleta)
  for _,c in ipairs(list)do
   local g=index[c.id] and index[c.id].grupo
   local directo=c.tipo=='botin_directo'
   local tier=c.tipo==nil or c.tipo=='tier'
   local scope=(modo=='pve' and ((tier and (g=='tier_canje_banda' or g=='tier_canje_pendiente')) or (directo and g=='banda' and txt(c.origen)))) or (tier and modo=='pvp' and g=='pvp' and c.faccion==ctx.faccion) or (tier and modo=='pre_raid' and not blocked(index,c.id) and (not g or g=='equipo_origen_pendiente'))
   if scope and not seen[c.id] and not leidoId[c.id] and (not c.esp or c.esp[ctx.especializacion]) and (c.faccion=='' or c.faccion==ctx.faccion) and (modo~='pve' or (leidos<LIMITE_PVE and (not directo or directos<LIMITE_DIRECTO))) then
    leidos=leidos+1;leidoId[c.id]=true;if directo then directos=directos+1 end
    local x=dep.A.Leer(c.id);local d=x.datos
    if x.estado=='pendiente' and (x.motivo=='info' or x.motivo=='metadatos' or x.motivo=='estadisticas') then faltan=faltan+1;faltanRanuras[c.ranura]=true end
    -- Discrepancias de restricciones acreditadas, estadísticas ausentes o tipo desconocido
    -- no se degradan a provisional: permanecen pendientes.
    if (x.estado=='ok' or (x.estado=='pendiente' and x.motivo=='restricciones')) and type(d)=='table' and d.id==c.id and d.equipable==true and encaja(c,d,ctx,dep) and type(d.nivel)=='number' and d.nivel>0 and d.nivel<=tope and type(d.stats)=='table' and next(d.stats)~=nil and txt(d.enlace) and txt(d.nombre) then
     local lid,lname=d.enlace:match('|Hitem:(%d+)[^|]*|h%[(.-)%]|h')
     local compatible,uso=true,nil
     if x.estado=='ok' then
      local pf=dep.A.Perfil(ctx.especializacion).datos
      if plan and type(pf)=='table' then pf=copy(pf);pf.nivel=60 end
      local u=dep.E.Uso(d,pf);uso=u.estado;compatible=u.estado~='noaplica'
     end
     if compatible and tonumber(lid)==c.id and lname==d.nombre and (not english or d.nombre==c.nombre) then
      -- EXP-MOTOR-01: en botín directo solo cuenta como comprobado si el uso resulta elegible (p. ej. competencia de arma evaluada).
      local comprobadas=x.estado=='ok' and uso=='elegible'
      local fuente,detalle
      if modo=='pvp' then
       fuente=loc(ctx,'Provisional · JcJ','Provisional · PvP')
       detalle=loc(ctx,'Objetivo de clase, no de especialización. Rango publicado: ','Class target, not spec-specific. Reported rank: ')..c.rango..loc(ctx,'. Requisitos y mejora pendientes. Familia: ','. Requirements and upgrade unverified. Family: ')..c.origen
      elseif modo=='pve' and directo then
       fuente=loc(ctx,'Provisional · banda','Provisional · raid')
       detalle=loc(ctx,'Botín directo de banda: ','Direct raid drop: ')..c.origen..loc(ctx,'. Probabilidad, restricciones y mejora pendientes. No es BiS ni mejora confirmada.','. Drop chance, restrictions and upgrade unverified. Not BiS or a confirmed upgrade.')
      elseif modo=='pve' then
       fuente=loc(ctx,'Provisional · Tier','Provisional · Tier')
       detalle=loc(ctx,'Objetivo de conjunto para esta función: ','Set target for this role: ')..c.origen..loc(ctx,'. Canje, restricciones y bonificaciones pendientes. No es BiS ni mejora confirmada.','. Exchange, restrictions and bonuses unverified. Not BiS or a confirmed upgrade.')
      else
       fuente=loc(ctx,'Provisional · mazmorra','Provisional · dungeon')
       detalle=loc(ctx,'Objetivo de clase; fuente histórica R60: ','Class target; historical R60 source: ')..c.origen..loc(ctx,'. Acceso y mejora sin certificar.','. Access and upgrade unverified.')
      end
      if not comprobadas then detalle=detalle..loc(ctx,' Restricciones (facción, reputación, clase) sin comprobar en Forever.',' Restrictions (faction, reputation, class) not checked in Forever.') end
      seen[c.id]=true;rows[#rows+1]={id=c.id,nombre=d.nombre,ranura=c.ranura,estado='provisional',fuente=fuente,detalle=detalle,restricciones=comprobadas and 'comprobadas' or 'sin_comprobar'}
      -- El enlace ya se comprobó contra el ID y el nombre del cliente.
      if d.calidad then
       rows[#rows].enlaceCliente=d.enlace
       rows[#rows].calidad=d.calidad
       rows[#rows].ilvl=d.ilvl
      end
      if plan then rows[#rows].nivelRequerido=d.nivel;rows[#rows].equipableAhora=d.nivel<=ctx.nivel end
     end
    end
   end
  end
  if #rows==0 then local r=result('pendiente','evidencia_insuficiente');r.faltan=faltan;r.faltanRanuras=faltanRanuras;return r end
  local nota=loc(ctx,'Provisional: objetivos de obtención, sin orden de mejora. Requisitos pendientes. No es BiS.','Provisional: acquisition targets, not ranked upgrades. Requirements unverified. Not BiS.')
  local r=result('ok','objetivos_provisionales',rows,nota);r.faltan=faltan;r.faltanRanuras=faltanRanuras
  return r
 end
 local function obtener(ctx)
  local modo,why=profile(GL,api,ctx,K)
  if not modo then return result(why=='especializacion' and 'especializacion' or 'pendiente',why) end
  local dep,a=dependencias();if not dep then return result('pendiente','build') end
  -- Planificación: sin ruta acreditada ni comparador anterior (ambos comparan con el equipo puesto);
  -- solo objetivos documentales del catálogo, para que el equipo actual siga siendo independiente.
  if ctx.planificacion==true then return objetivos(ctx,dep,modo) end
  -- The sole authority may provide explicitly scoped candidates and a *current* context resolver.
  -- No static historical weights or stale talent/buff signatures are used as current evidence.
  local clase=type(a.perfiles)=='table' and a.perfiles[ctx.clase]
  local p=type(clase)=='table' and clase[ctx.especializacion]
  local lista=type(p)=='table' and p[modo]
  local rows,seen={},{}
  if type(lista)=='table' and type(a.ResolverContexto)=='function' then
   for _,c in ipairs(lista)do
    if type(c)=='table' and id(c.id) and c.modo==modo and c.confirmada==true and c.build==dep.build and txt(c.fuente) and not seen[c.id] and (modo~='pre_raid' or not blocked(index,c.id,true)) then
     local req=safe(a.ResolverContexto,c,ctx,dep.A)
     if type(req)=='table' and req.id==c.id and type(req.origen)=='table' and req.origen.id==c.id and req.origen.modalidadAcreditada==modo then
      local v=K.Evaluar(dep,ctx,req)
      if v.estado=='teorico' and v.modalidad==modo and type(v.valoracion)=='table' and type(v.valoracion.diferencia)=='number' and v.valoracion.diferencia>0 then
       seen[c.id]=true;rows[#rows+1]={id=c.id,ranura=req.ranura,estado='verificada_teorica',fuente=c.fuente,detalle=loc(ctx,'Mejora teórica acreditada para este contexto. No es BiS definitivo.','Evidence-backed theoretical improvement for this context. Not definitive BiS.'),_delta=v.valoracion.diferencia}
      end
     end
    end
   end
  end
  if #rows>0 then
   table.sort(rows,function(x,y)if x._delta==y._delta then return x.id<y.id end;return x._delta>y._delta end)
   for _,r in ipairs(rows)do r._delta=nil end
   return result('ok','teorico_acreditado',rows,loc(ctx,'Mejoras teóricas de un catálogo parcial. No certificadas en juego.','Theoretical improvements from a partial catalogue. Not certified in-game.'))
  end
  if modo=='pre_raid' then local prev=legacy(ctx);if prev.estado=='ok' then return prev end end
  return objetivos(ctx,dep,modo)
 end
 -- Disponible: solo comprobaciones baratas (build acreditada). Lo que dependa de datos de objeto se decide en Obtener.
 function I.Disponible()
  if not currentBuild(api) then return false,'build' end
  return true
 end
 function I.Obtener(ctx)
  local ok,res=pcall(obtener,ctx)
  if not ok or type(res)~='table' then return result('pendiente','error_motor') end
  return res
 end
 return I
end
local keys={{'equipo1010.prebanda','pve','prebanda'},{'equipo1010.bis','pve','bis'},{'equipo1010.pvp','pvp',nil}}
function M.Vincular(GL,I)
 local R=GL and GL.EquipoRecomendaciones
 if type(R)~='table' or R.VERSION~=1 or type(R.Registrar)~='function' or type(I)~='table' or type(I.Obtener)~='function' then return false,'contrato' end
 local installed={}
 for _,k in ipairs(keys)do
  local ok,aceptado=pcall(R.Registrar,k[1],{modalidad=k[2],fase=k[3],prioridad=10,verificado=false,planifica=true,nombre='Motor de equipo 10.2.0-alpha1',origen='MotorEquipo60',Disponible=I.Disponible and function(ctx)return I.Disponible(ctx)end or nil,Obtener=function(ctx)return I.Obtener(ctx)end})
  if not ok or not aceptado then
   if type(R.Quitar)=='function' then for _,key in ipairs(installed)do pcall(R.Quitar,key)end end
   return false,'registro'
  end
  installed[#installed+1]=k[1]
 end
 return true
end
local addon,GL=...
if type(GL)=='table' and type(GL.N60)=='table' then
 local api={GetBuildInfo=GetBuildInfo,UnitClass=UnitClass,UnitLevel=UnitLevel,UnitFactionGroup=UnitFactionGroup,CanDualWield=CanDualWield,GetInventoryItemLink=GetInventoryItemLink,GetInventoryItemID=GetInventoryItemID,GetLocale=GetLocale}
 local I=M.Nuevo(GL,api)
 GL.N60.MotorEquipo=I;GL.N60.MotoresEquipo.MotorEquipo60=M
 if I then
  local function conectar()return M.Vincular(GL,I)end
  if not conectar() and type(CreateFrame)=='function' then
   local ev=CreateFrame('Frame');ev:RegisterEvent('ADDON_LOADED')
   ev:SetScript('OnEvent',function(self,_,name)if name==addon then self:UnregisterEvent('ADDON_LOADED');conectar()end end)
  end
 end
end
return M
