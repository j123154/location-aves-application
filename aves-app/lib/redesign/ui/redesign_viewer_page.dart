// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables, prefer_const_declarations, unnecessary_brace_in_string_interps
import 'package:aves/model/entry/entry.dart';
import 'package:aves/model/entry/extensions/favourites.dart';
import 'package:aves/model/entry/extensions/images.dart';
import 'package:aves/model/entry/extensions/location.dart';
import 'package:aves/model/entry/extensions/metadata_edition.dart';
import 'package:aves/model/entry/extensions/props.dart';
import 'package:aves/model/source/collection_source.dart';
import 'package:aves/redesign/camera/camera_metadata.dart';
import 'package:aves/redesign/theme/redesign_theme.dart';
import 'package:aves/redesign/ui/batch_camera_page.dart';
import 'package:aves/services/common/services.dart';
import 'package:aves/theme/icons.dart';
import 'package:material_ui/material_ui.dart';

class const RedesignViewerPage({
  super.key,
  required final AvesEntry entry,
  required final CollectionSource source,
}) extends StatefulWidget {
  static const routeName = '/redesign/viewer';

  @override
  State<RedesignViewerPage> createState() => _RedesignViewerPageState();
}

class _RedesignViewerPageState extends State<RedesignViewerPage> {
  static Color get _bg => RedesignTheme.palette.bg;
  static Color get _surface => RedesignTheme.palette.surface;
  static Color get _surface2 => RedesignTheme.palette.surface2;
  static Color get _text => RedesignTheme.palette.text;
  static Color get _muted => RedesignTheme.palette.muted;
  static Color get _line => RedesignTheme.palette.line;
  static Color get _accent => RedesignTheme.palette.accent;

  late AvesEntry _entry;

  @override
  void initState() {
    super.initState();
    _entry = widget.entry;
  }

