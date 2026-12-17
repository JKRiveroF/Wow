-- E-R35, prototipo puro NO INSTALAR. Evalua una via de obtencion, nunca la
-- capacidad de equipar. Delega modalidad y rango PvP a Elegibilidad60 original.
-- La acreditacion de las fuentes y lecturas es responsabilidad del adaptador.
local M={}
local function estado(s,m) return {estado=s,motivo=m} end
local function pendiente(m) return estado('pendiente',m) end
local function texto(x) return type(x)=='string' and x~='' end
local function entero(x,min,max) return type(x)=='number' and x==x and x>=min and x<=max and x%1==0 end
local function gate(v,m)
 if v==true then return nil end
 return estado(v==false and 'noaplica' or 'pendiente',m)
end
function M.Evaluar(E,id,build,o,p,modo)
 if type(E)~='table' or type(E.Obtencion)~='function' or type(o)~='table' or type(p)~='table' or not entero(id,1,2147483647) or not texto(build) then return pendiente('contexto') end
 if o.id~=id or o.build~=build or o.alcance~='id' or o.confirmada~=true or not texto(o.fuente) then return pendiente('identidad_origen') end
 if p.build~=build or p.lecturaConfirmada~=true then return pendiente('lectura_personaje') end
 if o.via~='fabricar' and o.via~='comprar' and o.via~='mejorar_reputacion' then return pendiente('via') end
 -- Primero delegar las restricciones de la modalidad, sin fingir otros requisitos satisfechos.
 local base=E.Obtencion({confirmada=true,dependeBanda=o.dependeBanda,rangoPvP=o.rangoPvP,otrosRequisitosCumplidos=true},p,modo)
 if base.estado~='elegible' then return base end
 if o.requisitosCompletos~=true then return pendiente('requisitos_incompletos') end
 -- Requisito de reputacion de la via, no del uso. false significa ausencia acreditada.
 if o.reputacion~=false then
  local r=o.reputacion
  if type(r)~='table' or not entero(r.id,1,2147483647) or not entero(r.rango,1,8) then return pendiente('reputacion_regla') end
  local actual=type(p.reputaciones)=='table' and p.reputaciones[r.id]
  if not entero(actual,1,8) then return pendiente('reputacion_lectura') end
  if actual<r.rango then return estado('noaplica','reputacion_insuficiente') end
 end
 local z
 if o.via=='fabricar' then
  if not entero(o.profesion,1,2147483647) or not entero(o.habilidad,1,300) or not entero(o.receta,1,2147483647) then return pendiente('receta_regla') end
  local h=type(p.profesiones)=='table' and p.profesiones[o.profesion]
  if not entero(h,0,300) then return pendiente('profesion_lectura') end
  if h<o.habilidad then return estado('noaplica','profesion_insuficiente') end
  local aprendida
  if type(p.recetas)=='table' then aprendida=p.recetas[o.receta] end
  z=gate(aprendida,'receta_aprendida');if z then return z end
  -- PlanProf.Plan ya evalua materiales, reservas y herramientas. No repetirlo.
  local plan=p.planFabricacion
  if type(plan)~='table' or plan.id~=id or plan.receta~=o.receta or plan.build~=build or plan.confirmado~=true then return pendiente('plan_fabricacion') end
  z=gate(plan.listo,'plan_fabricacion');if z then return z end
 elseif o.via=='comprar' then
  z=gate(o.comerciable,'comerciable');if z then return z end
  local oferta=p.oferta
  if type(oferta)~='table' or oferta.id~=id or oferta.build~=build or oferta.confirmada~=true then return pendiente('oferta') end
  z=gate(oferta.disponible,'oferta_disponible');if z then return z end
  z=gate(oferta.precioAsumible,'precio');if z then return z end
 else
  if o.reputacion==false then return pendiente('reputacion_regla') end
  if not entero(o.idPrevio,1,2147483647) or o.idPrevio==id or not entero(o.idMejora,1,2147483647) or o.idMejora==id or o.idMejora==o.idPrevio then return pendiente('cadena_mejora') end
  local inv=p.inventario
  if type(inv)~='table' then return pendiente('inventario') end
  for _,i in ipairs({o.idPrevio,o.idMejora}) do
   local n=inv[i];if not entero(n,0,2147483647) then return pendiente('inventario') end
   if n==0 then return estado('noaplica','material_mejora') end
  end
 end
 z=gate(o.otrosRequisitosCumplidos,'otros_requisitos');if z then return z end
 return estado('elegible','obtencion_via')
end
-- Cierre 10.1.0: registro al cargar el TOC; conserva el retorno para pruebas puras.
local _, GL = ...
if type(GL)=="table" and type(GL.N60)=="table" then
 GL.N60.MotoresEquipo=GL.N60.MotoresEquipo or {}
 GL.N60.MotoresEquipo.ObtencionEquipo60=M
end
return M
