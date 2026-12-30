-- R13 (entrega R3): reservas consultivas de objetos entregables antes de aceptar.
-- Catálogo parcial R14. Fuentes: fichas Wowhead Forever de las misiones
-- 555, 565, 627, 713, 714, 715, 716, 1218 y sus objetos, 15-12-2026.
-- Nunca modifica progreso, bolsas, banco, compras ni ventas.
local _, GL = ...
local catalogo = {
  -- L10: productos entregables comerciables contrastados en Forever.
  -- No reservar ingredientes de fabricación ni intentos de cultivo como entrega.
  [1203] = { {3853,1,"Espada ancha de acero lunar","Moonsteel Broadsword"} },
  [4244] = { {10561,1,"Envoltura de mitril","Mithril Casing"} },
  [3842] = { {3825,2,"Elixir de fortaleza inferior","Elixir of Lesser Fortitude"} },
  [3764] = { {11018,20,"Tierra de Un'Goro","Un'Goro Soil"} },
  [3761] = { {11018,20,"Tierra de Un'Goro","Un'Goro Soil"} },
  -- L21: 4496 pide cinco tierras comerciables; la glándula Gorishi requiere misión activa.
  [4496] = { {11018,5,"Tierra de Un'Goro","Un'Goro Soil"} },
  [6026] = { {12359,2,"Lingote de torio","Thorium Bar"}, {11128,1,"Vara de oro","Golden Rod"}, {10562,8,"Bomba altamente explosiva","Hi-Explosive Bomb"}, {10560,8,"Disparador inestable","Unstable Trigger"} },
  -- R73: tubo comerciable para la etapa opcional 174 (Alianza).
  [174] = { {4371,1,"Tubo de bronce","Bronze Tube"} },
  -- R48: 5247 requiere también agua funesta, que se obtiene con el vial de
  -- la misión activa; no se reserva ni se compra anticipadamente.
  [5247] = { {12655,1,"Barra encantada de torio","Enchanted Thorium Bar"}, {11562,5,"Restaurar cristal","Crystal Restore"} },
  -- R14: requisitos de entrega contrastados en Wowhead Forever (15-12-2026).
  -- Solo las cinco misiones iniciales, no sus variantes repetibles.
  [2583] = { {8392,3,"Pulmón de jabalí devastado","Blasted Boar Lung"}, {8393,2,"Pinza de scorpok","Scorpok Pincer"}, {8394,1,"Cerebro de basilisco","Basilisk Brain"} },
  [2585] = { {8393,3,"Pinza de scorpok","Scorpok Pincer"}, {8396,2,"Molleja de buitre","Vulture Gizzard"}, {8392,1,"Pulmón de jabalí devastado","Blasted Boar Lung"} },
  [2581] = { {8391,3,"Papada de hiena risita","Snickerfang Jowl"}, {8392,2,"Pulmón de jabalí devastado","Blasted Boar Lung"}, {8393,1,"Pinza de scorpok","Scorpok Pincer"} },
  [2601] = { {8394,10,"Cerebro de basilisco","Basilisk Brain"}, {8396,2,"Molleja de buitre","Vulture Gizzard"} },
  [2603] = { {8396,10,"Molleja de buitre","Vulture Gizzard"}, {8391,2,"Papada de hiena risita","Snickerfang Jowl"} },
  [3501] = { {10593,1,"Fragmento draenetista imperfecto","Imperfect Draenethyst Fragment"} },
  [4284] = { {11184,7,"Cristal de poder azul","Blue Power Crystal"}, {11185,7,"Cristal de poder verde","Green Power Crystal"}, {11186,7,"Cristal de poder rojo","Red Power Crystal"}, {11188,7,"Cristal de poder amarillo","Yellow Power Crystal"} },
  [338] = {}, -- R13: reserva por capítulos, no por la entrega principal.
  [6504] = {}, -- R67: manual de trituradora, alternativas por capítulo.
  -- R12: objetos comerciables contrastados en Wowhead Forever, 15-12-2026.
  [38] = { {729,3,"Carne fibrosa de buitre","Stringy Vulture Meat"}, {730,3,"Ojo de múrloc","Murloc Eye"}, {731,3,"Morro de dentosangre","Goretusk Snout"}, {732,3,"Okra","Okra"} },
  -- El morro de dentosangre grande de la 92 no se reserva: requiere misión activa.
  [92] = { {1080,5,"Carne de cóndor dura","Tough Condor Meat"}, {1081,5,"Carne de araña crujiente","Crisp Spider Meat"} },
  [418] = { {3172,3,"Intestinos de jabalí","Boar Intestines"}, {3173,3,"Carne de oso","Bear Meat"}, {3174,3,"Icor de araña","Spider Ichor"} },
  [705] = { {4611,9,"Perla azul","Blue Pearl"} },
  [555] = { {3712, 10, "Carne de tortuga", "Turtle Meat"}, {3713, 1, "Especias calmantes", "Soothing Spices"} },
  -- No reservar pieles de yeti: requieren la misión activa.
  [565] = { {2997, 1, "Madeja de paño de lana", "Bolt of Woolen Cloth"}, {2321, 1, "Hilo refinado", "Fine Thread"}, {3719, 1, "Capa de montañés", "Hillman's Cloak"} },
  [627] = { {4278, 4, "Mineral de sangrita inferior", "Lesser Bloodstone Ore"} },
  [1218] = { {3713, 3, "Especias calmantes", "Soothing Spices"} },
  [713] = { {3829, 1, "Aceite de escarcha", "Frost Oil"} },
  [714] = { {4389, 1, "Girocronátomo", "Gyrochronatom"} },
  [715] = { {929, 1, "Poción de curación", "Healing Potion"}, {3823, 1, "Poción de invisibilidad inferior", "Lesser Invisibility Potion"} },
  [716] = { {2868, 1, "Brazales de bronce estampados", "Patterned Bronze Bracers"} },
}
-- Orientación de obtención, sin rutas ni coordenadas no verificadas.
local fuentesR4 = {
  [3853] = {"Herrería o intercambio; conserva una espada sin equipar si vas a hacer la misión 1203", "Blacksmithing or trade; keep one unequipped sword if you plan to do quest 1203"},
  [10561] = {"Ingeniería o intercambio; lleva una envoltura antes de buscar a Memo 01; no es necesario viajar a Tierras Inhóspitas", "Engineering or trade; carry one casing before finding A-Me 01; no trip to the Badlands is required"},
  [3825] = {"Alquimia o intercambio; conserva dos elixires si vas a hacer la misión 3842", "Alchemy or trade; keep two elixirs if you plan to do quest 3842"},
  [11018] = {"Cráter de Un'Goro: conserva el total indicado durante una visita prevista o mediante intercambio (20 para 3764/3761 y 5 para 4496 si están previstas); reserva aparte la tierra para cultivo", "Un'Goro Crater: keep the listed total during a planned visit or via trade (20 for 3764/3761 and 5 for 4496 if planned); keep cultivation soil separate"},
  [12359] = {"Minería: fundir torio, o intercambio; reserva para la entrega 6026", "Mining: smelt thorium, or trade; reserve for quest 6026"},
  [11128] = {"Herrería o intercambio; reserva una vara de oro sin encantar para la entrega 6026", "Blacksmithing or trade; reserve one plain golden rod for quest 6026"},
  [10562] = {"Ingeniería o intercambio; no gastes las ocho bombas reservadas para 6026", "Engineering or trade; do not use the eight bombs reserved for quest 6026"},
  [10560] = {"Ingeniería o intercambio; conserva ocho disparadores para la entrega, aparte de los que uses al fabricar bombas", "Engineering or trade; keep eight triggers for turn-in, separate from those used to craft bombs"},
  [4371] = {"Ingeniería o intercambio; conserva uno para la opcional 174, sin desviarte ni asumir existencias de vendedores", "Engineering or trade; keep one for optional quest 174, without detours or assuming vendor stock"},
  [12655] = {"Encantamiento o subasta; conserva una barra para la etapa 5247 si piensas hacerla", "Enchanting or auction house; keep one bar for stage 5247 if you plan to do it"},
  [11562] = {"Un'Goro: completa Cristales de poder, los tres pilones y Entender el significado; intercambia 10 verdes y 10 amarillos en el pilón norte (56,5 / 12,5) para obtener 6. Guarda 5, no los consumas; no necesitas la 5247 activa", "Un'Goro: finish Crystals of Power, all three pylons and Making Sense of It; exchange 10 green and 10 yellow crystals at the northern pylon (56.5 / 12.5) for 6. Keep 5, do not consume them; quest 5247 need not be active"},
  [8391] = {"Las Tierras Devastadas: hienas risita; conserva el botín durante una visita prevista, sin desviarte antes de tiempo", "Blasted Lands: snickerfang hyenas; keep loot during a planned visit, without an early detour"},
  [8392] = {"Las Tierras Devastadas: jabalíes; conserva el botín durante una visita prevista, sin desviarte antes de tiempo", "Blasted Lands: boars; keep loot during a planned visit, without an early detour"},
  [8393] = {"Las Tierras Devastadas: scorpoks; conserva el botín durante una visita prevista, sin desviarte antes de tiempo", "Blasted Lands: scorpoks; keep loot during a planned visit, without an early detour"},
  [8394] = {"Las Tierras Devastadas: basiliscos; conserva el botín durante una visita prevista, sin desviarte antes de tiempo", "Blasted Lands: basilisks; keep loot during a planned visit, without an early detour"},
  [8396] = {"Las Tierras Devastadas: buitres; conserva el botín durante una visita prevista, sin desviarte antes de tiempo", "Blasted Lands: vultures; keep loot during a planned visit, without an early detour"},
  [10593] = {"Las Tierras Devastadas: enemigos; conserva el botín durante una visita prevista, sin desviarte antes de tiempo", "Blasted Lands: enemies; keep loot during a planned visit, without an early detour"},
  [11184] = {"Cráter de Un'Goro: recoge cristales de color azul al pasar por la zona, antes de visitar a J.D. Collie", "Un'Goro Crater: collect blue crystals while in the zone, before visiting J.D. Collie"},
  [11185] = {"Cráter de Un'Goro: recoge cristales de color verde al pasar por la zona, antes de visitar a J.D. Collie", "Un'Goro Crater: collect green crystals while in the zone, before visiting J.D. Collie"},
  [11186] = {"Cráter de Un'Goro: recoge cristales de color rojo al pasar por la zona, antes de visitar a J.D. Collie", "Un'Goro Crater: collect red crystals while in the zone, before visiting J.D. Collie"},
  [11188] = {"Cráter de Un'Goro: recoge cristales de color amarillo al pasar por la zona, antes de visitar a J.D. Collie", "Un'Goro Crater: collect yellow crystals while in the zone, before visiting J.D. Collie"},
  [729] = {"Buitres de Páramos de Poniente; aprovecha las misiones de la zona", "Vultures in Westfall; collect while questing"},
  [730] = {"Múrlocs de Páramos de Poniente; conserva los ojos que consigas", "Murlocs in Westfall; keep the eyes you loot"},
  [731] = {"Dentosangres de Páramos de Poniente", "Goretusks in Westfall"},
  [732] = {"Cosechadores de Páramos de Poniente; conserva la okra que consigas", "Harvesters in Westfall; keep any okra you loot"},
  [1080] = {"Cóndores de Montañas Crestagrana", "Condors in Redridge Mountains"},
  [1081] = {"Arañas de Montañas Crestagrana; también puedes conservar la carne obtenida en zonas anteriores", "Spiders in Redridge Mountains; keep meat obtained in earlier zones too"},
  [3172] = {"Jabalíes de Loch Modan o Páramos de Poniente", "Boars in Loch Modan or Westfall"},
  [3173] = {"Osos de Loch Modan; guarda la carne que consigas durante el leveo", "Bears in Loch Modan; keep meat obtained while leveling"},
  [3174] = {"Arañas de Loch Modan; guarda el icor durante el leveo", "Spiders in Loch Modan; keep ichor while leveling"},
  [4611] = {"Almejas gigantes del Arrecife Vil, Vega de Tuercespina; conserva 9 antes de ir a Tierras Inhóspitas", "Giant clams at the Vile Reef, Stranglethorn Vale; keep 9 before heading to the Badlands"},
  [3712] = {"Tortugas de Laderas de Trabalomas; conserva la carne que consigas durante el leveo", "Turtles in Hillsbrad Foothills; keep meat obtained while leveling"},
  [3713] = {"Mercaderes de suministros; aprovecha una visita a un poblado", "Trade supplies vendors; use an existing town visit"},
  [2997] = {"Sastrería: conserva paño de lana para fabricar la madeja", "Tailoring: keep wool cloth for the bolt"},
  [2321] = {"Mercaderes de suministros de profesión", "Trade supplies vendors"},
  [3719] = {"Peletería; pide ayuda a un peletero si no puedes fabricarla", "Leatherworking; ask a leatherworker if you cannot craft it"},
  [4278] = {"Minería en la cueva de Mostacho Seco, Tierras Altas de Arathi; si no puedes extraerlo, pide ayuda", "Mining in Drywhisker Gorge cave, Arathi Highlands; ask for help if you cannot mine it"},
}
-- R11: recetas contrastadas en datos de Forever; una elaboración como mínimo.
-- Los ingredientes son alternativas al producto final, nunca entregas de misión.
-- Aceite de escarcha: usar rendimiento mínimo de 1 (puede producir 2).
local recetasR11 = {
  [4371] = {"Ingeniería 105", "Engineering 105", {{2841,2,"Barra de bronce","Bronze Bar"},{2880,1,"Flujo débil","Weak Flux"}}},
  -- R48: intercambio por lotes de seis. Ingredientes adicionales a los
  -- de 4284; no son requisitos directos de la entrega 5247.
  [11562] = {"Pilón norte, tras desbloquearlo", "Northern pylon, after unlocking it", {{11185,10,"Cristal de poder verde","Green Power Crystal"},{11188,10,"Cristal de poder amarillo","Yellow Power Crystal"}}, rendimiento=6},
  [2997] = {"Sastrería", "Tailoring", {{2592,3,"Paño de lana","Wool Cloth"}}},
  [3719] = {"Peletería", "Leatherworking", {{4234,5,"Cuero pesado","Heavy Leather"},{2321,2,"Hilo refinado","Fine Thread"}}},
  [3829] = {"Alquimia", "Alchemy", {{3358,4,"Mostacho de Khadgar","Khadgar's Whisker"},{3819,2,"Invernalia","Wintersbite"},{3372,1,"Vial emplomado","Leaded Vial"}}},
  [4389] = {"Ingeniería", "Engineering", {{3575,1,"Barra de hierro","Iron Bar"},{10558,1,"Núcleo de poder de oro","Gold Power Core"}}},
  [929] = {"Primeros auxilios", "First Aid", {{3372,1,"Vial emplomado","Leaded Vial"},{2692,1,"Especias picantes","Hot Spices"},{2453,1,"Hierba cardenal","Bruiseweed"}}},
  [3823] = {"Alquimia", "Alchemy", {{3818,1,"Pálida","Fadeleaf"},{3355,1,"Acérita salvaje","Wild Steelbloom"},{3372,1,"Vial emplomado","Leaded Vial"}}},
  [2868] = {"Herrería", "Blacksmithing", {{2841,5,"Barra de bronce","Bronze Bar"},{3478,2,"Piedra de pulir burda","Coarse Grinding Stone"}}},
}
local zonasR11 = {
  [2592]={"Humanoides que sueltan lana; aprovecha el leveo", "Humanoids that drop wool; collect while leveling"},
  [4234]={"Desuello de bestias que dan cuero pesado", "Skin beasts that yield heavy leather"},
  [3358]={"Herboristería: Arathi y Vega de Tuercespina (referencia Classic, por validar en Forever)", "Herbalism: Arathi and Stranglethorn Vale (Classic reference, verify in Forever)"},
  [3819]={"Herboristería: Montañas de Alterac (referencia Classic, por validar en Forever)", "Herbalism: Alterac Mountains (Classic reference, verify in Forever)"},
  [2453]={"Herboristería: zonas con hierba cardenal", "Herbalism: areas with Bruiseweed"},
  [3818]={"Herboristería: zonas con pálida", "Herbalism: areas with Fadeleaf"},
  [3355]={"Herboristería: zonas con acérita salvaje", "Herbalism: areas with Wild Steelbloom"},
  [3372]={"Mercader de suministros", "Trade supplies vendor"},
  [2692]={"Mercader de suministros", "Trade supplies vendor"},
  [2321]={"Mercader de suministros", "Trade supplies vendor"},
  [3575]={"Minería: fundir hierro", "Mining: smelt iron"},
  [2841]={"Minería: fundir bronce", "Mining: smelt bronze"},
  [3478]={"Herrería: fabricar con piedra burda", "Blacksmithing: craft from coarse stone"},
  [10558]={"Ingeniería: fabricar núcleo de poder de oro", "Engineering: craft gold power core"},
}
-- R13: las páginas son comerciables; cada capítulo entrega un objeto distinto.
-- Fuente: fichas Forever 338-342, 15-12-2026; no se añaden pasos obligatorios.
local capitulosR13 = {
  {q=339,id=2756,romano="I",paginas={1,4,6,8}},
  {q=340,id=2757,romano="II",paginas={10,11,14,16}},
  {q=341,id=2758,romano="III",paginas={18,20,21,24}},
  {q=342,id=2759,romano="IV",paginas={25,26,27}},
}
-- R67: 6504 (Horda). Fichas Forever y listados de subasta: capítulos
-- 16642-16644; páginas 16645-16656. No asignar tasas ni recomendar farmear.
local manualR67 = {
  {id=16642,paginas={16645,16646,16647,16648}},
  {id=16643,paginas={16649,16650,16651,16652}},
  {id=16644,paginas={16653,16654,16655,16656}},
}
for i,c in ipairs(manualR67) do
  fuentesR4[c.id]={"Manual de trituradora: conserva las páginas "..((i-1)*4+1).."–"..(i*4).." si aparecen durante el leveo; comprueba el banco y combina manualmente solo si falta el capítulo", "Shredder manual: keep pages "..((i-1)*4+1).."–"..(i*4).." if they drop while leveling; check the bank and combine manually only if the chapter is missing"}
  for _,id in ipairs(c.paginas) do
    fuentesR4[id]={"Conserva una copia si aparece; combina manualmente las cuatro páginas del capítulo. No te desvíes para conseguirla", "Keep one copy if it drops; manually combine the four pages in the chapter. Do not detour to obtain it"}
  end
