import os
import subprocess
import sys
import time


def acik_mi(ayar):
    return bool(ayar.get("bildirim"))


def ac(ayar):
    ayar.set(bildirim=True, bildirim_gorulen=None)


def kapat(ayar):
    ayar.set(bildirim=False)


def kontrol(ayar, istemci, simdi=None):
    """Sunucuya sorar, gösterilecek bildirimleri (baslik, metin, etiket) listesi olarak döndürür."""
    simdi = simdi or time.localtime()
    cikti = []
    gelen = (istemci.duels() or {}).get("incoming") or []
    gorulen = ayar.get("bildirim_gorulen")
    if isinstance(gorulen, list):
        for x in gelen:
            if x["id"] not in gorulen:
                cikti.append(("Kapışma daveti", "%s seni %s seviyede kapışmaya çağırdı." % (x["from"], x["level"]), "davet-%s" % x["id"]))
    ayar.set(bildirim_gorulen=[x["id"] for x in gelen])
    gun = time.strftime("%Y-%m-%d", simdi)
    if simdi.tm_hour >= 19 and ayar.get("bildirim_seri") != gun:
        s = istemci.streaks() or {}
        if not s.get("claimed_today") and s.get("login_streak", 0) >= 2:
            cikti.append(("Serin bozulmak üzere", "%d günlük serin var. Bugün girip ödülünü almazsan serin bozulur." % s["login_streak"], "seri"))
            ayar.set(bildirim_seri=gun)
    return cikti


def sistem_bildirimi(baslik, metin):
    """İşletim sisteminin kendi bildirimi; olmadı ise False döner (çağıran uygulama içi kutu gösterir)."""
    try:
        if sys.platform == "darwin":
            kacis = lambda t: t.replace("\\", "\\\\").replace('"', '\\"')
            subprocess.run(["osascript", "-e", 'display notification "%s" with title "%s"' % (kacis(metin), kacis(baslik))],
                           timeout=5, check=True, capture_output=True)
            return True
        if sys.platform.startswith("linux") and "ANDROID_ARGUMENT" not in os.environ:
            subprocess.run(["notify-send", "-a", "Etimokart", baslik, metin], timeout=5, check=True, capture_output=True)
            return True
        if "ANDROID_ARGUMENT" in os.environ:
            from plyer import notification
            notification.notify(title=baslik, message=metin, app_name="Etimokart", timeout=10)
            return True
    except Exception:
        return False
    return False


def android_izin_iste():
    if "ANDROID_ARGUMENT" not in os.environ:
        return
    try:
        from android.permissions import Permission, request_permissions
        request_permissions(["android.permission.POST_NOTIFICATIONS"])
    except Exception:
        pass
