package com.podvidious.app

import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.EventChannel

/**
 * Estado de las descargas del proceso. Cada cambio se envía a Flutter, y al suscribirse
 * se reenvía todo, por si la interfaz se había desconectado.
 */
object DownloadTasks : EventChannel.StreamHandler {
    private val main = Handler(Looper.getMainLooper())
    private val tasks = LinkedHashMap<Int, Map<String, Any?>>()
    private var sink: EventChannel.EventSink? = null
    private var lastId = 0
    private val cancelled = mutableSetOf<Int>()

    @Synchronized
    fun cancel(id: Int) {
        cancelled.add(id)
    }

    @Synchronized
    fun isCancelled(id: Int) = id in cancelled

    @Synchronized
    fun create(url: String): Int {
        val id = ++lastId
        put(mapOf("id" to id, "url" to url, "title" to null, "status" to "queued",
            "downloaded" to 0L, "total" to 0L, "error" to null))
        return id
    }

    @Synchronized
    fun change(id: Int, vararg values: Pair<String, Any?>) {
        val task = tasks[id] ?: return
        put(task + values)
    }

    private fun put(task: Map<String, Any?>) {
        tasks[task["id"] as Int] = task
        main.post { sink?.success(task) }
    }

    @Synchronized
    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        sink = events
        tasks.values.toList().forEach { task -> main.post { sink?.success(task) } }
    }

    override fun onCancel(arguments: Any?) {
        sink = null
    }
}
