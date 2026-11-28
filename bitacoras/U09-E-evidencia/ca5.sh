d=aidlc-docs/construction/U09-front/code
awk '/^```/{b=!b;next} b' "$d/summary.md" | grep -v '^\$ ' | while IFS= read -r l; do
  [ -z "$l" ] && continue
  grep -rqxF -- "$l" "$d/evidencia" bitacoras/U09-A-evidencia bitacoras/U09-B-evidencia bitacoras/U09-C-evidencia bitacoras/U09-D-evidencia bitacoras/U09-E-evidencia revisiones/U09-A revisiones/U09-B revisiones/U09-C revisiones/U09-D || echo "NO LITERAL: $l"
done
grep -c '\[\.\.\.\]' "$d/summary.md"
