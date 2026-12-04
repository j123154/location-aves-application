// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables, prefer_const_declarations, unnecessary_brace_in_string_interps
import 'package:aves/model/entry/entry.dart';
import 'package:aves/model/source/collection_source.dart';
import 'package:aves/redesign/map/amap_config.dart';
import 'package:aves/redesign/map/amap_config_page.dart';
import 'package:aves/redesign/theme/redesign_theme.dart';
import 'package:aves/theme/icons.dart';
import 'package:material_ui/material_ui.dart';

class const RedesignSettingsPage({
  super.key,
  required final CollectionSource source,
  final bool embedded = false,
}) extends StatefulWidget {
  static const routeName = '/redesign/settings';

  @override
  State<RedesignSettingsPage> createState() => _RedesignSettingsPageState();
}

class _RedesignSettingsPageState extends State<RedesignSettingsPage> {
  static Color get _bg => RedesignTheme.palette.bg;
  static Color get _surface => RedesignTheme.palette.surface;
  static Color get _surface2 => RedesignTheme.palette.surface2;
  static Color get _text => RedesignTheme.palette.text;
  static Color get _muted => RedesignTheme.palette.muted;
  static Color get _line => RedesignTheme.palette.line;
  static Color get _accent => RedesignTheme.palette.accent;

  bool _backup = true;
  bool _keepOriginalTime = true;
  bool _autoDetectBrand = true;

  List<AvesEntry> get _entries => widget.source.sortedEntriesByDate;

