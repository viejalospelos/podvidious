package com.podtube.app

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.net.wifi.WifiManager
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import android.util.Log
import java.util.concurrent.Executors

/**
 * Servicio en primer plano que descarga de uno en uno. Mantiene vivas las descargas con la
 * pantalla apagada o sin reproducción.
 */
class DownloadService : Service() {
    private val executor = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())
    private var pending = 0
    private var lastStartId = 0
    private lateinit var wakeLock: PowerManager.WakeLock
    private lateinit var wifiLock: WifiManager.WifiLock

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        wakeLock = (getSystemService(POWER_SERVICE) as PowerManager)
            .newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "podtube:download")
        @Suppress("DEPRECATION")
        wifiLock = (applicationContext.getSystemService(WIFI_SERVICE) as WifiManager)
            .createWifiLock(WifiManager.WIFI_MODE_FULL_HIGH_PERF, "podtube:download")
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            notificationManager().createNotificationChannel(
                NotificationChannel(
                    CHANNEL, text(R.string.downloads_channel), NotificationManager.IMPORTANCE_LOW))
        }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        lastStartId = startId
        val url = intent?.getStringExtra(EXTRA_URL)
        if (url == null) {
            stopSelf(startId)
            return START_NOT_STICKY
        }
        val quality = intent.getStringExtra(EXTRA_QUALITY) ?: "high"
        val taskId = intent.getIntExtra(EXTRA_TASK, 0)

        startInForeground(notification(text(R.string.preparing_download), 0, 0))
        if (pending++ == 0) {
            wakeLock.acquire(WAKE_LOCK_TIMEOUT)
            wifiLock.acquire()
        }
        executor.execute { run(taskId, url, quality) }
        return START_NOT_STICKY
    }

    private fun run(taskId: Int, url: String, quality: String) {
        DownloadTasks.change(taskId, "status" to "downloading")
        try {
            PythonEngine.download(this, url, quality, object : ProgressListener {
                override fun onProgress(downloaded: Long, total: Long, title: String?) {
                    DownloadTasks.change(taskId,
                        "downloaded" to downloaded, "total" to total, "title" to title)
                    notificationManager().notify(
                        NOTIFICATION_ID, notification(title ?: url, downloaded, total))
                }
            }).let { episode -> DownloadTasks.change(taskId, "status" to "done", "episode" to episode) }
        } catch (error: Throwable) {
            Log.e("DownloadService", "Falló la descarga de $url", error)
            DownloadTasks.change(taskId, "status" to "error", "error" to (error.message ?: error.toString()))
        } finally {
            main.post { finishOne() }
        }
    }

    private fun finishOne() {
        if (--pending > 0) return
        release()
        stopForeground(STOP_FOREGROUND_REMOVE)
        stopSelf(lastStartId)
    }

    private fun release() {
        if (wakeLock.isHeld) wakeLock.release()
        if (wifiLock.isHeld) wifiLock.release()
    }

    // Android 15 limita el tiempo de los servicios dataSync.
    override fun onTimeout(startId: Int, fgsType: Int) {
        stopSelf()
    }

    override fun onDestroy() {
        executor.shutdown()
        release()
        super.onDestroy()
    }

    private fun startInForeground(notification: Notification) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(NOTIFICATION_ID, notification, ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC)
        } else {
            startForeground(NOTIFICATION_ID, notification)
        }
    }

    private fun notification(title: String, downloaded: Long, total: Long): Notification {
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, CHANNEL)
        } else {
            @Suppress("DEPRECATION") Notification.Builder(this)
        }
        val percent = if (total > 0) (downloaded * 100 / total).toInt().coerceIn(0, 100) else 0
        return builder
            .setSmallIcon(android.R.drawable.stat_sys_download)
            .setContentTitle(title)
            .setProgress(100, percent, total <= 0)
            .setOnlyAlertOnce(true)
            .setOngoing(true)
            .build()
    }

    private fun text(id: Int) = Language.localized(this).getString(id)

    private fun notificationManager() = getSystemService(NOTIFICATION_SERVICE) as NotificationManager

    companion object {
        private const val CHANNEL = "downloads"
        private const val NOTIFICATION_ID = 7001
        private const val WAKE_LOCK_TIMEOUT = 60 * 60 * 1000L
        private const val EXTRA_URL = "url"
        private const val EXTRA_QUALITY = "quality"
        private const val EXTRA_TASK = "task"

        fun enqueue(context: Context, url: String, quality: String): Int {
            val taskId = DownloadTasks.create(url)
            val intent = Intent(context, DownloadService::class.java)
                .putExtra(EXTRA_URL, url)
                .putExtra(EXTRA_QUALITY, quality)
                .putExtra(EXTRA_TASK, taskId)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(intent)
            } else {
                context.startService(intent)
            }
            return taskId
        }
    }
}
