import java.io.File
import java.io.FileInputStream
import java.util.Properties
import org.gradle.api.GradleException

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

data class ReleaseSigningData(
    val storeFile: File,
    val storePassword: String,
    val keyAlias: String,
    val keyPassword: String,
)

fun containsForbiddenSigningMarker(value: String): Boolean {
    val normalized = value.lowercase()
    return normalized.contains("dummy") ||
        normalized.contains("thay_bang_") ||
        normalized.contains("do_not_publish") ||
        normalized.contains("placeholder")
}

fun validateReleaseSigning(keystorePropertiesFile: File): ReleaseSigningData {
    if (!keystorePropertiesFile.isFile) {
        throw GradleException(
            "Thiếu file cấu hình ký release '${keystorePropertiesFile.path}'. " +
                "Hãy sao chép 'android/key.properties.example' thành 'android/key.properties' " +
                "và điền thông tin production keystore hợp lệ. Không cho phép fallback sang debug key.",
        )
    }

    val properties = Properties()
    FileInputStream(keystorePropertiesFile).use { stream ->
        properties.load(stream)
    }

    fun requireProperty(name: String): String {
        val raw = properties.getProperty(name)?.trim()
        if (raw.isNullOrEmpty()) {
            throw GradleException(
                "Thiếu hoặc rỗng trường '$name' trong '${keystorePropertiesFile.path}'. " +
                    "Không thể ký bản release Android.",
            )
        }
        return raw
    }

    val storeFilePath = requireProperty("storeFile")
    val keyAlias = requireProperty("keyAlias")
    val keyPassword = requireProperty("keyPassword")
    val storePassword = requireProperty("storePassword")

    val suspiciousFields = listOf(
        "storeFile" to storeFilePath,
        "keyAlias" to keyAlias,
        "keyPassword" to keyPassword,
        "storePassword" to storePassword,
    ).filter { (_, value) -> containsForbiddenSigningMarker(value) }

    if (suspiciousFields.isNotEmpty()) {
        val fieldNames = suspiciousFields.joinToString(", ") { (name, _) -> name }
        throw GradleException(
            "Phát hiện cấu hình ký dummy/placeholder trong android/key.properties (trường: $fieldNames). " +
                "Vui lòng sử dụng upload keystore production thật để build release.",
        )
    }

    val resolvedStoreFile = rootProject.file(storeFilePath)
    if (!resolvedStoreFile.isFile) {
        throw GradleException(
            "Không tìm thấy file keystore tại '${resolvedStoreFile.path}' (cấu hình bởi storeFile='$storeFilePath'). " +
                "Hãy kiểm tra lại đường dẫn trong android/key.properties.",
        )
    }

    return ReleaseSigningData(
        storeFile = resolvedStoreFile,
        storePassword = storePassword,
        keyAlias = keyAlias,
        keyPassword = keyPassword,
    )
}

val keystorePropertiesFile = rootProject.file("key.properties")
val isReleaseTaskRequested = gradle.startParameter.taskNames.any { taskName ->
    taskName.contains("release", ignoreCase = true)
}

val releaseSigningData: ReleaseSigningData? = if (isReleaseTaskRequested) {
    validateReleaseSigning(keystorePropertiesFile)
} else if (keystorePropertiesFile.isFile) {
    runCatching { validateReleaseSigning(keystorePropertiesFile) }.getOrNull()
} else {
    null
}

gradle.taskGraph.whenReady {
    val executesReleaseTask = allTasks.any { task ->
        task.project == project && task.name.contains("Release")
    }
    if (executesReleaseTask) {
        validateReleaseSigning(keystorePropertiesFile)
    }
}

android {
    namespace = "com.khd.stocktaking"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.khd.stocktaking"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (releaseSigningData != null) {
            create("release") {
                storeFile = releaseSigningData.storeFile
                storePassword = releaseSigningData.storePassword
                keyAlias = releaseSigningData.keyAlias
                keyPassword = releaseSigningData.keyPassword
            }
        }
    }

    buildTypes {
        release {
            // Never fall back to the debug signing config for release builds.
            signingConfig = releaseSigningData?.let { signingConfigs.getByName("release") }
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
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
