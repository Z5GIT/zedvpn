package com.zedvpn.app

import android.content.Context
import android.graphics.Color
import android.os.Handler
import android.os.Looper
import android.view.View
import android.view.ViewGroup
import android.webkit.JavascriptInterface
import android.webkit.WebChromeClient
import android.webkit.WebView
import android.webkit.WebViewClient
import androidx.annotation.Keep
import io.flutter.FlutterInjector
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory
import io.flutter.plugin.common.StandardMessageCodec
import org.json.JSONObject
import java.util.concurrent.ConcurrentHashMap

/** Native Android WebView host for the React + Glisse Look 2 UI. */
internal class GlisseHomeViewFactory(
    private val appContext: Context,
    private val channel: MethodChannel,
) : PlatformViewFactory(StandardMessageCodec.INSTANCE) {
    private val views = ConcurrentHashMap<Int, GlisseHomePlatformView>()

    override fun create(context: Context, viewId: Int, args: Any?): PlatformView {
        val params = args as? Map<*, *> ?: emptyMap<Any, Any>()
        val initialState = params["initialState"] as? Map<*, *> ?: emptyMap<Any, Any>()
        val view = GlisseHomePlatformView(appContext, initialState, channel) {
            views.remove(viewId)
        }
        views[viewId] = view
        return view
    }

    fun update(state: Map<*, *>) {
        views.values.forEach { it.update(state) }
    }
}

private class GlisseHomePlatformView(
    context: Context,
    initialState: Map<*, *>,
    private val channel: MethodChannel,
    private val onDispose: () -> Unit,
) : PlatformView {
    private val mainHandler = Handler(Looper.getMainLooper())
    private var latestState: Map<*, *> = initialState
    private val webView = WebView(context)

    init {
        webView.setBackgroundColor(Color.TRANSPARENT)
        webView.overScrollMode = View.OVER_SCROLL_NEVER
        webView.isVerticalScrollBarEnabled = false
        webView.isHorizontalScrollBarEnabled = false
        webView.settings.javaScriptEnabled = true
        webView.settings.domStorageEnabled = true
        webView.settings.databaseEnabled = false
        webView.settings.setSupportZoom(false)
        webView.settings.builtInZoomControls = false
        webView.settings.displayZoomControls = false
        webView.settings.allowFileAccess = false
        webView.settings.allowContentAccess = false
        webView.webChromeClient = WebChromeClient()
        webView.addJavascriptInterface(JsBridge(channel, mainHandler), "ZedBridge")
        webView.webViewClient = object : WebViewClient() {
            override fun onPageFinished(view: WebView, url: String) {
                super.onPageFinished(view, url)
                pushLatestState()
            }
        }

        // Read the Flutter-bundled page, then give it a secure HTTPS virtual
        // origin so the pinned ESM modules can load with browser CORS rules.
        try {
            val key = FlutterInjector.instance().flutterLoader()
                .getLookupKeyForAsset("assets/web/index.html")
            val html = context.assets.open(key).bufferedReader(Charsets.UTF_8).use { it.readText() }
            webView.loadDataWithBaseURL(
                "https://appassets.androidplatform.net/",
                html,
                "text/html",
                "UTF-8",
                null,
            )
        } catch (error: Exception) {
            val safeMessage = JSONObject.quote(error.message ?: "Web UI asset is missing")
            webView.loadDataWithBaseURL(
                "https://appassets.androidplatform.net/",
                "<meta name='viewport' content='width=device-width,initial-scale=1'><body style='font:16px sans-serif;background:#101b24;color:white;padding:24px'>Unable to load the Glisse interface.<br><pre>$safeMessage</pre></body>",
                "text/html",
                "UTF-8",
                null,
            )
        }
    }

    override fun getView(): View = webView

    fun update(state: Map<*, *>) {
        latestState = state
        mainHandler.post { pushLatestState() }
    }

    private fun pushLatestState() {
        val json = toJson(latestState)
        webView.evaluateJavascript("window.ZedApp && window.ZedApp.update($json);", null)
    }

    private fun toJson(map: Map<*, *>): String {
        val json = JSONObject()
        map.forEach { (key, value) ->
            if (key != null) json.put(key.toString(), value)
        }
        return json.toString()
    }

    override fun dispose() {
        onDispose()
        mainHandler.post {
            webView.stopLoading()
            webView.removeJavascriptInterface("ZedBridge")
            webView.webChromeClient = null
            webView.webViewClient = WebViewClient()
            webView.loadUrl("about:blank")
            webView.removeAllViews()
            webView.destroy()
        }
    }

    @Keep
    private class JsBridge(
        private val channel: MethodChannel,
        private val handler: Handler,
    ) {
        @JavascriptInterface
        fun postMessage(message: String) {
            handler.post { channel.invokeMethod("action", message) }
        }
    }
}
