package com.example.you_and_me

import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.view.WindowManager
import androidx.activity.result.contract.ActivityResultContracts
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// FragmentActivity: lo exige el diálogo de huella o rostro.
class MainActivity : FlutterFragmentActivity() {
    private var widgets: MethodChannel? = null
    private var pendingPermission: MethodChannel.Result? = null
    private val askNotifications = registerForActivityResult(ActivityResultContracts.RequestPermission()) { granted ->
        pendingPermission?.success(granted)
        pendingPermission = null
    }

    companion object {
        /** Canal de la app abierta (o viva en segundo plano); null si no hay pantalla de Flutter. */
        @Volatile var channel: MethodChannel? = null

        /** Se abrió la app: el trabajo en segundo plano debe apartarse. */
        @Volatile var opened = false
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "youandme/reminders").setMethodCallHandler { call, result ->
            when (call.method) {
                "permission" -> {
                    if (Reminders.allowed(this)) {
                        result.success(true)
                    } else if (call.arguments == true && Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU && pendingPermission == null) {
                        pendingPermission = result
                        askNotifications.launch(android.Manifest.permission.POST_NOTIFICATIONS)
                    } else {
                        result.success(false)
                    }
                }
                "schedule" -> {
                    @Suppress("UNCHECKED_CAST")
                    Reminders.set(applicationContext, call.arguments as List<Map<*, *>>)
                    // sin widgets, el trabajo en segundo plano sigue vivo para mantener los avisos al día
                    if (Reminders.wanted(applicationContext)) WidgetRefresh.schedule(applicationContext)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
        widgets = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "youandme/widgets").also {
            channel = it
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

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        channel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    // Toque en un widget con la app ya abierta.
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        intent.getStringExtra(WIDGET_ROUTE)?.let { widgets?.invokeMethod("open", it) }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        opened = true
        super.onCreate(savedInstanceState)
        // Los widgets que ya estaban puestos antes de esta versión empiezan a actualizarse solos.
        if (Widgets.anyPlaced(applicationContext) || Reminders.wanted(applicationContext)) WidgetRefresh.schedule(applicationContext)
        // La lista de apps recientes no muestra lo que había en pantalla.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            setRecentsScreenshotEnabled(false) // las capturas de pantalla siguen funcionando
        } else {
            // Antes de Android 13 la única forma es esta, que además impide las capturas.
            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        }
    }
}
