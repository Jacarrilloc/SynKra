#!/usr/bin/env bash
# U09-E fase 3: evidencia de lo que construyó la unidad (expone.txt), de las tareas (tareas.txt) y de las candidatas (candidatas.txt).
# Desde la raíz del worktree. Solo lee (salvo escribir en evidencia/). Uso: bash bitacoras/U09-E-evidencia/fuentes.sh
set -u
cd "$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
E=aidlc-docs/construction/U09-front/code/evidencia
ORQ=/home/casdav/Projects/Master/wt-orq-U04/CANDIDATAS.md
cab() { echo "fecha: $(date -u +%Y-%m-%dT%H:%M:%SZ)"; echo "sha: $(git rev-parse HEAD)"; echo "nota: tomada justo antes de su propio commit"; echo "maquina: $(uname -m)"; }
{ cab
  echo "\$ git log -1 --format=%h -- front front.Tests deploy scripts"; git log -1 --format=%h -- front front.Tests deploy scripts
  echo "\$ git ls-files front | grep -v '^front/wwwroot/'"; git ls-files front | grep -v '^front/wwwroot/'
  echo "\$ grep -rhn '@page' front/Components/Pages"; grep -rhn '@page' front/Components/Pages
  echo "\$ grep -n 'public Task' front/Api/ApiSynkra*.cs"; grep -n 'public Task' front/Api/ApiSynkra*.cs
  echo "\$ docker image inspect localhost:5001/synkra-front:0.1.0 (RepoTags, Config.User, Config.ExposedPorts, Config.Entrypoint)"
  docker image inspect localhost:5001/synkra-front:0.1.0 --format 'RepoTags={{.RepoTags}}
User={{.Config.User}}
ExposedPorts={{.Config.ExposedPorts}}
Entrypoint={{.Config.Entrypoint}}'
  echo "\$ kubectl kustomize deploy/overlays/kind (objetos de synkra-front: kind namespace name)"
  kubectl kustomize deploy/overlays/kind | python3 -I -c "
import sys, re
for d in sys.stdin.read().split('\n---\n'):
    k = re.search(r'^kind: (.*)', d, re.M).group(1)
    n = re.search(r'^metadata:\n(?:  .*\n)*?  name: (.*)', d, re.M).group(1)
    ns = re.search(r'^metadata:\n(?:  .*\n)*?  namespace: (.*)', d, re.M)
    if 'front' in n: print(k, ns.group(1) if ns else '-', n)
"
  echo "\$ ls front.Tests"; ls front.Tests
  echo "\$ uname -m"; uname -m
} > "$E/expone.txt" 2>&1
{ cab
  echo "\$ git log --merges --oneline | grep U09"; git log --merges --oneline | grep U09
  echo "\$ gh pr list --state merged --limit 200 | grep U09"; gh pr list --state merged --limit 200 2>&1 | grep U09
  for u in A B C D; do
    echo "\$ ls revisiones/U09-$u | grep -v respuesta"; ls revisiones/U09-$u | grep -v respuesta
    for f in $(ls revisiones/U09-$u/ronda-[0-9].md); do echo "\$ grep -m1 '^VEREDICTO' $f"; grep -m1 '^VEREDICTO' "$f"; done
  done
} > "$E/tareas.txt" 2>&1
{ cab
  for f in "$ORQ" CANDIDATAS.md; do
    echo "\$ grep -E '^\\| C-[0-9]+ \\|' $f | grep -E '\\| [^|]*U09-[A-E][^|]*, ronda [0-9][^|]*\\|'"
    grep -E '^\| C-[0-9]+ \|' "$f" | grep -E '\| [^|]*U09-[A-E][^|]*, ronda [0-9][^|]*\|'
  done
} > "$E/candidatas.txt" 2>&1
# Sin nombres de personas ni el login en aidlc-docs: se sustituyen en las tres salidas (lo demas es literal).
sed -i -E 's#/home/[A-Za-z0-9_-]+/#$HOME/#g; s#(from )[A-Za-z0-9-]+/#\1#; s/de David/del responsable del proyecto/g; s/David/el responsable/g; s/Julian/el revisor/g' "$E/expone.txt" "$E/tareas.txt" "$E/candidatas.txt"
echo listo
