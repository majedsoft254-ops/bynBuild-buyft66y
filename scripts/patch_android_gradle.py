from pathlib import Path
import re

# Configure generated Android Gradle files in a Kotlin/Groovy-safe way.
root_candidates = [Path("android/build.gradle"), Path("android/build.gradle.kts")]
root_gradle = next((p for p in root_candidates if p.exists()), None)
if root_gradle is None:
    raise SystemExit("Android root Gradle file not found")

root_text = root_gradle.read_text(encoding="utf-8")
root_marker = "// MAJED_ADSL_CONTROL: disable release lint tasks"
if root_marker not in root_text:
    if root_gradle.suffix == ".kts":
        root_block = """

// MAJED_ADSL_CONTROL: disable release lint tasks
subprojects {
    tasks.configureEach {
        if (name.startsWith(\"lintVital\")) {
            enabled = false
        }
    }
}
"""
    else:
        root_block = """

// MAJED_ADSL_CONTROL: disable release lint tasks
subprojects {
    tasks.configureEach { task ->
        if (task.name.startsWith(\"lintVital\")) {
            task.enabled = false
        }
    }
}
"""
    root_gradle.write_text(root_text + root_block, encoding="utf-8")

app_candidates = [Path("android/app/build.gradle"), Path("android/app/build.gradle.kts")]
app_gradle = next((p for p in app_candidates if p.exists()), None)
if app_gradle is None:
    raise SystemExit("Android app Gradle file not found")
app_text = app_gradle.read_text(encoding="utf-8")
app_text = re.sub(r"minSdk\s*=\s*flutter\.minSdkVersion", "minSdk = 21", app_text)
app_text = re.sub(r"minSdkVersion\s+flutter\.minSdkVersion", "minSdkVersion 21", app_text)

# Disable the release lint checks that trigger the broken AGP/WebView AAR transform.
app_marker = "// MAJED_ADSL_CONTROL: release lint workaround"
if app_marker not in app_text:
    if app_gradle.suffix == ".kts":
        app_block = """

// MAJED_ADSL_CONTROL: release lint workaround
android {
    lint {
        checkReleaseBuilds = false
        abortOnError = false
    }
}
"""
    else:
        app_block = """

// MAJED_ADSL_CONTROL: release lint workaround
android {
    lint {
        checkReleaseBuilds false
        abortOnError false
    }
}
"""
    app_text += app_block
app_gradle.write_text(app_text, encoding="utf-8")
