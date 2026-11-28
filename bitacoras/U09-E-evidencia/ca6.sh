B=$(git merge-base HEAD main)
git diff --stat "$B"...HEAD -- front front.Tests backend core verificador plugin-api plugins init-descarga deploy scripts Makefile gradle build.gradle.kts settings.gradle.kts | tail -1
echo "fin"
