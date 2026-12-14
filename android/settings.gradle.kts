pluginManagement {
    val flutterSdkPath =
        run {
            val properties = java.util.Properties()
            file("local.properties").inputStream().use { properties.load(it) }
            val flutterSdkPath = properties.getProperty("flutter.sdk")
            require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
            flutterSdkPath
        }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        // Google's official Maven Central mirror first: repo.maven.apache.org
        // rate-limits shared GitHub runner IPs with HTTP 429 (observed
        // 2026-12-14 on kotlin-gradle-plugins-bom:2.2.20). Originals remain
        // as fallbacks; Android artifacts still come from google().
        maven { url = uri("https://maven-central.storage-download.googleapis.com/maven2/") }
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    // AGP pinned to the recorded packaging baseline (workflow env AGP_VERSION,
    // docs/CI_BOOTSTRAP_PoC.md): 9.4.0 — requires Gradle >= 9.6.0, wrapper is 9.8.2.
    // Kotlin stays at the Flutter 3.47.9 template version (no recorded baseline).
    id("com.android.application") version "9.4.0" apply false
    id("org.jetbrains.kotlin.android") version "2.4.0" apply false
}

include(":app")
