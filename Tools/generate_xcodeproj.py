from __future__ import annotations

import hashlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PROJECT = ROOT / "LumenNotes.xcodeproj"
SOURCE_ROOT = ROOT / "LumenNotes"


def oid(key: str) -> str:
    return hashlib.md5(key.encode("utf-8")).hexdigest()[:24].upper()


def quoted(value: str) -> str:
    escaped = value.replace("\\", "\\\\").replace('"', '\\"')
    return f'"{escaped}"'


PROJECT_ID = oid("project")
TARGET_ID = oid("target")
MAIN_GROUP_ID = oid("group:<main>")
PRODUCTS_GROUP_ID = oid("group:Products")
PRODUCT_REF_ID = oid("product:LumenNotes.app")
SOURCES_PHASE_ID = oid("phase:sources")
FRAMEWORKS_PHASE_ID = oid("phase:frameworks")
RESOURCES_PHASE_ID = oid("phase:resources")
PROJECT_CONFIG_LIST_ID = oid("config-list:project")
TARGET_CONFIG_LIST_ID = oid("config-list:target")
PROJECT_DEBUG_ID = oid("config:project:debug")
PROJECT_RELEASE_ID = oid("config:project:release")
TARGET_DEBUG_ID = oid("config:target:debug")
TARGET_RELEASE_ID = oid("config:target:release")


def collect_files() -> list[Path]:
    files = [path for path in SOURCE_ROOT.rglob("*.swift") if path.is_file()]
    files.append(SOURCE_ROOT / "Resources" / "Info.plist")
    files.append(SOURCE_ROOT / "Resources" / "Assets.xcassets")
    files.append(SOURCE_ROOT / "Resources" / "PrivacyInfo.xcprivacy")

    samples = SOURCE_ROOT / "Resources" / "Samples"
    if samples.exists():
        files.extend(
            path for path in samples.rglob("*")
            if path.is_file() and path.suffix in {".pdf", ".pptx"}
        )

    return sorted(files, key=lambda path: path.as_posix().lower())


def file_type(path: Path) -> str:
    if path.suffix == ".swift":
        return "sourcecode.swift"
    if path.suffix == ".plist":
        return "text.plist.xml"
    if path.suffix == ".xcassets":
        return "folder.assetcatalog"
    if path.suffix == ".xcprivacy":
        return "text.xml"
    return "file"


def category(path: Path) -> str:
    if path.suffix == ".swift":
        return "Sources"
    if path.suffix in {".xcassets", ".xcprivacy", ".pdf", ".pptx"}:
        return "Resources"
    return "Resources"


files = collect_files()
swift_files = [path for path in files if path.suffix == ".swift"]
asset_files = [path for path in files if path.suffix == ".xcassets"]

# Build a deterministic group tree.
groups: dict[tuple[str, ...], dict] = {}
root_group = {
    "id": oid("group:LumenNotes"),
    "name": "LumenNotes",
    "path": "LumenNotes",
    "children": [],
}
groups[("LumenNotes",)] = root_group


def ensure_group(parts: tuple[str, ...]) -> dict:
    if parts in groups:
        return groups[parts]
    parent = ensure_group(parts[:-1])
    node = {
        "id": oid("group:" + "/".join(parts)),
        "name": parts[-1],
        "path": parts[-1],
        "children": [],
    }
    groups[parts] = node
    parent["children"].append(("group", node))
    return node


for path in files:
    relative = path.relative_to(SOURCE_ROOT)
    directory_parts = ("LumenNotes",) + relative.parts[:-1]
    parent = ensure_group(directory_parts)
    parent["children"].append(("file", path))


def render_group(node: dict) -> str:
    children: list[str] = []
    group_children = sorted(
        [child for kind, child in node["children"] if kind == "group"],
        key=lambda child: child["name"].lower(),
    )
    file_children = sorted(
        [child for kind, child in node["children"] if kind == "file"],
        key=lambda child: child.name.lower(),
    )
    for child in group_children:
        children.append(f"\t\t\t\t{child['id']} /* {child['name']} */,")
    for child in file_children:
        children.append(f"\t\t\t\t{oid('fileref:' + child.as_posix())} /* {child.name} */,")

    body = "\n".join(children)
    return (
        f"\t\t{node['id']} /* {node['name']} */ = {{\n"
        "\t\t\tisa = PBXGroup;\n"
        "\t\t\tchildren = (\n"
        f"{body}\n"
        "\t\t\t);\n"
        f"\t\t\tname = {quoted(node['name'])};\n"
        f"\t\t\tpath = {quoted(node['path'])};\n"
        "\t\t\tsourceTree = \"<group>\";\n"
        "\t\t};\n"
    )


