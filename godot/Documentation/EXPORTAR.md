# Compilar y exportar

## Lo común
1. Godot **4.7.2 estable** (edición estándar, no .NET) y sus plantillas de exportación: Editor > Administrar plantillas de exportación.
2. Abrir `Godot_Project/project.godot` y dejar que importe los recursos.
3. Los seis perfiles ya están en Proyecto > Exportar. `Export_Presets/export_presets.cfg` es una copia de seguridad.

Todo de una vez, desde la carpeta que contiene `Godot_Project`:
```bash
Export_Presets/exporta.sh
```
O por partes:
```bash
Export_Presets/exporta.sh windows paquetes
```

| Quieres | Hace falta |
|---|---|
| Windows y Linux | Solo Godot |
| Instalador de Windows | NSIS 3 (`makensis`) |
| APK | JDK 17 o posterior, Android SDK, una clave |
| AAB | Lo mismo más la plantilla de Gradle. Descarga unos 500 MB la primera vez |
| iPhone y iPad | Un Mac con Xcode y una cuenta de desarrollador de Apple |

## Android
Android SDK con `platform-tools`, `platforms;android-36` y `build-tools;36.1.0`:
```bash
sdkmanager "platform-tools" "platforms;android-36" "build-tools;36.1.0"
```
En Godot, Editor > Configuración > Exportar > Android: ruta del JDK y del SDK.

**La clave la creas tú, una sola vez.** Si se pierde no se puede actualizar la app en la tienda. No la subas al repositorio.
```bash
keytool -genkeypair -v -keystore deadwood.keystore -alias deadwood -keyalg RSA -keysize 4096 -validity 10000
```
Godot la lee de estas variables, así la contraseña no queda en ningún archivo del proyecto:
```bash
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="$HOME/deadwood.keystore"
```
```bash
export GODOT_ANDROID_KEYSTORE_RELEASE_USER=deadwood
```
```bash
read -rs -p "Contraseña: " GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD && export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD
```
```bash
Export_Presets/exporta.sh android aab
```

El AAB que se entrega está **sin firmar**. Se puede firmar sin volver a exportarlo:
```bash
jarsigner -sigalg SHA256withRSA -digestalg SHA-256 -keystore deadwood.keystore DeadwoodGospel-1.0.0-sin-firmar.aab deadwood
```

En cada subida a Play hay que sumar uno a `version/code` en los dos perfiles de Android.

| Ajuste | Valor |
|---|---|
| Identificador | `com.deadwoodgospel.game`. Cámbialo **antes** de la primera publicación: después no se puede |
| Android mínimo y objetivo | 24 (Android 7) y 36 (Android 16) |
| Permisos | Solo vibración |
| Orientación | Horizontal, en los dos sentidos |
| Arquitecturas | APK: arm64. AAB: arm64 y arm de 32 bits |

## iOS y iPadOS
No existe ningún IPA: solo se puede compilar en un Mac. El proyecto de Xcode ya sale de aquí y los pasos son estos.

1. En el Mac, instala Xcode desde la App Store y ábrelo una vez para que acabe de instalar componentes.
2. Instala Godot 4.7.2 y sus plantillas, y abre `Godot_Project`.
3. Proyecto > Exportar > iOS. Cambia **App Store Team ID** (ahora `XXXXXXXXXX`, un hueco que no vale) por el tuyo: diez caracteres, en developer.apple.com > Membership. Cambia el identificador si quieres otro.
4. Exportar proyecto a `Builds/iOS/DeadwoodGospel/`.
5. Abre `DeadwoodGospel.xcodeproj`. En el destino DeadwoodGospel > Signing & Capabilities, marca «Automatically manage signing» y elige tu equipo. Xcode crea certificado y perfil.
6. Conecta un iPhone, actívale el modo de desarrollador (Ajustes > Privacidad y seguridad) y pulsa Ejecutar.
7. Para TestFlight o la App Store: Product > Archive y luego Distribute App.

Con una cuenta gratuita de Apple se puede instalar en tu propio iPhone durante siete días; para TestFlight hace falta la de pago.

Si App Store Connect avisa del error ITMS-90683, escribe una frase en Exportar > iOS > Privacy para el permiso que nombre (el motor declara cámara, fotos y micrófono, aunque el juego no los usa).

Ya configurado: iOS 14 o posterior, iPhone y iPad, horizontal, icono de 1024, pantalla de arranque, manifiesto de privacidad sin rastreo y ningún permiso.

## macOS
`Builds/macOS` sale firmado solo «ad hoc». Para repartirlo sin avisos hacen falta un certificado Developer ID y la notarización de Apple, que también piden un Mac.

## Windows
Sin firma digital SmartScreen avisa. Con un certificado de firma de código, en Exportar > Windows > Codesign.