  int get _totalBytes => _entries.fold<int>(0, (sum, entry) => sum + (entry.sizeBytes ?? 0));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            _buildHeader(),
            _buildStorage(),
            _buildSectionHead('主题', '外观'),
            _buildThemeGrid(),
            _buildSectionHead('元数据', 'EXIF / XMP'),
            _buildMetadataGroup(),
            _buildSectionHead('照片网格', ''),
            _buildGridGroup(),
            _buildSectionHead('地图', '高德'),
            _buildMapGroup(context),
            SizedBox(height: 24),
            Text(
              'Aves 1.15.13 · 本地优先的照片管理',
              textAlign: TextAlign.center,
              style: TextStyle(color: _muted, fontSize: 11, height: 1.6),
            ),
          ],
        ),
      ),
      bottomNavigationBar: widget.embedded ? null : _buildTabBar(context),
    );
  }

  Widget _buildHeader() {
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
              Text('1.4.0', style: TextStyle(color: _muted, fontSize: 11, height: 1.4)),
            ],
          ),
        ),
        SizedBox(height: 12),
        Text(
          '设置',
          style: TextStyle(color: _text, fontSize: 34, fontWeight: FontWeight.w600, letterSpacing: -0.68, height: 1.14),
        ),
        SizedBox(height: 7),
        Text('${_entries.length} 张照片 · ${_entries.map((entry) => entry.directory).whereType<String>().toSet().length} 个相簿 · ${_formatSize(_totalBytes)}',
            style: TextStyle(color: _muted, fontSize: 14, height: 1.4)),
      ],
    );
  }

  Widget _buildStorage() {
    final used = _totalBytes;
    final total = 64 * (1 << 30);
    final percent = (used / total).clamp(0.0, 1.0).toDouble();
    return Container(
      margin: EdgeInsets.only(top: 20),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        border: Border.all(color: _line),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [BoxShadow(color: Color(0x0F18181B), blurRadius: 2, offset: Offset(0, 1))],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Aves 图库', style: TextStyle(color: _text, fontSize: 14, fontWeight: FontWeight.w600, height: 1.4)),
                    SizedBox(height: 2),
                    Text('${_entries.length} 张照片 · ${_entries.map((entry) => entry.directory).whereType<String>().toSet().length} 个相簿',
                        style: TextStyle(color: _muted, fontSize: 12, height: 1.4)),
                  ],
                ),
              ),
              Text('${(used / (1 << 30)).toStringAsFixed(1)} GB',
                  style: TextStyle(color: _text, fontSize: 20, fontWeight: FontWeight.w600, height: 1.2)),
            ],
          ),
          SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 6,
              backgroundColor: _surface2,
              valueColor: AlwaysStoppedAnimation(_accent),
            ),
          ),
          SizedBox(height: 8),
          Row(
            children: [
              Text('已用 ${(percent * 100).round()}%', style: TextStyle(color: _muted, fontSize: 11)),
              Spacer(),
              Text('可用 ${_formatSize((total - used).clamp(0, total).toInt())}', style: TextStyle(color: _muted, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHead(String title, String meta) {
    return Padding(
      padding: EdgeInsets.only(top: 32, bottom: 12),
      child: Row(
        children: [
          Text(title, style: TextStyle(color: _text, fontSize: 14, fontWeight: FontWeight.w600)),
          Spacer(),
          if (meta.isNotEmpty) Text(meta, style: TextStyle(color: _muted, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildThemeGrid() {
    return ValueListenableBuilder<RedesignThemeMode>(
      valueListenable: RedesignTheme.mode,
      builder: (context, mode, child) => Row(
        children: [
          _themeCard(RedesignThemeMode.light, '极简白', Color(0xFFFAFAF9), Color(0xFF18181B)),
          SizedBox(width: 8),
          _themeCard(RedesignThemeMode.sky, '天蓝', Color(0xFFEAF5FC), Color(0xFF0D2A3B)),
          SizedBox(width: 8),
          _themeCard(RedesignThemeMode.dark, '暗色', Color(0xFF0C0D10), Color(0xFFF4F4F5)),
        ],
      ),
    );
  }

  Widget _themeCard(RedesignThemeMode mode, String label, Color bg, Color fg) {
    final active = RedesignTheme.mode.value == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () => RedesignTheme.set(mode),
        child: Container(
          padding: EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: _surface,
            border: Border.all(color: active ? _accent : _line),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              Container(
                height: 74,
                decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(8, 9, 8, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(width: 34, height: 4, decoration: BoxDecoration(color: fg.withValues(alpha: 0.82), borderRadius: BorderRadius.circular(2))),
                      SizedBox(height: 7),
                      Expanded(
                        child: Row(
                          children: [
                            for (var i = 0; i < 3; i++) ...[
                              if (i > 0) SizedBox(width: 4),
                              Expanded(
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: fg.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 7),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        color: active ? _accent : _text,
                        fontSize: 12,
                        fontWeight: active ? FontWeight.w500 : FontWeight.w400,
                      ),
                    ),
                  ),
                  if (active) Icon(AIcons.checked, size: 14, color: _accent),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetadataGroup() {
    return _group([
      _row('写入前备份原图', '原件保存在 Aves/Backup，保留 30 天', Switch(value: _backup, onChanged: (value) => setState(() => _backup = value))),
      _row('保留原始拍摄时间', '同时写入「修改时间」字段', Switch(value: _keepOriginalTime, onChanged: (value) => setState(() => _keepOriginalTime = value))),
      _row('自动识别相机品牌', '从 EXIF 的 Make 与 Model 读取', Switch(value: _autoDetectBrand, onChanged: (value) => setState(() => _autoDetectBrand = value))),
      _row('批量编辑记录', '查看每次写入的内容与时间', Text('12 次', style: TextStyle(color: _muted, fontSize: 12))),
    ]);
  }

  Widget _buildGridGroup() {
    return _group([
      _row('显示 EXIF 摘要', '在照片详情中优先展示相机与位置', Switch(value: true, onChanged: null)),
      _row('网格间距', '2 列 · 6px', Text('默认', style: TextStyle(color: _muted, fontSize: 12))),
    ]);
  }

  Widget _buildMapGroup(BuildContext context) {
    return _group([
      InkWell(
        onTap: () => _openMapConfig(context),
        child: _row('地图服务', '高德 Web 端 Key / jscode', Icon(AIcons.next, size: 18, color: Color(0xFF97979F))),
      ),
    ]);
  }

  Widget _group(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: _surface,
        border: Border.all(color: _line),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [BoxShadow(color: Color(0x0F18181B), blurRadius: 2, offset: Offset(0, 1))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Padding(padding: EdgeInsets.only(left: 16), child: Divider(height: 0.5, color: _line)),
            children[i],
          ],
        ],
      ),
    );
  }

  Widget _row(String title, String sub, Widget trailing) {
    return SizedBox(
      height: 68,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(color: _text, fontSize: 14, height: 1.4)),
                  SizedBox(height: 2),
                  Text(sub, style: TextStyle(color: _muted, fontSize: 11, height: 1.45)),
                ],
              ),
            ),
            SizedBox(width: 8),
            trailing,
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar(BuildContext context) {
    return Container(
      height: 83,
      padding: EdgeInsets.only(top: 5, bottom: 34),
      decoration: BoxDecoration(
        color: _bg.withValues(alpha: 0.9),
        border: Border(top: BorderSide(color: _line, width: 0.5)),
      ),
      child: Row(
        children: [
          _tabItem(AIcons.image, '媒体集', false, () => Navigator.pop(context)),
          _tabItem(AIcons.album, '相簿', false, () {
            Navigator.pop(context);
          }),
          _tabItem(AIcons.settings, '设置', true, () {}),
        ],
      ),
    );
  }

  Widget _tabItem(IconData icon, String label, bool active, VoidCallback onTap) {
    final color = active ? _accent : _muted;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 23, color: color),
            SizedBox(height: 3),
            Text(label, style: TextStyle(color: color, fontSize: 11, height: 1.2, letterSpacing: 0.11)),
          ],
        ),
      ),
    );
  }

  Future<void> _openMapConfig(BuildContext context) async {
    final config = await AmapConfig.load();
    if (!context.mounted) return;
    await Navigator.of(context).push<AmapConfig>(
      MaterialPageRoute(
        settings: RouteSettings(name: 'amap/config'),
        builder: (_) => AmapConfigPage(initialConfig: config),
      ),
    );
  }

  static String _formatSize(int bytes) {
    if (bytes <= 0) return '0 MB';
    if (bytes >= (1 << 30)) return '${(bytes / (1 << 30)).toStringAsFixed(1)} GB';
    return '${(bytes / (1 << 20)).toStringAsFixed(1)} MB';
  }
}


