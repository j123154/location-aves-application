// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables, prefer_const_declarations, unnecessary_brace_in_string_interps
import 'package:aves/redesign/camera/camera_brands.dart';
import 'package:aves/redesign/camera/camera_history_store.dart';
import 'package:aves/redesign/camera/camera_metadata.dart';
import 'package:aves/redesign/theme/redesign_theme.dart';
import 'package:aves/theme/icons.dart';
import 'package:material_ui/material_ui.dart';

class const BatchCameraPage({super.key, required final int entryCount}) extends StatefulWidget {
  static const routeName = '/redesign/batch/camera';

  @override
  State<BatchCameraPage> createState() => _BatchCameraPageState();
}

class _BatchCameraPageState extends State<BatchCameraPage> {
  static Color get _bg => RedesignTheme.palette.bg;
  static Color get _surface => RedesignTheme.palette.surface;
  static Color get _text => RedesignTheme.palette.text;
  static Color get _muted => RedesignTheme.palette.muted;
  static Color get _faint => RedesignTheme.palette.faint;
  static Color get _line => RedesignTheme.palette.line;
  static Color get _accent => RedesignTheme.palette.accent;
  static Color get _accentSoft => RedesignTheme.palette.accentSoft;

  final CameraHistoryStore _historyStore = CameraHistoryStore();
  final _modelController = TextEditingController(text: 'iPhone 15 Pro');
  final _apertureController = TextEditingController(text: 'f/1.78');
  final _shutterController = TextEditingController(text: '1/120 s');
  final _isoController = TextEditingController(text: 'ISO 64');
  final _focalController = TextEditingController(text: '24 mm');
  final _lensController = TextEditingController(text: '后置三摄');

  String _brand = 'Apple';
  CameraMetadata? _history;

  @override
  void initState() {
    super.initState();
    _historyStore.load().then((history) {
      if (mounted) setState(() => _history = history);
    });
  }

