-- Idioma/enUS_1022.lua (10.2.2): textos en inglés de las misiones de mazmorra y su estado.
local _, GL = ...
if type(GL) ~= "table" or type(GL.AnadirIngles) ~= "function" then return end
GL.AnadirIngles({
  [" · se entrega a "] = " · hand in to ",
  [" · necesitas nivel "] = " · you need level ",
  [" · repetible"] = " · repeatable",
  [" · ya hiciste otra incompatible"] = " · you already did another one that excludes it",
  [" · antes: "] = " · first: ",
  [", cadena de "] = ", a chain of ",
  [" desde "] = " starting at ",
  [" con misión previa"] = " with an earlier quest pending",
  [" piden más nivel"] = " need a higher level",
  ["Tu visita: "] = "Your visit: ",
  [" para más adelante"] = " for later",
  [" · pide "] = " · needs ",
  [" · pide reputación neutral con "] = " · needs neutral reputation with ",
})
