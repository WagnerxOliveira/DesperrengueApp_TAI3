import java.util.Base64
import java.util.Properties

// Assinatura de release: lida de android/key.properties (NUNCA versionado; ver
// docs/PLAY_STORE.md). Sem o arquivo, o build release cai na chave de debug para
// que `flutter run --release` continue funcionando em desenvolvimento.
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}
plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Detecção determinística Dual-APK (Público vs. Founder Sovereign Cockpit CEO)
// e Canal Beta Direto (`BETA_UPDATES=true` para auto-update nativo sem Play Store):
fun hasDartDefineFlag(expectedPair: String): Boolean {
    if (!project.hasProperty("dart-defines")) return false
    return project.property("dart-defines")
        .toString()
        .split(",")
        .filter { it.isNotBlank() }
        .any { encoded ->
            val decoded = runCatching {
                String(Base64.getDecoder().decode(encoded.trim()), Charsets.UTF_8)
            }.getOrElse {
                runCatching {
                    String(Base64.getUrlDecoder().decode(encoded.trim()), Charsets.UTF_8)
                }.getOrDefault("")
            }
            decoded.equals(expectedPair, ignoreCase = true)
        }
}

val isFounderBuild: Boolean = (
    project.hasProperty("founderApp") &&
        project.property("founderApp").toString().toBoolean()
) || hasDartDefineFlag("FOUNDER_APP=true")

val isBetaUpdatesBuild: Boolean = (
    project.hasProperty("betaUpdates") &&
        project.property("betaUpdates").toString().toBoolean()
) || hasDartDefineFlag("BETA_UPDATES=true")

android {
    namespace = "br.com.desperrengue.app"
    // compileSdk = 37 exigido pelo AAR metadata de permission_handler_android 14.1.0 (minCompileSdk=37);
    // targetSdk = 36 mantem o comportamento de runtime e conformidade estavel exigida pela Google Play Store.
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "br.com.desperrengue.app"
        if (isFounderBuild) {
            applicationIdSuffix = ".founder"
            manifestPlaceholders["appLabel"] = "Desperrengue CEO"
            manifestPlaceholders["authScheme"] = "br.com.desperrengue.app.founder"
            manifestPlaceholders["onboardingScheme"] = "desperrengue-founder"
        } else {
            manifestPlaceholders["appLabel"] = "Desperrengue"
            manifestPlaceholders["authScheme"] = "br.com.desperrengue.app"
            manifestPlaceholders["onboardingScheme"] = "desperrengue"
        }
        minSdk = flutter.minSdkVersion
        targetSdk = 36
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            enableV2Signing = true
            enableV3Signing = true
            if (keystorePropertiesFile.exists()) {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
            isMinifyEnabled = true
            isShrinkResources = false
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }

    // Isolamento determinístico de recursos e manifesto Dual-APK (Ícone Soberano Obsidian/24k,
    // Splash e Auto-Updater Nativo In-App):
    // Quando `isFounderBuild == true`, os buildTypes (`debug`, `profile`, `release`) sobrepõem
    // `src/founder/res` e `src/founder/AndroidManifest.xml` sobre `src/main` (zero duplicatas de
    // sourceSet e zero permissões/bytes extras em `desperrengue.apk` quando `isFounderBuild == false`).
    if (isFounderBuild) {
        sourceSets
            .matching { it.name in setOf("debug", "profile", "release") }
            .configureEach {
                res.srcDirs("src/$name/res", "src/founder/res")
                manifest.srcFile("src/founder/AndroidManifest.xml")
            }
    } else if (isBetaUpdatesBuild) {
        sourceSets
            .matching { it.name in setOf("debug", "profile", "release") }
            .configureEach {
                manifest.srcFile("src/beta/AndroidManifest.xml")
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