build_files: list[str] = []
file_refs: list[str] = []
source_entries: list[str] = []
resource_entries: list[str] = []

for path in files:
    relative = path.relative_to(ROOT).as_posix()
    ref_id = oid("fileref:" + path.as_posix())
    line = (
        f"\t\t{ref_id} /* {path.name} */ = {{isa = PBXFileReference; "
        f"lastKnownFileType = {quoted(file_type(path))}; "
        f"path = {quoted(path.name)}; sourceTree = \"<group>\"; }};\n"
    )
    file_refs.append(line)

    if path.suffix in {".swift", ".xcassets", ".xcprivacy", ".pdf", ".pptx"}:
        build_id = oid("buildfile:" + path.as_posix())
        build_files.append(
            f"\t\t{build_id} /* {path.name} in {category(path)} */ = "
            f"{{isa = PBXBuildFile; fileRef = {ref_id} /* {path.name} */; }};\n"
        )
        if path.suffix == ".swift":
            source_entries.append(f"\t\t\t\t{build_id} /* {path.name} in Sources */,")
        else:
            resource_entries.append(f"\t\t\t\t{build_id} /* {path.name} in Resources */,")

group_sections = "\n".join(render_group(node) for node in groups.values())

project_debug_settings = {
    "ALWAYS_SEARCH_USER_PATHS": "NO",
    "CLANG_ANALYZER_NONNULL": "YES",
    "CLANG_ANALYZER_NUMBER_OBJECT_CONVERSION": "YES_AGGRESSIVE",
    "CLANG_CXX_LANGUAGE_STANDARD": "gnu++20",
    "CLANG_ENABLE_MODULES": "YES",
    "CLANG_ENABLE_OBJC_ARC": "YES",
    "CLANG_ENABLE_OBJC_WEAK": "YES",
    "CLANG_WARN_BLOCK_CAPTURE_AUTORELEASING": "YES",
    "CLANG_WARN_BOOL_CONVERSION": "YES",
    "CLANG_WARN_COMMA": "YES",
    "CLANG_WARN_CONSTANT_CONVERSION": "YES",
    "CLANG_WARN_DEPRECATED_OBJC_IMPLEMENTATIONS": "YES",
    "CLANG_WARN_DIRECT_OBJC_ISA_USAGE": "YES_ERROR",
    "CLANG_WARN_DOCUMENTATION_COMMENTS": "YES",
    "CLANG_WARN_EMPTY_BODY": "YES",
    "CLANG_WARN_ENUM_CONVERSION": "YES",
    "CLANG_WARN_INFINITE_RECURSION": "YES",
    "CLANG_WARN_INT_CONVERSION": "YES",
    "CLANG_WARN_NON_LITERAL_NULL_CONVERSION": "YES",
    "CLANG_WARN_OBJC_IMPLICIT_RETAIN_SELF": "YES",
    "CLANG_WARN_OBJC_LITERAL_CONVERSION": "YES",
    "CLANG_WARN_OBJC_ROOT_CLASS": "YES_ERROR",
    "CLANG_WARN_QUOTED_INCLUDE_IN_FRAMEWORK_HEADER": "YES",
    "CLANG_WARN_RANGE_LOOP_ANALYSIS": "YES",
    "CLANG_WARN_STRICT_PROTOTYPES": "YES",
    "CLANG_WARN_SUSPICIOUS_MOVE": "YES",
    "CLANG_WARN_UNGUARDED_AVAILABILITY": "YES_AGGRESSIVE",
    "CLANG_WARN_UNREACHABLE_CODE": "YES",
    "CLANG_WARN__DUPLICATE_METHOD_MATCH": "YES",
    "COPY_PHASE_STRIP": "NO",
    "DEBUG_INFORMATION_FORMAT": "dwarf",
    "ENABLE_STRICT_OBJC_MSGSEND": "YES",
    "ENABLE_TESTABILITY": "YES",
    "ENABLE_USER_SCRIPT_SANDBOXING": "YES",
    "GCC_C_LANGUAGE_STANDARD": "gnu17",
    "GCC_DYNAMIC_NO_PIC": "NO",
    "GCC_NO_COMMON_BLOCKS": "YES",
    "GCC_OPTIMIZATION_LEVEL": "0",
    "GCC_PREPROCESSOR_DEFINITIONS": '("DEBUG=1", "$(inherited)")',
    "GCC_WARN_64_TO_32_BIT_CONVERSION": "YES",
    "GCC_WARN_ABOUT_RETURN_TYPE": "YES_ERROR",
    "GCC_WARN_UNDECLARED_SELECTOR": "YES",
    "GCC_WARN_UNINITIALIZED_AUTOS": "YES_AGGRESSIVE",
    "GCC_WARN_UNUSED_FUNCTION": "YES",
    "GCC_WARN_UNUSED_VARIABLE": "YES",
    "IPHONEOS_DEPLOYMENT_TARGET": "17.0",
    "LOCALIZATION_PREFERS_STRING_CATALOGS": "YES",
    "MTL_ENABLE_DEBUG_INFO": "INCLUDE_SOURCE",
    "MTL_FAST_MATH": "YES",
    "ONLY_ACTIVE_ARCH": "YES",
    "SDKROOT": "iphoneos",
    "SWIFT_ACTIVE_COMPILATION_CONDITIONS": '"DEBUG $(inherited)"',
    "SWIFT_OPTIMIZATION_LEVEL": '"-Onone"',
}

