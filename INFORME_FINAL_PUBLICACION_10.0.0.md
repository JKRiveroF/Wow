# Informe final de publicación — Guía del Aventurero 10.0.0

8 de diciembre de 2026. **Dictamen: APTO PARA PUBLICACIÓN CON LIMITACIONES DOCUMENTADAS.** La preparación técnica queda cerrada. La prueba en el cliente real y la autorización de publicación corresponden al titular del proyecto.

## Base, integridad y alcance

- Rama autorizada: `version-9.8.0`, desde el commit `a7025369d68b5e0cc060a3c33d1db42aa5580809`. La preparación se hizo en un clon separado. La etiqueta propuesta `v10.0.0` identifica el commit final para publicación y se conserva localmente.
- Se comprobó el SHA-256 de la 9.8.6 definitiva antes de editar: `8ae9e8411e53ac492f15127ee462851629365eab846c6d2351a14d622cc3218d`. Se guardaron copias byte a byte de esa versión y del original, cuyo SHA-256 es `b5763cbab82f5c4ce747f33892a1ffb55ad035a8e49059e6e620babb308ae5a3`. El manifiesto de entrega registra ambos.
- El ZIP 10.0.0 tiene **17 010 058 bytes** y SHA-256 `800676a3d1ddd5ee1b208c543c6dcfbc7c12b4231831f512d56e3c761f98720e`. La copia distribuible y `GuiaAventurero-ultima.zip` son el mismo archivo. Se verificaron CRC, rutas internas, ausencia de duplicados y coincidencia con Git.
- El inventario sigue siendo de **224 archivos, 150 módulos Lua, 47 rutas y 56 combinaciones**, con las mismas 61 texturas de mapas. Coinciden byte a byte 220 archivos. Cambian solo `GuiaAventurero.toc` (versión), `LEEME.txt` (cabecera e instrucciones de actualización), `NOVEDADES.txt` y `Novedades.lua` (entrada nueva con historial intacto). La versión de la interfaz y diagnósticos se obtiene de la entrada activa de `Novedades.lua` y del TOC. Se comprobó que la lógica Lua y los datos guardados declarados son idénticos.

## Clasificación de la regresión histórica

Las pruebas permanecen intactas. En la suite archivada se ejecutaron 149 pruebas. El resultado fue de 50 aserciones fallidas, incluidas 47 subpruebas, y un error de aserción Lua. La lista coincide con la de la 9.8.6. La coincidencia se usó para localizar los casos, y las causas se contrastaron por separado.

| Caso | Clasificación y gravedad | Evidencia e impacto |
| --- | --- | --- |
| `test_integrated_modules_run_in_toc_order` | Prueba obsoleta. Sin defecto de carga acreditado. | Los módulos se cargan y la aserción posterior exige literalmente `9.8.0`. La verificación adicional confirmó 150 módulos, `/ga` y 0 errores de carga en 10.0.0. |
| `test_toc_version_guardados_y_recursos` | Prueba obsoleta. Sin impacto funcional identificado. | La primera aserción exige `9.8.0` y el inventario histórico espera 147 Lua. Se contrastaron las 150 entradas reales, los recursos y las declaraciones de SavedVariables con la 9.8.6. |
| `test_distribucion_conserva_archivos_y_limites_de_cambios` | Prueba obsoleta de un corte histórico. Sin pérdida de archivo identificada. | Compara con el manifiesto fijo de la integración de fase 13 y falla ante los tres módulos posteriores de traducción. Ambos ZIP comparables contienen exactamente los mismos 224 archivos. |
| `test_las_rutas_conservan_todo_fuera_de_los_cambios_revisados`, 47 subpruebas | Prueba obsoleta para el corte actual. Sin regresión de rutas identificada. | La comparación se hace con 9.7.9 y con las excepciones revisadas antes de la corrección de facciones. El commit `1ba8792` cambió 207 pasos en 47 archivos. Las rutas de 9.8.6 y 10.0.0 coinciden byte a byte con ese corte de facción. Se cargaron las 47 y se comprobaron las 56 combinaciones. |
| `test_level_event_and_same_session_step_progression` | Expectativa obsoleta de «Mi nivel». Cambio de comportamiento conocido desde 9.8.2. | El escenario simulado entra en la sección 2 al subir, avanza al segundo destino y vuelve a seleccionar el segundo paso pendiente al usar «Mi nivel». La prueba esperaba reiniciar en el primero. Puede afectar la expectativa de quien quiera volver al inicio de la sección. El comportamiento de retomar el pendiente coincide con la documentación. Queda una comprobación breve en cliente. |
| `test_changed_route_slots_preserve_saved_progress_and_translations` de la suite de facción | Prueba obsoleta de inventario. Sin pérdida de progreso identificada. | Se detiene por los tres módulos de traducción de 9.8.2, 9.8.3 y 9.8.5. Las otras 3 pruebas de facción pasan, incluidas selecciones, misiones compartidas y catálogos. Se verificaron por separado la igualdad de las rutas y la continuidad de guardados desde 9.8.6. |
| Dos errores de la primera ejecución archivada de 9.8.0 | Error de preparación del entorno de pruebas. Sin impacto en el addon. | La exportación carecía de metadatos Git para leer blobs y archivos históricos. Con el historial enlazado, la 9.8.0 archivada obtuvo 149/149. |

