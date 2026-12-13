pluginManagement {
    repositories { google(); mavenCentral(); gradlePluginPortal() }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google(); mavenCentral()
        maven("https://jitpack.io")      // ShieldControllerExtensions (used by Moonlight)
    }
}
rootProject.name = "HypePlay"
include(":app", ":moonlight")
