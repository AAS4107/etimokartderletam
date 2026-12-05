"""Calistirma sirasinda girilen sunucu adresini api.py'ye yazar (bos ise dokunmaz)."""
import os, re
u = os.environ.get("API", "").strip()
if u:
    if not re.match(r"^https?://[A-Za-z0-9._:\-/]+$", u):
        raise SystemExit("Gecersiz API adresi: %r" % u)
    s = open("api.py", encoding="utf-8").read()
    s2 = re.sub(r'(os\.environ\.get\("ETIMOKART_API", ")[^"]*("\))', lambda m: m.group(1) + u + m.group(2), s, count=1)
    if s2 == s and u not in s:
        raise SystemExit("API_URL satiri bulunamadi")
    open("api.py", "w", encoding="utf-8").write(s2)
    print("API adresi:", u)
