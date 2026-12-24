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
interface ExecOpsInjector {
    @get:javax.inject.Inject
    val execOperations: org.gradle.process.ExecOperations
}

val execOps = objects.newInstance(ExecOpsInjector::class.java).execOperations

subprojects {
    extensions.extraProperties.set("exec", object : groovy.lang.Closure<org.gradle.process.ExecResult>(this) {
        @Suppress("unused")
        fun doCall(action: groovy.lang.Closure<*>): org.gradle.process.ExecResult {
            return execOps.exec {
                action.delegate = this
                action.resolveStrategy = groovy.lang.Closure.DELEGATE_FIRST
                action.call(this)
            }
        }
    })
    project.evaluationDependsOn(":app")
    plugins.withId("com.android.library") {
        val androidComponents = extensions.findByType(com.android.build.api.variant.LibraryAndroidComponentsExtension::class.java)
        androidComponents?.finalizeDsl { ext ->
            if (ext.namespace == null) {
                val manifest = file("src/main/AndroidManifest.xml")
                val pkg = if (manifest.exists()) {
                    Regex("""package\s*=\s*"([^"]+)"""").find(manifest.readText())?.groupValues?.get(1)
                } else null
                ext.namespace = pkg ?: "com.pyromusic.${project.name.replace("-", "_")}"
            }
            if ((ext.compileSdk ?: 0) < 36) {
                ext.compileSdk = 36
            }
            if (project.name == "flutter_js") {
                ext.compileOptions.sourceCompatibility = JavaVersion.VERSION_1_8
                ext.compileOptions.targetCompatibility = JavaVersion.VERSION_1_8
            }
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
