-- E-R47. Gate experimental; never adds stats, scores, auras or proc estimates.
local M={}
local function txt(s)return type(s)=='string' and s~='' end
local function num(n)return type(n)=='number' and n==n and n>-math.huge and n<math.huge end
local function pending(m,s,f)return {estado='pendiente',motivo=m,ranura=s,efecto=f} end
local keys={'build','nivel','nivelObjetivo','tipoObjetivo','clase','especializacion','modo','configArmas','tipoAtaque','posicion','firmaTalentos','firmaRacial','firmaBuffs','firmaObjetivo','firmaBase'}
local optional={'criatura','zona','faseDia'}
local function same(a,b,ks)
 if type(a)~='table' or type(b)~='table' then return false end
 for _,k in ipairs(ks)do if a[k]~=b[k] then return false end end
 return true
end
local function context(c,l,p,modo,build)
 if type(c)~='table' or type(p)~='table' or not txt(build) or c.build~=build or c.clase~=p.clase or c.especializacion~=p.especializacion or c.faccion~=p.faccion or c.nivel~=p.nivel or c.modo~=modo or c.modalidad~=modo or not same(c,l,keys) or not same(c,l,optional) or c.faccion~=l.faccion then return false end
 for _,k in ipairs(keys)do if k=='nivel' or k=='nivelObjetivo' then if not num(c[k]) or c[k]<1 or c[k]%1~=0 then return false end elseif not txt(c[k]) then return false end end
 for _,k in ipairs(optional)do if c[k]~=nil and not txt(c[k]) then return false end end
 return true
end
local function sameStats(a,b)
 if type(a)~='table' or type(b)~='table' or next(a)==nil then return false end
 for k,v in pairs(a)do if not txt(k) or not num(v) or b[k]~=v then return false end end
 for k in pairs(b)do if a[k]==nil then return false end end
 return true
end
local function dense(a)
 if type(a)~='table' then return false end
 local n=0;for k in pairs(a)do if type(k)~='number' or k%1~=0 or k<1 or k>#a then return false end;n=n+1 end
 return n==#a
end
-- Cada umbral activo debe justificarse una sola vez en la revisión de la
-- configuración. El modelo no agrega sus magnitudes a las ya leídas por API.
local function conjuntos(E,activos,revision,c,build)
 if not dense(revision) then return pending('revision_conjuntos') end
 local vistos={}
 for _,v in ipairs(revision) do
  if type(v)~='table' or not txt(v.id) or not txt(v.conjunto) or not txt(v.fuente)
     or type(v.incluidoAPI)~='boolean' or v.solapamientoConfirmado~=true then
   return pending('evidencia_conjunto')
  end
  local k=v.conjunto..'\001'..v.id
  local a=activos[k]
  if vistos[k] or not a or a.umbral~=v.umbral or type(a.regla)~='table' or a.regla.id~=v.id then
   return pending('umbral_conjunto',nil,v.id)
  end
  vistos[k]=true
  local q=E.Estado(a.regla,c,build)
  if q.estado=='inactivo' then
   if v.incluidoAPI then return pending('conjunto_inactivo_en_api',nil,v.id) end
  elseif q.estado~='condicion_cumplida' or a.regla.tipo~='estatico' or not v.incluidoAPI then
   return pending('interacciones_conjunto',nil,v.id)
  end
 end
 for k,a in pairs(activos) do if not vistos[k] then return pending('umbral_sin_revisar',nil,a.id) end end
end
local function config(E,items,ev,c,build,activos)
 if type(items)~='table' or type(ev)~='table' or ev.revisionCompleta~=true or ev.solapamientoConfirmado~=true or not txt(ev.fuente) or not same(ev.contexto,c,keys) or not same(ev.contexto,c,optional) or ev.contexto.faccion~=c.faccion or ev.contexto.modalidad~=c.modalidad or type(ev.piezas)~='table' then return pending('revision_efectos') end
 for s in pairs(ev.piezas)do if items[s]==nil then return pending('ranura_evidencia_extra',s) end end
 if type(activos)~='table' then return pending('revision_conjuntos') end
 if next(activos) or ev.conjuntos~=nil then
  local bloqueo=conjuntos(E,activos,ev.conjuntos,c,build)
  if bloqueo then return bloqueo end
 end
 local r={estado='validado_estructural',piezas=0,estaticosIncluidos=0,inactivos=0}
 for s,i in pairs(items)do
  local v=ev.piezas[s]
  if type(s)~='number' or s%1~=0 or s<1 or s>19 or type(i)~='table' or type(i.id)~='number' or i.id%1~=0 or i.id<=0 or not txt(i.enlace) or type(v)~='table' or v.id~=i.id or v.enlace~=i.enlace or v.build~=build or v.completa~=true or not txt(v.fuente) or not sameStats(i.stats,v.statsAPI) or not dense(v.efectos) then return pending('identidad_cobertura_efectos',s) end
  r.piezas=r.piezas+1;local seen={}
  for _,e in ipairs(v.efectos)do
   if type(e)~='table' or not txt(e.id) or seen[e.id] or type(e.incluidoAPI)~='boolean' or not txt(e.fuenteCobertura) or type(e.regla)~='table' or e.regla.id~=e.id then return pending('evidencia_efecto',s) end
   seen[e.id]=true
   local q=E.Estado(e.regla,c,build)
   if type(q)~='table' then return pending('motor_efecto',s,e.id) end
   if q.estado=='inactivo' then
    if e.incluidoAPI then return pending('efecto_inactivo_en_api',s,e.id) end
    r.inactivos=r.inactivos+1
   elseif q.estado=='condicion_cumplida' then
    if e.regla.tipo~='estatico' then return pending('efecto_dinamico_sin_valor',s,e.id) end
    if not e.incluidoAPI then return pending('efecto_estatico_no_incluido',s,e.id) end
    r.estaticosIncluidos=r.estaticosIncluidos+1
   else return pending('efecto_'..tostring(q.motivo or 'desconocido'),s,e.id) end
  end
 end
 return r
end
function M.Validar(E,antes,despues,p,modo,build,c,l,e,cambios)
 if type(E)~='table' or type(E.Estado)~='function' then return pending('motor_efectos') end
 if not context(c,l,p,modo,build) then return pending('contexto_efectos') end
 if type(e)~='table' then return pending('evidencia_efectos') end
 if type(cambios)~='table' or cambios.estado~='umbrales' then return pending('revision_conjuntos') end
 local a=config(E,antes,e.antes,c,build,cambios.activosAntes);if a.estado~='validado_estructural' then a.configuracion='antes';return a end
 local b=config(E,despues,e.despues,c,build,cambios.activosDespues);if b.estado~='validado_estructural' then b.configuracion='despues';return b end
 return {estado='validado_estructural',antes=a,despues=b,estadisticasAnadidas=0}
end
-- Cierre 10.1.0: registro al cargar el TOC; conserva el retorno para pruebas puras.
local _, GL = ...
if type(GL)=="table" and type(GL.N60)=="table" then
 GL.N60.MotoresEquipo=GL.N60.MotoresEquipo or {}
 GL.N60.MotoresEquipo.CoberturaEfectos60=M
end
return M
