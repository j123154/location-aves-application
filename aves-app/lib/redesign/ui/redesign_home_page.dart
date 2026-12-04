// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables, prefer_const_declarations, unnecessary_brace_in_string_interps
import 'dart:async';
import 'dart:math' as math;

import 'package:aves/model/entry/entry.dart';
import 'package:aves/model/entry/extensions/favourites.dart';
import 'package:aves/model/entry/extensions/props.dart';
import 'package:aves/model/filters/filters.dart';
import 'package:aves/model/filters/mime.dart';
import 'package:aves/model/source/collection_lens.dart';
import 'package:aves/model/source/collection_source.dart';
import 'package:aves/redesign/map/amap_config.dart';
import 'package:aves/redesign/map/amap_config_page.dart';
import 'package:aves/redesign/theme/redesign_theme.dart';
import 'package:aves/redesign/ui/batch_page.dart';
import 'package:aves/redesign/ui/redesign_albums_page.dart';
import 'package:aves/redesign/ui/redesign_settings_page.dart';
import 'package:aves/redesign/ui/redesign_viewer_page.dart';
import 'package:aves/theme/icons.dart';
import 'package:aves/widgets/common/extensions/build_context.dart';
import 'package:aves/widgets/common/thumbnail/image.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

const bool kRedesignHome = bool.fromEnvironment('REDESIGN_HOME', defaultValue: true);

/// Native redesign home, visually based on the 390x844 design.
///
/// It uses the same `CollectionSource`/`CollectionLens` as Aves, so the photos,
/// videos and metadata are real.
class const RedesignHomePage({
  super.key,
  required final CollectionSource source,
  final bool embedded = false,
  final ValueChanged<bool>? onSelectionModeChanged,
}) extends StatefulWidget {
  static const routeName = '/redesign/home';

  @override
  State<RedesignHomePage> createState() => _RedesignHomePageState();
}

class _RedesignHomePageState extends State<RedesignHomePage> {
  static Color get _bg => RedesignTheme.palette.bg;
  static Color get _surface => RedesignTheme.palette.surface;
  static Color get _text => RedesignTheme.palette.text;
  static Color get _muted => RedesignTheme.palette.muted;
  static Color get _line => RedesignTheme.palette.line;
  static Color get _accent => RedesignTheme.palette.accent;
  static Color get _accentSoft => RedesignTheme.palette.accentSoft;

