# Aves Redesign · Flutter 接入说明

本目录是 deckerst/aves `develop` 的源码快照（Aves 1.15.13+187，Flutter 3.50.1）。以下结论来自实际源码，不是推测。

**当前选择：A（Android-only Aves fork）**，iOS 不在本阶段范围。

## 先看结论

**Aves 是 Android-only 的 Flutter 应用：**

- `pubspec.yaml` 只有 `platforms: android`
- 仓库没有 `ios/` 目录
- Android 原生实现、权限和元数据写入集中在 `android/app/src/main/kotlin`
- 现有地图 `plugins/aves_map` 基于 `flutter_map`，不是高德 JSAPI

因此：

- **Android APK**：可以在 Aves fork 上继续做，CI 配置见 `.github/workflows/build-redesign-debug.yml`。
- **iOS IPA**：不能从当前 Aves 直接产出。要做 iOS 只有三条路：
  1. 另建一个跨平台 Flutter App，只复用本次重设计的 UI 和 `lib/redesign` 里的模型；
  2. 给 Aves 新增 iOS target（工作量大，`MediaStore`、权限、元数据写入都要重写）；
  3. iOS 端只做浏览 + 位置/日期编辑（PhotoKit 不允许原地改任意 EXIF，相机品牌等要导出新副本）。

本环境（Windows、无 Flutter/Java/Android SDK）无法本地编译 APK 或 IPA；构建要走 CI 或装有 Flutter + Android Studio 的机器。

## 现有可复用能力

| 能力 | 位置 |
| --- | --- |
| 多选 | `lib/model/selection.dart`、`lib/widgets/collection/app_bar.dart` |
| 批量入口 | `lib/widgets/collection/app_bar.dart` 的 `EntrySetAction` 菜单 |
| 日期编辑 | `lib/widgets/dialogs/entry_editors/edit_date_dialog.dart` |
| 位置编辑 | `lib/widgets/dialogs/entry_editors/edit_location_dialog.dart` |
| 元数据写入 | `lib/services/metadata/metadata_edit_service.dart`（平台通道 `deckers.thibault/aves/metadata_edit`） |
| 主题 | `lib/theme/themes.dart`、`lib/theme/colors.dart` |
| 地图 | `plugins/aves_map`（`flutter_map`） |

重设计不需要重写 Aves 的扫描、相册和媒体模型；只需要：

1. 把现有 Collection 首页/相册/详情按 `aves/` 设计重排；
2. 新增批量元数据编辑页；
3. 扩展相机字段与历史；
4. 增加高德 JSAPI 的地图选点页；
5. 在 `lib/theme` 增加极简白 / 天蓝 / 暗色三套 token。

## 9 屏映射

| 设计稿 | Aves 落点 |
| --- | --- |
| 配置地图 | 新增 `MapSetupPage`；`shared_preferences` 保存 key/jscode，WebView 加载本地 AMap HTML |
| 媒体集 | 现有 `CollectionPage` + `Selection<AvesEntry>`，调整头部和网格 |
| 相簿 | 现有 collection source / filters |
| 照片详情 | 现有 viewer，重排 metadata info |
| 批量编辑 | 新增 `BatchMetadataPage`，复用 `EntryEditorMixin` |
| 拍摄位置 | 现有 `EditEntryLocationDialog` 扩展为批量；或新页面 |
| 拍摄时间 | 现有 `EditEntryDateDialog` 扩展为批量 |
| 相机信息 | 新增 `CameraMetadataDialog`，使用 `MetadataEditService.editMetadata` |
| 设置 | 现有 settings，增加主题与地图服务 |

## 已加入的代码

- `lib/redesign/camera/camera_metadata.dart`：相机字段模型（品牌、机型、镜头、光圈、快门、ISO、焦距、XMP）。
- `lib/redesign/camera/camera_brands.dart`：12 个品牌，含一加、红米、真我、魅族。
- `lib/redesign/camera/camera_history_store.dart`：用 `shared_preferences` 只保存最后一次；新保存会覆盖旧值。
- `lib/widgets/dialogs/entry_editors/edit_camera_dialog.dart`：批量相机编辑对话框，包含历史记录卡片、品牌选择和字段回填。
- `EntrySetAction.editCamera` 已接入集合批量菜单、`EntrySetActionDelegate` 和 `EntryEditorMixin`。
- `AvesEntry.editCamera` 使用 `MetadataEditService.editMetadata` 写 EXIF：Make、Model、LensModel、FNumber、ExposureTime、PhotographicSensitivity、FocalLength。
- `test/redesign/camera_metadata_test.dart`：品牌数量与 JSON 往返测试。

剩余：在 CI 上跑 `flutter analyze` / `test`，修正可能的编译问题；把 9 屏视觉稿接进 Collection/Viewer/Settings；构建 debug APK。

## Android 构建

**applicationId**：`com.laocation.avesredesign`（按提供的字符串原样设置；debug 构建会自动加 `.debug`，即 `com.laocation.avesredesign.debug`）。Kotlin 代码的 `namespace` 仍是 `deckers.thibault.aves`，只换安装包身份，不搬动原生源码目录。`google-services.json` 的 `package_name` 已同步到新 id；正式发布时请换成你自己 Firebase 项目的配置。

> 注意：`laocation` 如果是 `location` 的笔误，请在发布前改；applicationId 一旦上架就不能再改。

CI 的 debug APK 工作流已经放在 `.github/workflows/build-redesign-debug.yml`，触发方式 `workflow_dispatch`。为避免 zip 快照没有 Flutter submodule 的问题，工作流不依赖 `./flutterw`，而是用 `subosito/flutter-action` 安装 Flutter 3.50.1：

1. checkout（不要求 submodule）；
2. JDK 21 + Android SDK；
3. 拷贝 `flavors/pubspec_play.*` 并 `flutter pub get`；
4. `flutter gen-l10n`；
5. `flutter analyze` + 相机单测；
6. `flutter build apk --debug -t lib/main_play.dart --flavor play`；
7. 上传 `build/app/outputs/**/*.apk`。

本机手动构建需要 Flutter（项目固定 3.50.1）、Java 21、Android SDK 37、NDK 28.2；当前机器没有这些。debug APK 使用 debug keystore，可直接安装测试；release APK 需要 `key.properties` 或 `AVES_STORE_*` 环境变量，参考 `android/app/build.gradle.kts` 和 `.github/workflows/release.yml`。

## iOS IPA（本阶段不做）

已确认走 **A（Android-only）**。Aves 没有 iOS 工程，因此本阶段不产出 IPA；如果以后需要 iOS，只能另建跨平台 Flutter 工程或给 Aves 新增 iOS target。

## 当前状态

- applicationId 已设为 `com.laocation.avesredesign`。
- 相机编辑已接入批量选择菜单。
- Android debug APK 工作流已就绪，但尚未实际运行。
- 新增 `scripts/check_redesign.py` 静态预检，已在本机通过：applicationId、`google-services.json`、相机动作/历史/EXIF 标签、文案键和 CI 步骤都能对上。
- 9 屏视觉稿的完整 Flutter 移植、`flutter analyze`、真机安装验证仍待完成。
