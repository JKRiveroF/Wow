local _, GL = ...
if type(GL) ~= "table" or not GL.AnadirIngles then return end
GL.AnadirIngles({
["Piedra de pulir basta"]="Rough Grinding Stone",
["Zafiro azul"]="Blue Sapphire",
-- Integración 3: recetas nuevas de P-R58.3 (hechizos 7817 y 3117), nombre inglés igual en LibForeverProfessions y en ProfessionDB (Forever, enUS).
["Botas de bronce férreas"]="Rough Bronze Boots",
["Piedrafuerte pesada"]="Heavy Weightstone",
["Tienes los materiales cuantificados necesarios para la fabricación estimada."]="You have the quantified materials needed for the estimated crafting.",
["Aprendiz: nivel 5; Oficial: habilidad 50 y nivel 10; Experto: habilidad 125 y nivel 20; Artesano: habilidad 200 y nivel 35. Aprende el rango siguiente antes de alcanzar su límite."]="Apprentice: level 5; Journeyman: skill 50 and level 10; Expert: skill 125 and level 20; Artisan: skill 200 and level 35. Train the next rank before reaching your cap.",
["Horda: Roxxik, Orgrimmar (76.2, 25.2), para Experto."]="Horde: Roxxik, Orgrimmar (76.2, 25.2), for Expert.",
["Alianza: Springspindle Fizzlegear, Forjaz (68.5, 43.5), para Experto."]="Alliance: Springspindle Fizzlegear, Ironforge (68.5, 43.5), for Expert.",
["Artesano: Buzzek Bracketswing, Gadgetzan, Tanaris (52.3, 27.7), ambas facciones. Alternativa: Kaylaena Springwhisper, Monte Hyjal (60.2, 61.4), si tienes acceso. Disponibilidad por confirmar en el cliente."]="Artisan: Buzzek Bracketswing, Gadgetzan, Tanaris (52.3, 27.7), both factions. Alternative: Kaylaena Springwhisper, Mount Hyjal (60.2, 61.4), if accessible. Availability remains to be confirmed in the client.",
["Pólvora basta"]="Rough Blasting Powder",
["Bomba de cobre basta"]="Rough Copper Bomb",
["Fabrica 60 pólvoras bastas y 30 puñados de tornillos aunque alcances antes el objetivo de habilidad. Reserva los componentes para las bombas; las cantidades de subida son estimadas."]="Craft 60 Rough Blasting Powder and 30 Handful of Copper Bolts even if you reach the skill target early. Save the components for bombs; leveling quantities are estimates.",
["Sin arcanita ni Pexmit"]="No Arcanite or Pexmit",
["Almófar + sin arcanita"]="Mithril Coif + no Arcanite",
["Botas de placas benditas"]="Blessed Plate Boots",
["Cinturón de placas benditas"]="Blessed Plate Belt",
["Peto de placas benditas"]="Blessed Plate Chest",
["Diseño 251439: botín de vigía Hierro Negro, Garganta de Fuego; ligado al recoger. Aprendizaje 240; amarillo/verde/gris: 260/270/280. Cantidad estimada."]="Plans 251439: Dark Iron Lookout drop, Searing Gorge; bind on pickup. Learn at 240; yellow/green/grey: 260/270/280. Estimated quantity.",
["Diseño 251444: botín de murciélago de peste, Tierras de la Peste del Este; ligado al recoger. Aprendizaje 270; amarillo/verde/gris: 290/300/310."]="Plans 251444: Plaguebat drop, Eastern Plaguelands; bind on pickup. Learn at 270; yellow/green/grey: 290/300/310.",
["Diseño 251446: botín de Monte Hyjal; ligado al recoger. Aprendizaje 280; amarillo/verde/gris: 300/310/320. Comprueba acceso antes de elegir el plan."]="Plans 251446: Mount Hyjal drop; bind on pickup. Learn at 280; yellow/green/grey: 300/310/320. Verify access before choosing this plan.",

["Vendedor: Dalria (fórmula 11039). Forever: aprendizaje 110; amarillo/verde/gris: 135/155/175. Cantidad estimada."]="Vendor: Dalria (formula 11039). Forever: learn at 110; yellow/green/grey: 135/155/175. Estimated quantity.",
["Vendedor: Kulwia, Sierra Espolón (fórmula 11039). Forever: aprendizaje 110; amarillo/verde/gris: 135/155/175. Cantidad estimada."]="Vendor: Kulwia, Stonetalon Mountains (formula 11039). Forever: learn at 110; yellow/green/grey: 135/155/175. Estimated quantity.",
["Vendedor: Dalria (fórmula 11101). Forever: aprendizaje 140; amarillo/verde/gris: 165/185/205. Cantidad estimada."]="Vendor: Dalria (formula 11101). Forever: learn at 140; yellow/green/grey: 165/185/205. Estimated quantity.",
["Vendedor: Kulwia, Sierra Espolón (fórmula 11101). Forever: aprendizaje 140; amarillo/verde/gris: 165/185/205. Cantidad estimada."]="Vendor: Kulwia, Stonetalon Mountains (formula 11101). Forever: learn at 140; yellow/green/grey: 165/185/205. Estimated quantity.",
["Conocido; consigue motas de magia. Forever: aprendizaje 1; amarillo/verde/gris: 20/22/25."]="Known; obtain Motes of Magic. Forever: learn at 1; yellow/green/grey: 20/22/25.",

["Conocido al aprender Encantamiento. Forever: aprendizaje 1; amarillo/verde/gris: 5/7/10."]="Known when learning Enchanting. Forever: learn at 1; yellow/green/grey: 5/7/10.",
["Instructor. Forever: aprendizaje 40; amarillo/verde/gris: 90/110/130."]="Trainer. Forever: learn at 40; yellow/green/grey: 90/110/130.",
["Instructor. Forever: aprendizaje 50; amarillo/verde/gris: 100/120/140."]="Trainer. Forever: learn at 50; yellow/green/grey: 100/120/140.",
["Instructor. Forever: aprendizaje 100; amarillo/verde/gris: 130/150/170."]="Trainer. Forever: learn at 100; yellow/green/grey: 130/150/170.",
["Instructor. Forever: aprendizaje 70; amarillo/verde/gris: 110/130/150."]="Trainer. Forever: learn at 70; yellow/green/grey: 110/130/150.",
["Instructor. Forever: aprendizaje 150; amarillo/verde/gris: 175/195/215."]="Trainer. Forever: learn at 150; yellow/green/grey: 175/195/215.",
["Instructor. Forever: aprendizaje 200; amarillo/verde/gris: 220/240/260."]="Trainer. Forever: learn at 200; yellow/green/grey: 220/240/260.",
["Vendedor: Lorelae Cantinvernal, Claro de la Luna (fórmula 16243). Forever: aprendizaje 290; amarillo/verde/gris: 310/330/350."]="Vendor: Lorelae Wintersong, Moonglade (formula 16243). Forever: learn at 290; yellow/green/grey: 310/330/350.",
["Vendedor: Lorelae Cantinvernal, Claro de la Luna (fórmula 16224). Forever: aprendizaje 285; amarillo/verde/gris: 305/325/345."]="Vendor: Lorelae Wintersong, Moonglade (formula 16224). Forever: learn at 285; yellow/green/grey: 305/325/345.",
["Vendedor: Kania, Silithus; alternativa Lokhtos Tratoscuro, Profundidades de Roca Negra (fórmula 20754). Forever: aprendizaje 250; amarillo/verde/gris: 260/270/280. Cantidad estimada."]="Vendor: Kania, Silithus; alternative Lokhtos Darkbargainer, Blackrock Depths (formula 20754). Forever: learn at 250; yellow/green/grey: 260/270/280. Estimated quantity.",
["Instructor. Forever: aprendizaje 10; amarillo/verde/gris: 75/95/115. Cantidad estimada."]="Trainer. Forever: learn at 10; yellow/green/grey: 75/95/115. Estimated quantity.",
["Vendedor: Mythrin'dir, Darnassus (fórmula 16217, ligada al recoger; existencias limitadas). Forever: aprendizaje 265; amarillo/verde/gris: 285/305/325. Cantidad estimada."]="Vendor: Mythrin'dir, Darnassus (formula 16217, binds on pickup; limited stock). Forever: learn at 265; yellow/green/grey: 285/305/325. Estimated quantity.",
["Vendedor: Daniel Bartlett, Entrañas (fórmula 16217, ligada al recoger; existencias limitadas). Forever: aprendizaje 265; amarillo/verde/gris: 285/305/325. Cantidad estimada."]="Vendor: Daniel Bartlett, Undercity (formula 16217, binds on pickup; limited stock). Forever: learn at 265; yellow/green/grey: 285/305/325. Estimated quantity.",
["Aprendiz: 1-75; Oficial: habilidad 50 y nivel 10; Experto: habilidad 125 y nivel 20; Artesano: habilidad 200 y nivel 35."]="Apprentice: 1-75; Journeyman: skill 50 and level 10; Expert: skill 125 and level 20; Artisan: skill 200 and level 35.",
["Horda: Hgarth, Sierra Espolón (49.2, 57.2), para Experto."]="Horde: Hgarth, Stonetalon Mountains (49.2, 57.2), for Expert.",
["Alianza: Kitta Firewind, Bosque de Elwynn (64.8, 70.6), para Experto."]="Alliance: Kitta Firewind, Elwynn Forest (64.8, 70.6), for Expert.",
["Artesano: Annora, Uldaman, tras limpiar los escorpiones cercanos. Lleva materiales para aprender recetas antes de salir."]="Artisan: Annora, Uldaman, after clearing nearby scorpions. Bring materials to learn recipes before leaving.",

["Sin desencantar 2-20"]="No disenchanting 2-20",
["Encantar brazal: aguante ínfimo"]="Enchant Bracer - Inferior Stamina",
["Conocido; compra motas al vendedor de suministros de Encantamiento."]="Known; buy motes from an enchanting supplies vendor.",
["Meilosh, Frondavil (65.7, 2.8; patrón 19215): requiere Honorable con los Fauces de Madera. Forever: aprendizaje 255; amarillo/verde/gris: 270/285/300. Cantidad estimada, no garantizada."]="Meilosh, Felwood (65.7, 2.8; pattern 19215): requires Honored with Timbermaw Hold. Forever: learn at 255; yellow/green/grey: 270/285/300. Estimated quantity, not guaranteed.",
["Vendedor: Pexmit, Monte Hyjal (patrón 254124). Forever: aprendizaje 250; amarillo/verde/gris: 265/280/295. Cantidad estimada, no garantizada. Ubicación publicada: 58.8, 41.8; patrón 10 oro. Confirma presencia del vendedor antes de viajar o elige Sin Pexmit."]="Vendor: Pexmit, Mount Hyjal (pattern 254124). Forever: learn at 250; yellow/green/grey: 265/280/295. Estimated quantity, not guaranteed. Reported location: 58.8, 41.8; pattern costs 10 gold. Confirm vendor availability before travelling or choose Without Pexmit.",
["Vendedor: Darnall, Claro de la Luna (51.5, 33.2; patrón 14488). Forever: aprendizaje 235; amarillo/verde/gris: 250/265/280. Cantidad estimada, no garantizada."]="Vendor: Darnall, Moonglade (51.5, 33.2; pattern 14488). Forever: learn at 235; yellow/green/grey: 250/265/280. Estimated quantity, not guaranteed.",
["Vendedor: Darnall, Claro de la Luna (51.5, 33.2; patrón 14472). Forever: aprendizaje 220; amarillo/verde/gris: 240/255/270. Cantidad estimada, no garantizada."]="Vendor: Darnall, Moonglade (51.5, 33.2; pattern 14472). Forever: learn at 220; yellow/green/grey: 240/255/270. Estimated quantity, not guaranteed.",
["Instructor (21 fabricaciones estimadas; pueden hacer falta más). Antes de 225 aprende Artesano (habilidad 200 y nivel 35): Alianza, Timothy Worthington, Theramore (66.2, 51.8); Horda, Daryl Stack, Molino Tarren (63.8, 20.8). Forever: aprendizaje 210 según guías de instructores (no confirmado en el cliente); amarillo/verde/gris: 225/240/255. Comprueba que el instructor enseña la receta antes de comprar materiales. Cantidad estimada, no garantizada."]="Trainer (21 estimated crafts; more may be needed). Learn Artisan before 225 (skill 200 and character level 35): Alliance, Timothy Worthington, Theramore (66.2, 51.8); Horde, Daryl Stack, Tarren Mill (63.8, 20.8). Forever: learn at 210 according to trainer guides (not confirmed in client); yellow/green/grey: 225/240/255. Check that your trainer teaches this recipe before buying materials. Estimated quantity, not guaranteed.",
["Instructor (15 para ir seguro). Forever: aprendizaje 205; amarillo/verde/gris: 210/212/215. Cantidad estimada, no garantizada."]="Trainer (15 for safety). Forever: learn at 205; yellow/green/grey: 210/212/215. Estimated quantity, not guaranteed.",
["Instructor. Forever: aprendizaje 180; amarillo/verde/gris: 185/190/195. Cantidad estimada, no garantizada."]="Trainer. Forever: learn at 180; yellow/green/grey: 185/190/195. Estimated quantity, not guaranteed.",
["Instructor. Forever: aprendizaje 135; amarillo/verde/gris: 155/170/185. Cantidad estimada, no garantizada."]="Trainer. Forever: learn at 135; yellow/green/grey: 155/170/185. Estimated quantity, not guaranteed.",
["Instructor. Forever: aprendizaje 170; amarillo/verde/gris: 185/200/215. Cantidad estimada, no garantizada."]="Trainer. Forever: learn at 170; yellow/green/grey: 185/200/215. Estimated quantity, not guaranteed.",
["Instructor. Forever: aprendizaje 155; amarillo/verde/gris: 175/190/205. Cantidad estimada, no garantizada."]="Trainer. Forever: learn at 155; yellow/green/grey: 175/190/205. Estimated quantity, not guaranteed.",
["Instructor. Forever: aprendizaje sin confirmar; amarillo/verde/gris: 145/150/155. Cantidad estimada, no garantizada. Requisito de aprendizaje sin confirmar: si no puedes aprenderla, continúa con la toga de zahorí inferior hasta 140. Referencia de instructor: 135 (ForeverAH y wowtbc.gg); otras fuentes indican 170. Verifica el aprendizaje antes de comprar."]="Trainer. Forever: learning skill unconfirmed; yellow/green/grey: 145/150/155. Estimated quantity, not guaranteed. Learning requirement unconfirmed: if unavailable, continue with Lesser Wizard’s Robe until 140. Trainer reference: 135 (ForeverAH and wowtbc.gg); other sources list 170. Check training before buying.",
["Instructor. Forever: aprendizaje sin confirmar (110 o 135 segun instructor publicado); amarillo/verde/gris: 130/145/160. Cantidad estimada, no garantizada. Hay fuentes con requisito 135: verifica el instructor; si no está disponible, sigue con capuchas de seda azur hasta 135. Referencia de instructor: 110 (Forever Tavern); otras fuentes indican 135. Verifica el aprendizaje antes de comprar."]="Trainer. Forever: learning skill unconfirmed (110 or 135 in published trainer data); yellow/green/grey: 130/145/160. Estimated quantity, not guaranteed. Sources also list skill 135: check the trainer; if unavailable, continue with Azure Silk Hoods until 135. Trainer reference: 110 (Forever Tavern); other sources list 135. Check training before buying.",
["Instructor. Forever: aprendizaje 120; amarillo/verde/gris: 130/135/140. Cantidad estimada, no garantizada."]="Trainer. Forever: learn at 120; yellow/green/grey: 130/135/140. Estimated quantity, not guaranteed.",
["Referencia"]="Reference", ["Fundición"]="Smelting", ["Carne"]="Meat", ["Hombreras 280-300"]="Shoulders 280-300", ["Sin Pexmit 250-300"]="Without Pexmit 250-300", ["Plan anterior"]="Previous plan", ["Plan: "]="Plan: ",
["Cambiar plan"]="Switch plan", ["Lista de compra"]="Shopping list", ["Planes disponibles"]="Available plans",
["Cambia de plan en la tarjeta de profesión."]="Switch plans in the profession card.",
["Abre Profesiones y selecciona una profesión aprendida."]="Open Professions and select a learned profession.",
["COMPRA ESTIMADA HASTA 300"]="ESTIMATED SHOPPING LIST TO 300", ["Límite actual de habilidad: "]="Current skill cap: ", ["Aprende el siguiente rango antes de alcanzarlo."]="Learn the next rank before reaching it.", ["faltan "]="missing ", ["producción prevista: "]="planned production: ", ["Tramos sin materiales cuantificados: "]="Ranges without quantified materials: ",
["Inventario no disponible para algunos materiales."]="Inventory unavailable for some materials.",
["No hay materiales de fabricación en los tramos restantes."]="No crafting materials in the remaining ranges.", ["Inventario no disponible para algunos objetos; se ha supuesto cero para la estimación."]="Inventory unavailable for some items; zero was assumed for this estimate.",
["Estimación, no compra garantizada: revisa la habilidad, recetas aprendidas, existencias, límites de rango y precios. Los componentes producidos en el plan se descuentan solo después de fabricarlos en la simulación. No se descuentan los materiales de las misiones de desbloqueo."]="Estimate, not a guaranteed shopping list: check skill, known recipes, stock, rank caps and prices. Planned components are credited only after their simulated production. Unlock quest materials are not included.",
["Alianza: Niño Extraño, sur de Páramos de Poniente, en el granero de acceso a Minas de la Muerte. Completa Mi primer equipo de alquimia y Mi primera poción real. Lleva 5 viales vacíos, 5 flor de paz, 5 hojaplata y 3 ojos de múrloc."]="Alliance: Odd Child, southern Westfall, in the barn leading to the Deadmines. Complete My First Alchemy Set and My First Real Potion. Bring 5 empty vials, 5 peacebloom, 5 silverleaf and 3 murloc eyes.",
["Horda: Rane Yorick, norte del Bosque de Argénteos. Completa Corazones salvajes, Regreso a Quinn y Ojos salvajes. Lleva 3 corazones de huargo descoloridos y 3 ojos de múrloc. Aprende la receta con el boticario Renferrel en El Sepulcro."]="Horde: Rane Yorick, northern Silverpine Forest. Complete Wild Hearts, Return to Quinn and Wild Eyes. Bring 3 discolored worg hearts and 3 murloc eyes. Learn the recipe from Apothecary Renferrel at the Sepulcher.",
["Poción de sanación descolorida sublime"]="Major Discolored Healing Potion",
["Instructor de Minería que enseñe fundición; necesitas una forja."]="Mining trainer who teaches smelting; requires a forge.",
["Fundir cobre"]="Smelt Copper", ["Fundir estaño"]="Smelt Tin", ["Fundir bronce"]="Smelt Bronze", ["Fundir plata"]="Smelt Silver", ["Fundir hierro"]="Smelt Iron", ["Fundir oro"]="Smelt Gold",
["Mineral de cobre"]="Copper Ore", ["Mineral de estaño"]="Tin Ore", ["Mineral de plata"]="Silver Ore", ["Mineral de hierro"]="Iron Ore", ["Mineral de oro"]="Gold Ore", ["Lingote de cobre"]="Copper Bar", ["Lingote de estaño"]="Tin Bar",
["Reserva al menos 60 lingotes de cobre para el bronce."]="Save at least 60 copper bars for bronze.", ["Conserva los 60 lingotes; puedes necesitar fundir estaño aunque ya no suba habilidad."]="Keep all 60 bars; you may need to smelt tin even when it no longer grants skill.", ["Cada fabricación da 2 lingotes de bronce."]="Each craft yields 2 bronze bars.",
["Extrae filones de hierro; la ruta de fundición no cubre este intervalo."]="Mine iron deposits; smelting does not cover this interval.", ["Extrae mitril y los filones que aún den habilidad."]="Mine mithril and deposits that still grant skill.", ["Mitril, veraplata y hierro negro desde 230."]="Mithril, truesilver and dark iron from 230.", ["Extrae filones pequeños de torio desde 245."]="Mine small thorium veins from 245.", ["Extrae filones de torio enriquecido desde 275."]="Mine rich thorium veins from 275.",
["Mitril y veraplata; hierro negro desde 230, filón pequeño de torio desde 245 y filón de torio enriquecido desde 275"]="Mithril and truesilver; dark iron from 230, small thorium from 245 and rich thorium from 275",
["Carne de jabalí a la brasa"]="Roasted Boar Meat", ["Filete de coyote"]="Coyote Steak", ["Costillas de cerdo secas"]="Dry Pork Ribs", ["Omelet curiosamente sabroso"]="Curiously Tasty Omelet", ["Raptor asado"]="Roast Raptor", ["Filete de lobo tierno"]="Tender Wolf Steak",
["Trozo de carne de jabalí"]="Chunk of Boar Meat", ["Carne de coyote"]="Coyote Meat", ["Costillas de jabalí"]="Boar Ribs", ["Especias suaves"]="Mild Spices", ["Huevo de raptor"]="Raptor Egg", ["Especias picantes"]="Hot Spices", ["Carne de raptor"]="Raptor Flesh", ["Carne de lobo tierna"]="Tender Wolf Meat", ["Especias calmantes"]="Soothing Spices",
["Receta: Kendor Kabonka, Ventormenta."]="Recipe: Kendor Kabonka, Stormwind.", ["Receta: Keena, Sentencia, Tierras Altas de Arathi."]="Recipe: Keena, Hammerfall, Arathi Highlands.", ["Receta: Hammon Karwn, Refugio de la Zaga, Tierras Altas de Arathi."]="Recipe: Hammon Karwn, Refuge Pointe, Arathi Highlands.", ["Receta: Dirge Hojágil, Gadgetzan, tras desbloquear Artesano."]="Recipe: Dirge Quikcleave, Gadgetzan, after unlocking Artisan.", ["Receta verde: compra en tandas y detente al llegar a 300."]="Green recipe: buy in batches and stop at 300.",
["Hombreras de paño rúnico"]="Runecloth Shoulders", ["Guantes de paño rúnico"]="Runecloth Gloves", ["Patrón 14504: botín del mundo o subasta. Aprende la receta a 260. Amarillo/verde/gris: 275/290/305. Cantidad estimada, no garantizada."]="Pattern 14504: world drop or auction house. Learn at 260. Yellow/green/grey: 275/290/305. Estimated quantity, not guaranteed.", ["Patrón: Qia, Cuna del Invierno (61.2, 37.2; 1 oro 60 plata, existencias limitadas). Forever: aprendizaje 230; amarillo/verde/gris: 245/260/275. Cantidad estimada, no garantizada."]="Pattern: Qia, Winterspring (61.2, 37.2; 1 gold 60 silver, limited stock). Forever: learn at 230; yellow/green/grey: 245/260/275. Estimated quantity, not guaranteed.", ["Alternativa sin telar. No es siempre la más barata: compara el coste del patrón y del cuero."]="Alternative without a loom. Not always cheapest: compare pattern and leather costs.",
["Meilosh (patrón 19215): comprueba la reputación requerida con los Fauces de Madera antes de viajar"]="Meilosh (pattern 19215): check required Timbermaw Hold reputation before travelling",
["Mishta, Silithus (patrón 275580): requiere reputación Amistoso con Círculo Cenarion y acceso a un telar de campamento de otro jugador. Aprendizaje 285; amarillo/verde/gris: 290/293/295. Cantidad estimada, no garantizada."]="Mishta, Silithus (pattern 275580): requires Friendly with Cenarion Circle and access to another player's camp loom. Learn at 285; yellow/green/grey: 290/293/295. Estimated quantity, not guaranteed.",
["Mishta, Silithus (patrón 275581): requiere reputación Honorable con Círculo Cenarion y acceso a un telar de campamento de otro jugador. Aprendizaje 290; amarillo/verde/gris: 295/298/300. Cantidad estimada, no garantizada."]="Mishta, Silithus (pattern 275581): requires Honored with Cenarion Circle and access to another player's camp loom. Learn at 290; yellow/green/grey: 295/298/300. Estimated quantity, not guaranteed.",
["Mishta, Silithus (49.9, 36.3; patrón 275582): requiere reputación Honorable con Círculo Cenarion y Sastrería 295; comprueba el acceso a un telar de campamento. Aprendizaje 295; amarillo/verde/gris: 295/298/300. Cantidad estimada, no garantizada."]="Mishta, Silithus (49.9, 36.3; pattern 275582): requires Honored with Cenarion Circle and Tailoring 295; check access to a camp loom. Learn at 295; yellow/green/grey: 295/298/300. Estimated quantity, not guaranteed.",
["Puedes elegir hombreras (280-300) o sinpexmit (250-300) para evitar el telar. Comprueba el patrón antes de comprar materiales. Combina con Encantamiento para aprovechar objetos fabricados. Las madejas fabricadas para subir habilidad no cubren todo el consumo posterior: consulta la compra estimada y fabrica las restantes aunque la receta sea gris, o cómpralas. No compres a la vez esas madejas y la tela necesaria para fabricarlas."]="Choose hombreras (280-300) or sinpexmit (250-300) to avoid the loom. Check the pattern before buying materials. Pair with Enchanting to use crafted items. The bolts crafted for skill-ups do not cover all later consumption: check the estimated shopping list and craft the remaining bolts even if the recipe is grey, or buy them. Do not buy both those bolts and the cloth needed to craft them.",
["Si la flor de peste es cara, considera Poción excelente de maná hasta aproximadamente 280; comprueba el color en tu libro de recetas. La piedra de filósofo es opcional para subir, pero se usa en transmutaciones."]="If plaguebloom is expensive, consider Superior Mana Potion until around 280; check its color in your recipe book. The Philosopher's Stone is optional for leveling but used in transmutes.",
["Compara el precio de las piedras, barras y gemas. Aprovecha Minería y conserva las piedras de pulir para las recetas posteriores. La parte alta aún necesita validación de recetas y acceso."]="Compare the prices of stones, bars and gems. Use Mining and save grinding stones for later recipes. High-skill recipes and access still need validation.",
["Aprovecha los materiales de desencantar, conserva las varas rúnicas y comprueba los requisitos de fórmulas antes de viajar. La cantidad de polvo necesaria depende del color real de cada encantamiento."]="Use disenchanting materials, keep runed rods and check formula requirements before traveling. Dust requirements depend on actual enchant difficulty.",
["Reserva pólvora, tornillos, tubos y otros componentes de los pasos previos. No los vendas: pueden faltar aunque hayas llegado al objetivo de habilidad. Conserva las herramientas de Ingeniería."]="Save powder, bolts, tubes and other components from previous steps. Do not sell them: you may need more even after reaching the skill target. Keep Engineering tools.",
["Conserva los pellejos curados y piezas usadas como ingredientes. Combina con Desuello y compara el precio de los materiales especiales antes de elegir las recetas finales."]="Keep cured hides and crafted ingredients. Pair with Skinning and compare special material prices before choosing final recipes.",
["El plan referencia aprovecha Pesca; el plan carne permite subir sin Pesca. Reserva por separado los 12 huevos gigantes, 10 carnes de almeja sabrosa y 20 quesos suizos de Alterac para desbloquear Artesano."]="The reference plan uses Fishing; carne levels without Fishing. Separately reserve 12 giant eggs, 10 zesty clam meat and 20 Alterac Swiss to unlock Artisan.",
["Compra los manuales por facción y desbloquea Artesano antes de llegar a su límite. Reserva telas suficientes para fabricaciones amarillas o verdes; detente cuando alcances el objetivo."]="Buy faction manuals and unlock Artisan before reaching the cap. Keep extra cloth for yellow or green crafts; stop when you reach the target.",
["El plan fundicion alterna forja y filones hasta 185; a partir de ahí continúa extrayendo. Compra minerales solo si te compensa; un instructor de inicio puede no enseñar fundición."]="The fundicion plan alternates smelting and mining up to 185; mine deposits afterwards. Buy ore only if worthwhile; starting-area trainers may not teach smelting.",
["Prioriza las plantas que tu habilidad efectiva permite recoger y las que necesita Alquimia. Cambia de zona cuando las plantas frecuentes dejen de dar puntos."]="Prioritize herbs your effective skill allows and those needed for Alchemy. Change zones when common herbs stop granting skill.",
["Desuella las bestias que ya matas durante tus misiones y comprueba el requisito real de desuello de cada cadáver. Guarda cuero para Peletería."]="Skin beasts you already kill for quests and check each corpse's actual skinning requirement. Save leather for Leatherworking.",
["Elige aguas adecuadas a tu habilidad y al pescado que necesita Cocina. No cambies de zona solo por subir habilidad si puedes pescar sin fallos donde estás; usa señuelos cuando hagan falta."]="Choose waters appropriate to your skill and fish needed for Cooking. Do not travel just for skill if you can fish without misses where you are; use lures as needed.",
["Conocido. Forever: amarillo 25, gris 50; cantidad estimada, comprueba el color antes de fabricar. Aprende Aprendiz: Alianza, Lawrence Schneider, Ventormenta (43.6, 73.8); Horda, Victor Ward, Entrañas (70.2, 29.6)."]="Known. Forever: yellow 25, grey 50; estimated quantity, check recipe color before crafting. Learn Apprentice: Alliance, Lawrence Schneider, Stormwind (43.6, 73.8); Horde, Victor Ward, Undercity (70.2, 29.6).",
["Instructor. Forever: amarillo 50, gris 85; cantidad estimada, comprueba el color antes de fabricar."]="Trainer. Forever: yellow 50, grey 85; estimated quantity, check recipe color before crafting.",
["Instructor. Forever: amarillo 70, gris 85; cantidad estimada, comprueba el color antes de fabricar. Antes de 75 aprende Oficial (habilidad 50, nivel 10): Alianza, Sellandus, Ventormenta (42.0, 76.2); Horda, Rhiannon Davis, Entrañas (70.6, 29.6)."]="Trainer. Forever: yellow 70, grey 85; estimated quantity, check recipe color before crafting. Learn Journeyman before 75 (skill 50, level 10): Alliance, Sellandus, Stormwind (42.0, 76.2); Horde, Rhiannon Davis, Undercity (70.6, 29.6).",
["Instructor. Forever: amarillo 80, gris 115; cantidad estimada, comprueba el color antes de fabricar."]="Trainer. Forever: yellow 80, grey 115; estimated quantity, check recipe color before crafting.",
["Instructor. Forever: amarillo 110, gris 145; cantidad estimada, comprueba el color antes de fabricar."]="Trainer. Forever: yellow 110, grey 145; estimated quantity, check recipe color before crafting.",
["Instructor. Forever: amarillo 110, gris 120; cantidad estimada, comprueba el color antes de fabricar."]="Trainer. Forever: yellow 110, grey 120; estimated quantity, check recipe color before crafting.",
["Instructor. Forever: amarillo 145, gris 150; cantidad estimada, comprueba el color antes de fabricar. Antes de 150 aprende Experto (habilidad 125, nivel 20): Alianza, Georgio Bolero, Ventormenta (43.2, 73.6); Horda, Josef Gregorian, Entrañas (70.6, 30.6)."]="Trainer. Forever: yellow 145, grey 150; estimated quantity, check recipe color before crafting. Learn Expert before 150 (skill 125, level 20): Alliance, Georgio Bolero, Stormwind (43.2, 73.6); Horde, Josef Gregorian, Undercity (70.6, 30.6).",
["Instructor. Forever: amarillo 195, gris 225; cantidad estimada, comprueba el color antes de fabricar."]="Trainer. Forever: yellow 195, grey 225; estimated quantity, check recipe color before crafting.",
["Instructor. Forever: aprendizaje 10; amarillo/verde/gris: 45/57/70. Cantidad estimada, no garantizada."]="Trainer. Forever: learn at 10; yellow/green/grey: 45/57/70. Estimated quantity, not guaranteed.",
["Instructor. Forever: aprendizaje 35; amarillo/verde/gris: 60/77/95. Cantidad estimada, no garantizada."]="Trainer. Forever: learn at 35; yellow/green/grey: 60/77/95. Estimated quantity, not guaranteed.",
["Seda alternativa"]="Alternative silk",
["Hombreras + seda alternativa"]="Shoulders + alternative silk",
["Sin Pexmit + seda alternativa"]="No Pexmit + alternative silk",
["Comprueba que la receta esté aprendida y aún dé puntos. Cantidad estimada."]="Check that the recipe is learned and still grants skill points. Estimated quantity.",
["Instructor. Forever: aprendizaje 130; amarillo/verde/gris: 155/175/195. Cantidad estimada."]="Trainer. Forever: learn at 130; yellow/green/grey: 155/175/195. Estimated quantity.",
["Instructor. Forever: aprendizaje 180; amarillo/verde/gris: 200/220/240. Cantidad estimada."]="Trainer. Forever: learn at 180; yellow/green/grey: 200/220/240. Estimated quantity.",
["Instructor. Forever: aprendizaje 205; amarillo/verde/gris: 225/245/265. Cantidad estimada."]="Trainer. Forever: learn at 205; yellow/green/grey: 225/245/265. Estimated quantity.",
["Instructor. Forever: aprendizaje 210; amarillo/verde/gris: 230/250/270. Cantidad estimada."]="Trainer. Forever: learn at 210; yellow/green/grey: 230/250/270. Estimated quantity.",
["Instructor. Forever: aprendizaje 215; amarillo/verde/gris: 235/255/275. Cantidad estimada."]="Trainer. Forever: learn at 215; yellow/green/grey: 235/255/275. Estimated quantity.",
["Instructor. Forever: aprendizaje 220; amarillo/verde/gris: 240/260/280. Cantidad estimada."]="Trainer. Forever: learn at 220; yellow/green/grey: 240/260/280. Estimated quantity.",
})

