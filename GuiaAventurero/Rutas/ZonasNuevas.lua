-- ZonasNuevas.lua: misiones de Clarofluvial (Riverglades, 35-47) y Monte Hyjal (54-60) como pasos extra de la ruta.
-- Van al final de una sección ya existente, así que los índices guardados no cambian; Itinerario.lua decide cuándo tocan.
-- Fuente: QuestieDB Forever 1.1.16 (recogida, objetivos, entrega, requisitos y razas). Solo entran misiones con todos sus
-- puntos localizados, sin clase, profesión, reputación ni repetición, y cuya cadena previa también está en la ruta.
-- El nombre en español es nuestro hasta que el cliente da el oficial (GL.nombresRuta, NombreOficial).
local _, GL = ...
if type(GL) ~= "table" or not GL.requisitosRuta then return end

-- { misión, facción, nivel mínimo, nivel, español, inglés, requisitos, { acción, [mapa,] x, y[, personaje] }... }
local DATOS = {
  [2548] = {
    { 93786, "H", 35, 36, "Un mensaje de sangre", "A Message in Blood", {}, { { "A", 59.4, 45.6, "Krom'rosh" }, { "C", 44.1, 80.9 }, { "T", 59.4, 45.6, "Krom'rosh" } } },
    { 93787, "H", 36, 36, "Comida al alcance", "Food for the Taking", {}, { { "A", 59.4, 45.6, "Krom'rosh" }, { "C", 43.1, 82.5 }, { "T", 59.4, 45.6, "Krom'rosh" } } },
    { 93976, "H", 36, 36, "El comerciante goblin", "The Goblin Trader", { alguna = { 93788 } }, { { "A", 59.9, 46, "Kreza Darkthorn" }, { "T", 77.1, 52.9, "Friz Chispachás" } } },
    { 94480, "H", 36, 36, "Un regalo de nuestros enemigos", "A Gift From Our Enemies", { alguna = { 93787 } }, { { "A", 59.4, 45.6, "Krom'rosh" }, { "T", 58.6, 44.6, "Gorg" } } },
    { 94999, "A", 36, 36, "Ojitos para el vigía", "Eyes for the Watchman", {}, { { "A", 43.4, 82.4, "Eleanor Holmsby" }, { "T", 36.4, 75.8, "Vigía Fredericks" } } },
    { 95059, "A", 36, 36, "La caja de Friz Chispachás", "Frazzlespark's Crate", {}, { { "A", 77.1, 52.9, "Friz Chispachás" }, { "T", 66.7, 81, "Demar Brant" } } },
    { 95062, "H", 36, 36, "La caja de Friz Chispachás", "Frazzlespark's Crate", {}, { { "A", 77.1, 52.9, "Friz Chispachás" }, { "T", 59.4, 45.6, "Krom'rosh" } } },
    { 95147, "A", 36, 37, "El explorador perdido", "The Lost Scout", {}, { { "A", 23.7, 67.8, "Explorador Bolain" }, { "T", 39.6, 74.7, "Cedric Dalton" } } },
    { 95148, "A", 36, 37, "Informe sobre los gnolls de la guardia sureña", "Southern Watch Gnoll Report", { alguna = { 95147 } }, { { "A", 39.6, 74.7, "Cedric Dalton" }, { "T", 66.7, 81, "Demar Brant" } } },
    { 95156, "A", 36, 37, "Rellenar y plantar", "Stuff 'Em and Stick 'Em", {}, { { "A", 66.2, 79.6, "Ember Filosusurro" }, { "C", 53.7, 75.4 }, { "T", 66.2, 79.6, "Ember Filosusurro" } } },
    { 95330, "A", 36, 37, "Cuida del prójimo", "Love Thy Neighbor", {}, { { "A", 64.6, 82.9, "Cassandra Wheeler" }, { "T", 41.2, 62.9, "Halligan Turner" } } },
    { 93788, "H", 36, 38, "Hojas prestadas", "Borrowed Blades", {}, { { "A", 59.9, 46, "Kreza Darkthorn" }, { "C", 40.7, 63.4 }, { "T", 59.9, 46, "Kreza Darkthorn" } } },
    { 94481, "H", 36, 38, "Una ración de fuerza", "A Serving of Strength", { alguna = { 94480 } }, { { "A", 58.6, 44.6, "Gorg" }, { "C", 58.2, 36.6 }, { "T", 58.6, 44.6, "Gorg" } } },
    { 94532, "H", 36, 38, "Plaga de gnolls", "Gnoll Infestation", { alguna = { 96109 }, excluye = { 94678 } }, { { "A", 60.5, 47.9, "Neza Bloodsnout" }, { "C", 30.4, 60.7 }, { "C", 30.6, 61.3 }, { "T", 60.5, 47.9, "Neza Bloodsnout" } } },
    { 94535, "H", 36, 38, "Bandidos de las Colinas Erizadas", "Bristle Hills Bandits", { alguna = { 96109 } }, { { "A", 59.9, 46, "Kreza Darkthorn" }, { "C", 30.1, 61 }, { "T", 59.9, 46, "Kreza Darkthorn" } } },
    { 94613, "A", 36, 38, "Mi reino por un caballo", "My Kingdom for a Horse", {}, { { "A", 66.7, 81, "Demar Brant" }, { "T", 54.9, 73, "Benjy Wheeler" } } },
    { 94614, "A", 36, 38, "Diablillos de agua dulce", "Freshwater Fiends", {}, { { "A", 54.9, 73, "Benjy Wheeler" }, { "C", 48.5, 77.6 }, { "C", 48.2, 78.1 }, { "T", 54.9, 73, "Benjy Wheeler" } } },
    { 94615, "A", 36, 38, "No tengo potra", "Foal Play", { alguna = { 94613 } }, { { "A", 54.9, 73, "Benjy Wheeler" }, { "C", 54.1, 78.1 }, { "T", 54.9, 73, "Benjy Wheeler" } } },
    { 94617, "A", 36, 38, "A cazar coyotes", "Coyote Huntin'", { alguna = { 94615 } }, { { "A", 54.9, 73, "Benjy Wheeler" }, { "C", 53.8, 85.3 }, { "T", 54.9, 73, "Benjy Wheeler" } } },
    { 94618, "A", 36, 38, "Los corceles huidos de los Wheeler", "Wheeler's Fleeing Steeds", { alguna = { 94615 } }, { { "A", 54.9, 73, "Benjy Wheeler" }, { "T", 53.7, 66.3, "Caballo perdido" } } },
    { 94678, "A", 36, 38, "Plaga de gnolls", "Gnoll Infestation", { excluye = { 94532 } }, { { "A", 39.6, 74.7, "Cedric Dalton" }, { "C", 30.4, 60.7 }, { "C", 30.6, 61.3 }, { "T", 39.6, 74.7, "Cedric Dalton" } } },
    { 94842, "A", 36, 38, "Abono gourmet", "Unsavory Plant Food", {}, { { "A", 41.2, 62.9, "Halligan Turner" }, { "C", 50.1, 68.5 }, { "C", 44.5, 79 }, { "C", 48.8, 78 }, { "T", 41.2, 62.9, "Halligan Turner" } } },
    { 94843, "A", 36, 38, "De la semilla al brote", "From Seed to Sprout", { alguna = { 94842 } }, { { "A", 41.2, 62.9, "Halligan Turner" }, { "C", 37.3, 65.3 }, { "T", 41.2, 62.9, "Halligan Turner" } } },
    { 94881, "A", 36, 38, "Abalorios curiosos", "Curious Trinkets", {}, { { "A", 66.8, 81.1, "Ashe Salámbar" }, { "C", 48.1, 48.4 }, { "T", 66.8, 81.1, "Ashe Salámbar" } } },
    { 94923, "A", 36, 38, "Me quito el sombrero", "Hats Off", {}, { { "A", 43.3, 82.7, "Robbie Holmsby" }, { "C", 49.3, 78.7 }, { "T", 43.3, 82.7, "Robbie Holmsby" } } },
    { 94931, "A", 36, 38, "Sierras robadas", "Stolen Saws", {}, { { "A", 41.2, 62.9, "Halligan Turner" }, { "C", 20.4, 69.4 }, { "T", 41.2, 62.9, "Halligan Turner" } } },
    { 94992, "A", 36, 38, "Ronda de rescate", "Rescue Roundup", { alguna = { 94618 } }, { { "A", 53.7, 66.3, "Caballo perdido" }, { "C", 55.1, 73 }, { "T", 54.9, 73, "Benjy Wheeler" } } },
    { 95329, "A", 36, 38, "Trabajo de campo", "Out in the Field", { alguna = { 94877 } }, { { "A", 66.7, 81, "Demar Brant" }, { "T", 59.5, 64, "Vigía Cornelius" } } },
    { 95561, "A", 36, 38, "La niña de sus ojos", "Apple of My Eye", { alguna = { 94877 } }, { { "A", 63.8, 82.2, "Tessa Albabrillante" }, { "C", 60.9, 83.3 }, { "T", 63.8, 82.2, "Tessa Albabrillante" } } },
    { 95603, "A", 36, 38, "Murciélagos en el campanario", "Bats in the Belfry", {}, { { "A", 61.8, 83.1, "Hermana Rowland" }, { "C", 60, 84.2 }, { "T", 61.8, 83.1, "Hermana Rowland" } } },
    { 95913, "A", 36, 38, "Digno de una princesa", "Fit for a Princess", { alguna = { 95561 } }, { { "A", 63.8, 82.2, "Tessa Albabrillante" }, { "C", 53.9, 83.7 }, { "T", 63.8, 82.2, "Tessa Albabrillante" } } },
    { 95943, "A", 36, 38, "La afición del supervisor", "Foreman's Plight", {}, { { "A", 63.4, 80.6, "Bertrand Frente Recia" }, { "C", 51.2, 57.2 }, { "T", 63.4, 80.6, "Bertrand Frente Recia" } } },
    { 95961, "A", 36, 38, "Ausencia", "Stepped Out", { alguna = { 95913 } }, { { "A", 63.8, 82.2, "Tessa Albabrillante" }, { "T", 78.8, 54.2, "Gray Albabrillante" } } },
    { 95983, "A", 36, 38, "Un festín para los buitres", "A Feast for Buzzards", {}, { { "A", 61.6, 58.8, "Cadáver picoteado" }, { "T", 59.5, 64, "Vigía Cornelius" } } },
    { 96009, "A", 36, 38, "Alto riesgo", "High Stakes", { alguna = { 95943 } }, { { "A", 63.4, 80.6, "Bertrand Frente Recia" }, { "C", 37.3, 61.4 }, { "T", 63.4, 80.6, "Bertrand Frente Recia" } } },
    { 96063, "AH", 36, 38, "Oro gaseoso", "Gaseous Gold", {}, { { "A", 68.2, 48.6, "Sleebo Espetafrito" }, { "C", 60.2, 58.6 }, { "T", 68.2, 48.6, "Sleebo Espetafrito" } } },
    { 96103, "H", 36, 38, "Un festín para los buitres", "A Feast for Buzzards", {}, { { "A", 61.6, 58.8, "Cadáver picoteado" }, { "T", 60.5, 47.9, "Neza Bloodsnout" } } },
    { 94483, "H", 36, 39, "Enséñales cómo se hace", "Show Them How It's Done", { todas = { 93786, 93787 } }, { { "A", 59.4, 45.6, "Krom'rosh" }, { "C", 47.7, 67.8 }, { "C", 47, 67.9 }, { "T", 59.4, 45.6, "Krom'rosh" } } },
    { 94857, "A", 36, 39, "Si un árbol cae y nadie lo oye...", "If a Tree Falls, and No One Hears...", {}, { { "A", 46.1, 71, "Curly" }, { "T", 41.4, 64.5, "Hurley" } } },
    { 94861, "A", 36, 39, "Manos amigas", "Helping Hands", { alguna = { 94857 } }, { { "A", 41.4, 64.5, "Hurley" }, { "C", 46.1, 71 }, { "T", 41.2, 62.9, "Halligan Turner" } } },
    { 94924, "A", 36, 39, "Cazar a los cazadores", "Hunting the Hunters", {}, { { "A", 59.5, 64, "Vigía Cornelius" }, { "C", 58.5, 57.5 }, { "T", 59.5, 64, "Vigía Cornelius" } } },
    { 94925, "A", 36, 39, "Un trato peludo", "A Fur Trade", {}, { { "A", 59.5, 64, "Vigía Cornelius" }, { "C", 57.7, 53 }, { "T", 59.5, 64, "Vigía Cornelius" } } },
    { 94928, "A", 36, 39, "Unas pieles para Friz", "A Few Furs for Friz", { alguna = { 94925 } }, { { "A", 59.5, 64, "Vigía Cornelius" }, { "T", 77.1, 52.9, "Friz Chispachás" } } },
    { 95064, "A", 36, 39, "Medidas preventivas", "Preventative Measures", { alguna = { 94924 } }, { { "A", 59.5, 64, "Vigía Cornelius" }, { "C", 58.2, 36.6 }, { "T", 59.5, 64, "Vigía Cornelius" } } },
    { 95066, "A", 36, 39, "El problema de Rog'mar", "The Rog'mar Situation", { todas = { 95064, 95426 } }, { { "A", 59.5, 64, "Vigía Cornelius" }, { "T", 66.7, 81, "Demar Brant" } } },
    { 95426, "A", 36, 39, "Suministros de Rog'mar", "Rog'mar Supplies", { alguna = { 94924 } }, { { "A", 59.5, 64, "Vigía Cornelius" }, { "C", 57.1, 36.5 }, { "T", 59.5, 64, "Vigía Cornelius" } } },
    { 95984, "A", 36, 39, "La canción del zancaalta", "Song of the Strider", { alguna = { 95983 } }, { { "A", 59.5, 64, "Vigía Cornelius" }, { "C", 65.3, 58.8 }, { "T", 59.5, 64, "Vigía Cornelius" } } },
    { 96104, "H", 36, 39, "La canción del zancaalta", "Song of the Strider", { alguna = { 96103 } }, { { "A", 60.5, 47.9, "Neza Bloodsnout" }, { "C", 65.3, 58.8 }, { "T", 60.5, 47.9, "Neza Bloodsnout" } } },
    { 94533, "H", 36, 40, "El hocico de Snargl", "Snargl's Snout", { alguna = { 96109 }, excluye = { 94679 } }, { { "A", 60.5, 47.9, "Neza Bloodsnout" }, { "C", 16, 73.2 }, { "T", 60.5, 47.9, "Neza Bloodsnout" } } },
    { 94679, "A", 36, 40, "El hocico de Snargl", "Snargl's Snout", { excluye = { 94533 } }, { { "A", 39.6, 74.7, "Cedric Dalton" }, { "C", 16, 73.2 }, { "T", 39.6, 74.7, "Cedric Dalton" } } },
    { 94727, "H", 36, 40, "Cavar en busca de respuestas", "Digging for Answers", { todas = { 94672, 94680 } }, { { "A", 59.5, 44, "Tran'gul" }, { "C", 50, 47 }, { "T", 50, 47, "Clubtoe" } } },
    { 94829, "A", 36, 40, "Lo perdido", "What We Lost", {}, { { "A", 52.8, 42.4, "Granjero Elbrim" }, { "C", 46.9, 44.4 }, { "T", 52.8, 42.4, "Granjero Elbrim" } } },
    { 94858, "A", 36, 40, "Todo lo que queda", "All That's Left", { alguna = { 94829 } }, { { "A", 52.8, 42.4, "Granjero Elbrim" }, { "C", 53.7, 44.8 }, { "C", 52.5, 43.1 }, { "T", 52.8, 42.4, "Granjero Elbrim" } } },
    { 94877, "A", 36, 40, "Salvar Clarosol", "Saving Sunnyglade", {}, { { "A", 66.7, 81, "Demar Brant" }, { "C", 49.5, 49.5 }, { "C", 45.8, 47.3 }, { "C", 50, 48.5 }, { "T", 66.7, 81, "Demar Brant" } } },
    { 94879, "A", 36, 40, "Retazos de conocimiento", "Scraps of Knowledge", {}, { { "A", 66.8, 81.1, "Ashe Salámbar" }, { "C", 45.1, 49.5 }, { "T", 66.8, 81.1, "Ashe Salámbar" } } },
    { 94961, "AH", 36, 40, "Morder la mano", "Biting the Hand", {}, { { "A", 47.3, 51.4, "Fuzzle" }, { "C", 48.2, 48.3 }, { "T", 47.3, 51.4, "Fuzzle" } } },
    { 94963, "AH", 36, 40, "Morder la mano", "Biting the Hand", { alguna = { 94961 } }, { { "A", 47.3, 51.4, "Fuzzle" }, { "C", 41.6, 47.7 }, { "T", 41.6, 47.7, "Tesoro de Fuzzle" } } },
    { 95121, "AH", 36, 40, "El sabor del mar", "A Taste of the Sea", {}, { { "A", 79, 54.2, "Fimbo Grasas" }, { "C", 73.9, 69 }, { "C", 69.1, 72.8 }, { "T", 79, 54.2, "Fimbo Grasas" } } },
    { 95163, "H", 38, 40, "Hazlos retroceder", "Drive Them Back", {}, { { "A", 70.7, 28.1, "Na'zok" }, { "C", 72.5, 39.1 }, { "T", 70.7, 28.1, "Na'zok" } } },
    { 95295, "AH", 36, 40, "Conozco a alguien que...", "I Know a Guy", { alguna = { 95294 } }, { { "A", 77.1, 52.9, "Friz Chispachás" }, { "T", 1434, 27.4, 74.1, "Caravanero Ruzzgot" } } },
    { 95296, "AH", 36, 40, "Envíos y portes", "Shipping and Handling", { alguna = { 95294 } }, { { "A", 77.1, 52.9, "Friz Chispachás" }, { "T", 1446, 67.6, 23.1, "Maestro de los muelles Vaporchispa" } } },
    { 95417, "H", 36, 40, "Los morados", "The Purple Ones", { alguna = { 94727 } }, { { "A", 50, 47, "Clubtoe" }, { "T", 49.2, 46.8, "Twilight Brute" } } },
    { 95418, "H", 36, 40, "Corre la voz", "Spread the Word", { alguna = { 95427 } }, { { "A", 50, 47, "Clubtoe" }, { "T", 59.5, 44, "Tran'gul" } } },
    { 95420, "H", 36, 40, "Tierra de gigantes", "Land of Giants", { alguna = { 95418 } }, { { "A", 59.5, 44, "Tran'gul" }, { "T", 64.5, 14.7, "Clugfist" } } },
    { 95601, "H", 36, 40, "Los morados", "The Purple Ones", { alguna = { 95417 } }, { { "A", 48, 48, "Twilight Brute" }, { "C", 45.8, 50.6 }, { "C", 47.1, 49.2 }, { "T", 50, 47, "Clubtoe" } } },
    { 95602, "H", 36, 40, "Luces enfermizas", "Sickening Lights", { alguna = { 94727 } }, { { "A", 50, 47, "Clubtoe" }, { "C", 47.2, 49.2 }, { "T", 50, 47, "Clubtoe" } } },
    { 95642, "A", 36, 40, "Magias abominables", "Abominable Magics", {}, { { "A", 47.7, 47.3, "Aprendiza Claire" }, { "C", 47.2, 50.5 }, { "T", 47.7, 47.3, "Aprendiza Claire" } } },
    { 95643, "A", 36, 40, "Purga indiscriminada", "Indiscriminate Purge", {}, { { "A", 47.7, 47.3, "Aprendiza Claire" }, { "C", 45.8, 50.6 }, { "C", 47.1, 49.2 }, { "T", 47.7, 47.3, "Aprendiza Claire" } } },
    { 96067, "AH", 36, 40, "Prueba sobre el terreno", "Rock 'em and Sock 'em", { alguna = { 96063 } }, { { "A", 68.2, 48.6, "Sleebo Espetafrito" }, { "C", 68.2, 48.7 }, { "T", 68.2, 48.6, "Sleebo Espetafrito" } } },
    { 96081, "A", 36, 40, "Vendas para heridas", "Wound Dressings", { alguna = { 94877 } }, { { "A", 65.5, 79, "Hermano Lowley" }, { "C", 1424, 45.2, 28.3 }, { "T", 65.5, 79, "Hermano Lowley" } } },
    { 96082, "A", 36, 40, "Auxiliar de medicina", "Doctor's Orderly", { alguna = { 96081 } }, { { "A", 65.5, 79, "Hermano Lowley" }, { "C", 65.4, 79.2 }, { "T", 65.5, 79, "Hermano Lowley" } } },
    { 96083, "A", 36, 40, "Cuarentena eclesiástica", "Clerical Quarantine", { alguna = { 96082 } }, { { "A", 65.5, 79, "Hermano Lowley" }, { "T", 61.8, 83.1, "Hermana Rowland" } } },
    { 96084, "A", 36, 40, "Algo en el agua", "Something's in the Water", { alguna = { 96083 } }, { { "A", 61.8, 83.1, "Hermana Rowland" }, { "C", 62, 56.3 }, { "T", 61.8, 83.1, "Hermana Rowland" } } },
    { 96107, "H", 36, 40, "Plumas para flechas", "Feathers for Fletching", {}, { { "A", 60.5, 47.9, "Neza Bloodsnout" }, { "C", 65.5, 58.1 }, { "T", 60.5, 47.9, "Neza Bloodsnout" } } },
    { 96108, "H", 36, 40, "Puntas venenosas", "Poison Tips", { alguna = { 96107 } }, { { "A", 60.5, 47.9, "Neza Bloodsnout" }, { "C", 62.2, 58.9 }, { "T", 60.5, 47.9, "Neza Bloodsnout" } } },
    { 96109, "H", 36, 40, "El carcaj de un cazador", "A Hunter's Quiver", { alguna = { 96108 } }, { { "A", 60.5, 47.9, "Neza Bloodsnout" }, { "C", 57.7, 53 }, { "T", 60.5, 47.9, "Neza Bloodsnout" } } },
    { 94668, "H", 36, 41, "El anillo del maestro de sangre", "Bloodmaster's Ring", { todas = { 95424, 95425 } }, { { "A", 64.5, 14.7, "Clugfist" }, { "T", 65.6, 21.3, "Jezap Jinglesprocket" } } },
    { 94672, "H", 36, 41, "El Crepúsculo se acerca", "Encroaching Twilight", { alguna = { 94483 } }, { { "A", 59.5, 44, "Tran'gul" }, { "C", 49.5, 49.5 }, { "C", 45.8, 47.3 }, { "C", 50, 48.5 }, { "T", 59.5, 44, "Tran'gul" } } },
    { 94680, "H", 36, 41, "Misivas del Crepúsculo", "Twilight Missives", { alguna = { 94483 } }, { { "A", 59.5, 44, "Tran'gul" }, { "C", 45.8, 47.3 }, { "T", 59.5, 44, "Tran'gul" } } },
    { 94884, "A", 36, 41, "Un descubrimiento perturbador", "An Unsettling Discovery", { alguna = { 95562 } }, { { "A", 47.7, 47.3, "Aprendiza Claire" }, { "T", 66.8, 81.1, "Ashe Salámbar" } } },
    { 95033, "H", 40, 41, "Al otro lado", "On the Other Side", {}, { { "A", 58.1, 45.3, "Tan'jani" }, { "T", 1444, 74.4, 43.4, "Médico brujo Uzer'i" } } },
    { 95118, "AH", 36, 41, "Salvajes de agua salada", "Saltwater Savages", {}, { { "A", 79.5, 52.7, "Maestro de los muelles Silbazumbido" }, { "C", 74.7, 68.4 }, { "C", 73.8, 69.8 }, { "T", 79.5, 52.7, "Maestro de los muelles Silbazumbido" } } },
    { 95162, "H", 38, 41, "Cosecha de colmillos pálidos", "Paletusk Harvesting", {}, { { "A", 70.7, 28.1, "Na'zok" }, { "C", 68.4, 29.2 }, { "T", 70.7, 28.1, "Na'zok" } } },
    { 95183, "H", 38, 41, "Primer paso: roca", "Step One: Rock", { todas = { 95424, 95425 } }, { { "A", 69.6, 25.9, "Gorgegut" }, { "C", 65.2, 25 }, { "T", 67.2, 21.8, "Hamur" } } },
    { 95219, "A", 40, 41, "De puerto a puerto", "From Port to Port", {}, { { "A", 77.1, 52.9, "Friz Chispachás" }, { "T", 1444, 31, 43.1, "Mardrack Fonverde" } } },
    { 95424, "H", 36, 41, "La fuerza da la razón", "Might Makes Right", { alguna = { 95420 } }, { { "A", 64.5, 14.7, "Clugfist" }, { "C", 75.2, 31.2 }, { "C", 73.8, 26.5 }, { "T", 64.5, 14.7, "Clugfist" } } },
    { 95427, "H", 36, 41, "¡No más Crepúsculo!", "Twilight No More!", { todas = { 95601, 95602 } }, { { "A", 50, 47, "Clubtoe" }, { "C", 44.9, 51.2 }, { "T", 50, 47, "Clubtoe" } } },
    { 95428, "H", 36, 41, "El decreto de Clugfist", "Clugfist's Decree", { todas = { 95424, 95425 } }, { { "A", 64.5, 14.7, "Clugfist" }, { "T", 59.4, 45.6, "Krom'rosh" } } },
    { 95431, "H", 38, 41, "Rumores de descontento", "Rumblings of Discontent", { alguna = { 94744 } }, { { "A", 33.5, 37.9, "Da'grosh" }, { "T", 27.3, 37, "Crag'rog" } } },
    { 95562, "A", 36, 41, "Que les corten la cabeza", "Cut Off the Heads", { todas = { 95642, 95643 } }, { { "A", 47.7, 47.3, "Aprendiza Claire" }, { "C", 44.9, 51.2 }, { "T", 47.7, 47.3, "Aprendiza Claire" } } },
    { 95986, "A", 36, 41, "El rey de las Llanuras Salvajes", "King of the Wild Plains", { alguna = { 95984 } }, { { "A", 59.5, 64, "Vigía Cornelius" }, { "C", 59.4, 53.9 }, { "T", 59.5, 64, "Vigía Cornelius" } } },
    { 96105, "H", 36, 41, "El rey de las Llanuras Salvajes", "King of the Wild Plains", { alguna = { 96104 } }, { { "A", 60.5, 47.9, "Neza Bloodsnout" }, { "C", 59.4, 53.9 }, { "T", 60.5, 47.9, "Neza Bloodsnout" } } },
    { 94556, "H", 36, 42, "La huida de Jom-jom", "Jom-jom's Escape", {}, { { "A", 73.4, 24.7, "Jom-jom" }, { "C", 64.6, 14.8 }, { "T", 64.5, 14.7, "Clugfist" } } },
    { 95120, "AH", 36, 42, "SE BUSCA: el viejo Rot-Chum", "WANTED: Old Rot-Chum", {}, { { "A", 78.5, 53.9, "¡SE BUSCA!" }, { "C", 77.2, 72.8 }, { "T", 79.5, 52.7, "Maestro de los muelles Silbazumbido" } } },
    { 95254, "AH", 36, 42, "SE BUSCA: Garratrampa", "WANTED: Trapclaw", {}, { { "A", 78.5, 53.9, "¡SE BUSCA!" }, { "C", 84.4, 51.2 }, { "T", 79, 54.2, "Fimbo Grasas" } } },
    { 95260, "AH", 38, 42, "Terror en las profundidades", "Terrors From the Deep", {}, { { "A", 72.3, 61.9, "Pellejo pintado" }, { "T", 80, 52.5, "Argo Silbasalobre" } } },
    { 95261, "AH", 38, 42, "De tripas corazón", "It Takes Guts", { alguna = { 95260 } }, { { "A", 80, 52.5, "Argo Silbasalobre" }, { "C", 62.1, 57.2 }, { "C", 73.3, 24.6 }, { "T", 80, 52.5, "Argo Silbasalobre" } } },
    { 95267, "AH", 38, 42, "La bestia asoma", "The Monster Surfaces", { alguna = { 95261 } }, { { "A", 80, 52.5, "Argo Silbasalobre" }, { "C", 74.4, 72.6 }, { "T", 80, 52.5, "Argo Silbasalobre" } } },
    { 95293, "AH", 38, 42, "El especial de la contrabandista", "Smuggler's Special", { alguna = { 95288 } }, { { "A", 77.1, 52.9, "Friz Chispachás" }, { "T", 91.3, 39.7, "Capitán Doblamoneda" } } },
    { 95294, "AH", 38, 42, "La negociación de la contrabandista", "Smuggler's Bargain", { alguna = { 95293 } }, { { "A", 91.2, 39.8, "Capitán Haynes" }, { "T", 77.1, 52.9, "Friz Chispachás" } } },
    { 95425, "H", 36, 42, "Un campeón indigno", "Unworthy Champion", { alguna = { 95420 } }, { { "A", 64.5, 14.7, "Clugfist" }, { "C", 73.9, 26.7 }, { "T", 64.5, 14.7, "Clugfist" } } },
    { 95792, "AH", 36, 42, "Limpieza a fondo", "Clear 'em Out", {}, { { "A", 30.2, 69.1, "Gelinda Cobrefulgor" }, { "C", 29, 74 }, { "C", 29, 72 }, { "T", 30.2, 69.1, "Gelinda Cobrefulgor" } } },
    { 95912, "A", 38, 42, "SE BUSCA: Maestro del acero Kaijo", "WANTED: Blademaster Kaijo", {}, { { "A", 65.9, 81.1, "Se busca" }, { "C", 56.6, 38.7 }, { "T", 66.2, 79.6, "Ember Filosusurro" } } },
    { 95934, "AH", 36, 42, "Prueba de beneficios", "Proof of Profit", {}, { { "A", 30.2, 69.1, "Gelinda Cobrefulgor" }, { "C", 30.1, 73.3 }, { "T", 30.2, 69.1, "Gelinda Cobrefulgor" } } },
    { 95991, "A", 38, 42, "SE BUSCA: Faucespectral", "WANTED: Ghostmaw", {}, { { "A", 65.6, 80.8, "¡SE BUSCA!" }, { "C", 59.2, 40.9 }, { "T", 63.5, 85.1, "Wheatley" } } },
    { 95992, "H", 38, 42, "SE BUSCA: Faucespectral", "WANTED: Ghostmaw", {}, { { "A", 59.5, 47, "¡SE BUSCA!" }, { "C", 59.2, 40.9 }, { "T", 58.1, 45.3, "Tan'jani" } } },
    { 96085, "A", 36, 42, "Contaminación en el curso alto", "Upstream Contamination", { alguna = { 96084 } }, { { "A", 61.8, 83.1, "Hermana Rowland" }, { "C", 57.8, 32.2 }, { "C", 59.4, 29.3 }, { "T", 61.8, 83.1, "Hermana Rowland" } } },
    { 94744, "H", 38, 43, "El guerrero descarriado", "The Wayward Warrior", { alguna = { 95428 } }, { { "A", 59.4, 45.6, "Krom'rosh" }, { "T", 33.5, 37.9, "Da'grosh" } } },
    { 95119, "AH", 38, 43, "Una competencia poco amistosa", "Unfriendly Competition", {}, { { "A", 79.5, 52.7, "Maestro de los muelles Silbazumbido" }, { "C", 85.2, 38.1 }, { "C", 85.6, 37.6 }, { "T", 79.5, 52.7, "Maestro de los muelles Silbazumbido" } } },
    { 95288, "AH", 38, 43, "El paraíso de los contrabandistas", "Smuggler's Paradise", { alguna = { 93976, 94928 } }, { { "A", 77.1, 52.9, "Friz Chispachás" }, { "C", 85.5, 37.2 }, { "T", 77.1, 52.9, "Friz Chispachás" } } },
    { 95432, "H", 36, 43, "¡Alzaos!", "Rise Up!", { alguna = { 95431 } }, { { "A", 27.3, 37, "Crag'rog" }, { "C", 26.5, 35.6 }, { "T", 27.3, 37, "Crag'rog" } } },
    { 95882, "H", 38, 43, "SE BUSCA: el jefe de exploradores Vargas", "WANTED: Scoutmaster Vargas", {}, { { "A", 59.6, 47, "Wanted" }, { "C", 75.5, 34.4 }, { "T", 60.5, 47.9, "Neza Bloodsnout" } } },
    { 96015, "A", 38, 43, "Un problema minero", "A Miner Problem", { alguna = { 94886 } }, { { "A", 30.7, 49.1, "Sargento Riftan" }, { "C", 26.5, 35.6 }, { "C", 25.8, 33.6 }, { "T", 30.7, 49.1, "Sargento Riftan" } } },
    { 96125, "A", 38, 43, "Un poquito de ayuda", "In Need of Relief", { todas = { 94924, 94925 } }, { { "A", 59.5, 64, "Vigía Cornelius" }, { "T", 68.5, 12.8, "Dunston Willis" } } },
    { 94745, "H", 38, 44, "Labrarse un camino", "Carving a Path", { alguna = { 94744 } }, { { "A", 33.5, 37.9, "Da'grosh" }, { "C", 28.1, 43.9 }, { "C", 28, 43.3 }, { "T", 33.5, 37.9, "Da'grosh" } } },
    { 94748, "H", 38, 44, "Rompe sus cadenas", "Break Their Chains", { alguna = { 94744 } }, { { "A", 33.5, 37.9, "Da'grosh" }, { "C", 25.7, 41.3 }, { "T", 33.5, 37.9, "Da'grosh" } } },
    { 94886, "A", 38, 44, "El frente occidental", "The Western Front", { alguna = { 94879 } }, { { "A", 66.7, 81, "Demar Brant" }, { "T", 30.7, 49.1, "Sargento Riftan" } } },
    { 94888, "A", 38, 44, "Ningún soldado atrás", "No Soldier Left Behind", { alguna = { 94886 } }, { { "A", 30.7, 49.1, "Sargento Riftan" }, { "C", 25.6, 42.3 }, { "T", 30.7, 49.1, "Sargento Riftan" } } },
    { 94889, "A", 38, 44, "Labrarse un camino", "Carving a Path", { alguna = { 94886 } }, { { "A", 30.7, 49.1, "Sargento Riftan" }, { "C", 28.1, 43.9 }, { "C", 28, 43.3 }, { "T", 30.7, 49.1, "Sargento Riftan" } } },
    { 94907, "A", 36, 44, "Un pequeño favor", "A Small Favor", { alguna = { 94881 } }, { { "A", 66.8, 81.1, "Ashe Salámbar" }, { "C", 26.6, 47.8 }, { "T", 66.8, 81.1, "Ashe Salámbar" } } },
    { 94927, "A", 38, 44, "Dunston se despide", "Dunston Checks Out", { alguna = { 96126 } }, { { "A", 68.5, 12.8, "Dunston Willis" }, { "C", 67, 29.7 }, { "T", 59.5, 64, "Vigía Cornelius" } } },
    { 95122, "AH", 38, 44, "Una expansión descontrolada", "Unchecked Expansion", { alguna = { 95119 } }, { { "A", 79.5, 52.7, "Maestro de los muelles Silbazumbido" }, { "C", 78.1, 33.9 }, { "T", 79.5, 52.7, "Maestro de los muelles Silbazumbido" } } },
    { 95123, "AH", 38, 44, "¡A volar, mequetrefes!", "A Blast Ye Scurvy Dogs!", { alguna = { 95119 } }, { { "A", 79.5, 52.7, "Maestro de los muelles Silbazumbido" }, { "C", 77.6, 33.7 }, { "T", 79.5, 52.7, "Maestro de los muelles Silbazumbido" } } },
    { 95165, "AH", 38, 44, "¡Adiós, tunantes!", "See Ya, Scallywags!", { alguna = { 95123 } }, { { "A", 79.5, 52.7, "Maestro de los muelles Silbazumbido" }, { "C", 88.3, 25.8 }, { "C", 90.6, 29.4 }, { "C", 90.9, 39.4 }, { "T", 79.5, 52.7, "Maestro de los muelles Silbazumbido" } } },
    { 96126, "A", 38, 44, "Prisionero de los ogros", "An Ogre's Captive", { alguna = { 96125 } }, { { "A", 68.5, 12.8, "Dunston Willis" }, { "C", 66.5, 17 }, { "T", 68.5, 12.8, "Dunston Willis" } } },
    { 94894, "A", 38, 45, "La amenaza Crepuscular", "The Twilight Threat", { alguna = { 94891 } }, { { "A", 66.7, 81, "Demar Brant" }, { "T", 1453, 80.2, 38.4, "Alto Señor Bolvar Fordragon" } } },
    { 95124, "AH", 38, 45, "El almirante Lamora", "Admiral Lamora", { alguna = { 95123 } }, { { "A", 79.5, 52.7, "Maestro de los muelles Silbazumbido" }, { "C", 90.6, 30.3 }, { "C", 90.5, 29.2 }, { "T", 79.5, 52.7, "Maestro de los muelles Silbazumbido" } } },
    { 95278, "H", 38, 45, "Ha llegado la hora, hermano...", "It Is Time, Brother...", { alguna = { 94768 } }, { { "A", 33.5, 37.9, "Da'grosh" }, { "T", 59.4, 45.6, "Krom'rosh" } } },
    { 94768, "H", 38, 46, "Traedme su cabeza", "Bring Me His Head", { todas = { 94745, 94748 } }, { { "A", 33.5, 37.9, "Da'grosh" }, { "C", 25.9, 44.2 }, { "T", 33.5, 37.9, "Da'grosh" } } },
    { 94890, "A", 38, 46, "Traedme su cabeza", "Bring Me His Head", { todas = { 94888, 94889 } }, { { "A", 30.7, 49.1, "Sargento Riftan" }, { "C", 25.9, 44.2 }, { "T", 30.7, 49.1, "Sargento Riftan" } } },
    { 94891, "A", 38, 46, "Noticias para Farholde", "News to Farholde", { alguna = { 94890 } }, { { "A", 30.7, 49.1, "Sargento Riftan" }, { "T", 66.8, 81.1, "Ashe Salámbar" } } },
    { 95433, "H", 36, 46, "Muerte al ejecutor", "Death to the Executioner", { alguna = { 95432 } }, { { "A", 27.3, 37, "Crag'rog" }, { "C", 29.9, 41.6 }, { "T", 64.5, 14.7, "Clugfist" } } },
  },
  [2482] = {
    { 90750, "A", 54, 55, "¿Más trabajo?", "More Work?", { alguna = { 92449, 95026 } }, { { "A", 15.7, 54.7, "Sefira Everbright" }, { "C", 15.4, 52 }, { "T", 15.6, 52.1, "Daythor Brellan" } } },
    { 91754, "AH", 54, 56, "Échale un poco de tierra", "Rub Some Dirt In It", {}, { { "A", 54, 84.4, "Hyacinth" }, { "C", 60.5, 82.7 }, { "T", 54, 84.4, "Hyacinth" } } },
    { 91755, "AH", 54, 56, "De hojas a ligaduras", "Leaves to Ligatures", {}, { { "A", 54, 84.4, "Hyacinth" }, { "C", 64.6, 70.8 }, { "T", 54, 84.4, "Hyacinth" } } },
    { 91770, "AH", 54, 56, "Mordisco de corteza", "Bark Bite", { todas = { 91754, 91755 } }, { { "A", 54, 84.4, "Hyacinth" }, { "C", 53.3, 84.3 }, { "T", 53.3, 84.3, "Fraxinus" } } },
    { 92008, "AH", 54, 56, "Piezas de primera", "Premiere Parts", {}, { { "A", 60.1, 61.2, "Kaylaena Springwhisper" }, { "T", 1452, 61.3, 36.9, "Nami" } } },
    { 92015, "A", 54, 56, "Mofetas disuasorias", "Area Denial Skunks", {}, { { "A", 43.9, 37.8, "Johun \"Punchy\" Dillas" }, { "C", 41.7, 36.3 }, { "T", 43.9, 37.8, "Johun \"Punchy\" Dillas" } } },
    { 92064, "A", 54, 56, "Fuera del árbol", "Tree Free", { alguna = { 92702 } }, { { "A", 25.3, 75.9, "Fenwick Togglespring" }, { "C", 25.3, 76.3 }, { "T", 25.3, 75.9, "Fenwick Togglespring" } } },
    { 92594, "AH", 54, 56, "Leña, más o menos", "Kindling, Kinda", {}, { { "A", 60.1, 61.2, "Kaylaena Springwhisper" }, { "C", 64.6, 70.8 }, { "T", 60.1, 61.2, "Kaylaena Springwhisper" } } },
    { 92702, "A", 54, 56, "Irse por las ramas", "Branch Out", {}, { { "A", 25.3, 75.9, "Fenwick Togglespring" }, { "C", 24.5, 77.5 }, { "T", 25.3, 75.9, "Fenwick Togglespring" } } },
    { 92959, "AH", 55, 56, "Los ancestros moribundos", "The Dying Ancients", { alguna = { 91770 } }, { { "A", 53.3, 84.3, "Fraxinus" }, { "C", 61.9, 74.9 }, { "T", 53.3, 84.3, "Fraxinus" } } },
    { 93759, "AH", 54, 56, "La generosidad de la naturaleza", "The Bounty of Nature", { todas = { 94479, 95568, 95569 } }, { { "A", 73.3, 81.9, "Ketharas" }, { "C", 33.4, 45.8 }, { "C", 71.6, 73.9 }, { "T", 73.3, 81.9, "Ketharas" } } },
    { 94479, "AH", 54, 56, "La basura de unos", "One Person's Trash", {}, { { "A", 19.4, 62.7, "Loose Cog" }, { "T", 73.3, 81.9, "Ketharas" } } },
    { 95218, "A", 54, 56, "Más de lo mismo", "More of the Same", { alguna = { 90750 } }, { { "A", 15.6, 52.1, "Daythor Brellan" }, { "T", 15.7, 54.7, "Sefira Everbright" } } },
    { 95568, "AH", 54, 56, "Semillas para una nueva estación", "Seeds for a New Season", {}, { { "A", 73.3, 81.9, "Ketharas" }, { "C", 79.7, 72.9 }, { "T", 73.3, 81.9, "Ketharas" } } },
    { 95569, "AH", 54, 56, "Esperanza para los polluelos", "Hope for Hatchlings", {}, { { "A", 73.3, 81.9, "Ketharas" }, { "C", 76.8, 73.8 }, { "T", 73.3, 81.9, "Ketharas" } } },
    { 95611, "AH", 54, 56, "Ritos de respeto", "Rites of Respect", { alguna = { 93759 } }, { { "A", 73.3, 81.9, "Ketharas" }, { "C", 66.6, 84.1 }, { "T", 73.3, 81.9, "Ketharas" } } },
    { 95766, "AH", 54, 56, "Un amigo con plumas", "Fine Feathered Friend", { alguna = { 91770 } }, { { "A", 53.3, 84.3, "Fraxinus" }, { "T", 48.3, 85.7, "Curious Crow" } } },
    { 96674, "A", 54, 56, "Las ovejas descarriadas", "Ewe Wandered Off", {}, { { "A", 15.9, 52.7, "Mirt" }, { "C", 11.3, 51.2 }, { "T", 15.9, 52.7, "Mirt" } } },
    { 96796, "AH", 54, 56, "Taller del bosque", "Woods Workshop", { alguna = { 94479 } }, { { "A", 73.3, 81.9, "Ketharas" }, { "T", 60.1, 61.2, "Kaylaena Springwhisper" } } },
    { 96833, "A", 54, 56, "Fauces de veneno", "Venom Maws", { excluye = { 96830 } }, { { "A", 79.8, 70.7, "Quintus Wainworth" }, { "T", 73.3, 81.9, "Ketharas" } } },
    { 91697, "AH", 54, 57, "Conoce a los ancianos", "Meet the Elders", { alguna = { 93831 } }, { { "A", 21.1, 80.2, "Osi Mistpaw" }, { "C", 21.8, 79.4 }, { "C", 21.8, 79 }, { "T", 21.8, 79, "Elder Mistpaw" } } },
    { 91923, "AH", 54, 57, "Celastrus el Amargo", "Celastrus the Bitter", {}, { { "A", 54.8, 84.6, "Thylaen" }, { "C", 64.5, 73.8 }, { "T", 54.8, 84.6, "Thylaen" } } },
    { 92014, "A", 54, 57, "La guarida del zorro", "Fox Hole", { alguna = { 92015 } }, { { "A", 43.9, 37.8, "Johun \"Punchy\" Dillas" }, { "C", 42.6, 34.5 }, { "T", 43.9, 37.8, "Johun \"Punchy\" Dillas" } } },
    { 92111, "AH", 54, 57, "De amigo y pelaje", "Of Friend and Fur", { alguna = { 93952 } }, { { "A", 20.6, 71.7, "Brerufa" }, { "T", 21.1, 80.2, "Osi Mistpaw" } } },
    { 92609, "H", 54, 57, "Plumas al vuelo", "Feathers in Flight", { excluye = { 95027 } }, { { "A", 13.8, 54.8, "Zet'gan" }, { "C", 32.1, 77.1 }, { "T", 13.8, 54.8, "Zet'gan" } } },
    { 93615, "AH", 54, 57, "Crías y gatos", "Kits and Cats", {}, { { "A", 31.3, 50.3, "Shalla'kal" }, { "C", 38.5, 47.3 }, { "C", 26.5, 61.7 }, { "C", 41.1, 36 }, { "T", 31.3, 50.3, "Shalla'kal" } } },
    { 93825, "AH", 54, 57, "Bendiciones de corteza", "Barkbound Blessings", { alguna = { 91697 } }, { { "A", 20.8, 79.8, "Suma Mossmane" }, { "C", 30.8, 79 }, { "T", 20.8, 79.8, "Suma Mossmane" } } },
    { 93826, "AH", 54, 57, "Terror para los Muertobosque", "Deal Dread to Deadwood", { alguna = { 91697 } }, { { "A", 21.8, 79, "Elder Mistpaw" }, { "C", 35, 70.9 }, { "T", 21.8, 79.4, "Elder Pinespeaker" } } },
    { 93831, "AH", 54, 57, "Mermelada de Zarpadulce", "Sweetpaw Jam", { alguna = { 92111 } }, { { "A", 21.1, 80.2, "Osi Mistpaw" }, { "C", 30.6, 79.1 }, { "T", 21.1, 80.2, "Osi Mistpaw" } } },
    { 93833, "AH", 54, 57, "Sabiduría malvada", "Wicked Wisdom", {}, { { "A", 21.8, 79.4, "Elder Pinespeaker" }, { "C", 32.1, 77.1 }, { "T", 21.8, 79.4, "Elder Pinespeaker" } } },
    { 93834, "AH", 54, 57, "Escarabajos de la madriguera", "Burrow Beetles", {}, { { "A", 21.1, 78.5, "Dala Fairmaw" }, { "C", 20.3, 78.4 }, { "T", 21.1, 78.5, "Dala Fairmaw" } } },
    { 93952, "AH", 54, 57, "Equilibrio mediante la fuerza", "Balance Through Strength", {}, { { "A", 20.6, 71.7, "Brerufa" }, { "C", 35, 70.9 }, { "T", 20.6, 71.7, "Brerufa" } } },
    { 95027, "A", 54, 57, "Plumas al vuelo", "Feathers in Flight", { excluye = { 92609 } }, { { "A", 15.6, 50, "Hnaz Blunderflame" }, { "C", 32.1, 77.1 }, { "T", 15.6, 50, "Hnaz Blunderflame" } } },
    { 95317, "AH", 54, 57, "Notas, notas y más notas", "Notation, Notation, Notation", {}, { { "A", 48.3, 85.7, "Curious Crow" }, { "C", 47.3, 71.5 }, { "T", 48.3, 85.7, "Curious Crow" } } },
    { 95318, "AH", 54, 57, "El sabor de la ceniza", "Taste of Ash", { alguna = { 95320 } }, { { "A", 48.6, 73.5, "Felflick" }, { "C", 47.3, 71.5 }, { "T", 48.6, 73.5, "Felflick" } } },
    { 95319, "AH", 54, 57, "Colección cristalina", "Crystalline Collection", { alguna = { 95318 } }, { { "A", 48.6, 73.5, "Felflick" }, { "C", 43.9, 76.4 }, { "C", 48, 82.6 }, { "T", 48.6, 73.5, "Felflick" } } },
    { 95320, "AH", 54, 57, "Una pregunta curiosa", "A Curious Question", {}, { { "A", 48.3, 85.7, "Curious Crow" }, { "T", 48.6, 73.5, "Felflick" } } },
    { 95380, "AH", 54, 57, "Una fuente prolífica", "A Prolific Source", { alguna = { 95317 } }, { { "A", 48.3, 85.7, "Curious Crow" }, { "C", 46.6, 78.9 }, { "T", 48.3, 85.7, "Curious Crow" } } },
    { 96262, "AH", 54, 57, "Piñas espinosas", "Prickly Pinecones", { alguna = { 95317 } }, { { "A", 48.3, 85.7, "Curious Crow" }, { "C", 47.9, 87.8 }, { "T", 48.3, 85.7, "Curious Crow" } } },
    { 96559, "A", 54, 57, "Suministros lanzados", "Supply Drop", { alguna = { 92064 } }, { { "A", 25.3, 75.9, "Fenwick Togglespring" }, { "T", 25.5, 74.6, "Personal Survival Pack" } } },
    { 96616, "H", 54, 57, "Hierbas para los heridos y cansados", "Herbs for the Bruised and Weary", {}, { { "A", 12.9, 52.9, "Ortak Lomgok" }, { "C", 34.2, 44.2 }, { "T", 12.9, 52.9, "Ortak Lomgok" } } },
    { 96622, "H", 54, 57, "Un descanso sin dolor", "A Rest Without Pain", { alguna = { 96616 } }, { { "A", 12.9, 52.9, "Ortak Lomgok" }, { "C", 12.9, 53.7 }, { "C", 11.9, 48.6 }, { "T", 12.9, 52.9, "Ortak Lomgok" } } },
    { 96830, "H", 54, 57, "Guiado por la Vista lejana", "Farsight Guided", { excluye = { 96833 } }, { { "A", 79.9, 70.7, "Thark Gorax" }, { "T", 12.9, 52.9, "Ortak Lomgok" } } },
    { 96979, "AH", 54, 57, "Refresco sagrado", "Sacred Refreshment", {}, { { "A", 32.9, 54.4, "Galvinquam Leafsyre" }, { "C", 41.5, 45 }, { "T", 32.9, 54.4, "Galvinquam Leafsyre" } } },
    { 96992, "A", 54, 57, "Reabastecimiento", "Resupply", { alguna = { 92014 } }, { { "A", 43.9, 37.8, "Johun \"Punchy\" Dillas" }, { "C", 31.4, 44.2 }, { "T", 43.9, 37.8, "Johun \"Punchy\" Dillas" } } },
    { 90702, "A", 54, 58, "Tumba perturbada", "Disturbed Grave", {}, { { "A", 22.5, 48.6, "Unmarked Grave" }, { "C", 23.6, 54.5 }, { "T", 15.7, 54.7, "Sefira Everbright" } } },
    { 90865, "AH", 54, 58, "Ojos de los vigías", "Eyes of the Watchers", {}, { { "A", 18.8, 62, "Eluneth" }, { "C", 25.2, 52.9 }, { "T", 18.8, 62, "Eluneth" } } },
    { 91696, "AH", 54, 58, "Temporada abierta", "Open Season", { alguna = { 91698 } }, { { "A", 31.5, 58.6, "Barkskin Matriarch" }, { "T", 20.6, 71.7, "Brerufa" } } },
    { 91698, "AH", 54, 58, "Fuga de Pellejocorteza", "Barkskin Breakout", {}, { { "A", 31.5, 58.6, "Barkskin Matriarch" }, { "C", 27.9, 59 }, { "T", 31.5, 58.6, "Barkskin Matriarch" } } },
    { 92100, "AH", 54, 58, "En cualquier parte menos aquí", "Anywhere But Here", {}, { { "A", 20.4, 59.3, "Veteran of the Third War" }, { "T", 8.7, 46.5, "Embroidered Scabbard" } } },
    { 92147, "AH", 55, 58, "La ayudante de Plumalta", "Highfeather Helper", {}, { { "A", 54.5, 63.9, "Phoebe Highfeather" }, { "C", 50.1, 59.5 }, { "T", 54.5, 63.9, "Phoebe Highfeather" } } },
    { 92449, "A", 54, 58, "Se acabó la plaga", "Blight No More", { excluye = { 95026 } }, { { "A", 15.7, 54.7, "Sefira Everbright" }, { "C", 23.3, 55.5 }, { "C", 23, 54.9 }, { "T", 15.7, 54.7, "Sefira Everbright" } } },
    { 92612, "AH", 54, 58, "Ayuda de Claro de la Luna", "Aid from Moonglade", { alguna = { 96131 } }, { { "A", 73.3, 81.9, "Ketharas" }, { "T", 1450, 56.2, 30.6, "Dendrite Rafagaestelar" } } },
    { 93197, "AH", 56, 58, "Arreglar las comunicaciones", "Mending Communications", {}, { { "A", 70.9, 51.5, "Sebelia" }, { "T", 1452, 61.4, 38.8, "Tabernera Vizzie" } } },
    { 93827, "AH", 54, 58, "Guardas barridas por el viento", "Windswept Wards", { alguna = { 91697 } }, { { "A", 18.5, 78.6, "Thobon Sapclaw" }, { "C", 51.1, 58.2 }, { "T", 18.5, 78.6, "Thobon Sapclaw" } } },
    { 93832, "AH", 54, 58, "Destroza a los vigías de piedra", "Shatter the Stonewatchers", {}, { { "A", 21.8, 79, "Elder Mistpaw" }, { "C", 25.2, 52.9 }, { "T", 21.8, 79, "Elder Mistpaw" } } },
    { 94832, "A", 54, 58, "El anillo de Belle", "Belle's Ring", { alguna = { 95218 } }, { { "A", 15.7, 54.7, "Sefira Everbright" }, { "T", 15.6, 52.1, "Daythor Brellan" } } },
    { 95026, "H", 54, 58, "Se acabó la plaga", "Blight No More", { excluye = { 92449 } }, { { "A", 13.8, 54.8, "Zet'gan" }, { "C", 23.3, 55.5 }, { "C", 23, 54.9 }, { "T", 13.8, 54.8, "Zet'gan" } } },
    { 95107, "AH", 54, 58, "Caída de Rugidoprofundo", "Deeproar Down", {}, { { "A", 21.8, 79, "Elder Mistpaw" }, { "C", 26.1, 59.8 }, { "T", 21.8, 79.4, "Elder Pinespeaker" } } },
    { 95108, "AH", 54, 58, "Mezcla mística", "Mystic Mix", {}, { { "A", 21.8, 79.4, "Elder Pinespeaker" }, { "T", 21.8, 79, "Elder Mistpaw" } } },
    { 95378, "AH", 54, 58, "La cabeza de la hidra", "The Hydra's Head", { alguna = { 95319 } }, { { "A", 48.6, 73.5, "Felflick" }, { "C", 44.8, 69.9 }, { "C", 43.1, 71.6 }, { "C", 41.2, 73.9 }, { "T", 48.6, 73.5, "Felflick" } } },
    { 95379, "AH", 54, 58, "Una venganza tan dulce", "A Revenge So Sweet", { alguna = { 95319 } }, { { "A", 48.6, 73.5, "Felflick" }, { "C", 47.4, 68.5 }, { "T", 48.6, 73.5, "Felflick" } } },
    { 96077, "A", 54, 58, "El anillo de Belle", "Belle's Ring", { alguna = { 94832 } }, { { "A", 15.6, 52.1, "Daythor Brellan" }, { "T", 1429, 43.4, 65.5, "Michelle Belle" } } },
    { 96131, "AH", 54, 58, "Un viejo amigo", "An Oldstone But An Old Friend", { alguna = { 96321 } }, { { "A", 48.3, 85.7, "Curious Crow" }, { "T", 73.3, 81.9, "Ketharas" } } },
    { 96145, "AH", 55, 58, "Más allá del ala y la garra", "Past Wing and Claw", {}, { { "A", 42.1, 52.1, "Lisbael Highfeather" }, { "T", 54.5, 63.9, "Phoebe Highfeather" } } },
    { 96252, "AH", 55, 58, "Tesoros deslustrados", "Tarnished Treasures", {}, { { "A", 54.5, 63.9, "Phoebe Highfeather" }, { "C", 47.7, 59.4 }, { "T", 54.5, 63.9, "Phoebe Highfeather" } } },
    { 96255, "AH", 54, 58, "Médula amalgamada", "Amalgamated Marrow", { alguna = { 96435 } }, { { "A", 40.8, 80.2, "Bone Pile" }, { "C", 40, 80 }, { "T", 48.6, 73.5, "Felflick" } } },
    { 96296, "AH", 55, 58, "Corrupción fétida", "Fetid Corruption", {}, { { "A", 48.5, 56.3, "Corrupted Growth" }, { "C", 48.5, 56.3 }, { "T", 54.5, 63.9, "Phoebe Highfeather" } } },
    { 96321, "AH", 54, 58, "El dios moribundo", "The Dying God", {}, { { "A", 36.7, 78.3, "Velician" }, { "T", 48.3, 85.7, "Curious Crow" } } },
    { 96322, "AH", 54, 58, "Una venganza ahora amarga", "A Revenge Now Bitter", { todas = { 96255, 95379 } }, { { "A", 48.6, 73.5, "Felflick" }, { "C", 48.6, 73.5 }, { "T", 48.3, 85.7, "Curious Crow" } } },
    { 96435, "AH", 54, 58, "Un final adecuado", "A Fitting End", { alguna = { 95378 } }, { { "A", 48.6, 73.5, "Felflick" }, { "C", 40.8, 80.2 }, { "T", 40.8, 80.2, "Bone Pile" } } },
    { 96550, "AH", 54, 58, "Recuerdo de la batalla", "Battle Recall", { alguna = { 92100 } }, { { "A", 8.7, 46.5, "Embroidered Scabbard" }, { "C", 9.1, 46.7 }, { "T", 8.8, 46.5, "Veteran of the Third War" } } },
    { 96998, "H", 54, 58, "Colores tribales", "Tribal Colors", {}, { { "A", 61.6, 41.5, "Troll Remains" }, { "T", 13.8, 54.8, "Zet'gan" } } },
    { 96999, "H", 54, 58, "Devolver la envoltura", "Wrap Return", { alguna = { 96998 } }, { { "A", 13.8, 54.8, "Zet'gan" }, { "T", 1411, 56.4, 73.8, "Tai'tasi" } } },
    { 91688, "A", 54, 59, "A la Cima de la Eternidad", "To the Summit of Eternity", { todas = { 92449, 92591 }, excluye = { 95248 } }, { { "A", 15.7, 54.7, "Sefira Everbright" }, { "T", 69, 50, "Thisalee Crow" } } },
    { 91794, "H", 54, 59, "Banderas de nuestros antepasados", "Flags of Our Forebears", {}, { { "A", 13.8, 53.1, "Kal'tinzan" }, { "C", 49.7, 37.1 }, { "C", 52.3, 34.2 }, { "T", 13.8, 53.1, "Kal'tinzan" } } },
    { 91883, "AH", 55, 59, "La lanza del señor del cielo", "Spear of the Skylord", {}, { { "A", 54.3, 64, "Skylord Omnuron" }, { "C", 51.7, 58.4 }, { "T", 54.3, 64, "Skylord Omnuron" } } },
    { 92017, "AH", 56, 59, "Vientos purificadores", "Cleansing Winds", {}, { { "A", 68.3, 46.7, "Marn Euhorn" }, { "C", 76, 42.4 }, { "C", 72.9, 37.1 }, { "T", 68.3, 46.7, "Marn Euhorn" } } },
    { 92591, "A", 57, 59, "Muerte definitiva", "Final Death", {}, { { "A", 15.7, 54.7, "Sefira Everbright" }, { "C", 24.3, 54.7 }, { "T", 15.7, 54.7, "Sefira Everbright" } } },
    { 92592, "H", 57, 59, "Muerte definitiva", "Final Death", {}, { { "A", 13.8, 54.8, "Zet'gan" }, { "C", 24.3, 54.7 }, { "T", 13.8, 54.8, "Zet'gan" } } },
    { 92593, "A", 54, 59, "Avalancha de corrupción", "Avalanche of Corruption", { alguna = { 96992 } }, { { "A", 43.9, 37.8, "Johun \"Punchy\" Dillas" }, { "C", 53.7, 33.5 }, { "T", 43.9, 37.8, "Johun \"Punchy\" Dillas" } } },
    { 92960, "AH", 54, 59, "Esencia efímera extraída", "Siphoned Ephemeral Essence", {}, { { "A", 43.8, 32.2, "Elaena Moonwhisper" }, { "C", 59, 36.6 }, { "T", 43.8, 32.2, "Elaena Moonwhisper" } } },
    { 95793, "AH", 54, 59, "Frenar la marea demoníaca", "Stemming the Demon Tide", {}, { { "A", 43.7, 31.9, "Witherbeard" }, { "C", 52.9, 34.2 }, { "T", 43.7, 31.9, "Witherbeard" } } },
    { 96025, "AH", 54, 59, "A vuelo de cuervo", "As the Crow Flies", { alguna = { 96003 } }, { { "A", 43.8, 32.2, "Elaena Moonwhisper" }, { "T", 69, 50, "Thisalee Crow" } } },
    { 96494, "A", 54, 59, "Tormenta creciente", "Gathering Storm", { alguna = { 92593 } }, { { "A", 43.9, 37.8, "Johun \"Punchy\" Dillas" }, { "C", 84, 33.5 }, { "T", 43.9, 37.8, "Johun \"Punchy\" Dillas" } } },
    { 96529, "A", 54, 59, "Un trato con Shaw", "A Shaw Deal", { alguna = { 96494 } }, { { "A", 43.9, 37.8, "Johun \"Punchy\" Dillas" }, { "T", 1453, 78.3, 70.7, "Maestro Mathias Shaw" } } },
    { 96991, "AH", 56, 59, "Ayuda en el camino", "Trail Assist", { alguna = { 96979 } }, { { "A", 32.9, 54.4, "Galvinquam Leafsyre" }, { "T", 68.3, 46.7, "Marn Euhorn" } } },
    { 97009, "AH", 56, 59, "La desdicha de Maerion", "Maerion's Misery", {}, { { "A", 63.3, 25.8, "Maerion Thaelemaches" }, { "C", 59, 36.6 }, { "T", 63.3, 25.8, "Maerion Thaelemaches" } } },
    { 97010, "AH", 56, 59, "Venganza ciega", "Blind Vengeance", { alguna = { 97009 } }, { { "A", 63.3, 25.8, "Maerion Thaelemaches" }, { "C", 53.3, 33.4 }, { "T", 63.3, 25.8, "Maerion Thaelemaches" } } },
    { 92016, "AH", 56, 60, "Trabajo de raíz", "Rootwork", { alguna = { 92017 } }, { { "A", 68.3, 46.7, "Marn Euhorn" }, { "C", 74.1, 36.3 }, { "T", 68.3, 46.7, "Marn Euhorn" } } },
    { 92446, "H", 54, 60, "Rascacabezas", "Head Scratcher", { alguna = { 92609 } }, { { "A", 13.8, 54.8, "Zet'gan" }, { "C", 35.3, 71.2 }, { "T", 13.8, 54.8, "Zet'gan" } } },
    { 92533, "AH", 56, 60, "Herramientas retorcidas", "Twisted Tools", {}, { { "A", 68.9, 47.3, "Toron Rockhoof" }, { "C", 75.9, 31.3 }, { "C", 72.7, 29.7 }, { "T", 68.9, 47.3, "Toron Rockhoof" } } },
    { 93407, "AH", 57, 60, "Una espina en la zarpa", "A Thorn in the Paw", {}, { { "A", 68.8, 50.6, "Tiala Whitemane" }, { "C", 74.1, 39.5 }, { "T", 68.8, 50.6, "Tiala Whitemane" } } },
    { 93422, "AH", 54, 60, "Apagón Espina Negra", "Blackthorne Blackout", {}, { { "A", 70.7, 51.2, "Rhylin Stonethorn" }, { "C", 76.7, 32.3 }, { "T", 70.7, 51.2, "Rhylin Stonethorn" } } },
    { 93584, "AH", 56, 60, "El fin del culto", "Cult Closure", {}, { { "A", 69, 50, "Thisalee Crow" }, { "C", 74.5, 33.6 }, { "T", 69, 50, "Thisalee Crow" } } },
    { 96003, "AH", 54, 60, "Reducir a los malévolos", "Drawing Down the Malevolent", { alguna = { 92960 } }, { { "A", 43.8, 32.2, "Elaena Moonwhisper" }, { "C", 58.1, 32.4 }, { "C", 49.4, 39 }, { "T", 43.8, 32.2, "Elaena Moonwhisper" } } },
    { 96302, "AH", 56, 60, "Absolución de Archimonde", "Arch Absolution", { alguna = { 92017 } }, { { "A", 68.3, 46.7, "Marn Euhorn" }, { "C", 70.6, 40.4 }, { "T", 68.3, 46.7, "Marn Euhorn" } } },
    { 96303, "AH", 54, 60, "Niebla de recuerdos", "Memory Mist", { alguna = { 93584 } }, { { "A", 69, 50, "Thisalee Crow" }, { "C", 73.1, 32 }, { "T", 69, 50, "Thisalee Crow" } } },
  },
}
local ZONA = {
  [2548] = "Clarofluvial", [2482] = "Monte Hyjal", [1411] = "Durotar", [1424] = "Laderas de Trabalomas", [1429] = "Bosque de Elwynn",
  [1433] = "Montañas Crestagrana", [1434] = "Vega de Tuercespina", [1441] = "Las Mil Agujas", [1444] = "Feralas", [1446] = "Tanaris",
  [1450] = "Claro de la Luna", [1452] = "Cuna del Invierno", [1453] = "Ciudad de Ventormenta",
}
local ACCION = { A = "Recoger", C = "Objetivo", T = "Entregar" }

