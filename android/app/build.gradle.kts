
import java.util.Properties

plugins {
    id("com.android.application")
    id("dev.flutter.flutter-gradle-plugin")
}

// Load private release signing properties.
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")

if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use {
        keystoreProperties.load(it)
    }
}

android {
    namespace = "com.macoprimeventures.macocalc"

    compileSdk = maxOf(36, flutter.compileSdkVersion)

    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.macoprimeventures.macocalc"

        minSdk = 24
        targetSdk = 36

        versionCode = 1
        versionName = flutter.versionName
    }

    // MACOCALC UPLOAD SIGNING CONFIGURATION
    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties.getProperty("keyAlias")
            keyPassword = keystoreProperties.getProperty("keyPassword")

            storeFile = keystoreProperties.getProperty("storeFile")
                ?.let { file(it) }

            storePassword = keystoreProperties.getProperty("storePassword")
        }
    }

    buildTypes {
        release {
            // IMPORTANT: Use the permanent company upload keystore.
            signingConfig = signingConfigs.getByName("release")
        }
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

// Existing MacoCalc configuration retained.
tasks.withType<JavaCompile>().configureEach {
    exclude("**/GeneratedPluginRegistrant.java")
}
