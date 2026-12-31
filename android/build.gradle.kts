allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
// METAL: some plugins still hardcode an old compileSdk (fcm_shared_isolate
// 0.2.0 has 33), while the androidx libraries Flutter and firebase_core give
// them need 34 or later. Under AGP 9 their checkAarMetadata task fails the
// build on that. Raise only those plugins; plugins already at 34+ are left
// alone. Same block as METAL Connect's android/build.gradle.kts. Must stay
// above the evaluationDependsOn(":app") block so the afterEvaluate hook is
// registered before the plugin projects are evaluated.
subprojects {
    if (name != "app") {
        afterEvaluate {
            val library = extensions.findByName("android") as? com.android.build.api.dsl.LibraryExtension
            val current = library?.compileSdk
            if (library != null && current != null && current < 34) {
                // 36 is flutter.compileSdkVersion in Flutter 3.47.9, written out
                // because :app's flutter extension is not reachable from here.
                logger.lifecycle("compileSdk raised from $current to 36 for plugin ${project.name}")
                library.compileSdk = 36
            }
        }
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}

// Without Google services, swap Play Services Cronet for the embedded build
// (equivalent to --dart-define=cronetHttpNoPlay=true).
// Keep the version in sync with cronet_http's android/build.gradle.
if (!file("app/google-services.json").exists()) {
    subprojects {
        configurations.all {
            resolutionStrategy.dependencySubstitution {
                substitute(module("com.google.android.gms:play-services-cronet"))
                    .using(module("org.chromium.net:cronet-embedded:143.7445.0"))
            }
        }
    }
}