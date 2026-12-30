-- DatosTalentos.lua (10.2.2): árboles de talentos de Forever y progresiones de leveo. Solo datos; los usa TalentosLeveo.lua.
-- Árboles y nombres: cliente 1.60.1.71619. Data from ForeverDB.net (https://foreverdb.net), GPL-3.0 con cita de la fuente.
-- ARBOL[clase][árbol] = nombre del árbol y una línea por talento: inglés|español|fila|rangos|talento que pide completo antes (su número; con /, uno de ellos).
--   Una fila necesita 5 puntos por cada fila de encima, en el mismo árbol.
-- PROGRESION[clase]["especialización|modalidad"] = puntos en orden: árbol.talento.rango al que se llega.
--   Los repartos a nivel 20, 30, 40, 50 y 60 son los que publica ForeverDB para leveo («individual») y mazmorra («grupo»); el
--   orden entre medias es el del plan de la guía. Archivo generado: no editar a mano.
local _, GL = ...
if type(GL) ~= "table" then return end
GL.DATOS_TALENTOS = { compilacion = "1.60.1.71619", ARBOL = {
WARRIOR = {
{ "Armas", [[
Improved Heroic Strike|Golpe heroico mejorado|1|3|
Deflection|Desvío|1|5|
Improved Rend|Desgarrar mejorado|1|3|
Improved Charge|Embestir mejorado|2|2|
Improved Tactical Mastery|Maestría táctica mejorada|2|3|
Improved Overpower|Abrumar mejorado|2|2|
Anger Management|Control de furia|3|1|5
Deep Wounds|Heridas profundas|3|3|3
Spearing Strike|Lanzazo|4|1|
Two-Handed Weapon Specialization|Especialización en armas de dos manos|4|3|
Impale|Clavar|4|2|8
Bloodthrill|Fragor de la sangre|5|2|
Sweeping Strikes|Golpes de barrido|5|1|
Weaponmaster|Maestro de armas|5|5|
Improved Slam|Embate mejorado|6|2|
Improved Hamstring|Seccionar mejorado|6|3|
Mortal Strike|Golpe mortal|7|1|13
]] },
{ "Furia", [[
Booming Voice|Voz retumbante|1|5|
Cruelty|Crueldad|1|5|
Lingering Rage|Ira persistente|2|5|
Unbridled Wrath|Cólera desbocada|2|5|
Furious Precision|Precisión furiosa|3|3|
Piercing Howl|Aullido penetrante|3|1|
Blood Craze|Manía sangrienta|3|3|
Enrage|Enfurecer|3|5|
Dual Wield Specialization|Especialización en doble empuñadura|4|5|
Reckless Swings|Golpes temerarios|4|1|
Improved Execute|Ejecutar mejorado|4|2|
Improved Berserker Rage|Ira rabiosa mejorada|5|2|
Death Wish|Deseo de la Muerte|5|1|
Gore Drinker|Bebedor de entrañas|5|2|7
Improved Intercept|Intercepción mejorada|5|2|
Improved Whirlwind|Torbellino mejorado|6|2|
Flurry|Aluvión|6|3|
Bloodthirst|Sed de sangre|7|1|13
]] },
{ "Protección", [[
Improved Bloodrage|Sanguinario mejorado|1|2|
Shield Specialization|Especialización en escudos|1|5|
Iron Will|Voluntad férrea|1|3|
Anticipation|Anticipación|2|5|
Improved Revenge|Revancha mejorada|2|3|
Improved Thunder Clap|Trueno mejorado|2|3|
Last Stand|Última posición|3|1|
Master of Defense|Maestro de defensa|3|2|2
Improved Disarm|Desarmar mejorado|3|3|
Defiance|Desafío|3|3|
Improved Sunder Armor|Hender armadura mejorado|4|3|
Vanguard|Vanguardia|4|1|
Improved Shield Bash|Azote de escudo mejorado|4|2|
Improved Shield Wall|Muro de escudo mejorado|5|2|
Concussion Blow|Golpe de concusión|5|1|
Focused Rage|Ira enfocada|5|3|
Bastion|Bastión|6|5|
Shield Slam|Embate con escudo|7|1|15
]] },
},
PALADIN = {
{ "Sagrado", [[
Spiritual Focus|Enfoque espiritual|1|5|
Divine Strength|Fuerza divina|1|5|
Healing Light|Luz curativa|2|3|
Reverence|Reverencia|2|2|
Improved Seals|Sellos mejorados|2|5|
Purifying Power|Poder purificador|2|2|
Divine Favor|Favor divino|3|1|
Illumination|Iluminación|3|5|4
Holy Conduit|Conducto Sagrado|3|2|
Divine Precision|Precisión divina|4|2|
Infusion of Light|Infusión de Luz|4|2|
Oath of Light|Juramento de luz|4|1|
Consecrated Ground|Suelo consagrado|5|2|
Holy Shock|Choque Sagrado|5|1|
Boundless Light|Luz sin límites|5|2|14
Holy Power|Poder Sagrado|6|5|
Light's Vigil|Vigilia de la Luz|7|1|14
]] },
{ "Protección", [[
Divine Intellect|Intelecto divino|1|5|
Redoubt|Baluarte|1|5|
Precision|Precisión|2|3|
Guardian's Favor|Favor del Guardián|2|2|
Sacred Duty|Deber sagrado|2|2|
Templar's Bulwark|Baluarte de templario|3|1|
Improved Hammer of Justice|Martillo de justicia mejorado|3|3|
Shield Specialization|Especialización en escudos|3|2|2
Toughness|Dureza|3|5|
Swift Judgement|Juicio presto|4|1|6
Improved Righteous Fury|Furia justa mejorada|4|3|
Anticipation|Anticipación|4|5|
Stoicism|Estoicismo|5|2|
Holy Shield|Escudo Sagrado|5|1|
Reckoning|La hora de la verdad|5|5|
Iron Creed|Credo férreo|6|3|
Shieldsworn|Juramento de escudo|7|1|14
]] },
{ "Reprensión", [[
Deflection|Desvío|1|5|
Benediction|Oración|1|5|
Improved Judgement|Sentencia mejorada|2|2|
Conviction|Convicción|2|3|
Sanctified Judgement|Sentencia santificada|2|3|
Vindication|Reivindicación|3|3|
Unyielding Faith|Fe implacable|3|2|
Seal of Command|Sello de orden|3|1|
Pursuit of Justice|Búsqueda de justicia|3|2|
Eye for an Eye|Ojo por ojo|4|2|
Sacred Arbiter|Enjuiciador Sagrado|4|1|
Two-Handed Weapon Specialization|Especialización en armas de dos manos|4|3|
Turn Evil|Ahuyentar el mal|5|2|
Repentance|Arrepentimiento|5|1|
Vengeance|Venganza|5|3|8
Champion of the Light|Campeón de la Luz|6|5|
Unsealed Wrath|Cólera desellada|7|1|14
]] },
},
HUNTER = {
{ "Bestias", [[
Deadly Aspects|Aspectos letales|1|5|
Endurance Training|Entrenamiento en aguante|1|5|
Focused Fire|Fuego enfocado|2|2|
Improved Aspect of the Monkey|Aspecto del Mono mejorado|2|3|
Improved Revive Pet|Revivir mascota mejorado|2|2|
Pathfinding|Encontrar camino|3|2|
Bestial Swiftness|Rapidez de bestias|3|1|
Unleashed Fury|Furia desatada|3|5|
Improved Mend Pet|Sanar mascota mejorado|4|2|
Ferocity|Ferocidad|4|5|
Summon Hawk|Invocar halcón|4|1|
Spirit Bond|Vínculo de espíritu|5|2|
Intimidation|Intimidación|5|1|7/16
Bestial Discipline|Disciplina de bestias|5|2|
Frenzy|Frenesí|6|5|10
Bestial Wrath|Ira de bestias|7|1|13
]] },
{ "Puntería", [[
Hawk Eye|Ojo de águila|1|3|
Improved Concussive Shot|Disparo de concusión mejorado|1|5|
Lethal Attacks|Ataques letales|1|5|
Improved Stings|Picaduras mejoradas|2|3|
Efficiency|Eficacia|2|5|
Careful Aim|Afinar la puntería|2|5|
Rapid Killing|Matanza rápida|3|2|
Improved Arcane Shot|Disparo Arcano mejorado|3|5|
Lone Wolf|Lobo solitario|3|1|
Trueshot Aura|Aura de disparo certero|4|1|
Mortal Shots|Disparos mortales|4|5|6
Rapid Recuperation|Recuperación rápida|5|2|7
Barrage|Aluvión|5|3|
Scatter Shot|Disparo disperso|5|1|
Ranged Weapon Specialization|Especialización en armas a distancia|6|5|
Sniper Shot|Disparo de francotirador|7|1|10
]] },
{ "Supervivencia", [[
Improved Tracking|Rastreo mejorado|1|5|
Deflection|Desvío|1|5|
Entrapment|Atrapamiento|2|5|
Savage Strikes|Golpes salvajes|2|2|
Survivalist|Sobrevividor|2|5|
Improved Wing Clip|Cortar alas mejorado|2|3|
Clever Traps|Trampas inteligentes|3|2|
Surefooted|Pies de plomo|3|3|
Deterrence|Disuasión|3|1|
Survival Tactics|Tácticas de supervivencia|4|2|
Predator's Edge|Filo de depredador|4|5|
Counterattack|Contraataque|4|1|9
Resourcefulness|Ingenio|5|2|
Expose Prey|Exponer presa|5|2|
Survivalist's Discipline|Disciplina de superviviente|5|2|
Strider Kick|Patada de zancudo|5|1|
Lightning Reflexes|Reflejos de relámpago|6|5|
Lacerating Strikes|Golpes lacerantes|7|1|14
]] },
},
ROGUE = {
{ "Asesinato", [[
Improved Gouge|Incapacitación mejorada|1|3|
Remorseless Attacks|Ataques implacables|1|2|
Malice|Maldad|1|5|
Ruthlessness|Crueldad|2|3|
Improved Expose Armor|Exponer armadura mejorado|2|2|
Improved Slice and Dice|Hacer picadillo mejorado|2|3|
Vigor|Vigor|3|2|
Blood Splatter|Salpicadura de sangre|3|1|
Lethality|Letalidad|3|2|3
Vile Poisons|Venenos inmundos|4|5|
Cold Blood|Sangre fría|4|1|
Improved Poisons|Venenos mejorados|4|5|
Relentless Strikes|Golpes despiadados|5|5|
Venom|Veneno|5|1|
Improved Kidney Shot|Golpe a los riñones mejorado|5|2|
Seal Fate|Sello del destino|6|3|
Mutilate|Mutilar|7|1|14
]] },
{ "Combate", [[
Coup de Grace|Golpe de gracia|1|3|
Efficient Strikes|Golpes eficientes|1|2|
Lightning Reflexes|Reflejos de relámpago|1|5|
Puncturing Wounds|Heridas punzantes|2|3|
Deflection|Desvío|2|3|
Precision|Precisión|2|3|
Improved Sprint|Correr mejorado|2|2|
Endurance|Robustez|3|2|
Riposte|Estocada|3|1|5
Composure|Compostura|3|2|
Improved Kick|Patada mejorada|4|2|
Flawless Execution|Ejecución impecable|4|1|
Weapon Expertise|Experiencia con armas|4|2|6
Aggression|Agresión|4|3|
Dual Wield Specialization|Especialización en doble empuñadura|5|2|
Blade Flurry|Ráfaga con espada|5|1|
Hack and Slash|Cortar y rebanar|5|5|
Flash of Steel|Destello de acero|6|5|
Adrenaline Rush|Subidón de adrenalina|7|1|16
]] },
{ "Sutileza", [[
Setup|Establecer|1|3|
Master of Deception|Maestro de la decepción|1|3|
Opportunity|Oportunidad|1|5|
Dirty Deeds|Trabajos sucios|2|2|
Camouflage|Camuflaje|2|3|
Improved Ambush|Emboscada mejorada|2|3|
Dirty Tricks|Jugarretas|2|2|
Initiative|Iniciativa|3|3|
Premeditation|Premeditación|3|1|
Serrated Blades|Espadas dentadas|3|3|
Elusiveness|Elusión|4|2|
Ghostly Strike|Golpe fantasmal|4|1|
Quick Getaway|Evasión rápida|4|2|7
Heightened Senses|Sentidos agudizados|5|2|
Preparation|Preparación|5|1|
Hemorrhage|Hemorragia|5|1|10
Boot Knife|Cuchillo de bota|6|5|
Death Mark|Marca de muerte|7|1|15
]] },
},
PRIEST = {
{ "Disciplina", [[
Power in Light|Poder en la Luz|1|5|
Wand Specialization|Especialización en varitas|1|2|
Twin Disciplines|Disciplinas gemelas|1|5|
Silent Resolve|Resolución silenciosa|2|3|
Holy Precision|Precisión Sagrada|2|3|
Mental Strength|Fuerza mental|2|5|
Martyrdom|Martirio|2|2|
Mental Agility|Agilidad mental|3|3|
Inner Focus|Enfoque interno|3|1|
Improved Power Word: Shield|Poder de la palabra mejorado: escudo|3|3|
Meditation|Meditación|3|3|
Improved Inner Fire|Fuego interno mejorado|4|3|
Improved Mana Burn|Quemar maná mejorado|4|2|
Soul Warding|Amparo de alma|4|1|10
Penance|Penitencia|5|1|
Renewed Hope|Esperanza renovada|5|5|14
Divine Aegis|Égida divina|6|3|
Power Infusion|Infusión de poder|7|1|15
]] },
{ "Sagrado", [[
Twilight Focus|Enfoque crepuscular|1|3|
Improved Renew|Renovar mejorado|1|3|
Holy Specialization|Especialización Sagrada|1|5|
Spell Warding|Custodia de hechizos|2|5|
Divine Fury|Furia divina|2|5|
Holy Nova|Nova Sagrada|3|1|
Blessed Recovery|Recuperación bendita|3|3|
Inspiration|Inspiración|3|3|
Holy Reach|Alcance Sagrado|4|2|
Improved Healing|Curación mejorada|4|3|
Searing Light|Luz abrasadora|4|2|5
Holy Binding|Vinculación sagrada|4|1|
Litany of Light|Letanía de la Luz|5|2|
Spirit of Redemption|Espíritu de redencción|5|1|
Spiritual Guidance|Guía espiritual|5|5|
Spiritual Healing|Curación espiritual|6|3|
Prayer of Mending|Rezo de alivio|7|1|14
]] },
{ "Sombra", [[
Shadow Focus|Enfoque de las Sombras|1|5|
Blackout|Desmayo|1|5|
Spirit Tap|Transfusión de espíritu|1|5|
Improved Mind Blast|Explosión mental mejorada|2|5|
Improved Shadow Word: Pain|Palabra de las Sombras: dolor mejorada|2|2|
Shadow Reach|Alcance de las Sombras|2|2|
Improved Psychic Scream|Alarido psíquico mejorado|3|2|2
Mind Flay|Despelleje mental|3|1|
Improved Mind Flay|Tortura mental mejorada|3|2|8
Dark Inspiration|Inspiración macabra|4|5|
Vampiric Embrace|Unirse a vampírica|4|1|
Shadow Weaving|Tejido de las Sombras|4|3|
Silence|Silencio|5|1|
Devouring Contagion|Contagio devorador|5|2|
Early Demise|Muerte prematura|6|2|
Darkness|Oscuridad|6|5|
Shadowform|Forma de las Sombras|7|1|11
]] },
},
SHAMAN = {
{ "Elemental", [[
Convection|Convección|1|5|
Concussion|Concusión|1|5|
Elemental Devastation|Devastación elemental|2|3|
Reverberation|Reverberación|2|5|
Elemental Alacrity|Prontitud elemental|2|3|
Call of Flame|Llamada de la llama|2|3|
Elemental Focus|Enfoque elemental|3|1|
Elemental Warding|Custodia elemental|3|3|
Trial by Fire|Prueba de fuego|4|2|
Eye of the Storm|Ojo de la tormenta|4|3|
Earthbound|Vinculado a la tierra|4|1|
Elemental Reach|Alcance elemental|5|2|
Call of Thunder|Llamada del trueno|5|1|
Lightning Overload|Sobrecarga de relámpagos|5|3|5
Elemental Fury|Furia elemental|6|5|14
Lightning Mastery|Maestría de Relámpago|7|1|13
]] },
{ "Mejora", [[
Earth's Grasp|Garra de la Tierra|1|2|
Thundering Strikes|Golpes de trueno|1|5|
Ancestral Knowledge|Conocimiento ancestral|1|5|
Guardian Totems|Tótems del Guardián|2|2|
Mental Dexterity|Maña mental|2|3|
Improved Lightning Shield|Escudo de relámpagos mejorado|2|3|
Elemental Weapons|Armas elementales|3|3|
Shamanistic Focus|Enfoque chamanístico|3|1|
Anticipation|Anticipación|3|3|
Toughness|Dureza|4|5|
Flurry|Aluvión|4|5|5
Stormstrike|Golpe de tormenta|4|1|
Improved Ghost Wolf|Lobo fantasmal mejorado|4|2|
Spirit Weapons|Armas de espíritu|5|1|
Mental Quickness|Presura mental|5|2|
Improved Stormstrike|Golpe de tormenta mejorado|5|2|12
Maelstrom Weapon|Arma vorágine|6|5|
Rage of the Farseer|Ira del clarividente|7|1|15
]] },
{ "Restauración", [[
Improved Healing Wave|Onda de curación mejorada|1|5|
Tidal Focus|Enfoque de las mareas|1|5|
Mindfulness|Conciencia|2|3|
Natural Grace|Gracia natural|2|3|
Totemic Focus|Enfoque totémico|2|5|
Improved Reincarnation|Reencarnación mejorada|2|2|
Ancestral Healing|Curación ancestral|3|3|
Healing Focus|Enfoque curativo|3|3|
Water Shield|Escudo de agua|3|1|
Tidal Mastery|Maestría de las mareas|4|5|
Restorative Totems|Tótens restauradores|4|5|
Mana Tide Totem|Tótem de marea de maná|4|1|
Healing Way|Forma curativa|5|3|
Nature's Swiftness|Rapidez de la Naturaleza|5|1|
Purification|Purificación|6|5|
Riptide|Mareas vivas|7|1|13
]] },
},
MAGE = {
{ "Arcano", [[
Wand Specialization|Especialización en varitas|1|2|
Improved Channeling|Canalización mejorada|1|5|
Arcane Resilience|Recuperación Arcana|1|3|
Arcane Subtlety|Sutileza Arcana|2|2|
Magic Absorption|Absorción mágica|2|2|
Arcane Concentration|Concentración Arcana|2|5|
Missile Barrage|Tromba de misiles|2|2|
Arcane Geometry|Geometría Arcana|3|2|
Arcane Impact|Impacto Arcano|3|3|
Arcane Blast|Explosión Arcana|3|1|
Arcane Shielding|Protección Arcana|4|2|
Improved Counterspell|Contrahechizo mejorado|4|2|
Arcane Meditation|Meditación Arcana|4|3|6
Arcane Wrath|Cólera Arcana|4|1|10
Presence of Mind|Presencia mental|5|1|
Arcane Mind|Mente Arcana|5|5|
Arcane Instability|Inestabilidad Arcana|6|3|
Arcane Power|Poder Arcano|7|1|15
]] },
{ "Fuego", [[
Incineration|Incineración|1|5|
Accelerant|Acelerante|1|5|
Ignite|Ignición|2|5|
Flame Throwing|Lanzallamas|2|2|
Impact|Impacto|2|3|
Burning Soul|Alma ardiente|3|3|
Improved Flamestrike|Fogonazo mejorado|3|3|
Pyroblast|Piroexplosión|3|1|
Improved Fire Blast|Explosión de Fuego mejorada|3|2|
Improved Scorch|Chamuscar mejorado|4|3|
Improved Fire Ward|Custodia de Fuego mejorada|4|2|
Heating Up|Calentamiento|4|1|8
Master of Elements|Maestro de los elementos|4|3|
Critical Mass|Masa crítica|5|3|
Blast Wave|Ola explosiva|5|1|
Fire Power|Poder de Fuego|6|3|
Combustion|Combustión|7|1|14
]] },
{ "Escarcha", [[
Frost Warding|Custodia de Escarcha|1|2|
Improved Frostbolt|Descarga de Escarcha mejorada|1|5|
Precision|Precisión|1|3|
Ice Shards|Fragmentos de hielo|2|5|
Frostbite|Mordiescarcha|2|3|
Improved Frost Nova|Nova de Escarcha mejorada|2|2|
Permafrost|Escarcha permanente|2|3|
Frost Channeling|Canalización de Escarcha|3|3|
Improved Blizzard|Ventisca mejorada|3|3|
Ice Lance|Lanza de hielo|3|1|
Arctic Reach|Alcance ártico|4|2|
Ice Block|Bloqueo de hielo|4|1|
Shatter|Trizar|4|3|
Improved Cone of Cold|Cono de frío mejorado|5|3|
Cold Snap|Mordedura helada|5|1|
Fingers of Frost|Dedos de Escarcha|5|2|10
Winter's Chill|Escalofrío del invierno|6|5|
Ice Barrier|Barrera de hielo|7|1|15
]] },
},
WARLOCK = {
{ "Aflicción", [[
Improved Life Tap|Transfusión de  vida mejorada|1|2|
Suppression|Supresión|1|5|
Improved Corruption|Corrupción mejorado|1|5|
Grim Reach|Alcance macabro|2|2|
Soul Harvest|Cosecha de almas|2|2|
Improved Drains|Drenajes mejorados|2|3|
Improved Bane of Agony|Terror de agonía mejorado|3|2|
Fel Concentration|Concentración vil|3|3|
Amplify Curse|Amplificar maldición|3|1|
Pandemic|Pandemia|3|3|
Malevolence|Malevolencia|4|5|
Nightfall|Ocaso|4|2|
Curse of Exhaustion|Maldición de agotamiento|4|1|9
Siphon Life|Succionar vida|5|1|
Soul Siphon|Succión de alma|5|3|
Shadow Mastery|Maestría de las Sombras|6|5|
Wrack|Arruinar|7|1|14
]] },
{ "Demonología", [[
Improved Health Funnel|Cauce de salud mejorado|1|2|
Improved Imp|Diablillo mejorado|1|3|
Demonic Embrace|Abrazo demoníaco|1|5|
Unholy Power|Poder profano|1|5|
Demonic Aegis|Égida demoníaca|2|2|
Improved Voidwalker|Abisario mejorado|2|3|
Fel Vitality|Vitalidad vil|2|3|
Demonic Energies|Energías demoníacas|2|2|
Improved Sayaad|Sayaad mejorado|3|3|
Demonic Sacrifice|Sacrificio demoníaco|3|1|
Master Summoner|Maestro invocador|3|2|
Decimation|Exterminio|4|2|
Fel Domination|Dominio de lo maldito|4|1|11
Demonic Brand|Marca demoníaca|4|3|
Improved Felhunter|Manáfago mejorado|5|3|
Soul Link|Vínculo de alma|5|1|10
Demonic Knowledge|Conocimiento demoníaco|5|3|
Master Demonologist|Maestro demonogista|6|5|
Demonic Pact|Pacto demoníaco|7|1|16
]] },
{ "Destrucción", [[
Destructive Reach|Alcance destructivo|1|2|
Improved Shadow Bolt|Descarga de Sombras mejorada|1|5|
Bane|Aterrar|1|5|
Molten Skin|Piel de arrabio|2|5|
Cataclysm|Cataclismo|2|3|
Aftermath|Secuelas|2|5|
Ruin|Ruina|3|5|
Shadowburn|Quemadura de las Sombras|3|1|
Intensity|Intensidad|4|3|
Agonizing Flames|Llamas agonizantes|4|3|
Conflagrate|Conflagrar|4|1|
Pyroclasm|Piroclasma|5|2|9
Bane of Havoc|Terror de caos|5|1|
Fire and Brimstone|Fuego y azufre|5|3|11
Shadow and Flame|Sombras y llamas|6|5|
Incinerate|Incinerar|7|1|13
]] },
},
DRUID = {
{ "Equilibrio", [[
Starlight Wrath|Cólera de luz estelar|1|5|
Genesis|Génesis|1|5|
Moonglow|Brillo lunar|2|3|
Moon and Stars|Luna y estrellas|2|2|
Nature's Majesty|Majestuosidad de la naturaleza|2|2|
Nature's Reach|Alcance de la naturaleza|2|2|
Improved Entangling Roots|Enredaderas|3|3|
Nature's Splendor|Esplendor de la naturaleza|3|1|5
Insect Swarm|Enjambre de insectos|4|1|
Vengeance|Venganza|4|5|4
Improved Starfire|Fuego estelar mejorado|4|2|
Overgrowth|Sobrecrecimiento|5|2|
Nature's Grace|Gracia de la naturaleza|5|1|
Eclipse|Eclipse|5|3|
Dreamstate|Estado onírico|6|5|
Moonkin Form|Forma de lechúcico lunar|7|1|
]] },
{ "Combate feral", [[
Ferocity|Ferocidad|1|5|
Furor|Furor|1|5|
Feral Swiftness|Presteza feral|2|2|
Feral Instinct|Instinto feral|2|3|
Brutal Impact|Impacto brutal|2|2|
Thick Hide|Pellejo grueso|2|3|
Shredding Attacks|Ataques trituradores|3|3|
Savage Fury|Furia salvaje|3|2|
Feral Charge|Carga feral|3|1|
Sharpened Claws|Garras afiladas|3|2|
Predatory Strikes|Golpes depredadores|4|3|
Lacerate|Lacerar|4|1|8
Predatory Discipline|Disciplina depredadora|4|1|
Blood Frenzy|Frenesí sangriento|4|2|10
Leader of the Pack|Líder de la manada|5|1|
Natural Instinct|Instinto natural|5|2|
Rend and Tear|Desgarrar y rasgar|6|5|11
Natural Reaction|Reacción natural|6|5|
Primal Bite|Mordisco primigenio|7|1|15
Shifting Power|Poder cambiante|7|1|13
]] },
{ "Restauración", [[
Nature's Focus|Enfoque de la naturaleza|1|5|
Heart of the Wild|Corazón de lo Salvaje|1|5|
Naturalist|Naturalista|2|5|
Reflection|Refracción|2|3|
Natural Shapeshifter|Metamorfosis natural|2|3|
Subtlety|Sutileza|3|3|
Gift of Nature|Regalo de la Naturaleza|3|5|
Bloom|Floración|3|1|
Tranquil Spirit|Espíritu sosegado|4|5|
Improved Rejuvenation|Rejuvenecimiento mejorado|4|3|
Swiftmend|Arreglo rápido|4|1|
Nature's Swiftness|Rapidez de la Naturaleza|5|1|3
Living Spirit|Espíritu vivo|5|3|
Improved Tranquility|Tranquilidad mejorada|5|2|
Improved Regrowth|Recrecimiento mejorado|6|5|10
Wild Growth|Crecimiento salvaje|7|1|13
]] },
},
}, PROGRESION = {
WARRIOR = {
["Armas|individual"] = "1.1.3 1.2.2 1.5.3 1.4.2 1.7.1 1.3.3 1.8.1 1.6.2 1.10.3 1.13.1 1.8.3 1.14.5 1.15.2 1.17.1 1.11.2 1.12.2 2.2.5 1.2.4 2.4.5 2.7.3 2.6.1",
["Armas|grupo"] = "1.3.3 1.1.3 1.5.3 1.6.1 1.7.1 1.8.3 1.6.2 1.10.3 1.11.2 1.13.1 1.12.2 1.14.5 1.15.2 1.17.1 2.2.5 2.4.5 2.1.5 2.10.1 2.3.2 2.11.2",
["Furia|individual"] = "2.2.5 2.4.5 2.6.1 2.7.3 2.8.5 2.3.1 2.13.1 2.1.2 2.12.2 2.17.3 2.16.2 2.18.1 2.11.2 2.14.2 1.1.3 2.1.5 2.10.1 1.2.2 1.5.3 2.3.2 1.4.2 1.7.1",
["Furia|grupo"] = "2.2.5 2.4.5 2.5.3 2.1.2 2.9.4 2.10.1 2.13.1 2.9.5 2.11.2 2.1.3 2.17.3 2.16.2 2.18.1 2.8.5 1.2.2 1.1.3 1.5.3 2.1.5 1.4.2 1.7.1 2.12.2",
["Protección|individual"] = "3.2.5 3.1.2 3.5.3 3.8.2 3.7.1 3.4.3 3.12.1 3.9.3 3.15.1 3.16.3 3.4.4 3.17.5 3.18.1 3.6.3 3.14.2 3.4.5 1.2.1 1.1.3 1.2.5 1.5.3 1.4.2 1.7.1",
["Protección|grupo"] = "3.2.5 3.1.2 3.6.3 3.8.2 3.5.1 3.7.1 3.10.3 3.11.3 3.16.3 3.5.3 3.15.1 3.17.4 3.18.1 3.14.2 3.17.5 3.4.5 1.2.5 1.1.3 1.5.3 1.7.1",
},
PALADIN = {
["Reprensión|individual"] = "3.2.5 3.3.2 3.4.3 3.8.1 3.5.3 3.9.2 3.11.1 3.12.3 3.15.3 3.14.1 3.7.1 3.16.5 3.17.1 1.2.5 1.5.5 1.3.3 1.4.2 1.6.2 1.7.1 1.9.2",
["Reprensión|grupo"] = "3.2.5 3.5.2 3.4.3 3.8.1 3.3.2 3.5.3 3.7.2 3.11.1 3.12.3 3.15.3 3.9.1 3.14.1 3.16.5 3.17.1 1.2.5 1.5.5 3.9.2 1.4.2 1.6.2 1.7.1 1.9.2 1.10.2",
["Sagrado|individual"] = "1.2.5 1.5.5 1.9.2 1.3.3 1.4.2 1.7.1 1.10.2 1.14.1 3.2.5 3.4.3 1.13.2 3.3.2 1.6.2 1.16.5 1.17.1 3.5.3 3.7.2 3.8.1 3.9.2 3.10.1 3.11.1",
["Sagrado|grupo"] = "1.1.5 1.3.3 1.4.2 1.7.1 1.8.5 1.12.1 1.11.2 1.6.1 1.14.1 1.15.2 1.6.2 1.10.1 1.16.5 1.17.1 2.1.2 3.2.5 3.4.3 1.9.2 2.1.5 2.4.2 2.5.2 1.10.2",
["Protección|individual"] = "2.2.5 2.3.3 2.5.2 2.8.2 2.9.3 2.11.3 2.12.2 2.14.1 2.6.1 2.9.5 2.12.3 2.15.2 2.16.3 2.17.1 2.12.5 2.15.5 2.1.5 2.10.1 1.2.2 2.4.2 2.7.3 2.13.2",
["Protección|grupo"] = "2.2.5 2.3.3 2.5.2 2.6.1 2.8.2 2.9.2 2.10.1 2.11.3 2.12.1 2.14.1 2.9.5 2.12.4 2.16.3 2.17.1 2.12.5 2.15.5 2.1.2 2.13.2 3.1.2 2.1.5 2.4.2 2.7.3",
},
HUNTER = {
["Bestias|individual"] = "1.1.3 1.2.5 1.3.2 1.8.5 1.1.5 1.10.2 1.11.1 1.14.2 1.7.1 1.10.5 1.13.1 1.15.1 1.12.2 1.16.1 1.15.5 2.3.5 2.5.5 2.6.5 2.10.1",
["Bestias|grupo"] = "1.1.5 1.3.2 1.2.3 1.8.5 1.10.4 1.11.1 1.14.2 1.7.1 1.10.5 1.13.1 1.15.5 1.16.1 2.3.5 2.6.5 1.2.5 2.5.5 2.10.1 1.9.2",
["Puntería|individual"] = "2.3.5 2.5.5 2.7.2 2.6.5 2.10.1 2.11.2 2.12.2 2.11.5 2.15.5 2.16.1 2.13.3 2.4.2 2.8.5 1.1.5 1.2.2 1.3.2 2.4.3",
["Puntería|grupo"] = "2.3.5 2.6.5 2.7.2 2.5.3 2.10.1 2.11.4 2.12.2 2.11.5 2.13.2 2.15.5 2.16.1 2.13.3 3.1.5 2.5.5 2.8.4 3.5.5 3.8.3",
["Supervivencia|individual"] = "3.1.5 3.4.2 3.5.3 3.9.1 3.5.5 3.8.3 3.11.4 3.16.1 3.14.2 3.13.2 3.17.5 3.18.1 3.11.5 2.3.5 3.2.3 3.12.1 3.15.2 1.1.5 2.5.3",
["Supervivencia|grupo"] = "3.1.5 3.4.2 3.5.3 3.7.2 3.9.1 3.8.3 3.11.4 3.16.1 3.11.5 3.14.2 3.13.1 3.17.5 3.18.1 3.5.5 3.13.2 3.15.2 2.3.5 1.1.5 2.5.5",
},
ROGUE = {
["Combate|individual"] = "2.2.2 2.1.3 2.6.3 2.3.2 2.8.2 2.5.3 2.9.1 2.12.1 2.14.3 2.16.1 2.15.2 2.17.2 2.18.5 2.19.1 2.13.2 2.17.5 1.3.5 1.4.3 1.6.3 1.9.2 1.2.2",
["Combate|grupo"] = "2.2.2 2.1.3 2.6.3 2.4.3 2.8.2 2.3.2 2.12.1 2.14.3 2.13.1 2.16.1 2.13.2 2.15.2 2.17.1 2.18.5 2.19.1 2.17.3 1.3.5 1.6.3 2.17.5 1.4.3 1.7.2 1.9.2 2.11.1",
["Asesinato|individual"] = "1.3.5 1.4.3 1.2.2 1.9.2 1.6.1 1.7.2 1.11.1 1.12.4 1.14.1 1.13.5 1.16.3 1.12.5 1.17.1 1.10.5 2.1.3 2.3.2 2.6.3 2.4.3 2.8.2 1.15.2",
["Asesinato|grupo"] = "1.3.5 1.4.3 1.6.2 1.9.2 1.6.3 1.7.2 1.11.1 1.12.4 1.14.1 1.13.5 1.16.3 1.12.5 1.17.1 1.10.2 2.1.3 2.3.2 2.4.3 1.10.5 2.6.3 1.2.2 1.5.2",
["Sutileza|individual"] = "3.3.5 3.6.3 3.5.2 3.9.1 3.10.3 3.8.3 3.12.1 3.1.2 3.16.1 3.4.1 3.15.1 3.5.3 3.1.3 3.17.5 3.18.1 2.2.2 2.1.3 2.6.3 2.3.2 1.3.5 1.4.3 1.2.2",
["Sutileza|grupo"] = "3.3.5 3.6.3 3.7.2 3.10.3 3.8.3 3.9.1 3.12.1 3.11.2 3.16.1 3.15.1 3.5.3 3.17.5 3.18.1 2.1.3 2.3.2 2.6.2 2.4.3 2.2.1 2.6.3 1.3.5 1.6.3",
},
PRIEST = {
["Sombra|individual"] = "3.3.5 3.5.2 3.6.2 3.1.1 3.8.1 3.4.5 3.11.1 3.12.3 3.14.2 3.1.2 3.9.2 3.16.5 3.17.1 3.1.5 3.15.2 3.10.5 3.13.1 1.3.2 3.2.5 3.7.2",
["Sombra|grupo"] = "3.1.5 3.5.2 3.4.3 3.8.1 3.6.2 3.9.2 3.11.1 3.12.3 3.4.4 3.13.1 3.4.5 3.10.3 3.16.5 3.17.1 3.3.5 3.14.2 3.15.1 3.10.5 3.15.2 1.3.5 1.6.4",
["Sagrado|individual"] = "2.3.2 2.1.3 2.5.5 2.6.1 2.3.5 2.7.3 2.9.2 2.11.2 2.15.5 1.1.5 1.3.2 1.5.3 1.11.2 1.8.3 1.3.5 1.6.5 1.9.1 1.11.3",
["Sagrado|grupo"] = "2.3.2 2.2.3 2.5.5 2.6.1 2.3.5 2.8.2 2.10.3 2.12.1 2.13.2 2.14.1 2.15.5 2.16.2 2.17.1 2.8.3 2.16.3 1.3.5 1.6.5 1.9.1 1.11.3 1.8.3 1.4.1",
["Disciplina|individual"] = "1.2.2 1.3.3 1.1.5 1.10.3 1.11.3 1.8.2 1.5.2 1.15.1 1.3.5 1.6.3 1.9.1 1.8.3 1.14.1 1.5.3 1.18.1 1.6.5 1.17.3 3.3.5 3.1.3 3.5.2 1.7.2 1.12.3",
["Disciplina|grupo"] = "1.3.5 1.6.3 1.4.2 1.9.1 1.10.3 1.11.3 1.8.2 1.14.1 1.15.1 1.6.5 1.8.3 1.16.5 1.4.3 1.18.1 1.17.3 2.3.5 2.2.2 2.5.5 2.8.3 2.10.2",
},
SHAMAN = {
["Mejora|individual"] = "2.2.5 2.3.2 2.5.3 2.8.1 2.3.3 2.7.3 2.12.1 2.13.2 2.11.5 2.15.2 2.17.5 2.18.1 2.9.3 2.16.2 2.10.5 2.3.5 2.14.1 3.2.4 2.6.3",
["Mejora|grupo"] = "2.2.5 2.3.2 2.5.3 2.8.1 2.3.3 2.7.3 2.12.1 2.11.4 2.14.1 2.11.5 2.16.1 2.15.2 2.17.5 2.18.1 2.3.5 2.16.2 3.2.5 2.10.5 1.2.5 2.4.2",
["Elemental|individual"] = "1.2.2 1.1.5 1.6.3 1.7.1 1.2.5 1.5.3 1.10.2 1.11.1 1.14.3 1.10.3 1.13.1 1.15.5 1.16.1 1.12.2 2.2.5 1.4.5 1.8.3 3.2.5",
["Elemental|grupo"] = "1.2.5 1.1.2 1.5.1 1.6.3 1.1.5 1.5.3 1.7.1 1.10.1 1.9.2 1.14.3 1.13.1 1.12.1 1.15.5 1.16.1 1.12.2 3.2.5 2.2.5 1.10.3 2.3.2 1.4.5",
["Restauración|individual"] = "3.2.5 3.3.3 3.5.2 3.9.1 3.8.2 3.6.2 3.10.5 3.14.1 3.8.3 3.13.3 3.15.5 3.16.1 3.5.5 3.1.2 2.2.5 3.7.3 3.1.5 2.3.1 2.5.3",
["Restauración|grupo"] = "3.2.2 3.1.5 3.3.3 3.9.1 3.2.3 3.8.1 3.4.2 3.12.1 3.10.4 3.13.3 3.2.4 3.10.5 3.15.5 3.16.1 3.2.5 3.5.1 3.8.2 3.14.1 3.4.3 3.11.5 3.5.5 3.7.3 3.8.3 3.6.2",
},
MAGE = {
["Escarcha|individual"] = "3.2.5 3.5.3 3.6.2 3.10.1 3.8.3 3.9.1 3.13.3 3.12.1 3.11.1 3.16.2 3.4.5 3.15.1 3.14.2 3.18.1 3.3.3 3.11.2 3.7.3 3.9.3 3.14.3 3.17.5 3.1.2 2.1.3",
["Escarcha|grupo"] = "3.3.3 3.2.5 3.4.2 3.10.1 3.4.4 3.8.3 3.13.3 3.9.1 3.16.2 3.4.5 3.11.2 3.15.1 3.17.4 3.18.1 3.17.5 3.1.2 3.6.2 3.9.3 3.14.3 1.2.5 1.6.3 1.7.2",
["Arcano|individual"] = "1.2.5 1.6.5 1.10.1 1.7.1 1.9.3 1.13.3 1.8.2 1.15.1 1.14.1 1.16.5 1.17.3 1.18.1 1.7.2 1.4.2 1.11.2 1.1.2 1.3.3 3.3.1 2.1.5 1.5.2 1.12.2",
["Arcano|grupo"] = "1.2.5 1.6.3 1.4.2 1.10.1 1.6.5 1.7.1 1.9.3 1.13.3 1.15.1 1.14.1 1.16.5 1.17.3 1.18.1 1.7.2 1.8.2 3.3.3 2.1.5 1.5.2 1.11.2 1.3.3 1.12.2",
["Fuego|individual"] = "2.2.5 2.3.3 2.1.2 2.8.1 2.3.5 2.1.3 2.9.2 2.12.1 2.13.3 2.15.1 2.14.3 2.6.1 2.16.3 2.1.5 2.17.1 2.4.2 2.5.3 2.6.3 2.7.3 3.3.3 3.1.2 3.6.2 3.7.3",
["Fuego|grupo"] = "2.2.5 2.3.5 2.6.3 2.8.1 2.7.1 2.12.1 2.10.3 2.13.1 2.14.3 2.13.3 2.16.3 2.1.2 2.17.1 2.15.1 3.3.3 2.1.5 2.7.3 2.9.1 1.2.5 1.6.3 1.7.2",
},
WARLOCK = {
["Aflicción|individual"] = "1.3.5 1.1.2 1.6.3 1.8.3 1.7.2 1.12.2 1.5.2 1.9.1 1.14.1 1.15.3 1.2.1 1.16.5 1.17.1 1.10.3 1.11.5 1.2.5 3.3.5 3.5.3",
["Aflicción|grupo"] = "1.3.5 1.2.5 1.9.1 1.7.2 1.10.2 1.12.2 1.11.3 1.14.1 1.1.1 1.10.3 1.11.5 1.16.5 1.17.1 3.2.5 3.3.5 1.1.2 1.6.3 1.15.3 3.5.3",
["Demonología|individual"] = "2.3.5 2.6.3 2.8.2 2.11.2 2.10.1 2.7.3 2.13.1 2.1.1 2.5.2 2.16.1 2.17.3 2.1.2 2.18.5 2.19.1 1.3.3 2.4.5 2.12.2 1.3.5 1.1.2 1.6.3 1.2.3",
["Demonología|grupo"] = "2.3.2 2.4.5 2.8.2 2.7.3 2.10.1 2.11.2 2.13.1 2.9.3 2.12.2 2.16.1 2.17.3 2.18.5 2.19.1 3.2.5 3.3.5 2.3.4 3.5.3 3.7.5",
["Destrucción|individual"] = "3.3.5 3.4.2 3.5.3 3.8.1 3.7.1 3.4.5 3.11.1 3.10.3 3.9.2 3.13.1 3.14.3 3.15.5 3.16.1 3.6.5 3.7.5 3.9.3 2.3.1 3.1.2 3.2.5 3.12.2",
["Destrucción|grupo"] = "3.3.5 3.2.2 3.5.3 3.8.1 3.7.2 3.2.5 3.11.1 3.10.3 3.13.1 3.7.3 3.14.3 3.15.5 3.16.1 3.6.5 3.7.5 3.9.3 1.2.5 3.1.2 3.4.1 3.12.2",
},
DRUID = {
["Equilibrio|individual"] = "1.1.5 1.3.3 1.5.2 1.8.1 1.4.1 1.6.2 1.7.3 1.9.1 1.11.2 1.13.1 1.4.2 1.10.5 1.14.3 1.16.1 1.2.5 3.1.3 1.12.2 3.1.5 3.3.5 3.4.3",
["Equilibrio|grupo"] = "1.1.5 1.3.1 1.5.2 1.6.2 1.8.1 1.3.3 1.4.2 1.9.1 1.10.4 1.13.1 1.10.5 1.14.3 1.15.5 1.16.1 1.2.5 3.1.5 3.3.5 3.4.2 3.6.3",
["Feral (gato)|individual"] = "2.1.5 2.3.2 2.2.3 2.8.2 2.2.5 2.10.2 2.11.3 2.14.1 2.16.2 2.14.2 2.15.1 2.12.1 2.17.5 2.19.1 2.7.3 2.13.1 2.20.1 2.4.1 2.6.3 2.9.1 3.2.5 2.18.5",
["Feral (gato)|grupo"] = "2.1.5 2.2.5 2.8.2 2.7.3 2.11.2 2.10.2 2.13.1 2.15.1 2.11.3 2.14.2 2.16.1 2.17.5 2.20.1 2.3.2 2.16.2 3.2.5 3.3.5 3.5.3 2.6.3 2.19.1",
["Feral (oso)|grupo"] = "2.1.5 2.6.3 2.3.2 2.9.1 2.8.2 2.10.2 2.12.1 2.11.2 2.14.2 2.15.1 2.11.3 2.2.5 2.18.3 2.19.1 2.4.1 2.16.2 2.18.5 2.17.5 2.4.3 3.2.5 2.5.2 3.5.1",
["Restauración|individual"] = "1.1.5 3.1.5 3.3.5 3.4.3 3.7.2 3.11.1 3.7.5 3.10.3 3.12.1 1.3.3 3.13.3 3.15.4 3.16.1 1.5.2 3.15.5 1.2.1 1.6.2 1.4.2 1.7.3 1.8.1",
["Restauración|grupo"] = "3.1.5 3.3.5 3.4.3 3.7.3 3.11.1 3.10.3 3.12.1 3.7.5 3.13.3 3.15.4 3.16.1 3.8.1 3.15.5 3.6.1 3.9.5 3.14.2 3.2.5 3.6.3 1.2.3",
},
} }
