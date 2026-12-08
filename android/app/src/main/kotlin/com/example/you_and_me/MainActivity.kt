package com.example.you_and_me

import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// FragmentActivity: lo exige el diálogo de huella o rostro.
class MainActivity : FlutterFragmentActivity() {
    private var widgets: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        widgets = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "youandme/widgets").also {
            it.setMethodCallHandler { call, result ->
                when (call.method) {
                    "update" -> {
                        Widgets.save(applicationContext, call.arguments as Map<*, *>)
                        result.success(null)
                    }
                    "preview" -> {
                        val image = runCatching {
                            Widgets.preview(
                                applicationContext, call.argument<String>("id")!!,
                                call.argument<Map<String, String>>("data")!!,
                                call.argument<Int>("width")!!, call.argument<Int>("height")!!,
                            )
                        }.getOrNull() // sin vista previa la pantalla sigue sirviendo
                        result.success(image)
                    }
                    "pin" -> result.success(Widgets.pin(this, call.arguments as String))
                    "takeLaunch" -> {
                        result.success(intent?.getStringExtra(WIDGET_ROUTE))
                        intent?.removeExtra(WIDGET_ROUTE)
                    }
                    else -> result.notImplemented()
                }
            }
        }
    }

    // Toque en un widget con la app ya abierta.
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        intent.getStringExtra(WIDGET_ROUTE)?.let { widgets?.invokeMethod("open", it) }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // La lista de apps recientes no muestra lo que había en pantalla.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            setRecentsScreenshotEnabled(false) // las capturas de pantalla siguen funcionando
        } else {
            // Antes de Android 13 la única forma es esta, que además impide las capturas.
            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        }
    }
}
