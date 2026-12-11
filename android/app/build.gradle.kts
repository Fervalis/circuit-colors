import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Claves de firma de producción (fuera del repositorio). Ver docs/SIGNING.md.
val keyProperties = Properties().apply {
    val f = rootProject.file("key.properties")
    if (f.exists()) f.inputStream().use { load(it) }
}

android {
    namespace = "com.fervalis.circuit_colors"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.fervalis.circuit_colors"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (keyProperties.isNotEmpty()) {
            // Firma de la app: APK que se distribuyen fuera de Play.
            create("release") {
                storeFile = file(keyProperties.getProperty("storeFile"))
                storePassword = keyProperties.getProperty("storePassword")
                keyAlias = keyProperties.getProperty("keyAlias")
                keyPassword = keyProperties.getProperty("keyPassword")
            }
            // Clave de subida: solo para los .aab de Play Console.
            create("upload") {
                storeFile = file(keyProperties.getProperty("uploadStoreFile"))
                storePassword = keyProperties.getProperty("uploadStorePassword")
                keyAlias = keyProperties.getProperty("uploadKeyAlias")
                keyPassword = keyProperties.getProperty("uploadKeyPassword")
            }
        }
    }

    buildTypes {
        release {
            // `flutter build appbundle` ejecuta `bundleRelease`: el .aab va con
            // la clave de subida; los APK, con la de la app.
            val buildsBundle = gradle.startParameter.taskNames.any { it.contains("bundle", ignoreCase = true) }
            signingConfig = signingConfigs.findByName(if (buildsBundle) "upload" else "release")
        }
    }
}

// Sin android/key.properties la versión de producción no se compila: nunca se
// distribuye un APK firmado con la clave de depuración.
gradle.taskGraph.whenReady {
    val buildsRelease = allTasks.any { it.project == project && it.name.contains("Release") }
    if (buildsRelease && (keyProperties.isEmpty() || keyProperties.getProperty("uploadStoreFile") == null)) {
        throw GradleException("Falta android/key.properties con las claves de firma y de subida.")
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