GL.AnadirIngles({
["Sin misión final 270-300"]="No final quest 270-300",
["Vendedor: Ulthir, Darnassus (receta 13477). Forever: aprendizaje 260; amarillo/verde/gris: 275/295/315. Cantidad estimada; puede requerir más fabricaciones."]="Vendor: Ulthir, Darnassus (recipe 13477). Forever: learn at 260; yellow/green/grey: 275/295/315. Estimated quantity; more crafts may be needed.",
["Vendedor: Algernon, Entrañas (receta 13477). Forever: aprendizaje 260; amarillo/verde/gris: 275/295/315. Cantidad estimada; puede requerir más fabricaciones."]="Vendor: Algernon, Undercity (recipe 13477). Forever: learn at 260; yellow/green/grey: 275/295/315. Estimated quantity; more crafts may be needed.",
["El plan sin misión final usa Poción excelente de maná hasta 300. Desde 295 es verde: compra materiales adicionales si los necesitas. La piedra de filósofo se usa en transmutaciones."]="The no-final-quest plan uses Superior Mana Potion to 300. It turns green at 295: buy extra materials if needed. The Philosopher's Stone is used in transmutes.",
})

GL.AnadirIngles({
["Reserva adicional para misión (si falta completar): "]="Additional quest reserve (if not completed): ",
["Corazones: algunas fuentes indican 6; confirma el objetivo en el diario."]="Hearts: some sources list 6; check the quest log.",
["Corazón de huargo descolorido"]="Discolored Worg Heart",
})

