B=$(git merge-base HEAD main)
git rev-parse --short HEAD; git status --porcelain | wc -l
git diff --name-only "$B"...HEAD | grep -v -E '^(aidlc-docs/construction/U09-front/code/|bitacoras/U09-E\.md$|bitacoras/U09-E-evidencia/|revisiones/U09-E/)'; echo "fuera=$?"
git ls-files .kube .tls | wc -l
