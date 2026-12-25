package com.podvidious.app

import android.content.Context
import android.content.res.Configuration
import java.util.Locale

/** Idioma elegido en la app, para los textos que se escriben desde Kotlin. */
object Language {
    private const val PREFERENCES = "language"
    private const val CODE = "code"

    /** `null` sigue el idioma del móvil. */
    fun set(context: Context, code: String?) {
        preferences(context).edit().putString(CODE, code).apply()
    }

    fun localized(context: Context): Context {
        val code = preferences(context).getString(CODE, null) ?: return context
        val configuration = Configuration(context.resources.configuration)
        configuration.setLocale(Locale(code))
        return context.createConfigurationContext(configuration)
    }

    private fun preferences(context: Context) =
        context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE)
}
