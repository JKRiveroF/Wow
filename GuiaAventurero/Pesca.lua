-- Pesca.lua: 9.8.6 (Quini: «quita el botón de pesca, da más problemas que ayuda»): ya no hay botón de pesca.
-- Solo queda la devolución: si en una versión anterior el botón te puso la caña o bajó la música y el juego se
-- cerró a mitad, al entrar vuelven tus armas y tus volúmenes como estaban, y no se toca nada más.
-- (El botón de la 9.5 a la 9.8.5 está en el historial de versiones.)
-- Creado por JKRiveroF.

local _, GL = ...
if type(GL) ~= "table" or not GL.colores then return end
local L = GL.L
local C = GL.colores
local function DB() return GuiaAventureroDB or {} end

local PESCA_IDS = { [7620] = true, [7731] = true, [7732] = true, [18248] = true }

-- volúmenes que se tocan mientras pescas (y el despojo automático y el objetivo suave de interactuar)
local CVARS = {
  { "Sound_EnableAllSound", "1" }, { "Sound_EnableSFX", "1" }, { "Sound_SFXVolume", "1.0" },
  { "Sound_MusicVolume", "0" }, { "Sound_AmbienceVolume", "0" }, { "Sound_DialogVolume", "0" },
  { "autoLootDefault", "1" }, { "SoftTargetInteract", "3" },
  -- 9.8.5 (Quini: «el clic cuando el pez pica no recoge el pez»): /interact solo alcanza el corcho si el objetivo
  -- suave llega hasta él; por defecto mira poco por delante y a 10 m, y el corcho cae más lejos.
  { "SoftTargetInteractArc", "2" }, { "SoftTargetInteractRange", "30" },
}
local function Publico(v)
  if type(issecretvalue) ~= "function" then return true end
  local ok, secreto = pcall(issecretvalue, v)
  return ok and not secreto
end
local function LeerCVar(n)
  local ok, v = pcall(function() return (C_CVar and C_CVar.GetCVar and C_CVar.GetCVar(n)) or (GetCVar and GetCVar(n)) end)
  if not ok or not Publico(v) then return nil end
  if type(v) == "string" or type(v) == "number" then return v end
end
local function IgualCVar(a, b)
  if a == nil or b == nil then return false end
  if tostring(a) == tostring(b) then return true end
  local x, y = tonumber(a), tonumber(b)
  return x ~= nil and y ~= nil and x == y
end
local function PonerCVar(n, v)
  local fn = (C_CVar and C_CVar.SetCVar) or SetCVar
  if type(fn) ~= "function" then return false end
  local ok, resultado = pcall(fn, n, v)
  return ok and Publico(resultado) and resultado ~= false
end
local function Despues(s, fn)
  if not (C_Timer and type(C_Timer.After) == "function") then return false end
  local ok, resultado = pcall(C_Timer.After, s, fn)
  return ok and Publico(resultado) and resultado ~= false
end

local function NombrePesca()
  local ok, n = pcall(function()
    if C_Spell and C_Spell.GetSpellInfo then local i = C_Spell.GetSpellInfo(7620); return i and i.name end
    return GetSpellInfo and (GetSpellInfo(7620))
  end)
  if ok and type(n) == "string" and n ~= "" then return n end
  return GL.ingles and "Fishing" or "Pesca"
end

-- ¿es una caña? (armas, subclase 20)
-- 9.8.3 (Quini: «el botón de pescar no aparece»): el cliente 1.60.1 puede no tener GetItemInfoInstant global
-- (solo C_Item) o no dar aún la clase: se prueba también C_Item y GetItemInfo, y como último recurso el tipo en texto.
local SUBTIPOS_CANA = { ["Caña de pescar"] = true, ["Cañas de pescar"] = true, ["Fishing Pole"] = true, ["Fishing Poles"] = true }
local function EsCana(item)
  if not item then return false end
  for k = 1, 2 do
    local fn = (k == 1) and GetItemInfoInstant or (C_Item and C_Item.GetItemInfoInstant)
    if type(fn) == "function" then
      local ok, _, _, subTexto, _, _, clase, sub = pcall(fn, item)
      if ok and clase == 2 and sub == 20 then return true end
      if ok and type(subTexto) == "string" and SUBTIPOS_CANA[subTexto] then return true end
    end
  end
  for k = 1, 2 do
    local fn = (k == 1) and GetItemInfo or (C_Item and C_Item.GetItemInfo)
    if type(fn) == "function" then
      local ok, _, _, _, _, _, _, subTexto, _, _, _, _, clase, sub = pcall(fn, item)
      if ok and clase == 2 and sub == 20 then return true end
      if ok and type(subTexto) == "string" and SUBTIPOS_CANA[subTexto] then return true end
    end
  end
  return false
