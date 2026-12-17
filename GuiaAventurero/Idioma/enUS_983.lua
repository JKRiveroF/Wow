-- Idioma/enUS_983.lua (9.8.3): textos en inglés de los talentos fuera del plan y de la lista de Clase desplegable.
local _, GL = ...
if type(GL) ~= "table" or type(GL.AnadirIngles) ~= "function" then return end
GL.AnadirIngles({
  ["Tu árbol se aparta del plan"] = "Your tree differs from the plan",
  ["Has puesto 1 punto fuera del plan: "] = "You put 1 point outside the plan: ",
  ["Has puesto %d puntos fuera del plan: "] = "You put %d points outside the plan: ",
  ["Los cuento para abrir las filas y no los toco."] = "They count towards unlocking rows and the guide leaves them alone.",
  ["(la sustituyes)"] = "(you replace it)",
  ["Plan ajustado a tus 51 puntos: "] = "Plan adjusted to your 51 points: ",
  ["Fuera del plan: lo sustituyes con tus talentos."] = "Out of the plan: you replace it with your own talents.",
  ["Se queda en %d puntos: el resto los pones en tus talentos."] = "Stays at %d points: the rest go into your own talents.",
  ["%d de ellos, fuera del plan (tuyos)."] = "%d of them outside the plan (yours).",
  ["Pulsa para ocultar sus misiones."] = "Click to hide its quests.",
  ["Pulsa para ver sus misiones."] = "Click to show its quests.",
  ["Más adelante"] = "Later",
  ["Aprendidos"] = "Learned",
  ["según la guía"] = "by the guide's score",
  ["Cambia respecto a lo que llevas: "] = "Changes compared with what you wear: ",
  ["Puntuación de la guía: "] = "Guide score: ",
  ["De: "] = "From: ",
})
