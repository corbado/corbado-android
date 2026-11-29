pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
    }
}

rootProject.name = "corbado-android"
include(":api")
include(":sdk")
include(":example")

// Activates the repo's git hooks (.githooks: the shared lint's pre-commit hook) on every Gradle run. Through
// providers.exec so the configuration cache allows it; outside a git checkout or without git it does nothing.
runCatching {
    providers.exec {
        commandLine("git", "config", "core.hooksPath", ".githooks")
        isIgnoreExitValue = true
    }.result.get()
}