end
local ids = {}
for _,c in ipairs(capitulosR13) do
  ids[c.id]=true
  for _,p in ipairs(c.paginas) do ids[2724+p]=true end
end
for _,c in ipairs(manualR67) do ids[c.id]=true; for _,id in ipairs(c.paginas) do ids[id]=true end end
for _, lista in pairs(catalogo) do for _, m in ipairs(lista) do ids[m[1]] = true end end
for _,receta in pairs(recetasR11) do for _,m in ipairs(receta[3]) do ids[m[1]]=true end end
local bancoAbierto, suspendido, bancoValidado = false, false, false
local function db() return type(GuiaAventureroDB) == "table" and GuiaAventureroDB or nil end
local function cuenta(n)
  if type(issecretvalue)=="function" then local ok,s=pcall(issecretvalue,n); if not ok or s then return nil end end
  if type(n)=="number" and n==n and n>=0 and n<=2147483647 and n%1==0 then return n end
end
local function leer(id)
  if not GL.BolsasProfesion975 then return nil end
  local ok,n=pcall(GL.BolsasProfesion975,id); if ok then return cuenta(n) end
end
local function actualizarBanco()
  -- L37: abrir el banco no acredita una instantánea antigua. Si el lector
  -- desaparece, conservar la última lectura como histórica, no como actual.
  bancoValidado=false
  local d=db(); if not d or not bancoAbierto or (type(GL.InventarioParRutaR30)~="function" and type(GL.InventarioCompraProfesion975)~="function") then return end
  local datos={}
  for id in pairs(ids) do
    local bolsa,total
    if GL.InventarioParRutaR30 then
      local ok,b,t=pcall(GL.InventarioParRutaR30,id)
      if ok then bolsa,total=cuenta(b),cuenta(t) end
    else
      bolsa=leer(id)
      local ok,t=pcall(GL.InventarioCompraProfesion975,id)
      total=ok and cuenta(t) or nil
    end
    if bolsa~=nil and total~=nil and total>=bolsa then datos[id]=total-bolsa end
  end
  -- Una lectura parcial no convierte una cantidad desconocida en cero.
  d.bancoMaterialesRutaR3=datos
  bancoValidado=true
end
function GL.EventoMaterialesRutaR3(e)
  if e=="PLAYER_LOGOUT" or e=="PLAYER_LEAVING_WORLD" then bancoAbierto,suspendido,bancoValidado=false,true,false
  elseif e=="PLAYER_LOGIN" or e=="PLAYER_ENTERING_WORLD" then bancoAbierto,suspendido,bancoValidado=false,false,false
  elseif e=="BANKFRAME_CLOSED" then bancoAbierto,bancoValidado=false,false
  elseif e=="BANKFRAME_OPENED" and not suspendido then bancoAbierto=true; actualizarBanco()
  elseif bancoAbierto and (e=="PLAYERBANKSLOTS_CHANGED" or e=="BAG_UPDATE" or e=="BAG_UPDATE_DELAYED") then actualizarBanco() end
end
-- Indexar únicamente la ruta oficial cargada; las secciones se reconstruyen al cambiar inicio.
-- R15/R16: capitales propias y bancos neutrales por coordenadas de zona.
-- No inferir un banco por estar en una zona ni convertir extras en paradas obligatorias.
local capitalesR15={
  Alliance={[1453]={"Ventormenta","Stormwind"},[1455]={"Forjaz","Ironforge"},[1457]={"Darnassus","Darnassus"}},
  Horde={[1454]={"Orgrimmar","Orgrimmar"},[1456]={"Cima del Trueno","Thunder Bluff"},[1458]={"Entrañas","Undercity"}},
}
-- R16: nombres ES/EN, coordenadas (0-100), radio provisional en % de mapa,
-- reputación de la ciudad goblin cuando se conoce. No se generan destinos nuevos.
local neutralesR16={
  [1434]={"Bahía del Botín","Booty Bay",26.6,76.4,2.5,21},
  [1413]={"Trinquete","Ratchet",62.6,37.4,2.5,470},
  [1446]={"Gadgetzan","Gadgetzan",52.2,28.8,2.5,369},
  [1452]={"Vista Eterna","Everlook",61.4,37,2.5,577},
  [2521]={"Valanaar (Isla Zephras)","Valanaar (Zephras Isle)",57.7,77.1,2.5},
  [2548]={"Puerto Polvofusil (Riverglades)","Powderfuse Port (Riverglades)",76.8,54.2,2.5,2827},
}
local function numeroR16(n)
  if type(issecretvalue)=="function" then local ok,v=pcall(issecretvalue,n); if not ok or v then return nil end end
  if type(n)=="number" and n==n and n>=0 and n<=100 then return n end
end
local function cercaBancoR16(b,x,y)
  x,y=numeroR16(x),numeroR16(y)
  return b and x and y and (x-b[3])^2+(y-b[4])^2<=b[5]^2
end
-- R76: consultar hostilidad incluso sin el lector auxiliar de reputación.
-- Si una API no responde, conservar la indicación condicional, nunca garantizar acceso.
local function booleanoBancoR76(v)
  if type(issecretvalue)=="function" then local ok,secreto=pcall(issecretvalue,v); if not ok or secreto then return nil end end
  if type(v)=="boolean" then return v end
end
local function accesoBancoR16(m,cache)
  if cache and cache[m]~=nil then return cache[m] end
  local b=neutralesR16[m]
  if not b or not b[6] then return true end
  local rango,guerra,reaccionModerna
  if type(GL.ReputacionPorID977)=="function" then
    local ok,f=pcall(GL.ReputacionPorID977,b[6])
    rango=ok and type(f)=="table" and numeroR16(f.rango) or nil
  end
  if C_Reputation and type(C_Reputation.GetFactionDataByID)=="function" then
    local ok,reaccion,enGuerra=pcall(function()
      local info=C_Reputation.GetFactionDataByID(b[6])
      if type(info)=="table" then return numeroR16(info.reaction),booleanoBancoR76(info.atWarWith) end
    end)
    if ok then
      -- L22: un lector auxiliar favorable no anula una reacción hostil
      -- constatada por la API moderna. Si discrepan, conservar la más baja.
      reaccionModerna=reaccion
      if reaccion then rango=rango and math.min(rango,reaccion) or reaccion end
      guerra=enGuerra
    end
  end
  if (not reaccionModerna or guerra==nil) and type(GetFactionInfoByID)=="function" then
    local ok,_,_,reaccion,_,_,_,enGuerra=pcall(GetFactionInfoByID,b[6])
    if ok then
      local rr=numeroR16(reaccion)
      if rr then rango=rango and math.min(rango,rr) or rr end
      if guerra==nil then guerra=booleanoBancoR76(enGuerra) end
    end
  end
  local acceso=(not rango or rango>=4) and guerra~=true
  if cache then cache[m]=acceso end
  return acceso
end
local function bancoRutaR16(capitales,w)
  if capitales[w.m] then return true end
  -- Aceptar/entregar o visitar un PNJ, no un objetivo de combate cercano.
  return (w.a=="A" or w.a=="T" or (not w.a and w.npc)) and cercaBancoR16(neutralesR16[w.m],w.x,w.y)
end
local function bancoJugadorR16(m,cache)
  if not neutralesR16[m] or not accesoBancoR16(m,cache) or not (C_Map and C_Map.GetPlayerMapPosition) then return nil end
  local ok,x,y=pcall(function()
    local pos=C_Map.GetPlayerMapPosition(m,"player")
    if not pos then return end
    local a,b=pos:GetXY()
    return numeroR16(a),numeroR16(b)
  end)
  if ok and x and y and x<=1 and y<=1 and GL.MapaUnidadR14()==m and cercaBancoR16(neutralesR16[m],x*100,y*100) then return m end
