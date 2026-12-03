allprojects {
    repositories {
        google()
        mavenCentral()
    }
    
    // Force consistent dependency versions to prevent ML Kit signature conflicts
    configurations.all {
        resolutionStrategy {
            force("com.google.android.gms:play-services-basement:18.3.0")
            force("com.google.android.gms:play-services-mlkit-text-recognition:19.0.1")
        }
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
