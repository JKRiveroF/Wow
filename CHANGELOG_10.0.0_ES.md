# Guía del Aventurero 10.0.0

Guía bilingüe para WoW Forever (interfaz 16001), creada por JKRiveroF y distribuida bajo GPL-3.0. Abre la guía con `/ga`. Las 47 rutas del nivel 1 al 60 cubren 56 combinaciones de clase, raza y facción. La 10.0.0 reúne las mejoras de las 13 fases de desarrollo y las revisiones R01–R15 sobre la 9.8.6 definitiva.

## Mejoras acumuladas

- **Leveo y cartografía.** Selección de la ruta para tu personaje, flecha y marcas, sugerencias de misiones obligatorias y opcionales, alternativas cuando proceden y «Mi nivel» para retomar el paso pendiente. La fase 13 revisó las 47 rutas, incluidas las cadenas de misiones, los destinos, el acceso por facción y la evidencia disponible de Forever.
- **Viajes.** Recomendaciones de vuelos según los nodos descubiertos, posadas y piedra de hogar. Avisos de barcos y zepelines y seguimiento de destinos.
- **Personaje.** Asistente de talentos y especializaciones, consulta de hechizos y rangos, recomendaciones del instructor y actualización de rangos en las barras cuando la opción está habilitada. Consejos de equipo, bolsas, oro y colecciones.
- **Mundo y profesiones.** Guías para 12 profesiones, planes y rutas de recolección, además de reputaciones. Fichas de mazmorras, bandas y jefes con consejos y botín. El botín de mazmorras muestra el nombre y la comparación de equipo en dos líneas cuando corresponde.
- **Uso cotidiano.** Vista compacta, buscador con filtros y sin necesidad de tildes, interfaz y contenidos ES/EN, ajustes y progreso por personaje y herramientas de cuenta. Convivencia con Questie, revisiones de estabilidad, manejo defensivo de guardados y optimizaciones acumuladas de rendimiento y memoria.

## Correcciones de la 9.8.1 a la 9.8.6

- **9.8.1.** Corrige 207 pasos del bloque de facción, incluidas misiones extra que apuntaban a capitales de la facción contraria.
- **9.8.2.** Vuelve a leer talentos reales y a recomendar qué aprender en el instructor. «Mi nivel» retoma el paso pendiente. Se abrevia la recolección y se corrige el aviso de eventos de profesiones del cliente 1.60.1.
- **9.8.3–9.8.5.** El plan de talentos se adapta a los puntos que asignas. Mejoran las listas desplegables, el resumen de sesión de «Hoy», la consulta de juguetes, las fichas de bandas y la presentación del botín.
- **9.8.6.** El botón, el brillo del minimapa y el ajuste de modo pesca se retiraron. Se mantiene la recuperación prevista de armas y volúmenes pendientes de versiones anteriores.

## Instalación y actualización

Cierra el juego. Si actualizas, guarda una copia de la carpeta antigua y de los archivos `GuiaAventurero*.lua` y `.bak` de `WTF/**/SavedVariables`, tanto de cuenta como de personaje. Extrae el ZIP en `Interface/AddOns` de modo que quede `Interface/AddOns/GuiaAventurero/GuiaAventurero.toc`. Para actualizar, sustituye la carpeta del addon completa y conserva los SavedVariables. Activa el addon en la pantalla de personajes y abre `/ga`. El archivo LEEME.txt incluye el procedimiento de recuperación.

## Limitaciones conocidas

La 10.0.0 se verificó con Lua 5.1 y API simulada. La prueba en el cliente real sigue pendiente. La experiencia previa dentro del juego cubrió parte de la ruta de gnomo mago. Llegar al 60 solo con misiones sigue siendo una estimación. Algunas misiones, mapas, posiciones, tasas de botín, recetas y contenidos exclusivos de Forever tienen evidencia parcial. Las recomendaciones y cantidades de materiales son orientativas. La compatibilidad con Questie, el rendimiento y la recuperación de armas y sonido requieren comprobación en el cliente de esta versión.
