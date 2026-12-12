import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// --- Release signing -------------------------------------------------------
// android/key.properties (gitignored) points at a keystore kept OUTSIDE this
// repository. If it is missing we never fall back to the public debug key:
// release builds either use the real key or fail with instructions.
val keystorePropertiesFile = rootProject.file("key.properties")
val hasReleaseKeystore = keystorePropertiesFile.exists()
val keystoreProperties = Properties()
if (hasReleaseKeystore) {
    keystorePropertiesFile.inputStream().use(keystoreProperties::load)
}

val releaseBuildRequested = gradle.startParameter.taskNames.any {
    it.contains("release", ignoreCase = true)
}
if (releaseBuildRequested && !hasReleaseKeystore) {
    throw GradleException(
        """
        |
        |Release builds need a real signing key — they are never signed with the
        |public debug key.
        |
        |Create one with:
        |    powershell -ExecutionPolicy Bypass -File android\scripts\create-release-keystore.ps1
        |
        |That writes android/key.properties (gitignored) and a keystore under
        |%USERPROFILE%\.android-keys\autivo. Back both up: without them you can
        |never ship another update to the installed app.
        """.trimMargin(),
    )
}

// Fail in seconds, not minutes: `validateSigningRelease` only runs after a full
// build, and a path mangled by Properties escaping produces a confusing
// "keystore not found" at the end of it.
val storeFilePath = keystoreProperties.getProperty("storeFile")
val resolvedStoreFile = if (storeFilePath.isNullOrBlank()) null else file(storeFilePath)
if (releaseBuildRequested && hasReleaseKeystore) {
    if (resolvedStoreFile == null || !resolvedStoreFile.isFile) {
        throw GradleException(
            """
            |
            |Release keystore not found${resolvedStoreFile?.let { " at:\n    ${it.absolutePath}" } ?: " — android/key.properties has no storeFile key"}.
            |
            |Read from android/key.properties → storeFile. Use forward slashes
            |(C:/Users/...) or double backslashes — java.util.Properties un-escapes
            |single backslashes, turning C:\Users\... into C:Users..., which Gradle
            |then resolves relative to android/app/.
            """.trimMargin(),
        )
    }
}

android {
    namespace = "com.autivo.autivo"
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
        applicationId = "com.autivo.autivo"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseKeystore) {
            create("release") {
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storeFile = resolvedStoreFile
                storePassword = keystoreProperties.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            // `null` → unsigned APK, which the build guard above turns into a
            // clear error whenever a release task is actually requested.
            signingConfig = signingConfigs.findByName("release")
            // Minification/shrinking is deliberately still off: enabling R8 is a
            // separate change that needs its own proguard-rules verification.
        }
    }
}

flutter {
    source = "../.."
}
