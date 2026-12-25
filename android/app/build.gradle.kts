plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("com.chaquo.python")
}

android {
    namespace = "com.podvidious.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "28.2.13676358"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_21
        targetCompatibility = JavaVersion.VERSION_21
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_21.toString()
    }

    defaultConfig {
        applicationId = "com.podvidious.app"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        ndk {
            // Python 3.13 en Chaquopy solo existe para 64 bits.
            abiFilters.clear()
            abiFilters += "arm64-v8a"
        }
    }

    packaging {
        // libqjs.so es un ejecutable: tiene que extraerse a nativeLibraryDir para poder lanzarlo.
        jniLibs {
            useLegacyPackaging = true
        }
    }

    buildTypes {
        release {
            // App personal: se firma con la clave de depuración.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

chaquopy {
    defaultConfig {
        version = "3.13"
        pip {
            // Versiones con las que arranca la app. Se pueden actualizar desde el móvil.
            install("yt-dlp==2026.12.6")
            install("yt-dlp-ejs==0.9.0")
        }
    }
}
