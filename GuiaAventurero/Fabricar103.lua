-- Fabricar103.lua (10.2.4): fabricar desde la pestaña Profesiones, como en la ventana del juego: «Crear todo», elegir cuántas y «Crear»,
-- para la receta del tramo y para cada material que se pueda hacer. Y dónde se consigue cada material que falta.
-- El juego solo deja fabricar con la profesión abierta y con un clic del jugador. Por eso, al pulsar, la profesión se abre con su ventana
-- escondida, se fabrica y se cierra al acabar; si la ventana del juego ya estaba a la vista, no se toca. Creado por JKRiveroF.
local _, GL = ...
if type(GL) ~= "table" or not GL.colores then return end
local function T(es, en) return GL.ingles and en or es end
local F = {}
GL.Fabricar103 = F
F.MAX_NIVELES = 4   -- lo que hace falta para lo que hace falta: no más hondo
local ESPERA = 10    -- segundos que la profesión sigue abierta y escondida si no se llega a fabricar

local function Publico(v)
  if type(issecretvalue) ~= "function" then return true end
  local ok, secreto = pcall(issecretvalue, v)
  return ok and not secreto
end
-- Una función del juego sin riesgo: nil si no existe, si falla o si no deja leer lo que devuelve
local function Pedir(nombre, ...)
  local f = C_TradeSkillUI and C_TradeSkillUI[nombre]
  if type(f) ~= "function" then return nil end
  local ok, a = pcall(f, ...)
  if ok and Publico(a) then return a end
end
local function Entero(v) return type(v) == "number" and v > 0 and v < math.huge and v % 1 == 0 end
-- Lo que el juego deja gastar: las bolsas y, si en este cliente también vale, el banco. Lo dice la misma función que usa su ventana.
function F.Tengo(id)
  local n = GL.BolsasProfesion975 and GL.BolsasProfesion975(id)
  if ItemUtil and type(ItemUtil.GetCraftingReagentCount) == "function" then
    local ok, m = pcall(ItemUtil.GetCraftingReagentCount, id, true)
    if ok and Publico(m) and type(m) == "number" and m % 1 == 0 and m > (n or -1) and m < math.huge then n = m end
  end
  return n
end
local function Tengo(id) return F.Tengo(id) or 0 end
function F.Disponible() return C_TradeSkillUI ~= nil and type(C_TradeSkillUI.CraftRecipe) == "function" and type(C_TradeSkillUI.OpenTradeSkill) == "function" end