GL.AnadirIngles({
["Instructor. Forever: aprendizaje 205; amarillo/verde/gris: 225/235/245. Cantidad estimada; otras fuentes indican 230 como umbral amarillo. Confirma el color en juego."]="Trainer. Forever: learn at 205; yellow/green/grey: 225/235/245. Estimated quantity; other sources list 230 as the yellow threshold. Check the color in game.",
["Vendedor: Magnus Vespescarcha (diseño 12819), Caer Darrow (68.1, 77.5). Aprendizaje 250; necesitas Esencia espectral (13544) para verlo."]="Vendor: Magnus Frostwake (plans 12819), Caer Darrow (68.1, 77.5). Learn at 250; Spectral Essence (13544) is required to see him.",
["Vendedor: Magnus Vespescarcha (diseño 8030), Caer Darrow (68.1, 77.5). Necesitas Esencia espectral (13544) para verlo."]="Vendor: Magnus Frostwake (plans 8030), Caer Darrow (68.1, 77.5). Spectral Essence (13544) is required to see him.",
["Vendedor: Pexmit (diseño 251468), Monte Hyjal (58.8, 41.8). Aprendizaje 270; confirma presencia del vendedor antes de viajar."]="Vendor: Pexmit (plans 251468), Mount Hyjal (58.8, 41.8). Learn at 270; confirm vendor availability before traveling.",
})

