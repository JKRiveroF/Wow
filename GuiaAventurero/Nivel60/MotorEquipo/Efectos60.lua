-- E-R27: evaluación de condiciones, separada de puntuación y estadísticas.
-- La ausencia de una condición debe estar acreditada (condiciones = {}).
local M={}
local permitidas={criatura=true,zona=true,modalidad=true,posicion=true,faseDia=true,tipoAtaque=true}
local function txt(s)return type(s)=='string' and s~='' end
local function valid(r,build)return type(r)=='table' and r.confirmada==true and txt(build) and r.build==build and txt(r.fuente) end
function M.Estado(regla,contexto,build)
 if not valid(regla,build) or type(regla.condiciones)~='table' or type(contexto)~='table' then return {estado='pendiente',motivo='evidencia'} end
 if regla.tipo~='proc' and regla.tipo~='uso' and regla.tipo~='estatico' then return {estado='pendiente',motivo='tipo'} end
 -- Conjunción de condiciones. Una condición desconocida no equivale a falsa.
 local unknown,mismatch=false,false
 for k,v in pairs(regla.condiciones) do
  if not permitidas[k] or not txt(v) then return {estado='pendiente',motivo='regla'} end
  local a=contexto[k];if not txt(a) then unknown=true elseif a~=v then mismatch=true end
 end
 if mismatch then return {estado='inactivo',motivo='condicion'} end
 if unknown then return {estado='pendiente',motivo='contexto'} end
 if regla.tipo=='proc' or regla.tipo=='uso' then
  return {estado='condicion_cumplida',motivo='frecuencia_y_valor_pendientes'}
 elseif regla.tipo=='estatico' then return {estado='condicion_cumplida',motivo='sin_puntuacion'} end
 return {estado='pendiente',motivo='tipo'}
end
-- Ni la coincidencia del tipo de enemigo ni la reputación acreditan la magnitud.
-- El estado no incorpora AP/SP al motor; exige confirmar solapamiento con stats API.
-- Cierre 10.1.0: registro al cargar el TOC; conserva el retorno para pruebas puras.
local _, GL = ...
if type(GL)=="table" and type(GL.N60)=="table" then
 GL.N60.MotoresEquipo=GL.N60.MotoresEquipo or {}
 GL.N60.MotoresEquipo.Efectos60=M
end
return M
