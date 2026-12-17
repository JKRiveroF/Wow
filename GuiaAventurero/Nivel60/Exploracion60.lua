-- Nivel60/Exploracion60.lua (10.1.0 · F07): Exploración › Piedra de hogar en modo contenido final (I-01).
-- Con la ruta terminada, la pestaña recomendaba la posada de la «Siguiente sección» de la ruta. En modo nivel 60 la
-- recomendación pasa a depender del destino actual: el objetivo activo, si tiene un sitio conocido (el intendente de
-- una reputación, de las fichas de la guía); si no hay destino, un texto neutro sin sección siguiente.
-- No cambia Exploracion.lua: envuelve, solo en este personaje y solo en modo nivel 60, el texto de la recomendación
-- y el botón «Llevarme a la posada» de esa pestaña. En nivel 1–59 y en modo ruta todo queda como en la 10.0.1.
-- No toca la ruta, la flecha ni el motor. Creado por JKRiveroF.

local _, GL = ...
if type(GL) ~= "table" or not GL.N60 or not GL.N60.Obj then return end
local L = GL.L
local C = GL.colores
local N, O = GL.N60, GL.N60.Obj
local E = {}
N.Exploracion = E

local function Seguro(fn, ...)
  if type(fn) ~= "function" then return nil end
  local ok, a, b = pcall(fn, ...)
  if ok then return a, b end
end
local function Num(v) return not (issecretvalue and issecretvalue(v)) and type(v) == "number" and v == v and math.abs(v) < math.huge end

-- Destino del objetivo activo: { m, x, y, n, z } o nil (solo reputación con intendente en la ficha)
function E.DestinoObjetivo()
  local a = O.Activo and O.Activo()
  if type(a) ~= "table" or a.tipo ~= "reputacion" or not N.IdValido(a.id) then return nil end
  local fichas = GL.DatosReputacion and Seguro(GL.DatosReputacion)
  local ficha = type(fichas) == "table" and fichas[a.id]
  local dest = ficha and GL._reputacion977 and GL._reputacion977.Destino and Seguro(GL._reputacion977.Destino, ficha, a.id)
  if type(dest) ~= "table" or not N.IdValido(dest.m) or not Num(dest.x) or not Num(dest.y) then return nil end
  return dest, a
end

-- Posada de tu facción en el mapa del destino, la más cercana a él
function E.PosadaObjetivo()
  local dest, a = E.DestinoObjetivo()
  if not dest then return nil end
  local posadas = GL._hogar and GL._hogar.POSADAS
  if type(posadas) ~= "table" then return nil, dest, a end
  local mejor, dmin
  for _, p in ipairs(posadas) do
    if type(p) == "table" and p.m == dest.m and Num(p.x) and Num(p.y) and (not GL.DeMiLado or Seguro(GL.DeMiLado, p)) then
      local d = (p.x - dest.x) ^ 2 + (p.y - dest.y) ^ 2
      if not dmin or d < dmin then mejor, dmin = p, d end
    end
  end
  return mejor, dest, a
end

-- Texto y destino del botón en modo nivel 60
function E.Recomendacion()
  local vinc = GetBindLocation and Seguro(GetBindLocation)
  local p, dest, a = E.PosadaObjetivo()
  if p and vinc ~= p.lugar then
    return L"Nivel 60 · para tu objetivo (" .. tostring(O.Titulo and O.Titulo(a) or "") .. "): " .. L"te conviene la posada de " ..
      C.AMARILLO .. p.lugar .. C.FIN .. "|cff8a8d99 (" .. tostring(p.z) .. ", " .. string.format("%.1f, %.1f", p.x, p.y) .. ")|r",
      { m = p.m, x = p.x, y = p.y, z = p.z, n = L"Posada de " .. p.lugar .. (p.n ~= "Posada" and p.n ~= L"Posada" and (" (" .. p.n .. ")") or "") }
  elseif p then
    return C.VERDE .. L"Nivel 60: ya la tienes donde conviene para tu objetivo." .. C.FIN, nil
  elseif dest then
    return "|cff8a8d99" .. L"Nivel 60: no hay posada conocida cerca de tu objetivo; deja la piedra de hogar donde te sea útil." .. "|r", nil
  end
  return "|cff8a8d99" .. L"Nivel 60: la ruta está terminada y no marca posada. Vincula la piedra de hogar donde más la uses." .. "|r", nil
end

-- Envolturas sobre los dos elementos de la pestaña (una vez, cuando existan). La pestaña pone el texto y después
-- el destino del botón y lo muestra u oculta: en modo nivel 60 mandan el texto y el destino calculados aquí.
local envuelto = false
local function Envolver()
  if envuelto then return end
  local ui = GL._exploUI
  local rec, boton = ui and ui.hogarRec, ui and ui.hogarBoton
  if not (rec and boton and rec.SetText and boton.Show and boton.Hide) then return end
  envuelto = true
  local setText, show, hide = rec.SetText, boton.Show, boton.Hide
  rec.SetText = function(self, texto, ...)
    if N.Activo() then
      local ok, t, d = pcall(E.Recomendacion)
      if ok and type(t) == "string" then texto, E._destino = t, d else E._destino = nil end
    end
    return setText(self, texto, ...)
  end
  local function Mio(self, ...)
    self.destino = E._destino
    if E._destino then return show(self, ...) end
    return hide(self)
  end
  boton.Show = function(self, ...) if N.Activo() then return Mio(self, ...) end; return show(self, ...) end
  boton.Hide = function(self, ...) if N.Activo() then return Mio(self) end; return hide(self, ...) end
end
E.Envolver = Envolver
E.Envuelto = function() return envuelto end

GL.trasRefrescar = GL.trasRefrescar or {}
table.insert(GL.trasRefrescar, function() if not envuelto then Envolver() end end)