GL.AnadirIngles({
["Almófar 215-225"]="Mithril Coif 215-225",
["Instructor. Forever: aprendizaje 205; amarillo/verde/gris: 225/235/245. Confirma el color en juego."]="Trainer. Forever: learn at 205; yellow/green/grey: 225/235/245. Check the color in game.",
})

GL.AnadirIngles({
["Cobre alternativo"]="Alternative copper",
["Cobre + almófar"]="Copper + coif",
["Cobre + sin arcanita"]="Copper + no Arcanite",
["Cobre + almófar + sin arcanita"]="Copper + coif + no Arcanite",
["Guanteletes de cobre rúnico"]="Runed Copper Gauntlets",
["Instructor. Forever: amarillo 75, gris 115; compra en tandas y confirma habilidad de aprendizaje. Cantidad estimada."]="Trainer. Forever: yellow 75, grey 115; buy in batches and confirm learning skill. Estimated quantity.",
})

GL.AnadirIngles({
["Fabrica 60 pólvoras bastas y 30 puñados de tornillos aunque alcances antes el objetivo de habilidad. Reserva los componentes para las bombas; las cantidades de subida son estimadas. Prepara 60 unidades de pólvora burda para las dinamitas y conserva los tubos de bronce y cacharros zumbones sobrantes. Antes de habilidad 160, reserva 30 unidades de pólvora pesada (puedes fabricarlas desde 125 con 30 piedras pesadas o comprarlas; la lista de compra las muestra como componente). Fabrica 15 marcos de bronce aunque alcances antes 160. Conserva el microajustador giromático. Reserva 60 unidades de pólvora sólida, 20 activadores inestables y 40 envolturas de mitril para las 20 fabricaciones estimadas de bombas altamente explosivas. Conserva los tubos de mitril. Si la pólvora deja de dar puntos antes de 194, usa una receta que aún suba habilidad."]="Craft 60 Rough Blasting Powder and 30 Handfuls of Copper Bolts even if you reach the skill target earlier. Save components for bombs; leveling quantities are estimates. Prepare 60 Coarse Blasting Powder for dynamite and keep spare Bronze Tubes and Whirring Bronze Gizmos. Before skill 160, reserve 30 Heavy Blasting Powder (craft them from skill 125 with 30 Heavy Stone or buy them; the shopping list shows them as a component). Craft 15 Bronze Frameworks even if you reach 160 early. Keep the Gyromatic Micro-Adjustor. Save 60 Solid Blasting Powder, 20 Unstable Triggers and 40 Mithril Casings for the estimated 20 Hi-Explosive Bomb crafts. Keep the Mithril Tubes. If powder stops granting skill points before 194, use a recipe that still grants skill.",
})