end
GL._EsCana983 = EsCana   -- pruebas
local function ArmaPuesta(slot) return GetInventoryItemLink and GetInventoryItemLink("player", slot) end
local function CanaPuesta() return EsCana(ArmaPuesta(16)) end

-- /ga informe: el botón ya no existe; si queda algo por devolver, se dice
function GL.DiagnosticoPesca983()
  local g = DB().pescaGuardado
  return "botón quitado en la 9.8.6; pendiente de devolver: armas " .. ((g and g.armas) and "sí" or "no") ..
    ", volúmenes " .. ((g and g.vol) and "sí" or "no") .. "; arma 16 " .. tostring(ArmaPuesta(16) and (ArmaPuesta(16):match("%[(.-)%]") or "?") or "nada")
end
local function Pescando()
  if not UnitChannelInfo then return false end
  local nombre, _, _, _, _, _, _, id = UnitChannelInfo("player")
  return nombre ~= nil and (PESCA_IDS[id] or nombre == NombrePesca())
end

------------------------------------------------------------------------
-- Guardar y devolver (armas y volúmenes). Se guarda en la DB por si el juego se cierra a mitad.
------------------------------------------------------------------------
local turno = 0        -- cada lanzamiento nuevo anula la vuelta pendiente
local pescado = false  -- el último lanzamiento trajo pez
local reintentarArmas = false
local restauracionTurno, intentoRestauracion
local function EnCombate()
  return not GL.AccionProtegidaPermitidaR13()
end

local function DevolverVolumenes()
  local g = DB().pescaGuardado
  if not (g and type(g.vol) == "table") then return end
  local aplicados = g.volAplicado
  for _, c in ipairs(CVARS) do
    local n, objetivo = c[1], c[2]
    local anterior = g.vol[n]
    if anterior ~= nil then
      local esperado = type(aplicados) == "table" and aplicados[n] or objetivo
      local actual = LeerCVar(n)
      if actual ~= nil then
        if IgualCVar(actual, anterior) or not IgualCVar(actual, esperado) then
          -- Ya restaurado o cambiado por otro addon/jugador: no sobrescribirlo.
          g.vol[n] = nil
        else
          PonerCVar(n, anterior)
          if IgualCVar(LeerCVar(n), anterior) then g.vol[n] = nil end
        end
      end
      if g.vol[n] == nil and type(aplicados) == "table" then aplicados[n] = nil end
    end
  end
  if not next(g.vol) then g.vol, g.volAplicado = nil, nil end
end

