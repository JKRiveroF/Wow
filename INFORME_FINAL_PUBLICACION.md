# Validación de publicación de Guía del Aventurero 9.8.6

8 de diciembre de 2026. Rama de desarrollo `version-9.8.0`, desde `9560d6a8f0ab9c299f919fc3243b98cd94e81b94`. El commit del addon y su ZIP es `4bd8a1ff0ddbb71ec79ffa1769c32576b0b2bd96`. La numeración se mantiene en 9.8.6.

## Artefactos y comparación

| Paquete | Tamaño | SHA-256 |
| --- | ---: | --- |
| 9.8.6 original | 17 049 500 bytes | `b5763cbab82f5c4ce747f33892a1ffb55ad035a8e49059e6e620babb308ae5a3` |
| 9.8.6 definitivo, incorporado como `GuiaAventurero-ultima.zip` | 17 043 746 bytes | `8ae9e8411e53ac492f15127ee462851629365eab846c6d2351a14d622cc3218d` |

Los dos ZIP se copiaron íntegros y sus SHA-256 coinciden con los declarados. Cada uno contiene 224 archivos, incluidos 150 Lua, 47 rutas, 61 mapas y 9 texturas TGA. Coinciden byte a byte 220 archivos. Cambian `GuiaAventurero.toc` (descripción inglesa), `LEEME.txt` (instalación, actualización y limitaciones), `NOVEDADES.txt` (notas de publicación e historial) y `Novedades.lua` (textos y grupos de la tabla de novedades). No se identificaron cambios de lógica entre los ZIP. El salto desde la rama 9.8.0 comprende 25 archivos con el ZIP incluido. Las 47 rutas, los mapas y los catálogos de facción comprobados coinciden con la punta previa de la rama. Las versiones intermedias 9.8.1–9.8.5 carecen de artefactos independientes para comprobar cada salto.

## Validación reproducida

| Comprobación | Resultado |
| --- | --- |
| ZIP, CRC, rutas seguras, duplicados y TOC | Ambos ZIP íntegros. Las 150 referencias del TOC corresponden exactamente a los Lua incluidos. El ZIP definitivo coincide con los 224 archivos de Git según `herramientas/paquete.py --check`. |
| Empaquetado | 3 de 3 pruebas superadas. |
| Lua 5.1 | Compilaron los 150 Lua de ambos ZIP. En la candidata cargaron los 150 módulos en orden TOC con la API simulada, en Alianza y Horda, con 47 rutas, 0 errores de carga y `/ga` registrado. |
| Auditor de fase 13 | Ambos ZIP cargaron 47 rutas sin errores del auditor, con 27 avisos de estructura y 438 pendientes de contraste con las fuentes predeterminadas. Los casos de instalación limpia y superposición sobre 9.7.9 pasaron en ambos y ejercitaron 56 combinaciones y la conservación del archivo de guardado de prueba. |
| Regresión histórica de fase 13 | 149 pruebas ejecutadas por ZIP. En ambos hubo los mismos 50 fallos de aserción (incluyen subpruebas) y 1 error reportado por unittest. Los fallos de aserción comparan versión, manifiestos y rutas con cortes históricos. El error exige que «Mi nivel» vuelva al primer paso de la sección. Una simulación complementaria confirmó avance al subir de nivel y que «Mi nivel» conserva el segundo paso pendiente, conforme al comportamiento documentado en 9.8.2. Pasaron los escenarios históricos de alternativa de misión, viaje, aprendizaje y compatibilidad de marcas con Questie. |
| Regresión de facción de la rama | 3 de 4 pruebas superadas, incluidas las 47 rutas, 56 combinaciones y catálogos. La cuarta exige el inventario exacto anterior y detecta los tres módulos de traducción añadidos. Se comprobó por separado que las 47 rutas y las fuentes de facción cubiertas coinciden con la rama validada de 9.8.0. |
| Evidencia adjunta | Se comprobaron 288 registros generales únicos (72 escenarios × 2 idiomas × 2 facciones) y 940 registros únicos de rutas (47 × 10 × 2 idiomas), todos con cero errores declarados y ruta seleccionada coincidente donde corresponde. Son resultados entregados. Los ejecutores de esas matrices no se adjuntaron ni están en la rama, por lo que esas matrices no se reprodujeron aquí. |
| Instalación, créditos y distribución | TOC 9.8.6, interfaz Forever 16001 y autor JKRiveroF. Incluye GPL-3.0, instrucciones de instalación y actualización y novedades ES/EN. No hay ficheros de pruebas, herramientas ni copias dentro del ZIP. La búsqueda de formatos comunes de credenciales en archivos de texto no encontró coincidencias. |
| Pesca | La descripción vigente ya no anuncia el modo pesca. El historial conserva sus referencias e identifica la retirada del botón. La recuperación de armas y sonido queda pendiente de prueba real en 9.8.6. |

## Fase 13 y limitaciones

El archivo histórico documenta 100 % funcional local, 75 % funcional global, 57,21 % efectivo y 40,83 % certificado para el corte archivado 9.8.0, con P0/P1/P2/P3 de 0/0/313/94. Esas cifras no se transfieren a la 9.8.6. En esta versión la comprobación funcional local es parcial, con los resultados enumerados arriba. Los porcentajes global, efectivo y certificado siguen sin medición homologable. No se confirmó una incidencia P0/P1 nueva en la preparación editorial. Los avisos y pendientes actuales del auditor siguen abiertos y no se reclasificaron por gravedad.

No se ejecutaron pruebas en WoW Forever en esta sesión. El informe adjunto describe juego con gnomo mago hasta nivel 44 y deja 46 rutas sin comprobación real. Siguen pendientes la migración real de guardados, Questie en cliente, talentos fuera del plan, Equipo y botín, recuperación de armas y sonido y rendimiento. Llegar a nivel 60 solo con misiones sigue siendo una estimación. Los mapas, tasas de botín, profesiones y parte del contenido exclusivo requieren contraste en Forever. Los registros de simulación y el historial viejo aportan evidencia parcial sobre las mejoras acumuladas y las auditorías R01–R15.

## Notas de publicación preparadas

**ES — Guía del Aventurero 9.8.6.** Incluye 47 rutas de leveo en español e inglés. «Mi nivel» retoma el paso pendiente y la guía mejora el seguimiento de talentos, recomendaciones del instructor, rangos de hechizos y profesiones. El botín de mazmorras puede mostrarse en dos líneas y se ha retirado el botón de pesca. Antes de actualizar, haz copia de SavedVariables. Consulta las limitaciones en LEEME.txt.

**EN — Adventurer’s Guide 9.8.6.** Includes 47 leveling routes in English and Spanish. “My level” resumes the pending step. This version improves talent tracking, trainer recommendations, spell ranks and professions. Dungeon loot can wrap onto two lines, and the fishing button has been removed. Back up SavedVariables before upgrading. See LEEME.txt for known limitations.

## Dictamen

**APTO PARA PUBLICACIÓN CON LIMITACIONES DOCUMENTADAS.** La preparación técnica del ZIP supera los controles de integridad, coincidencia con Git y carga simulada. La comparación con el original y con la rama respalda la conservación de las rutas y del comportamiento durante los cambios editoriales. La validación en cliente y la reproducción independiente de las matrices adjuntas siguen pendientes. Este dictamen no constituye certificación en WoW Forever ni autorización de Release.