GL.AnadirIngles({
["Instructor. Amarillo 250, verde 255, gris 260; cantidades estimadas."]="Trainer. Yellow 250, green 255, grey 260; estimated quantities.",
["Alianza: Cortallave Volopiñón, Forjaz (esquema 16042). Aprendizaje 260; amarillo 280, verde 290, gris 300."]="Alliance: Gearcutter Cogspinner, Ironforge (schematic 16042). Learn at 260; yellow 280, green 290, grey 300.",
["Horda: Sovik, Orgrimmar (esquema 16042). Aprendizaje 260; amarillo 280, verde 290, gris 300."]="Horde: Sovik, Orgrimmar (schematic 16042). Learn at 260; yellow 280, green 290, grey 300.",
["Vendedores: Xizzer Raybuja, Vista Eterna, o Kor’gar, Clarofluvial (esquema 16047). Ligado al recoger; compra con tu ingeniero. Comprueba existencias. Amarillo 295; cantidades estimadas."]="Vendors: Xizzer Fizzbolt, Everlook, or Kor’gar, Riverglades (schematic 16047). Bind on pickup; buy with your engineer. Check stock. Yellow 295; estimated quantities.",
})

GL.AnadirIngles({
["Especialización gnómica (opcional): nivel de personaje 30 e Ingeniería 200. Alianza: Maestro manitas Sobrechispa, Forjaz (misión 3641). Horda: Oglethorpe Obnoticus, Bahía del Botín (misión 3643). Tras aceptar la promesa del secreto, entrega 6 tubos de mitril, 2 muñecos-diana avanzados y 1 mira de precisión. Reserva los tubos del plan; los otros objetos son adicionales y no están incluidos en la compra general. No necesitas especializarte para seguir el plan 1-300."]="Gnomish specialization (optional): character level 30 and Engineering 200. Alliance: Tinkmaster Overspark, Ironforge (quest 3641). Horde: Oglethorpe Obnoticus, Booty Bay (quest 3643). After accepting the pledge of secrecy, turn in 6 Mithril Tubes, 2 Advanced Target Dummies and 1 Accurate Scope. Reserve the tubes from the plan; the other items are extra and are not included in the general shopping list. Specialization is not required to follow the 1-300 plan.",
})

