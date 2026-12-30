-- P-R46.3: modulo independiente, sin consultas al cliente.
local M = {}
local function entero(v)
  return type(v) == "number" and v >= 0 and v < math.huge and v == math.floor(v)
end
function M.fabricacion(c, habilidad, conocida, inventario)
  if not c then return 'desconocido' end
  if not entero(habilidad) then return 'desconocido' end
  if habilidad < c.craftSkill then return 'habilidad_insuficiente' end
  if conocida == false then return 'receta_no_conocida' end
  if conocida ~= true or type(inventario) ~= 'table' then return 'desconocido' end
  local faltan = {}
  for _, r in ipairs(c.reagents) do
    local cantidad = inventario[r[1]]
    if not entero(cantidad) then return 'desconocido' end
    if cantidad < r[2] then faltan[r[1]] = r[2] - cantidad end
  end
  if next(faltan) then return 'faltan_materiales', faltan end
  return 'materiales_y_habilidad_suficientes' -- no garantiza fabricacion real
end
function M.estacion(requerida, disponible)
  if requerida == false then return 'no_requerida' end
  if requerida ~= true then return 'requisito_desconocido' end
  if disponible == true then return 'disponible' end
  if disponible == false then return 'buscar_alternativa' end
  return 'disponibilidad_desconocida'
end
function M.colocacion(c, habilidad)
  if not c or type(c.placementSkillDocumentary) ~= 'number' or not entero(habilidad) then return 'desconocido' end
  if habilidad < c.placementSkillDocumentary then return 'habilidad_insuficiente_documental' end
  return 'habilidad_suficiente_documental' -- otros requisitos no evaluados
end
local _, GL = ...
if type(GL) == "table" then
 GL.Profesiones102 = GL.Profesiones102 or {}
 GL.Profesiones102.ServiciosCampamentos = M
end
return M
