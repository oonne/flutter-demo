allprojects {
    repositories {
        // google()
        maven { url = uri("https://mirrors.tencent.com/nexus/repository/maven-public/") }
        mavenCentral()
        // maven { url 'https://maven.aliyun.com/repository/google' }
        // maven { url 'https://maven.aliyun.com/repository/jcenter' }
        // maven { url 'https://maven.aliyun.com/repository/public' }
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
// 统一各模块（含第三方插件）的 compileSdk 为 app 的值。
// unionad_android 插件内硬编码 compileSdkVersion 31，低于其 androidx 依赖要求的 34，会导致 checkAarMetadata 失败。
fun Project.alignCompileSdkWithApp() {
    val androidExt = extensions.findByName("android") ?: return
    val flutterExt = rootProject.project(":app").extensions.findByName("flutter") ?: return
    val appCompileSdk = flutterExt.javaClass
        .getMethod("getCompileSdkVersion")
        .invoke(flutterExt) as? Int ?: return
    androidExt.javaClass.methods
        .firstOrNull { it.name == "setCompileSdkVersion" && it.parameterTypes.size == 1 && it.parameterTypes[0] == Int::class.javaPrimitiveType }
        ?.invoke(androidExt, appCompileSdk)
}

subprojects {
    if (state.executed) {
        alignCompileSdkWithApp()
    } else {
        afterEvaluate { alignCompileSdkWithApp() }
    }
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
