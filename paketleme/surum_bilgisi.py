"""Windows exe icin surum bilgisi dosyasi uretir (PyInstaller --version-file).
Kullanim: python paketleme/surum_bilgisi.py 5.0 surum_bilgisi.txt"""
import sys

surum = sys.argv[1] if len(sys.argv) > 1 else "5.0"
cikti = sys.argv[2] if len(sys.argv) > 2 else "surum_bilgisi.txt"
parcalar = [int(p) for p in surum.split(".") if p.isdigit()][:4]
parcalar += [0] * (4 - len(parcalar))
v = tuple(parcalar)
metin = f"""VSVersionInfo(
  ffi=FixedFileInfo(filevers={v}, prodvers={v}, mask=0x3f, flags=0x0, OS=0x40004, fileType=0x1, subtype=0x0, date=(0, 0)),
  kids=[
    StringFileInfo([StringTable('040904B0', [
      StringStruct('CompanyName', 'Etimokart'),
      StringStruct('FileDescription', 'Etimokart kelime kokeni oyunu'),
      StringStruct('FileVersion', '{surum}'),
      StringStruct('InternalName', 'Etimokart'),
      StringStruct('LegalCopyright', 'Etimokart'),
      StringStruct('OriginalFilename', 'Etimokart.exe'),
      StringStruct('ProductName', 'Etimokart'),
      StringStruct('ProductVersion', '{surum}')])]),
    VarFileInfo([VarStruct('Translation', [1033, 1200])])
  ]
)
"""
with open(cikti, "w", encoding="utf-8") as f:
    f.write(metin)
