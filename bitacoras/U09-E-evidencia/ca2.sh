d=aidlc-docs/construction/U09-front/code/evidencia/recorrido
ls "$d" | grep -c '^paso-'
grep -l '^FALLA' "$d"/paso-*.txt; echo "fallas=$?"
head -3 "$d"/paso-*.txt
grep -h -E '^(GET|POST) ' "$d"/paso-07-*.txt | grep -c '^POST /api/despliegues'
for n in 06 07; do grep -h -A1 'resourceVersion' "$d"/paso-$n-*.txt; done
grep -h -E '^POST /api/despliegues/[0-9]+/(confirmacion|reversion) ' "$d"/paso-*.txt
python3 -I - "$d" <<'PY'
import glob, json, re, sys
ult = sorted(glob.glob(sys.argv[1] + "/paso-11-*.txt"))[0]
texto = open(ult, encoding="utf-8").read()
hist = json.loads(re.findall(r"^\[\{\"id\".*$", texto, re.M)[-1])
print([(h["tipo"], h["estado"], h["creadoPor"], h["confirmadoPor"]) for h in hist[:3]])
PY
