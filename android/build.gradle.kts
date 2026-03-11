// allprojects {
//     repositories {
//         google()
//         mavenCentral()
//     }
// }

// val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
// rootProject.layout.buildDirectory.value(newBuildDir)

// subprojects {
//     val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
//     project.layout.buildDirectory.value(newSubprojectBuildDir)
// }
// subprojects {
//     project.evaluationDependsOn(":app")
// }

// tasks.register<Delete>("clean") {
//     delete(rootProject.layout.buildDirectory)
// }








// 1. Sabse upar buildscript block dalo taaki Kotlin version set ho sake
// buildscript {
//     val kotlinVersion = "1.9.0" // Yahan humne version set kar diya
//     repositories {
//         google()
//         mavenCentral()
//     }
//     dependencies {
//         classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:$kotlinVersion")
//     }
// }

// allprojects {
//     repositories {
//         google()
//         mavenCentral()
//     }
// }

// val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
// rootProject.layout.buildDirectory.value(newBuildDir)

// subprojects {
//     val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
//     project.layout.buildDirectory.value(newSubprojectBuildDir)
// }

// subprojects {
//     project.evaluationDependsOn(":app")
// }

// tasks.register<Delete>("clean") {
//     delete(rootProject.layout.buildDirectory)
// }
// // ... pichla wala code rehne dena ...

// subprojects {
//     afterEvaluate {
//         val android = extensions.findByName("android") as? com.android.build.gradle.BaseExtension
//         android?.let {
//             if (it.namespace == null) {
//                 // Ye line missing namespace ko fix karegi
//                 it.namespace = "com.csdcorp.speech_to_text" 
//             }
//         }
//     }
// }



// import com.android.build.gradle.BaseExtension // 👈 Ye import zaroori hai!

// buildscript {
//     val kotlinVersion = "1.9.0"
//     repositories {
//         google()
//         mavenCentral()
//     }
//     dependencies {
//         classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:$kotlinVersion")
//         // Namespace fix ke liye ye plugin bhi help karta hai
//         classpath("com.android.tools.build:gradle:8.1.0") 
//     }
// }

// allprojects {
//     repositories {
//         google()
//         mavenCentral()
//     }
// }

// val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
// rootProject.layout.buildDirectory.value(newBuildDir)

// subprojects {
//     val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
//     project.layout.buildDirectory.value(newSubprojectBuildDir)
// }

// subprojects {
//     project.evaluationDependsOn(":app")
// }

// tasks.register<Delete>("clean") {
//     delete(rootProject.layout.buildDirectory)
// }

// // 🛠️ Namespace Fix for Speech to Text & other plugins
// subprojects {
//     afterEvaluate {
//         if (project.hasProperty("android")) {
//             val android = project.extensions.getByName("android") as BaseExtension
//             if (android.namespace == null) {
//                 // Agar plugin ka namespace missing hai, toh hum uska package name assign kar rahe hain
//                 android.namespace = "com.csdcorp.speech_to_text"
//             }
//         }
//     }
// }










// 1. Plugins block - Versions hata diye hain taaki conflict na ho
plugins {
    id("com.android.application") apply false
    id("com.android.library") apply false
    id("org.jetbrains.kotlin.android") apply false
}

// 2. Buildscript
buildscript {
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        // Kotlin version ko standard rakha hai
        classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:1.9.0")
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// 3. Custom Build Directory Logic
val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

subprojects {
    project.evaluationDependsOn(":app")
}

// 4. Clean Task
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}