  @override
  void dispose() {
    _modelController.dispose();
    _apertureController.dispose();
    _shutterController.dispose();
    _isoController.dispose();
    _focalController.dispose();
    _lensController.dispose();
    super.dispose();
  }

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
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: 1),
                        child: Icon(AIcons.info, size: 14, color: _muted),
                      ),
                      SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '所选照片可能包含多种机型，将统一写入以下信息',
                          style: TextStyle(color: _muted, fontSize: 12, height: 1.6),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24),
                  if (_history != null) _buildHistorySection(),
                  _buildBrandSection(),
                  SizedBox(height: 24),
                  _buildModelField(),
                  SizedBox(height: 24),
                  _buildParamsSection(),
                  SizedBox(height: 12),
                  _buildLensField(),
                  SizedBox(height: 24),
                  _buildXmpSection(),
                  SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: 1),
                        child: Icon(AIcons.info, size: 14, color: _muted),
                      ),
                      SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '将写入 EXIF Make、Model、LensModel 与曝光参数。原始信息会随原图一起备份。',
                          style: TextStyle(color: _muted, fontSize: 11, height: 1.6),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildActionBar(context),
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
              '相机信息',
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: _text, fontSize: 17, fontWeight: FontWeight.w600, letterSpacing: -0.17),
            ),
          ),
          SizedBox(
            width: 64,
            child: TextButton(
              onPressed: _clear,
              style: TextButton.styleFrom(
                foregroundColor: _muted,
                minimumSize: Size(44, 44),
                padding: EdgeInsets.symmetric(horizontal: 8),
                textStyle: TextStyle(fontSize: 15, fontWeight: FontWeight.w400),
              ),
              child: Text('清除'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistorySection() {
    final history = _history!;
    return Padding(
      padding: EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('历史记录', style: TextStyle(color: _text, fontSize: 14, fontWeight: FontWeight.w600)),
              Spacer(),
              Text('仅保留最后一次', style: TextStyle(color: _muted, fontSize: 12)),
            ],
          ),
          SizedBox(height: 12),
          InkWell(
            onTap: () => _fillHistory(history),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              constraints: BoxConstraints(minHeight: 68),
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: _surface,
                border: Border.all(color: _line),
                borderRadius: BorderRadius.circular(10),
                boxShadow: [BoxShadow(color: Color(0x0F18181B), blurRadius: 2, offset: Offset(0, 1))],
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: _accentSoft,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(AIcons.cameraAlbum, size: 18, color: _accent),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${history.brand} ${history.model}'.trim(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: _text, fontSize: 14, fontWeight: FontWeight.w500, height: 1.4),
                        ),
                        SizedBox(height: 2),
                        Text(
                          history.summary.isEmpty ? '已保存的相机信息' : history.summary,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: _muted, fontSize: 11, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 12),
                  Text('填入', style: TextStyle(color: _accent, fontSize: 12, fontWeight: FontWeight.w500)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBrandSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('手机品牌', style: TextStyle(color: _text, fontSize: 14, fontWeight: FontWeight.w600)),
            Spacer(),
            Text('必填', style: TextStyle(color: _muted, fontSize: 12)),
          ],
        ),
        SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = (constraints.maxWidth - 8 * 3) / 4;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final brand in cameraBrands)
                  _buildBrandChip(brand, width),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildBrandChip(String brand, double width) {
    final selected = _brand == brand;
    return GestureDetector(
      onTap: () => setState(() => _brand = brand),
      child: Container(
        width: width,
        height: 48,
        padding: EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? _accentSoft : _surface,
          border: Border.all(color: selected ? _accent : _line),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                brand,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? _accent : _text,
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
                  height: 1,
                ),
              ),
            ),
            if (selected) ...[
              SizedBox(width: 3),
              Icon(AIcons.checked, size: 13, color: _accent),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildModelField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('机型', style: TextStyle(color: _muted, fontSize: 12, height: 1.4)),
        SizedBox(height: 6),
        SizedBox(
          height: 50,
          child: TextField(
            controller: _modelController,
            style: TextStyle(color: _text, fontSize: 14),
            decoration: _inputDecoration(hint: '例如 OnePlus 13'),
          ),
        ),
      ],
    );
  }

  Widget _buildParamsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('拍摄参数', style: TextStyle(color: _text, fontSize: 14, fontWeight: FontWeight.w600)),
            Spacer(),
            Text('可选', style: TextStyle(color: _muted, fontSize: 12)),
          ],
        ),
        SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: _surface,
            border: Border.all(color: _line),
            borderRadius: BorderRadius.circular(10),
            boxShadow: [BoxShadow(color: Color(0x0F18181B), blurRadius: 2, offset: Offset(0, 1))],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(child: _buildParamCell('光圈', _apertureController, border: Border(right: BorderSide(color: _line), bottom: BorderSide(color: _line)))),
                  Expanded(child: _buildParamCell('快门', _shutterController, border: Border(bottom: BorderSide(color: _line)))),
                ],
              ),
              Row(
                children: [
                  Expanded(child: _buildParamCell('感光度', _isoController, border: Border(right: BorderSide(color: _line)))),
                  Expanded(child: _buildParamCell('焦距', _focalController)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildParamCell(String label, TextEditingController controller, {Border? border}) {
    return Container(
      height: 74,
      padding: EdgeInsets.fromLTRB(14, 10, 14, 11),
      decoration: BoxDecoration(border: border),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: _muted, fontSize: 11, height: 1.4)),
          SizedBox(height: 1),
          SizedBox(
            height: 44,
            child: TextField(
              controller: controller,
              style: TextStyle(color: _text, fontSize: 15, fontWeight: FontWeight.w500, letterSpacing: -0.15),
              decoration: InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLensField() {
    return Container(
      constraints: BoxConstraints(minHeight: 64),
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _surface,
        border: Border.all(color: _line),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [BoxShadow(color: Color(0x0F18181B), blurRadius: 2, offset: Offset(0, 1))],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('镜头', style: TextStyle(color: _text, fontSize: 14, height: 1.4)),
                SizedBox(height: 2),
                Text('主摄 · 24 mm 等效焦距', style: TextStyle(color: _muted, fontSize: 11, height: 1.4)),
              ],
            ),
          ),
          SizedBox(width: 12),
          SizedBox(
            width: 120,
            child: TextField(
              controller: _lensController,
              textAlign: TextAlign.right,
              style: TextStyle(color: _muted, fontSize: 12),
              decoration: InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildXmpSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('写入选项', style: TextStyle(color: _text, fontSize: 14, fontWeight: FontWeight.w600)),
        SizedBox(height: 12),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: _surface,
            border: Border.all(color: _line),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('同步更新 XMP 字段', style: TextStyle(color: _text, fontSize: 14, height: 1.4)),
                    SizedBox(height: 2),
                    Text('当前版本仅写 EXIF', style: TextStyle(color: _muted, fontSize: 11, height: 1.4)),
                  ],
                ),
              ),
              Switch(
                value: false,
                onChanged: null,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionBar(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + mathMax(34.0, bottom)),
      decoration: BoxDecoration(
        color: _bg.withValues(alpha: 0.96),
        border: Border(top: BorderSide(color: _line, width: 0.5)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '将应用到 ${widget.entryCount} 张照片',
            style: TextStyle(color: _muted, fontSize: 11, height: 1.4),
          ),
          SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: RedesignTheme.palette.action,
                foregroundColor: RedesignTheme.palette.onAction,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                textStyle: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              child: Text('保存相机信息'),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration({required String hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: _faint, fontSize: 14),
      filled: true,
      fillColor: _surface,
      isDense: true,
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: _line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: _accent, width: 1.2),
      ),
    );
  }

  static double mathMax(double a, double b) => a > b ? a : b;

  void _clear() {
    setState(() {
      _brand = 'Apple';
      _modelController.clear();
      _apertureController.clear();
      _shutterController.clear();
      _isoController.clear();
      _focalController.clear();
      _lensController.text = '后置三摄';
    });
  }

  void _fillHistory(CameraMetadata history) {
    setState(() {
      _brand = history.brand;
      _modelController.text = history.model;
      _lensController.text = history.lens;
      _apertureController.text = history.aperture;
      _shutterController.text = history.shutter;
      _isoController.text = history.iso;
      _focalController.text = history.focal;
    });
  }

  Future<void> _save() async {
    final metadata = CameraMetadata(
      brand: _brand,
      model: _modelController.text.trim(),
      lens: _lensController.text.trim(),
      aperture: _apertureController.text.trim(),
      shutter: _shutterController.text.trim(),
      iso: _isoController.text.trim(),
      focal: _focalController.text.trim(),
      writeXmp: false,
      savedAt: DateTime.now().millisecondsSinceEpoch,
    );
    await _historyStore.save(metadata);
    if (!mounted) return;
    Navigator.of(context).pop(metadata);
  }
}
