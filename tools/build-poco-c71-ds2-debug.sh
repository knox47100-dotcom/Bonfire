#!/usr/bin/env bash
# Compila uma APK Debug nativa de Bonfire com DS2 apenas, para validar o perfil POCO C71.
# Nao inclui DS1, DS1 PC/DXVK ou DS3. Requer Linux x86-64 + Android SDK/NDK + JDK 17.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

XEX="$ROOT/assets/ds2/Default.xex"
if [[ ! -f "$XEX" ]]; then
  echo "ERRO: falta assets/ds2/Default.xex."
  echo "O gerador precisa do XEX da sua propria copia legal de Dark Souls II SotFS (Xbox 360, disco 1)."
  echo "O arquivo nao e baixado nem incluido no APK."
  exit 2
fi

if ! command -v java >/dev/null 2>&1; then
  echo "ERRO: Java/JDK 17 nao encontrado no PATH."
  exit 2
fi
if [[ -z "${ANDROID_HOME:-}${ANDROID_SDK_ROOT:-}" ]]; then
  echo "ERRO: configure ANDROID_HOME ou ANDROID_SDK_ROOT."
  exit 2
fi

echo "== Preparando o SDK ReXGlue e os patches Android =="
bash tools/setup-sdk.sh

echo "== Gerando o codigo nativo de DS2 =="
bash tools/codegen.sh ds2

echo "== Compilando APK Debug DS2-only =="
./gradlew :app:assembleDebug \
  -Pds.uiOnly=false \
  -Pds.buildDs1=false \
  -Pds.buildDs2=true \
  -Pds.buildDs1Pc=false \
  -Pds.buildDs3=false

APK="$ROOT/app/build/outputs/apk/debug/app-debug.apk"
if [[ ! -s "$APK" ]]; then
  echo "ERRO: Gradle terminou sem produzir $APK."
  exit 3
fi

echo "APK pronta: $APK"
echo "Verifique se lib/arm64-v8a/libgame_ds2.so esta dentro do APK antes de instalar."
