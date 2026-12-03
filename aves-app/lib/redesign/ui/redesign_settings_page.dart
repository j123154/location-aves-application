// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables, prefer_const_declarations, unnecessary_brace_in_string_interps
import 'package:aves/model/entry/entry.dart';
import 'package:aves/model/source/collection_source.dart';
import 'package:aves/redesign/map/amap_config.dart';
import 'package:aves/redesign/map/amap_config_page.dart';
import 'package:aves/theme/icons.dart';
import 'package:material_ui/material_ui.dart';

class const RedesignSettingsPage({
  super.key,
  required final CollectionSource source,
}) extends StatefulWidget {
  static const routeName = '/redesign/settings';

  @override
  State<RedesignSettingsPage> createState() => _RedesignSettingsPageState();
}

class _RedesignSettingsPageState extends State<RedesignSettingsPage> {
  static const _bg = Color(0xFFFAFAF9);
  static const _surface = Color(0xFFFFFFFF);
  static const _surface2 = Color(0xFFF4F4F2);
  static const _text = Color(0xFF18181B);
  static const _muted = Color(0xFF6B6B73);
  static const _line = Color(0xFFE4E4E7);
  static const _accent = Color(0xFF2563EB);

  _ThemeChoice _theme = _ThemeChoice.light;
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
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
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
            const SizedBox(height: 24),
            const Text(
              'Aves 1.15.13 · 本地优先的照片管理',
              textAlign: TextAlign.center,
              style: TextStyle(color: _muted, fontSize: 11, height: 1.6),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildTabBar(context),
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
              const Text('1.4.0', style: TextStyle(color: _muted, fontSize: 11, height: 1.4)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          '设置',
          style: TextStyle(color: _text, fontSize: 34, fontWeight: FontWeight.w600, letterSpacing: -0.68, height: 1.14),
        ),
        const SizedBox(height: 7),
        Text('${_entries.length} 张照片 · ${_entries.map((entry) => entry.directory).whereType<String>().toSet().length} 个相簿 · ${_formatSize(_totalBytes)}',
            style: const TextStyle(color: _muted, fontSize: 14, height: 1.4)),
      ],
    );
  }

  Widget _buildStorage() {
    final used = _totalBytes;
    final total = 64 * (1 << 30);
    final percent = (used / total).clamp(0.0, 1.0).toDouble();
    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        border: Border.all(color: _line),
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [BoxShadow(color: Color(0x0F18181B), blurRadius: 2, offset: Offset(0, 1))],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Aves 图库', style: TextStyle(color: _text, fontSize: 14, fontWeight: FontWeight.w600, height: 1.4)),
                    const SizedBox(height: 2),
                    Text('${_entries.length} 张照片 · ${_entries.map((entry) => entry.directory).whereType<String>().toSet().length} 个相簿',
                        style: const TextStyle(color: _muted, fontSize: 12, height: 1.4)),
                  ],
                ),
              ),
              Text('${(used / (1 << 30)).toStringAsFixed(1)} GB',
                  style: const TextStyle(color: _text, fontSize: 20, fontWeight: FontWeight.w600, height: 1.2)),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 6,
              backgroundColor: _surface2,
              valueColor: const AlwaysStoppedAnimation(_accent),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text('已用 ${(percent * 100).round()}%', style: const TextStyle(color: _muted, fontSize: 11)),
              const Spacer(),
              Text('可用 ${_formatSize((total - used).clamp(0, total).toInt())}', style: const TextStyle(color: _muted, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHead(String title, String meta) {
    return Padding(
      padding: const EdgeInsets.only(top: 32, bottom: 12),
      child: Row(
        children: [
          Text(title, style: const TextStyle(color: _text, fontSize: 14, fontWeight: FontWeight.w600)),
          const Spacer(),
          if (meta.isNotEmpty) Text(meta, style: const TextStyle(color: _muted, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildThemeGrid() {
    return Row(
      children: [
        _themeCard(_ThemeChoice.light, '极简白', const Color(0xFFFAFAF9), const Color(0xFF18181B)),
        const SizedBox(width: 8),
        _themeCard(_ThemeChoice.sky, '天蓝', const Color(0xFFEAF5FC), const Color(0xFF0D2A3B)),
        const SizedBox(width: 8),
        _themeCard(_ThemeChoice.dark, '暗色', const Color(0xFF0C0D10), const Color(0xFFF4F4F5)),
      ],
    );
  }

  Widget _themeCard(_ThemeChoice choice, String label, Color bg, Color fg) {
    final active = _theme == choice;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _theme = choice),
        child: Container(
          padding: const EdgeInsets.all(6),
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
                  padding: const EdgeInsets.fromLTRB(8, 9, 8, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(width: 34, height: 4, decoration: BoxDecoration(color: fg.withValues(alpha: 0.82), borderRadius: BorderRadius.circular(2))),
                      const SizedBox(height: 7),
                      Expanded(
                        child: Row(
                          children: [
                            for (var i = 0; i < 3; i++) ...[
                              if (i > 0) const SizedBox(width: 4),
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
              const SizedBox(height: 7),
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
                  if (active) const Icon(AIcons.checked, size: 14, color: _accent),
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
      _row('批量编辑记录', '查看每次写入的内容与时间', const Text('12 次', style: TextStyle(color: _muted, fontSize: 12))),
    ]);
  }

  Widget _buildGridGroup() {
    return _group([
      _row('显示 EXIF 摘要', '在照片详情中优先展示相机与位置', Switch(value: true, onChanged: null)),
      _row('网格间距', '2 列 · 6px', const Text('默认', style: TextStyle(color: _muted, fontSize: 12))),
    ]);
  }

  Widget _buildMapGroup(BuildContext context) {
    return _group([
      InkWell(
        onTap: () => _openMapConfig(context),
        child: _row('地图服务', '高德 Web 端 Key / jscode', const Icon(AIcons.next, size: 18, color: Color(0xFF97979F))),
      ),
    ]);
  }

  Widget _group(List<Widget> children) {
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
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Padding(padding: EdgeInsets.only(left: 16), child: Divider(height: 0.5, color: _line)),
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
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: _text, fontSize: 14, height: 1.4)),
                  const SizedBox(height: 2),
                  Text(sub, style: const TextStyle(color: _muted, fontSize: 11, height: 1.45)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            trailing,
          ],
        ),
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
            const SizedBox(height: 3),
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
        settings: const RouteSettings(name: 'amap/config'),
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

enum _ThemeChoice { light, sky, dark }
