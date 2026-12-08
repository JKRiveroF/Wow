-- Idioma/enUS_982.lua (9.8.2): textos en inglés de la versión corta de la ruta de recolección en Profesiones y del instructor.
local _, GL = ...
if type(GL) ~= "table" or type(GL.AnadirIngles) ~= "function" then return end
GL.AnadirIngles({
  ["Te faltan para Peletería: "] = "Still needed for Leatherworking: ",
  ["Te faltan para Alquimia y Primeros auxilios: "] = "Still needed for Alchemy and First Aid: ",
  ["Cueros y pellejos pendientes para Peletería (estimación del plan activo; no necesariamente en esta zona)."] = "Leather and hides needed for Leatherworking (active plan estimate; not necessarily in this zone).",
  ["Hierbas pendientes para Alquimia y Primeros auxilios (planes activos, estimación en bolsas; no necesariamente en esta zona)."] = "Herbs still needed for Alchemy and First Aid (active plans, bag estimate; not necessarily in this zone).",
  ["Pasa el ratón por aquí para ver más."] = "Hover here to see more.",
  ["Ruta de recolección"] = "Gathering route",
  ["Alguna fila del instructor no se pudo leer: la guía no compra sola esta vez."] = "Some trainer rows could not be read: the guide will not buy on its own this time.",
})
