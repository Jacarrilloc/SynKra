#!/usr/bin/env bash
# U09-E, decisión 7: las salidas reales de la punta, cada una completa (fecha, sha, comando y salida) en
# aidlc-docs/construction/U09-front/code/evidencia/<nombre>.txt. Desde la raíz del worktree: bash bitacoras/U09-E-evidencia/corre.sh <pruebas|filtros|verificadores>
set -u
cd "$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
E=aidlc-docs/construction/U09-front/code/evidencia
mkdir -p "$E"
cab() { { echo "fecha: $(date -u +%Y-%m-%dT%H:%M:%SZ)"; echo "sha: $(git rev-parse HEAD)"; echo "nota: tomada justo antes de su propio commit"; echo "maquina: $(uname -m)"; } ; }
run() { echo "\$ $*"; "$@"; }
case "${1:-}" in
pruebas)
  rm -rf front.Tests/TestResults
  { cab
    echo '$ scripts/dotnet-docker.sh test front.Tests --logger "trx;LogFileName=todo.trx" --results-directory front.Tests/TestResults; echo "salida=$?"'
    scripts/dotnet-docker.sh test front.Tests --logger "trx;LogFileName=todo.trx" --results-directory front.Tests/TestResults 2>&1; echo "salida=$?"
    echo '$ python3 -I bitacoras/U09-A-evidencia/trx.py front.Tests/TestResults/todo.trx'
    python3 -I bitacoras/U09-A-evidencia/trx.py front.Tests/TestResults/todo.trx
    echo '$ python3 -I bitacoras/U09-E-evidencia/conteo.py front.Tests/TestResults/todo.trx'
    python3 -I bitacoras/U09-E-evidencia/conteo.py front.Tests/TestResults/todo.trx
  } > "$E/pruebas.txt" 2>&1 ;;
filtros)
  rm -rf front.Tests/TestResults
  { cab
    for f in CatalogoTest DesplegarTest DetalleTest; do
      echo "\$ scripts/dotnet-docker.sh test front.Tests --filter $f --logger \"trx;LogFileName=$f.trx\" --results-directory front.Tests/TestResults; echo \"salida=\$?\""
      scripts/dotnet-docker.sh test front.Tests --filter "$f" --logger "trx;LogFileName=$f.trx" --results-directory front.Tests/TestResults 2>&1; echo "salida=$?"
      echo "\$ python3 -I bitacoras/U09-A-evidencia/trx.py front.Tests/TestResults/$f.trx"
      python3 -I bitacoras/U09-A-evidencia/trx.py "front.Tests/TestResults/$f.trx"
    done
    echo '$ grep -rniE "semver|compatib" front/ --exclude-dir=bin --exclude-dir=obj | grep -vE "(\bstring |\bbool |\.)(Core)?Compatible\b" | grep -vE ">[^<>]*[Cc]ompatib[^<>]*</(th|td|span|label|caption|h[1-6])>"; echo "resto=$?"'
    grep -rniE "semver|compatib" front/ --exclude-dir=bin --exclude-dir=obj | grep -vE '(\bstring |\bbool |\.)(Core)?Compatible\b' | grep -vE '>[^<>]*[Cc]ompatib[^<>]*</(th|td|span|label|caption|h[1-6])>'; echo "resto=$?"
  } > "$E/filtros.txt" 2>&1 ;;
verificadores)
  { cab
    echo '$ kubectl kustomize deploy/overlays/kind | python3 -I scripts/verificar-front.py'
    kubectl kustomize deploy/overlays/kind | python3 -I scripts/verificar-front.py 2>&1
    echo '$ bash scripts/verificar-imagenes.sh'
    bash scripts/verificar-imagenes.sh 2>&1
    echo "salida=$?"
  } > "$E/verificadores.txt" 2>&1 ;;
*) echo "uso: corre.sh pruebas|filtros|verificadores" >&2; exit 2 ;;
esac
echo "listo $1"
