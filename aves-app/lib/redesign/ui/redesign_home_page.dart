import 'dart:async';
import 'dart:math' as math;

import 'package:aves/model/entry/entry.dart';
import 'package:aves/model/entry/extensions/metadata_edition.dart';
import 'package:aves/model/entry/extensions/props.dart';
import 'package:aves/model/filters/filters.dart';
import 'package:aves/model/filters/mime.dart';
import 'package:aves/model/metadata/date_modifier.dart';
import 'package:aves/model/source/collection_lens.dart';
import 'package:aves/model/source/collection_source.dart';
import 'package:aves/redesign/camera/camera_metadata.dart';
import 'package:aves/redesign/map/amap_config.dart';
import 'package:aves/redesign/map/amap_config_page.dart';
import 'package:aves/redesign/map/amap_webview_page.dart';
import 'package:aves/theme/icons.dart';
import 'package:aves/widgets/common/extensions/build_context.dart';
import 'package:aves/widgets/common/thumbnail/image.dart';
import 'package:aves/widgets/dialogs/aves_dialog.dart';
import 'package:aves/widgets/dialogs/entry_editors/edit_camera_dialog.dart';
import 'package:aves/widgets/dialogs/entry_editors/edit_date_dialog.dart';
import 'package:latlong2/latlong.dart';
import 'package:aves/widgets/filter_grids/albums_page.dart';
import 'package:aves/widgets/settings/settings_page.dart';
import 'package:aves/widgets/viewer/entry_viewer_page.dart';
import 'package:material_ui/material_ui.dart';

const bool kRedesignHome = bool.fromEnvironment('REDESIGN_HOME', defaultValue: true);

/// The first screen of the native redesign.
///
/// It intentionally uses the same `CollectionSource`/`CollectionLens` as the
/// rest of Aves, so thumbnails, videos, selection and edits stay native.
class const RedesignHomePage({
  super.key,
  required final CollectionSource source,
}) extends StatefulWidget {
  static const routeName = '/redesign/home';

  @override
  State<RedesignHomePage> createState() => _RedesignHomePageState();
}

class _RedesignHomePageState extends State<RedesignHomePage> {
  late final CollectionLens _collection;
  final Set<AvesEntry> _selected = {};
  _MediaScope _scope = _MediaScope.all;