------------------------------------------------------------------------
-- Recetas: { sp, skill, item, hace, nombre, mats = { { id, cantidad por fabricación }, … }, encanta }
------------------------------------------------------------------------
local plan, leidas, nombres = nil, {}, {}   -- nombres: los de los materiales de los planes, por si el juego aún no los da
local function DelPlan(sp)   -- las de los planes de la guía, por hechizo
  if not plan then
    plan = {}
    for _, skill in ipairs({ 164, 165, 171, 185, 186, 197, 202, 129, 333 }) do
      local modos = GL.ModalidadesProfesion975 and GL.ModalidadesProfesion975(skill) or {}
      for _, modo in ipairs(modos) do
        local p = modo ~= "ruta" and GL.PlanProfesion975 and GL.PlanProfesion975(skill, modo)
        for _, t in ipairs(p and p.tramos or {}) do
          for _, m in ipairs(t.mat or {}) do nombres[m[1]] = m[3] end
          if t.sp and t.mat and Entero(t.c) and not plan[t.sp] then
            local r = { skill = skill, nombre = t.r, mats = {} }
            for _, m in ipairs(t.mat) do
              if Entero(m[1]) and Entero(m[2]) and m[2] % t.c == 0 then r.mats[#r.mats + 1] = { m[1], m[2] / t.c } else r = nil; break end
            end
            plan[t.sp] = r
          end
        end
      end
    end
  end
  return plan[sp]
end
local extra   -- las que solo hacen materiales: { skill, item, hace, mats }
local function DeMaterial(sp)
  if not extra then
    extra = {}
    for id, x in pairs(GL.RECETAS_MATERIAL103 or {}) do extra[x[1]] = { skill = x[2], item = id, hace = x[3], mats = x[4] } end
  end
  return extra[sp]
end
local function DeLista(sp, skill)   -- cualquiera de las de Profesiones › Recetas
  local d = GL.Recetas103 and GL.Recetas103.Datos(sp, skill)
  return d and { skill = d.skill, item = d.item, mats = d.mats }
end
local function DelJuego(sp)
  if leidas[sp] then return leidas[sp] end
  local e = Pedir("GetRecipeSchematic", sp, false)
  if type(e) ~= "table" or type(e.reagentSlotSchematics) ~= "table" then return nil end
  local basico = Enum and Enum.CraftingReagentType and Enum.CraftingReagentType.Basic
  local r = { item = e.outputItemID, hace = e.quantityMin, mats = {} }
  for _, s in ipairs(e.reagentSlotSchematics) do
    if s.required ~= false and (basico == nil or s.reagentType == basico) then
      local id = s.reagents and s.reagents[1] and s.reagents[1].itemID
      if not (Entero(id) and Entero(s.quantityRequired)) then return nil end
      r.mats[#r.mats + 1] = { id, s.quantityRequired }
    end
  end
  if #r.mats == 0 then return nil end
  leidas[sp] = r
  return r
end
local function Nombre(sp, otro, item)
  local f = C_Spell and C_Spell.GetSpellName or GetSpellInfo
  local ok, n
  if type(f) == "function" and GL.ingles == GL.clienteIngles then ok, n = pcall(f, sp) end
  if ok and Publico(n) and type(n) == "string" and n ~= "" then return n end
  if otro then return GL.L(otro) end
  return item and GL.NombreMaterialR11 and GL.NombreMaterialR11(item) or "?"
end
function F.Receta(sp, skill)
  if not Entero(sp) then return nil end
  local x = DeMaterial(sp) or DeLista(sp, skill)
  local j, p = DelJuego(sp), DelPlan(sp) or x
  if not j and not p then return nil end
  local item, hace
  if GL.ResultadoProfesion975 then item, hace = GL.ResultadoProfesion975(sp) end
  item, hace = item or x and x.item, hace or x and x.hace
  item = j and j.item or item
  return { sp = sp, skill = p and p.skill or skill, item = item, hace = Entero(j and j.hace) and j.hace or hace or 1, mats = (j or p).mats, nombre = Nombre(sp, p and p.nombre, item) }
end

-- Lo que se recoge: con qué profesión
local RECOGE = { [186] = { 2770, 2771, 2772, 2775, 2776, 2835, 2836, 2838, 3858, 7911, 7912, 10620, 12365 },
  [182] = { 765, 785, 2447, 2449, 2450, 3355, 3356, 3358, 3820, 3821, 4625, 8831, 8836, 8838, 8839, 13466 },
  [393] = { 783, 2318, 2319, 2934, 4234, 4235, 4304, 8165, 8170, 8171, 15408 }, [356] = { 4603, 6289, 6291, 6308, 8365, 13759, 13893 } }
local recoge
local function Recoge(id)
  if not recoge then recoge = {}; for skill, l in pairs(RECOGE) do for _, x in ipairs(l) do recoge[x] = skill end end end
  return recoge[id]
end
-- La receta con la que se hace un material, o nil si no se fabrica
function F.DeObjeto(id)
  local sp = GL.RecetaDeObjeto975 and GL.RecetaDeObjeto975(id) or (GL.RECETAS_MATERIAL103 and GL.RECETAS_MATERIAL103[id] and GL.RECETAS_MATERIAL103[id][1])
    or (GL.Recetas103 and not Recoge(id) and GL.Recetas103.DeObjeto(id))   -- el cuero que se junta de otro peor no cuenta
  local r = sp and F.Receta(sp)
  return r and r.skill and r or nil
end
function F.Posibles(r)   -- cuántas salen con lo que llevas
  local n = math.huge
  for _, m in ipairs(r.mats) do n = math.min(n, math.floor(Tengo(m[1]) / m[2])) end
  return n == math.huge and 0 or n
end

------------------------------------------------------------------------
-- Recetas que solo se hacen cada cierto tiempo (la tela lunar, las transmutaciones…)
------------------------------------------------------------------------
-- El tiempo lo da el juego con la profesión abierta. Se guarda la hora en que vuelve, por personaje, para verlo también con ella cerrada
-- y al entrar otro día. GuiaAventureroDB.regenera103 = { [hechizo] = hora }; si ya ha pasado, es que está lista.
local VUELTA = 2 ^ 32 / 1000   -- el reloj del juego da la vuelta: las esperas largas pueden decir que empezaron en el futuro
local function Hora() return time and time() or 0 end
local function Numero(v) return Publico(v) and type(v) == "number" and v == v and v < math.huge and v or nil end
local function DeHechizo(sp)   -- con la profesión cerrada también puede saberlo el hechizo
  local s, d
  if C_Spell and type(C_Spell.GetSpellCooldown) == "function" then
    local ok, t = pcall(C_Spell.GetSpellCooldown, sp)
    if ok and Publico(t) and type(t) == "table" then s, d = Numero(t.startTime), Numero(t.duration) end
  elseif type(GetSpellCooldown) == "function" then
    local ok, a, b = pcall(GetSpellCooldown, sp)
    if ok then s, d = Numero(a), Numero(b) end
  end
  if not s or not d or d < 60 then return nil end   -- lo corto es la pausa entre hechizos
  if s > GetTime() then s = s - VUELTA end
  local quedan = s + d - GetTime()
  return quedan > 0 and quedan <= d and quedan or nil
end
local function Apuntar(sp, segundos)
  local db = GuiaAventureroDB
  if type(db) ~= "table" then return end
  if type(db.regenera103) ~= "table" then db.regenera103 = {} end
  db.regenera103[sp] = Hora() + math.floor(segundos + 0.5)
end
-- Con la profesión abierta y sus recetas cargadas: lo que dice el juego de esta
function F.LeerRegenera(sp)
  local f = C_TradeSkillUI and C_TradeSkillUI.GetRecipeCooldown
  if type(f) ~= "function" then return end
  local ok, quedan, _, cargas = pcall(f, sp)
  if not ok or not Publico(quedan) or not Publico(cargas) then return end
  quedan = type(cargas) == "number" and cargas > 0 and 0 or Numero(quedan) or 0
  local g = GuiaAventureroDB and GuiaAventureroDB.regenera103
  if quedan > 0 then Apuntar(sp, quedan)
  elseif type(g) == "table" and type(g[sp]) == "number" and g[sp] > Hora() then g[sp] = Hora() end   -- ya está lista antes de lo apuntado
end
-- Segundos que faltan para poder repetirla; 0 si ya se puede y nil si no se sabe que tenga espera
function F.Regenera(sp)
  local g = GuiaAventureroDB and GuiaAventureroDB.regenera103
  local hora = type(g) == "table" and Numero(g[sp])
  if not hora or hora <= Hora() then
    local s = DeHechizo(sp)
    if s then Apuntar(sp, s); return s end
  end
  return hora and math.max(0, hora - Hora()) or nil
end
function F.TextoRegenera(s)   -- «3 d 22 h», «5 h 10 min», «8 min»
  local m = math.max(1, math.ceil(s / 60))
  local d, h = math.floor(m / 1440), math.floor(m % 1440 / 60)
  if d > 0 then return d .. " d" .. (h > 0 and (" " .. h .. " h") or "") end
  if h > 0 then return h .. " h" .. (m % 60 > 0 and (" " .. m % 60 .. " min") or "") end
  return m .. " min"
end
local DIAS = { { "domingo", "Sunday" }, { "lunes", "Monday" }, { "martes", "Tuesday" }, { "miércoles", "Wednesday" }, { "jueves", "Thursday" }, { "viernes", "Friday" }, { "sábado", "Saturday" } }
function F.CuandoRegenera(s)   -- «hoy a las 18:05», «el jueves a las 20:14»
  if type(date) ~= "function" then return nil end
  local t = Hora() + s
  local a, b = date("*t", Hora()), date("*t", t)
  local dia = a.yday == b.yday and a.year == b.year and T("hoy", "today") or (T("el ", "on ") .. T(DIAS[b.wday][1], DIAS[b.wday][2]))
  return dia .. T(b.hour == 1 and " a la " or " a las ", " at ") .. ("%d:%02d"):format(b.hour, b.min)
end

------------------------------------------------------------------------
-- La profesión, abierta con su ventana escondida
------------------------------------------------------------------------
-- La ventana tiene que seguir «mostrada»: si se oculta, el juego cierra la profesión. Se deja transparente, diminuta y detrás de todo, y
-- se devuelve a su sitio al cerrar. No se cambian ni su padre ni sus anclajes, y nada de esto se hace en combate.
local MOTA = 0.001
local escondida, enganchada, escalaAntes, capaAntes   -- escondida: el marco que está escondido ahora
local pidiendo, pedida, cargada, abierta, espera, haciendo, reloj
-- pidiendo: hora en que la guía pidió abrirla escondida; pedida: { skill, hora } de la última petición; cargada: ya llegó la lista de recetas; abierta: { skill, hasta } si la abrió la guía
-- espera: { sp } si falta otro clic; haciendo: { sp, n, quedan, nombre, desde }
local function EnCombate() return InCombatLockdown and InCombatLockdown() and true or false end
local function Encoger(f)
  if escondida ~= f or EnCombate() then return end
  f:SetAlpha(0); f:SetScale(MOTA); f:SetFrameStrata("BACKGROUND")
end
local function Esconder()
  local f = ProfessionsFrame
  if not f or not pidiendo or escondida == f or EnCombate() then return end
  escalaAntes, capaAntes = f:GetScale(), f:GetFrameStrata()
  escondida = f
  f:EnableMouse(false)
  Encoger(f)
  if enganchada ~= f then   -- el juego le repone la escala al enseñarla y al recolocar sus ventanas
    enganchada = f
    f:HookScript("OnShow", Encoger)
    hooksecurefunc(f, "SetScale", function(m, n) if escondida == m and n ~= MOTA then Encoger(m) end end)
  end
end
local function Devolver()
  local f = escondida
  if not f or EnCombate() then return end   -- en combate, al terminar
  if f:IsShown() and HideUIPanel then HideUIPanel(f) end   -- a la vista con otro tamaño quedaría descolocada: se vuelve a abrir bien
  escondida = nil
  f:SetScale(escalaAntes or 1); f:SetFrameStrata(capaAntes or "MEDIUM"); f:SetAlpha(1); f:EnableMouse(true)
end
local function Cerrar()
  if abierta and escondida then Pedir("CloseTradeSkill") end
  abierta, espera, pidiendo, pedida = nil, nil, nil, nil
  if escondida and not escondida:IsShown() then Devolver() end   -- si aún se está cerrando, lo hace el aviso de cierre o el reloj
end
local function Repintar()
  local v = GL.Vista103 and GL.Vista103("oficios")
  if v and v.Programar then v.Programar() end
end

local function Propia()   -- hay una profesión abierta, es la tuya (no un enlace ni la de la hermandad) y ya tiene sus recetas
  for _, f in ipairs({ "IsTradeSkillLinked", "IsTradeSkillGuild", "IsTradeSkillGuildMember", "IsNPCCrafting" }) do if Pedir(f) == true then return false end end
  local i = Pedir("GetBaseProfessionInfo")
  if type(i) == "table" and Entero(i.professionID) and Pedir("IsTradeSkillReady") ~= false then return i end
  return false
end
function F.Abierta(skill)
  local i = Propia()
  return i and (i.professionID == skill or i.parentProfessionID == skill) or false
end
-- La receta según el juego, y si ya se puede creer: recién abierta la profesión da por no aprendidas las que aún no ha cargado
local function Estado(r)
  if not Propia() then return nil end
  local i = Pedir("GetRecipeInfo", r.sp)
  if type(i) ~= "table" then return nil end
  if i.learned then return i end
  if not cargada or Pedir("IsDataSourceChanging") == true then return nil end
  return i
end
local function Lanzando(sp)
  if type(SpellIsTargeting) == "function" and SpellIsTargeting() then return true end   -- eligiendo qué encantar
  if type(UnitCastingInfo) ~= "function" then return false end
  local ok, n, _, _, _, _, _, _, _, id = pcall(UnitCastingInfo, "player")
  return ok and Publico(id) and Publico(n) and n ~= nil and (id == sp or id == nil)
end
-- Cuántas quedan de lo que se está fabricando; nil si no se está fabricando nada
function F.Quedan()
  if not haciendo then return nil end
  local mas = Pedir("GetRemainingRecasts") or 0
  if mas > 0 or Lanzando(haciendo.sp) or GetTime() - haciendo.desde < 1.5 then return math.max(1, math.min(haciendo.n, mas + 1)), haciendo end
  haciendo = nil
end
function F.Espera(sp) return espera ~= nil and espera.sp == sp end
local function Vigilar()   -- mientras haya algo abierto o a medias: cierra la profesión al acabar
  if reloj or not (C_Timer and C_Timer.NewTicker) then return end
  reloj = C_Timer.NewTicker(0.5, function()
    local quedan = F.Quedan()
    if quedan then
      if abierta then abierta.hasta = GetTime() + 1 end
      if haciendo.pintado ~= quedan then haciendo.pintado = quedan; Repintar() end
      return
    end
    if abierta and GetTime() < abierta.hasta then return end
    if abierta then Cerrar(); Repintar() elseif escondida then Devolver() end
    if not abierta and not escondida and not haciendo and reloj then reloj:Cancel(); reloj = nil end
  end)
end
local function Aviso(t) GL.Mensaje(t); return false end
-- Al bajar el botón del ratón: así, al soltarlo, las recetas ya suelen estar cargadas y basta con un clic
function F.Abrir(skill)
  if not F.Disponible() or EnCombate() or F.Quedan() then return false end
  if F.Abierta(skill) then
    if abierta then abierta.hasta = GetTime() + ESPERA end
    return true
  end
  if pedida and pedida.skill == skill and GetTime() - pedida.hora < 2 then return true end   -- ya está en camino
  local f = ProfessionsFrame
  local aLaVista = f and f:IsShown() and escondida ~= f
  if not aLaVista then pidiendo = GetTime(); Esconder() end
  cargada, pedida = nil, { skill = skill, hora = GetTime() }
  local ok, si = pcall(C_TradeSkillUI.OpenTradeSkill, skill)
  if not ok or si == false then
    if not ok and GL.Fallo then GL.Fallo("fabricar: abrir " .. tostring(skill), si) end
    Cerrar()
    return Aviso(T("El juego no ha abierto la profesión. Ábrela tú y vuelve a pulsar.", "The game did not open the profession. Open it yourself and click again."))
  end
  if not aLaVista then abierta = { skill = skill, hasta = GetTime() + ESPERA }; Vigilar() end
  return true
end
-- n: cuántas veces se hace la receta. Siempre desde un clic. true si se está fabricando
function F.Fabricar(r, n)
  if not r or not F.Disponible() or F.Quedan() then return false end
  if EnCombate() then return Aviso(T("No se puede fabricar en combate.", "You cannot craft in combat.")) end
  if not F.Abierta(r.skill) and not F.Espera(r.sp) and not F.Abrir(r.skill) then return false end
  local i = Estado(r)
  if not i then   -- las recetas llegan enseguida: el botón pide otro clic
    if not Propia() then F.Abrir(r.skill) end
    espera = { sp = r.sp }
    return false
  end
  espera = nil
  if not i.learned then
    local donde
    if GL.Recetas103 then GL.Recetas103.Leer(r.skill); donde = GL.Recetas103.PorAprender(r.sp, r.skill) end
    return Aviso(T("Aún no sabes hacer: ", "You have not learned: ") .. r.nombre .. "." .. (donde and (" " .. donde .. ".") or ""))
  end
  F.sabe[r.sp] = true
  F.LeerRegenera(r.sp)
  local regenera = F.Regenera(r.sp)
  if regenera and regenera > 0 then return Aviso(r.nombre .. ": " .. T("podrás volver a hacerla en ", "you can make it again in ") .. F.TextoRegenera(regenera) .. ".") end
  local faltan = {}
  for _, q in ipairs(Pedir("GetRecipeRequirements", r.sp) or {}) do if q.met == false then faltan[#faltan + 1] = tostring(q.name) end end
  if #faltan > 0 then return Aviso(T("Para hacer ", "To craft ") .. r.nombre .. T(" necesitas: ", " you need: ") .. table.concat(faltan, ", ") .. ".") end
  if i.disabled then return Aviso(type(i.disabledReason) == "string" and i.disabledReason ~= "" and i.disabledReason or T("El juego no deja hacer esa receta ahora.", "The game does not allow that recipe now.")) end
  n = math.min(n or 1, F.Posibles(r))
  if n < 1 then return Aviso(T("Te faltan materiales.", "You are missing materials.")) end
  if i.canCreateMultiple == false or i.isEnchantingRecipe or regenera then n = 1 end
  local ok, err = pcall(C_TradeSkillUI.CraftRecipe, r.sp, n)
  if not ok then
    if GL.Fallo then GL.Fallo("fabricar " .. tostring(r.sp), err) end
    return Aviso(T("El juego no ha dejado fabricarlo desde aquí. Hazlo en la ventana de la profesión.", "The game did not allow crafting it from here. Do it in the profession window."))
  end
  if i.isEnchantingRecipe then GL.Mensaje(T("Elige ahora qué quieres encantar.", "Now pick what you want to enchant.")) end
  haciendo = { sp = r.sp, n = n, nombre = r.nombre, desde = GetTime() }
  F.cuantas[r.sp] = nil
  Vigilar()
  return true
end

F.leidas = {}
local ev = CreateFrame("Frame")
for _, e in ipairs({ "ADDON_LOADED", "TRADE_SKILL_SHOW", "TRADE_SKILL_CLOSE", "TRADE_SKILL_LIST_UPDATE", "NEW_RECIPE_LEARNED", "PLAYER_REGEN_ENABLED", "UNIT_SPELLCAST_SUCCEEDED" }) do GL.EventoOpcional(ev, e) end
-- Recién hecha una receta, desde la guía o desde la ventana del juego: ¿tarda en volver? Si es así se leen todas, que las transmutaciones comparten la espera
local function Hecha(sp)
  local i = Propia()
  if not i or not (C_Timer and C_Timer.After) then return end
  local skill = GL.Recetas103 and (GL.Recetas103.Hay(i.professionID) and i.professionID or i.parentProfessionID)
  if not skill or not GL.Recetas103.Datos(sp, skill) then return end
  C_Timer.After(1, function()
    if not Propia() then return end
    F.LeerRegenera(sp)
    if (F.Regenera(sp) or 0) > 0 then GL.Recetas103.Leer(skill); Repintar() end
  end)
end
ev:SetScript("OnEvent", function(_, e, que, _, sp)
  if e == "ADDON_LOADED" then if que == "Blizzard_Professions" then Esconder() end
  elseif e == "TRADE_SKILL_SHOW" then
    if pidiendo and GetTime() - pidiendo < 3 then
      Esconder()
      if C_Timer and C_Timer.After then C_Timer.After(0, Esconder) end   -- la ventana puede crearse después de este aviso
    elseif escondida and not F.Quedan() then Cerrar() end   -- la has abierto tú: que no se quede escondida
  elseif e == "TRADE_SKILL_LIST_UPDATE" then
    cargada = Pedir("IsDataSourceChanging") ~= true
    -- de paso, cuáles sabes: una vez por profesión y sesión
    local i = cargada and GL.Recetas103 and Propia()
    local skill = i and (GL.Recetas103.Hay(i.professionID) and i.professionID or i.parentProfessionID)
    if skill and not F.leidas[skill] and GL.Recetas103.Leer(skill) then
      F.leidas[skill] = true
      if abierta and not haciendo and not espera then abierta.hasta = GetTime() + 1 end
    end
  elseif e == "UNIT_SPELLCAST_SUCCEEDED" then if Publico(que) and que == "player" and Publico(sp) and Entero(sp) then Hecha(sp) end
  elseif e == "NEW_RECIPE_LEARNED" then if GL.Recetas103 then GL.Recetas103.Aprendida(que) end
  elseif e == "TRADE_SKILL_CLOSE" then
    cargada, F.leidas = nil, {}   -- al volver a abrirla se leen otra vez, por si has aprendido alguna
    if escondida and C_Timer and C_Timer.After then C_Timer.After(0, function() if not Propia() then abierta, espera, pidiendo, pedida = nil, nil, nil, nil; Devolver() end end) end
  elseif e == "PLAYER_REGEN_ENABLED" and escondida and not abierta then Devolver() end
end)
F.EVENTOS = { "TRADE_SKILL_LIST_UPDATE", "TRADE_SKILL_CLOSE", "TRADE_SKILL_CRAFT_BEGIN", "UPDATE_TRADESKILL_CAST_STOPPED", "NEW_RECIPE_LEARNED" }

------------------------------------------------------------------------
-- La tira de una receta: «Crear todo [7]», − 7 +, «Crear»
------------------------------------------------------------------------
F.cuantas = {}   -- [hechizo] = las que has elegido
F.sabe = {}      -- [hechizo] = true si el juego ha dicho que la sabes
local tiras = {}
local function Limitar(t, n) return math.max(1, math.min(t.max, math.floor(tonumber(n) or 1))) end
local function Elegidas(t) return t.max > 0 and Limitar(t, F.cuantas[t.receta.sp] or t.pide) or 0 end
local function Poner(t, n)
  if t.max < 1 then return end
  F.cuantas[t.receta.sp] = Limitar(t, n)
  t.caja:SetText(tostring(F.cuantas[t.receta.sp]))
end
local function Lanzar(t, n)
  t.caja:ClearFocus()
  F.Fabricar(t.receta, n)
  Repintar()
end
local function CrearTira(padre)
  local V = GL.V103
  local t = CreateFrame("Frame", nil, padre)
  local function B(texto, fn, estilo) local b = V.Boton(t, fn, estilo); b.texto:SetText(texto); return b end
  t.todo = B("", function() Lanzar(t, t.max) end)
  t.menos = B("–", function() Poner(t, Elegidas(t) - 1) end)
  t.mas = B("+", function() Poner(t, Elegidas(t) + 1) end)
  t.crear = B("", function() Lanzar(t, Elegidas(t)) end, "accion")
  for _, b in ipairs({ t.todo, t.crear }) do
    b:HookScript("OnMouseDown", function(self, boton) if boton == "LeftButton" and self:IsEnabled() then F.Abrir(t.receta.skill) end end)
  end
  local e = CreateFrame("EditBox", nil, t, BackdropTemplateMixin and "BackdropTemplate" or nil)
  e:SetAutoFocus(false); e:SetNumeric(true); e:SetMaxLetters(3); e:SetJustifyH("CENTER")
  e:SetFontObject(ChatFontNormal or GameFontHighlightSmall)
  if GL.Caja and GL.COLOR then GL.Caja(e, { 0, 0, 0, 0.4 }, GL.COLOR.botonBorde) end
  e:SetScript("OnEditFocusLost", function(self) if t.max > 0 then Poner(t, self:GetText()) end; if self.HighlightText then self:HighlightText(0, 0) end end)
  e:SetScript("OnEditFocusGained", function(self) if self.HighlightText then self:HighlightText() end end)
  e:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
  e:SetScript("OnEscapePressed", function(self) self:SetText(tostring(Elegidas(t))); self:ClearFocus() end)
  t:HookScript("OnHide", function() e:ClearFocus() end)
  t.caja = e
  return t
end
-- Mientras se ve un tiempo, la cuenta atrás baja sola: cada minuto, o justo al acabar
local contando
function F.Contar(s)
  if contando or not (C_Timer and C_Timer.After) then return end
  contando = true
  C_Timer.After(math.min(60, math.max(1, s % 60 + 0.5)), function()
    contando = nil
    local v = GL.Vista103 and GL.Vista103("oficios")
    if v and v.panel and v.panel:IsVisible() then v.Refrescar() end
  end)
end
-- pide: las que hacen falta; lo que sale puesto en la casilla
function F.Tira(c, receta, pide)
  local V = GL.V103
  local t = tiras[receta.sp]
  if not t then t = CrearTira(c.cuerpo); tiras[receta.sp] = t end
  local encanta = receta.skill == 333 and not receta.item   -- se encanta una pieza cada vez, que se elige después
  local regenera = F.Regenera(receta.sp)
  local falta = regenera and regenera > 0 and regenera or nil
  t.receta, t.pide, t.max = receta, pide, math.min((encanta or regenera) and 1 or 999, F.Posibles(receta))
  local quedan, h = F.Quedan()
  local mia = quedan and h.sp == receta.sp
  local libre = t.max > 0 and not quedan and not falta
  local w, alto, pie = c.ancho, 23, 3
  local wTodo, wCrear, wNum = math.floor(w * 0.34), math.floor(w * 0.34), 24
  t.todo.texto:SetText(T("Crear todo", "Craft all") .. " [" .. t.max .. "]")
  t.crear.texto:SetText(mia and (T("Quedan ", "Left: ") .. quedan) or falta and F.TextoRegenera(falta) or F.Espera(receta.sp) and T("Pulsa otra vez", "Click again") or encanta and T("Encantar", "Enchant") or T("Crear", "Craft"))
  t.crear.ayudaTitulo, t.todo.ayudaTitulo = receta.nombre, receta.nombre
  local ayuda = mia and T("Si te mueves, se para.", "It stops if you move.") or falta and T("Aún no se puede repetir.", "Not ready again yet.") or t.max < 1 and T("Te faltan materiales.", "You are missing materials.")
    or receta.hace > 1 and (T("Cada vez salen ", "Each craft makes ") .. receta.hace .. ".") or nil
  t.crear.ayudaTexto, t.todo.ayudaTexto = ayuda, ayuda
  V.Pos(t.todo, t, 0, 1, wTodo, alto)
  V.Pos(t.menos, t, wTodo + 3, 1, wNum, alto)
  V.Pos(t.caja, t, wTodo + wNum + 6, 1, w - wTodo - wCrear - 2 * wNum - 12, alto)
  V.Pos(t.mas, t, w - wCrear - wNum - 3, 1, wNum, alto)
  V.Pos(t.crear, t, w - wCrear, 1, wCrear, alto)
  for _, b in ipairs({ t.todo, t.menos, t.mas, t.crear }) do V.Habilitar(b, libre) end
  t.caja:SetAlpha(libre and 1 or 0.5); t.caja:EnableMouse(libre)
  if not (t.caja.HasFocus and t.caja:HasFocus()) then t.caja:SetText(tostring(Elegidas(t))) end
  c:Marco(t, alto + pie)
  if falta and not mia then
    local cuando = F.CuandoRegenera(falta)
    c:Fila({ icono = "Interface\\Icons\\INV_Misc_PocketWatch_01", ladoIcono = 24, nombre = "|cffff7070" .. T("Disponible en ", "Ready in ") .. F.TextoRegenera(falta) .. GL.colores.FIN, detalle = cuando and cuando:gsub("^%l", string.upper) or nil, alto = 34 })
    F.Contar(falta)
  elseif regenera == 0 and not mia then
    c:Fila({ icono = "Interface\\RaidFrame\\ReadyCheck-Ready", coords = { 0, 1, 0, 1 }, ladoIcono = 18, nombre = GL.colores.VERDE .. T("Ya se puede volver a hacer", "Ready to make again") .. GL.colores.FIN, alto = 26 })
  end
  return t
end

------------------------------------------------------------------------
-- Dónde se consigue un material
------------------------------------------------------------------------
local CAPITALES = { [1453] = 1, [1455] = 2, [1457] = 3, [1454] = 1, [1456] = 2, [1458] = 3 }
local vendedores, cerca = nil, {}
function F.NombreMapa(m)
  local ok, i = pcall(function() return C_Map.GetMapInfo(m) end)
  if ok and Publico(i) and type(i) == "table" and Publico(i.name) and type(i.name) == "string" then return i.name end
end
-- El vendedor más a mano de tu bando; sin posición o en otro continente, el de la capital. { n, m, x, y, z }
function F.Vendedor(id)
  if not vendedores then
    vendedores = {}
    local bando = UnitFactionGroup("player")
    local mio = bando == "Horde" and "H" or bando == "Alliance" and "A" or "N"
    for _, x in ipairs(GL.VENDEDORES_MATERIAL103 or {}) do
      if x[5] == "N" or x[5] == mio then
        local d = { n = x[1], m = x[2], x = x[3], y = x[4], z = F.NombreMapa(x[2]) }
        for _, o in ipairs(x[6]) do vendedores[o] = vendedores[o] or {}; table.insert(vendedores[o], d) end
      end
    end
  end
  return F.MasCerca(id, vendedores[id] or {})
end
-- El más a mano de una lista; se recuerda 20 segundos
function F.MasCerca(clave, lista)
  local v = cerca[clave]
  if v and GetTime() - v.cuando < 20 then return v.destino end
  local mejor, menos
  for _, d in ipairs(lista) do
    local ok, este, _, dist = pcall(GL.Vector or error, d)
    local n = ok and este and type(dist) == "number" and dist or 1e8 + (CAPITALES[d.m] or 9)
    if not menos or n < menos then mejor, menos = d, n end
  end
  cerca[clave] = { destino = mejor, cuando = GetTime() }
  return mejor
end
local NOMBRES = { [164] = "Herrería", [165] = "Peletería", [171] = "Alquimia", [185] = "Cocina", [186] = "Minería", [197] = "Sastrería", [202] = "Ingeniería", [129] = "Primeros auxilios", [333] = "Encantamiento", [182] = "Herboristería", [393] = "Desuello", [356] = "Pesca" }
-- texto, destino (para la flecha) y receta con la que lo haces tú
function F.Conseguir(id)
  local d, r = F.Vendedor(id), F.DeObjeto(id)
  local mia = r and GL.NivelProfesion and GL.NivelProfesion({ skill = r.skill })
  if d then return T("Se compra: ", "Sold by: ") .. (d.z and (d.z .. " (" .. d.n .. ")") or d.n), d, mia and r or nil end
  if r then
    if mia then return T("Lo haces tú", "You craft it"), nil, r end
    return T("Se hace con ", "Made with ") .. GL.L(NOMBRES[r.skill] or "?") .. T(", o en subasta", ", or auction"), nil
  end
  if Recoge(id) then return GL.L(NOMBRES[Recoge(id)]) .. T(" o subasta", " or auction") end
  return T("Botín o subasta", "Loot or auction")
end

-- ¿Hay algo que puedas hacer ya para llegar a esa receta?
local function AlgoQueHacer(r, hondo)
  if F.Posibles(r) > 0 then return true end
  if hondo >= F.MAX_NIVELES then return false end
  for _, x in ipairs(r.mats) do
    local q = Tengo(x[1]) < x[2] and F.DeObjeto(x[1])
    if q and AlgoQueHacer(q, hondo + 1) then return true end
  end
  return false
end
-- Las filas de materiales: lo que falta dice dónde se consigue; lo que puedes hacer, su tira y sus propios materiales debajo
-- lista = { { id, cantidad, nombre, incompleto, uno }, … }; con uno, salen lo que pide una fabricación y el total: 6 / 3 / 21
function F.Materiales(c, lista, hondo, vistos)
  local V, C = GL.V103, GL.colores
  hondo, vistos = hondo or 1, vistos or {}
  for _, m in ipairs(lista) do
    local n = F.Tengo(m.id)
    local listo = n and not m.incompleto and n >= m.cantidad
    local texto, destino, r
    if not listo then texto, destino, r = F.Conseguir(m.id) end
    if r and vistos[r.sp] then r = nil end
    local nombre = GL.NombreMaterialR11 and GL.NombreMaterialR11(m.id, m.nombre) or m.nombre or "?"
    c:Fila({ icono = V.IconoObjeto(m.id) or "Interface\\Icons\\INV_Misc_QuestionMark", objeto = m.id, sello = listo and "hecho" or nil, gris = n == 0, nombre = nombre, sangria = 8 + (hondo - 1) * 14, ladoIcono = hondo > 1 and 22 or nil,
      dato = (listo and C.VERDE or m.uno and n and n < m.uno and "|cffff7070" or C.AMARILLO) .. (n or "?") .. C.FIN .. (m.uno and (" / " .. C.BLANCO .. m.uno .. C.FIN) or "") .. C.GRIS .. " / " .. (m.incompleto and (m.cantidad > 0 and m.cantidad .. "+?" or "?") or m.cantidad) .. C.FIN,
      detalle = texto, detalleAncho = true, arribaDato = true, destino = destino, alto = not texto and 28 or nil })
    if r and hondo < F.MAX_NIVELES then
      vistos[r.sp] = true
      local veces = math.max(1, math.ceil(((m.cantidad or 0) - (n or 0)) / r.hace))
      local datos = GL.Recetas103 and GL.Recetas103.Datos(r.sp, r.skill)
      if datos and GL.Recetas103.Sabe(datos) == false then GL.Recetas103.Aprender(c, datos, GL.NivelProfesion and GL.NivelProfesion({ skill = r.skill }), false)   -- no la sabes: quién la enseña
      elseif F.Disponible() and (F.Posibles(r) > 0 or (F.Regenera(r.sp) or 0) > 0 or F.Quedan() and haciendo.sp == r.sp) then F.Tira(c, r, veces) end
      local otros = {}
      for _, x in ipairs(r.mats) do
        -- si se compra, de lo suyo solo sale lo que ya puedas hacer
        local q = destino and F.DeObjeto(x[1])
        if not destino or q and AlgoQueHacer(q, hondo + 1) then otros[#otros + 1] = { id = x[1], cantidad = x[2] * veces, uno = m.uno and x[2], nombre = nombres[x[1]] } end
      end
      F.Materiales(c, otros, hondo + 1, vistos)
      vistos[r.sp] = nil
    end
  end
end
-- La receta del tramo y cuántas faltan; nil si ese tramo no se fabrica
function F.DelTramo(paso, nivel, skill)
  if not F.Disponible() or type(paso) ~= "table" or not paso.sp975 or not nivel then return nil end
  local r = F.Receta(paso.sp975, skill)
  local veces = r and GL.FabricacionesProfesion975 and GL.FabricacionesProfesion975(paso.d, paso.h, paso.c975, nivel)
  if not Entero(veces) then return nil end
  r.skill = skill or r.skill
  return r, veces
end
