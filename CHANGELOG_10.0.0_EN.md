# Adventurer’s Guide 10.0.0

A bilingual guide for WoW Forever (interface 16001), created by JKRiveroF and distributed under GPL-3.0. Open it with `/ga`. The 47 leveling routes cover levels 1–60 and 56 class, race and faction combinations. Version 10.0.0 brings together all 13 development phases and revisions R01–R15, based on the final 9.8.6 build.

## Cumulative improvements

- **Leveling and maps.** Character-specific routes, an arrow and map markers, required and optional quests, context-dependent alternatives, and “My level” to resume the pending step. Phase 13 reviewed all 47 routes, including quest chains, destinations, faction access and available Forever evidence.
- **Travel.** Flight recommendations based on discovered flight paths, inn and hearthstone guidance, reminders for boats and zeppelins, and destination tracking.
- **Character.** Talents and specializations, spell and rank tracking, trainer recommendations, and action-bar rank updates when enabled. Advice on gear, bags, gold and collections.
- **World and professions.** Guides for 12 professions, planning and gathering routes, plus reputations. Dungeon, raid and boss reference panels include advice and loot. Dungeon loot can show the full item name and gear comparison on separate lines.
- **Everyday use.** A compact view, filtered and accent-insensitive search, English and Spanish UI and content, per-character settings and progress, and account tools. Questie compatibility, stability reviews, defensive handling of saved data, and cumulative performance and memory improvements.

## Fixes from 9.8.1 through 9.8.6

- **9.8.1.** Corrected 207 route steps in the faction pass, including extra quests that sent players to the opposing faction’s capitals.
- **9.8.2.** Restored live talent reading and trainer recommendations. “My level” resumes the pending step. Shortened gathering guidance and fixed a profession-event warning in client 1.60.1.
- **9.8.3–9.8.5.** The talent plan adapts to the points you spend. Improved collapsible lists, the Today panel’s session summary, toy tracking, raid entries and dungeon loot presentation.
- **9.8.6.** Removed the fishing button, minimap glow and fishing-mode setting. Recovery remains available for equipment and sound levels left pending by earlier versions.

## Installation and upgrades

Exit the game. If upgrading, back up the old addon folder and the account and character `GuiaAventurero*.lua` and `.bak` files in `WTF/**/SavedVariables`. Extract the ZIP under `Interface/AddOns` so that `Interface/AddOns/GuiaAventurero/GuiaAventurero.toc` exists. Replace the whole addon folder and keep the SavedVariables files. Enable the addon at the character screen and type `/ga`. Recovery instructions are in LEEME.txt.

## Known limitations

Version 10.0.0 was checked using Lua 5.1 and a simulated API. Testing in the live Forever client is still pending. Earlier in-game coverage included part of the gnome mage route. Reaching level 60 entirely through quests remains an estimate. Some quests, maps, locations, loot rates, recipes and Forever-specific content have partial supporting evidence. Recommendations and material quantities are approximate. Questie interoperability, performance, and equipment and sound recovery still need a live check for this version.