-- Hyjal: la garganta de acceso está llena de élites de 59-60. No se propone el viaje antes de este nivel.
GL.nivelViajeZona = { [2482] = 57 }
-- Cómo se llega, cuando la guía propone el viaje: { español, inglés }.
GL.accesoZona = {
  [2548] = {
    A = { "Desde Villa del Lago (Montañas Crestagrana) sigue el camino del norte y toma el ramal de la derecha en el cruce; el vuelo está en Farholde Keep, al sur.",
      "From Lakeshire (Redridge Mountains) take the north road and the right fork at the signpost; the flight master is in Farholde Keep, to the south." },
    H = { "Desde Puerto Bonvapor (Tanaris) coge el barco a Puerto Polvofusil y sigue el camino hasta Rog'mar, donde está el vuelo.",
      "From Steamwheedle Port (Tanaris) take the boat to Powderfuse Port and follow the road to Rog'mar, where the flight master is." },
  },
  [2482] = {
    A = { "Desde Vista Eterna (Cuna del Invierno) ve al sur por la garganta de los demonios: evita a los élites. Al salir, activa el vuelo de Bluebell.",
      "From Everlook (Winterspring) go south through Darkwhisper Gorge and avoid the elite demons. When you come out, learn Bluebell's flight path." },
  },
}
GL.accesoZona[2482].H = GL.accesoZona[2482].A

