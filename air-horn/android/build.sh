#!/usr/bin/env bash
# Builds air-horn.apk with Ubuntu's Android tools:
#   apt-get install aapt apksigner dalvik-exchange android-sdk-platform-23 zipalign
set -euo pipefail
cd "$(dirname "$0")"
JAR=/usr/lib/android-sdk/platforms/android-23/android.jar
rm -rf build && mkdir -p build/gen build/obj build/apk
cp ../index.html assets/index.html
aapt package -f -m -J build/gen -M AndroidManifest.xml -S res -A assets -I "$JAR" -F build/apk/unsigned.apk
javac -source 8 -target 8 -nowarn -Xlint:-options -bootclasspath "$JAR" -d build/obj src/sd/airhorn/*.java build/gen/sd/airhorn/R.java
dalvik-exchange --dex --min-sdk-version=21 --output=build/apk/classes.dex build/obj
(cd build/apk && aapt add unsigned.apk classes.dex >/dev/null)
zipalign -f -p 4 build/apk/unsigned.apk build/apk/aligned.apk
[ -f release.keystore ] || keytool -genkeypair -keystore release.keystore -storepass airhorn123 -keypass airhorn123 \
  -alias airhorn -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Air Horn, C=SD" >/dev/null 2>&1
apksigner sign --ks release.keystore --ks-pass pass:airhorn123 --ks-key-alias airhorn --out ../air-horn.apk build/apk/aligned.apk
apksigner verify --verbose ../air-horn.apk | head -5
ls -la ../air-horn.apk
