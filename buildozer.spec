[app]
title = Etimokart
package.name = etimokart
package.domain = org.etimokart
source.dir = .
source.include_exts = py,png,jpg,kv,atlas,json
source.exclude_dirs = paketleme,belgeler,.github,.git,__pycache__,bin,.buildozer
source.exclude_patterns = etimokart.py,yol_tk.py,derle*,calistir*,workflow_build.yml,README.md,logo.ico
version = 6.0
icon.filename = %(source.dir)s/icon.png
icon.adaptive_foreground.filename = %(source.dir)s/icon_fg.png
icon.adaptive_background.filename = %(source.dir)s/icon_bg.png
presplash.filename = %(source.dir)s/presplash.png
android.presplash_color = #F7F7F2
requirements = python3,kivy==2.3.0,certifi,openssl,plyer
orientation = portrait
fullscreen = 0
android.permissions = INTERNET,POST_NOTIFICATIONS
android.api = 34
android.minapi = 24
android.ndk = 25b
android.ndk_api = 24
android.archs = arm64-v8a
android.allow_backup = False
android.accept_sdk_license = True
android.release_artifact = aab
p4a.branch = v2024.01.21

[buildozer]
log_level = 2
warn_on_root = 1
