package org.etimokart.app;

import android.app.Activity;
import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.ActivityNotFoundException;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.view.WindowInsets;
import android.webkit.JavascriptInterface;
import android.webkit.RenderProcessGoneDetail;
import android.webkit.WebChromeClient;
import android.webkit.WebResourceRequest;
import android.webkit.WebResourceResponse;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.FrameLayout;

import java.io.IOException;

public class Ana extends Activity {
    private static final String KANAL = "genel";
    private WebView web;

    @Override
    protected void onCreate(Bundle durum) {
        super.onCreate(durum);
        FrameLayout kok = new FrameLayout(this);
        kok.setBackgroundColor(getColor(R.color.zemin));
        if (Build.VERSION.SDK_INT >= 30) {
            kok.setOnApplyWindowInsetsListener((v, ic) -> {
                android.graphics.Insets b = ic.getInsets(WindowInsets.Type.systemBars() | WindowInsets.Type.displayCutout() | WindowInsets.Type.ime());
                v.setPadding(b.left, b.top, b.right, b.bottom);
                return WindowInsets.CONSUMED;
            });
        }
        setContentView(kok);
        kur(kok, durum);
    }

    private void kur(FrameLayout kok, Bundle durum) {
        web = new WebView(this);
        web.setBackgroundColor(getColor(R.color.zemin));
        WebSettings a = web.getSettings();
        a.setJavaScriptEnabled(true);
        a.setDomStorageEnabled(true);
        a.setAllowFileAccess(false);
        a.setAllowContentAccess(false);
        a.setTextZoom(100);
        web.setWebChromeClient(new WebChromeClient());
        web.setWebViewClient(new Istemci(kok));
        web.addJavascriptInterface(new Kopru(), "EtimokartAndroid");
        kok.addView(web);
        if (durum == null || web.restoreState(durum) == null) {
            web.loadUrl(BuildConfig.SUNUCU + "/");
        }
    }

    private class Istemci extends WebViewClient {
        private final FrameLayout kok;

        Istemci(FrameLayout kok) {
            this.kok = kok;
        }

        private boolean bizim(Uri u) {
            Uri s = Uri.parse(BuildConfig.SUNUCU);
            return s.getScheme().equals(u.getScheme()) && s.getAuthority().equals(u.getAuthority());
        }

        @Override
        public WebResourceResponse shouldInterceptRequest(WebView v, WebResourceRequest r) {
            Uri u = r.getUrl();
            String yol = u.getPath();
            if (!"GET".equals(r.getMethod()) || !bizim(u) || yol == null || yol.startsWith("/api/") || yol.contains("..")) {
                return null;
            }
            String ad = yol.equals("/stil.css") || yol.startsWith("/yazi/") || yol.startsWith("/kozmetik/") ? yol.substring(1) : "index.html";
            String tur = ad.endsWith(".css") ? "text/css" : ad.endsWith(".woff2") ? "font/woff2" : ad.endsWith(".png") ? "image/png" : "text/html";
            try {
                return new WebResourceResponse(tur, "utf-8", getAssets().open("site/" + ad));
            } catch (IOException e) {
                return null;
            }
        }

        @Override
        public boolean shouldOverrideUrlLoading(WebView v, WebResourceRequest r) {
            Uri u = r.getUrl();
            if (bizim(u) && !String.valueOf(u.getPath()).startsWith("/api/download/")) {
                return false;
            }
            try {
                startActivity(new Intent(Intent.ACTION_VIEW, u));
            } catch (ActivityNotFoundException e) {
                return true;
            }
            return true;
        }

        @Override
        public boolean onRenderProcessGone(WebView v, RenderProcessGoneDetail d) {
            kok.removeView(v);
            v.destroy();
            kur(kok, null);
            return true;
        }
    }

    private class Kopru {
        @JavascriptInterface
        public boolean izinVar() {
            return Build.VERSION.SDK_INT < 33 || checkSelfPermission("android.permission.POST_NOTIFICATIONS") == PackageManager.PERMISSION_GRANTED;
        }

        @JavascriptInterface
        public void izinIste() {
            runOnUiThread(() -> {
                if (izinVar()) {
                    sonuc(true);
                } else {
                    requestPermissions(new String[] {"android.permission.POST_NOTIFICATIONS"}, 1);
                }
            });
        }

        @JavascriptInterface
        public void bildir(String baslik, String metin, String etiket) {
            if (!izinVar()) {
                return;
            }
            NotificationManager y = getSystemService(NotificationManager.class);
            Notification.Builder b;
            if (Build.VERSION.SDK_INT >= 26) {
                y.createNotificationChannel(new NotificationChannel(KANAL, "Etimokart", NotificationManager.IMPORTANCE_DEFAULT));
                b = new Notification.Builder(Ana.this, KANAL);
            } else {
                b = new Notification.Builder(Ana.this);
            }
            Intent ac = new Intent(Ana.this, Ana.class).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP);
            b.setSmallIcon(R.drawable.ic_bildirim).setContentTitle(baslik).setContentText(metin).setAutoCancel(true)
                    .setContentIntent(PendingIntent.getActivity(Ana.this, 0, ac, PendingIntent.FLAG_IMMUTABLE));
            y.notify(etiket, 1, b.build());
        }
    }

    private void sonuc(boolean tamam) {
        web.evaluateJavascript("window.izinSonucu && izinSonucu(" + tamam + ")", null);
    }

    @Override
    public void onRequestPermissionsResult(int kod, String[] izinler, int[] cevap) {
        sonuc(cevap.length > 0 && cevap[0] == PackageManager.PERMISSION_GRANTED);
    }

    @Override
    public void onBackPressed() {
        if (web.canGoBack()) {
            web.goBack();
        } else {
            super.onBackPressed();
        }
    }

    @Override
    protected void onSaveInstanceState(Bundle durum) {
        super.onSaveInstanceState(durum);
        web.saveState(durum);
    }
}
