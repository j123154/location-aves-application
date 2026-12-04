buildscript {
    extra["aves_useCrashlytics"] = gradle.startParameter.taskNames.any { it.contains("play", ignoreCase = true) }

    println("Tasks=${gradle.startParameter.taskNames}")
    println("Extra=\n${extra.properties.entries.map { kv -> "  ${kv.key}=${kv.value}" }.sorted().joinToString("\n")}")

    repositories {
        maven("https://maven.aliyun.com/repository/central")
        maven("https://repo.huaweicloud.com/repository/maven")
        maven("https://repo1.maven.org/maven2")
        google()
        mavenCentral()
    }

    dependencies {
        // Resolve the KSP plugin directly. On shared CI IPs the Gradle plugin
        // marker can be hidden behind Maven Central rate limiting/mirrors.
        classpath("com.google.devtools.ksp:symbol-processing-gradle-plugin:2.3.5")

        // conditional dependencies cannot be moved to the static `plugins` block
        if (rootProject.extra["aves_useCrashlytics"] as Boolean) {
            // GMS & Firebase Crashlytics (used by some flavors only)
            classpath(libs.google.gms)
            classpath(libs.google.firebase.crashlytics)
        }
    }
}

plugins {
    alias(libs.plugins.reproducible.builds)
}

val javaCompilerArgs = listOf("-Xlint:unchecked", "-Xlint:deprecation")
allprojects {
    apply(plugin = "org.gradlex.reproducible-builds")

    gradle.projectsEvaluated {
        println("Configure $project JavaCompile tasks with compilerArgs=$javaCompilerArgs")
        tasks.withType<JavaCompile> {
            options.compilerArgs.addAll(javaCompilerArgs)
        }
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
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