GL.AnadirIngles({
["Especialización goblin (opcional): nivel de personaje 30 e Ingeniería 200. Ambas facciones: Nixx Muellepiñón, Gadgetzan, Tanaris (52.5, 27.3). Promesa del secreto (3638) y Muestra tu trabajo (3639): entrega 20 bombas grandes de hierro, 20 dinamitas sólidas y 5 ovejas explosivas. Reserva 5 ovejas del tramo 160-175 si las has fabricado; adquiere las que falten. Los demás objetos son adicionales y no están incluidos en la compra general. No necesitas especializarte para seguir el plan 1-300."]="Goblin specialization (optional): character level 30 and Engineering 200. Both factions: Nixx Sprocketspring, Gadgetzan, Tanaris (52.5, 27.3). The Pledge of Secrecy (3638) and Show Your Work (3639): turn in 20 Big Iron Bombs, 20 Solid Dynamite and 5 Explosive Sheep. Reserve 5 sheep from the 160-175 step if crafted; acquire any missing ones. Other items are extra and are not included in the general shopping list. Specialization is not required to follow the 1-300 plan.",
})

GL.AnadirIngles({["Forever: naranja %d, amarillo %d, verde %d, gris %d (referencia)."]="Forever: orange %d, yellow %d, green %d, grey %d (reference)."})

GL.AnadirIngles({
["Tubos de cobre 51-75"]="Copper Tubes 51-75",
["Proyectiles de torio 285-300"]="Thorium Shells 285-300",
["Tubos de cobre + proyectiles"]="Copper Tubes + Thorium Shells",
["Tubo de cobre"]="Copper Tube",
["Proyectiles de torio"]="Thorium Shells",
["Instructor. Aprende a 50; alternativa sin bombas en este tramo."]="Trainer. Learn at 50; alternative without bombs in this step.",
["Esquema 16051: botín o subasta. Aprende a 285; elige solo si tienes el esquema. Reserva 15 pólvoras densas."]="Schematic 16051: drop or auction house. Learn at 285; select only if you have the schematic. Save 15 Dense Blasting Powder.",
})

GL.AnadirIngles({["Especializaciones opcionales: elige solo una. Faltantes tras completar el plan, no disponibles necesariamente ahora."]="Optional specializations: choose only one. Shortages after completing the plan, not necessarily available now.",["Ingeniería gnómica"]="Gnomish Engineering",["Ingeniería goblin"]="Goblin Engineering",["Muñeco-diana avanzado"]="Advanced Target Dummy",["Mira de precisión"]="Accurate Scope",["Bomba grande de hierro"]="Big Iron Bomb",["Dinamita sólida"]="Solid Dynamite",["Oveja explosiva"]="Explosive Sheep"})

GL.AnadirIngles({["Fabrica y conserva 25 cinturones finos aunque alcances antes habilidad 100; se consumen en los tramos de cinturón oscuro."]="Craft and keep 25 Fine Leather Belts even if you reach skill 100 earlier; they are consumed in the Dark Leather Belt steps."})

GL.AnadirIngles({["Reserva 25 pellejos medios curados para los dos tramos de cinturón oscuro. Puedes curarlos desde habilidad 75 con 25 pellejos medios y 25 unidades de sal, o comprarlos; no compres ambas opciones. La compra general muestra el producto curado."]="Keep 25 Cured Medium Hides for both Dark Leather Belt steps. You can cure them from skill 75 using 25 Medium Hides and 25 Salt, or buy them; do not buy both options. The general shopping list shows the cured product."})

