allprojects {
    repositories {
        google()
        mavenCentral()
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
    if (name == "smartspectra_flutter") {
        plugins.withId("com.android.library") {
            afterEvaluate {
                val androidExtension = extensions.findByName("android")
                    ?: error("SmartSpectra Android extension was not found")
                val compileSdkSetter = androidExtension.javaClass.methods.firstOrNull { method ->
                    method.name == "setCompileSdk" &&
                        method.parameterCount == 1 &&
                        method.parameterTypes[0] == Int::class.javaPrimitiveType
                } ?: error("Could not find SmartSpectra compileSdk setter")
                compileSdkSetter.invoke(androidExtension, 37)
            }
        }
    }
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
