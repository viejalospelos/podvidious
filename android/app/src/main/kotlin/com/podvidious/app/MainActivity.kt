package com.podvidious.app

import android.Manifest
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

class MainActivity : AudioServiceActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
        ) {
            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 1)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // audio_service conserva el motor de Flutter más que la actividad.
        val context = applicationContext
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        EventChannel(messenger, "podvidious/downloads").setStreamHandler(DownloadTasks)
        MethodChannel(messenger, "podvidious/engine").setMethodCallHandler { call, result ->
            when (call.method) {
                "enqueue" -> result.success(DownloadService.enqueue(
                    context,
                    call.argument("url")!!,
                    call.argument("quality")!!,
                    call.argument("variant")!!,
                ))
                "cancel" -> {
                    DownloadTasks.cancel(call.argument("id")!!)
                    result.success(null)
                }
                "audioDir" -> result.success(PythonEngine.audioDir(context).path)
                "versions" -> inBackground(result) { PythonEngine.versions(context) }
                "update" -> inBackground(result) { PythonEngine.update(context) }
                "setLanguage" -> {
                    Language.set(context, call.argument("code"))
                    result.success(null)
                }
                "restart" -> restart(context)
                else -> result.notImplemented()
            }
        }
    }

    private fun inBackground(result: MethodChannel.Result, work: () -> String) {
        executor.execute {
            try {
                val value = work()
                main.post { result.success(value) }
            } catch (error: Throwable) {
                main.post { result.error("python", error.message, null) }
            }
        }
    }

    // Python no se puede reiniciar dentro del proceso: hay que relanzar la app entera.
    private fun restart(context: Context) {
        val component = context.packageManager.getLaunchIntentForPackage(context.packageName)!!.component
        context.startActivity(Intent.makeRestartActivityTask(component))
        Runtime.getRuntime().exit(0)
    }

    private companion object {
        val executor = Executors.newSingleThreadExecutor()
        val main = Handler(Looper.getMainLooper())
    }
}
