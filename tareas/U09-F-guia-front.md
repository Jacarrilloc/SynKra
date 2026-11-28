# U09-F: el front en `GUIA.md`

**Unidad:** U09: `Front` (cierre; C-146)
**Tareas del plan que agrupa:** ninguna nueva; actualiza la guía de U08-E ahora que U09-D despliega el front
**Depende de:** U09 terminada (`main` `4dabc35`). Sale de `4dabc35`.
**Revisor:** `sonnet` (documentación).

---

## Alcance

**Dentro:** `GUIA.md`: quitar las dos frases que dicen que el front no está desplegado (líneas 11 y 180 en `4dabc35`) y añadir una sección «Usar el front» (entre «Usar cada función» y «El recorrido completo») que explique cómo abrir `https://synkra.local/` en el navegador (la línea `127.0.0.1 synkra.local` de `/etc/hosts`, o Chromium con `--host-resolver-rules`, y aceptar o importar `.tls/tls.crt`), qué hay en cada pantalla (Vista general, Catálogo, Detalle, Desplegar, vuelta atrás) y el recorrido resumido en pocos pasos, remitiendo a `aidlc-docs/construction/U09-front/code/summary.md` y a `bitacoras/U09-E-evidencia/recorrido.md` para el detalle.

**Fuera:** cualquier cambio de código, `Makefile`, `deploy/`, `scripts/`, `front/`; no se corre `make install` ni se toca el clúster; no se reescriben otras secciones de la guía salvo las dos frases citadas.

## Archivos de contexto

- `GUIA.md`, `aidlc-docs/construction/U09-front/code/summary.md`, `bitacoras/U09-E-evidencia/recorrido.md`, `aidlc-docs/construction/U09-front/code/evidencia/recorrido/paso-*.txt`
- `front/Components/Pages/*.razor` (nombres reales de pantallas, botones y columnas)

## Decisiones del orquestador

1. Todo nombre de pantalla, botón o columna que cite la guía sale de un `.razor` real o de un archivo del recorrido, y se comprueba con `grep -F`.
2. Ninguna salida inventada: si la sección muestra algo de lo que se ve en pantalla, cita el archivo del recorrido de donde sale.
3. Sin nombres de personas ni el login.

## Criterios de aceptación

- [ ] **CA-1**: frases viejas fuera y sección nueva en su sitio
  ```bash
  grep -cE 'todavía no se despliega|aún no existe \(pendiente de U09-D\)' GUIA.md
  grep -n '^## ' GUIA.md
  grep -cE 'David|Julian|casdav|/home/' GUIA.md
  ```
  Esperado: `0`; `## Usar el front` aparece una vez, entre `## Usar cada función` y `## El recorrido completo`; `0`.
- [ ] **CA-2**: cada nombre citado existe
  ```bash
  bash bitacoras/U09-F-evidencia/nombres.sh   # cada nombre de pantalla, botón o columna de la sección, con grep -F contra front/Components/Pages o el recorrido
  ```
  Esperado: ninguna línea `FALTA`.
- [ ] **CA-3**: solo cambia la guía
  ```bash
  git diff --name-only 4dabc35...HEAD | grep -vE '^(GUIA\.md|bitacoras/U09-F(\.md|-evidencia/))'; echo "fuera=$?"
  ```
  Esperado: `fuera=1`, tomado justo antes de su propio commit.

## Definición de lista

La guía ya no dice que el front no está; tiene la sección «Usar el front» con nombres reales; diff acotado.