project_release_settings = dict(project_debug_settings)
project_release_settings.update(
    {
        "COPY_PHASE_STRIP": "NO",
        "DEBUG_INFORMATION_FORMAT": "dwarf-with-dsym",
        "ENABLE_NS_ASSERTIONS": "NO",
        "GCC_OPTIMIZATION_LEVEL": "s",
        "GCC_PREPROCESSOR_DEFINITIONS": '("$(inherited)")',
        "MTL_ENABLE_DEBUG_INFO": "NO",
        "SWIFT_COMPILATION_MODE": "wholemodule",
        "SWIFT_OPTIMIZATION_LEVEL": '"-O"',
        "VALIDATE_PRODUCT": "YES",
    }
)
project_release_settings.pop("ENABLE_TESTABILITY", None)
project_release_settings.pop("ONLY_ACTIVE_ARCH", None)
project_release_settings.pop("SWIFT_ACTIVE_COMPILATION_CONDITIONS", None)

target_debug_settings = {
    "ASSETCATALOG_COMPILER_APPICON_NAME": "AppIcon",
    "ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME": "AccentColor",
    "CODE_SIGN_STYLE": "Automatic",
    "CURRENT_PROJECT_VERSION": "1",
    "DEVELOPMENT_TEAM": "U5PY3KBVFZ",
    "ENABLE_PREVIEWS": "YES",
    "GENERATE_INFOPLIST_FILE": "NO",
    "INFOPLIST_FILE": "LumenNotes/Resources/Info.plist",
    "IPHONEOS_DEPLOYMENT_TARGET": "17.0",
    "LUMEN_API_BASE_URL": '""',
    "LUMEN_API_MODE": "mock",
    "LUMEN_API_REQUEST_TIMEOUT": "20",
    "LUMEN_API_RESOURCE_TIMEOUT": "40",
    "LUMEN_CLOUDBASE_ENV_ID": '""',
    "LD_RUNPATH_SEARCH_PATHS": '("$(inherited)", "@executable_path/Frameworks")',
    "MARKETING_VERSION": "1.0.0",
    "PRODUCT_BUNDLE_IDENTIFIER": "com.cnzhou.lumenotes",
    "PRODUCT_NAME": '"$(TARGET_NAME)"',
    "SUPPORTED_PLATFORMS": '"iphoneos iphonesimulator"',
    "SUPPORTS_MACCATALYST": "NO",
    "SWIFT_EMIT_LOC_STRINGS": "YES",
    "SWIFT_STRICT_CONCURRENCY": "minimal",
    "SWIFT_VERSION": "5.0",
    "TARGETED_DEVICE_FAMILY": "2",
}
target_release_settings = dict(target_debug_settings)


def render_value(value: str) -> str:
    if value.startswith("(") or value.startswith('"'):
        return value
    if all(character.isalnum() or character in "._/" for character in value):
        return value
    return quoted(value)


def render_settings(settings: dict[str, str]) -> str:
    return "\n".join(
        f"\t\t\t\t{key} = {render_value(value)};"
        for key, value in sorted(settings.items())
    )


