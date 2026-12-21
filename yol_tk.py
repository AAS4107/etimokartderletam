import tkinter as tk


class YolEkranlari:
    """Etimoyol, basarimlar, seriler ve Etimozeka ekranlari (Tk)."""

    def _sekmeler(self, aktif):
        bar = tk.Frame(self.body, bg=self.pal["bg"])
        bar.pack(fill="x", padx=18, pady=(0, 6))
        for ad, fn in (("Etimoyol", self.screen_yol), ("Başarımlar", self.screen_basarim), ("Seriler", self.screen_seri)):
            renk = "#0ea5e9" if ad == aktif else "#475569"
            self.button(bar, ad, fn, renk, size=11).pack(side="left", padx=(0, 8))

    def _liste(self):
        holder = tk.Frame(self.body, bg=self.pal["bg"])
        holder.pack(fill="both", expand=True, padx=18, pady=6)
        return self.scroll(holder)

    def _odul_yazi(self, o):
        if not o:
            return "-"
        p = []
        if o.get("gold"):
            p.append("%s altın" % o["gold"])
        if o.get("jeton"):
            p.append("%s jeton" % o["jeton"])
        it = o.get("item")
        if it:
            p.append(it.get("name", "eşya"))
        return ", ".join(p) or "-"

    def _yenile(self, fn):
        def ok(_=None):
            self.refresh_me(fn)
        return ok

    def _hata(self, e):
        self.notice("Olmadı", str(e))

    # ---------------------------------------------------------- Etimoyol
    def screen_yol(self):
        self.clear()
        self._on_menu = False
        self.topbar("Etimoyol", self.screen_menu)
        self.fab()
        self._sekmeler("Etimoyol")
        inner = self._liste()
        msg = self.label(inner, "Yükleniyor…", 12, color=self.pal["sub"])
        msg.pack(pady=20)

        def ok(p):
            msg.destroy()
            c = self.card(inner)
            c.pack(fill="x", pady=4)
            self.label(c, p.get("title", "Etimoyol"), 16, True).pack(anchor="w")
            self.label(c, "Basamak %s / %s   ·   Jeton: %s   ·   Altın: %s" % (
                p["tier"], p["tiers_total"], p["jeton"], p["gold"]), 11, color=self.pal["sub"]).pack(anchor="w", pady=(2, 0))
            self.label(c, "Sonraki basamağa: %s / %s jeton   ·   Bugün kalan: %s" % (
                p["into_tier"], p["jeton_per_tier"], p["daily_jeton_left"]), 11, color=self.pal["sub"]).pack(anchor="w")
            row = tk.Frame(c, bg=c.cget("bg"))
            row.pack(anchor="w", pady=(8, 0))
            self.button(row, "Hepsini al", lambda: self.call(self.client.pass_claim_all, self._yenile(self.screen_yol), self._hata),
                        "#16a085", size=11).pack(side="left", padx=(0, 8))
            if not p["premium"]:
                self.button(row, "Etimoyol Artı aç (%s altın)" % p["premium_cost"], lambda: self.confirm(
                    "Etimoyol Artı", "%s altın harcanacak. Onaylıyor musun?" % p["premium_cost"],
                    lambda: self.call(self.client.pass_premium, self._yenile(self.screen_yol), self._hata)),
                    "#8e44ad", size=11).pack(side="left")
            else:
                self.label(row, "Etimoyol Artı açık", 11, True, "#10b981").pack(side="left")
            for r in p["rewards"]:
                k = self.card(inner, 10)
                k.pack(fill="x", pady=3)
                self.label(k, "Basamak %s" % r["tier"], 12, True, "#0ea5e9" if r["reached"] else self.pal["sub"]).pack(anchor="w")
                for iz, ad in (("free", "Ücretsiz"), ("premium", "Artı")):
                    o = r.get(iz)
                    if not o:
                        continue
                    sat = tk.Frame(k, bg=k.cget("bg"))
                    sat.pack(fill="x", pady=1)
                    self.label(sat, "%s: %s" % (ad, self._odul_yazi(o)), 11).pack(side="left")
                    if o.get("claimed"):
                        self.label(sat, "Alındı", 11, True, "#10b981").pack(side="right")
                    elif r["reached"] and (iz == "free" or p["premium"]):
                        self.button(sat, "Al", lambda i=iz, t=r["tier"]: self.call(
                            lambda: self.client.pass_claim(i, t), self._yenile(self.screen_yol), self._hata), "#0ea5e9", size=10).pack(side="right")
                    else:
                        self.label(sat, "Kilitli", 11, color=self.pal["sub"]).pack(side="right")
        self.call(self.client.pass_info, ok, lambda e: msg.configure(text=str(e), fg="#ef4444"))

    # ---------------------------------------------------------- Başarımlar
    def screen_basarim(self):
        self.clear()
        self._on_menu = False
        self.topbar("Etimoyol", self.screen_menu)
        self.fab()
        self._sekmeler("Başarımlar")
        inner = self._liste()
        msg = self.label(inner, "Yükleniyor…", 12, color=self.pal["sub"])
        msg.pack(pady=20)

        def ok(d):
            msg.destroy()
            top = tk.Frame(inner, bg=self.pal["bg"])
            top.pack(fill="x", pady=4)
            self.label(top, "Tamamlanan: %s / %s" % (d["done"], d["total"]), 13, True).pack(side="left")
            self.button(top, "Hepsini al", lambda: self.call(
                lambda: self.client.achievement_claim("hepsi"), self._yenile(self.screen_basarim), self._hata),
                "#16a085", size=11).pack(side="right")
            for a in d["achievements"]:
                k = self.card(inner, 10)
                k.pack(fill="x", pady=3)
                sol = tk.Frame(k, bg=k.cget("bg"))
                sol.pack(side="left", fill="x", expand=True)
                self.label(sol, a["name"], 12, True).pack(anchor="w")
                self.label(sol, "%s   (%s / %s)" % (a["desc"], min(a["value"], a["target"]), a["target"]), 10,
                           color=self.pal["sub"], wraplength=520, justify="left").pack(anchor="w")
                self.label(sol, "Ödül: %s" % self._odul_yazi(a.get("reward")), 10, color=self.pal["sub"]).pack(anchor="w")
                if a.get("claimed"):
                    self.label(k, "Alındı", 11, True, "#10b981").pack(side="right")
                elif a["done"]:
                    self.button(k, "Al", lambda key=a["key"]: self.call(
                        lambda: self.client.achievement_claim(key), self._yenile(self.screen_basarim), self._hata),
                        "#0ea5e9", size=10).pack(side="right")
        self.call(self.client.achievements, ok, lambda e: msg.configure(text=str(e), fg="#ef4444"))

    # ---------------------------------------------------------- Seriler
    def screen_seri(self):
        self.clear()
        self._on_menu = False
        self.topbar("Etimoyol", self.screen_menu)
        self.fab()
        self._sekmeler("Seriler")
        inner = self._liste()
        msg = self.label(inner, "Yükleniyor…", 12, color=self.pal["sub"])
        msg.pack(pady=20)

        def ok(s):
            msg.destroy()
            c = self.card(inner)
            c.pack(fill="x", pady=4)
            self.label(c, "Giriş serin: %s gün   ·   En uzun: %s gün" % (s["login_streak"], s["best_login_streak"]), 14, True).pack(anchor="w")
            if s["claimed_today"]:
                self.label(c, "Bugünkü ödülü aldın.", 11, True, "#10b981").pack(anchor="w", pady=(6, 0))
            else:
                self.button(c, "Günlük ödülü al", lambda: self.call(
                    self.client.streak_claim, self._yenile(self.screen_seri), self._hata), "#0ea5e9", size=11).pack(anchor="w", pady=(8, 0))
            for d in s.get("cycle", []):
                k = self.card(inner, 8)
                k.pack(fill="x", pady=2)
                durum = {"claimed": "Alındı", "today": "Bugün", "locked": "Bekliyor"}.get(d.get("state"), str(d.get("state", "")))
                self.label(k, "%s. gün: %s" % (d["day"], self._odul_yazi(d)), 11).pack(side="left")
                self.label(k, durum, 11, True, color="#10b981" if d.get("state") == "claimed" else self.pal["sub"]).pack(side="right")
        self.call(self.client.streaks, ok, lambda e: msg.configure(text=str(e), fg="#ef4444"))

    # ---------------------------------------------------------- Etimozeka
    def screen_zeka(self):
        self.clear()
        self._on_menu = False
        self.topbar("Etimozeka", self.screen_menu)
        self.label(self.body, "Kelime kökenleri ve Etimokart hakkında sor.", 11, color=self.pal["sub"]).pack(anchor="w", padx=22)
        kutu = tk.Text(self.body, wrap="word", relief="flat", bg=self.pal["card"], fg=self.pal["fg"],
                       font=("Helvetica", 12), padx=12, pady=10, state="disabled")
        kutu.pack(fill="both", expand=True, padx=18, pady=8)
        kutu.tag_configure("ben", foreground="#0ea5e9", font=("Helvetica", 12, "bold"))
        kutu.tag_configure("zeka", foreground=self.pal["fg"])

        def yaz(tag, metin):
            kutu.configure(state="normal")
            kutu.insert("end", metin + "\n\n", tag)
            kutu.configure(state="disabled")
            kutu.see("end")
        yaz("zeka", "Merhaba, ben Etimozeka. Bir kelimenin kökenini ya da sitenin nasıl kullanıldığını sorabilirsin.")
        alt = tk.Frame(self.body, bg=self.pal["bg"])
        alt.pack(fill="x", padx=18, pady=(0, 14))
        giris = self.entry(alt, size=13, width=40)
        giris.pack(side="left", fill="x", expand=True, ipady=6)
        giris.focus_set()
        durum = {"bekle": False}

        def gonder(_e=None):
            m = giris.get().strip()
            if not m or durum["bekle"]:
                return
            giris.delete(0, "end")
            yaz("ben", m)
            durum["bekle"] = True
            yaz("zeka", "Düşünüyorum…")

            def bitti(metin):
                durum["bekle"] = False
                kutu.configure(state="normal")
                kutu.delete("end-3l", "end-1c")
                kutu.configure(state="disabled")
                yaz("zeka", metin)
            self.call(lambda: self.client.zeka(m), lambda r: bitti(r.get("answer", "")), lambda e: bitti(str(e)))
        giris.bind("<Return>", gonder)
        self.button(alt, "Sor", gonder, "#0ea5e9", size=11).pack(side="left", padx=(8, 0))
