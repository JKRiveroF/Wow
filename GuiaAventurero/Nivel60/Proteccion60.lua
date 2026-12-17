-- Nivel60/Proteccion60.lua (10.1.0 · Alpha 8, A03-021/A03-022): objetos de acceso a bandas que la guía
-- nunca debe vender ni proponer tirar. Solo publica una lista por ID; Mejoras.lua la consulta.
-- Lista tomada de A03 R4 (15 objetos): se protegen los 13 de acceso, llave, fragmento o misión.
-- Los dos materiales (12360 Barra de arcanita y 16203 Esencia eterna mayor) quedan fuera: el contrato pide
-- reservar la cantidad del objetivo, no proteger todos los excedentes. Los IDs están pendientes de comprobar en
-- cliente; si alguno no es correcto, solo se deja de proponer la venta de ese objeto (nunca se vende de más).
-- Los objetos de nivel 60 no aparecen en el leveo 1–59, así que su comportamiento no cambia. Creado por JKRiveroF.

local _, GL = ...
if type(GL) ~= "table" then return end
local lista = {
  16309, -- Amuleto del Fuego de Dragón (acceso final a Onyxia)
  11446, -- Nota arrugada (inicia 4264)
  16663, -- Sangre del campeón dragón negro
  16888, -- Amuleto del Fuego de Dragón apagado (Horda, intermedio)
  277172, 277175, 277174, 277178, 277179, -- fragmentos corruptos de Cavernas del Túmulo
  277154, -- Gema corrupta
  277136, -- Broche de los Celadores (llave interior)
  277153, -- Filigrana intrincada
  275985, -- Estatuilla de búho inmaculada (reputación, opcional)
}
GL.ObjetosProtegidos = GL.ObjetosProtegidos or {}
for _, id in ipairs(lista) do GL.ObjetosProtegidos[id] = true end
