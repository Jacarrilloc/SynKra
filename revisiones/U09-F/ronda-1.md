# Ronda 1 — U09-F

VEREDICTO: VERDE

Hash de la tarea verificado: `git hash-object tareas/U09-F-guia-front.md` da 687cec386eb35ff53ac843df1da395b049912c35, igual al que se me dio. (`sha1sum` da otro valor porque no es el hash de blob de git; no es discrepancia.) Rama m6r/U09-F, punta b1ccfd9, base 4dabc35. No toqué el clúster ni corrí `make` ni `kubectl`. Worktree limpio al terminar (`git status --short` vacío).

## Criterios de aceptación, verificados por mí
| # | Criterio | Comando que corrí | Resultado |
|---|---|---|---|
| CA-1 | Frases viejas fuera, sección nueva en su sitio, sin nombres | `grep -cE 'todavía no se despliega\|aún no existe \(pendiente de U09-D\)' GUIA.md` / `grep -n '^## ' GUIA.md` / `grep -cE 'David\|Julian\|casdav\|/home/' GUIA.md` | pasa: 0; `## Usar el front` en la línea 602, entre `## Usar cada función` (182) y `## El recorrido completo` (641), una sola vez; 0 |
| CA-2 | Cada nombre citado existe | `bash bitacoras/U09-F-evidencia/nombres.sh` | pasa: 51 líneas `ok`, 0 `FALTA` |
| CA-3 | Solo cambia la guía | `git diff --name-only 4dabc35...HEAD \| grep -vE '^(GUIA\.md\|bitacoras/U09-F(\.md\|-evidencia/))'; echo "fuera=$?"` | pasa: `fuera=1` (el diff toca `GUIA.md` y `bitacoras/U09-F*`) |

## Verificación por pantalla (lo que `nombres.sh` no hace)
`nombres.sh` hace `grep -rqF` sobre todo `front/Components`, el recorrido y `recorrido.md` a la vez, así que no prueba que el nombre esté en la pantalla que la guía dice. Lo comprobé con `grep -F` archivo por archivo, y todo cuadra:
- **Vista general** (`VistaGeneral.razor`, ruta `/`):
  - Están País, Core, Versión, Imagen, Plugins activos, Clúster, Concuerda y Último despliegue.
  - Los textos `Leído`/`Vacío` y `Sí`/`No` salen de las funciones de texto del `.razor`.
  - El país es un enlace a `paises/<país>`.
- **Catálogo** (`Catalogo.razor`): están Versión, Imagen, Plugin, Core compatible, Etiquetas, sha256 y Tamaño (bytes), y el enlace «Subir un plugin».
- **Subir plugin** (`SubirPlugin.razor`): están «Archivo JAR», «Etiquetas (JSON de texto a texto, opcional)» y el botón «Subir».
- **Detalle** (`Detalle.razor`, rutas `/despliegues/{Id}` y `/paises/{Pais}`):
  - Están los `dt` Despliegue, País, Tipo, Origen, Estado, Core, Versión del core, Imagen, Creado por, Confirmado por y Confirmado.
  - Están el botón «Actualizar» y el enlace «Volver a este» en cada renglón del historial.
  - Los estados se muestran como `Listo`/`Fallido`.
- **Desplegar** (`Desplegar.razor`):
  - Están País, Core, Versión del core, «Usuario (opcional)», Plugins, el botón «Filtrar», la tabla «Verificación» (Aceptado, Motivos, Alternativas) y los botones «Preparar plan» y «Confirmar».
  - Los botones tienen `disabled` según `PuedePreparar` y `PuedeConfirmar`, y `PuedePreparar` exige el veredicto `APROBADA`. Por eso la frase «mientras diga `RECHAZADA` los dos quedan deshabilitados» es cierta: sin plan, «Confirmar» tampoco se habilita.
  - El campo Usuario usa `@onchange`, así que «solo se registra al salir de él» es correcto.
  - `RECHAZADA` no está literal en el `.razor`. Sale del valor del backend y de `recorrido.md` (línea 95), que lo cita así.
- **Volver atrás** (`Reversion.razor`, ruta `/volver`): están «Volver al despliegue #N», «Preparar la vuelta», «Confirmar la vuelta», «Cancelar» (regresa a `despliegues/<Id>`) y «Ver el despliegue #N».
- **Menú** (`NavMenu.razor`): tiene exactamente «Vista general», «Catálogo» y «Desplegar».
- **Recorrido:**
  - Los pasos citados existen: el 7 es `paso-07-cu4-rechazo`, y del 9 al 11 son fallido, vuelta y listo.
  - `ana` prepara y `luis` confirma, según `paso-*.txt`.
  - El historial con reversión `Listo`, despliegue `Fallido` y el anterior `Listo` coincide con `paso-11`.
  - Lo del certificado, `--host-resolver-rules` y «Avanzado» / «Continuar a synkra.local (no seguro)» está idéntico en la sección 2 de `recorrido.md`.
- Las dos frases viejas se reescribieron sin dejar rastro de «pendiente»; no queda ninguna mención a U09-D en la guía. No hay nombres de personas ni rutas `/home/`. No encontré nada inventado.

## Hallazgos
Ningún ROJO ni NARANJA.

### F-01 · AMARILLO · GUIA.md, paso 6 de «El recorrido en pocos pasos» · «termina» es ambiguo
El historial se muestra con el más nuevo primero (así lo dice `recorrido.md`, línea 119). «El historial termina con la reversión `Listo`, el despliegue `Fallido` y el anterior `Listo`» puede leerse al revés. Convendría escribir «arriba del todo está la reversión…». Es la misma redacción que ya usaba la guía en la sección anterior, así que no bloquea.

### F-02 · AMARILLO · GUIA.md, «Detalle» · lista de campos incompleta
«Detalle» no es un título de pantalla; es el nombre de la ruta. La lista de campos omite «Terminado» (campo y columna) y la tabla de plugins del despliegue (Plugin, Versión, sha256, Etiquetas). No es falso, solo parcial.

### F-03 · AMARILLO · bitacoras/U09-F-evidencia/nombres.sh · la comprobación es laxa
Busca cada nombre en cualquier parte de `front/Components`, el recorrido y `recorrido.md`, no en la pantalla indicada. Cumple el CA-2 tal como está escrito, pero no prueba la correspondencia pantalla-nombre. Aquí la hice a mano y salió bien. Tampoco cubre los textos del navegador («Avanzado», «Continuar a synkra.local…»), que sí están en `recorrido.md`.

## Tareas candidatas
Ninguna.

## Rutas de transcripciones largas
- /tmp/claude-1000/-home-casdav-Projects-Master-SynKra/9d987332-269f-4da9-9d66-0a5449231723/scratchpad/U09-F-r1/n.txt (salida de `nombres.sh`)

VEREDICTO: VERDE
AMARILLO|GUIA.md paso 6 del recorrido|«termina con» ambiguo respecto al orden del historial
AMARILLO|GUIA.md «Detalle»|lista de campos omite Terminado y la tabla de plugins
AMARILLO|bitacoras/U09-F-evidencia/nombres.sh|busca el nombre en todo el front, no en la pantalla indicada
INFORME: revisiones/U09-F/ronda-1.md
