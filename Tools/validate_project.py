from __future__ import annotations

import json
import plistlib
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
APP = ROOT / "LumenNotes"
PROJECT = ROOT / "LumenNotes.xcodeproj"
PBX = PROJECT / "project.pbxproj"
SCHEME = PROJECT / "xcshareddata" / "xcschemes" / "LumenNotes.xcscheme"
INFO = APP / "Resources" / "Info.plist"
YAML = ROOT / "codemagic.yaml"

errors: list[str] = []
warnings: list[str] = []


def check(condition: bool, message: str) -> None:
    if not condition:
        errors.append(message)


def warn(condition: bool, message: str) -> None:
    if not condition:
        warnings.append(message)


def parse_plist() -> dict:
    with INFO.open("rb") as handle:
        return plistlib.load(handle)


def parse_assets() -> int:
    count = 0
    for path in (APP / "Resources" / "Assets.xcassets").rglob("Contents.json"):
        with path.open("r", encoding="utf-8") as handle:
            json.load(handle)
        count += 1
    return count


def check_info() -> dict:
    info = parse_plist()
    check(info.get("CFBundleDisplayName") == "Lumen Notes", "Info.plist display name")
    check(info.get("CFBundleIconName") == "AppIcon", "Info.plist icon name")
    check(
        info.get("CFBundleIdentifier") == "$(PRODUCT_BUNDLE_IDENTIFIER)",
        "Info.plist bundle identifier must come from build settings",
    )

    manifest = info.get("UIApplicationSceneManifest", {})
    check(
        manifest.get("UIApplicationSupportsMultipleScenes") is True,
        "Multiple scenes must be enabled",
    )
    check(info.get("UIRequiresFullScreen") is False, "UIRequiresFullScreen must be false")
    orientations = info.get("UISupportedInterfaceOrientations~ipad", [])
    check(len(orientations) == 4, "All four iPad orientations must be supported")
    check(info.get("UILaunchScreen") is not None, "UILaunchScreen missing")
    activities = info.get("NSUserActivityTypes", [])
    check(
        "com.cnzhou.lumenotes.writing" in activities,
        "Writing NSUserActivity type missing",
    )
    check(
        info.get("LumenAPIMode") == "$(LUMEN_API_MODE)",
        "Info.plist API mode must be injected",
    )
    check(
        info.get("LumenAPIBaseURL") == "$(LUMEN_API_BASE_URL)",
        "Info.plist API base URL must be injected",
    )
    check(
        info.get("ITSAppUsesNonExemptEncryption") is False,
        "Export compliance declaration missing",
    )
    return info


def check_scheme(target_id: str) -> None:
    tree = ET.parse(SCHEME)
    root = tree.getroot()
    check(root.tag == "Scheme", "Scheme root element")
    blueprint = root.find(".//BuildableReference")
    check(blueprint is not None, "Scheme missing BuildableReference")
    if blueprint is not None:
        check(
            blueprint.get("BlueprintIdentifier") == target_id,
            "Scheme target id does not match project target",
        )
        check(blueprint.get("BuildableName") == "LumenNotes.app", "Scheme buildable name")
        check(blueprint.get("BlueprintName") == "LumenNotes", "Scheme blueprint name")


def check_pbxproj() -> None:
    text = PBX.read_text(encoding="utf-8")
    check(text.startswith("// !$*UTF8*$!"), "project.pbxproj missing UTF8 header")
    check("objectVersion = 56;" in text, "Unexpected pbxproj objectVersion")
    check("TARGETED_DEVICE_FAMILY = 2;" in text, "iPad-only target family missing")
    check("IPHONEOS_DEPLOYMENT_TARGET = 17.0;" in text, "Deployment target missing")
    check(
        "PRODUCT_BUNDLE_IDENTIFIER = com.cnzhou.lumenotes;" in text,
        "Bundle identifier missing",
    )
    check("SWIFT_VERSION = 5.0;" in text, "Swift version missing")
    check("DEVELOPMENT_TEAM = U5PY3KBVFZ;" in text, "Development team missing")
    check("LUMEN_API_MODE = mock;" in text, "Default Mock API mode missing")
    check('LUMEN_API_BASE_URL = "";' in text, "API base URL must default empty")
    check('productType = "com.apple.product-type.application";' in text, "App product type")
    check("ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon;" in text, "App icon setting")
    check(
        "INFOPLIST_FILE = LumenNotes/Resources/Info.plist;" in text,
        "Info.plist build setting",
    )
    check("Sources */ = {" in text, "Sources build phase missing")
    check("Resources */ = {" in text, "Resources build phase missing")

    target_match = re.search(
        r"([0-9A-F]{24}) /\* LumenNotes \*/ = \{\n\s+isa = PBXNativeTarget;",
        text,
    )
    check(target_match is not None, "PBXNativeTarget not found")
    target_id = target_match.group(1) if target_match else ""
    if target_id:
        check_scheme(target_id)

    swift_files = sorted(APP.rglob("*.swift"))
    check(len(swift_files) >= 100, f"Unexpectedly few Swift files: {len(swift_files)}")
    for path in swift_files:
        check(
            path.name in text,
            f"Swift file missing from pbxproj: {path.relative_to(ROOT)}",
        )

    source_phase = text.split("/* Begin PBXSourcesBuildPhase section */", 1)[-1]
    source_phase = source_phase.split("/* End PBXSourcesBuildPhase section */", 1)[0]
    source_count = len(re.findall(r"in Sources \*/,", source_phase))
    check(
        source_count == len(swift_files),
        f"Sources phase count {source_count} != {len(swift_files)}",
    )

    ids = re.findall(r"^\t\t([0-9A-F]{24}) /\*", text, flags=re.MULTILINE)
    check(len(ids) == len(set(ids)), "Duplicate PBX object ids")

    for required in [
        "Assets.xcassets",
        "Resources */ = {",
    ]:
        check(required in text, f"pbxproj missing {required}")


