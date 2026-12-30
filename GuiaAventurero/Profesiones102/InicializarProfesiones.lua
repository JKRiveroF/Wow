local _, GL = ...
if type(GL) ~= 'table' then return end
local P = GL.Profesiones102
if type(P) ~= 'table' or not P.PuenteProfesiones or not P.AdaptadorLegacy or not P.CatalogoCampamentos or not P.ServiciosCampamentos then return end
P.crear = function(api) return P.PuenteProfesiones.new(P.AdaptadorLegacy,P.CatalogoCampamentos,P.ServiciosCampamentos,api) end
