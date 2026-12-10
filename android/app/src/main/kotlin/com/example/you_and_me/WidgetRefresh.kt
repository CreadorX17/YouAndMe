package com.example.you_and_me

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Handler
import android.os.Looper
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.ExistingWorkPolicy
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.Worker
import androidx.work.WorkerParameters
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel
import java.util.Calendar
import java.util.Locale
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit

/** Pone los widgets al día sin que la persona abra la app. */
object WidgetRefresh {
    private const val PERIODIC = "widgets-refresh"
    private const val MIDNIGHT = "widgets-midnight"

    /** Cada 30 minutos y un poco después de la medianoche, que es cuando cambia el día. */
    fun schedule(context: Context) {
        val work = WorkManager.getInstance(context)
        work.enqueueUniquePeriodicWork(
            PERIODIC, ExistingPeriodicWorkPolicy.KEEP,
            PeriodicWorkRequestBuilder<WidgetRefreshWorker>(30, TimeUnit.MINUTES, 10, TimeUnit.MINUTES).build(),
        )
        val next = Calendar.getInstance().apply {
            add(Calendar.DAY_OF_YEAR, 1)
            set(Calendar.HOUR_OF_DAY, 0); set(Calendar.MINUTE, 1); set(Calendar.SECOND, 0); set(Calendar.MILLISECOND, 0)
        }
        work.enqueueUniqueWork(
            MIDNIGHT, ExistingWorkPolicy.REPLACE,
            OneTimeWorkRequestBuilder<WidgetRefreshWorker>()
                .setInitialDelay(next.timeInMillis - System.currentTimeMillis(), TimeUnit.MILLISECONDS).build(),
        )
    }

    fun cancel(context: Context) {
        val work = WorkManager.getInstance(context)
        work.cancelUniqueWork(PERIODIC)
        work.cancelUniqueWork(MIDNIGHT)
    }
}

/** Tras actualizar la app se retoma el trabajo, porque el sistema no avisa a los widgets ya colocados. */
class WidgetRefreshReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        Reminders.rearm(context)
        if (Widgets.anyPlaced(context)) WidgetRefresh.schedule(context)
    }
}

class WidgetRefreshWorker(context: Context, params: WorkerParameters) : Worker(context, params) {
    override fun doWork(): Result {
        val context = applicationContext
        if (!Widgets.anyPlaced(context) && !Reminders.wanted(context)) {
            WidgetRefresh.cancel(context)
            return Result.success()
        }
        WidgetRefresh.schedule(context) // deja preparada la próxima medianoche
        val main = Handler(Looper.getMainLooper())

        // App abierta o en segundo plano: ella misma se sincroniza y pinta (tiene la sesión en memoria).
        if (MainActivity.channel != null) {
            main.post { MainActivity.channel?.invokeMethod("refresh", null) }
            return Result.success()
        }

        // App cerrada: se arranca Flutter sin pantalla solo para sincronizar y calcular los widgets.
        MainActivity.opened = false
        val done = CountDownLatch(1)
        var engine: FlutterEngine? = null
        main.post {
            try {
                val loader = FlutterInjector.instance().flutterLoader()
                loader.startInitialization(context)
                loader.ensureInitializationComplete(context, null)
                val created = FlutterEngine(context).also { engine = it }
                MethodChannel(created.dartExecutor.binaryMessenger, "youandme/widgets_background")
                    .setMethodCallHandler { call, result ->
                        when (call.method) {
                            "update" -> {
                                Widgets.save(context, call.arguments as Map<*, *>)
                                result.success(null)
                            }
                            "reminders" -> {
                                @Suppress("UNCHECKED_CAST")
                                Reminders.set(context, call.arguments as List<Map<*, *>>)
                                result.success(null)
                            }
                            "done" -> {
                                result.success(null)
                                done.countDown()
                            }
                            else -> result.notImplemented()
                        }
                    }
                created.dartExecutor.executeDartEntrypoint(
                    DartExecutor.DartEntrypoint(loader.findAppBundlePath(), "widgetsBackground"),
                    listOf(Locale.getDefault().language),
                )
            } catch (_: Throwable) {
                done.countDown()
            }
        }
        // Si alguien abre la app mientras tanto, se deja paso: dos copias no deben escribir a la vez.
        var waited = 0L
        while (waited < 90_000 && !done.await(250, TimeUnit.MILLISECONDS)) {
            waited += 250
            if (MainActivity.opened) break
        }
        main.post { engine?.destroy() }
        return Result.success()
    }
}