def check_codemagic() -> None:
    text = YAML.read_text(encoding="utf-8")
    check("triggering:" not in text, "Codemagic must remain manual-only")
    check("submit_to_testflight: false" in text, "TestFlight upload mode missing")
    check("submit_to_app_store: false" in text, "App Store submission must stay off")
    check(
        "https://github.com/cnzhoujlu/lumen-flownotes.git" in text,
        "Repository URL missing",
    )
    check(
        'app_store_connect: "Lumen Flownotes CI"' in text,
        "App Store Connect integration missing",
    )
    check("com.cnzhou.lumenotes" in text, "Codemagic bundle id missing")
    check("xcode-project use-profiles" in text, "Profile setup missing")
    check("xcode-project build-ipa" in text, "IPA build missing")


def check_swift() -> None:
    forbidden = {
        "AsyncImage": "remote image",
        "CoreData": "persistence",
        "SwiftData": "persistence",
        "FileManager": "file persistence",
        "UIScreen.main": "fixed screen sizing",
        "NavigationView(": "deprecated navigation",
        "UIDevice": "device idiom assumptions",
        "NSManagedObject": "Core Data",
    }

    swift_files = sorted(APP.rglob("*.swift"))
    all_source = ""
    for path in swift_files:
        text = path.read_text(encoding="utf-8")
        all_source += text
        check(text.endswith("\n"), f"Missing trailing newline: {path.relative_to(ROOT)}")
        for token, reason in forbidden.items():
            check(
                token not in text,
                f"Forbidden {token} ({reason}) in {path.relative_to(ROOT)}",
            )
        check(
            text.count("{") == text.count("}"),
            f"Unbalanced braces in {path.relative_to(ROOT)}",
        )
        check(
            text.count("(") == text.count(")"),
            f"Unbalanced parentheses in {path.relative_to(ROOT)}",
        )

    required_tokens = [
        "@AppStorage",
        "NavigationSplitView",
        ".preferredColorScheme",
        ".tint(",
        "ColorPicker",
        "regularMaterial",
        "@main",
        "FeaturePlaceholderView",
        "TimelineView",
        ".scrollTargetBehavior(.viewAligned)",
        "ContentUnavailableView",
        "PKCanvasView",
        "drawingPolicy = .anyInput",
        "ObservableObject",
        "onContinueUserActivity",
        "NSItemProvider",
        "writingSpace",
        "WindowGroup(\"Writing\"",
        "WritingWindowPayload",
        "SessionState",
        "ClassFlowMockData",
        "ClassFlowReviewView",
        "ClassFlowPlaybackView",
        "PlaybackProgress",
        "ReviewLayerVisibility",
        "ReviewInkCanvas",
        "phaseAnimator",
        "syncOverWiFiOnly",
        "defaultLandingPage",
        "toolbarPosition",
        "toolbarMode",
        "toolbarDraggable",
        "doubleTapCanvasAction",
        "pencilDoubleTapAction",
        "palmRejectionEnabled",
        "classFlowMarkerShortcut",
        "classFlowDefaultMarker",
        "playbackPosition",
        "pauseOnScrub",
        "reviewInkHex",
        "reviewLayerDefaultVisible",
        "StorageManagementView",
        "TrashView",
        "HelpAboutSettingsSection",
        "SettingsAppIcon",
        "MockNetworkClient",
        "URLSessionNetworkClient",
        "APIConfiguration",
        "KeychainTokenStore",
        "AuthStore",
        "LoginView",
        "CourseSyncService",
        "CloudCourseDTO",
        "Authorization",
        "arrow.triangle.2.circlepath",
        "lumen_courses",
        "apple.logo",
        "AuthProvider",
    ]
    for token in required_tokens:
        check(token in all_source, f"Required implementation token missing: {token}")

    writing_files = sorted(
        list((APP / "Views" / "Writing").rglob("*.swift"))
        + list((APP / "Core" / "Writing").rglob("*.swift"))
    )
    forbidden_in_writing = {
        ".ultraThinMaterial": "live blur material",
        ".regularMaterial": "live blur material",
        ".thinMaterial": "live blur material",
        "UIVisualEffectView": "live blur",
        "UIBlurEffect": "live blur",
        ".blur(": "blur effect",
        ".shadow(": "shadow near canvas",
        "LinearGradient": "gradient near canvas",
        "RadialGradient": "gradient near canvas",
        "UIScreen.main": "global screen sizing",
    }
    for path in writing_files:
        text = path.read_text(encoding="utf-8")
        for token, reason in forbidden_in_writing.items():
            check(
                token not in text,
                f"Forbidden writing token {token} ({reason}) in {path.relative_to(ROOT)}",
            )
    check(len(writing_files) >= 12, "Writing module file count looks incomplete")

    performance_files = [
        APP / "Views" / "ClassFlow" / "ClassFlowIndicator.swift",
        APP / "Views" / "ClassFlow" / "ClassFlowReviewView.swift",
        APP / "Views" / "ClassFlow" / "ClassFlowPlaybackView.swift",
        APP / "Views" / "ClassFlow" / "ClassFlowActivePopover.swift",
        APP / "Views" / "ClassFlow" / "ClassFlowEndSheet.swift",
        APP / "Views" / "ClassFlow" / "ClassFlowLayerPanel.swift",
        APP / "Views" / "ClassFlow" / "ClassFlowTimelineList.swift",
        APP / "Views" / "ClassFlow" / "ReviewInkLayers.swift",
    ]
    performance_files += sorted((APP / "Views" / "ClassFlow" / "Playback").rglob("*.swift"))
    performance_files += sorted((APP / "Core" / "ClassFlow").rglob("*.swift"))

    for path in performance_files:
        text = path.read_text(encoding="utf-8")
        for token, reason in forbidden_in_writing.items():
            check(
                token not in text,
                f"Forbidden ClassFlow performance token {token} ({reason}) "
                f"in {path.relative_to(ROOT)}",
            )

    classflow_files = sorted((APP / "Core" / "ClassFlow").rglob("*.swift"))
    check(
        len(classflow_files) >= 4,
        "ClassFlow core module file count looks incomplete",
    )

    network_files = sorted((APP / "Core" / "Network").rglob("*.swift"))
    auth_files = sorted((APP / "Core" / "Auth").rglob("*.swift"))
    course_files = sorted((APP / "Core" / "Courses").rglob("*.swift"))
    check(len(network_files) >= 8, "Network module file count looks incomplete")
    check(len(auth_files) >= 7, "Auth module file count looks incomplete")
    check(len(course_files) >= 4, "Course sync module file count looks incomplete")

    for path in swift_files:
        text = path.read_text(encoding="utf-8")
        if "URLSession" in text:
            check(
                path.parent == APP / "Core" / "Network",
                f"URLSession outside Network module: {path.relative_to(ROOT)}",
            )

    login_text = (APP / "Views" / "Auth" / "LoginView.swift").read_text(encoding="utf-8")
    check("SecureField" not in login_text, "LoginView must not offer password input")
    check("signIn(username" not in all_source, "Username/password sign-in must not exist")
    check(
        "tcloudbasegateway" not in all_source,
        "Production CloudBase host must not be hard-coded",
    )
    check("service_role" not in all_source, "service_role key must never appear")
    check("apiKey" not in all_source, "API key must never appear in client code")

    settings_files = sorted((APP / "Views" / "Settings").rglob("*.swift"))
    settings_core = sorted((APP / "Core" / "Settings").rglob("*.swift"))
    check(len(settings_files) >= 10, "Settings section file count looks incomplete")
    check(len(settings_core) >= 4, "Settings core file count looks incomplete")

    preference_text = "".join(
        path.read_text(encoding="utf-8")
        for path in settings_core
    )
    preference_names = re.findall(r"static let ([A-Za-z0-9_]+)", preference_text)
    check(
        len(preference_names) == len(set(preference_names)),
        "Duplicate PreferenceKeys static declaration",
    )

    settings_text = "".join(
        path.read_text(encoding="utf-8")
        for path in settings_files + settings_core
    )
    for token, reason in {
        "URLSession": "network request",
        "UNUserNotificationCenter": "real notification permission",
        "FileManager": "real file cleanup",
        "setAlternateIconName": "real alternate icon switch",
        "UIScreen.main": "fixed screen sizing",
    }.items():
        check(token not in settings_text, f"Forbidden settings token {token} ({reason})")


