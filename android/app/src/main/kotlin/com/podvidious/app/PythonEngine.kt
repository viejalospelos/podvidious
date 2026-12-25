package com.podvidious.app

import android.content.Context
import com.chaquo.python.PyObject
import com.chaquo.python.Python
import com.chaquo.python.android.AndroidPlatform
import java.io.File

/** Python llama a este objeto mientras descarga. */
interface ProgressListener {
    fun onProgress(downloaded: Long, total: Long, title: String?)

    /** Se consulta durante la descarga para abandonarla. */
    fun isCancelled(): Boolean
}

/** Acceso a `engine.py`. Todas las llamadas bloquean: nunca desde el hilo principal. */
object PythonEngine {
    private var module: PyObject? = null

    fun audioDir(context: Context) = File(context.filesDir, "audio").apply { mkdirs() }

    private fun updatesDir(context: Context) = File(context.filesDir, "ytdlp").path

    @Synchronized
    private fun module(context: Context): PyObject = module ?: run {
        if (!Python.isStarted()) Python.start(AndroidPlatform(context.applicationContext))
        Python.getInstance().getModule("engine").also {
            it.callAttr("setup", updatesDir(context))
            module = it
        }
    }

    fun download(
        context: Context,
        url: String,
        quality: String,
        variant: String,
        listener: ProgressListener,
    ): String =
        module(context).callAttr(
            "download",
            url,
            quality,
            variant,
            audioDir(context).path,
            File(context.cacheDir, "partial").path,
            File(context.cacheDir, "yt-dlp").path,
            File(context.applicationInfo.nativeLibraryDir, "libqjs.so").path,
            listener,
        ).toString()

    fun versions(context: Context): String =
        module(context).callAttr("versions", updatesDir(context)).toString()

    fun update(context: Context): String =
        module(context).callAttr("update", updatesDir(context)).toString()
}