-- Datos comunes a las dos facciones: requisitos, nombres y nivel mínimo.
for _, filas in pairs(DATOS) do
  for _, f in ipairs(filas) do
    local q, r = f[1], f[7]
    r[1], r[2] = f[3], f[4]
    GL.requisitosRuta[q] = GL.requisitosRuta[q] or r
    if GL.minimoOpcional then GL.minimoOpcional[q] = GL.minimoOpcional[q] or f[3] end
    if GL.nombresRuta then GL.nombresRuta[q] = GL.nombresRuta[q] or { f[5], f[6] } end
    if GL.misionesIngles then GL.misionesIngles[q] = GL.misionesIngles[q] or f[6] end
  end
end

local function Paso(mapa, f)
  local wp = {}
  for i, d in ipairs(f[8]) do
    local k = type(d[4]) == "number" and 1 or 0
    local m = k == 1 and d[2] or mapa
    wp[i] = { m = m, z = ZONA[m], x = d[2 + k], y = d[3 + k], q = f[1], a = d[1],
      n = ACCION[d[1]] .. ": " .. f[5] .. (d[4 + k] and " (" .. d[4 + k] .. ")" or "") }
  end
  return { wp = wp, extra = true, nivel = f[4], resumenDestinos = true }
end
-- Añade los pasos de la facción a la sección de su nivel; nunca a la última, que termina en la meta 60.
function GL.AnadirZonasNuevas(secciones, faccion)
  local lado = faccion == "Horde" and "H" or "A"
  local ultima = #secciones - 1
  for _, mapa in ipairs({ 2548, 2482 }) do
    for _, f in ipairs(DATOS[mapa]) do
      if f[2]:find(lado, 1, true) then
        local s = ultima
        while s > 1 and secciones[s].min > f[4] do s = s - 1 end
        table.insert(secciones[s].pasos, Paso(mapa, f))
      end
    end
  end
end