No se confirmó ningún defecto funcional P0/P1. La API simulada limita la evidencia sobre Questie instalado, temporización de eventos y efectos de equipo o sonido del cliente real. La verificación de fuentes de Forever permanece parcial. Estos límites se registran aparte de los fallos históricos de aserción.

## Validación de 10.0.0

| Comprobación | Resultado |
| --- | --- |
| Empaquetado | 3 de 3 pruebas. CRC y estructura correctos. Las 150 referencias del TOC resuelven sin repetidos. |
| Lua 5.1 y carga | Compilaron los 150 Lua; se cargaron en orden TOC en los ocho perfiles simulados (instalación limpia y actualización × Alianza/Horda × ES/EN). Se verificaron versión activa, `/ga` y cero errores de carga. |
| Rutas y personajes | 47 rutas y 56 combinaciones. Auditor histórico con fuentes predeterminadas: 0 errores, 27 avisos de estructura y 438 cuestiones pendientes de contraste, igual que en 9.8.6. |
| Guardados | Superposición simulada de ambos ZIP, inicialización de guardados y copia previa con datos de cuenta y personaje de 9.8.6. Se conservaron esquema, ruta, sección, paso, destino, preferencias y progreso por ruta. Solo avanzó la versión guardada y se generó la copia de actualización esperada. |
| Regresión general y de facción | Suites históricas ejecutadas. También pasaron escenarios archivados de instalación limpia y actualización desde 9.7.9, misiones alternativas, aprendizaje, viajes y convivencia de marcas con Questie simulado. Los casos con fallos están clasificados arriba. |
| Matrices de Claude | 288/288 generales y 940/940 de rutas declaradas y comprobadas como registros adjuntos de 9.8.6. Los ejecutores no están disponibles en las referencias y adjuntos inspeccionados. Esos conteos no se atribuyen a 10.0.0. |
| WoW Forever real | Pendiente. Las observaciones previas sobre parte de la ruta de gnomo mago pertenecen a versiones anteriores. `PRUEBAS_FINALES_FOREVER.md` reúne las comprobaciones necesarias. |

Las notas ES/EN incluyen descripción oficial, instalación, actualización y limitaciones. Se preserva el alcance de la 9.8.6, con especial cautela en experiencia hasta nivel 60, contenido exclusivo, botín, cartografía y profesiones. El dictamen se apoya en la comparación completa del ZIP, las pruebas reproducidas y la clasificación de las discrepancias históricas. La publicación y el merge a `main` quedan pendientes de la validación real y la autorización expresa.
