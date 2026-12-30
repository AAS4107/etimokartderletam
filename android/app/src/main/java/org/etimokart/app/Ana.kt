package org.etimokart.app

import android.app.Activity
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.view.WindowInsets
import android.webkit.JavascriptInterface
import android.webkit.RenderProcessGoneDetail
import android.webkit.WebChromeClient
import android.webkit.WebResourceRequest
import android.webkit.WebResourceResponse
import android.webkit.WebView
import android.webkit.WebViewClient
import android.widget.FrameLayout
import java.io.IOException

private const val KANAL = "genel"
private const val BILDIRIM_IZNI = "android.permission.POST_NOTIFICATIONS"

class Ana : Activity() {
    private lateinit var web: WebView

    override fun onCreate(durum: Bundle?) {
        super.onCreate(durum)
        val kok = FrameLayout(this)
        kok.setBackgroundColor(getColor(R.color.zemin))
        if (Build.VERSION.SDK_INT >= 30) {
            kok.setOnApplyWindowInsetsListener { v, ic ->
                val b = ic.getInsets(WindowInsets.Type.systemBars() or WindowInsets.Type.displayCutout() or WindowInsets.Type.ime())
                v.setPadding(b.left, b.top, b.right, b.bottom)
                WindowInsets.CONSUMED
            }
        }
        setContentView(kok)
        kur(kok, durum)
    }

    private fun kur(kok: FrameLayout, durum: Bundle?) {
        web = WebView(this).apply {
            setBackgroundColor(getColor(R.color.zemin))
            settings.javaScriptEnabled = true
            settings.domStorageEnabled = true
            settings.allowFileAccess = false
            settings.allowContentAccess = false
            settings.textZoom = 100
            webChromeClient = WebChromeClient()
            webViewClient = Istemci(kok)
            addJavascriptInterface(Kopru(), "EtimokartAndroid")
        }
        kok.addView(web)
        if (durum == null || web.restoreState(durum) == null) web.loadUrl(BuildConfig.SUNUCU + "/")
    }

    private inner class Istemci(private val kok: FrameLayout) : WebViewClient() {
        private fun bizim(u: Uri): Boolean {
            val s = Uri.parse(BuildConfig.SUNUCU)
            return s.scheme == u.scheme && s.authority == u.authority
        }

        override fun shouldInterceptRequest(v: WebView, r: WebResourceRequest): WebResourceResponse? {
            val u = r.url
            val yol = u.path ?: return null
            if (r.method != "GET" || !bizim(u) || yol.startsWith("/api/") || ".." in yol) return null
            val ad = if (yol == "/stil.css" || yol.startsWith("/yazi/") || yol.startsWith("/kozmetik/")) yol.substring(1) else "index.html"
            val tur = when (ad.substringAfterLast('.')) {
                "css" -> "text/css"
                "woff2" -> "font/woff2"
                "png" -> "image/png"
                else -> "text/html"
            }
            return try {
                WebResourceResponse(tur, "utf-8", assets.open("site/$ad"))
            } catch (e: IOException) {
                null
            }
        }

        override fun shouldOverrideUrlLoading(v: WebView, r: WebResourceRequest): Boolean {
            val u = r.url
            if (bizim(u) && u.path?.startsWith("/api/download/") != true) return false
            try {
                startActivity(Intent(Intent.ACTION_VIEW, u))
            } catch (e: ActivityNotFoundException) {
                return true
            }
            return true
        }

        override fun onRenderProcessGone(v: WebView, d: RenderProcessGoneDetail): Boolean {
            kok.removeView(v)
            v.destroy()
            kur(kok, null)
            return true
        }
    }

    private inner class Kopru {
        @JavascriptInterface
        fun izinVar(): Boolean =
            Build.VERSION.SDK_INT < 33 || checkSelfPermission(BILDIRIM_IZNI) == PackageManager.PERMISSION_GRANTED

        @JavascriptInterface
        fun izinIste() = runOnUiThread {
            if (izinVar()) sonuc(true) else requestPermissions(arrayOf(BILDIRIM_IZNI), 1)
        }

        @JavascriptInterface
        fun bildir(baslik: String, metin: String, etiket: String) {
            if (!izinVar()) return
            val y = getSystemService(NotificationManager::class.java)
            val b = if (Build.VERSION.SDK_INT >= 26) {
                y.createNotificationChannel(NotificationChannel(KANAL, "Etimokart", NotificationManager.IMPORTANCE_DEFAULT))
                Notification.Builder(this@Ana, KANAL)
            } else {
                @Suppress("DEPRECATION")
                Notification.Builder(this@Ana)
            }
            val ac = Intent(this@Ana, Ana::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP)
            b.setSmallIcon(R.drawable.ic_bildirim).setContentTitle(baslik).setContentText(metin).setAutoCancel(true)
                .setContentIntent(PendingIntent.getActivity(this@Ana, 0, ac, PendingIntent.FLAG_IMMUTABLE))
            y.notify(etiket, 1, b.build())
        }
    }

    private fun sonuc(tamam: Boolean) = web.evaluateJavascript("window.izinSonucu && izinSonucu($tamam)", null)

    override fun onRequestPermissionsResult(kod: Int, izinler: Array<out String>, cevap: IntArray) {
        sonuc(cevap.isNotEmpty() && cevap[0] == PackageManager.PERMISSION_GRANTED)
    }

    @Deprecated("Android 13 öncesi için")
    override fun onBackPressed() {
        @Suppress("DEPRECATION")
        if (web.canGoBack()) web.goBack() else super.onBackPressed()
    }

    override fun onSaveInstanceState(durum: Bundle) {
        super.onSaveInstanceState(durum)
        web.saveState(durum)
    }
}
