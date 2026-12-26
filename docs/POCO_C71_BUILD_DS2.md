# Compilar Bonfire para probar DS2 en el POCO C71

Esta ruta crea una **APK Debug nativa de Bonfire con DS2**. Omite DS1 Xbox, DS1 PC/DXVK y DS3 para reducir tiempo de compilación, dependencias y tamaño. No es un APK UI-only ni un motor sustituido: incluye `libgame_ds2.so` compilada desde ReXGlue.

## Opción sin PC: compilar en GitHub Codespaces desde el navegador

GitHub permite crear un entorno Linux en la nube desde una rama y trabajar en él con VS Code en el navegador. Las cuentas personales Free y Pro tienen una cuota mensual incluida; el uso que exceda esa cuota puede requerir configurar pago. Consulta el coste que GitHub muestra antes de crear el entorno.

1. Abre la rama `perf/poco-c71-mali-g57` de este repositorio en GitHub.
2. Pulsa **Code → Codespaces → Create codespace on perf/poco-c71-mali-g57**.
3. Si te deja elegir máquina, usa una de al menos 4 núcleos y 16 GB de RAM; una máquina mayor puede ser necesaria si el C++ recompilado agota la memoria.
4. Cuando abra VS Code en el navegador, abre el terminal integrado.
5. Sube tu propio `Default.xex` a `assets/ds2/Default.xex` desde el explorador de archivos del Codespace. No lo añadas a Git ni lo publiques.
6. Ejecuta `bash tools/build-poco-c71-ds2-debug.sh`.
7. Si termina correctamente, descarga `app/build/outputs/apk/debug/app-debug.apk` desde el explorador de archivos de VS Code web.

La creación desde una rama y el uso en navegador están documentados por GitHub. La disponibilidad y el precio de cada tamaño de máquina dependen de la cuenta y de los límites vigentes.

## Requisitos del entorno de compilación

Usa Linux x86-64 (una máquina Linux o un entorno Linux remoto, por ejemplo un Codespace). El POCO C71 no es un entorno razonable para compilar este proyecto: el SDK y el C++ recompilado de DS2 requieren bastante RAM, espacio temporal y herramientas nativas.

Se necesitan JDK 17, Android SDK, Android NDK 28.2.13676358, CMake 3.25+, Ninja, Git, Python 3 y las herramientas habituales de compilación C/C++. El wrapper Gradle del repositorio fija la versión de Gradle.

## Archivos del juego

El generador necesita la copia legal de DS2 SotFS para Xbox 360, disco 1, extraída como:

`assets/ds2/Default.xex`

El script comprueba el SHA-1 fijado en `tools/versions.env` antes de generar C++. No se debe subir ese ejecutable a un repositorio público, a un artefacto público ni incluirlo en el APK. El APK no contiene el juego; el usuario importa sus archivos desde el launcher.

## Comando automatizado

El repositorio incluye `tools/build-poco-c71-ds2-debug.sh`, que comprueba el XEX y el entorno, prepara el SDK, genera DS2 y ejecuta la compilación Debug DS2-only en una sola llamada:

```bash
bash tools/build-poco-c71-ds2-debug.sh
```

## Preparar SDK y generar solo DS2

Desde la raíz del repositorio:

```bash
bash tools/setup-sdk.sh
bash tools/codegen.sh ds2
```

El primer comando descarga el SDK ReXGlue fijado por el proyecto, inicializa sus submódulos y aplica los parches Android. El segundo genera `generated/ds2/sources.cmake` y los fuentes C++ recompilados de DS2.

## Compilar APK Debug DS2-only

```bash
./gradlew :app:assembleDebug \
  -Pds.uiOnly=false \
  -Pds.buildDs1=false \
  -Pds.buildDs2=true \
  -Pds.buildDs1Pc=false \
  -Pds.buildDs3=false
```

El resultado esperado es:

`app/build/outputs/apk/debug/app-debug.apk`

Este build usa la variante Debug para que Gradle no exija los motores y artefactos adicionales de la distribución Release. Sigue siendo una compilación nativa de DS2. Comprueba que el APK contiene `lib/arm64-v8a/libgame_ds2.so` y que `HAS_DS2=true` en BuildConfig antes de instalarlo.

## Release completo

No uses `assembleRelease` para esta prueba. La configuración del proyecto exige DS1 Xbox, DS2, DS1 PC con ambos DXVK, runtime DS3, capa Vulkan Mali y AOT DS3. Esos componentes adicionales no son necesarios para validar la optimización de DS2 en el C71.

## Validación en el teléfono

Instala el APK Debug, importa los archivos de tu copia de DS2 desde el launcher y prueba primero el preset MINIMUM (360p, 30 FPS, ZeroFG desactivado). Registra FPS medio, 1% low, tiempos de CPU/GPU, RAM, temperatura, errores Vulkan y cortes de audio durante al menos cinco minutos en la misma zona. Después compara 540p. No declares 25–30 FPS sostenidos sin esa medición.
