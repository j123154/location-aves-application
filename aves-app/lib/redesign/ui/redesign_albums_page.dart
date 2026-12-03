// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables, prefer_const_declarations, unnecessary_brace_in_string_interps
import 'package:aves/model/entry/entry.dart';
import 'package:aves/model/entry/extensions/favourites.dart';
import 'package:aves/model/entry/extensions/props.dart';
import 'package:aves/model/filters/covered/location.dart';
import 'package:aves/model/filters/covered/stored_album.dart';
import 'package:aves/model/filters/favourite.dart';
import 'package:aves/model/filters/filters.dart';
import 'package:aves/model/filters/mime.dart';
import 'package:aves/model/source/collection_source.dart';
import 'package:aves/theme/icons.dart';
import 'package:aves/widgets/collection/collection_page.dart';
import 'package:aves/redesign/ui/redesign_settings_page.dart';
import 'package:aves/widgets/common/thumbnail/image.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

class const RedesignAlbumsPage({
  super.key,
  required final CollectionSource source,
}) extends StatefulWidget {
  static const routeName = '/redesign/albums';

  @override
  State<RedesignAlbumsPage> createState() => _RedesignAlbumsPageState();
}

class _RedesignAlbumsPageState extends State<RedesignAlbumsPage> {
  static const _bg = Color(0xFFFAFAF9);
  static const _surface = Color(0xFFFFFFFF);
  static const _text = Color(0xFF18181B);
  static const _muted = Color(0xFF6B6B73);
  static const _line = Color(0xFFE4E4E7);
  static const _accent = Color(0xFF2563EB);
  static const _accentSoft = Color(0xFFEEF4FF);

  _AlbumSegment _segment = _AlbumSegment.albums;

  List<AvesEntry> get _entries => widget.source.sortedEntriesByDate;

  List<_AlbumGroup> get _smartAlbums {
    final entries = _entries;
    return [
      _AlbumGroup(name: '最近添加', entries: entries, icon: AIcons.image),
      _AlbumGroup(name: '收藏', entries: entries.where((entry) => entry.isFavourite).toList(), icon: AIcons.favourite),
      _AlbumGroup(name: '视频', entries: entries.where((entry) => entry.isVideo).toList(), icon: AIcons.video),
      _AlbumGroup(
        name: '截图',
        entries: entries.where((entry) => entry.path?.toLowerCase().contains('screenshot') ?? false).toList(),
        icon: AIcons.screenshotAlbum,
      ),
    ];
  }

  List<_AlbumGroup> get _myAlbums {
    final byDirectory = <String, List<AvesEntry>>{};
    for (final entry in _entries) {
      final directory = entry.directory;
      if (directory == null) continue;
      byDirectory.putIfAbsent(directory, () => []).add(entry);
    }
    final groups = byDirectory.entries
        .map((kv) => _AlbumGroup(
              name: p.basename(kv.key).isEmpty ? kv.key : p.basename(kv.key),
              entries: kv.value,
              directory: kv.key,
            ))
        .toList();
    groups.sort((a, b) {
      final da = a.entries.firstOrNull?.bestDate;
      final db = b.entries.firstOrNull?.bestDate;
      if (da == null && db == null) return a.name.compareTo(b.name);
      if (da == null) return 1;
      if (db == null) return -1;
      return db.compareTo(da);
    });
    return groups;
  }

  List<_PlaceGroup> get _placeGroups {
    final byPlace = <String, List<AvesEntry>>{};
    for (final entry in _entries.where((entry) => entry.hasAddress)) {
      final place = entry.addressDetails?.place;
      if (place == null || place.isEmpty) continue;
      byPlace.putIfAbsent(place, () => []).add(entry);
    }
    final groups = byPlace.entries.map((kv) => _PlaceGroup(place: kv.key, entries: kv.value)).toList();
    groups.sort((a, b) => b.entries.length.compareTo(a.entries.length));
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    final smart = _smartAlbums;
    final albums = _myAlbums;
    final places = _placeGroups;
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            _buildHeader(context, albums.length, places.length),
            const SizedBox(height: 20),
            _buildMetaCard(context),
            if (_segment == _AlbumSegment.albums) ...[
              _buildSectionHead('智能相簿', '自动整理'),
              _buildSmartGrid(context, smart),
              _buildSectionHead('我的相簿', '按更新时间'),
              _buildMyAlbums(context, albums),
            ] else if (_segment == _AlbumSegment.places)
              _buildPlaces(context, places)
            else
              _buildEmpty(context),
            const SizedBox(height: 32),
            const Text(
              '只为本地照片建立相簿，不上传云端',
              textAlign: TextAlign.center,
              style: TextStyle(color: _muted, fontSize: 11, height: 1.6),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildTabBar(context),
    );
  }

