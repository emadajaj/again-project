import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

val localProperties = Properties()
val localPropertiesFile = rootProject.projectDir.resolve("local.properties")
if (localPropertiesFile.exists()) {
    localPropertiesFile.inputStream().use { localProperties.load(it) }
}

val flutterVersionCode = localProperties.getProperty("flutter.versionCode")?.toString() ?: "1"
val flutterVersionName = localProperties.getProperty("flutter.versionName")?.toString() ?: "1.0.0"

android {
    namespace = "com.againrewards.loyalty" 
    compileSdk = 36 // ⬅️ تأكدنا أنها 36 هنا

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    defaultConfig {
        applicationId = "com.againrewards.loyalty" 
        minSdk = flutter.minSdkVersion
        targetSdk = 36 // ⬅️ وتأكدنا أنها 36 هنا أيضاً
        versionCode = flutterVersionCode.toInt()
        versionName = flutterVersionName
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}
