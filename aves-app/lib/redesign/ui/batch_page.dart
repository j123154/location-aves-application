// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables, prefer_const_declarations, unnecessary_brace_in_string_interps
import 'package:aves/model/entry/entry.dart';
import 'package:aves/model/entry/extensions/location.dart';
import 'package:aves/model/entry/extensions/metadata_edition.dart';
import 'package:aves/model/metadata/date_modifier.dart';
import 'package:aves/model/source/collection_source.dart';
import 'package:aves/redesign/camera/camera_metadata.dart';
import 'package:aves/redesign/map/amap_config.dart';
import 'package:aves/redesign/map/amap_config_page.dart';
import 'package:aves/redesign/theme/redesign_theme.dart';
import 'package:aves/redesign/ui/batch_camera_page.dart';
import 'package:aves/redesign/ui/batch_location_page.dart';
import 'package:aves/redesign/ui/batch_time_page.dart';
import 'package:aves/theme/icons.dart';
import 'package:aves/widgets/common/action_mixins/permission_aware.dart';
import 'package:aves/widgets/common/thumbnail/image.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

class const BatchPage({
  super.key,
  required final Set<AvesEntry> entries,
  required final CollectionSource source,
}) extends StatefulWidget {
  static const routeName = '/redesign/batch';

  @override
  State<BatchPage> createState() => _BatchPageState();
}

class _BatchPageState extends State<BatchPage> with PermissionAwareMixin {
  static Color get _bg => RedesignTheme.palette.bg;
  static Color get _surface => RedesignTheme.palette.surface;
  static Color get _text => RedesignTheme.palette.text;
  static Color get _muted => RedesignTheme.palette.muted;
  static Color get _line => RedesignTheme.palette.line;
  static Color get _accent => RedesignTheme.palette.accent;
  static Color get _accentSoft => RedesignTheme.palette.accentSoft;

  CameraMetadata? _camera;
  DateModifier? _date;
  LatLng? _location;
  bool _applying = false;
  bool _applied = false;

