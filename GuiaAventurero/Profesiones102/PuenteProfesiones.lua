-- Puente independiente: no modifica compras ni rutas ni registra eventos.
local M={}
function M.new(legacy,catalogo,servicios,api)
 local cache=legacy.newCache(api)
 local P={}
 function P.invalidate() cache.invalidate() end
 function P.contexto(personaje,item,habilidad,conocida,inventario,requerida,disponible)
  local c=catalogo[item]
  local estado,faltan=servicios.fabricacion(c,habilidad,conocida,inventario)
  return {legacy=cache.get(personaje),campamento={opcional=true,estado=estado,faltan=faltan,estacion=servicios.estacion(requerida,disponible),colocacion=servicios.colocacion(c,habilidad)}, modificaPlan=false}
 end
 return P
end
local _, GL = ...
if type(GL) == "table" then
 GL.Profesiones102 = GL.Profesiones102 or {}
 GL.Profesiones102.PuenteProfesiones = M
end
return M