GL.AnadirIngles({["Guantes de cuero del montañero"]="Hillman's Leather Gloves",["Aprende a 120; amarillo 145, verde 157, gris 170. Cantidad estimada; fabrica por tandas hasta 155."]="Learn at 120; yellow 145, green 157, gray 170. Estimated quantity; craft in batches until 155.",["Reserva los pellejos pesados curados para las recetas posteriores. El plan requiere 145 unidades y fabrica 22: faltan 123 si no tienes existencias. Cada unidad adicional requiere un pellejo pesado y tres unidades de sal, o puedes comprarla ya curada. La receta es gris a 145."]="Save Cured Heavy Hides for later recipes. The plan needs 145 and crafts 22: 123 are missing without existing stock. Each extra requires one Heavy Hide and three Salt, or buy it cured. The recipe is gray at 145."})

GL.AnadirIngles({['Reserva 20 pellejos pesados curados para las hombreras y los guantes. El plan fabrica 22; conserva al menos 20 aunque alcances antes el objetivo. La receta es gris a 145.']="Save 20 Cured Heavy Hides for the shoulders and gloves. The plan crafts 22; keep at least 20 even if you reach the skill target early. The recipe is gray at 145.",["Hombreras barbáricas"]="Barbaric Shoulders",["Cinta Nochefugaz"]="Nightscape Headband",["Forever: cantidades estimadas; fabrica por tandas y comprueba el color de la receta."]="Forever: estimated quantities; craft in batches and check recipe color.",["Instructor de Artesano: Drakk Stonehand, Tierras del Interior."]="Artisan trainer: Drakk Stonehand, Hinterlands.",["Instructor de Artesano: Hahrana Ironhide, Feralas."]="Artisan trainer: Hahrana Ironhide, Feralas."})

GL.AnadirIngles({["Pellejo basto curado"]="Cured Rugged Hide",["Aprende a 225; requiere estación de curtido. Cada fabricación produce dos pellejos bastos curados. Reserva los 12 previstos para los yelmos; adquiere o fabrica los 21 restantes según el inventario. Amarillo 225, verde 230, gris 235."]="Learn at 225; requires a tanning rack. Each craft yields two Cured Rugged Hides. Save the planned 12 for the helms; acquire or craft the remaining 21 depending on inventory. Yellow 225, green 230, gray 235.",["Aprende a 270; amarillo 290, verde 300, gris 310. Las 33 fabricaciones son una estimación; compra por tandas y conserva los pellejos curados."]="Learn at 270; yellow 290, green 300, gray 310. The 33 crafts are an estimate; buy in batches and save cured hides."})

GL.AnadirIngles({
["Vendedor: Leonard Porter, Tierras de la Peste del Oeste (patrón 15725, existencias limitadas)."]="Vendor: Leonard Porter, Western Plaguelands (pattern 15725, limited stock).",
["Vendedor: Werg Thickblade, Claros de Tirisfal (patrón 15725, existencias limitadas)."]="Vendor: Werg Thickblade, Tirisfal Glades (pattern 15725, limited stock).",
["Aprendizaje 235 según Forever Tavern; amarillo 255. Confirma el requisito del patrón en el cliente y fabrica por tandas."]="Learn at 235 according to Forever Tavern; yellow at 255. Confirm the pattern requirement in game and craft in batches.",
["Vendedor: Zannok Perforapieles, Silithus (patrón 15724). Ambas facciones."]="Vendor: Zannok Hidepiercer, Silithus (pattern 15724). Both factions.",
["Aprende a 255; ya puede estar amarillo. Gris desde 270 según los datos del cliente 1.60.1. Amarillo 250 y verde 260 son referencias discrepantes entre fuentes; confirma el color en el juego y fabrica por tandas."]="Learn at 255; may already be yellow. Grey from 270 according to client 1.60.1 data. Yellow 250 and green 260 differ between sources; confirm the color in game and craft in batches.",
["Forever: aprendizaje %d, amarillo %d, verde %d, gris %d (referencia; confirma el color)."]="Forever: learn at %d, yellow %d, green %d, grey %d (reference; confirm color).",
["Vendedor: Zannok Perforapieles, Silithus (patrón 15762). Ambas facciones."]="Vendor: Zannok Hidepiercer, Silithus (pattern 15762). Both factions.",
["Peletería elemental (opcional): nivel de personaje 40 y habilidad 225 (confirma el requisito en el cliente). Alianza: Sarah Tanner, Garganta de Fuego (63.6, 75.8), misión 5144. Horda: Brumm Pezuña Invernal, Tierras Altas de Arathi (28.2, 45.0), misión 5146. Entrega 2 corazones de fuego, 2 globos de agua, 2 núcleos de tierra y 2 alientos de viento. Estos materiales son adicionales a la compra general. Elige solo una especialización; no es necesaria para subir a 300."]="Elemental Leatherworking (optional): character level 40 and skill 225 (confirm the requirement in game). Alliance: Sarah Tanner, Searing Gorge (63.6, 75.8), quest 5144. Horde: Brumn Winterhoof, Arathi Highlands (28.2, 45.0), quest 5146. Turn in 2 Heart of Fire, 2 Globe of Water, 2 Core of Earth and 2 Breath of Wind. These materials are additional to the general shopping list. Choose only one specialization; it is not required to reach 300.",
["Peletería tribal (opcional): nivel de personaje 40 y habilidad 225 (confirma la habilidad en el cliente). Completa primero Maestro del cuero salvaje. Alianza: Caryssia Moonhunter, Feralas (89.4, 46.4), misión 5143; patrones de las misiones 2849 y 2850. Horda: Se'Jib, Vega de Tuercespina (36.5, 34.1), misión 5148; patrones de las misiones 2856 y 2857. Entrega 1 jubón de cuero salvaje y 1 yelmo de cuero salvaje. Materiales adicionales a la compra general. Elige solo una especialización."]="Tribal Leatherworking (optional): character level 40 and skill 225 (confirm skill in game). First complete Master of the Wild Leather. Alliance: Caryssia Moonhunter, Feralas (89.4, 46.4), quest 5143; patterns from quests 2849 and 2850. Horde: Se'Jib, Stranglethorn Vale (36.5, 34.1), quest 5148; patterns from quests 2856 and 2857. Turn in 1 Wild Leather Vest and 1 Wild Leather Helmet. Additional to the general shopping list. Choose only one specialization.",
["Peletería de escamas de dragón (opcional): nivel de personaje 40 y habilidad 225 (confirma la habilidad en el cliente). Alianza: Peter Galen, Azshara (37.4, 65.4), misión 5141. Horda: Thorkaf Dragonojo, Tierras Inhóspitas (62.6, 57.4), misión 5145. Entrega 2 petos de escórpido resistente, 2 guantes de escórpido resistente y 10 escamas de dragón desgastadas. Para fabricar los cuatro objetos: 36 cueros gruesos, 40 escamas de escórpido y 12 hilos de seda. Patrones de bandidos y ladrones de Tanaris o subasta. Compra los objetos terminados o sus reactivos, no ambos. Elige solo una especialización."]="Dragonscale Leatherworking (optional): character level 40 and skill 225 (confirm skill in game). Alliance: Peter Galen, Azshara (37.4, 65.4), quest 5141. Horde: Thorkaf Dragoneye, Badlands (62.6, 57.4), quest 5145. Turn in 2 Tough Scorpid Breastplates, 2 Tough Scorpid Gloves and 10 Worn Dragonscales. To craft the four items: 36 Thick Leather, 40 Scorpid Scale and 12 Silken Thread. Patterns from Wastewander bandits and thieves in Tanaris or the auction house. Buy finished items or their reagents, not both. Choose only one specialization.",
})
GL.AnadirIngles({
["Aprendiz: sin nivel mínimo según las guías de Forever; Oficial: habilidad 50 y nivel 10; Experto: habilidad 125 y nivel 20; Artesano: habilidad 200 y nivel 35. Aprende el rango siguiente antes de alcanzar su límite."]="Apprentice: no minimum character level according to Forever guides; Journeyman: skill 50 and level 10; Expert: skill 125 and level 20; Artisan: skill 200 and level 35. Train the next rank before reaching your cap.",
["Alianza: Simon Tanner, Ventormenta, para Oficial; Telonis, Darnassus (64.4, 21.5), para Experto; Drakk Stonehand, Tierras del Interior (13.4, 43.5), para Artesano."]="Alliance: Simon Tanner, Stormwind, for Journeyman; Telonis, Darnassus (64.4, 21.5), for Expert; Drakk Stonehand, The Hinterlands (13.4, 43.5), for Artisan.",
["Horda: Karolek, Orgrimmar, para Oficial; Una, Cima del Trueno (41.5, 42.6), para Experto; Hahrana Ironhide, Feralas (74.4, 43.1), para Artesano."]="Horde: Karolek, Orgrimmar, for Journeyman; Una, Thunder Bluff (41.5, 42.6), for Expert; Hahrana Ironhide, Feralas (74.4, 43.1), for Artisan.",
})

