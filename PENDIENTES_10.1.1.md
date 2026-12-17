# Cuenta y equipo · Account and gear

[Español](#español) · [English](#english) · [10.1.0](CHANGELOG.md)

## Español

El autor observó estas cuatro incidencias al probar la última candidata en Forever. **Siguen abiertas en 10.1.0** y se aplazan a 10.1.1. Las ubicaciones son orientativas.

| ID | Incidencia | Punto de revisión |
| --- | --- | --- |
| RC3-REAL-001 | La línea inferior de Cuenta se desplaza al redimensionar. | Revisar el anclaje al panel desplazable en [Hoy9.lua](GuiaAventurero/Hoy9.lua) y [Cuenta.lua](GuiaAventurero/Cuenta.lua), junto con las tres filas de RC2-REAL-002. |
| RC3-REAL-002 | Faltan iconos de objetos en las filas del plan de equipo. | En [EquipoModalidad.lua](GuiaAventurero/Nivel60/EquipoModalidad.lua), aprovechar en `Fila` la textura que ya devuelve `GetItemInfo` sin consultas adicionales. |
| RC3-REAL-003 | Revisar la actualización de los nombres de objetos al llenarse la caché. | Comprobar `esperando` y `GET_ITEM_INFO_RECEIVED` en el mismo módulo. Mantener un único repintado diferido por lote. |
| RC3-REAL-004 | Algunos textos informativos del plan se cortan. | Revisar el espacio de `ui.aviso` (una línea) y `ui.nota` (hasta tres líneas). |

La comparación con Mayús y la posición del desplegable solo recibieron una comprobación rápida. Falta cobertura en distintas resoluciones. La investigación de objetivos de equipo corresponde a **10.1.5** y queda fuera de esta lista.

## English

The author observed these issues during in-game testing of the last candidate. **All four remain open in 10.1.0** and are deferred to 10.1.1.

| ID | Issue | Review focus |
| --- | --- | --- |
| RC3-REAL-001 | The bottom line in Account moves when resizing. | Check the scroll panel anchor and the three session rows in `Hoy9.lua` and `Cuenta.lua`. |
| RC3-REAL-002 | Gear planning rows lack item icons. | In `EquipoModalidad.lua`, reuse the texture already returned by `GetItemInfo` in `Fila`. |
| RC3-REAL-003 | Item names may need refreshing after the client caches them. | Check `esperando` and `GET_ITEM_INFO_RECEIVED` and keep one deferred redraw per batch. |
| RC3-REAL-004 | Some gear planning messages are truncated. | Review the single line in `ui.aviso` and the three-line limit in `ui.nota`. |

Shift comparison and dropdown placement received only a quick check. Coverage across resolutions is limited. Gear target research is a separate **10.1.5** effort.
