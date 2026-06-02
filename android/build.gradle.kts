plugins {
    id("com.android.application") apply false
    id("org.jetbrains.kotlin.android") apply false
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// Set the root project's build directory to the '../build' folder relative to the android folder
rootProject.layout.buildDirectory.set(layout.projectDirectory.dir("../build"))

subprojects {
    // Set each subproject's build directory to a subdirectory of the root build directory
    project.layout.buildDirectory.set(rootProject.layout.buildDirectory.dir(project.name))
}

subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
