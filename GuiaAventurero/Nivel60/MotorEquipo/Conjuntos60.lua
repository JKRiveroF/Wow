-- Recuento por conjunto y pieza lógica, con reglas de la build evaluada.
local M={}
local function txt(x)return type(x)=='string' and x~='' and not x:find('\001',1,true) end
local function dense(a)
 if type(a)~='table' then return false end
 local n=0;for k in pairs(a) do if type(k)~='number' or k%1~=0 or k<1 or k>#a then return false end;n=n+1 end
 return n==#a
end
local function num(x)return type(x)=='number' and x==x and x>-math.huge and x<math.huge end
local function fail(m)return {estado='pendiente',motivo=m}end
local function validId(x)return num(x) and x>0 and x%1==0 and x<2147483648 end
local function validRule(r,build)return type(r)=='table' and r.confirmada==true and r.build==build and txt(r.fuente) end
-- Catálogo de reglas acreditadas, NO matriz de investigación. Una pertenencia false
-- significa ausencia de conjunto acreditada; nil significa desconocido.
local function scan(piezas,build,membresia,reglas)
 if type(piezas)~='table' then return nil,'configuracion' end
 local counts,seen,active={},{},{}
 for slot,i in pairs(piezas) do
  if not validId(slot) or slot>19 or type(i)~='table' or not validId(i.id) or not txt(i.enlace) then return nil,'pieza' end
  local m=membresia[i.id]
  if not validRule(m,build) or m.id~=i.id or m.enlace~=i.enlace then return nil,'membresia' end
  if m.conjunto~=false then
   if not txt(m.conjunto) or not txt(m.piezaLogica) then return nil,'membresia' end
   local k=m.conjunto..'\001'..m.piezaLogica
   if seen[k] then return nil,'pieza_logica_duplicada' end;seen[k]=true
   counts[m.conjunto]=(counts[m.conjunto] or 0)+1
  end
 end
 for s,n in pairs(counts) do
  local r=reglas[s]
  if not validRule(r,build) or r.completa~=true or not validId(r.maxPiezas) or n>r.maxPiezas or not dense(r.efectos) or #r.efectos==0 then return nil,'regla_conjunto' end
  local ids={}
  for _,e in ipairs(r.efectos) do
   if type(e)~='table' or not txt(e.id) or not validId(e.umbral) or e.umbral>r.maxPiezas or ids[e.id] then return nil,'regla_efecto' end
   ids[e.id]=true
   if n>=e.umbral then active[s..'\001'..e.id]={conjunto=s,id=e.id,umbral=e.umbral,regla=e.regla} end
  end
 end
 return {counts=counts,active=active}
