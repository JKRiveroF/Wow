-- Idioma/enUS_985.lua (9.8.5): textos en inglés del botón de pesca y del botín de Mazmorras.
local _, GL = ...
if type(GL) ~= "table" or type(GL.AnadirIngles) ~= "function" then return end
GL.AnadirIngles({
  ["No ocupa una de tus dos profesiones."] = "It does not take one of your two professions.",   -- 9.8.6
  ["Al pasar el ratón te pone la caña. Clic: baja la música y lanza."] = "Hovering equips your pole. Click: lowers the music and casts.",
  ["Tus armas y tus volúmenes vuelven 5 s después de guardar el pez, o a los 20 s si no llegas a lanzar."] = "Your weapons and volumes come back 5 s after the fish is in your bags, or after 20 s if you do not cast.",
})
