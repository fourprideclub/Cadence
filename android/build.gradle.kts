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
            val androidExtension = extensions.findByName("android")
            if (androidExtension != null) {
                val setter = androidExtension.javaClass.methods.firstOrNull { method ->
                    (method.name == "setCompileSdk" || method.name == "setCompileSdkVersion") &&
                        method.parameterCount == 1 &&
                        method.parameterTypes[0] == Int::class.javaPrimitiveType
                }
                setter?.invoke(androidExtension, 37)
            }
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
