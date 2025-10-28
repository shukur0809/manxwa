plugins {
    id("com.android.application")
    id("kotlin-android")
    // Flutter Gradle plugin har doim Android va Kotlin pluginlaridan keyin bo‘lishi kerak
    id("dev.flutter.flutter-gradle-plugin")
    // Firebase uchun Google Services pluginini qo‘shamiz
    id("com.google.gms.google-services")
}

android {
    namespace = "com.shukur.atomic"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.shukur.atomic"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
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

dependencies {
    // Firebase BoM (Bill of Materials) — barcha Firebase kutubxonalarini versiyasiz boshqaradi
    implementation(platform("com.google.firebase:firebase-bom:34.4.0"))

    // Firebase Analytics (asosiy kuzatuv xizmati)
    implementation("com.google.firebase:firebase-analytics")

    // Qo‘shimcha Firebase modullarini shu yerda qo‘shishingiz mumkin, masalan:
    // implementation("com.google.firebase:firebase-auth")
    // implementation("com.google.firebase:firebase-firestore")
}
