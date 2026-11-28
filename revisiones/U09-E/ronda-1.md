# Ronda 1 — U09-E

VEREDICTO: VERDE

Hash de la tarea verificado: `git hash-object` da e66101d7b15c0d5a341b5ed5ccc4596139716246. Punta d7dd453, base 70b7af1. Mis salidas están en /tmp/claude-1000/-home-casdav-Projects-Master-SynKra/9d987332-269f-4da9-9d66-0a5449231723/scratchpad/U09-E-r1/ (ca2.out, ca3.out, ca4.out, trx.out). El worktree quedó con `git status --short` vacío.

## Criterios de aceptación, verificados por mí
| # | Criterio | Comando que corrí | Resultado |
|---|---|---|---|
| 1 | Secciones y términos | bloque literal del CA-1 | pasa. Existe y los 9 encabezados están en orden, cada uno con `1`. H-25, H-26 y H-28, C-133 a C-135 y U09-T01 a T09 dan al menos 1. Los 6 términos de desviaciones dan 1 cada uno. |
| 2 | Recorrido, con esperado enmendado | `ca2.sh` literal | pasa. Salida `12`, `fallas=1`, fecha/sha/n en cada archivo, `0` POST a `/api/despliegues` en el paso 7. Los `resourceVersion` de los pasos 6 y 7 son iguales (11973 y 11915). Hay tres `confirmacion 202` y una `reversion 201`. La tupla final es `[('reversion','listo','ana','luis'), ('despliegue','fallido','ana','luis'), ('despliegue','listo','anonimo','luis')]`, igual al esperado enmendado. |
| 3 | Pruebas frescas | `rm -rf front.Tests/TestResults` y `scripts/dotnet-docker.sh test front.Tests --logger trx ...` | pasa. `Passed! Failed: 0, Passed: 117, Skipped: 0, Total: 117`, `salida=0`. `trx.py` da `total=117 executed=117 passed=117 failed=0 notExecuted=0`. Mi conteo por clase con `conteo.py` es idéntico al pegado: 8, 16, 19, 2, 10, 21, 14, 1, 7, 7, 12, que suman 117. El resumen tiene 6 líneas `Passed!` y 2 `salida=0`. Cada archivo de `evidencia/` trae fecha y sha; los que son salidas de corrida (pruebas, filtros, verificadores, expone, tareas, candidatas) llevan la nota «tomada justo antes de su propio commit». |
| 4 | Cifras con fuente | bloque literal del CA-4 | pasa. Ninguna línea `FALTA`, y hay `ok` de `revisiones/U09-A/`, `U09-B/`, `U09-C/` y `U09-D/`. |
| 5 | Pegado literal | bloque literal del CA-5 | pasa. No imprime ningún `NO LITERAL` y `[...]` da `0`. |
| 6 | Sin código | `git diff --stat $B...HEAD -- front ... Makefile ...` | pasa. No imprime nada. Comprobé también contra la base 70b7af1. |
| 7 | Diff acotado | `ca7.sh`, más `git diff --name-only 70b7af1 HEAD` filtrado | pasa. `fuera=1` y `0` archivos de `.kube`/`.tls` en git. El árbol queda limpio. |

## Lectura del recorrido contra los archivos y la tabla de la decisión 5
- Cada paso tiene sus llamadas esperadas en el log.
  - Paso 1: `GET /api/paises`.
  - Paso 2: `GET /api/cores` y `GET /api/cores/synkra-core/plugins`.
  - Paso 3: `GET …plugins?*`, dos `POST /api/verificaciones` y el `POST /api/despliegues 201` adelantado.
  - Paso 5: `POST /6/confirmacion 202`.
  - Paso 6: `GET /api/despliegues/6` y el historial.
  - Paso 7: dos `POST /api/verificaciones` y ningún `POST /api/despliegues`.
  - Paso 8: `POST /api/verificaciones`, `POST /api/despliegues 201` y `POST /7/confirmacion 202`.
  - Paso 9: lecturas de D2.
  - Paso 10: `GET /6`, `POST /6/reversion 201` y `POST /8/confirmacion 202`.
  - Paso 11: `GET /8`, el historial y `GET /api/paises`.
- Las pantallas descritas coinciden con la API de cada paso:
  - #6 Aplicando en el paso 5 y Listo/`concuerda` Sí en el paso 6.
  - #7 Aplicando y luego Fallido.
  - `concuerda` false en el paso 9 y true en el 11.
  - Historial final reversión, fallido, listo.
