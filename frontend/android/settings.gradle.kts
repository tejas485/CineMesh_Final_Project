// android/settings.gradle.kts

pluginManagement {
    val localProperties = java.util.Properties()
    val localPropertiesFile = file("local.properties")
    if (localPropertiesFile.exists()) {
        localPropertiesFile.inputStream().use { localProperties.load(it) }
    }

    val flutterSdkPath = localProperties.getProperty("flutter.sdk")
        ?: throw GradleException("Flutter SDK path not found in local.properties. Ensure you have run 'flutter pub get'.")

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "8.7.0" apply false // Fully supported by Gradle 8.11
    id("com.android.library") version "8.7.0" apply false     // Fully supported by Gradle 8.11
    id("org.jetbrains.kotlin.android") version "2.2.20" apply false
}


include(":app")
