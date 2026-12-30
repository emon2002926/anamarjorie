import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// The key that signs the app for Google Play. It is not in git: see key.properties.example.
val signingFile = rootProject.file("key.properties")
val signing = Properties().apply {
    if (signingFile.exists()) signingFile.inputStream().use { load(it) }
}

android {
    namespace = "com.example.anamarjorie"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // The same as on the iPhone. It can never change once the app is on Google Play.
        applicationId = "com.diario.anamarjorie"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (signingFile.exists()) {
            create("release") {
                fun setting(name: String) = signing.getProperty(name)
                    ?: error("android/key.properties has no $name")
                keyAlias = setting("keyAlias")
                keyPassword = setting("keyPassword")
                storeFile = file(setting("storeFile"))
                storePassword = setting("storePassword")
            }
        }
    }

    buildTypes {
        release {
            // Without the key `flutter run --release` and `flutter build apk` still work.
            signingConfig = signingConfigs.getByName(
                if (signingFile.exists()) "release" else "debug"
            )
        }
    }
}

flutter {
    source = "../.."
}

// The file for Google Play is of no use without the key, so say it before building.
gradle.taskGraph.whenReady {
    if (hasTask(":app:bundleRelease") && !signingFile.exists()) {
        throw GradleException(
            "Google Play needs a signed app: android/key.properties is missing. " +
                "See android/key.properties.example."
        )
    }
}

dependencies {
    // Makes videos smaller before they are sent (MainActivity.kt). The same version
    // as the player of the video_player package uses.
    implementation("androidx.media3:media3-transformer:1.9.2")
    implementation("androidx.media3:media3-effect:1.9.2")
    implementation("androidx.media3:media3-common:1.9.2")
}