end
local cacheRuta, cacheSecciones, cacheInicio, indice, visitas, posiciones
local function misiones(r)
  if r==cacheRuta and r.secciones==cacheSecciones and r.inicio==cacheInicio then return indice end
  cacheRuta,cacheSecciones,cacheInicio,indice=r,r.secciones,r.inicio,{}
  visitas,posiciones={},{}
  local ordinal=0
  local capitales=capitalesR15[r.faccion] or {}
  for si,s in ipairs(r.secciones or {}) do
    posiciones[si]={}
    for pi,p in ipairs(s.pasos or {}) do
      ordinal=ordinal+1; posiciones[si][pi]=ordinal
      local vistas
      for _,w in ipairs(p.wp or {}) do
        if not p.extra and bancoRutaR16(capitales,w) and not (vistas and vistas[w.m]) then
          vistas=vistas or {}
          visitas[#visitas+1]={orden=ordinal,mapa=w.m,nivel=p.nivel or s.min}
          vistas[w.m]=true
        end
        if w.a=="A" and catalogo[w.q] and not indice[w.q] then
          indice[w.q]={nivel=p.nivel or s.min, sec=si, paso=pi, orden=ordinal, mapa=w.m, extra=p.extra==true, nombre=(w.n or ""):gsub("^[^:]+: ",""):gsub(" %([^()]*%)$","")}
        end
      end
    end
  end
  return indice
end
-- Consultivo: solo pasos posteriores al actual y anteriores a la recogida.
-- Las visitas registradas pueden omitirse en juego; nunca son garantía ni destino nuevo.
local function contextoBancoR15(r,d)
  local fila=posiciones and posiciones[d.seccion]
  local orden=fila and fila[d.paso]
  if not orden or suspendido then return nil end
  local capitales=capitalesR15[r.faccion] or {}
  local mapa=GL.MapaUnidadR14 and GL.MapaUnidadR14()
  local accesos={}
  local ciudad=capitales[mapa] and mapa or bancoJugadorR16(mapa,accesos)
  return {orden=orden,ciudad=ciudad, mapa=mapa, oportunidad=ciudad~=nil or bancoAbierto,accesos=accesos}
end
local function visitaAntesR15(ctx,m)
  if not ctx or not m.orden or m.orden<=ctx.orden then return nil end
  -- R30: búsqueda binaria y cursor local. La primera visita accesible es
  -- común a las reservas; no repetir el recorrido por cada objeto. El cursor
  -- solo avanza hasta el límite solicitado. Sin caché entre evaluaciones.
  if not ctx.cursorVisitas then
    local lo,hi=1,#visitas+1
    while lo<hi do
      local mid=math.floor((lo+hi)/2)
      if visitas[mid].orden<=ctx.orden then lo=mid+1 else hi=mid end
    end
    ctx.cursorVisitas,ctx.finVisita=lo,ctx.orden
  end
  while not ctx.primeraVisita and ctx.cursorVisitas<=#visitas do
    local v=visitas[ctx.cursorVisitas]
    if v.orden>=m.orden then break end
    ctx.cursorVisitas=ctx.cursorVisitas+1
    if accesoBancoR16(v.mapa,ctx.accesos) then
      if ctx.ciudad==v.mapa and v.orden<=ctx.finVisita+1 then ctx.finVisita=v.orden
      else ctx.primeraVisita=v end
    end
  end
  local v=ctx.primeraVisita
  if v and v.orden<m.orden then return v end
end
local function estado(q,soloActiva)
  if not GL.MisionEnDiario or not GL.MisionCompletada then return nil end
  local ok,a=pcall(GL.MisionEnDiario,q); if not ok or (a~=true and a~=false) then return nil end
  if a then return "activa" end
  if soloActiva then return nil end
  local ok2,c=pcall(GL.MisionCompletada,q); if not ok2 then return nil end
  if c==true then return "hecha" end
  -- No reservar si el historial de misiones aún no es consultable.
  local f=C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted or IsQuestFlaggedCompleted
  local h=GL.ConsultarMisionR14 and GL.ConsultarMisionR14(f,q)
  if h==nil and GL.ConsultarMisionR14 and f~=IsQuestFlaggedCompleted then h=GL.ConsultarMisionR14(IsQuestFlaggedCompleted,q) end
  if h==false then return "futura" end
end
-- 10.1.1 (C18, Alpha 7, refactorización): partes de GL.MaterialesRutaR3 con nombre propio. Los bloques no cambian.
-- Plan manual de leveo: misión fallida, rama excluida, fuera de nivel o marcada como ignorada; devuelve si sigue elegible.
local function ElegibleManualR3(q, m, e, r, nivel, elegible)
  if GL.MisionFallidaR51(q)==true then elegible=false end
  if e=="futura" then
    local req=GL.requisitosRuta[q]
    if req and req.hasta and nivel>req.hasta then elegible=false end
    for _,id in ipairs(req and req.excluye or {}) do
      if GL.MisionEnDiario(id)~=false or GL.HistorialRequisitoR37(id)~=false then elegible=false end
    end
    local paso=r.secciones[m.sec].pasos[m.paso]
    for _,w in ipairs(paso.wp or {}) do
      if w.q==q and w.a=="A" and GL.Marcado("ignorados",w) then elegible=false end
    end
  end
  return elegible
end

-- Libro de Hemet (338): capítulos ya armados o entregados, o sus páginas mientras falten.
local function ReservarCapitulosR3(reservar, porId, d, n, m, e, elegible, nivel)
  for _,cap in ipairs(capitulosR13) do
    local ec=estado(cap.q)
    if elegible or ec=="activa" then
      local bolsa=leer(cap.id)
      local banco=bancoAbierto and bancoValidado and type(d.bancoMaterialesRutaR3)=="table" and cuenta(d.bancoMaterialesRutaR3[cap.id]) or nil
      local armado=(bolsa and bolsa>0) or (banco and banco>0)
      local nombre=(GL.ingles and "Chapter " or "Capítulo ")..cap.romano
      local cm={nivel=n,nombre=nombre,extra=m.extra}
      if ec=="hecha" or armado then
        -- No volver a recolectar las páginas de un capítulo ya entregado.
        reservar({cap.id,1,"Capítulo "..cap.romano,"Chapter "..cap.romano},338,cm,true,cap.romano,nil,m)
        porId[cap.id].bolsas=bolsa
      elseif ec=="activa" or ec=="futura" then
        -- Igual que el manual: no acreditar una falta ni mover páginas
        -- mientras pueda existir un capítulo ensamblado sin consultar.
        local incierto=bolsa~=0 or banco~=0
        for _,p in ipairs(cap.paginas) do
          reservar({2724+p,1,"Página "..p,"Page "..p},cap.q,cm,ec=="activa" or e=="activa" or nivel>=30,cap.romano,p,m)
          if incierto then porId[2724+p].alternativaCapituloL37=true end
        end
      end
    end
  end
end

-- Manual de trituradora (6504, Horda): capítulos confirmados o sus páginas; devuelve las lecturas de bolsas (R70).
local function ReservarManualR67(reservar, porId, d, q, m, e, n, nivel, bolsasManual)
  local cerca=e=="activa" or nivel>=n-3
  for i,c in ipairs(manualR67) do
    local bolsa=leer(c.id)
    local banco=type(d.bancoMaterialesRutaR3)=="table" and cuenta(d.bancoMaterialesRutaR3[c.id]) or nil
    -- Un capítulo confirmado sustituye sus páginas. Si el banco está
    -- cerrado o incompleto, conservar páginas condicionalmente: nunca
    -- dar por ausente un capítulo ni proponer compras o movimientos.
    if (bolsa and bolsa>0) or (bancoAbierto and bancoValidado and banco and banco>0) then
      reservar({c.id,1,"Manual de trituradora: capítulo "..i,"Shredder manual: chapter "..i},q,m,cerca)
      bolsasManual=bolsasManual or {}
      bolsasManual[c.id]=bolsa or false -- false conserva lectura desconocida, no equivale a cero.
    else
      local incierto=bolsa~=0 or not bancoAbierto or not bancoValidado or banco~=0
      for _,id in ipairs(c.paginas) do
        reservar({id,1,"Manual de trituradora: página "..(id-16644),"Shredder manual: page "..(id-16644)},q,m,cerca)
        if incierto then porId[id].alternativaManualR67=true end
      end
    end
  end
  return bolsasManual
end

-- Bolsas, banco, retirar, depositar y faltan de cada material reservado.
local function CompletarReservasR3(resultado, d, bolsasManual)
  for _,a in ipairs(resultado) do
    -- R48: pairs() del índice puede cambiar al añadir una misión al catálogo.
    -- Mantener estable el orden de las etiquetas de misión compartidas.
    table.sort(a.misiones,function(x,y) if x.nivel~=y.nivel then return x.nivel<y.nivel end return x.q<y.q end)
    if bolsasManual and bolsasManual[a.id]~=nil then
      a.bolsas=bolsasManual[a.id] or nil
    elseif not (a.capitulo and not a.pagina) then a.bolsas=leer(a.id) end
    a.banco=type(d.bancoMaterialesRutaR3)=="table" and cuenta(d.bancoMaterialesRutaR3[a.id]) or nil
    a.bancoActual=bancoAbierto and bancoValidado and a.banco~=nil
    if a.bolsas~=nil then
      a.retirar=math.min(math.max(0,a.cerca-a.bolsas),a.banco or 0)
      a.depositar=a.bancoActual and math.max(0,math.min(a.bolsas-a.cerca,a.total-a.cerca-a.banco)) or 0
      if a.bancoActual then a.faltan=math.max(0,a.total-a.bolsas-a.banco) end
    end
    if a.alternativaManualR67 or a.alternativaCapituloL37 then a.faltan=nil; a.retirar=0; a.depositar=0 end
  end
end

function GL.MaterialesRutaR3()
  local d,r=db(),GL.RUTA
  local nivel=GL.NivelJugadorR14 and GL.NivelJugadorR14()
  if not d or d.materialesRutaR3==false or not r or r.propia or not r.inicio or not nivel or nivel>=60 then return {} end
  local resultado,porId={},{}
  -- R70: lecturas de capítulos del manual reutilizadas solo en esta evaluación.
  local bolsasManual
  local listado=misiones(r)
  local contexto=contextoBancoR15(r,d)
  local mapaLeido,mapa= contexto~=nil,contexto and contexto.mapa
  local function reservar(mat,q,m,cerca,cap,pagina,original)
    local id,c=mat[1],mat[2]
    local n=m.nivel
    local a=porId[id]
    if not a then
      a={id=id,nombre=mat[GL.ingles and 4 or 3],total=0,cerca=0,misiones={},nivel=n,capitulo=cap,pagina=pagina}
      porId[id]=a; resultado[#resultado+1]=a
    end
    a.total=a.total+c; a.nivel=math.min(a.nivel,n)
    if cerca then a.cerca=a.cerca+c end
    local origen=original or m
    if contexto and origen.orden and origen.orden>contexto.orden then
      local visita=visitaAntesR15(contexto,origen)
      if not cerca and visita and (not a.visitaBanco or visita.orden<a.visitaBanco.orden) then a.visitaBanco=visita end
      -- Si no consta otra visita antes de aceptar, aprovechar el banco actual.
      -- Mantener separado el adelanto para que la interfaz lo explique como opcional.
      if not cerca and contexto.oportunidad and not visita then
        a.cerca=a.cerca+c; a.anticipado=(a.anticipado or 0)+c
      end
    end
    a.misiones[#a.misiones+1]={q=q,nombre=m.nombre,nivel=n,opcional=m.extra}
  end
  for q,m in pairs(listado) do
    local n=m.nivel
    local pasada=type(d.seccion)=="number" and type(d.paso)=="number" and (d.seccion>m.sec or (d.seccion==m.sec and d.paso>m.paso))
    -- Una misión activa se conserva siempre. Para una no aceptada, solo
    -- consultar historial si aún puede generar una reserva. El padre de los
    -- capítulos requiere su historial incluso fuera del intervalo normal.
    local futuro=n and not pasada and nivel>=math.max(1,n-17)
    if futuro and m.extra then
      if d.estiloRuta=="rapida" then futuro=false
      elseif nivel>n then
        if d.estiloRuta~="completa" and nivel>n+3 then futuro=false
        else
          if not mapaLeido then mapa=GL.MapaUnidadR14 and GL.MapaUnidadR14();mapaLeido=true end
          futuro=mapa~=nil and m.mapa~=nil and (mapa==m.mapa or (GL.EnMapaR14 and GL.EnMapaR14(m.mapa)))
        end
      end
    end
    local e=estado(q,q~=338 and not futuro)
    local elegible=n and (e=="activa" or (e=="futura" and futuro))
    -- No reservar para una rama excluida, una marca de ignorado ni una misión fallida.
    if elegible and GL.MisionesManualesLeveo then
      elegible = ElegibleManualR3(q, m, e, r, nivel, elegible)
    end
    if q==338 and n and (e=="activa" or e=="futura") then
      ReservarCapitulosR3(reservar, porId, d, n, m, e, elegible, nivel)
    elseif q==6504 and elegible and r.faccion=="Horde" then
      bolsasManual = ReservarManualR67(reservar, porId, d, q, m, e, n, nivel, bolsasManual)
    elseif elegible then
      for _,mat in ipairs(catalogo[q]) do reservar(mat,q,m,e=="activa" or nivel>=n-3) end
    end
  end
  CompletarReservasR3(resultado, d, bolsasManual)
  table.sort(resultado,function(a,b) if a.nivel~=b.nivel then return a.nivel<b.nivel end return a.id<b.id end)
  return resultado
end
local function T(es,en) return GL.ingles and en or es end
-- No sumar el producto terminado y sus ingredientes como requisitos obligatorios.
-- Con banco desconocido la cantidad es solo un máximo orientativo para elaborar.
local function ingredientesRutaR30(materiales,reutilizar)
  local d=db(); if not d or suspendido then return {} end
  local resultado,porId,directos={},{},{}
  if not materiales then materiales=GL.MaterialesRutaR3(); reutilizar=true end
  for _,a in ipairs(materiales) do directos[a.id]=a end
  for _,a in ipairs(materiales) do
    local receta=recetasR11[a.id]
    local faltan=math.max(0,a.total-(a.bolsas or 0)-(a.banco or 0))
    if receta and faltan>0 then
      for _,m in ipairs(receta[3]) do
        local id=m[1]; local fila=porId[id]
        if not fila then
          fila={id=id,nombre=m[GL.ingles and 4 or 3],total=0,productos={},condicional=false}
          porId[id]=fila; resultado[#resultado+1]=fila
        end
        fila.total=fila.total+m[2]*math.ceil(faltan/(receta.rendimiento or 1))
        fila.condicional=fila.condicional or a.bolsas==nil or not a.bancoActual
        fila.productos[#fila.productos+1]=a.nombre.." ("..receta[GL.ingles and 2 or 1]..")"
      end
    end
  end
  for _,a in ipairs(resultado) do
    local directo=directos[a.id]
    if reutilizar and directo then a.bolsas=directo.bolsas else a.bolsas=leer(a.id) end
    a.banco=type(d.bancoMaterialesRutaR3)=="table" and cuenta(d.bancoMaterialesRutaR3[a.id]) or nil
    a.bancoActual=bancoAbierto and bancoValidado and a.banco~=nil
    a.reservaDirecta=directo and directo.total or 0
    if not a.condicional and a.bancoActual and a.bolsas~=nil then
      a.faltan=math.max(0,a.total-math.max(0,a.bolsas+a.banco-a.reservaDirecta))
    end
  end
  table.sort(resultado,function(a,b) return a.id<b.id end)
  return resultado
end
function GL.IngredientesRutaR11(materiales) return ingredientesRutaR30(materiales,false) end
-- Un aviso consultivo por apertura de mercader (Mejoras.lua controla la sesión).
-- No intercepta ventas manuales ni cambia el cursor ni los objetos.
function GL.AvisoVentaMaterialesRutaR11()
  if suspendido then return nil end
  local materiales=GL.MaterialesRutaR3()
  local filas,porId={},{}
  for _,a in ipairs(materiales) do
    local n=math.min(a.bolsas or 0,a.total)
    if n>0 then porId[a.id]=n; filas[#filas+1]=(a.capitulo and T("Tuercespina: ","Stranglethorn: ") or "")..a.nombre.." x"..n end
  end
  local ingredientes={}
  for _,a in ipairs(ingredientesRutaR30(materiales,true)) do
    local n=math.min(math.max(0,(a.bolsas or 0)-(porId[a.id] or 0)),a.total)
    if n>0 then ingredientes[#ingredientes+1]=a.nombre.." x"..n end
  end
  if #filas==0 and #ingredientes==0 then return nil end
  local texto=""
  if #filas>0 then texto=T("No vendas los materiales reservados para futuras misiones: ", "Do not sell materials reserved for future quests: ")..table.concat(filas,", ") end
  if #ingredientes>0 then texto=texto..(#filas>0 and ". " or "")..T("Si vas a fabricar los objetos que faltan, conserva (comprueba el banco): ","If crafting missing quest items, keep (check bank): ")..table.concat(ingredientes,", ") end
  return texto.."."
end
-- R17: lista consultiva durante una parada existente. Nunca altera el índice ni
-- la flecha, nunca acepta/entrega, compra, repara o abre servicios por su cuenta.
local function consultaR17(f,...)
  if type(f)~="function" then return nil end
  local ok,v=pcall(f,...)
  if ok and not (issecretvalue and issecretvalue(v)) then return v end
end
local function localR17(m,w,capitales)
  return w and w.m==m and (capitales[m]~=nil or cercaBancoR16(neutralesR16[m],w.x,w.y))
end
local function nombreR17(w)
  return type(w.n)=="string" and w.n:gsub("^[^:]+: ",""):gsub(" %([^()]*%)$","") or tostring(w.q)
end
function GL.ParadaRutaR17(materiales)
  local d,r=db(),GL.RUTA
  local nivel=consultaR17(GL.NivelJugadorR14)
  if suspendido or not d or d.paradaRutaR17==false or not r or r.propia or not r.inicio or not cuenta(nivel) or nivel<1 or nivel>=60 then return nil end
  if consultaR17(GL.ProteccionUrgenteR51)==true then return nil end
  if GL.PersonajeVivoR14 and consultaR17(GL.PersonajeVivoR14)~=true then return nil end
  if consultaR17(InCombatLockdown)==true then return nil end
  local capitales=capitalesR15[r.faccion]
  if not capitales then return nil end
  local mapa=consultaR17(GL.MapaUnidadR14)
  local m=capitales[mapa] and mapa or bancoJugadorR16(mapa,{})
  if not m then return nil end
  local u=capitales[m] or neutralesR16[m]
  local a={mapa=m,ciudad=u[GL.ingles and 2 or 1],aceptar={},entregar={},banco=0}
  local sec=type(d.seccion)=="number" and r.secciones and r.secciones[d.seccion]
  local inicio=cuenta(d.paso)
  local vistosA,vistosT={},{}
  local circuitos={}
  local function recoger(w,p)
    if not w.q or w.a~="A" or vistosA[w.q] or not localR17(m,w,capitales) then return end
    if consultaR17(GL.DestinoHecho,w)~=false or estado(w.q)~="futura" or consultaR17(GL.PuedeAceptarRuta,w.q)~=true then return end
    local estilo=d.estiloRuta or "normal"
    if p.extra and (estilo=="rapida" or (estilo~="completa" and (not cuenta(p.nivel) or nivel>p.nivel+3))) then return end
    vistosA[w.q]=true;a.aceptar[#a.aceptar+1]=nombreR17(w)
  end
  -- R18: un destino de misión confirmado como hecho no exige otra salida.
  -- Viajes, metas y puntos sin estado verificable siguen siendo barreras.
  if sec and inicio and inicio>=1 then
    local pasos=sec.pasos or {}
    local salir=false
    for i=inicio,math.min(#pasos,inicio+11) do
      local p=pasos[i]
      if not p or p.meta or p.viaje or not p.wp or #p.wp==0 then break end
      for _,w in ipairs(p.wp) do
        local hecho=consultaR17(GL.DestinoHecho,w)
        local localAqui=localR17(m,w,capitales)
        if w.q and w.a=="A" and localAqui then
          -- Solo anclas locales con estado conocido alcanzadas por la ventana normal.
          local e=estado(w.q)
          if e=="activa" or (e=="futura" and hecho==false and consultaR17(GL.PuedeAceptarRuta,w.q)==true) then
            circuitos[#circuitos+1]=p
          end
        end
        if (not localAqui or w.a=="C") and not (w.q and hecho==true) then salir=true;break end
        if localAqui and w.q and hecho==false then
          if w.a=="T" and estado(w.q)=="activa" and not vistosT[w.q] and consultaR17(GL.ObjetivosListos,w.q)==true then
            vistosT[w.q]=true;a.entregar[#a.entregar+1]=nombreR17(w)
          elseif w.a=="A" then recoger(w,p) end
        end
      end
      if salir then break end
    end
  end
  -- Recogidas de compañía, después de las del tramo inmediato. Solo circuitos
  -- revisados por R8-R10; cada compañera conserva su propio filtro de estado.
  for _,p in ipairs(circuitos) do
    local lista=consultaR17(GL.RecogidasCircuitoR18,p)
    if type(lista)=="table" then
      for _,v in ipairs(lista) do recoger(v.destino,v.paso) end
    end
  end
  local huecos=consultaR17(GL.HuecosDiarioR18)
  if cuenta(huecos) then
    a.huecos=huecos
    a.aplazadas=math.max(0,#a.aceptar-huecos)
    for i=#a.aceptar,huecos+1,-1 do a.aceptar[i]=nil end
  elseif GL.MisionesManualesLeveo and GL.MisionesManualesLeveo() then
    a.aceptar={}
  end
  -- Los avisos de banco detallados siguen en la lista R3; solo resumir aquí.
  for _,v in ipairs(materiales or {}) do
    if (v.retirar or 0)>0 or (v.depositar or 0)>0 or (v.bolsas~=nil and (v.cerca or 0)>v.bolsas and (not v.bancoActual or (v.banco or 0)>0)) then a.banco=a.banco+1 end
  end
  -- Instructor de la clase del perfil; jamás inferir que un poblado lo tiene.
  local instructor
  for _,v in ipairs(r.instructoresClase or {}) do
    if localR17(m,v,capitales) then instructor=v;break end
  end
  if instructor then
    local n=consultaR17(GL.EntrenamientoClasePendiente)
    if cuenta(n) and n>0 then a.instructor={nombre=instructor.n,n=n} end
  end
  -- Durabilidad real de piezas equipadas. Si no consta un reparador, el aviso
  -- es condicional; no crea un punto de reparación inventado.
  local peor
  if GetInventoryItemDurability then
    for slot=1,18 do
      local ok,x,y=pcall(GetInventoryItemDurability,slot)
      x,y=ok and cuenta(x),ok and cuenta(y)
      if x and y and y>0 and x<=y then peor=math.min(peor or 1,x/y) end
    end
  end
  if peor and peor<=0.5 then a.durabilidad=math.floor(peor*100) end
  -- El catálogo existente sabe qué PNJ es de cada bando y cuáles se conocen.
  -- Una ausencia en SavedVariables no acredita que el vuelo esté sin descubrir.
  local vuelos=consultaR17(GL.VuelosParadaR17,m,r.faccion)
  if type(vuelos)=="table" then
    for _,v in ipairs(vuelos) do
      if localR17(m,v,capitales) then a.vuelo=v;break end
    end
  end
  if #a.aceptar+#a.entregar+a.banco+(a.aplazadas or 0)==0 and not a.instructor and not a.durabilidad and not a.vuelo then return nil end
  return a
end
function GL.TextoParadaRutaR17(materiales)
  local a=GL.ParadaRutaR17(materiales)
  if not a then return nil end
  local l={T("Aprovecha la parada en ","Make the most of your stop in ")..a.ciudad..T(" (sin desvíos):", " (no detours):")}
  local function resumir(lista)
    local nombres={};for i=1,math.min(#lista,3) do nombres[i]=lista[i] end
    return table.concat(nombres,", ")..(#lista>3 and T(" y "," and ")..(#lista-3)..T(" más"," more") or "")
  end
  if #a.entregar>0 then l[#l+1]=T("Entrega primero si el PNJ está disponible: ","Turn in first if the NPC is available: ")..resumir(a.entregar) end
  if #a.aceptar>0 then l[#l+1]=T("Recoge si se ofrecen y hay hueco en el diario: ","Accept if offered and you have quest log space: ")..resumir(a.aceptar) end
  if (a.aplazadas or 0)>0 then
    l[#l+1]=T("Huecos en el diario: ","Quest log slots free: ")..a.huecos..T(". Recogidas aplazadas por espacio: ",". Pickups deferred for space: ")..a.aplazadas..T(". Entrega primero y vuelve a comprobar.",". Turn in first and check again.")
  end
  if (#a.aceptar>0 or #a.entregar>0 or (a.aplazadas or 0)>0) and consultaR17(GL.QuestieConvivencia976)==true then
    l[#l+1]=T("Convivencia Questie: recoge y entrega desde el diálogo del PNJ; estos avisos no automatizan acciones.","Questie coexistence: accept and turn in through the NPC dialogue; these tips do not automate actions.")
  end
  if a.banco>0 then l[#l+1]=T("Banco: revisa las reservas de materiales indicadas abajo.","Bank: check the material reserves listed below.") end
  if a.instructor then l[#l+1]=T("Instructor de clase: ","Class trainer: ")..tostring(a.instructor.nombre).." · "..a.instructor.n..T(" hechizos recomendados pendientes; comprueba el coste."," recommended spells pending; check the cost.") end
  if a.durabilidad then l[#l+1]=T("Equipo: pieza al ","Gear: item at ")..a.durabilidad..T(" %; repara si hay un reparador accesible.","%; repair if an accessible repair vendor is available.") end
  if a.vuelo then l[#l+1]=T("Vuelo: comprueba con ","Flight: check with ")..tostring((GL.ingles and a.vuelo.ing) or a.vuelo.n)..T(" si ya conoces el punto."," whether the flight point is already known.") end
  return table.concat(l,"\n")
end
-- R57. Asociaciones ya descritas en fuentesR4. No crean una visita ni un destino.
local zonasAcopio={
  [1436]={[729]=true,[730]=true,[731]=true,[732]=true,[3172]=true},
  [1433]={[1080]=true,[1081]=true},
  [1432]={[3172]=true,[3173]=true,[3174]=true},
  [1434]={[4611]=true}, [1424]={[3712]=true},
  [1419]={[8391]=true,[8392]=true,[8393]=true,[8394]=true,[8396]=true,[10593]=true},
  [1449]={[11184]=true,[11185]=true,[11186]=true,[11188]=true,[11018]=true},
}
function GL.AcopioLocalR57(materiales)
  if not GL.MisionesManualesLeveo or not GL.MisionesManualesLeveo() or GL.ProteccionUrgenteR51() then return end
  local mapa=GL.MapaUnidadR14()
  local fuentes=zonasAcopio[mapa]
  if not fuentes or not GL.PersonajeVivoR14() then return end
  local lista={}
  for _,a in ipairs(materiales or {}) do
    -- Una foto antigua es solo un recordatorio de comprobación, nunca un déficit.
    if fuentes[a.id] and fuentesR4[a.id] and a.bolsas~=nil and a.bolsas<a.total
      and (not a.bancoActual or (a.faltan and a.faltan>0)) then
      local texto=a.nombre.." ×"..a.total
      if #a.misiones>1 then texto=texto..T(" en total para "," total for ")..#a.misiones..T(" misiones"," quests") end
      lista[#lista+1]=texto
    end
  end
  if #lista==0 then return end
  return T("Si ya estás en esta zona, conserva el botín hasta el total indicado entre bolsas y banco. Revisa el banco antes de comprar.",
    "While in this area, save drops up to the total shown across bags and bank. Check the bank before buying.").." "..table.concat(lista,", ")
end

-- 10.1.1 (C17 P-03, Alpha 9): lista de compra por vendedor. Dato externo (E-05): QuestieDB para Forever (commit
-- 8599550, 21-12-2026), leído como datos: vendedores de los 12 materiales de ruta que se venden (de los 90 del
-- inventario E-05), con su sitio (uiMapID, x, y) y bando ("A", "H" o "AH"). Se excluyen los PNJ sin sitio o sin bando
-- amistoso. Sin comprobar en el juego; las existencias pueden ser limitadas. Generado con scripts/a9/gen_p03_p05.py.
local vendedoresP03={
  [929]="1307:A:1453:44.6:86.3;1453:A:1437:8.0:56.3;1457:A:1437:10.5:60.2;2481:AH:1431:18.0:54.4;2805:A:1417:27.0:58.8;3134:AH:1431:81.8:19.8;3534:AH:1421:43.9:84.6;3956:A:1440:50.8:67.0;4083:H:1442:47.6:61.6;4878:H:1441:45.1:50.8;8305:AH:1437:50.2:37.7;13476:H:1445:36.5:30.4",
  [2321]="777:A:1433:24.0:47.3;843:A:1436:57.6:54.0;960:A:1431:73.8:45.1;989:H:1435:44.8:56.6;1148:H:1434:32.7:29.2;1286:A:1453:64.7:71.3;1347:A:1453:53.1:81.8;1454:A:1437:8.1:55.8;1456:A:1437:10.4:60.6;1465:A:1432:35.6:49.1;1474:A:1432:36.0:45.9;1672:A:1431:75.7:44.6;2225:H:1459:50.1:82.2;2381:A:1424:48.9:55.0;2393:H:1424:62.3:19.0;2394:H:1424:61.9:21.0;2668:A:1431:75.9:45.6;2669:A:1431:75.7:45.6;2670:AH:1434:28.7:76.9;2672:AH:1434:27.0:82.5;2697:A:1433:83.9:70.9;2698:H:1424:92.0:38.2;2699:AH:1434:28.5:76.0;2810:A:1417:46.5:47.4;2816:A:1417:45.1:46.8;2819:H:1417:74.8:34.6;2821:H:1417:74.1:32.7;2846:AH:1434:28.2:77.5;3005:H:1456:43.8:45.1;3091:A:1433:22.1:45.5;3096:AH:1433:69.4:79.5;3364:H:1454:63.1:51.5;3366:H:1454:63.0:45.5;3367:H:1454:60.6:48.9;3482:H:1413:51.7:30.0;3485:H:1413:52.2:31.7;3499:AH:1413:61.9:38.7;3556:H:1421:43.2:40.7;3779:A:1452:51.6:29.8;3954:A:1440:35.1:52.1;3955:A:1440:49.5:67.1;3958:A:1440:34.8:49.8;4168:A:1457:64.6:21.6;4189:A:1439:38.1:40.6;4194:A:1439:43.8:76.4;4225:A:1457:63.7:22.3;4229:A:1457:61.0:17.7;4561:H:1458:64.0:37.4;4577:H:1458:70.6:30.1;4589:H:1458:70.1:58.4;4775:H:1458:64.1:50.6;4877:H:1441:46.2:51.5;4897:A:1445:66.4:51.5;5100:A:1455:38.1:73.7;5128:A:1455:39.6:34.5;5135:A:1459:42.8:16.9;5154:A:1455:42.9:28.3;5163:A:1455:46.4:26.9;5565:A:1453:71.6:62.8;5783:AH:1413:45.9:35.7;5817:H:1454:47.9:80.3;5944:H:1413:45.0:59.3;6301:A:1439:38.1:41.2;6567:H:1445:35.1:30.8;6568:AH:1446:51.0:27.4;6574:H:1417:72.7:36.5;6576:A:1444:89.0:46.0;6731:A:1440:18.2:60.0;7852:A:1444:30.6:42.7;7854:H:1444:74.4:42.9;7940:AH:1450:51.5:33.2;7947:A:1444:31.3:43.5;8145:H:1444:74.5:42.7;8160:A:1425:13.3:43.4;8363:H:1456:40.6:64.0;8681:A:1455:43.4:29.3;8934:A:1436:52.2:52.8;9636:H:1443:51.0:53.5;11189:AH:1452:61.2:37.2;11874:AH:1435:26.5:31.5;12022:AH:1450:48.2:40.1;12028:H:1443:23.1:71.6;12043:H:1442:45.4:59.3;12245:AH:1443:60.3:38.1;12941:AH:1423:70.9:48.1;12942:A:1422:43.1:84.3;12943:H:1420:83.3:69.7;12956:AH:1451:82.0:17.7;12957:AH:1447:45.2:90.8;12958:AH:1425:34.5:38.6;15165:AH:1446:66.6:22.3;15179:AH:1451:49.9:36.3;251973:A:1416:17.6:60.2;251991:AH:2521:44.9:44.2;251993:AH:2521:44.7:44.5;252020:A:1416:13.2:71.6;252380:AH:2521:64.4:81.2;252449:AH:2521:59.0:75.5;254360:AH:2521:44.8:45.0;255701:AH:2652:42.9:78.8;260559:A:2548:79.3:54.7;260570:AH:2548:77.3:51.4;255701:AH:2652:42.9:78.8",
  [2453]="844:A:1429:78.1:73.0;1313:A:1453:55.9:85.6;3490:H:1413:51.4:30.2;4083:H:1442:47.6:61.6;8305:AH:1437:50.2:37.7;14846:AH:1412:37.4:44.9",
  [2692]="777:A:1433:24.0:47.3;843:A:1436:57.6:54.0;960:A:1431:73.8:45.1;989:H:1435:44.8:56.6;1148:H:1434:32.7:29.2;1286:A:1453:64.7:71.3;1456:A:1437:10.4:60.6;1465:A:1432:35.6:49.1;2225:H:1459:50.1:82.2;2381:A:1424:48.9:55.0;2393:H:1424:62.3:19.0;2397:H:1424:63.1:19.4;2664:AH:1434:28.2:74.3;2810:A:1417:46.5:47.4;2821:H:1417:74.1:32.7;3027:H:1456:51.0:52.5;3085:A:1433:21.6:43.5;3367:H:1454:60.6:48.9;3400:H:1454:57.6:52.9;3482:H:1413:51.7:30.0;3499:AH:1413:61.9:38.7;3556:H:1421:43.2:40.7;3779:A:1452:51.6:29.8;3954:A:1440:35.1:52.1;3955:A:1440:49.5:67.1;4194:A:1439:43.8:76.4;4223:A:1457:48.5:21.6;4229:A:1457:61.0:17.7;4265:A:1438:57.2:61.3;4553:H:1458:62.3:43.1;4561:H:1458:64.0:37.4;4775:H:1458:64.1:50.6;4877:H:1441:46.2:51.5;4897:A:1445:66.4:51.5;5100:A:1455:38.1:73.7;5135:A:1459:42.8:16.9;5160:A:1455:59.9:37.4;5163:A:1455:46.4:26.9;5483:A:1453:78.5:52.9;5817:H:1454:47.9:80.3;6301:A:1439:38.1:41.2;7947:A:1444:31.3:43.5;8145:H:1444:74.5:42.7;8307:H:1413:55.2:32.1;8363:H:1456:40.6:64.0;8934:A:1436:52.2:52.8;9636:H:1443:51.0:53.5;11189:AH:1452:61.2:37.2;12022:AH:1450:48.2:40.1;12028:H:1443:23.1:71.6;12033:H:1443:26.2:69.7;12043:H:1442:45.4:59.3;12245:AH:1443:60.3:38.1;12941:AH:1423:70.9:48.1;12957:AH:1447:45.2:90.8;12958:AH:1425:34.5:38.6;14738:H:1425:79.4:79.1;15179:AH:1451:49.9:36.3;248198:H:1413:49.7:29.4;251905:AH:2521:43.9:43.8;252020:A:1416:13.2:71.6;252083:A:1416:12.5:66.0;252449:AH:2521:59.0:75.5;254360:AH:2521:44.8:45.0;256731:A:1433:10.8:72.7;260559:A:2548:79.3:54.7;267000:A:1416:20.8:74.7;270780:H:1425:78.0:77.8;272646:A:2548:63.5:82.5;255701:AH:2652:42.9:78.8",
  [2880]="66:A:1429:41.8:67.2;372:A:1432:37.1:47.2;777:A:1433:24.0:47.3;790:A:1433:24.8:47.4;843:A:1436:57.6:54.0;960:A:1431:73.8:45.1;989:H:1435:44.8:56.6;1148:H:1434:32.7:29.2;1250:A:1429:83.3:66.7;1286:A:1453:64.7:71.3;1448:A:1437:10.8:56.8;1456:A:1437:10.4:60.6;1465:A:1432:35.6:49.1;1690:A:1426:45.3:51.5;1692:A:1426:46.7:53.5;1694:A:1426:50.1:49.4;2118:H:1420:61.0:52.4;2225:H:1459:50.1:82.2;2381:A:1424:48.9:55.0;2393:H:1424:62.3:19.0;2682:A:1437:26.4:25.8;2683:A:1426:21.9:31.9;2684:AH:1416:47.3:35.2;2685:AH:1434:28.5:75.1;2687:AH:1434:51.0:35.2;2688:AH:1425:34.3:37.8;2810:A:1417:46.5:47.4;2821:H:1417:74.1:32.7;2844:AH:1434:29.0:75.1;2847:AH:1434:29.1:75.5;2999:H:1456:39.8:55.6;3002:H:1456:34.4:56.6;3081:H:1412:45.6:61.7;3133:A:1431:78.0:48.3;3167:H:1411:51.9:41.1;3168:H:1411:53.0:42.0;3187:H:1411:56.4:73.8;3343:H:1459:49.7:82.5;3356:H:1454:82.6:24.0;3358:H:1454:73.3:26.6;3367:H:1454:60.6:48.9;3413:H:1454:75.5:25.4;3477:H:1413:51.1:29.0;3482:H:1413:51.7:30.0;3495:AH:1413:62.6:36.3;3499:AH:1413:61.9:38.7;3556:H:1421:43.2:40.7;3578:AH:1421:62.5:62.6;3614:A:1438:55.3:57.1;3779:A:1452:51.6:29.8;3954:A:1440:35.1:52.1;3955:A:1440:49.5:67.1;4194:A:1439:43.8:76.4;4229:A:1457:61.0:17.7;4256:A:1455:51.5:26.3;4257:A:1459:43.4:15.6;4259:A:1455:51.7:42.8;4453:AH:1441:78.1:77.1;4561:H:1458:64.0:37.4;4587:H:1458:75.5:74.3;4597:H:1458:61.4:30.1;4599:H:1458:56.7:36.9;4775:H:1458:64.1:50.6;4877:H:1441:46.2:51.5;4897:A:1445:66.4:51.5;5100:A:1455:38.1:73.7;5135:A:1459:42.8:16.9;5163:A:1455:46.4:26.9;5175:A:1455:67.8:42.5;5411:AH:1446:51.5:28.8;5512:A:1453:63.3:37.7;5514:A:1453:59.1:37.5;5519:A:1453:62.4:29.9;5817:H:1454:47.9:80.3;6298:A:1439:38.2:41.2;6300:A:1439:38.1:41.1;6301:A:1439:38.1:41.2;6730:AH:1441:77.7:77.9;6777:AH:1416:86.0:80.0;7947:A:1444:31.3:43.5;8145:H:1444:74.5:42.7;8161:A:1425:13.4:44.1;8176:H:1435:45.5:51.4;8363:H:1456:40.6:64.0;8678:AH:1447:45.3:91.0;8679:AH:1434:51.0:35.2;8934:A:1436:52.2:52.8;9179:AH:1418:42.5:52.5;9544:AH:1428:66.1:21.9;9636:H:1443:51.0:53.5;11185:AH:1452:60.8:38.6;11186:AH:1452:61.8:38.6;11189:AH:1452:61.2:37.2;12022:AH:1450:48.2:40.1;12028:H:1443:23.1:71.6;12043:H:1442:45.4:59.3;12245:AH:1443:60.3:38.1;12941:AH:1423:70.9:48.1;12957:AH:1447:45.2:90.8;12958:AH:1425:34.5:38.6;14624:AH:1427:38.8:28.5;14637:AH:1444:44.8:43.4;14737:H:1425:77.2:80.1;15176:AH:1451:51.2:38.9;15179:AH:1451:49.9:36.3;16376:AH:1423:71.2:49.9;243855:AH:2482:68.9:47.3;251913:AH:2521:44.9:44.4;252020:A:1416:13.2:71.6;252449:AH:2521:59.0:75.5;252479:AH:2521:65.5:80.3;254360:AH:2521:44.8:45.0;257022:AH:2521:44.8:44.6;259766:AH:2548:77.8:52.0;260559:A:2548:79.3:54.7;260565:A:2548:77.6:50.9;255701:AH:2652:42.9:78.8",
  [3355]="844:A:1429:78.1:73.0;1313:A:1453:55.9:85.6;8305:AH:1437:50.2:37.7;14846:AH:1412:37.4:44.9",
  [3358]="14846:AH:1412:37.4:44.9",
  [3372]="777:A:1433:24.0:47.3;844:A:1429:78.1:73.0;958:A:1429:64.9:69.2;960:A:1431:73.8:45.1;983:H:1435:45.8:52.8;989:H:1435:44.8:56.6;1148:H:1434:32.7:29.2;1257:A:1453:62.8:75.0;1286:A:1453:64.7:71.3;1313:A:1453:55.9:85.6;1325:A:1453:80.3:70.1;1326:A:1453:78.6:70.9;1453:A:1437:8.0:56.3;1456:A:1437:10.4:60.6;1457:A:1437:10.5:60.2;2225:H:1459:50.1:82.2;2380:A:1424:50.9:57.1;2381:A:1424:48.9:55.0;2393:H:1424:62.3:19.0;2480:AH:1416:38.2:38.9;2481:AH:1431:18.0:54.4;2622:AH:1434:28.4:76.8;2810:A:1417:46.5:47.4;2812:A:1417:46.3:47.0;2821:H:1417:74.1:32.7;2848:AH:1434:28.1:78.1;3010:H:1456:47.4:33.7;3014:H:1456:49.6:39.6;3090:A:1433:20.0:41.1;3135:A:1431:79.4:44.3;3334:H:1454:42.1:49.5;3348:H:1454:56.0:34.1;3367:H:1454:60.6:48.9;3405:H:1454:55.0:39.5;3490:H:1413:51.4:30.2;3499:AH:1413:61.9:38.7;3542:A:1424:50.8:59.0;3548:H:1420:61.8:50.0;3551:H:1421:42.9:41.8;3556:H:1421:43.2:40.7;3561:A:1457:32.5:19.7;3779:A:1452:51.6:29.8;3954:A:1440:35.1:52.1;3955:A:1440:49.5:67.1;3956:A:1440:50.8:67.0;3969:A:1440:36.5:49.5;4216:A:1457:48.5:69.0;4226:A:1457:55.8:24.5;4229:A:1457:61.0:17.7;4561:H:1458:64.0:37.4;4585:H:1458:75.2:51.2;4610:H:1458:51.7:74.7;4615:H:1458:54.7:48.9;4775:H:1458:64.1:50.6;4877:H:1441:46.2:51.5;4897:A:1445:66.4:51.5;4899:A:1445:64.1:47.7;5100:A:1455:38.1:73.7;5135:A:1459:42.8:16.9;5138:A:1455:55.1:59.5;5139:A:1459:42.8:16.6;5163:A:1455:46.4:26.9;5169:A:1455:53.0:13.7;5178:A:1455:66.2:54.5;5503:A:1453:55.8:85.3;5594:AH:1446:50.9:27.0;5817:H:1454:47.9:80.3;6301:A:1439:38.1:41.2;6779:AH:1416:86.1:79.6;7947:A:1444:31.3:43.5;8145:H:1444:74.5:42.7;8157:A:1444:32.7:44.0;8158:H:1444:76.1:43.3;8177:H:1435:45.4:56.9;8178:A:1419:66.9:18.2;8305:AH:1437:50.2:37.7;8363:H:1456:40.6:64.0;8934:A:1436:52.2:52.8;9636:H:1443:51.0:53.5;10364:H:1459:48.4:80.3;11188:AH:1452:60.8:37.8;11189:AH:1452:61.2:37.2;12022:AH:1450:48.2:40.1;12028:H:1443:23.1:71.6;12043:H:1442:45.4:59.3;12245:AH:1443:60.3:38.1;12941:AH:1423:70.9:48.1;12957:AH:1447:45.2:90.8;12958:AH:1425:34.5:38.6;14847:AH:1412:37.4:45.0;15175:AH:1451:48.7:37.0;15179:AH:1451:49.9:36.3;2805:A:1417:27.0:58.8;252020:A:1416:13.2:71.6;253004:A:2521:66.3:79.5;255897:AH:2548:77.1:52.9;257005:AH:2521:59.2:76.3;257019:AH:2521:43.7:43.4;260559:A:2548:79.3:54.7;260560:AH:2548:76.8:51.1;255701:AH:2652:42.9:78.8",
  [3713]="960:A:1431:73.8:45.1;989:H:1435:44.8:56.6;1148:H:1434:32.7:29.2;1286:A:1453:64.7:71.3;1456:A:1437:10.4:60.6;2225:H:1459:50.1:82.2;2381:A:1424:48.9:55.0;2393:H:1424:62.3:19.0;2397:H:1424:63.1:19.4;2664:AH:1434:28.2:74.3;2810:A:1417:46.5:47.4;2821:H:1417:74.1:32.7;3027:H:1456:51.0:52.5;3085:A:1433:21.6:43.5;3367:H:1454:60.6:48.9;3400:H:1454:57.6:52.9;3779:A:1452:51.6:29.8;3954:A:1440:35.1:52.1;3955:A:1440:49.5:67.1;4223:A:1457:48.5:21.6;4229:A:1457:61.0:17.7;4265:A:1438:57.2:61.3;4553:H:1458:62.3:43.1;4561:H:1458:64.0:37.4;4775:H:1458:64.1:50.6;4877:H:1441:46.2:51.5;4897:A:1445:66.4:51.5;5100:A:1455:38.1:73.7;5135:A:1459:42.8:16.9;5160:A:1455:59.9:37.4;5163:A:1455:46.4:26.9;5483:A:1453:78.5:52.9;5817:H:1454:47.9:80.3;6301:A:1439:38.1:41.2;7947:A:1444:31.3:43.5;8145:H:1444:74.5:42.7;8307:H:1413:55.2:32.1;8363:H:1456:40.6:64.0;8934:A:1436:52.2:52.8;9636:H:1443:51.0:53.5;11189:AH:1452:61.2:37.2;12022:AH:1450:48.2:40.1;12028:H:1443:23.1:71.6;12033:H:1443:26.2:69.7;12245:AH:1443:60.3:38.1;12941:AH:1423:70.9:48.1;12957:AH:1447:45.2:90.8;12958:AH:1425:34.5:38.6;14738:H:1425:79.4:79.1;15179:AH:1451:49.9:36.3;248198:H:1413:49.7:29.4;251905:AH:2521:43.9:43.8;252020:A:1416:13.2:71.6;252083:A:1416:12.5:66.0;255701:AH:2652:42.9:78.8;256731:A:1433:10.8:72.7;260559:A:2548:79.3:54.7;267000:A:1416:20.8:74.7;270780:H:1425:78.0:77.8;272646:A:2548:63.5:82.5;255701:AH:2652:42.9:78.8",
  [4234]="14846:AH:1412:37.4:44.9",
  [4371]="1448:A:1437:10.8:56.8;6777:AH:1416:86.0:80.0;2685:AH:1434:28.5:75.1;11185:AH:1452:60.8:38.6;14637:AH:1444:44.8:43.4;5519:A:1453:62.4:29.9;5175:A:1455:67.8:42.5;3413:H:1454:75.5:25.4;3133:A:1431:78.0:48.3;3495:AH:1413:62.6:36.3;8679:AH:1434:51.0:35.2;1694:A:1426:50.1:49.4;2687:AH:1434:51.0:35.2;4587:H:1458:75.5:74.3;8678:AH:1447:45.3:91.0;6730:AH:1441:77.7:77.9;9544:AH:1428:66.1:21.9;2682:A:1437:26.4:25.8;2683:A:1426:21.9:31.9;2684:AH:1416:47.3:35.2;2688:AH:1425:34.3:37.8;260565:A:2548:77.6:50.9",
  [4389]="5175:A:1455:67.8:42.5;2687:AH:1434:51.0:35.2;8679:AH:1434:51.0:35.2;5519:A:1453:62.4:29.9;9544:AH:1428:66.1:21.9;3495:AH:1413:62.6:36.3;2684:AH:1416:47.3:35.2;4587:H:1458:75.5:74.3;8678:AH:1447:45.3:91.0;6777:AH:1416:86.0:80.0;3133:A:1431:78.0:48.3;1694:A:1426:50.1:49.4;6730:AH:1441:77.7:77.9;2682:A:1437:26.4:25.8;2685:AH:1434:28.5:75.1;3413:H:1454:75.5:25.4;1448:A:1437:10.8:56.8;2683:A:1426:21.9:31.9;11185:AH:1452:60.8:38.6;14637:AH:1444:44.8:43.4;260565:A:2548:77.6:50.9",
}
local pnjP03="66=Tharynn Bouden=Tharynn Bouden;372=Karm Yerropluma=Karm Ironquill;777=Amy Davenport=Amy Davenport;790=Karen Taylor=Karen Taylor;843=Gina MacGregor=Gina MacGregor;844=Antonio Perelli=Antonio Perelli;958=Estrella brillante del alba=Dawn Brightstar;960=Gunder Arbuspina=Gunder Thornbush;983=Thultazor=Thultazor;989=Banalash=Banalash;1148=Nerrist=Nerrist;1250=Draco Lindgren=Drake Lindgren;1257=Keldric Señalo=Keldric Boucher;1286=Edna Mullby=Edna Mullby;1307=Charys Yserian=Charys Yserian;1313=Maria Lumere=Maria Lumere;1325=Jasper Fel=Jasper Fel;1326=Sloan McCoy=Sloan McCoy;1347=Alexandra Bolero=Alexandra Bolero;1448=Neal Allen=Neal Allen;1453=Dewin Brillalba=Dewin Shimmerdawn;1454=Jennabink Powerseam=Jennabink Powerseam;1456=Kersok Prond=Kersok Prond;1457=Samor Festivus=Samor Festivus;1465=Drac Corteseco=Drac Roughcut;1474=Rann Flamejes=Rann Flamespinner;1672=Lohgan Eva=Lohgan Eva;1690=Thrawn Boltar=Thrawn Boltar;1692=Golorn Barbagélida=Golorn Frostbeard;1694=Loslor Rudge=Loslor Rudge;2118=Abigail Shiel=Abigail Shiel;2225=Zora Guthrek=Zora Guthrek;2380=Nandar Branson=Nandar Branson;2381=Micha Yance=Micha Yance;2393=Christoph Jeffcoat=Christoph Jeffcoat;2394=Mallen Swain=Mallen Swain;2397=Derak Ocaso=Derak Nightfall;2480=Bro'kin=Bro'kin;2481=Bliztik=Bliztik;2622=Astuto Garrett=Sly Garrett;2664=Kelsey Yance=Kelsey Yance;2668=Danielle Puntillas=Danielle Zipstitch;2669=Sheri Puntillas=Sheri Zipstitch;2670=Xizk Cortefino=Xizk Goodstitch;2672=Blandengue Crosby=Cowardly Crosby;2682=Fradd Cambioveloz=Fradd Swiftgear;2683=Namdo Silvabín=Namdo Bizzfizzle;2684=Rizz Tornillosuelto=Rizz Loosebolt;2685=Mazk Tirocertero=Mazk Snipeshot;2687=Gnaz Flamerrada=Gnaz Blunderflame;2688=Rupo Brirrollo=Ruppo Zipcoil;2697=Clyde Ranthal=Clyde Ranthal;2698=George Candarte=George Candarte;2699=Rikqiz=Rikqiz;2805=Deneb Camino=Deneb Walker;2810=Hammon Karwn=Hammon Karwn;2812=Drovanar Brevaforte=Drovnar Strongbrew;2816=Androd Fadran=Androd Fadran;2819=Tunkk=Tunkk;2821=Keena=Keena;2844=Hurklor=Hurklor;2846=Blixrez Cortefino=Blixrez Goodstitch;2847=Jansen Bajoleño=Jansen Underwood;2848=Glyx Buenamezcla=Glyx Brewright;2999=Taur Pezuñapétrea=Taur Stonehoof;3002=Kurm Pezuñapétrea=Kurm Stonehoof;3005=Mahu=Mahu;3010=Mani Pezuña Invernal=Mani Winterhoof;3014=Nida Pezuña Invernal=Nida Winterhoof;3027=Naal Correbruma=Naal Mistrunner;3081=Wunna Crinoscura=Wunna Darkmane;3085=Gloria Femmel=Gloria Femmel;3090=Gerald Gateato=Gerald Crawley;3091=Franklin Hamar=Franklin Hamar;3096=Sirviente de Azora capturado=Captured Servant of Azora;3133=Herble Montepompa=Herble Baubbletump;3134=Kzixx=Kzixx;3135=Malissa=Malissa;3167=Wuark=Wuark;3168=Flakk=Flakk;3187=Tai'tasi=Tai'tasi;3334=Rekkul=Rekkul;3343=Grelkor=Grelkor;3348=Kor'geld=Kor'geld;3356=Sumi=Sumi;3358=Gorina=Gorina;3364=Borya=Borya;3366=Tamar=Tamar;3367=Felika=Felika;3400=Xen'to=Xen'to;3405=Zeal'aya=Zeal'aya;3413=Sovik=Sovik;3477=Hraq=Hraq;3482=Tari'qa=Tari'qa;3485=Wrahk=Wrahk;3490=Hula'mahi=Hula'mahi;3495=Dentolio=Gagsprocket;3499=Ranik=Ranik;3534=Wallace el Ciego=Wallace the Blind;3542=Jaysin Lanyda=Jaysin Lanyda;3548=Selina Weston=Selina Weston;3551=Patrice Dwyer=Patrice Dwyer;3556=Andrew Hilbert=Andrew Hilbert;3561=Kyrai=Kyrai;3578=Minero Dalaran=Dalaran Miner;3614=Narret Sombrarboleda=Narret Shadowgrove;3779=Syurana=Syurana;3954=Dalria=Dalria;3955=Shandrina=Shandrina;3956=Harklan Arboluna=Harklan Moongrove;3958=Lardan=Lardan;3969=Fahran Filencioso=Fahran Silentblade;4083=Jeeda=Jeeda;4168=Elynna=Elynna;4189=Valdaron=Valdaron;4194=Ullanna=Ullanna;4216=Chardryn=Chardryn;4223=Fyldan=Fyldan;4225=Saenorion=Saenorion;4226=Ulthir=Ulthir;4229=Mythrin'dir=Mythrin'dir;4256=Golnir Dedorroca=Golnir Bouldertoe;4257=Lana Cebatruenos=Lana Thunderbrew;4259=Thurgrum Forjahonda=Thurgrum Deepforge;4265=Nyoma=Nyoma;4453=Wizzle Pernolatón=Wizzle Brassbolts;4553=Ronald Burch=Ronald Burch;4561=Daniel Bartlett=Daniel Bartlett;4577=Millie Gregorian=Millie Gregorian;4585=Ezekiel Tumbas=Ezekiel Graves;4587=Elizabeth Van Talen=Elizabeth Van Talen;4589=Joseph Moore=Joseph Moore;4597=Samuel Van Brunt=Samuel Van Brunt;4599=Sarah Killian=Sarah Killian;4610=Algernon=Algernon;4615=Katrina Estrellaliada=Katrina Alliestar;4775=Felicia Doan=Felicia Doan;4877=Jandia=Jandia;4878=Montarr=Montarr;4897=Helenia Olden=Helenia Olden;4899=Uma Bartulm=Uma Bartulm;5100=Fillius Maleje=Fillius Fizzlespinner;5128=Bombus Bueneje=Bombus Finespindle;5135=Svalbrad Montelejano=Svalbrad Farmountain;5138=Gwina Ramapiedra=Gwina Stonebranch;5139=Kurdrum Barbacebada=Kurdrum Barleybeard;5154=Poranna Trenzanubes=Poranna Snowbraid;5160=Emrul Riknussun=Emrul Riknussun;5163=Burbik Trazagranaje=Burbik Gearspanner;5169=Tynnus Lanzaveneno=Tynnus Venomsprout;5175=Cortallave Volopiñón=Gearcutter Cogspinner;5178=Soolie Burbubaya=Soolie Berryfizz;5411=Krinkle Buenacero=Krinkle Goodsteel;5483=Erika Tate=Erika Tate;5503=Eldraeith=Eldraeith;5512=Kaita Forjahonda=Kaita Deepforge;5514=Brooke Petratrenza=Brooke Stonebraid;5519=Billibub Velopiñon=Billibub Cogspinner;5565=Jillian Peletero=Jillian Tanner;5594=Alquimista Morterozugg=Alchemist Pestlezugg;5783=Kalldan Lunavil=Kalldan Felmoon;5817=Shimra=Shimra;5944=Ionada=Yonada;6298=Thelgrum Rocamartillo=Thelgrum Stonehammer;6300=Elisa Mano de Acero=Elisa Steelhand;6301=Gorbold Mano de Acero=Gorbold Steelhand;6567=Ghok'kah=Ghok'kah;6568=Vizzklick=Vizzklick;6574=Jun'ha=Jun'ha;6576=Brienna Brillastrella=Brienna Starglow;6730=Jinky Arreglatodo=Jinky Twizzlefixxit;6731=Harlown Tejeoscuro=Harlown Darkweave;6777=Zan Sivadento=Zan Shivsproket;6779=Smudge Truenedera=Smudge Thunderwood;7852=Pratt McGrubben=Pratt McGrubben;7854=Jangdor Zanco Veloz=Jangdor Swiftstrider;7940=Darnall=Darnall;7947=Vivianna=Vivianna;8145=Sheendra Pastoalto=Sheendra Tallgrass;8157=Logannas=Logannas;8158=Bronk=Bronk;8160=Nioma=Nioma;8161=Harggan=Harggan;8176=Gharash=Gharash;8177=Rartar=Rartar;8178=Nina Burbuluz=Nina Lightbrew;8305=Kixxle=Kixxle;8307=Tarban Granogar=Tarban Hearthgrain;8363=Shadi Correbruma=Shadi Mistrunner;8678=Jubie Cacharretio=Jubie Gadgetspring;8679=Knaz Flamerrada=Knaz Blunderflame;8681=Confecciones Eric=Outfitter Eric;8934=Christopher Hewen=Christopher Hewen;9179=Jazzrik=Jazzrik;9544=Yuka Llavenrosca=Yuka Screwspigot;9636=Kireena=Kireena;10364=Yaelika Lontangarra=Yaelika Farclaw;11185=Xizzer Raybuja=Xizzer Fizzbolt;11186=Lunnix Dentabaja=Lunnix Sprocketslip;11188=Evie Brebegira=Evie Whirlbrew;11189=Qia=Qia;11874=Masat T'andr=Masat T'andr;12022=Lorelae Cantinvernal=Lorelae Wintersong;12028=Lah'Mawhani=Lah'Mawhani;12033=Wulan=Wulan;12043=Kulwia=Kulwia;12245=Vende-Tron 1000=Vendor-Tron 1000;12941=Jase Farlane=Jase Farlane;12942=Leonard Porter=Leonard Porter;12943=Werg Filo Grueso=Werg Thickblade;12956=Zannok Perforapieles=Zannok Hidepiercer;12957=Blimo Cacharretio=Blimo Gadgetspring;12958=Gigget Retramuelle=Gigget Zipcoil;13476=Balai Lok'Wein=Balai Lok'Wein;14624=Maestro herrero Cremación=Master Smith Burninate;14637=Zorbin Ventipnotizador=Zorbin Fandazzle;14737=Herrero Esco=Smith Slagtree;14738=Otho Moji'ko=Otho Moji'ko;14846=Lhara=Lhara;14847=Profesor Tadeo Paleo=Professor Thaddeus Paleo;15165=Modista Jonti=Haughty Modiste;15175=Khur Golpicórneo=Khur Hornstriker;15176=Vargus=Vargus;15179=Mishta=Mishta;16376=Artesano Fijalontad=Craftsman Wilhelm;243855=Toron Rockhoof=Toron Rockhoof;248198=Aza'bek=Aza'bek;251905=Zerril Softbreeze=Zerril Softbreeze;251913=Aedi Thriceforged=Aedi Thriceforged;251973=Dominique Stefano=Dominique Stefano;251991=Taleen Shimmerthread=Taleen Shimmerthread;251993=Indari Sunseam=Indari Sunseam;252020=Jack Findle=Jack Findle;252083=Derek Odds=Derek Odds;252380=Othesia Evengale=Othesia Evengale;252449=Iallion Featherfall=Iallion Featherfall;252479=Daeann Steelwind=Daeann Steelwind;253004=Iaadaria Bitterwind=Iaadaria Bitterwind;254360=Belandiel Farflight=Belandiel Farflight;255701=Maralus=Maralus;255897=Friz Frazzlespark=Friz Frazzlespark;256731=Kalsey Sanden=Kalsey Sanden;257005=Valiena Swiftgale=Valiena Swiftgale;257019=Nyassa Swiftdraught=Nyassa Swiftdraught;257022=Messana Crestwind=Messana Crestwind;259766=Mika Darby=Mika Darby;260559=Gilliwigs=Gilliwigs;260560=Krikshank=Krikshank;260565=Kor'gar=Kor'gar;260570=Stitch Pinwizzle=Stitch Pinwizzle;267000=Paige=Paige;270780=Qujo=Qujo;272646=Miranda Turner=Miranda Turner"
local pnjCacheP03
local function NombrePnjP03(id)
  if not pnjCacheP03 then
    pnjCacheP03={}
    for k,es,en in pnjP03:gmatch("(%d+)=([^=;]*)=([^;]*)") do pnjCacheP03[tonumber(k)]={es,en} end
  end
  local n=pnjCacheP03[id]
  return n and n[GL.ingles and 2 or 1] or ("#"..id)
end
local function NombreMapaP03(m)
  local fn=type(C_Map)=="table" and C_Map.GetMapInfo
  if type(fn)=="function" then
    local ok,info=pcall(fn,m)
    if ok and type(info)=="table" and type(info.name)=="string" and info.name~="" then return info.name end
  end
  return "#"..m
end
-- Vendedores de un objeto para un bando ("Alliance"/"Horde"): { {npc, mapa, x, y}, ... }. Solo lectura: se guarda
-- la lista ya leída de cada objeto y bando (como mucho 12 objetos × 2 bandos) para no volver a leer la cadena.
local vendCacheP03={}
function GL.VendedoresP03(id,faccion)
  local s=vendedoresP03[id]
  if type(s)~="string" then return {} end
  local letra=faccion=="Horde" and "H" or faccion=="Alliance" and "A" or nil
  if not letra then return {} end
  local c=vendCacheP03[letra]; if not c then c={}; vendCacheP03[letra]=c end
  if c[id] then return c[id] end
  local l={}
  for npc,b,m,x,y in s:gmatch("(%d+):(%a+):(%d+):([%d.]+):([%d.]+)") do
    if b:find(letra,1,true) then l[#l+1]={npc=tonumber(npc),m=tonumber(m),x=tonumber(x),y=tonumber(y)} end
  end
  c[id]=l
  return l
end
local function MapaPasoP03()
  local R,d=GL.RUTA,db()
  local s=R and type(R.secciones)=="table" and d and R.secciones[d.seccion]
  local p=type(s)=="table" and type(s.pasos)=="table" and s.pasos[d.paso]
  local w=type(p)=="table" and type(p.wp)=="table" and p.wp[1]
  return type(w)=="table" and tonumber(w.m) or nil
end
-- Agrupa por vendedor lo que falta: elige primero el vendedor que cubre más objetos; a igualdad, el del mapa
-- del jugador, luego el del paso actual, luego el de una capital del bando y, por último, el de id menor.
-- faltan = { {id, nombre, cantidad}, ... }. Devuelve { {npc, m, x, y, objetos = {...}}, ... } (máximo 3 grupos).
function GL.ListaCompraP03(faltan,faccion,mapaJugador,mapaPaso)
  local capitales=capitalesR15[faccion] or {}
  local candidatos,pend={}, {}
  for _,f in ipairs(faltan or {}) do
    local vs=GL.VendedoresP03(f.id,faccion)
    if #vs>0 then
      pend[f.id]=f
      for _,v in ipairs(vs) do
        local c=candidatos[v.npc]
        if not c then c={npc=v.npc,m=v.m,x=v.x,y=v.y,cubre={}}; candidatos[v.npc]=c end
        c.cubre[f.id]=true
      end
    end
  end
  local function Peso(c)
    if c.m==mapaJugador then return 3 elseif c.m==mapaPaso then return 2 elseif capitales[c.m] then return 1 end
    return 0
  end
  local grupos={}
  while next(pend) and #grupos<3 do
    local mejor,mejorN
    for _,c in pairs(candidatos) do
      local n=0; for id in pairs(c.cubre) do if pend[id] then n=n+1 end end
      if n>0 and (not mejor or n>mejorN or (n==mejorN and (Peso(c)>Peso(mejor) or (Peso(c)==Peso(mejor) and c.npc<mejor.npc)))) then mejor,mejorN=c,n end
    end
    if not mejor then break end
    local g={npc=mejor.npc,m=mejor.m,x=mejor.x,y=mejor.y,objetos={}}
    for _,f in ipairs(faltan) do if pend[f.id] and mejor.cubre[f.id] then g.objetos[#g.objetos+1]=f; pend[f.id]=nil end end
    grupos[#grupos+1]=g
  end
  return grupos
end
local claveCompraP03,textoCompraP03
local function LineaCompraP03(materiales,ingredientes)
  local R=GL.RUTA
  local faccion=R and R.faccion
  if faccion~="Alliance" and faccion~="Horde" then return nil end
  local faltan,visto={},{}
  local function Anadir(a,n)
    if type(a)~="table" or visto[a.id] or a.alternativaManualR67 or a.alternativaCapituloL37 or a.capitulo then return end
    if type(n)=="number" and n>0 and vendedoresP03[a.id] then visto[a.id]=true; faltan[#faltan+1]={id=a.id,nombre=a.nombre,cantidad=n} end
  end
  for _,a in ipairs(materiales or {}) do
    if a.bolsas~=nil then Anadir(a,a.faltan or math.max(0,a.total-a.bolsas-(a.banco or 0))) end
  end
  for _,a in ipairs(ingredientes or {}) do
    if a.bolsas~=nil then Anadir(a,a.faltan or math.max(0,a.total-a.bolsas-(a.banco or 0))) end
  end
  if #faltan==0 then return nil end
  -- El panel se repinta a menudo con lo mismo: si no cambian el bando, los mapas ni lo que falta, la línea es la misma.
  local mapaJugador,mapaPaso=GL.MapaUnidadR14 and GL.MapaUnidadR14() or nil,MapaPasoP03()
  local k={faccion,tostring(mapaJugador),tostring(mapaPaso),GL.ingles and "en" or "es"}
  for _,f in ipairs(faltan) do k[#k+1]=f.id..":"..f.cantidad..":"..tostring(f.nombre) end
  k=table.concat(k,"|")
  if k==claveCompraP03 then return textoCompraP03 end
  claveCompraP03,textoCompraP03=k,nil
  local grupos=GL.ListaCompraP03(faltan,faccion,mapaJugador,mapaPaso)
  if #grupos==0 then return nil end
  local partes={}
  for _,g in ipairs(grupos) do
    local o={}; for _,f in ipairs(g.objetos) do o[#o+1]=f.nombre.." x"..f.cantidad end
    partes[#partes+1]=NombrePnjP03(g.npc).." ("..NombreMapaP03(g.m)..(" %.0f, %.0f"):format(g.x,g.y).."): "..table.concat(o,", ")
  end
  textoCompraP03=T("Lista de compra por vendedor (QuestieDB Forever, sin comprobar en el juego; existencias no garantizadas): ","Shopping list by vendor (QuestieDB Forever, not verified in game; stock not guaranteed): ")..table.concat(partes," · ")
  return textoCompraP03
end
GL.LineaCompraP03=LineaCompraP03
function GL.TextoMaterialesRutaR3()
  local filas={}
  local materiales=GL.MaterialesRutaR3()
  local resumenCap={}
  local avisosBanco,porCiudad={},{}
  local anticipados={}
  local capitales=GL.RUTA and capitalesR15[GL.RUTA.faccion] or {}
  for _,a in ipairs(materiales) do
    local anticipado=a.anticipado or 0
    if anticipado>0 and a.bolsas~=nil and not a.alternativaCapituloL37 and not a.alternativaManualR67 then
      local necesario=math.max(0,a.cerca-a.bolsas)
      if a.bolsas>0 or (necesario>0 and (a.banco==nil or a.banco>0 or not a.bancoActual)) then
        anticipados[#anticipados+1]=a.nombre.." x"..anticipado
      end
    end
    local v=a.visitaBanco
    local ubicacion=v and (capitales[v.mapa] or neutralesR16[v.mapa])
    if v and ubicacion and (anticipado==0 or a.total>a.cerca) and (a.bolsas==nil or a.bolsas<a.total or a.depositar and a.depositar>0) then
      local grupo=porCiudad[v.mapa]
      if not grupo then grupo={ciudad=ubicacion[GL.ingles and 2 or 1],neutral=neutralesR16[v.mapa]~=nil,objetos={}}; porCiudad[v.mapa]=grupo; avisosBanco[#avisosBanco+1]=grupo end
      grupo.objetos[#grupo.objetos+1]=a.nombre
    end
    if a.capitulo then
      resumenCap[a.capitulo]=resumenCap[a.capitulo] or {}
      table.insert(resumenCap[a.capitulo],a)
    else
    local txt=a.nombre.." x"..a.total.." ("..T("nivel ","level ")..a.nivel..")"
    local accion
    if a.alternativaManualR67 then accion=T("conserva una copia si aparece; comprueba si ya tienes el capítulo en bolsas o banco antes de comprar o combinar","keep one copy if it drops; check whether you already have the chapter in bags or bank before buying or combining")
    elseif a.bolsas==nil then accion=T("comprueba tus bolsas","check your bags")
    elseif a.retirar>0 then accion=(a.bancoActual and T("retira ","withdraw ") or T("comprueba el banco; última lectura permite retirar ","check bank; last scan suggests withdrawing "))..a.retirar
    elseif a.depositar>0 then accion=(a.visitaBanco and neutralesR16[a.visitaBanco.mapa] and T("si mantienes la visita y tienes acceso al próximo banco, deposita ","if you keep the planned visit and can access the next bank, deposit ") or T("deposita ","deposit "))..a.depositar
    elseif a.cerca>a.bolsas then accion=T("lleva en bolsas ","carry in bags ")..a.cerca..T("; comprueba el banco antes de comprar","; check bank before buying")
    elseif a.bolsas>=a.total then accion=T("conserva; cantidad suficiente","keep; enough in bags")
    elseif a.bancoActual and a.faltan==0 then accion=T("conserva; cantidad suficiente entre bolsas y banco","keep; enough in bags and bank")
    elseif a.bancoActual then accion=T("conserva; faltan ","keep; missing ")..a.faltan
    else accion=T("conserva; comprueba el banco antes de comprar","keep; check bank before buying") end
    if (a.anticipado or 0)>0 then accion=T("si no prevés otro banco: ","if no other bank stop is planned: ")..accion end
    local mis={}; for _,m in ipairs(a.misiones) do mis[#mis+1]=m.nombre..(m.opcional and T(" (opcional)"," (optional)") or "") end
    local fuente=fuentesR4[a.id]
    if fuente and (a.bolsas==nil or a.bolsas<a.total) and not (a.bancoActual and a.faltan==0) then accion=accion.." · "..fuente[GL.ingles and 2 or 1] end
    filas[#filas+1]=txt..": "..accion.." · "..T("bolsas ","bags ")..(a.bolsas or "?")..", "..T("banco ","bank ")..(a.banco or "?")..(a.banco~=nil and not a.bancoActual and T(" (última lectura)"," (last scan)") or "").." · "..table.concat(mis,", ")
  end
    end
  if next(resumenCap) then
    filas[#filas+1]=T("Las verdes colinas de Tuercespina: conserva una copia si aparece; comprueba los capítulos en bolsas y banco antes de comprar o combinar páginas.","The Green Hills of Stranglethorn: keep one copy if it drops; check chapters in bags and bank before buying or combining pages.")
    for _,cap in ipairs(capitulosR13) do
      local lista=resumenCap[cap.romano]
      if lista then
        local pref=T("Capítulo ","Chapter ")..cap.romano..": "
        local a=lista[1]
        if not a.pagina then
          local accion
          if a.bolsas and a.bolsas>=1 then accion=T("ensamblado; conserva para la entrega final","assembled; keep for final turn-in")
          elseif a.retirar and a.retirar>0 then accion=a.bancoActual and T("retira el capítulo del banco","withdraw chapter from bank") or T("comprueba el banco; última lectura con capítulo","check bank; chapter in last scan")
          else accion=T("ya entregado o ensamblado; comprueba el capítulo con Barnil y el banco; no repitas las páginas","already turned in or assembled; check chapter with Barnil and bank; do not collect pages again") end
          filas[#filas+1]=pref..accion
        else
          local bolsas,banco,faltan,inciertas,depositar,retirar,sobran={},{},{},{},{},{},{}
          for _,v in ipairs(lista) do
            local p=tostring(v.pagina)
            if v.bolsas and v.bolsas>=1 then bolsas[#bolsas+1]=p
            elseif v.bolsas==nil then inciertas[#inciertas+1]=p
            elseif v.bancoActual and v.banco>0 then banco[#banco+1]=p
            elseif v.bancoActual and not v.alternativaCapituloL37 then faltan[#faltan+1]=p
            else inciertas[#inciertas+1]=p end
            if v.depositar and v.depositar>0 then depositar[#depositar+1]=p end
            if v.retirar and v.retirar>0 then retirar[#retirar+1]=p end
            if v.bolsas and v.bolsas>1 then sobran[#sobran+1]=p.." x"..(v.bolsas-1) end
          end
          local partes={#bolsas.."/"..#cap.paginas..T(" páginas en bolsas"," pages in bags")}
          local function grupo(l,etiqueta) if #l>0 then partes[#partes+1]=etiqueta..table.concat(l,", ") end end
          grupo(banco,T("en banco: ","in bank: ")); grupo(faltan,T("faltan: ","missing: ")); grupo(inciertas,T("comprueba bolsas/banco: ","check bags/bank: "))
          grupo(depositar,T("deposita (si mantienes la próxima visita y tienes acceso): ","deposit (if you keep the next visit and have access): ")); grupo(retirar,T("retira (verifica si banco cerrado): ","withdraw (verify if bank closed): ")); grupo(sobran,T("copias extra en bolsas (no necesarias para este capítulo): ","extra copies in bags (not needed for this chapter): "))
          if a.alternativaCapituloL37 then
            partes[#partes+1]=T("comprueba primero si ya tienes el capítulo en bolsas o banco; no compres ni combines páginas sin verificarlo","first check whether you already have the chapter in bags or bank; do not buy or combine pages before checking")
          elseif #bolsas==#cap.paginas then partes[#partes+1]=T("juego completo; entrega a Barnil cuando el capítulo esté disponible","set complete; turn in to Barnil when chapter is available") end
          filas[#filas+1]=pref..table.concat(partes," · ")
        end
      end
    end
  end
  if #filas==0 then return nil,materiales end
  if #anticipados>0 then
    table.insert(filas,1,T("Banco: no consta otra visita a un banco antes de estas misiones. Si no prevés otro banco, comprueba el banco y lleva lo disponible: ","Bank: no further bank visit is recorded before these quests. If you do not plan another bank stop, check the bank and carry what is available: ")..table.concat(anticipados,", ")..".")
  end
  for i=#avisosBanco,1,-1 do
    local a=avisosBanco[i]
    table.insert(filas,1,T("Si mantienes la visita prevista a ","If your planned visit to ")..a.ciudad..T(", aprovecha para comprobar el banco (sin desvíos): ",", remains on your route, use it to check the bank (no detours): ")..(a.neutral and T("[si tienes acceso] ","[if you have access] ") or "")..table.concat(a.objetos,", ")..".")
  end
  local acopio=GL.AcopioLocalR57(materiales)
  if acopio then table.insert(filas,1,acopio) end
  local ingredientes=ingredientesRutaR30(materiales,true)
  if #ingredientes>0 then
    filas[#filas+1]=T("Ingredientes alternativos si decides fabricar (no son entregas adicionales):", "Alternative ingredients if you choose to craft (not extra quest turn-ins):")
    for _,a in ipairs(ingredientes) do
      local txt=a.nombre.." x"..a.total.." · "..table.concat(a.productos,", ").." · "..T("bolsas ","bags ")..(a.bolsas or "?")..", "..T("banco ","bank ")..(a.banco or "?")
      if a.reservaDirecta>0 then txt=txt..T("; además de la reserva directa x","; in addition to direct reserve x")..a.reservaDirecta end
      if a.condicional or not a.bancoActual then txt=txt..T(" (orientativo; comprueba el banco)"," (advisory; check bank)") end
      if a.faltan~=nil then txt=txt..T("; faltan ","; missing ")..a.faltan end
      local zona=zonasR11[a.id]; if zona then txt=txt.." · "..zona[GL.ingles and 2 or 1] end
      filas[#filas+1]=txt
    end
  end
  local okCompra,compra=pcall(LineaCompraP03,materiales,ingredientes)   -- 10.1.1 (C17 P-03)
  if okCompra and compra then filas[#filas+1]=compra end
  return T("Materiales para futuras misiones (reserva orientativa)","Materials for future quests (advisory reserve)").."\n"..table.concat(filas,"\n"),materiales
end
if GL.AnadirIngles then GL.AnadirIngles({
  ["Materiales para futuras misiones"]="Materials for future quests",
  ["Aprovechar paradas en poblados"]="Make the most of town stops",
  ["Avisos locales de misiones, banco, instructor, reparación y vuelos."]="Local reminders for quests, bank, trainer, repairs and flight points.",
  ["Avisos orientativos para conservar, depositar y retirar objetos de futuras misiones de la ruta."]="Advisory reminders to keep, deposit and withdraw items for future route quests.",
}) end
-- Ajuste en la interfaz existente; no crea una ventana ni un atajo.
GL.ajustesInterfaz = GL.ajustesInterfaz or {}
table.insert(GL.ajustesInterfaz, { "materialesRutaR3", "Materiales para futuras misiones", "Avisos orientativos para conservar, depositar y retirar objetos de futuras misiones de la ruta.",
  function() local d=db(); return d and d.materialesRutaR3~=false end,
  function(v) local d=db(); if d then d.materialesRutaR3=v end end, pestana="avisos" })

table.insert(GL.ajustesInterfaz, { "paradaRutaR17", "Aprovechar paradas en poblados", "Avisos locales de misiones, banco, instructor, reparación y vuelos.",
  function() local d=db(); return d and d.paradaRutaR17~=false end,
  function(v) local d=db(); if d then d.paradaRutaR17=v end end, pestana="avisos" })