pbx = f"""// !$*UTF8*$!
{{
	archiveVersion = 1;
	classes = {{
	}};
	objectVersion = 56;
	objects = {{

/* Begin PBXBuildFile section */
{''.join(build_files)}
/* End PBXBuildFile section */

/* Begin PBXFileReference section */
		{PRODUCT_REF_ID} /* LumenNotes.app */ = {{isa = PBXFileReference; explicitFileType = "wrapper.application"; includeInIndex = 0; path = "LumenNotes.app"; sourceTree = BUILT_PRODUCTS_DIR; }};
{''.join(file_refs)}
/* End PBXFileReference section */

/* Begin PBXFrameworksBuildPhase section */
		{FRAMEWORKS_PHASE_ID} /* Frameworks */ = {{
			isa = PBXFrameworksBuildPhase;
			buildActionMask = 2147483647;
			files = (
			);
			runOnlyForDeploymentPostprocessing = 0;
		}};
/* End PBXFrameworksBuildPhase section */

/* Begin PBXGroup section */
		{MAIN_GROUP_ID} = {{
			isa = PBXGroup;
			children = (
				{root_group['id']} /* LumenNotes */,
				{PRODUCTS_GROUP_ID} /* Products */,
			);
			sourceTree = "<group>";
		}};
		{PRODUCTS_GROUP_ID} /* Products */ = {{
			isa = PBXGroup;
			children = (
				{PRODUCT_REF_ID} /* LumenNotes.app */,
			);
			name = Products;
			sourceTree = "<group>";
		}};
{group_sections}
/* End PBXGroup section */

/* Begin PBXNativeTarget section */
		{TARGET_ID} /* LumenNotes */ = {{
			isa = PBXNativeTarget;
			buildConfigurationList = {TARGET_CONFIG_LIST_ID} /* Build configuration list for PBXNativeTarget "LumenNotes" */;
			buildPhases = (
				{SOURCES_PHASE_ID} /* Sources */,
				{FRAMEWORKS_PHASE_ID} /* Frameworks */,
				{RESOURCES_PHASE_ID} /* Resources */,
			);
			buildRules = (
			);
			dependencies = (
			);
			name = LumenNotes;
			productName = LumenNotes;
			productReference = {PRODUCT_REF_ID} /* LumenNotes.app */;
			productType = "com.apple.product-type.application";
		}};
/* End PBXNativeTarget section */

/* Begin PBXProject section */
		{PROJECT_ID} /* Project object */ = {{
			isa = PBXProject;
			attributes = {{
				BuildIndependentTargetsInParallel = 1;
				LastSwiftUpdateCheck = 2600;
				LastUpgradeCheck = 2600;
				TargetAttributes = {{
					{TARGET_ID} = {{
						CreatedOnToolsVersion = 15.0;
					}};
				}};
			}};
			buildConfigurationList = {PROJECT_CONFIG_LIST_ID} /* Build configuration list for PBXProject "LumenNotes" */;
			compatibilityVersion = "Xcode 14.0";
			developmentRegion = en;
			hasScannedForEncodings = 0;
			knownRegions = (
				en,
				Base,
				"zh-Hans",
			);
			mainGroup = {MAIN_GROUP_ID};
			productRefGroup = {PRODUCTS_GROUP_ID} /* Products */;
			projectDirPath = "";
			projectRoot = "";
			targets = (
				{TARGET_ID} /* LumenNotes */,
			);
		}};
/* End PBXProject section */

/* Begin PBXResourcesBuildPhase section */
		{RESOURCES_PHASE_ID} /* Resources */ = {{
			isa = PBXResourcesBuildPhase;
			buildActionMask = 2147483647;
			files = (
{chr(10).join(resource_entries)}
			);
			runOnlyForDeploymentPostprocessing = 0;
		}};
/* End PBXResourcesBuildPhase section */

/* Begin PBXSourcesBuildPhase section */
		{SOURCES_PHASE_ID} /* Sources */ = {{
			isa = PBXSourcesBuildPhase;
			buildActionMask = 2147483647;
			files = (
{chr(10).join(source_entries)}
			);
			runOnlyForDeploymentPostprocessing = 0;
		}};
/* End PBXSourcesBuildPhase section */

/* Begin XCBuildConfiguration section */
		{PROJECT_DEBUG_ID} /* Debug */ = {{
			isa = XCBuildConfiguration;
			buildSettings = {{
{render_settings(project_debug_settings)}
			}};
			name = Debug;
		}};
		{PROJECT_RELEASE_ID} /* Release */ = {{
			isa = XCBuildConfiguration;
			buildSettings = {{
{render_settings(project_release_settings)}
			}};
			name = Release;
		}};
		{TARGET_DEBUG_ID} /* Debug */ = {{
			isa = XCBuildConfiguration;
			buildSettings = {{
{render_settings(target_debug_settings)}
			}};
			name = Debug;
		}};
		{TARGET_RELEASE_ID} /* Release */ = {{
			isa = XCBuildConfiguration;
			buildSettings = {{
{render_settings(target_release_settings)}
			}};
			name = Release;
		}};
/* End XCBuildConfiguration section */

/* Begin XCConfigurationList section */
		{PROJECT_CONFIG_LIST_ID} /* Build configuration list for PBXProject "LumenNotes" */ = {{
			isa = XCConfigurationList;
			buildConfigurations = (
				{PROJECT_DEBUG_ID} /* Debug */,
				{PROJECT_RELEASE_ID} /* Release */,
			);
			defaultConfigurationIsVisible = 0;
			defaultConfigurationName = Release;
		}};
		{TARGET_CONFIG_LIST_ID} /* Build configuration list for PBXNativeTarget "LumenNotes" */ = {{
			isa = XCConfigurationList;
			buildConfigurations = (
				{TARGET_DEBUG_ID} /* Debug */,
				{TARGET_RELEASE_ID} /* Release */,
			);
			defaultConfigurationIsVisible = 0;
			defaultConfigurationName = Release;
		}};
/* End XCConfigurationList section */
	}};
	rootObject = {PROJECT_ID} /* Project object */;
}}
"""

