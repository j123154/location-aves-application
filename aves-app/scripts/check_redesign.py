#!/usr/bin/env python3
"""Static preflight for the Android redesign integration.

This does not replace `flutter analyze`; it catches wiring regressions that are
easy to lose when rebasing onto a new Aves release.
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
APP_ID = "com.location.avesredesign"
BRANDS = ["一加", "红米", "真我", "魅族"]

errors = []


def read(path: str) -> str:
    p = ROOT / path
    if not p.exists():
        errors.append(f"missing file: {path}")
        return ""
    return p.read_text(encoding="utf-8")


gradle = read("android/app/build.gradle.kts")
if f'val appId = "{APP_ID}"' not in gradle:
    errors.append("android applicationId constant is missing or changed")
if "applicationId = appId" not in gradle:
    errors.append("defaultConfig does not use appId")

try:
    services = json.loads(read("android/app/google-services.json"))
except json.JSONDecodeError as e:
    errors.append(f"google-services.json invalid: {e}")
    services = {}


def walk_packages(value):
    if isinstance(value, dict):
        for key, child in value.items():
            if key == "package_name" and isinstance(child, str):
                yield child
            else:
                yield from walk_packages(child)
    elif isinstance(value, list):
        for child in value:
            yield from walk_packages(child)


packages = list(walk_packages(services))
if not packages:
    errors.append("google-services.json has no package_name")
for package in packages:
    if not package.startswith(APP_ID):
        errors.append(f"google-services package not migrated: {package}")

camera = read("lib/widgets/dialogs/entry_editors/edit_camera_dialog.dart")
for needle in ["CameraMetadata", "CameraHistoryStore", "ChoiceChip", "cameraBrands"]:
    if needle not in camera:
        errors.append(f"camera dialog missing: {needle}")

brands = read("lib/redesign/camera/camera_brands.dart")
for brand in BRANDS:
    if f"'{brand}'" not in brands:
        errors.append(f"camera brand missing: {brand}")

history = read("lib/redesign/camera/camera_history_store.dart")
if "static const _key = 'aves.camera.history'" not in history:
    errors.append("camera history key missing")
if "setString(_key" not in history:
    errors.append("camera history is not overwriting a single record")

actions = read("plugins/aves_model/lib/src/actions/entry_set.dart")
if "editCamera" not in actions:
    errors.append("EntrySetAction.editCamera missing")
if ".editCamera" not in actions:
    errors.append("editCamera not included in any action group")

home = read("lib/redesign/ui/redesign_home_page.dart")
for needle in ["RedesignHomePage", "kRedesignHome", "ThumbnailImage", "BatchPage", "RedesignAlbumsPage", "RedesignSettingsPage", "RedesignViewerPage"]:
    if needle not in home:
        errors.append(f"redesign home missing: {needle}")
if "RedesignShell" not in read("lib/widgets/home/home_page.dart"):
    errors.append("redesign shell is not wired into HomePage")
for path in ["lib/redesign/map/amap_config.dart", "lib/redesign/map/amap_config_page.dart", "lib/redesign/map/amap_webview_page.dart", "lib/redesign/theme/redesign_theme.dart", "lib/redesign/ui/batch_camera_page.dart", "lib/redesign/ui/batch_location_page.dart", "lib/redesign/ui/batch_page.dart", "lib/redesign/ui/batch_time_page.dart", "lib/redesign/ui/redesign_albums_page.dart", "lib/redesign/ui/redesign_settings_page.dart", "lib/redesign/ui/redesign_viewer_page.dart", "lib/redesign/ui/redesign_shell.dart", "lib/redesign/ui/redesign_tab_bar.dart"]:
    if not (ROOT / path).exists():
        errors.append(f"redesign file missing: {path}")
if "RedesignAlbumsPage" not in read("lib/redesign/ui/redesign_home_page.dart"):
    errors.append("RedesignAlbumsPage is not wired into home")
if "BatchCameraPage" not in read("lib/widgets/common/action_mixins/entry_editor.dart"):
    errors.append("BatchCameraPage is not wired into EntryEditorMixin")
if "BatchTimePage" not in read("lib/redesign/ui/batch_page.dart"):
    errors.append("BatchTimePage is not wired into BatchPage")
if "webview_flutter" not in read("pubspec.yaml"):
    errors.append("webview_flutter dependency missing")
if "webview_flutter" not in read("flavors/pubspec_play.yaml"):
    errors.append("webview_flutter missing from play flavor")

delegate = read("lib/widgets/collection/entry_set_action_delegate.dart")
for needle in ["case .editCamera", "_editCamera", "selectCamera"]:
    if needle not in delegate:
        errors.append(f"delegate missing: {needle}")

entry = read("lib/model/entry/extensions/metadata_edition.dart")
for tag in ["Make", "Model", "LensModel", "FNumber", "ExposureTime", "PhotographicSensitivity", "FocalLength"]:
    if f"'{tag}'" not in entry:
        errors.append(f"EXIF tag missing: {tag}")

for lang in ["en", "zh"]:
    try:
        arb = json.loads(read(f"lib/l10n/app_{lang}.arb"))
    except json.JSONDecodeError as e:
        errors.append(f"app_{lang}.arb invalid: {e}")
        continue
    for key in ["entryInfoActionEditCamera", "cameraHistoryTitle", "cameraBrandLabel"]:
        if key not in arb:
            errors.append(f"app_{lang}.arb missing {key}")

workflow = read(".github/workflows/build-redesign-debug.yml")
for needle in ["flutter analyze", "flutter build apk", "camera_metadata_test"]:
    if needle not in workflow:
        errors.append(f"CI workflow missing: {needle}")

if errors:
    print("REDESIGN PREFLIGHT FAILED")
    for error in errors:
        print(f"- {error}")
    sys.exit(1)

print("REDESIGN PREFLIGHT OK")
print(f"- applicationId: {APP_ID}")
print(f"- google-services packages: {', '.join(packages)}")
print(f"- camera brands: {len(BRANDS)} requested brands present")
print("- camera action, history, EXIF tags, l10n and CI wiring present")