  @override
  Widget build(BuildContext context) {
    final date = _entry.bestDate;
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildNav(context, date),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 32),
                children: [
                  _buildPhoto(context),
                  _buildCaption(context, date),
                  SizedBox(height: 20),
                  _buildLocationCard(context),
                  SizedBox(height: 20),
                  _buildCameraCard(context),
                  SizedBox(height: 12),
                  _buildFileLine(),
                  SizedBox(height: 20),
                  _buildNote(context),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildActions(context),
    );
  }

  Widget _buildNav(BuildContext context, DateTime? date) {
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
              date == null ? '' : _formatNavDate(date),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: _muted, fontSize: 15, fontWeight: FontWeight.w500, height: 1.2),
            ),
          ),
          SizedBox(
            width: 64,
            child: IconButton(
              onPressed: _toggleFavourite,
              icon: Icon(
                AIcons.favourite,
                color: _entry.isFavourite ? _accent : _text,
              ),
              tooltip: _entry.isFavourite ? '取消收藏' : '收藏照片',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhoto(BuildContext context) {
    final ratio = _entry.width > 0 && _entry.height > 0 ? _entry.width / _entry.height : 4 / 5;
    return AspectRatio(
      aspectRatio: ratio.clamp(0.6, 1.2).toDouble(),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image(
              image: _entry.getFullImage(),
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) => ColoredBox(
                color: _surface2,
                child: Icon(AIcons.image, size: 38, color: Color(0xFF97979F)),
              ),
            ),
            if (_entry.isVideo)
              Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(color: Color(0x6B18181B), shape: BoxShape.circle),
                  child: SizedBox(
                    width: 56,
                    height: 56,
                    child: Icon(AIcons.play, color: Colors.white, size: 26),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCaption(BuildContext context, DateTime? date) {
    return Padding(
      padding: EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _entry.bestTitle ?? '',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: _text,
              fontSize: 20,
              fontWeight: FontWeight.w600,
              height: 1.3,
              letterSpacing: -0.2,
            ),
          ),
          SizedBox(height: 5),
          Text(
            date == null ? '未标注时间' : _formatFullDate(date),
            style: TextStyle(color: _muted, fontSize: 12, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationCard(BuildContext context) {
    final location = _entry.latLng;
    final address = _entry.addressDetails;
    final place = address?.place;
    final sub = address?.adminArea;
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _surface,
        border: Border.all(color: _line),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [BoxShadow(color: Color(0x0F18181B), blurRadius: 2, offset: Offset(0, 1))],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              width: 52,
              height: 52,
              child: CustomPaint(painter: _MiniMapPainter(location != null)),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  place == null ? '未标注位置' : '${place}${sub == null ? '' : ' · $sub'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: _text, fontSize: 14, fontWeight: FontWeight.w500, height: 1.4),
                ),
                SizedBox(height: 2),
                Text(
                  location == null
                      ? '照片中没有 GPS 信息'
                      : '${location.latitude.toStringAsFixed(4)}° N, ${location.longitude.toStringAsFixed(4)}° E',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: _muted, fontSize: 11, height: 1.4),
                ),
              ],
            ),
          ),
          SizedBox(width: 8),
          Text('精确到街道', style: TextStyle(color: _muted, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildCameraCard(BuildContext context) {
    final name = _entry.path?.split('/').last ?? '';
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
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(color: _surface2, borderRadius: BorderRadius.circular(8)),
                  child: Icon(AIcons.cameraAlbum, size: 20, color: _muted),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name.isEmpty ? '相机信息' : name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: _text, fontSize: 14, fontWeight: FontWeight.w500, height: 1.4),
                      ),
                      SizedBox(height: 2),
                      Text(
                        '${_entry.mimeType} · ${_entry.width} × ${_entry.height}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: _muted, fontSize: 12, height: 1.4),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    border: Border.all(color: _line),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'EXIF',
                    style: TextStyle(color: _muted, fontSize: 10, letterSpacing: 0.6, height: 1.5),
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(border: Border(top: BorderSide(color: _line))),
            child: Row(
              children: [
                _exifItem('—', '焦距'),
                _exifItem('—', '光圈'),
                _exifItem('—', '快门'),
                _exifItem('—', '感光度'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _exifItem(String value, String label) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.fromLTRB(8, 12, 8, 13),
        decoration: BoxDecoration(border: Border(left: BorderSide(color: _line, width: 0.5))),
        child: Column(
          children: [
            Text(value, style: TextStyle(color: _text, fontSize: 15, fontWeight: FontWeight.w500, height: 1.3)),
            SizedBox(height: 3),
            Text(label, style: TextStyle(color: _muted, fontSize: 11, height: 1.3)),
          ],
        ),
      ),
    );
  }

  Widget _buildFileLine() {
    final name = _entry.path?.split('/').last ?? '';
    final size = _formatSize(_entry.sizeBytes ?? 0);
    return Row(
      children: [
        Text(
          '${_entry.width} × ${_entry.height} · $size',
          style: TextStyle(color: _muted, fontSize: 11),
        ),
        Spacer(),
        Flexible(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: _muted, fontSize: 11, letterSpacing: 0.2),
          ),
        ),
      ],
    );
  }

  Widget _buildNote(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 1),
          child: Icon(AIcons.info, size: 14, color: _muted),
        ),
        SizedBox(width: 6),
        Expanded(
          child: Text(
            '位置、时间与相机信息读取自照片 EXIF。需要统一修改，请返回批量编辑。',
            style: TextStyle(color: _muted, fontSize: 11, height: 1.6),
          ),
        ),
      ],
    );
  }

  Widget _buildActions(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      height: 49 + (bottom > 34 ? bottom : 34),
      padding: EdgeInsets.only(top: 5, bottom: bottom > 34 ? bottom : 34),
      decoration: BoxDecoration(
        color: _bg.withValues(alpha: 0.9),
        border: Border(top: BorderSide(color: _line, width: 0.5)),
      ),
      child: Row(
        children: [
          _action(AIcons.share, '分享', _share),
          _action(AIcons.info, '信息', () {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text('位置、时间与相机信息读取自 EXIF'), behavior: SnackBarBehavior.floating));
          }),
          _action(AIcons.edit, '编辑', _editCamera),
        ],
      ),
    );
  }

  Widget _action(IconData icon, String label, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 22, color: _text),
            SizedBox(height: 3),
            Text(label, style: TextStyle(color: _text, fontSize: 10, height: 1.2)),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleFavourite() async {
    await _entry.toggleFavourite();
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _share() async {
    await appService.shareEntries({_entry});
  }

  Future<void> _editCamera() async {
    final camera = await Navigator.of(context).push<CameraMetadata>(
      MaterialPageRoute(
        settings: RouteSettings(name: BatchCameraPage.routeName),
        builder: (_) => BatchCameraPage(entryCount: 1),
      ),
    );
    if (camera == null || !mounted) return;
    final dataTypes = await _entry.editCamera(camera);
    if (dataTypes.isNotEmpty) {
      await widget.source.refreshEntries({_entry}, dataTypes);
    }
    if (!mounted) return;
    setState(() {});
  }

  static String _formatNavDate(DateTime date) => '${date.month} 月 ${date.day} 日';

  static String _formatFullDate(DateTime date) =>
      '${date.year} 年 ${date.month} 月 ${date.day} 日 · ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

  static String _formatSize(int bytes) {
    if (bytes <= 0) return '0 MB';
    if (bytes >= (1 << 30)) return '${(bytes / (1 << 30)).toStringAsFixed(1)} GB';
    return '${(bytes / (1 << 20)).toStringAsFixed(1)} MB';
  }
}

class _MiniMapPainter(final bool hasLocation) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = Color(0xFFF1F0EA));
    final park = Path()
      ..moveTo(0, size.height * 0.7)
      ..lineTo(size.width * 0.42, size.height * 0.45)
      ..lineTo(size.width, size.height * 0.75)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(park, Paint()..color = Color(0xFFDDE7DC));
    final road = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawLine(Offset(0, size.height * 0.4), Offset(size.width, size.height * 0.8), road);
    canvas.drawLine(Offset(size.width * 0.2, 0), Offset(size.width * 0.6, size.height), road);
    if (hasLocation) {
      final center = Offset(size.width * 0.57, size.height * 0.54);
      canvas.drawCircle(center, 5, Paint()..color = RedesignTheme.palette.accent);
      canvas.drawCircle(center, 1.8, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant _MiniMapPainter oldDelegate) => oldDelegate.hasLocation != hasLocation;
}