- El resumen no inventa: el contexto de D2 (`logCore` con `VERSION_INCOMPATIBLE plugin=kyc-pe`, y el evento «Venció el plazo de vigilancia…») sale de `evidencia/contexto-d2.txt`, y el resumen declara que `paso-09` no lo trae.
- Las frases atribuidas al responsable («no vi lo de aprobada», «Listo a los 3 s», «12:54:32 UTC») están en `bitacoras/U09-E.md`.
- Las dos desviaciones del recorrido (plan adelantado al paso 3, D1 creado por `anonimo`) están anotadas en las comprobaciones 2 y 6 y en la desviación 14.
- Las filas de «Tareas» (PR #110, #114, #115 y #119, y los veredictos por ronda) coinciden con mis `grep` sobre `revisiones/`.
- Nombres y login: `summary.md` y `code/evidencia/` no contienen nombres de personas ni el login. `fuentes.sh` sanea los `/home/<login>/` y los nombres al generar `candidatas.txt` y `expone.txt`.

## Hallazgos (ninguno bloquea)
### F-01 · AMARILLO · summary.md, comprobación 6 y desviación 14 · quedan redactadas contra el esperado viejo
La comprobación 6 dice «No cumple tal cual… la tarea esperaba `ana` también en el tercero», y la desviación 14 dice «el revisor aún no las ha juzgado». Con la enmienda del orquestador (el CA-2 hoy espera `anonimo`), la tupla sí cumple. Conviene reescribirlo, o anotar que la enmienda es posterior. Lo mismo vale para `bitacoras/U09-E.md` (CA-2 «No coincide»). La bitácora también cita el hash viejo de la tarea (fdef1d6…), que es anterior a la enmienda.

### F-02 · AMARILLO · summary.md, Paso 0 · llamada que no se explica
El paso dice «Llamadas esperadas: ninguna», pero el bloque pegado trae `GET /api/paises 200`. La causa (un `curl` del codificador antes de escribir `paso.sh`) solo está en la bitácora. El resumen debería decirlo, igual que explica el exceso de lecturas del paso 1.

### F-03 · AMARILLO · bitacoras/U09-E-evidencia/preparacion-install.txt y fuentes.sh · el login y nombres literales
`preparacion-install.txt` trae rutas `/home/casdav/...` sin sanear (unas 20 líneas) y `fuentes.sh` contiene los literales «David» y «Julian» en su `sed`. No están en `summary.md` ni en `code/evidencia/`. Hay precedente en U06 y U07, pero si «sin login» aplica a todo el diff, conviene sanear.

### F-04 · AMARILLO · summary.md, «Cómo se prueba» · imagen descargada en otra máquina
Dice que «la imagen se descargó una vez en U09-A». Eso fue en una máquina aarch64; esta corrida es x86_64 y la imagen ya estaba local. Es correcto pero impreciso.

### F-05 · AMARILLO · summary.md, paso 9 · «es C-143»
C-143 es una candidata de U08-D (vigilancia lenta de CrashLoopBackOff) y por eso no figura en «Candidatas abiertas». La referencia viene de la bitácora, pero el resumen no dice que es de U08. Conviene decirlo.

## Tareas candidatas
Ninguna nueva.

## Rutas de transcripciones largas
- /tmp/claude-1000/-home-casdav-Projects-Master-SynKra/9d987332-269f-4da9-9d66-0a5449231723/scratchpad/U09-E-r1/ca2.out
- /tmp/claude-1000/-home-casdav-Projects-Master-SynKra/9d987332-269f-4da9-9d66-0a5449231723/scratchpad/U09-E-r1/ca3.out
- /tmp/claude-1000/-home-casdav-Projects-Master-SynKra/9d987332-269f-4da9-9d66-0a5449231723/scratchpad/U09-E-r1/ca4.out

VEREDICTO: VERDE
AMARILLO|summary.md comprobación 6 y desviación 14|Redactadas contra el esperado previo a la enmienda (también bitácora y hash viejo)
AMARILLO|summary.md Paso 0|La llamada `GET /api/paises` con «esperadas: ninguna» no se explica en el resumen
AMARILLO|bitacoras/U09-E-evidencia/preparacion-install.txt y fuentes.sh|Login y nombres literales sin sanear
AMARILLO|summary.md «Cómo se prueba»|La descarga de la imagen fue en otra máquina (aarch64)
AMARILLO|summary.md paso 9|C-143 es de U08-D y no se dice
INFORME: revisiones/U09-E/ronda-1.md