  @override
  void initState() {
    super.initState();
    _collection = CollectionLens(source: widget.source);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_ensureAmapConfig());
    });
  }

  @override
  void dispose() {
    _collection.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAF9),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            ListenableBuilder(
              listenable: _collection,
              builder: (context, _) => _buildHeader(context, _collection.entryCount),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: _collection,
                builder: (context, _) => _buildGrid(context),
              ),
            ),
            if (_selected.isEmpty)
              _buildNavBar(context)
            else
              _buildSelectionBar(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, int count) {
    final l10n = context.l10n;
    final selecting = _selected.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 12, 8),
      child: SizedBox(
        height: 48,
        child: selecting
            ? Row(
                children: [
                  IconButton(
                    onPressed: () => setState(_selected.clear),
                    icon: const Icon(AIcons.cancel),
                    tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  ),
                  Text(
                    l10n.itemCount(_selected.length),
                    style: const TextStyle(
                      color: Color(0xFF18181B),
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: _editCamera,
                    icon: const Icon(AIcons.cameraAlbum),
                    tooltip: l10n.entryInfoActionEditCamera,
                  ),
                ],
              )
            : Row(
                children: [
                  PopupMenuButton<_MediaScope>(
                    initialValue: _scope,
                    tooltip: l10n.collectionRedesignTitle,
                    onSelected: _setScope,
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: _MediaScope.all,
                        child: Text(l10n.collectionRedesignAllMedia),
                      ),
                      PopupMenuItem(
                        value: _MediaScope.photos,
                        child: Text(l10n.filterMimeImageLabel),
                      ),
                      PopupMenuItem(
                        value: _MediaScope.videos,
                        child: Text(l10n.filterMimeVideoLabel),
                      ),
                    ],
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.collectionRedesignTitle,
                          style: const TextStyle(
                            color: Color(0xFF18181B),
                            fontSize: 28,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.6,
                            height: 1.14,
                          ),
                        ),
                        const SizedBox(width: 2),
                        const Icon(AIcons.down, size: 22),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Text(
                    l10n.itemCount(count),
                    style: const TextStyle(
                      color: Color(0xFF6B6B73),
                      fontSize: 12,
                    ),
                  ),
                  IconButton(
                    onPressed: _openMapConfig,
                    icon: const Icon(AIcons.location, size: 20),
                    tooltip: '地图服务',
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildGrid(BuildContext context) {
    final entries = _collection.sortedEntries;
    if (entries.isEmpty) {
      return Center(
        child: Text(
          context.l10n.collectionEmptyImages,
          style: const TextStyle(color: Color(0xFF6B6B73), fontSize: 14),
        ),
      );
    }

    final dpr = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 2.0;
        const padding = 12.0;
        final tileWidth = (constraints.maxWidth - padding * 2 - spacing) / 2;
        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(padding, 0, padding, 12),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: spacing,
            crossAxisSpacing: spacing,
          ),
          itemCount: entries.length,
          itemBuilder: (context, index) {
            final entry = entries[index];
            return _buildTile(context, entry, tileWidth, dpr);
          },
        );
      },
    );
  }

  Widget _buildTile(BuildContext context, AvesEntry entry, double extent, double dpr) {
    final selected = _selected.contains(entry);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (_selected.isEmpty) {
          _openViewer(entry);
        } else {
          setState(() {
            if (!_selected.remove(entry)) _selected.add(entry);
          });
        }
      },
      onLongPress: () => setState(() {
        if (!_selected.add(entry)) _selected.remove(entry);
      }),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(selected ? 8 : 4),
            child: ThumbnailImage(
              entry: entry,
              extent: extent,
              devicePixelRatio: dpr,
              fit: BoxFit.cover,
            ),
          ),
          if (entry.isVideo)
            const Positioned(
              left: 8,
              bottom: 8,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Color(0x66000000),
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(AIcons.play, color: Colors.white, size: 16),
                ),
              ),
            ),
          if (selected)
            const Positioned(
              top: 8,
              right: 8,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Color(0xFF2563EB),
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: EdgeInsets.all(3),
                  child: Icon(AIcons.checked, color: Colors.white, size: 16),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNavBar(BuildContext context) {
    final l10n = context.l10n;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      padding: EdgeInsets.only(top: 8, bottom: math.max(8.0, bottom)),
      decoration: const BoxDecoration(
        color: Color(0xF7FAFAF9),
        border: Border(top: BorderSide(color: Color(0xFFE4E4E7), width: 0.5)),
      ),
      child: Row(
        children: [
          _navItem(
            context,
            icon: AIcons.image,
            label: l10n.filterMimeImageLabel,
            selected: true,
            onTap: () {},
          ),
          _navItem(
            context,
            icon: AIcons.album,
            label: l10n.albumPageTitle,
            selected: false,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                settings: const RouteSettings(name: AlbumListPage.routeName),
                builder: (_) => const AlbumListPage(initialGroup: null),
              ),
            ),
          ),
          _navItem(
            context,
            icon: AIcons.settings,
            label: l10n.settingsPageTitle,
            selected: false,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                settings: const RouteSettings(name: SettingsPage.routeName),
                builder: (_) => const SettingsPage(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _navItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final color = selected ? const Color(0xFF18181B) : const Color(0xFF97979F);
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 23, color: color),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: color, fontSize: 11, fontWeight: selected ? FontWeight.w600 : FontWeight.w400),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectionBar(BuildContext context) {
    final l10n = context.l10n;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(16, 8, 16, math.max(8.0, bottom)),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE4E4E7), width: 0.5)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.itemCount(_selected.length),
              style: const TextStyle(color: Color(0xFF18181B), fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
          IconButton(
            onPressed: _editDate,
            icon: const Icon(AIcons.date, size: 20),
            tooltip: l10n.entryInfoActionEditDate,
          ),
          IconButton(
            onPressed: _editLocation,
            icon: const Icon(AIcons.location, size: 20),
            tooltip: l10n.entryInfoActionEditLocation,
          ),
          IconButton(
            onPressed: _editCamera,
            icon: const Icon(AIcons.cameraAlbum, size: 20),
            tooltip: l10n.entryInfoActionEditCamera,
          ),
        ],
      ),
    );
  }

  void _setScope(_MediaScope scope) {
    setState(() => _scope = scope);
    _collection.removeFilter(MimeFilter.image);
    _collection.removeFilter(MimeFilter.video);
    switch (scope) {
      case .all:
        break;
      case .photos:
        _collection.addFilters(<CollectionFilter>{MimeFilter.image});
      case .videos:
        _collection.addFilters(<CollectionFilter>{MimeFilter.video});
    }
  }

  void _openViewer(AvesEntry entry) {
    final collection = CollectionLens(source: widget.source, filters: _collection.filters);
    Navigator.of(context).push(
      MaterialPageRoute(
        settings: const RouteSettings(name: EntryViewerPage.routeName),
        builder: (_) => EntryViewerPage(collection: collection, initialEntry: entry),
      ),
    );
  }

  Future<void> _editDate() async {
    final entries = Set<AvesEntry>.of(_selected);
    if (entries.isEmpty) return;

    final modifier = await showAvesDialog<DateModifier>(
      context: context,
      builder: (context) => EditEntryDateDialog(
        entry: entries.first,
        collection: _collection,
      ),
      routeSettings: const RouteSettings(name: EditEntryDateDialog.routeName),
    );
    if (modifier == null || !mounted) return;

    final dataTypes = <EntryDataType>{};
    for (final entry in entries) {
      dataTypes.addAll(await entry.editDate(modifier));
    }
    await _finishEdit(entries, dataTypes);
  }

  Future<void> _editLocation() async {
    final entries = Set<AvesEntry>.of(_selected);
    if (entries.isEmpty) return;

    var config = await AmapConfig.load();
    if (config == null || !config.isComplete) {
      if (!mounted) return;
      config = await Navigator.of(context).push<AmapConfig>(
        MaterialPageRoute(
          settings: const RouteSettings(name: 'amap/config'),
          builder: (_) => AmapConfigPage(initialConfig: config),
        ),
      );
    }
    if (config == null || !config.isComplete || !mounted) return;

    final location = await Navigator.of(context).push<LatLng>(
      MaterialPageRoute(
        settings: const RouteSettings(name: 'amap/picker'),
        builder: (_) => AmapWebViewPage(config: config!),
      ),
    );
    if (location == null || !mounted) return;

    final dataTypes = <EntryDataType>{};
    for (final entry in entries) {
      dataTypes.addAll(await entry.editLocation(location));
    }
    await _finishEdit(entries, dataTypes);
  }

  Future<void> _openMapConfig() async {
    final config = await AmapConfig.load();
    if (!mounted) return;
    await Navigator.of(context).push<AmapConfig>(
      MaterialPageRoute(
        settings: const RouteSettings(name: 'amap/config'),
        builder: (_) => AmapConfigPage(initialConfig: config),
      ),
    );
  }

  Future<void> _ensureAmapConfig() async {
    final config = await AmapConfig.load();
    if (!mounted || config?.isComplete == true) return;
    await Navigator.of(context).push<AmapConfig>(
      MaterialPageRoute(
        settings: const RouteSettings(name: 'amap/config'),
        builder: (_) => AmapConfigPage(initialConfig: config),
      ),
    );
  }

  Future<void> _finishEdit(Set<AvesEntry> entries, Set<EntryDataType> dataTypes) async {
    if (dataTypes.isNotEmpty) {
      await widget.source.refreshEntries(entries, dataTypes);
    }
    if (!mounted) return;
    setState(_selected.clear);
  }

  Future<void> _editCamera() async {
    final entries = Set<AvesEntry>.of(_selected);
    if (entries.isEmpty) return;

    final camera = await showAvesDialog<CameraMetadata>(
      context: context,
      builder: (context) => EditEntryCameraDialog(entryCount: entries.length),
      routeSettings: const RouteSettings(name: EditEntryCameraDialog.routeName),
    );
    if (camera == null || !mounted) return;

    final dataTypes = <EntryDataType>{};
    for (final entry in entries) {
      dataTypes.addAll(await entry.editCamera(camera));
    }
    await _finishEdit(entries, dataTypes);
  }
}

enum _MediaScope { all, photos, videos }
