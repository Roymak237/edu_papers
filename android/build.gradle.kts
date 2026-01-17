allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// Configure build directory to handle paths with spaces
rootProject.layout.buildDirectory.set(file("${rootProject.projectDir}/build"))

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