scheme = f"""<?xml version="1.0" encoding="UTF-8"?>
<Scheme
   LastUpgradeVersion = "2600"
   version = "1.7">
   <BuildAction
      parallelizeBuildables = "YES"
      buildImplicitDependencies = "YES">
      <BuildActionEntries>
         <BuildActionEntry
            buildForTesting = "YES"
            buildForRunning = "YES"
            buildForProfiling = "YES"
            buildForArchiving = "YES"
            buildForAnalyzing = "YES">
            <BuildableReference
               BuildableIdentifier = "primary"
               BlueprintIdentifier = "{TARGET_ID}"
               BuildableName = "LumenNotes.app"
               BlueprintName = "LumenNotes"
               ReferencedContainer = "container:LumenNotes.xcodeproj">
            </BuildableReference>
         </BuildActionEntry>
      </BuildActionEntries>
   </BuildAction>
   <TestAction
      buildConfiguration = "Debug"
      selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB"
      selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB"
      shouldUseLaunchSchemeArgsEnv = "YES">
      <Testables>
      </Testables>
   </TestAction>
   <LaunchAction
      buildConfiguration = "Debug"
      selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB"
      selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB"
      launchStyle = "0"
      useCustomWorkingDirectory = "NO"
      ignoresPersistentStateOnLaunch = "NO"
      debugDocumentVersioning = "YES"
      debugServiceExtension = "internal"
      allowLocationSimulation = "YES">
      <BuildableProductRunnable
         runnableDebuggingMode = "0">
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "{TARGET_ID}"
            BuildableName = "LumenNotes.app"
            BlueprintName = "LumenNotes"
            ReferencedContainer = "container:LumenNotes.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
   </LaunchAction>
   <ProfileAction
      buildConfiguration = "Release"
      shouldUseLaunchSchemeArgsEnv = "YES"
      savedToolIdentifier = ""
      useCustomWorkingDirectory = "NO"
      debugDocumentVersioning = "YES">
      <BuildableProductRunnable
         runnableDebuggingMode = "0">
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "{TARGET_ID}"
            BuildableName = "LumenNotes.app"
            BlueprintName = "LumenNotes"
            ReferencedContainer = "container:LumenNotes.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
   </ProfileAction>
   <AnalyzeAction
      buildConfiguration = "Debug">
   </AnalyzeAction>
   <ArchiveAction
      buildConfiguration = "Release"
      revealArchiveInOrganizer = "YES">
   </ArchiveAction>
</Scheme>
"""

PROJECT.mkdir(parents=True, exist_ok=True)
(PROJECT / "project.pbxproj").write_text(pbx, encoding="utf-8", newline="\n")
scheme_dir = PROJECT / "xcshareddata" / "xcschemes"
scheme_dir.mkdir(parents=True, exist_ok=True)
(scheme_dir / "LumenNotes.xcscheme").write_text(scheme, encoding="utf-8", newline="\n")

print(f"Wrote {PROJECT / 'project.pbxproj'}")
print(f"Wrote {scheme_dir / 'LumenNotes.xcscheme'}")
print(f"Swift files: {len(swift_files)}, resources: {len(asset_files)}, groups: {len(groups)}")