  Widget _buildHeader(BuildContext context, int albumCount, int placeCount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 48,
          child: Row(
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'aves',
                    style: TextStyle(
                      color: _text,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.02,
                      height: 1,
                    ),
                  ),
                  Container(
                    width: 4,
                    height: 4,
                    margin: const EdgeInsets.only(left: 2, bottom: 2),
                    decoration: const BoxDecoration(color: _accent, shape: BoxShape.circle),
                  ),
                ],
              ),
              const Spacer(),
              IconButton(
                onPressed: () => _toast(context, '新建相簿请在 Aves 相册页操作'),
                icon: const Icon(AIcons.add, size: 21),
                tooltip: '新建相簿',
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          '相簿',
          style: TextStyle(
            color: _text,
            fontSize: 34,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.68,
            height: 1.14,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          '${albumCount} 个相簿 · $placeCount 个地点',
          style: const TextStyle(color: _muted, fontSize: 14, height: 1.4),
        ),
        const SizedBox(height: 20),
        _buildSegmented(),
      ],
    );
  }

  Widget _buildSegmented() {
    final items = [
      (_AlbumSegment.albums, '相簿'),
      (_AlbumSegment.places, '地点'),
      (_AlbumSegment.people, '人物'),
      (_AlbumSegment.tags, '标签'),
    ];
    return Container(
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: _line, width: 0.5))),
      child: Row(
        children: [
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(right: 24),
              child: InkWell(
                onTap: () => setState(() => _segment = item.$1),
                child: SizedBox(
                  height: 44,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        item.$2,
                        style: TextStyle(
                          color: _segment == item.$1 ? _text : _muted,
                          fontSize: 14,
                          fontWeight: _segment == item.$1 ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        height: 2,
                        width: 20,
                        decoration: BoxDecoration(
                          color: _segment == item.$1 ? _accent : Colors.transparent,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(2)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMetaCard(BuildContext context) {
    return InkWell(
      onTap: () => _toast(context, '在媒体集选择照片后，可批量整理位置、时间和相机信息'),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: _surface,
          border: Border.all(color: _line),
          borderRadius: BorderRadius.circular(10),
          boxShadow: const [BoxShadow(color: Color(0x0F18181B), blurRadius: 2, offset: Offset(0, 1))],
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: _accentSoft, borderRadius: BorderRadius.circular(6)),
              child: const Icon(AIcons.location, size: 20, color: _accent),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('批量整理照片信息', style: TextStyle(color: _text, fontSize: 14, fontWeight: FontWeight.w500, height: 1.4)),
                  SizedBox(height: 1),
                  Text('位置、时间、相机品牌，一次改完', style: TextStyle(color: _muted, fontSize: 12, height: 1.45)),
                ],
              ),
            ),
            const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('开始', style: TextStyle(color: _accent, fontSize: 12, fontWeight: FontWeight.w500)),
                SizedBox(width: 2),
                Icon(AIcons.next, size: 15, color: _accent),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHead(String title, String meta) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 12),
      child: Row(
        children: [
          Text(title, style: const TextStyle(color: _text, fontSize: 14, fontWeight: FontWeight.w600)),
          const Spacer(),
          Text(meta, style: const TextStyle(color: _muted, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildSmartGrid(BuildContext context, List<_AlbumGroup> albums) {
    final width = (MediaQuery.sizeOf(context).width - 40 - 12) / 2;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 16,
        childAspectRatio: 0.82,
      ),
      itemCount: albums.length,
      itemBuilder: (context, index) => _buildAlbumCard(context, albums[index], width),
    );
  }

  Widget _buildAlbumCard(BuildContext context, _AlbumGroup album, double width) {
    final cover = album.entries.firstOrNull;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _openGroup(album),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (cover != null)
                    ThumbnailImage(
                      entry: cover,
                      extent: width,
                      devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
                      fit: BoxFit.cover,
                    )
                  else
                    ColoredBox(
                      color: _surface,
                      child: Icon(album.icon ?? AIcons.album, size: 38, color: const Color(0xFF97979F)),
                    ),
                  if (album.name == '视频')
                    const Center(
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: Color(0x6B18181B), shape: BoxShape.circle),
                        child: SizedBox(
                          width: 38,
                          height: 38,
                          child: Icon(AIcons.play, color: Colors.white, size: 18),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Expanded(
                child: Text(
                  album.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: _text, fontSize: 14, fontWeight: FontWeight.w500, height: 1.4),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${album.entries.length}',
                style: const TextStyle(color: _muted, fontSize: 12, height: 1.4),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMyAlbums(BuildContext context, List<_AlbumGroup> albums) {
    if (albums.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(child: Text('还没有相簿', style: TextStyle(color: _muted, fontSize: 14))),
      );
    }
    return Container(
      decoration: BoxDecoration(
        color: _surface,
        border: Border.all(color: _line),
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [BoxShadow(color: Color(0x0F18181B), blurRadius: 2, offset: Offset(0, 1))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < albums.length; i++) ...[
            if (i > 0) const Padding(padding: EdgeInsets.only(left: 76), child: Divider(height: 0.5, color: _line)),
            _buildAlbumRow(context, albums[i]),
          ],
        ],
      ),
    );
  }

  Widget _buildAlbumRow(BuildContext context, _AlbumGroup album) {
    final cover = album.entries.firstOrNull;
    final last = album.entries.firstOrNull?.bestDate;
    return InkWell(
      onTap: () => _openGroup(album),
      child: SizedBox(
        height: 72,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: cover != null
                      ? ThumbnailImage(
                          entry: cover,
                          extent: 48,
                          devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
                          fit: BoxFit.cover,
                        )
                      : ColoredBox(
                          color: _accentSoft,
                          child: Icon(album.icon ?? AIcons.album, size: 22, color: _accent),
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      album.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: _text, fontSize: 14, fontWeight: FontWeight.w500, height: 1.4),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${album.entries.length} 张 · 本地相簿',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: _muted, fontSize: 12, height: 1.45),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _relativeDate(last),
                style: const TextStyle(color: _muted, fontSize: 11, height: 1.4),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaces(BuildContext context, List<_PlaceGroup> places) {
    if (places.isEmpty) return _buildEmpty(context);
    final width = (MediaQuery.sizeOf(context).width - 40 - 12) / 2;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHead('地点', '按照片数量'),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 16,
            childAspectRatio: 0.82,
          ),
          itemCount: places.length,
          itemBuilder: (context, index) {
            final place = places[index];
            final cover = place.entries.first;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _openFilters({LocationFilter(LocationLevel.place, place.place)}),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AspectRatio(
                    aspectRatio: 1,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: ThumbnailImage(
                        entry: cover,
                        extent: width,
                        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          place.place,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: _text, fontSize: 14, fontWeight: FontWeight.w500, height: 1.4),
                        ),
                      ),
                      Text('${place.entries.length}', style: const TextStyle(color: _muted, fontSize: 12)),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 80),
      child: Center(
        child: Text('这里还没有内容', style: TextStyle(color: _muted, fontSize: 14)),
      ),
    );
  }

  Widget _buildTabBar(BuildContext context) {
    return Container(
      height: 83,
      padding: const EdgeInsets.only(top: 5, bottom: 34),
      decoration: BoxDecoration(
        color: _bg.withValues(alpha: 0.9),
        border: const Border(top: BorderSide(color: _line, width: 0.5)),
      ),
      child: Row(
        children: [
          _buildTabItem(
            AIcons.image,
            '媒体集',
            active: false,
            onTap: () => Navigator.of(context).pop(),
          ),
          _buildTabItem(AIcons.album, '相簿', active: true, onTap: () {}),
          _buildTabItem(
            AIcons.settings,
            '设置',
            active: false,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                settings: const RouteSettings(name: RedesignSettingsPage.routeName),
                builder: (_) => RedesignSettingsPage(source: widget.source),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabItem(IconData icon, String label, {required bool active, required VoidCallback onTap}) {
    final color = active ? _accent : _muted;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 23, color: color),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: color, fontSize: 11, height: 1.2, letterSpacing: 0.11),
            ),
          ],
        ),
      ),
    );
  }

  void _openGroup(_AlbumGroup group) {
    if (group.directory != null) {
      _openFilters({StoredAlbumFilter(group.directory!, group.name)});
    } else if (group.name == '收藏') {
      _openFilters({FavouriteFilter.instance});
    } else if (group.name == '视频') {
      _openFilters({MimeFilter.video});
    } else {
      _openFilters({});
    }
  }

  void _openFilters(Set<CollectionFilter> filters) {
    Navigator.of(context).push(
      MaterialPageRoute(
        settings: const RouteSettings(name: CollectionPage.routeName),
        builder: (_) => CollectionPage(source: widget.source, filters: filters),
      ),
    );
  }

  void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  String _relativeDate(DateTime? date) {
    if (date == null) return '';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return '今天';
    if (diff == 1) return '昨天';
    return '${date.month} 月 ${date.day} 日';
  }
}

class const _AlbumGroup({
  required final String name,
  required final List<AvesEntry> entries,
  final String? directory,
  final IconData? icon,
});

class const _PlaceGroup({required final String place, required final List<AvesEntry> entries});

enum _AlbumSegment { albums, places, people, tags }