  final GlobalKey _titleKey = GlobalKey();
  final Set<AvesEntry> _selected = {};
  late final CollectionLens _collection;
  _MediaScope _scope = _MediaScope.all;
  _Segment _segment = _Segment.all;
  bool _selecting = false;
  OverlayEntry? _menuOverlay;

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
    _menuOverlay?.remove();
    _collection.dispose();
    super.dispose();
  }

  List<AvesEntry> get _filteredEntries {
    final entries = _collection.sortedEntries.where((entry) {
      switch (_scope) {
        case _MediaScope.all:
          break;
        case _MediaScope.photos:
          if (!entry.isImage) return false;
        case _MediaScope.videos:
          if (!entry.isVideo) return false;
      }
      switch (_segment) {
        case _Segment.all:
        case _Segment.people:
          return true;
        case _Segment.places:
          return entry.hasAddress;
        case _Segment.favourites:
          return entry.isFavourite;
      }
    }).toList();
    return entries;
  }

  @override
  Widget build(BuildContext context) {
    final selecting = _selecting;
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: _collection,
          builder: (context, _) {
            final entries = _filteredEntries;
            return CustomScrollView(
              slivers: [
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _HomeHeaderDelegate(
                    child: _buildHeader(context, entries),
                  ),
                ),
                if (_scope == _MediaScope.videos)
                  SliverToBoxAdapter(child: _buildVideoFeed(context, entries))
                else
                  ..._buildDayFeed(context, entries),
                SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: selecting
          ? _buildSelectionBar(context)
          : (widget.embedded ? null : _buildTabBar(context)),
    );
  }

  Widget _buildHeader(BuildContext context, List<AvesEntry> entries) {
    final l10n = context.l10n;
    final place = entries.firstWhereOrNull((entry) => entry.hasAddress)?.addressDetails?.place;
    final meta = '${_formatCount(entries.length)} 项${place == null ? '' : ' · $place'}';
    final now = DateTime.now();

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Column(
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
                    Text(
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
                      margin: EdgeInsets.only(left: 2, bottom: 2),
                      decoration: BoxDecoration(color: _accent, shape: BoxShape.circle),
                    ),
                  ],
                ),
                Spacer(),
                TextButton(
                  onPressed: _toggleSelecting,
                  style: TextButton.styleFrom(
                    foregroundColor: _text,
                    minimumSize: Size(44, 44),
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    textStyle: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                  ),
                  child: Text(_selecting ? '完成' : '选择'),
                ),
              ],
            ),
          ),
          SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          key: _titleKey,
                          behavior: HitTestBehavior.opaque,
                          onTap: _toggleMediaMenu,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                l10n.collectionRedesignTitle,
                                style: TextStyle(
                                  color: _text,
                                  fontSize: 34,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: -0.68,
                                  height: 1.14,
                                ),
                              ),
                              SizedBox(width: 6),
                              Padding(
                                padding: EdgeInsets.only(top: 7),
                                child: Icon(AIcons.down, size: 20, color: _muted),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 7),
                    Text(
                      meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: _muted, fontSize: 14, height: 1.4),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.only(bottom: 4),
                child: Text(
                  '最近同步 ${now.hour}:${now.minute.toString().padLeft(2, '0')}',
                  style: TextStyle(color: _muted, fontSize: 12, height: 1.2),
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          _buildSegmented(context),
        ],
      ),
    );
  }

  Widget _buildSegmented(BuildContext context) {
    final items = [
      (_Segment.all, '全部'),
      (_Segment.people, '人物'),
      (_Segment.places, '地点'),
      (_Segment.favourites, '收藏'),
    ];
    return Container(
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: _line, width: 0.5))),
      child: Row(
        children: [
          for (final item in items)
            Padding(
              padding: EdgeInsets.only(right: 24),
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
                      SizedBox(height: 10),
                      Container(
                        height: 2,
                        width: 20,
                        decoration: BoxDecoration(
                          color: _segment == item.$1 ? _accent : Colors.transparent,
                          borderRadius: BorderRadius.vertical(top: Radius.circular(2)),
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

  List<Widget> _buildDayFeed(BuildContext context, List<AvesEntry> entries) {
    if (entries.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 80),
            child: Center(
              child: Text(
                context.l10n.collectionEmptyImages,
                style: TextStyle(color: _muted, fontSize: 14),
              ),
            ),
          ),
        ),
      ];
    }
    final days = <DateTime, List<AvesEntry>>{};
    for (final entry in entries) {
      final date = entry.bestDate;
      if (date == null) continue;
      final day = DateTime(date.year, date.month, date.day);
      days.putIfAbsent(day, () => []).add(entry);
    }
    final keys = days.keys.toList()..sort((a, b) => b.compareTo(a));
    final slivers = <Widget>[];
    for (var i = 0; i < keys.length; i++) {
      final day = keys[i];
      final dayEntries = days[day]!;
      if (i > 0) {
        slivers.add(
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 34, 20, 17),
              child: Divider(height: 1, thickness: 0.5, color: _line),
            ),
          ),
        );
      }
      slivers.add(SliverToBoxAdapter(child: _buildDayHead(context, day, dayEntries)));
      slivers.add(SliverToBoxAdapter(child: _buildHero(context, dayEntries.first)));
      if (dayEntries.length > 1) {
        slivers.add(SliverToBoxAdapter(child: _buildMasonry(context, dayEntries.skip(1).toList())));
      }
    }
    return slivers;
  }

  Widget _buildDayHead(BuildContext context, DateTime day, List<AvesEntry> entries) {
    final place = entries.firstWhereOrNull((entry) => entry.hasAddress)?.addressDetails?.place;
    final allSelected = entries.isNotEmpty && entries.every(_selected.contains);
    return Semantics(
      button: true,
      label: '选择这一天的全部照片',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _toggleDay(entries),
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              AnimatedContainer(
                duration: Duration(milliseconds: 200),
                curve: Curves.easeOut,
                width: _selecting ? 22 : 0,
                margin: EdgeInsets.only(right: _selecting ? 8 : 0),
                child: _selecting
                    ? Padding(
                        padding: EdgeInsets.only(bottom: 18),
                        child: _buildDayCheck(allSelected),
                      )
                    : null,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${day.month} 月 ${day.day} 日',
                      style: TextStyle(
                        color: allSelected ? _accent : _text,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.16,
                        height: 1.25,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      '${_weekday(day)}${place == null ? '' : ' · $place'}',
                      style: TextStyle(color: _muted, fontSize: 12, height: 1.4),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.only(bottom: 1),
                child: Text(
                  '${entries.length} 张',
                  style: TextStyle(color: allSelected ? _accent : _muted, fontSize: 12, height: 1.4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDayCheck(bool selected) {
    return Padding(
      padding: EdgeInsets.only(bottom: 1),
      child: Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: selected ? _accent : _surface,
          shape: BoxShape.circle,
          border: Border.all(color: selected ? _accent : Color(0xFFD4D4D8), width: 1.5),
        ),
        child: selected ? Icon(AIcons.checked, size: 13, color: Colors.white) : null,
      ),
    );
  }

  void _toggleDay(List<AvesEntry> entries) {
    if (entries.isEmpty) return;
    final allSelected = entries.every(_selected.contains);
    final enterSelection = !_selecting;
    setState(() {
      _selecting = true;
      if (allSelected) {
        _selected.removeAll(entries);
      } else {
        _selected.addAll(entries);
      }
    });
    if (enterSelection) widget.onSelectionModeChanged?.call(true);
  }

  Widget _buildHero(BuildContext context, AvesEntry entry) {
    final selected = _selected.contains(entry);
    final date = entry.bestDate;
    final place = entry.addressDetails?.place;
    final sub = entry.addressDetails?.adminArea;
    final extent = MediaQuery.sizeOf(context).width - 40;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _onEntryTap(entry),
        onLongPress: () => _onEntryLongPress(entry),
        child: AspectRatio(
          aspectRatio: 3 / 2,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Stack(
              fit: StackFit.expand,
              children: [
                ThumbnailImage(
                  entry: entry,
                  extent: extent,
                  devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
                  fit: BoxFit.cover,
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.center,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x00000000), Color(0x85000000)],
                      stops: [0.52, 1],
                    ),
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 13,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              place ?? '本地照片',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.14,
                                height: 1.35,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              sub ?? '未标注地点',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                letterSpacing: 0.44,
                                height: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (date != null)
                        Text(
                          _time(date),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            height: 1.2,
                          ),
                        ),
                    ],
                  ),
                ),
                if (selected)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: _accent, width: 3),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                if (_selecting) _buildSelectDot(top: 12, right: 12, selected: selected),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMasonry(BuildContext context, List<AvesEntry> entries) {
    final left = <AvesEntry>[];
    final right = <AvesEntry>[];
    for (var i = 0; i < entries.length; i++) {
      (i.isEven ? left : right).add(entries[i]);
    }
    final width = (MediaQuery.sizeOf(context).width - 40 - 6) / 2;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 6, 20, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _buildMasonryColumn(context, left, width)),
          SizedBox(width: 6),
          Expanded(child: _buildMasonryColumn(context, right, width)),
        ],
      ),
    );
  }

  Widget _buildMasonryColumn(BuildContext context, List<AvesEntry> entries, double width) {
    return Column(
      children: [
        for (var i = 0; i < entries.length; i++)
          Padding(
            padding: EdgeInsets.only(bottom: 6),
            child: _buildTile(context, entries[i], width, i.isEven ? 4 / 5 : 1),
          ),
      ],
    );
  }

  Widget _buildTile(BuildContext context, AvesEntry entry, double width, double ratio) {
    final selected = _selected.contains(entry);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _onEntryTap(entry),
      onLongPress: () => _onEntryLongPress(entry),
      child: AspectRatio(
        aspectRatio: ratio,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Stack(
            fit: StackFit.expand,
            children: [
              ThumbnailImage(
                entry: entry,
                extent: width,
                devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
                fit: BoxFit.cover,
              ),
              if (entry.isVideo)
                Center(
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: Color(0x6B18181B), shape: BoxShape.circle),
                    child: SizedBox(
                      width: 36,
                      height: 36,
                      child: Icon(AIcons.play, color: Colors.white, size: 18),
                    ),
                  ),
                ),
              if (selected)
                Positioned.fill(
                  child: IgnorePointer(
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: _accent, width: 3),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ),
              if (_selecting) _buildSelectDot(top: 8, right: 8, selected: selected),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectDot({required double top, required double right, required bool selected}) {
    return Positioned(
      top: top,
      right: right,
      child: IgnorePointer(
        child: Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: selected ? _accent : Color(0x3818181B),
            shape: BoxShape.circle,
            border: Border.all(color: Color(0xEBFFFFFF), width: 1.5),
          ),
          child: selected ? Icon(AIcons.checked, size: 13, color: Colors.white) : null,
        ),
      ),
    );
  }

  Widget _buildVideoFeed(BuildContext context, List<AvesEntry> entries) {
    if (entries.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 80),
        child: Center(
          child: Text(
            context.l10n.collectionEmptyVideos,
            style: TextStyle(color: _muted, fontSize: 14),
          ),
        ),
      );
    }
    final rows = <Widget>[];
    for (var i = 0; i < entries.length; i += 2) {
      rows.add(
        Padding(
          padding: EdgeInsets.only(bottom: 20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildVideoCard(context, entries[i])),
              SizedBox(width: 12),
              Expanded(
                child: i + 1 < entries.length
                    ? _buildVideoCard(context, entries[i + 1])
                    : SizedBox(),
              ),
            ],
          ),
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: 16),
            child: Text(
              '视频',
              style: TextStyle(color: _text, fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          ...rows,
        ],
      ),
    );
  }

  Widget _buildVideoCard(BuildContext context, AvesEntry entry) {
    final selected = _selected.contains(entry);
    final date = entry.bestDate;
    final name = entry.path?.split('/').last ?? '';
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _onEntryTap(entry),
      onLongPress: () => _onEntryLongPress(entry),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 16 / 10,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ThumbnailImage(
                    entry: entry,
                    extent: (MediaQuery.sizeOf(context).width - 52) / 2,
                    devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
                    fit: BoxFit.cover,
                  ),
                  Center(
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: Color(0x6B18181B), shape: BoxShape.circle),
                      child: SizedBox(
                        width: 36,
                        height: 36,
                        child: Icon(AIcons.play, color: Colors.white, size: 18),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 6,
                    bottom: 6,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                        color: Color(0xB818181B),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        entry.durationText,
                        style: TextStyle(color: Colors.white, fontSize: 11, height: 1.5),
                      ),
                    ),
                  ),
                  if (selected)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: _accent, width: 3),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ),
                  if (_selecting) _buildSelectDot(top: 8, right: 8, selected: selected),
                ],
              ),
            ),
          ),
          SizedBox(height: 8),
          Text(
            name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: _text, fontSize: 14, fontWeight: FontWeight.w500, height: 1.45),
          ),
          SizedBox(height: 3),
          Text(
            date == null ? entry.durationText : '${_date(date)} · ${entry.durationText}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: _muted, fontSize: 11, height: 1.45),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      height: 49 + math.max(34.0, bottom),
      padding: EdgeInsets.only(top: 5, bottom: math.max(34.0, bottom)),
      decoration: BoxDecoration(
        color: _bg.withValues(alpha: 0.9),
        border: Border(top: BorderSide(color: _line, width: 0.5)),
      ),
      child: Row(
        children: [
          _buildTabItem(context, AIcons.image, '媒体集', active: true, onTap: () {}),
          _buildTabItem(
            context,
            AIcons.album,
            '相簿',
            active: false,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                settings: RouteSettings(name: RedesignAlbumsPage.routeName),
                builder: (_) => RedesignAlbumsPage(source: widget.source),
              ),
            ),
          ),
          _buildTabItem(
            context,
            AIcons.settings,
            '设置',
            active: false,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                settings: RouteSettings(name: RedesignSettingsPage.routeName),
                builder: (_) => RedesignSettingsPage(source: widget.source),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabItem(
    BuildContext context,
    IconData icon,
    String label, {
    required bool active,
    required VoidCallback onTap,
  }) {
    final color = active ? _accent : _muted;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 23, color: color),
            SizedBox(height: 3),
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

  Widget _buildSelectionBar(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final height = 49.0 + math.max(34.0, bottom);
    return Container(
      height: height,
      padding: EdgeInsets.fromLTRB(20, 0, 20, math.max(34.0, bottom)),
      decoration: BoxDecoration(
        color: _bg.withValues(alpha: 0.96),
        border: Border(top: BorderSide(color: _line, width: 0.5)),
      ),
      child: Row(
        children: [
          Text(
            '已选 ${_selected.length} 项',
            style: TextStyle(color: _text, fontSize: 14, height: 1),
          ),
          Spacer(),
          TextButton(
            onPressed: _selectAll,
            style: TextButton.styleFrom(
              foregroundColor: _accent,
              minimumSize: Size(44, 44),
              padding: EdgeInsets.symmetric(horizontal: 12),
              textStyle: TextStyle(fontSize: 14),
            ),
            child: Text('全选'),
          ),
          SizedBox(width: 8),
          ElevatedButton(
            onPressed: _selected.isEmpty ? null : _showBatchActions,
            style: ElevatedButton.styleFrom(
              backgroundColor: RedesignTheme.palette.action,
              foregroundColor: RedesignTheme.palette.onAction,
              minimumSize: Size(76, 44),
              padding: EdgeInsets.symmetric(horizontal: 18),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              textStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            child: Text('编辑'),
          ),
        ],
      ),
    );
  }

  void _toggleSelecting() {
    setState(() {
      _selecting = !_selecting;
      if (!_selecting) _selected.clear();
    });
    widget.onSelectionModeChanged?.call(_selecting);
  }

  void _onEntryTap(AvesEntry entry) {
    if (_selecting) {
      setState(() {
        if (!_selected.remove(entry)) _selected.add(entry);
      });
    } else {
      _openViewer(entry);
    }
  }

  void _onEntryLongPress(AvesEntry entry) {
    setState(() {
      _selecting = true;
      _selected.add(entry);
    });
    widget.onSelectionModeChanged?.call(true);
  }

  void _selectAll() {
    setState(() {
      _selected
        ..clear()
        ..addAll(_filteredEntries);
    });
  }

  Future<void> _showBatchActions() async {
    final entries = Set<AvesEntry>.of(_selected);
    if (entries.isEmpty) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        settings: RouteSettings(name: BatchPage.routeName),
        builder: (_) => BatchPage(entries: entries, source: widget.source),
      ),
    );
    if (!mounted) return;
    setState(() {
      _selected.clear();
      _selecting = false;
    });
    widget.onSelectionModeChanged?.call(false);
  }

  void _toggleMediaMenu() {
    if (_menuOverlay != null) {
      _hideMediaMenu();
      return;
    }
    final titleContext = _titleKey.currentContext;
    if (titleContext == null) return;
    final box = titleContext.findRenderObject() as RenderBox?;
    if (box == null) return;
    final offset = box.localToGlobal(Offset.zero);
    final overlay = Overlay.of(context);
    _menuOverlay = OverlayEntry(
      builder: (context) {
        final width = math.min(248.0, MediaQuery.sizeOf(context).width - 24);
        final left = math.min(offset.dx - 8, MediaQuery.sizeOf(context).width - width - 12);
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _hideMediaMenu,
                child: SizedBox(),
              ),
            ),
            Positioned(
              left: left,
              top: offset.dy + box.size.height - 3,
              child: Material(
                color: Colors.transparent,
                child: Container(
                  width: width,
                  padding: EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: _surface,
                    border: Border.all(color: _line),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(color: Color(0x0A18181B), blurRadius: 4, offset: Offset(0, 2)),
                      BoxShadow(color: Color(0x1F18181B), blurRadius: 36, offset: Offset(0, 16)),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildMenuItem(_MediaScope.all, '全部媒体', _countFor(_MediaScope.all)),
                      _buildMenuItem(_MediaScope.photos, '照片', _countFor(_MediaScope.photos)),
                      _buildMenuItem(_MediaScope.videos, '视频', _countFor(_MediaScope.videos)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
    overlay.insert(_menuOverlay!);
    setState(() {});
  }

  Widget _buildMenuItem(_MediaScope scope, String label, int count) {
    final active = _scope == scope;
    return InkWell(
      onTap: () {
        _hideMediaMenu();
        _setScope(scope);
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 48,
        padding: EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: active ? _accentSoft : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: active ? Icon(AIcons.checked, size: 16, color: _accent) : null,
            ),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: TextStyle(color: _text, fontSize: 14, fontWeight: FontWeight.w500),
              ),
            ),
            Text(
              _formatCount(count),
              style: TextStyle(color: _muted, fontSize: 11, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }

  void _hideMediaMenu() {
    _menuOverlay?.remove();
    _menuOverlay = null;
    if (mounted) setState(() {});
  }

  void _setScope(_MediaScope scope) {
    setState(() => _scope = scope);
    _collection.removeFilter(MimeFilter.image);
    _collection.removeFilter(MimeFilter.video);
    switch (scope) {
      case _MediaScope.all:
        break;
      case _MediaScope.photos:
        _collection.addFilters(<CollectionFilter>{MimeFilter.image});
      case _MediaScope.videos:
        _collection.addFilters(<CollectionFilter>{MimeFilter.video});
    }
  }

  int _countFor(_MediaScope scope) {
    final entries = widget.source.visibleEntries;
    switch (scope) {
      case _MediaScope.all:
        return entries.length;
      case _MediaScope.photos:
        return entries.where((entry) => entry.isImage).length;
      case _MediaScope.videos:
        return entries.where((entry) => entry.isVideo).length;
    }
  }

  static String _formatCount(int count) {
    final text = count.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < text.length; i++) {
      if (i > 0 && (text.length - i) % 3 == 0) buffer.write(',');
      buffer.write(text[i]);
    }
    return buffer.toString();
  }

  static String _weekday(DateTime date) {
    const names = ['星期一', '星期二', '星期三', '星期四', '星期五', '星期六', '星期日'];
    return names[date.weekday - 1];
  }

  static String _date(DateTime date) => '${date.month} 月 ${date.day} 日';

  static String _time(DateTime date) => '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

  void _openViewer(AvesEntry entry) {
    Navigator.of(context).push(
      MaterialPageRoute(
        settings: RouteSettings(name: RedesignViewerPage.routeName),
        builder: (_) => RedesignViewerPage(entry: entry, source: widget.source),
      ),
    );
  }

  Future<void> _ensureAmapConfig() async {
    final config = await AmapConfig.load();
    if (!mounted || config?.isComplete == true) return;
    await Navigator.of(context).push<AmapConfig>(
      MaterialPageRoute(
        settings: RouteSettings(name: 'amap/config'),
        builder: (_) => AmapConfigPage(initialConfig: config),
      ),
    );
  }
}

class _HomeHeaderDelegate({required final Widget child}) extends SliverPersistentHeaderDelegate {
  @override
  double get minExtent => 206;

  @override
  double get maxExtent => 206;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return ColoredBox(
      color: RedesignTheme.palette.bg,
      child: child,
    );
  }

  @override
  bool shouldRebuild(covariant _HomeHeaderDelegate oldDelegate) => oldDelegate.child != child;
}

enum _MediaScope { all, photos, videos }

enum _Segment { all, people, places, favourites }
