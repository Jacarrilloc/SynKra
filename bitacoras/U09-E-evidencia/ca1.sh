f=aidlc-docs/construction/U09-front/code/summary.md
test -f "$f" && echo existe
grep -n '^## ' "$f"
for s in 'Qué expone' 'Cómo se prueba' 'Recorrido de la demo' 'Salidas reales' 'Desviaciones del diseño' 'Trazabilidad' 'Tareas' 'Candidatas abiertas' 'Cifras y su fuente'; do printf '%s ' "$s"; grep -c "^## $s\$" "$f"; done
for h in H-25 H-26 H-28; do printf '%s ' $h; grep -c "$h" "$f"; done
for c in C-133 C-134 C-135; do printf '%s ' $c; grep -c "$c" "$f"; done
for t in U09-T01 U09-T02 U09-T03 U09-T04 U09-T05 U09-T06 U09-T07 U09-T08 U09-T09; do printf '%s ' $t; grep -c "$t" "$f"; done
for k in '.NET 10' 'HttpMessageHandler' 'coreCompatible' 'reversión' 'Internal.Assets' 'kubeconform'; do printf '%s ' "$k"; sed -n '/^## Desviaciones del diseño/,/^## Trazabilidad/p' "$f" | grep -c -i -F -- "$k"; done