GL.AnadirIngles({["Sin patrón de brazales 255-260"]="No bracers pattern 255-260",["Alternativa sin brazales: fabrica por tandas; amarillo 255, verde 265, gris 275. Cantidad estimada."]="Alternative without bracers: craft in batches; yellow 255, green 265, gray 275. Estimated quantity."})

GL.AnadirIngles({
["Menos pellejos bastos 270-300"]="Fewer rugged hides 270-300",
["Sin brazales + menos pellejos"]="No bracers + fewer hides",
["Cinturón de cuero maligno"]="Wicked Leather Belt",
["Reserva cinco pellejos bastos curados para este tramo."]="Reserve five cured rugged hides for this stage.",
["Patrón 15768: botín o subasta. Comprueba que se aprende a 275 en el cliente."]="Pattern 15768: loot or auction house. Confirm that it can be learned at 275 in game.",
["Alternativa con menos pellejos: amarillo 295, verde 305, gris 315 según fuentes de Forever; fabrica por tandas. Cantidad estimada."]="Fewer hides alternative: yellow 295, green 305, gray 315 according to Forever sources; craft in batches. Estimated quantity.",
})

GL.AnadirIngles({["Peletería elemental"]="Elemental Leatherworking",["Peletería tribal"]="Tribal Leatherworking",["Peletería de escamas de dragón"]="Dragonscale Leatherworking",["Corazón de fuego"]="Heart of Fire",["Globo de agua"]="Globe of Water",["Núcleo de tierra"]="Core of Earth",["Aliento de viento"]="Breath of Wind",["Jubón de cuero salvaje"]="Wild Leather Vest",["Yelmo de cuero salvaje"]="Wild Leather Helmet",["Peto de escórpido resistente"]="Tough Scorpid Breastplate",["Guantes de escórpido resistente"]="Tough Scorpid Gloves",["Escama de dragón desgastada"]="Worn Dragonscale"})

GL.AnadirIngles({
["Receta 6325: Tharynn Bouden, Villadorada."]="Recipe 6325: Tharynn Bouden, Goldshire.",
["Receta 6325: Sewa Mistrunner, Cima del Trueno."]="Recipe 6325: Sewa Mistrunner, Thunder Bluff.",
["Receta 6328: Tharynn Bouden, Villadorada."]="Recipe 6328: Tharynn Bouden, Goldshire.",
["Receta 6328: Naal Mistrunner, Cima del Trueno."]="Recipe 6328: Naal Mistrunner, Thunder Bluff.",
})

GL.AnadirIngles({
["Receta 6330: Lindea Rabonne, Costasur, Laderas de Trabalomas."]="Recipe 6330: Lindea Rabonne, Southshore, Hillsbrad Foothills.",
["Receta 6330: Derak Nightfall, Molino Tarren, Laderas de Trabalomas; o Naal Mistrunner, Cima del Trueno."]="Recipe 6330: Derak Nightfall, Tarren Mill, Hillsbrad Foothills; or Naal Mistrunner, Thunder Bluff.",
["Cantidad estimada: cocina por tandas desde 215. Desbloquea Artesano antes de superar 225."]="Estimated quantity: cook in batches from 215. Unlock Artisan before exceeding 225.",
["Cantidad estimada: cocina por tandas, especialmente desde 160. Aprende Experto antes de superar 150."]="Estimated quantity: cook in batches, especially from 160. Learn Expert before exceeding 150.",
["Aprende Experto antes de superar 150. Cantidad estimada; cocina por tandas."]="Learn Expert before exceeding 150. Estimated quantity; cook in batches.",
})

GL.AnadirIngles({
["Sopa de pargo nocturno"]="Nightfin Soup",
["Pargo nocturno crudo"]="Raw Nightfin Snapper",
["Agua de manantial refrescante"]="Refreshing Spring Water",
["Receta 13945: Gikkix, Puerto Bonvapor, Tanaris."]="Recipe 13945: Gikkix, Steamwheedle Port, Tanaris.",
["Usa un fuego de cocina. Cocina por tandas desde 290; cantidad estimada. El filete de vigorpez requiere horno de hierro."]="Use a cooking fire. Cook in batches from 290; estimated quantity. Mightfish Steak requires an iron oven.",
["Receta 18046: Dirge Hojágil, Gadgetzan, o Truk Wildbeard, Tierras del Interior."]="Recipe 18046: Dirge Quikcleave, Gadgetzan, or Truk Wildbeard, the Hinterlands.",
["Receta 18046: Dirge Hojágil, Gadgetzan, Tanaris."]="Recipe 18046: Dirge Quikcleave, Gadgetzan, Tanaris.",
["Cantidad estimada: cocina por tandas desde 265; desde 285 la receta es verde."]="Estimated quantity: cook in batches from 265; the recipe turns green at 285.",
["Desbloqueo de Cocina Experto: Libro de cocina para expertos (16072), desde habilidad 125; precio base 1 oro."]="Unlock Expert Cooking: Expert Cookbook (16072), from skill 125; base price 1 gold.",
["Libro de cocina para expertos"]="Expert Cookbook",
["Cocina Artesano: misión 6610, Dirge Hojágil, Gadgetzan (52.6, 28.1). Nivel 35 y Cocina 225. Reserva estos objetos aparte de la fabricación."]="Artisan Cooking: quest 6610, Dirge Quikcleave, Gadgetzan (52.6, 28.1). Level 35 and Cooking 225. Reserve these items separately from crafting.",
["Huevo gigante"]="Giant Egg",
["Carne de almeja sabrosa"]="Zesty Clam Meat",
["Queso suizo de Alterac"]="Alterac Swiss",
["Pescado hasta 225 + carne"]="Fish to 225 + meat",
["Carne hasta 225 + pescado"]="Meat to 225 + fish",
["Banco conocido de este personaje: "]="Known bank of this character: ",
["última vez abierto: "]="last opened: ",
["No se ha descontado: abre el banco para contarlo."]="Not subtracted: open the bank to count it.",
["con precio de vendedor: "]="with vendor price: ",
["Coste en cobre. Tus precios (/ga precio) tienen prioridad; si no hay, se usa el precio de vendedor conocido, nunca uno de subasta inventado."]="Cost in copper. Your prices (/ga precio) come first; otherwise the known vendor price is used, never a made-up auction price.",
})