def check_asset_files() -> None:
    icon = APP / "Resources" / "Assets.xcassets" / "AppIcon.appiconset" / "AppIcon-1024.png"
    check(icon.exists(), "App icon PNG missing")
    if icon.exists():
        check(icon.stat().st_size > 10_000, "App icon PNG suspiciously small")
        header = icon.read_bytes()[:8]
        check(header == b"\x89PNG\r\n\x1a\n", "App icon is not a PNG")

    privacy_path = APP / "Resources" / "PrivacyInfo.xcprivacy"
    with privacy_path.open("rb") as handle:
        privacy = plistlib.load(handle)
    check(privacy.get("NSPrivacyTracking") is False, "Privacy manifest tracking flag")
    accessed = privacy.get("NSPrivacyAccessedAPITypes", [])
    check(len(accessed) == 1, "Privacy manifest UserDefaults declaration")
    if accessed:
        check(
            accessed[0].get("NSPrivacyAccessedAPIType")
            == "NSPrivacyAccessedAPICategoryUserDefaults",
            "Privacy manifest API category",
        )


def main() -> int:
    check_info()
    check_pbxproj()
    check_codemagic()
    check_swift()
    check_asset_files()
    asset_count = parse_assets()
    check(asset_count >= 3, "Asset catalog Contents.json files missing")

    for path in [
        APP / "App" / "LumenNotesApp.swift",
        APP / "Core" / "MockData.swift",
        APP / "Core" / "Writing" / "DrawingState.swift",
        APP / "Views" / "Writing" / "WritingView.swift",
        APP / "Views" / "Writing" / "Canvas" / "MockPaperCanvas.swift",
        APP / "Views" / "Writing" / "Toolbar" / "FloatingToolbar.swift",
        APP / "Core" / "ClassFlow" / "ClassFlowModels.swift",
        APP / "Core" / "ClassFlow" / "ClassFlowMockData.swift",
        APP / "Core" / "ClassFlow" / "SessionState.swift",
        APP / "Core" / "ClassFlow" / "ReviewInkStore.swift",
        APP / "Views" / "ClassFlow" / "ClassFlowReviewView.swift",
        APP / "Views" / "ClassFlow" / "ClassFlowPlaybackView.swift",
        APP / "Views" / "ClassFlow" / "Playback" / "ReviewInkCanvas.swift",
        APP / "Core" / "Settings" / "SettingsModels.swift",
        APP / "Core" / "Settings" / "PreferenceKeys+Stage4.swift",
        APP / "Core" / "Settings" / "LumenHaptics.swift",
        APP / "Core" / "Settings" / "AutoLockController.swift",
        APP / "Views" / "Settings" / "SettingsView.swift",
        APP / "Views" / "Settings" / "StorageManagementView.swift",
        APP / "Views" / "Settings" / "TrashView.swift",
        APP / "Views" / "Settings" / "AboutLumenView.swift",
        APP / "Core" / "Network" / "NetworkClient.swift",
        APP / "Core" / "Network" / "MockNetworkClient.swift",
        APP / "Core" / "Network" / "URLSessionNetworkClient.swift",
        APP / "Core" / "Network" / "APIConfiguration.swift",
        APP / "Core" / "Auth" / "KeychainTokenStore.swift",
        APP / "Core" / "Auth" / "AuthStore.swift",
        APP / "Core" / "Auth" / "AuthAPI.swift",
        APP / "Core" / "Courses" / "CourseAPI.swift",
        APP / "Core" / "Courses" / "CourseMapper.swift",
        APP / "Core" / "Courses" / "CourseSyncService.swift",
        APP / "Views" / "Auth" / "LoginView.swift",
        APP / "Views" / "Courses" / "CourseSyncButton.swift",
        PROJECT / "project.pbxproj",
        SCHEME,
        ROOT / "codemagic.yaml",
        ROOT / ".gitignore",
        ROOT / "README.md",
        APP / "Resources" / "PrivacyInfo.xcprivacy",
    ]:
        check(path.exists(), f"Missing deliverable: {path.relative_to(ROOT)}")

    print(f"Swift files: {len(list(APP.rglob('*.swift')))}")
    print(f"Asset catalogs: {asset_count}")
    print(f"Errors: {len(errors)}")
    print(f"Warnings: {len(warnings)}")

    if warnings:
        for warning in warnings:
            print(f"WARN: {warning}")
    if errors:
        for error in errors:
            print(f"ERROR: {error}")
        return 1

    print("Static validation passed.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