local function DevolverArmas()
  local g = DB().pescaGuardado
  local armas = g and g.armas
  if type(armas) ~= "table" then reintentarArmas = false; return end
  local a16, a17 = armas[16], armas[17]
  local mio = turno
  if restauracionTurno == mio then return end
  local intento = {}
  intentoRestauracion = intento
  local function Vigente()
    local actual = DB().pescaGuardado
    return intentoRestauracion == intento and mio == turno and actual == g and actual.armas == armas
  end
  local function Terminar()
    if not Vigente() then return end
    g.armas = nil
    reintentarArmas = false
    restauracionTurno, intentoRestauracion = nil, nil
    -- 9.8.6: todo devuelto, no queda nada de la pesca guardado
    if not g.vol and GuiaAventureroDB and GuiaAventureroDB.pescaGuardado == g then GuiaAventureroDB.pescaGuardado = nil end
  end
  local function Pendiente()
    if not Vigente() then return end
    restauracionTurno, intentoRestauracion = nil, nil
    if not reintentarArmas and GL.Mensaje then
      GL.Mensaje(L"Modo pesca: armas pendientes de restaurar. Se reintentará al salir de combate o al volver a entrar.")
    end
    reintentarArmas = true
  end
  if EnCombate() or not GL.PersonajeVivoR14() then Pendiente(); return end
  local principal = ArmaPuesta(16)
  if not a16 then Terminar(); return end -- conserva la caña si antes no había arma
  -- Respetar un cambio manual a otra arma, sin sobrescribirla con la copia antigua.
  if not CanaPuesta() and principal ~= a16 then
    if armas.restaurando and not principal then Pendiente() else Terminar() end
    return
  end
  local function CursorLibre()
    if type(GetCursorInfo) ~= "function" then return false end
    local ok, v = pcall(GetCursorInfo)
    return ok and Publico(v) and v == nil
  end
  local function PuedeEquipar()
    local ok, pescando = pcall(Pescando)
    return ok and Publico(pescando) and pescando == false and CursorLibre() and not EnCombate() and GL.PersonajeVivoR14()
  end
  if type(EquipItemByName) ~= "function" or not PuedeEquipar() then Pendiente(); return end
  restauracionTurno = mio
  armas.restaurando = true
  local function Verificar()
    if not Vigente() then return end
    if not GL.PersonajeVivoR14() then Pendiente(); return end
    if ArmaPuesta(16) ~= a16 then Pendiente(); return end
    if not a17 or ArmaPuesta(17) == a17 then Terminar(); return end
    if not PuedeEquipar() then Pendiente(); return end
    -- Si el jugador ya puso otra pieza en la izquierda, no sustituirla.
    if ArmaPuesta(17) then Terminar(); return end
    local ok, resultado = pcall(EquipItemByName, a17, 17)
    if not ok or not Publico(resultado) or resultado == false then Pendiente(); return end
    if not Despues(1, function()
      if not Vigente() then return end
      if not GL.PersonajeVivoR14() then Pendiente(); return end
      if ArmaPuesta(16) == a16 and ArmaPuesta(17) == a17 then Terminar()
      else Pendiente() end
    end) then Pendiente() end
  end
  if principal == a16 then Verificar(); return end
  if not PuedeEquipar() then Pendiente(); return end
  local ok, resultado = pcall(EquipItemByName, a16, 16)
  if not ok or not Publico(resultado) or resultado == false then Pendiente(); return end
  if not Despues(0.3, Verificar) then Pendiente() end
end

local function Devolver()
  -- Una segunda devolución no duplica una solicitud de equipo todavía en curso.
  if restauracionTurno ~= turno then turno = turno + 1 end
  pescado = false
  DevolverVolumenes()
  DevolverArmas()
  local g = DB().pescaGuardado
  if g and not g.armas and not g.vol and GuiaAventureroDB then GuiaAventureroDB.pescaGuardado = nil end
end
GL.DevolverPesca = Devolver

------------------------------------------------------------------------
-- Eventos: solo para terminar una devolución pendiente
------------------------------------------------------------------------
local ev = GL.MarcoInicio(CreateFrame("Frame"))
local function Registrar(e) pcall(ev.RegisterEvent, ev, e) end
for _, e in ipairs({ "PLAYER_REGEN_ENABLED", "PLAYER_ALIVE", "PLAYER_UNGHOST", "UNIT_SPELLCAST_CHANNEL_STOP" }) do Registrar(e) end

ev:SetScript("OnEvent", function(_, e, unidad)
  if not DB().pescaGuardado then return end
  if e == "UNIT_SPELLCAST_CHANNEL_STOP" and unidad ~= "player" then return end
  if e == "PLAYER_REGEN_ENABLED" and not reintentarArmas then return end
  if not Pescando() and GL.PersonajeVivoR14() then Devolver() end
end)

table.insert(GL.alIniciar, function()
  DB().modoPesca = nil
  -- si el juego se cerró a mitad de pesca con el botón antiguo, lo tuyo vuelve al entrar
  if not Pescando() and DB().pescaGuardado then Devolver() end
end)
