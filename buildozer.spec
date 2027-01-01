[app]
title = Etimokart
package.name = etimokart
package.domain = org.etimokart
source.dir = .
source.include_exts = py,png,jpg,kv,atlas,json
source.exclude_dirs = .github,bin,.buildozer,build,dist,cikti,dmg,paketleme,belgeler,indirilen,tum,__pycache__
source.exclude_patterns = etimokart.py,api_adres.py,derle*,calistir*,*.bat,*.sh,*.command,*.zip,README.md
version = 1.0
requirements = python3,kivy==2.3.0,certifi,openssl,pyjnius
icon.filename = %(source.dir)s/icon.png
icon.adaptive_foreground.filename = %(source.dir)s/icon_fg.png
icon.adaptive_background.filename = %(source.dir)s/icon_bg.png
presplash.filename = %(source.dir)s/presplash.png
android.presplash_color = #F7F7F2
orientation = portrait
fullscreen = 0
android.permissions = INTERNET
android.api = 34
android.minapi = 24
android.ndk = 25b
android.ndk_api = 24
android.archs = arm64-v8a, armeabi-v7a
android.accept_sdk_license = True
# debug -> kurulabilir APK, release -> Play Store icin AAB
android.debug_artifact = apk
android.release_artifact = aab
p4a.branch = v2024.01.21

[buildozer]
log_level = 2
warn_on_root = 0
