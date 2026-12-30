-- Pantalla.lua (7.5.10 y 7.5.11): barra de iconos en pantalla, fuera de la ventana (como la flecha).
-- Buffs de tu clase que te faltan (0/1; en grupo o banda, los que das a otros cuentan cuántos lo tienen) y la
-- mascota del cazador o el demonio del brujo con su estado. Cada icono se quita cuando ya está puesto.
-- Se mueve arrastrando y se apaga en Opciones > Ajustes. 7.9.8: también en combate. Creado por JKRiveroF.
local _, GL = ...
if type(GL) ~= "table" then return end
local L = GL.L

local C = GL.colores
local function DB() return GuiaAventureroDB end
local LADO, MAX = 36, 8

------------------------------------------------------------------------
-- Buffs por clase: ids del hechizo base (el nombre y el icono se leen del juego); alt = versiones que también
-- valen (las de grupo); grupo = se da a los demás y cuenta el grupo o la banda; uno = vale cualquiera de la lista.
------------------------------------------------------------------------
-- 7.9.2: todos los rangos de cada hechizo. Este cliente solo da por sabido el rango más alto, así que con el
-- rango 1 no salía ningún icono (el mago de nivel 19 tiene Armadura de escarcha rango 2, no el 1).
local BUFFS = {
  MAGE = { { ids = { 10157, 10156, 1461, 1460, 1459 }, alt = { 23028 }, grupo = true },
    { ids = { 22783, 22782, 6117, 10220, 10219, 7320, 7302, 7301, 7300, 168 }, uno = true, n = L"una armadura" },
    -- Las modificaciones de magia son alternativas situacionales, no un requisito de cobertura.
    { ids = { 10174, 10173, 8451, 8450, 604 }, alt = { 10170, 10169, 8455, 1008 }, soloAuraAlt = true, solo = true, situacional = true },
    { ids = { 10174, 10173, 8451, 8450, 604, 10170, 10169, 8455, 1008 }, soloGrupo = true, situacional = true,
      n = L"Atenuar o amplificar magia (según encuentro)" } },
  PRIEST = { { ids = { 10938, 10937, 2791, 1245, 1244, 1243 }, alt = { 21562, 21564 }, grupo = true },
    { ids = { 10952, 10951, 1006, 602, 7128, 588 } },
    { ids = { 27841, 14819, 14818, 14752 }, alt = { 27681 }, grupo = true },
    { ids = { 10958, 10957, 976 }, alt = { 27683 }, grupo = true },
    { ids = { 19312, 19311, 19310, 19309, 19308, 18137 } },
    { ids = { 19266, 19265, 19264, 19262, 19261, 2652, 2943 } },
    { ids = { 15473 }, roles = { ["Sombra"] = true }, sugerencia = true },
    { ids = { 6346 }, situacional = true, n = L"Resguardo de miedo (elige el objetivo adecuado)" } },
  WARRIOR = { { ids = { 25289, 11551, 11550, 11549, 6192, 5242, 6673 }, grupo = true },
    -- Existe una ficha de Grito de orden, pero su aprendizaje efectivo está por confirmar.
    -- No inferir disponibilidad por nivel ni cobertura de banda.
    { ids = { 403215 }, situacional = true } },
  DRUID = { { ids = { 9885, 9884, 8907, 5234, 6756, 5232, 1126 }, alt = { 21849, 21850 }, grupo = true },
    { ids = { 9910, 9756, 8914, 1075, 782, 467 }, grupo = true, tanques = true } },
  PALADIN = {
    { ids = { 10293, 10292, 1032, 10291, 643, 10290, 465, 10301, 10300, 10299, 10298, 7294, 19746,
        19896, 19895, 19876, 19898, 19897, 19888, 19900, 19899, 19891 }, uno = true, n = L"un aura" },
    -- Una bendición duradera válida por objetivo; no exigir todas las alternativas.
    { ids = { 25291, 19838, 19837, 19836, 19835, 19834, 19740, 25290, 19854, 19853, 19852, 19850, 19742, 20217 },
      alt = { 25782, 25894, 25898 }, uno = true, grupo = true, n = L"una bendición" },
    { ids = { 20293, 20292, 20291, 20290, 20289, 20288, 20287, 20154, 21084,
        20308, 20307, 20306, 20305, 20162, 21082, 20920, 20919, 20918, 20915, 20375,
        20349, 20348, 20347, 20165, 20357, 20356, 20166, 20164, 20423, 20422, 20421, 20419, 20163, 1311656, 1311649 },
      uno = true, n = L"un sello", roles = { ["Protección"] = true, ["Reprensión"] = true }, sugerencia = true },
    { ids = { 25780 }, roles = { ["Protección"] = true } },
  },
  WARLOCK = { { ids = { 11735, 11734, 11733, 1086, 706, 696, 687 }, uno = true, n = L"una armadura" },
    -- Utilidades de encuentro: no exigirlas a todos los aliados.
    { ids = { 5697 }, situacional = true, agua = true },
    { ids = { 11743, 2970, 132 }, situacional = true } },
  HUNTER = { { ids = { 25296, 14322, 14321, 14320, 14319, 14318, 13165, 13163, 5118, 13159,
        1299447, 1299446, 1299445, 13161, 20190, 20043 }, uno = true, n = L"un aspecto" },
    -- Aspectos mutuamente excluyentes; el aura de disparo es independiente.
    { ids = { 20906, 20905, 19506, 1299348, 1299346 }, grupo = true } },
  SHAMAN = { { ids = { 408510, 10432, 10431, 8134, 945, 905, 325, 324 }, alt = { 409941, 408511 }, soloAuraAlt = true, uno = true, n = L"un escudo elemental" } },
}

