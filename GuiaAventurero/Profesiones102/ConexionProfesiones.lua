-- Consulta complementaria explícita, sin envolver ni sustituir planificadores.
local _, GL = ...
if type(GL) ~= 'table' or type(GL.Profesiones102) ~= 'table' then return end
local P = GL.Profesiones102
local puente
function P.Consultar(personaje,item,habilidad,conocida,inventario,requerida,disponible)
 if not puente then puente=P.crear(C_Traits) end
 return puente.contexto(personaje,item,habilidad,conocida,inventario,requerida,disponible)
end
function P.Invalidar()
 if puente then puente.invalidate(); puente=nil end
end

-- P-R49.1: invalidacion conservadora con eventos ya usados por el addon.
if type(CreateFrame) == "function" then
 local ev=GL.MarcoInicio(CreateFrame("Frame"))
 for _, nombre in ipairs({"TRAIT_CONFIG_UPDATED", "TRAIT_NODE_CHANGED", "PLAYER_ENTERING_WORLD"}) do
  pcall(ev.RegisterEvent,ev,nombre)
 end
 ev:SetScript("OnEvent",function() P.Invalidar() end)
end