end
-- Se comprueban todas las piezas antes/después, incluyendo conjuntos no Tier 1.
-- La misma bonificación activa no se cuenta otra vez. No se convierte una pérdida
-- de bonificación a cero ni se presupone que una bonificación situacional sea general.
function M.Cambios(antes,despues,p,build,membresia,reglas)
 if type(p)~='table' or p.configuracionCompleta~=true or not txt(build) or type(membresia)~='table' or type(reglas)~='table' then return fail('contexto') end
 local a,ea=scan(antes,build,membresia,reglas);if not a then return fail(ea) end
 local b,eb=scan(despues,build,membresia,reglas);if not b then return fail(eb) end
 local g,l={},{}
 for k,e in pairs(a.active) do if not b.active[k] then l[#l+1]=e end end
 for k,e in pairs(b.active) do if not a.active[k] then g[#g+1]=e end end
 local function sort(x,y)if x.conjunto~=y.conjunto then return x.conjunto<y.conjunto end;return x.id<y.id end
 table.sort(g,sort);table.sort(l,sort)
 return {estado='umbrales',build=build,ganadas=g,perdidas=l,antes=a.counts,despues=b.counts,
         activosAntes=a.active,activosDespues=b.active}
end
-- Un cambio de conjunto puede mantener la misma aura. La equivalencia de dos
-- umbrales requiere un vínculo explícito, incluso si sus textos son idénticos.
-- No se deduce acumulación por el número de piezas ni se puntúa el resultado.
function M.CambiosDeAuras(c,p,modo,build,modelo)
 if type(c)~='table' or c.estado~='umbrales' or not txt(build) or c.build~=build
    or type(p)~='table' or p.configuracionCompleta~=true
    or (modo~='pvp' and modo~='pve' and modo~='pre_raid') then return fail('contexto') end
 if not validRule(modelo,build) or modelo.interaccionesConfirmadas~=true
    or type(modelo.vinculos)~='table' or modelo.modo~=modo then return fail('modelo_auras') end
 for _,k in ipairs({'clase','especializacion','faccion','escenario'}) do
  if not txt(p[k]) or p[k]~=modelo[k] then return fail('perfil_auras') end
 end
 local cuenta={}
 local function contar(activos,lado)
  if type(activos)~='table' then return false end
  for k,e in pairs(activos) do
   local v=modelo.vinculos[k]
   if type(e)~='table' or not txt(e.conjunto) or not txt(e.id) or k~=e.conjunto..'\001'..e.id
      or not validId(e.umbral) or not validRule(v,build) or v.umbral~=e.umbral
      or not validId(v.hechizo) then return false end
   local a=cuenta[v.hechizo] or {antes=0,despues=0}
   cuenta[v.hechizo]=a
   a[lado]=a[lado]+1
  end
  return true
 end
 if not contar(c.activosAntes,'antes') or not contar(c.activosDespues,'despues') then return fail('vinculo_aura') end
 local cambios=0
 for h,a in pairs(cuenta) do
  if a.antes>1 or a.despues>1 then
   local regla=type(modelo.acumulacion)=='table' and modelo.acumulacion[h]
   if not validRule(regla,build) or (regla.politica~='unica' and regla.politica~='acumulable') then
    return fail('acumulacion')
   end
   if regla.politica=='unica' then a.antes=math.min(1,a.antes);a.despues=math.min(1,a.despues) end
  end
  a.delta=a.despues-a.antes
  if a.delta~=0 then cambios=cambios+1 end
 end
 return {estado='auras_teoricas',auras=cuenta,cambios=cambios,fuente=modelo.fuente,aptoRanking=false}
end
-- Puntuación sólo de efectos cambiantes, con un modelo de interacción explícito
-- para el perfil/escenario. No sumar esto a Valoracion60 automáticamente: podría
-- duplicar stats del cliente o ignorar caps. No produce una recomendación firme.
function M.ValorarCambios(c,p,modo,build,modelo)
 if type(c)~='table' or c.estado~='umbrales' or not dense(c.ganadas) or not dense(c.perdidas) or type(p)~='table' or p.configuracionCompleta~=true or (modo~='pve' and modo~='pvp' and modo~='pre_raid') or not txt(build) then return fail('contexto') end
 if not validRule(modelo,build) or modelo.interaccionesConfirmadas~=true or modelo.clase~=p.clase or modelo.especializacion~=p.especializacion or modelo.modo~=modo or not txt(modelo.escenario) or modelo.escenario~=p.escenario or type(modelo.valores)~='table' then return fail('modelo_efectos') end
 local t=0;local seen={}
 local function add(list,sign)
  for _,e in ipairs(list) do
   if type(e)~='table' or not txt(e.conjunto) or not txt(e.id) then return false end
   local k=e.conjunto..'\001'..e.id;if seen[k] then return false end;seen[k]=true
   local v=modelo.valores[k];if not num(v) then return false end
   t=t+sign*v;if not num(t) then return false end
  end;return true
 end
 if not add(c.ganadas,1) or not add(c.perdidas,-1) then return fail('valor_efecto') end
 return {estado='teorico_efectos',diferencia=t,fuente=modelo.fuente,escenario=modelo.escenario}
end
-- Cierre 10.1.0: registro al cargar el TOC; conserva el retorno para pruebas puras.
local _, GL = ...
if type(GL)=="table" and type(GL.N60)=="table" then
 GL.N60.MotoresEquipo=GL.N60.MotoresEquipo or {}
 GL.N60.MotoresEquipo.Conjuntos60=M
end
return M