local secreto = false
local function Secreto(v) return issecretvalue and issecretvalue(v) and true or false end
local function NombreHechizo(id)
  if C_Spell and C_Spell.GetSpellInfo then
    local ok, i = pcall(C_Spell.GetSpellInfo, id)
    if ok and not Secreto(i) and type(i) == "table" and not Secreto(i.name) and type(i.name)=="string" then return i.name, not Secreto(i.iconID) and i.iconID or nil end
  end
  if GetSpellInfo then
    local ok, n, _, icono = pcall(GetSpellInfo,id)
    if ok and not Secreto(n) and type(n)=="string" then return n, not Secreto(icono) and icono or nil end
  end
  return nil
end

-- Nombres de los hechizos del libro (se rehace al aprender hechizos)
local conocidos = nil
local function Conocidos()
  if conocidos then return conocidos end
  conocidos = {}
  local tipo = BOOKTYPE_SPELL or "spell"
  local leidos = 0
  if GetSpellBookItemName then
    for i = 1, 1000 do
      local ok, n = pcall(GetSpellBookItemName, i, tipo)
      if not ok or Secreto(n) or type(n)~="string" then break end
      conocidos[n] = true; leidos = leidos + 1
    end
  end
  -- 7.6.6: clientes sin la función antigua del libro
  if leidos == 0 and C_SpellBook and C_SpellBook.GetSpellBookItemName then
    local banco = Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player or 0
    for i = 1, 1000 do
      local ok, n = pcall(C_SpellBook.GetSpellBookItemName, i, banco)
      if not ok or Secreto(n) or type(n)~="string" then break end
      conocidos[n] = true; leidos = leidos + 1
    end
  end
  local r = conocidos
  if leidos == 0 then conocidos = nil end   -- libro aún sin cargar: no se guarda vacío
  return r
end

-- 7.6.6: ¿sabes el hechizo? Por el libro (nombre) o, si el libro no lo da, preguntando al juego por el id.
local function Sabe(libro, nombre, id)
  if libro[nombre] then return true end
  local function Si(fn) if not fn then return false end local ok, v = pcall(fn, id); return ok and not Secreto(v) and v == true end
  return Si(IsSpellKnown) or Si(IsPlayerSpell) or Si(C_SpellBook and C_SpellBook.IsSpellKnown) or false
end

-- 8.9.3: en combate el cliente de Forever da los nombres de los buffs como «valores secretos» que no se pueden
-- comparar: la guía no los veía y sacaba los iconos aunque los tuvieras puestos. Si pasa, se marca aquí.
local cacheAuras
local function NumeroSeguro(v)
  return not Secreto(v) and type(v)=="number" and v==v and v>=0 and v<math.huge
end
local function LeerBuffs(unidad)
  local r = {}
  for i = 1, 255 do
    local ok,n,cargas,vence
    if C_UnitAuras and C_UnitAuras.GetBuffDataByIndex then
      local a
      ok,a=pcall(C_UnitAuras.GetBuffDataByIndex, unidad, i)
      if not ok or Secreto(a) or (a~=nil and type(a)~="table") then secreto=true; return r end
      if a then n,cargas,vence=a.name,a.applications,a.expirationTime end
      if a and not Secreto(n) and type(n)~="string" then secreto=true; return r end
    elseif UnitBuff then
      local icono, dispel, dur
      ok,n,icono,cargas,dispel,dur,vence=pcall(UnitBuff,unidad,i)
    else secreto=true; return r end
    if not ok or Secreto(n) then secreto=true; return r end
    if n==nil then return r end
    if type(n)~="string" then secreto=true; return r end
    local previo=r[n]
    local info={vence=NumeroSeguro(vence) and vence or nil,cargas=NumeroSeguro(cargas) and cargas or nil}
    if not previo or (info.vence and previo.vence and info.vence>previo.vence) then r[n]=info end
  end
  secreto=true -- límite defensivo: no certificar ausencia si la lista quedó truncada
  return r
end
local function Buffs(unidad)
  if cacheAuras and cacheAuras[unidad] then return cacheAuras[unidad] end
  local r=LeerBuffs(unidad)
  if cacheAuras then cacheAuras[unidad]=r end
  return r
end

local function NombreUnidad(u)
  if UnitName then local ok,n=pcall(UnitName,u);if ok and not Secreto(n) and type(n)=="string" then return n end end
  return u
end
local function Unidades()
  local u = { "player" }
  if IsInRaid and IsInRaid() then
    u = {}
    for i = 1, 40 do if UnitExists("raid" .. i) then table.insert(u, "raid" .. i) end end
  elseif IsInGroup and IsInGroup() then
    for i = 1, 4 do if UnitExists("party" .. i) then table.insert(u, "party" .. i) end end
  end
  local vivas = {}
  for _, x in ipairs(u) do
    local ok1,muerto,ok2,conectado=true,false,true,true
    if UnitIsDeadOrGhost then ok1,muerto=pcall(UnitIsDeadOrGhost,x) end
    if UnitIsConnected then ok2,conectado=pcall(UnitIsConnected,x) end
    if not ok1 or not ok2 or Secreto(muerto) or Secreto(conectado) then secreto=true
    elseif not muerto and conectado then table.insert(vivas,x) end
  end
  return vivas
end

-- A11 R2: preparación de armas y tótems; las API de encantamientos no distinguen
-- por sí solas veneno, piedra, aceite o imbuición en Forever.
local VENENOS = { 11343,11342,11341,8691,8687,8681,25347,11358,11357,2837,2835,3421,3420,11400,8694,5763,13230,13229,13228,13220 }
local IMBUIR = { 16362,10486,8235,8232,16342,16341,16339,8030,8027,8024,16356,16355,10456,8038,8033,16316,16315,16314,10399,8019,8018,8017 }
local function Familia(libro, ids)
  local nombres, icono, sabe = {}, nil, false
  for _, id in ipairs(ids) do
    local n, ic = NombreHechizo(id)
    if n and not Secreto(n) then
      nombres[n] = true
      if not sabe and Sabe(libro,n,id) then sabe, icono = true,ic end
    end
  end
  return sabe, icono, nombres
