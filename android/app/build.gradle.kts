plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.panjsurah.leadsoft"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    signingConfigs {
        create("release") {
            storeFile = file("panjsurah.keystore")
            storePassword = "goodsmile53"
            keyAlias = "panjsurah"
            keyPassword = "goodsmile53"
        }
    }

    defaultConfig {
        applicationId = "com.panjsurah.leadsoft"
        minSdk = flutter.minSdkVersion
        targetSdk = 34
        versionCode = 10452
        versionName = "2.2.9"
        multiDexEnabled = true
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
            isMinifyEnabled = false
            isShrinkResources = false
        }
    }

    lint {
        checkReleaseBuilds = false
        abortOnError = false
    }
}

tasks.whenTaskAdded {
    if (name.contains("checkReleaseAarMetadata") || name.contains("CheckAarMetadata")) {
        enabled = false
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
