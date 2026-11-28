#!/usr/bin/env bash
# Cada nombre de pantalla, boton o columna citado en la seccion "Usar el front" de GUIA.md
# debe existir en front/Components o en el recorrido real.
cd "$(git rev-parse --show-toplevel)"
R=aidlc-docs/construction/U09-front/code/evidencia/recorrido
while IFS= read -r n; do
  if grep -rqF -- "$n" front/Components "$R" bitacoras/U09-E-evidencia/recorrido.md; then echo "ok $n"; else echo "FALTA $n"; fi
done <<'LISTA'
Vista general
Catálogo
Desplegar
Detalle
País
Core
Versión
Imagen
Plugins activos
Clúster
Concuerda
Último despliegue
Leído
Vacío
Core compatible
Etiquetas
sha256
Tamaño (bytes)
Subir un plugin
Archivo JAR
Subir
Despliegue
Origen
Estado
Versión del core
Creado por
Confirmado por
Confirmado
Actualizar
Volver a este
Usuario
Plugins
Filtrar
Verificación
Aceptado
Motivos
Alternativas
Preparar plan
Confirmar
Volver al despliegue #
Preparar la vuelta
Confirmar la vuelta
Cancelar
Ver el despliegue #
Tipo
Listo
Fallido
APROBADA
RECHAZADA
VERSION_INCOMPATIBLE
Reversión
LISTA