  List<AvesEntry> get _entries => widget.entries.toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildNav(context),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 24),
                children: [
                  if (_applied) _buildSuccess(context) else _buildEditor(context),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _applied ? null : _buildActionBar(context),
    );
  }

  Widget _buildNav(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          SizedBox(
            width: 64,
            child: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: Icon(AIcons.previous),
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            ),
          ),
          Expanded(
            child: Text(
              '批量编辑',
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: _text, fontSize: 17, fontWeight: FontWeight.w600, letterSpacing: -0.17),
            ),
          ),
          SizedBox(
            width: 64,
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                foregroundColor: _accent,
                minimumSize: Size(44, 44),
                padding: EdgeInsets.symmetric(horizontal: 8),
                textStyle: TextStyle(fontSize: 15, fontWeight: FontWeight.w400),
              ),
              child: Text(_applied ? '完成' : '取消'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditor(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSummary(context),
        _buildSectionHead('要修改的信息', '3 项'),
        _buildInfoGroup(context),
        _buildSectionHead('写入选项', '推荐'),
        _buildOptions(context),
        SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(top: 1),
              child: Icon(AIcons.locked, size: 14, color: _muted),
            ),
            SizedBox(width: 6),
            Expanded(
              child: Text(
                '原图备份由 Aves 设置控制；确认后会把修改写入所选照片的 EXIF。',
                style: TextStyle(color: _muted, fontSize: 11, height: 1.6),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSummary(BuildContext context) {
    final dates = _entries.map((entry) => entry.bestDate).whereType<DateTime>().map((date) => '${date.year}-${date.month}-${date.day}').toSet();
    final bytes = _entries.fold<int>(0, (sum, entry) => sum + (entry.sizeBytes ?? 0));
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        border: Border.all(color: _line),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [BoxShadow(color: Color(0x0F18181B), blurRadius: 2, offset: Offset(0, 1))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '已选 ${_entries.length} 张照片',
                      style: TextStyle(color: _text, fontSize: 14, fontWeight: FontWeight.w600, height: 1.4),
                    ),
                    SizedBox(height: 3),
                    Text(
                      '${_formatSize(bytes)} · ${dates.length} 个日期',
                      style: TextStyle(color: _muted, fontSize: 12, height: 1.4),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                style: TextButton.styleFrom(
                  foregroundColor: _accent,
                  minimumSize: Size(44, 44),
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  textStyle: TextStyle(fontSize: 12),
                ),
                child: Text('重新选择'),
              ),
            ],
          ),
          SizedBox(height: 12),
          SizedBox(
            height: 44,
            child: Row(
              children: [
                for (var i = 0; i < _entries.length && i < 6; i++) ...[
                  if (i > 0) SizedBox(width: 5),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: ThumbnailImage(
                        entry: _entries[i],
                        extent: 44,
                        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Icon(AIcons.locked, size: 13, color: _muted),
              SizedBox(width: 5),
              Expanded(
                child: Text(
                  '元数据只在本机写入，不会上传',
                  style: TextStyle(color: _muted, fontSize: 11, height: 1.5),
                ),
              ),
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
          Text(meta, style: TextStyle(color: _muted, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildInfoGroup(BuildContext context) {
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
          _buildInfoRow(
            context,
            icon: AIcons.location,
            title: '拍摄位置',
            value: _location == null ? '未设置' : '地图选点 · ${_location!.latitude.toStringAsFixed(4)}, ${_location!.longitude.toStringAsFixed(4)}',
            onTap: _pickLocation,
          ),
          Padding(padding: EdgeInsets.only(left: 66), child: Divider(height: 0.5, color: _line)),
          _buildInfoRow(
            context,
            icon: AIcons.date,
            title: '拍摄时间',
            value: _date == null ? '未设置' : '已设置新的时间',
            onTap: _pickDate,
          ),
          Padding(padding: EdgeInsets.only(left: 66), child: Divider(height: 0.5, color: _line)),
          _buildInfoRow(
            context,
            icon: AIcons.cameraAlbum,
            title: '相机信息',
            value: _camera == null ? '未设置' : '${_camera!.brand} ${_camera!.model}'.trim(),
            onTap: _pickCamera,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 76,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(color: _accentSoft, borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, size: 20, color: _accent),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(color: _text, fontSize: 14, fontWeight: FontWeight.w500, height: 1.4)),
                    SizedBox(height: 2),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: _muted, fontSize: 12, height: 1.45),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8),
              Icon(AIcons.next, size: 18, color: Color(0xFF97979F)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptions(BuildContext context) {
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
          _buildOptionRow('备份原图', '修改前保存原件，可随时恢复', false),
          Padding(padding: EdgeInsets.only(left: 16), child: Divider(height: 0.5, color: _line)),
          _buildOptionRow('同步更新 IPTC 字段', '地点与时间同时写入 XMP / IPTC', false),
        ],
      ),
    );
  }

  Widget _buildOptionRow(String title, String sub, bool value) {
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
                  Text(sub, style: TextStyle(color: _muted, fontSize: 11, height: 1.4)),
                ],
              ),
            ),
            Switch(value: value, onChanged: null),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccess(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 32),
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(color: _accentSoft, shape: BoxShape.circle),
          child: Icon(AIcons.checked, size: 30, color: _accent),
        ),
        SizedBox(height: 20),
        Text(
          '已更新 ${_entries.length} 张照片',
          textAlign: TextAlign.center,
          style: TextStyle(color: _text, fontSize: 24, fontWeight: FontWeight.w600, height: 1.3, letterSpacing: -0.48),
        ),
        SizedBox(height: 8),
        SizedBox(
          width: 280,
          child: Text(
            '位置、时间与相机信息已写入 EXIF。原图备份由 Aves 设置控制。',
            textAlign: TextAlign.center,
            style: TextStyle(color: _muted, fontSize: 12, height: 1.65),
          ),
        ),
        SizedBox(height: 32),
        Container(
          decoration: BoxDecoration(
            color: _surface,
            border: Border.all(color: _line),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              _buildAppliedRow('拍摄位置', _location == null ? '未修改' : '地图选点'),
              Padding(padding: EdgeInsets.only(left: 16), child: Divider(height: 0.5, color: _line)),
              _buildAppliedRow('拍摄时间', _date == null ? '未修改' : '已设置'),
              Padding(padding: EdgeInsets.only(left: 16), child: Divider(height: 0.5, color: _line)),
              _buildAppliedRow('相机信息', _camera == null ? '未修改' : '${_camera!.brand} ${_camera!.model}'.trim()),
            ],
          ),
        ),
        SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: RedesignTheme.palette.action,
              foregroundColor: RedesignTheme.palette.onAction,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              textStyle: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            child: Text('返回照片'),
          ),
        ),
      ],
    );
  }

  Widget _buildAppliedRow(String title, String value) {
    return SizedBox(
      height: 64,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Expanded(child: Text(title, style: TextStyle(color: _text, fontSize: 14, height: 1.4))),
            SizedBox(width: 12),
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.right,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: _text, fontSize: 12, height: 1.45),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionBar(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + (bottom > 34 ? bottom : 34)),
      decoration: BoxDecoration(
        color: _bg.withValues(alpha: 0.96),
        border: Border(top: BorderSide(color: _line, width: 0.5)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '将应用到 ${_entries.length} 张照片 · 修改前请确认原图已备份',
            textAlign: TextAlign.center,
            style: TextStyle(color: _muted, fontSize: 11, height: 1.4),
          ),
          SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _applying ? null : _apply,
              style: ElevatedButton.styleFrom(
                backgroundColor: RedesignTheme.palette.action,
                foregroundColor: RedesignTheme.palette.onAction,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                textStyle: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              child: Text(_applying ? '正在写入…' : '确认修改'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickCamera() async {
    final camera = await Navigator.of(context).push<CameraMetadata>(
      MaterialPageRoute(
        settings: RouteSettings(name: BatchCameraPage.routeName),
        builder: (_) => BatchCameraPage(entryCount: _entries.length),
      ),
    );
    if (camera == null || !mounted) return;
    setState(() => _camera = camera);
  }

  Future<void> _pickDate() async {
    final modifier = await Navigator.of(context).push<DateModifier>(
      MaterialPageRoute(
        settings: RouteSettings(name: BatchTimePage.routeName),
        builder: (_) => BatchTimePage(entry: _entries.first, entryCount: _entries.length),
      ),
    );
    if (modifier == null || !mounted) return;
    setState(() => _date = modifier);
  }

  Future<void> _pickLocation() async {
    var config = await AmapConfig.load();
    if (config == null || !config.isComplete) {
      if (!mounted) return;
      config = await Navigator.of(context).push<AmapConfig>(
        MaterialPageRoute(
          settings: RouteSettings(name: 'amap/config'),
          builder: (_) => AmapConfigPage(initialConfig: config),
        ),
      );
    }
    if (config == null || !config.isComplete || !mounted) return;
    final location = await Navigator.of(context).push<LatLng>(
      MaterialPageRoute(
        settings: RouteSettings(name: BatchLocationPage.routeName),
        builder: (_) => BatchLocationPage(
          config: config!,
          entryCount: _entries.length,
          initialLocation: _entries.first.latLng,
        ),
      ),
    );
    if (location == null || !mounted) return;
    setState(() => _location = location);
  }

  Future<void> _apply() async {
    setState(() => _applying = true);

    if (!await checkStoragePermission(context, widget.entries)) {
      if (!mounted) return;
      setState(() => _applying = false);
      return;
    }

    final dataTypes = <EntryDataType>{};
    for (final entry in _entries) {
      var current = entry;
      if (_camera != null) {
        final types = await current.editCamera(_camera!);
        if (types.isNotEmpty) {
          dataTypes.addAll(types);
          await widget.source.refreshEntries({current}, types);
          current = widget.source.getEntryById(entry.id) ?? current;
        }
      }
      if (_date != null) {
        final types = await current.editDate(_date!);
        if (types.isNotEmpty) {
          dataTypes.addAll(types);
          await widget.source.refreshEntries({current}, types);
          current = widget.source.getEntryById(entry.id) ?? current;
        }
      }
      if (_location != null) {
        final types = await current.editLocation(_location);
        if (types.isNotEmpty) {
          dataTypes.addAll(types);
          await widget.source.refreshEntries({current}, types);
        }
      }
    }

    if (!mounted) return;
    if (dataTypes.isEmpty) {
      setState(() => _applying = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('没有写入任何元数据，请检查文件权限或格式'), behavior: SnackBarBehavior.floating));
      return;
    }
    setState(() {
      _applying = false;
      _applied = true;
    });
  }

  static String _formatSize(int bytes) {
    if (bytes <= 0) return '0 MB';
    if (bytes >= (1 << 30)) return '${(bytes / (1 << 30)).toStringAsFixed(1)} GB';
    return '${(bytes / (1 << 20)).toStringAsFixed(1)} MB';
  }
}
