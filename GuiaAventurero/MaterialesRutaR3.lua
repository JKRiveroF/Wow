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
    end
    if q==338 and n and (e=="activa" or e=="futura") then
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
    elseif q==6504 and elegible and r.faccion=="Horde" then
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
    elseif elegible then
      for _,mat in ipairs(catalogo[q]) do reservar(mat,q,m,e=="activa" or nivel>=n-3) end
    end
  end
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