end
local function ArmaValida(slot)
  if not GetInventoryItemLink then return nil end
  local ok, enlace = pcall(GetInventoryItemLink, "player", slot)
  if not ok or Secreto(enlace) or not enlace then return nil end
  local fn = C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant
  if not fn then return nil end
  local bien, _, _, _, _, _, clase, sub = pcall(fn, enlace)
  if not bien or Secreto(clase) or Secreto(sub) or clase ~= 2 or type(sub) ~= "number" then return nil end
  -- Hachas, mazas, espadas, armas de asta, bastones, puños y dagas.
  return ({[0]=true,[1]=true,[4]=true,[5]=true,[6]=true,[7]=true,[8]=true,[10]=true,[13]=true,[15]=true})[sub] == true
end
local function EfectoArma(slot,nombres)
  local fn = C_TooltipInfo and C_TooltipInfo.GetInventoryItem
  if not fn then return nil end
  local ok, t = pcall(fn,"player",slot)
  if not ok or type(t) ~= "table" or type(t.lines) ~= "table" or #t.lines < 2 then return nil end
  for i=2,#t.lines do
    local linea=t.lines[i].leftText
    if Secreto(linea) then return nil end
    if type(linea)=="string" then
      -- No coincidir con una descripción arbitraria: nombre al comienzo de la línea,
      -- seguido sólo de rango y/o duración entre paréntesis.
      for n in pairs(nombres) do
        if linea:sub(1,#n)==n then
          local resto=linea:sub(#n+1)
          if resto=="" or resto:match("^%s+[IVX]+%s*%b()$") or resto:match("^%s+%d+%s*%b()$") or resto:match("^%s*%b()$") then return true end
        end
      end
    end
  end
  return false
end
local function PrepararArmas(lista, clase, libro)
  local picaro=clase=="ROGUE"
  local sabe, icono, nombres=Familia(libro,picaro and VENENOS or IMBUIR)
  if not sabe then return end
  local ok, principal, secundaria, tiempoP, cargasP, tiempoS, cargasS
  if GetWeaponEnchantInfo then
    local a,b,c,d,e,f,g
    ok,a,b,c,d,e,f,g=pcall(GetWeaponEnchantInfo)
    tiempoP,cargasP,tiempoS,cargasS=b,c,f,g
    -- Devuelve cuatro campos por mano: existe, duración, cargas, enchantID.
    principal, secundaria=a,e
  end
  for _, slot in ipairs(picaro and {16,17} or {16}) do
    if ArmaValida(slot) then
      local efecto=EfectoArma(slot,nombres)
      local temporal,tiempo,cargas
      if slot==16 then temporal,tiempo,cargas=principal,tiempoP,cargasP else temporal,tiempo,cargas=secundaria,tiempoS,cargasS end
      -- No convertir una lectura parcial, aceite/piedra u otro encantamiento en un éxito.
      if efecto~=true then
        local falta=efecto==false and ok and not Secreto(temporal) and temporal==false
        local mano=slot==16 and L"Mano principal" or L"Mano secundaria"
        local titulo=picaro and L"Veneno" or L"Imbuición de arma"
        table.insert(lista,{icono=icono or "Interface\\Icons\\Ability_Poisons",texto=falta and "0/1" or "?/1",color=falta and "|cffff7070" or C.AMARILLO,
          titulo=titulo.." - "..mano..(falta and "" or " - "..L"Sin confirmar"),
          temporal=ok and not Secreto(temporal) and temporal==true and {ms=NumeroSeguro(tiempo) and tiempo or nil,cargas=NumeroSeguro(cargas) and cargas or nil} or nil})
      end
    end
  end
end
-- Orden de GetTotemInfo: fuego, tierra, agua, aire. Es una sugerencia en grupo,
-- no una exigencia de mantener cuatro tótems fuera de combate/solo.
local TOTEMS = {
  {5176,"Tótem de fuego",{16387,10526,8249,8227,8181,10478,10479}},
  {5175,"Tótem de tierra",{10442,8161,8160,8075,8071,8154,8155,10406,10407,10408,8143}},
  {5177,"Tótem de agua",{10497,10496,10495,5675,10463,10462,6377,6375,5394,8166,8170,8184,10537,10538,16190}},
  {5178,"Tótem de aire",{10614,10613,8512,10627,8835,10595,10600,10601,8177,15107,15111,15112}},
}
local function PrepararTotems(lista,libro)
  if not GetTotemInfo or not ((IsInGroup and IsInGroup()) or (IsInRaid and IsInRaid())) then return end
  for slot,datos in ipairs(TOTEMS) do
    local sabe,icono=Familia(libro,datos[3])
    if sabe and GL.TotemChamanEnBolsas then
      local ok,tiene=pcall(GL.TotemChamanEnBolsas,datos[1])
      if ok and tiene==true then
        local bien,activo=pcall(GetTotemInfo,slot)
        if bien and not Secreto(activo) and activo==false then
          table.insert(lista,{icono=icono,texto="0/1",color=C.AMARILLO,titulo=L(datos[2]).." - "..L"Sugerencia de grupo"})
        end
      end
    end
  end
end

-- A11 R3: formas de combate son una sugerencia de grupo según el plan, no un buff obligatorio.
-- No pedir cambio si ya hay una forma activa, ni si el cliente no permite leerla.
local FORMAS_ROL = {
  ["Feral (oso)"] = {9634,5487}, ["Feral (gato)"] = {768}, ["Equilibrio"] = {24858},
}
local function PrepararForma(lista,libro,rama)
  local ids = FORMAS_ROL[rama]
  if not ids or not GetShapeshiftForm or not ((IsInGroup and IsInGroup()) or (IsInRaid and IsInRaid())) then return end
  local ok, forma = pcall(GetShapeshiftForm)
  if not ok or Secreto(forma) or forma ~= 0 then return end
  local sabe, icono = Familia(libro,ids)
  if sabe then
    table.insert(lista,{icono=icono,texto="0/1",color=C.AMARILLO,titulo=L"Forma de combate sugerida"})
  end
end

-- Actitudes: sólo sugerir si no hay ninguna activa, no forzar un cambio durante el combate.
local ACTITUDES = { ["Protección"] = {71,2457,2458}, ["Furia"] = {2458,2457,71}, ["Armas"] = {2457,2458,71} }
local function PrepararActitud(lista,libro,rama)
  if not GetShapeshiftForm then return end
  local ok, forma = pcall(GetShapeshiftForm)
  if not ok or Secreto(forma) or forma ~= 0 then return end
  local sabe, icono = Familia(libro,ACTITUDES[rama] or {2457,71,2458})
  if sabe then
    table.insert(lista,{icono=icono,texto="0/1",color=C.AMARILLO,titulo=L"Actitud de combate sugerida"})
  end
end

-- Lista de iconos: { icono, texto (0/1, 3/5), faltan = { nombres }, titulo, insignia = textura, coords }
-- A11 R5: estados de mascota independientes del sacrificio y del talento de lobo solitario.
local function BooleanoSeguro(fn, ...)
  if type(fn) ~= "function" then return nil end
  local ok, v = pcall(fn, ...)
  if ok and not Secreto(v) and type(v) == "boolean" then return v end
end
local function TieneFamilia(buffs, ids)
  for _, id in ipairs(ids) do
    local n = NombreHechizo(id)
    if n and not Secreto(n) and buffs[n] then return true end
  end
  return false
end
local DEMONIOS = {688,697,712,713,691} -- sólo se usa una invocación aprendida
local SACRIFICIOS = {18789,18790,18791,18792}
local LOBO = {415370,1310684,409979}
local PACTO = {425464}
local SANGRE = {11767,11766,7805,7804,6307}
local PARANOIA = {19480}
-- Leer acciones de la mascota; no confundir un grimorio aprendido por el jugador
-- ni una habilidad de otra mascota con una facultad del demonio actual.
local function AccionMascota(ids)
  if not GetPetActionInfo then return nil end
  local nombres, porId = {}, {}
  for _,id in ipairs(ids) do
    local n,ic=NombreHechizo(id)
    if n and not Secreto(n) then
      local info={n,ic}; nombres[n]=info; porId[id]=info
    end
  end
  for i=1,10 do
    local ok, accion, textura, esFija, _, _, _, spellID=pcall(GetPetActionInfo,i)
    if ok and not Secreto(accion) and not Secreto(esFija) and not Secreto(spellID) and esFija==false then
      local info=porId[spellID] or nombres[accion]
      if info then return info[1],info[2] or textura end
    end
  end
end
local function SugerirDemonio(lista,libro,mios)
  local sabe, icono = Familia(libro,{19028})
  if sabe and not TieneFamilia(mios,{19028,25228}) then
    local n = NombreHechizo(19028)
    table.insert(lista,{icono=icono,texto="?",color=C.AMARILLO,titulo=n.." - "..L"Uso situacional, no obligatorio"})
  end
  -- Pacto de sangre: cobertura observada del grupo pequeño. En banda no
  -- extender a miembros de otros subgrupos sin datos; mostrar sólo aviso personal.
  local n,ic=AccionMascota(SANGRE)
  if n then
    local enBanda=BooleanoSeguro(IsInRaid)
    local us=enBanda==false and Unidades() or {"player"}
    local con,faltan=0,{}
    for _,u in ipairs(us) do
      if TieneFamilia(u=="player" and mios or Buffs(u),SANGRE) then con=con+1
      else faltan[#faltan+1]=NombreUnidad(u) end
    end
    if con<#us then
      table.insert(lista,{icono=ic,texto=con.."/"..#us,color=C.AMARILLO,
        titulo=n.." - "..L"Efecto de tu demonio (comprueba alcance y autocast)",faltan=faltan})
    end
  end
  n,ic=AccionMascota(PARANOIA)
  if n and not TieneFamilia(mios,PARANOIA) then
    table.insert(lista,{icono=ic,texto="?",color=C.AMARILLO,titulo=n.." - "..L"Efecto de tu demonio (comprueba alcance y autocast)"})
  end
end

-- Los aspectos de grupo son alternativas al aspecto de daño, no requisitos
-- independientes. Mostrar cobertura observada sólo si ya se recibe ese aspecto.
local function CoberturaAspecto(lista,libro,mios)
  for _,e in ipairs({{{20190,20043},true},{{13159},false}}) do
    local ids,banda=e[1],e[2]
    local sabe,ic=Familia(libro,ids)
    if sabe and TieneFamilia(mios,ids) and (banda or BooleanoSeguro(IsInRaid)==false) then
      local us=Unidades(); local con,faltan=0,{}
      for _,u in ipairs(us) do
        if TieneFamilia(u=="player" and mios or Buffs(u),ids) then con=con+1
        else faltan[#faltan+1]=NombreUnidad(u) end
      end
      if con<#us then
        local n=NombreHechizo(ids[1]) or NombreHechizo(ids[#ids])
        table.insert(lista,{icono=ic,texto=con.."/"..#us,color=C.AMARILLO,
          titulo=(n or L"un aspecto").." - "..L"Cobertura observada (depende del alcance)",faltan=faltan})
      end
    end
  end
end

-- 10.1.1 (C18, Alpha 7, refactorización): partes de Calcular con nombre propio. Los bloques no cambian.
-- Si se sabe el buff: su nombre e icono, y todos los nombres que lo cumplen (rangos y alternativos).
local function ConocerBuff(b, libro)
  local nombre, icono, sabe = nil, nil, false
  local valen = {}
  for _, id in ipairs(b.ids) do
    local n, ic = NombreHechizo(id)
    if n then
      valen[n] = true
      if not sabe and Sabe(libro, n, id) then sabe, nombre, icono = true, n, ic end
    end
  end
  for _, id in ipairs(b.alt or {}) do
    local n, ic = NombreHechizo(id)
    if n then
      valen[n] = true
      if not b.soloAuraAlt and not sabe and Sabe(libro, n, id) then sabe, nombre, icono = true, n, ic end
    end
  end
  return nombre, icono, sabe, valen
end

-- Buffs de tanque: solo el jugador y quien tenga el rol TANK.
local function SoloTanques(us)
  local objetivos = {}
  for _, u in ipairs(us) do
    local propio = u == "player"
    if not propio and UnitIsUnit then
      local ok, v = pcall(UnitIsUnit, u, "player")
      propio = ok and not Secreto(v) and v == true
    end
    local ok, rol = false, nil
    if UnitGroupRolesAssigned then ok, rol = pcall(UnitGroupRolesAssigned, u) end
    if propio or (ok and not Secreto(rol) and rol == "TANK") then objetivos[#objetivos+1] = u end
  end
  return objetivos
end

-- Buff de grupo: cuántos lo tienen, quién falta y su duración o cargas.
local function ComprobarGrupoBuff(lista, b, nombre, icono, valen, mios, Tiene)
  local us = Unidades()
  if b.tanques then
    us = SoloTanques(us)
  end
  local con, faltan, metadatos = 0, {}, {}
  for _, u in ipairs(us) do
    local auras=u=="player" and mios or Buffs(u)
    if Tiene(auras) then
      con=con+1
      local elegido
      for n in pairs(valen) do
        local d=auras[n]
        if d and (not elegido or (d.vence or 0)>(elegido.vence or 0)) then elegido=d end
      end
      if elegido then
        local vence=elegido.vence and elegido.vence>0 and elegido.vence or nil
        local cargas=elegido.cargas and elegido.cargas>0 and elegido.cargas or nil
        if vence or cargas then metadatos[#metadatos+1]={unidad=NombreUnidad(u),vence=vence,cargas=cargas} end
      end
    else table.insert(faltan, NombreUnidad(u)) end
  end
  if con < #us then
    table.insert(lista, { icono = icono, texto = con .. "/" .. #us, color = con > 0 and C.AMARILLO or "|cffff7070",
      titulo = b.n and (L"Te falta " .. b.n .. ": " .. nombre) or nombre, faltan = faltan, metadatos=metadatos, valen = #us == 1 and valen or nil })
  end
end

-- Buff propio que falta (o situacional).
local function ComprobarPropioBuff(lista, b, nombre, icono, valen)
  if b.situacional then
    -- Sin contador de incumplimiento: no afirmar que el encuentro necesita este hechizo.
    table.insert(lista, { icono = icono, texto = "?", color = C.AMARILLO,
      titulo = (b.n or nombre) .. " - " .. L"Uso situacional, no obligatorio" })
  else
  table.insert(lista, { icono = icono, texto = "0/1", color = b.sugerencia and C.AMARILLO or "|cffff7070", titulo = b.n and (L"Te falta " .. b.n .. ": " .. nombre) or nombre, valen = valen })
  end
end

-- Mascota o demonio presente: icono, muerte y felicidad (Cazador) o demonio sugerido (Brujo); devuelve si vive.
local function MascotaPresente(lista, cazador, brujo, iconoLlamar, libro, mios)
  local vivo
  local icono = iconoLlamar
  if GetPetIcon then
    local ok,v=pcall(GetPetIcon)
    if ok and not Secreto(v) and v then icono=v end
  end
  local muerto=BooleanoSeguro(UnitIsDead,"pet")
  if muerto==nil then muerto=BooleanoSeguro(UnitIsDeadOrGhost,"pet") end
  vivo=muerto==false
  if muerto==true then
    table.insert(lista,{icono=icono,insignia="Interface\\TargetingFrame\\UI-TargetingFrame-Skull",titulo=L"Tu mascota está muerta"})
  elseif muerto==false and cazador and GetPetHappiness then
    local ok,h=pcall(GetPetHappiness)
    local CARA="Interface\\PetPaperDollFrame\\UI-PetHappiness"
    if ok and not Secreto(h) then
      if h==1 then
        table.insert(lista,{icono=icono,insignia="Interface\\Icons\\INV_Misc_Food_14",titulo=L"Tu mascota está descontenta y hambrienta: dale de comer"})
      elseif h==2 then
        table.insert(lista,{icono=icono,insignia=CARA,coords={0.1875,0.375,0,0.359375},titulo=L"Tu mascota está contenta (pronto tendrá hambre)"})
      elseif h==3 then
        table.insert(lista,{icono=icono,insignia=CARA,coords={0,0.1875,0,0.359375},titulo=L"Tu mascota está alegre",alegre=true})
      end
    end
  elseif muerto==false and brujo then
    SugerirDemonio(lista,libro,mios)
  end
  return vivo
end

-- Mascota o demonio: sin llamar, presente y Sacrificio demoníaco.
local function ComprobarMascota(lista, clase, libro, mios)
  local cazador, brujo = clase == "HUNTER", clase == "WARLOCK"
  if cazador or brujo then
    local sabe, iconoLlamar = Familia(libro,cazador and {883} or DEMONIOS)
    if sabe then
      local existe = BooleanoSeguro(UnitExists,"pet")
      local sacrificado = brujo and TieneFamilia(mios,SACRIFICIOS)
      local lobo = cazador and (Familia(libro,LOBO) or TieneFamilia(mios,LOBO))
      local pacto = brujo and Familia(libro,PACTO)
      -- El talento de Pacto permite conservar el sacrificio con otro demonio.
      -- Un sacrificio sin Pacto o Lobo solitario justifican no tener mascota.
      local vivo = false
      if existe == false then
        if not lobo and not (sacrificado and not pacto) then
          table.insert(lista,{icono=cazador and "Interface\\Icons\\Ability_Hunter_BeastTaming" or "Interface\\Icons\\Spell_Shadow_SummonImp",
            desaturar=true,insignia=iconoLlamar,titulo=cazador and L"Mascota sin llamar" or L"Sin demonio invocado"})
        end
      elseif existe == true then
        vivo = MascotaPresente(lista, cazador, brujo, iconoLlamar, libro, mios)
      end
      -- Con Pacto aprendido y un demonio vivo, recordar el sacrificio como
      -- sugerencia, no ordenar sacrificar la mascota ni asegurar que el CD está libre.
      if brujo and pacto and vivo and not sacrificado then
        local aprendido,ic=Familia(libro,{18788})
        if aprendido then
          table.insert(lista,{icono=ic,texto="?",color=C.AMARILLO,titulo=L"Sacrificio demoníaco (según demonio y estrategia)"})
        end
      end
    end
  end
end

local function Calcular()
  secreto=false; cacheAuras={}
  local lista = {}
  local clase = UnitClass and select(2, UnitClass("player"))
  local libro = Conocidos()
  local mios = Buffs("player")
  local db = DB()
  local rama = type(db) == "table" and db.especializacion or nil
  local enGrupo = (IsInGroup and IsInGroup()) or (IsInRaid and IsInRaid())
  local nadando = false
  if clase == "WARLOCK" and IsSwimming then
    local ok, v = pcall(IsSwimming)
    nadando = ok and not Secreto(v) and v == true
  end
  for _, b in ipairs(BUFFS[clase or ""] or {}) do
    local nombre, icono, sabe, valen = ConocerBuff(b, libro)
    if sabe and (not b.roles or b.roles[rama]) and (not b.solo or not enGrupo) and (not b.soloGrupo or enGrupo) and (not b.agua or nadando) then
      local function Tiene(buffs) for n in pairs(valen) do if buffs[n] then return true end end return false end
      if b.grupo then
        ComprobarGrupoBuff(lista, b, nombre, icono, valen, mios, Tiene)
      elseif not Tiene(mios) then
        ComprobarPropioBuff(lista, b, nombre, icono, valen)
      end
    end
  end
  if clase == "HUNTER" then CoberturaAspecto(lista,libro,mios) end
  if clase == "DRUID" then PrepararForma(lista,libro,rama) end
  if clase == "WARRIOR" then PrepararActitud(lista,libro,rama) end
  if clase == "ROGUE" or clase == "SHAMAN" then PrepararArmas(lista,clase,libro) end
  if clase == "SHAMAN" then PrepararTotems(lista,libro) end
  -- Mascota o demonio: comprobar cada estado por separado.
  ComprobarMascota(lista, clase, libro, mios)
  cacheAuras=nil
  if secreto then return nil end
  return lista
end

------------------------------------------------------------------------
-- Barra
------------------------------------------------------------------------
local barra, botones = nil, {}
local alegreDesde = nil
-- R12: el último listado válido es inmutable para esta barra.
local listaVacia = {}
local listaPintada, alegreOculto, numPintados
local desactualizada=false
local ultimaDesactualizada
local function Ordenar(lista)
  local r={}
  for _,d in ipairs(lista) do if d.texto~="?" and d.texto~="?/1" and not d.alegre then r[#r+1]=d end end
  for _,d in ipairs(lista) do if d.texto=="?" or d.texto=="?/1" or d.alegre then r[#r+1]=d end end
  return r
end

local function Boton(i)
  if botones[i] then return botones[i] end
  local b = CreateFrame("Frame", nil, barra)
  b:SetWidth(LADO); b:SetHeight(LADO)
  b:SetPoint("TOPLEFT", barra, "TOPLEFT", 6 + (i - 1) * (LADO + 8), -6)
  b.tex = b:CreateTexture(nil, "ARTWORK")
  b.tex:SetAllPoints()
  b.tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
  b.insignia = b:CreateTexture(nil, "OVERLAY")
  b.insignia:SetWidth(18); b.insignia:SetHeight(18)
  b.insignia:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 6, -6)
  b.num = GL.Texto(b, "GameFontNormalSmall", "CENTER")
  b.num:SetPoint("TOP", b, "BOTTOM", 0, -2)
  b:EnableMouse(true)
  b:SetScript("OnEnter", function(self)
    if not (GameTooltip and self.dato) then return end
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:SetText(self.dato.titulo or "", 1, 0.82, 0)
    if self.dato.faltan and #self.dato.faltan > 0 then
      GameTooltip:AddLine(L"Sin él: " .. table.concat(self.dato.faltan, ", "), 1, 1, 1, true)
    end
    if desactualizada then GameTooltip:AddLine(L"Última lectura válida; estado actual sin confirmar",1,.82,0,true) end
    if not desactualizada then
      local ahora=GetTime and GetTime()
      for _,m in ipairs(self.dato.metadatos or {}) do
        local texto=m.unidad
        if m.vence and NumeroSeguro(ahora) then texto=texto.." · "..L"Segundos restantes"..": "..math.max(0,math.ceil(m.vence-ahora)) end
        if m.cargas then texto=texto.." · "..L"Aplicaciones"..": "..m.cargas end
        GameTooltip:AddLine(texto,1,1,1,true)
      end
    end
    if not desactualizada and self.dato.temporal then
      local d=self.dato.temporal
      GameTooltip:AddLine(L"Encantamiento temporal sin identificar",1,.82,0,true)
      if d.ms then GameTooltip:AddLine(L"Segundos en la última lectura"..": "..math.ceil(d.ms/1000),1,1,1,true) end
      if d.cargas then GameTooltip:AddLine(L"Cargas"..": "..d.cargas,1,1,1,true) end
    end
    if self.extra then
      GameTooltip:AddLine(L"Otros avisos"..": "..#self.extra,1,.82,0,true)
      for _,d in ipairs(self.extra) do GameTooltip:AddLine((d.texto or "").." "..(d.titulo or ""),1,1,1,true) end
    end
    GameTooltip:Show()
  end)
  b:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
  -- 7.9.8: se arrastra con el botón izquierdo y se suelta al levantarlo (antes se quedaba pegada al ratón)
  b:RegisterForDrag("LeftButton")
  b:SetScript("OnDragStart", function() if not DB().bloqueada then barra:StartMoving(); barra.moviendo = true end end)
  b:SetScript("OnDragStop", function() barra.Soltar() end)
  botones[i] = b
  return b
end

local function Colocar()
  barra:ClearAllPoints()
  local p = DB().posBuffs
  if p then barra:SetPoint(p[1], UIParent, p[2], p[3], p[4])
  elseif GL.flecha then barra:SetPoint("TOP", GL.flecha, "BOTTOM", 0, -6)
  else barra:SetPoint("TOP", UIParent, "TOP", 0, -260) end
end

local function Crear()
  if barra then return end
  barra = CreateFrame("Frame", "GuiaAventureroBuffs", UIParent)
  barra:SetHeight(LADO + 26)
  barra:SetMovable(true)
  barra:SetClampedToScreen(true)
  barra:SetFrameStrata("MEDIUM")
  barra.Guardar = function()
    local p, _, rp, x, y = barra:GetPoint()
    DB().posBuffs = { p, rp, x, y }
  end
  barra.Soltar = function()
    if not barra.moviendo then return end
    barra.moviendo = false
    barra:StopMovingOrSizing()
    barra.Guardar()
  end
  -- red de seguridad: si el botón del ratón ya no está pulsado, se suelta
  barra:SetScript("OnUpdate", function()
    if barra.moviendo and IsMouseButtonDown and not IsMouseButtonDown("LeftButton") then barra.Soltar() end
  end)
  Colocar()
  barra:Hide()
end

-- 10.2.4: desde que empieza un campo de batalla o una arena hasta que acaba, el juego no deja leer los buffs, tampoco fuera de
-- combate. Lo último leído puede llevar media partida viejo: ahí no se avisa de nada que no se pueda comprobar.
local function EnPartidaJcJ()
  if type(IsInInstance) ~= "function" then return false end
  local ok, dentro, tipo = pcall(IsInInstance)
  return ok and not Secreto(dentro) and not Secreto(tipo) and dentro == true and (tipo == "pvp" or tipo == "arena")
end
-- Lo que lanzas tú sí se sabe siempre: si acabas de ponerte lo que faltaba, su icono se va aunque los buffs no se puedan leer.
local function AlLanzar(id)
  if Secreto(id) or type(id) ~= "number" or not GL._ultimaListaBuffs then return end
  local n = NombreHechizo(id)
  if type(n) ~= "string" or Secreto(n) then return end
  local r, quitado = {}, false
  for _, d in ipairs(GL._ultimaListaBuffs) do
    if d.valen and d.valen[n] then quitado = true else r[#r + 1] = d end
  end
  if quitado then GL._ultimaListaBuffs = r end
end

local function Actualizar(recalcular)
  local db = DB()
  if type(db) ~= "table" then return end
  if db.barraBuffs == false then   -- 7.9.8: sigue en combate; solo se quita cada icono cuando el buff está puesto
    if barra then barra:Hide() end
    listaPintada, alegreOculto = nil, nil
    return
  end
  Crear()
  -- 8.9.3: en combate (o si los buffs vienen en secreto) se mantiene lo último que se vio fuera de combate,
  -- sin volver a leerlos; así no salen iconos de buffs que sí llevas puestos
  local enCombate = (InCombatLockdown and InCombatLockdown()) or (UnitAffectingCombat and UnitAffectingCombat("player"))
  secreto = false
  local lista
  if enCombate then desactualizada=true
  elseif recalcular~=false then
    local ok,l=pcall(Calcular);cacheAuras=nil
    desactualizada=not (ok and type(l)=="table" and not secreto)
    if not desactualizada then lista=l;GL._ultimaListaBuffs=l end
  end
  if desactualizada and EnPartidaJcJ() then lista = listaVacia end
  lista = lista or GL._ultimaListaBuffs or listaVacia
  -- La lista guardada no se modifica al caducar el aviso alegre.
  local hayAlegre = false
  for i = 1, #lista do
    if lista[i].alegre then hayAlegre = true; break end
  end
  local ocultarAlegre = false
  if hayAlegre then
    local ahora = (GetTime and GetTime()) or 0
    alegreDesde = alegreDesde or ahora
    ocultarAlegre = ahora - alegreDesde > 10
  else
    alegreDesde = nil
  end
  -- En combate o con auras secretas se reutiliza exactamente la última lista.
  -- No repintar sus iconos si ni el contenido ni la caducidad han cambiado.
  if lista == listaPintada and ocultarAlegre == alegreOculto and desactualizada==ultimaDesactualizada then
    local visible = numPintados > 0
    if (visible or not barra.moviendo) and barra:IsShown() ~= visible then GL.Mostrar(barra, visible) end
    return
  end
  local origen = lista
  if ocultarAlegre then
    lista = {}
    for i = 1, #origen do
      if not origen[i].alegre then lista[#lista + 1] = origen[i] end
    end
  end
  lista=Ordenar(lista)
  local n = math.min(#lista, MAX)
  for i = n + 1, #botones do botones[i]:Hide() end   -- 7.9.8: no se esconden los que siguen (esconderlos soltaba el arrastre)
  for i = 1, n do
    local b, d = Boton(i), lista[i]
    b.dato = d
    b.extra=nil
    if i==n and #lista>MAX then b.extra={};for j=MAX+1,#lista do b.extra[#b.extra+1]=lista[j] end end
    b.tex:SetTexture(d.icono or 134400)
    if b.tex.SetDesaturated then b.tex:SetDesaturated(d.desaturar and true or false) end
    if d.insignia then
      b.insignia:SetTexture(d.insignia)
      if d.coords then b.insignia:SetTexCoord(d.coords[1], d.coords[2], d.coords[3], d.coords[4]) else b.insignia:SetTexCoord(0, 1, 0, 1) end
      b.insignia:Show()
    else
      b.insignia:Hide()
    end
    b.num:SetText((desactualizada and "~" or "")..(d.texto and ((d.color or "") .. d.texto .. C.FIN) or "")..(b.extra and (" +"..#b.extra) or ""))
    b:Show()
  end
  barra:SetWidth(math.max(LADO + 12, 12 + n * (LADO + 8) - 8))
  if n > 0 or not barra.moviendo then GL.Mostrar(barra, n > 0) end
  listaPintada, alegreOculto, numPintados, ultimaDesactualizada = origen, ocultarAlegre, n, desactualizada
end

local ev = CreateFrame("Frame")
local eventosLibro={SPELLS_CHANGED=true,LEARNED_SPELL_IN_SKILL_LINE=true,LEARNED_SPELL_IN_TAB=true,PLAYER_TALENT_UPDATE=true,ACTIVE_TALENT_GROUP_CHANGED=true,PLAYER_SPECIALIZATION_CHANGED=true,PLAYER_ENTERING_WORLD=true}
local RegistrarOpcional=GL.EventoOpcional or GL.Evento
for evento in pairs(eventosLibro) do RegistrarOpcional(ev,evento) end
for _,evento in ipairs({"UNIT_AURA","GROUP_ROSTER_UPDATE","UNIT_CONNECTION","UNIT_FLAGS","UNIT_PET","PET_BAR_UPDATE","UNIT_HAPPINESS","PLAYER_EQUIPMENT_CHANGED","UNIT_INVENTORY_CHANGED","BAG_UPDATE_DELAYED","PLAYER_TOTEM_UPDATE","UPDATE_SHAPESHIFT_FORM","PLAYER_REGEN_DISABLED","PLAYER_REGEN_ENABLED"}) do RegistrarOpcional(ev,evento) end
local pendiente=true
local espera,periodo=0,0
local dbAnterior,ramaAnterior,opcionAnterior,combateAnterior
local function EnCombate()
  return (InCombatLockdown and InCombatLockdown()) or (UnitAffectingCombat and UnitAffectingCombat("player")) or false
end
-- los lanzamientos, solo los tuyos
if ev.RegisterUnitEvent then pcall(ev.RegisterUnitEvent, ev, "UNIT_SPELLCAST_SUCCEEDED", "player") end
ev:SetScript("OnEvent",function(_,evento,unidad,_,hechizo)
  if evento=="UNIT_SPELLCAST_SUCCEEDED" then
    if unidad=="player" then AlLanzar(hechizo); pendiente=true end
    return
  end
  if eventosLibro[evento] then conocidos=nil end
  if evento=="UNIT_AURA" or evento=="UNIT_FLAGS" or evento=="UNIT_CONNECTION" then
    if unidad and unidad~="player" and unidad~="pet" and not unidad:match("^party%d+$") and not unidad:match("^raid%d+$") then return end
  end
  pendiente=true
end)
ev:SetScript("OnUpdate",function(_,dt)
  espera=espera+dt;periodo=periodo+dt
  if espera<0.5 then return end
  espera=0
  local db=DB();local rama=type(db)=="table" and db.especializacion;local opcion=type(db)=="table" and db.barraBuffs;local combate=EnCombate()
  if db~=dbAnterior then GL._ultimaListaBuffs=nil;conocidos=nil;pendiente=true end
  if rama~=ramaAnterior or opcion~=opcionAnterior or combate~=combateAnterior then pendiente=true end
  dbAnterior,ramaAnterior,opcionAnterior,combateAnterior=db,rama,opcion,combate
  local leer=pendiente or periodo>=2
  if leer then pendiente=false;periodo=0 end
  local ok,e=pcall(Actualizar,leer)
  if not ok and not GL._errorBuffs then
    GL._errorBuffs=true
    if GL.Mensaje then GL.Mensaje(L"error en los buffs en pantalla: "..tostring(e)) end
  end
end)
table.insert(GL.alReiniciar, function() if DB() then DB().posBuffs = nil end; if barra then Colocar() end end)

-- Para las pruebas
-- 7.9.2: para el informe de /ga depurar
GL.InformeBuffs = function()
  local db = DB() or {}
  local libro = Conocidos() or {}
  local nLibro = 0; for _ in pairs(libro) do nLibro = nLibro + 1 end
  local okL, lista = pcall(Calcular)
  local nombres = {}
  if okL and type(lista)=="table" then for _, d in ipairs(lista) do table.insert(nombres, tostring(d.titulo)) end end
  local mios = 0; for _ in pairs(Buffs("player")) do mios = mios + 1 end
  return L"opción " .. (db.barraBuffs == false and "apagada" or "encendida") ..
    L", hechizos en el libro " .. nLibro .. L", buffs puestos " .. mios ..
    L", iconos " .. (okL and type(lista)=="table" and (#lista .. (#lista > 0 and (" (" .. table.concat(nombres, ", ") .. ")") or "")) or (L"error: " .. tostring(lista))) ..
    L", barra " .. ((barra and barra:IsShown()) and "visible" or "oculta") .. (db.posBuffs and L", movida" or "")
end
GL._pantalla = { Calcular = Calcular, Actualizar = Actualizar, Olvidar = function() conocidos = nil; cacheAuras=nil; pendiente=true end, Ordenar=Ordenar, AlLanzar=AlLanzar, Barra=function() return barra, botones end }
