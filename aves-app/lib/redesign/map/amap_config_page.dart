// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables, prefer_const_declarations, unnecessary_brace_in_string_interps
import 'package:aves/redesign/map/amap_config.dart';
import 'package:aves/theme/icons.dart';
import 'package:material_ui/material_ui.dart';

class const AmapConfigPage({super.key, final AmapConfig? initialConfig}) extends StatefulWidget {
  @override
  State<AmapConfigPage> createState() => _AmapConfigPageState();
}

class _AmapConfigPageState extends State<AmapConfigPage> {
  static const _bg = Color(0xFFFAFAF9);
  static const _surface = Color(0xFFFFFFFF);
  static const _text = Color(0xFF18181B);
  static const _muted = Color(0xFF6B6B73);
  static const _faint = Color(0xFF97979F);
  static const _line = Color(0xFFE4E4E7);
  static const _lineStrong = Color(0xFFD4D4D8);
  static const _accent = Color(0xFF2563EB);
  static const _danger = Color(0xFFDC2626);

  late final TextEditingController _keyController;
  late final TextEditingController _jscodeController;
  bool _obscure = true;
  bool _keyInvalid = false;
  bool _jscodeInvalid = false;
  late bool _configured;

  @override
  void initState() {
    super.initState();
    final config = widget.initialConfig;
    _keyController = TextEditingController(text: config?.key ?? '');
    _jscodeController = TextEditingController(text: config?.jscode ?? '');
    _configured = config != null && (config.key.isNotEmpty || config.jscode.isNotEmpty);
  }

  @override
  void dispose() {
    _keyController.dispose();
    _jscodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.canPop(context);
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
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
                  Expanded(
                    child: Center(
                      child: Text(
                        '地图服务',
                        style: const TextStyle(
                          color: _muted,
                          fontSize: 11,
                          letterSpacing: 0.66,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  if (canPop)
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        foregroundColor: _accent,
                        minimumSize: const Size(44, 44),
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        textStyle: const TextStyle(fontSize: 14),
                      ),
                      child: const Text('取消'),
                    )
                  else
                    const SizedBox(width: 44),
                ],
              ),
            ),
            const SizedBox(height: 4),
            _buildMapPreview(context),
            const SizedBox(height: 20),
            Text(
              _configured ? '地图服务 · 已配置' : '首次使用 · 地图服务',
              style: const TextStyle(
                color: _muted,
                fontSize: 11,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.88,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _configured ? '更新地图配置' : '让照片回到地图上',
              style: const TextStyle(
                color: _text,
                fontSize: 28,
                fontWeight: FontWeight.w600,
                height: 1.24,
                letterSpacing: -0.56,
              ),
            ),
            const SizedBox(height: 9),
            SizedBox(
              width: 320,
              child: Text(
                _configured
                    ? '修改 Web Key 或安全密钥后，保存即可生效。'
                    : '配置高德地图后，可以批量补全照片的拍摄位置，也能在地图上调整取景点。',
                style: const TextStyle(color: _muted, fontSize: 14, height: 1.65),
              ),
            ),
            if (_configured) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(color: _accent, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    '当前已连接高德地图',
                    style: TextStyle(color: _accent, fontSize: 12, height: 1.5),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 20),
            _buildForm(context),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: Icon(AIcons.locked, size: 14, color: _muted),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Key 与安全密钥只保存在本机，不会上传。正式发布建议改用服务端代理，避免密钥暴露在前端。',
                    style: const TextStyle(color: _muted, fontSize: 11, height: 1.6),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _text,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                child: Text(_configured ? '保存配置' : '保存并连接'),
              ),
            ),
            if (_configured)
              TextButton(
                onPressed: _clear,
                style: TextButton.styleFrom(
                  foregroundColor: _danger,
                  minimumSize: const Size(44, 44),
                  textStyle: const TextStyle(fontSize: 12),
                ),
                child: const Text('清除当前配置'),
              ),
            const SizedBox(height: 10),
            const Text(
              '配置后可在「设置 → 地图服务」中修改',
              textAlign: TextAlign.center,
              style: TextStyle(color: _muted, fontSize: 11, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMapPreview(BuildContext context) {
    return Container(
      height: 132,
      decoration: BoxDecoration(
        color: const Color(0xFFF1F0EA),
        border: Border.all(color: _line),
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [BoxShadow(color: Color(0x0F18181B), blurRadius: 2, offset: Offset(0, 1))],
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;
          return Stack(
            children: [
              const Positioned.fill(child: CustomPaint(painter: _MapPreviewPainter())),
              Positioned(
                left: 10,
                top: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xE6FFFFFF),
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: const [BoxShadow(color: Color(0x0F18181B), blurRadius: 2, offset: Offset(0, 1))],
                  ),
                  child: const Text(
                    '高德地图 · JSAPI 2.0',
                    style: TextStyle(color: _muted, fontSize: 11, height: 1.5),
                  ),
                ),
              ),
              Positioned(
                left: w * 0.62 - 16,
                top: h * 0.5 - 16,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(color: Color(0x222563EB), shape: BoxShape.circle),
                ),
              ),
              Positioned(
                left: w * 0.62 - 30,
                top: h * 0.5 - 48,
                child: SizedBox(
                  width: 60,
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: _surface,
                          borderRadius: BorderRadius.circular(999),
                          boxShadow: const [BoxShadow(color: Color(0x2418181B), blurRadius: 8, offset: Offset(0, 2))],
                        ),
                        child: const Text(
                          '龙井村',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: _text, fontSize: 11, fontWeight: FontWeight.w500, height: 1.4),
                        ),
                      ),
                      const SizedBox(height: 7),
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: _accent,
                          shape: BoxShape.circle,
                          boxShadow: const [BoxShadow(color: _surface, spreadRadius: 3)],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        border: Border.all(color: _line),
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [BoxShadow(color: Color(0x0F18181B), blurRadius: 2, offset: Offset(0, 1))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFieldHead('Web Key', isRequired: true),
          const SizedBox(height: 7),
          SizedBox(
            height: 48,
            child: TextField(
              controller: _keyController,
              autocorrect: false,
              enableSuggestions: false,
              style: const TextStyle(fontSize: 13, letterSpacing: 0.13, fontFamily: 'monospace'),
              onChanged: (_) {
                if (_keyInvalid) setState(() => _keyInvalid = false);
              },
              decoration: _inputDecoration(
                hint: '粘贴 32 位 Web 端 Key',
                invalid: _keyInvalid,
              ),
            ),
          ),
          if (_keyInvalid) _buildError('请输入 32 位字母或数字的 Key'),
          const SizedBox(height: 7),
          const Text(
            '在高德开放平台创建「Web 端（JS API）」Key。 去获取',
            style: TextStyle(color: _muted, fontSize: 11, height: 1.55),
          ),
          const SizedBox(height: 16),
          Container(height: 1, color: _line),
          const SizedBox(height: 16),
          _buildFieldHead('安全密钥 jscode', isRequired: true),
          const SizedBox(height: 7),
          SizedBox(
            height: 48,
            child: TextField(
              controller: _jscodeController,
              obscureText: _obscure,
              autocorrect: false,
              enableSuggestions: false,
              style: const TextStyle(fontSize: 13, letterSpacing: 0.13, fontFamily: 'monospace'),
              onChanged: (_) {
                if (_jscodeInvalid) setState(() => _jscodeInvalid = false);
              },
              decoration: _inputDecoration(
                hint: '粘贴安全密钥',
                invalid: _jscodeInvalid,
                suffix: IconButton(
                  onPressed: () => setState(() => _obscure = !_obscure),
                  icon: Icon(_obscure ? AIcons.show : AIcons.hide, size: 19, color: _muted),
                ),
              ),
            ),
          ),
          if (_jscodeInvalid) _buildError('请输入 32 位安全密钥'),
          const SizedBox(height: 7),
          const Text(
            'JSAPI 2.0 需要安全密钥，与 Web Key 一起使用。',
            style: TextStyle(color: _muted, fontSize: 11, height: 1.55),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldHead(String label, {required bool isRequired}) {
    return Row(
      children: [
        Text(label, style: const TextStyle(color: _text, fontSize: 12, fontWeight: FontWeight.w500)),
        const Spacer(),
        Text(
          isRequired ? '必填' : '',
          style: const TextStyle(color: _muted, fontSize: 11, fontWeight: FontWeight.w400),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration({required String hint, required bool invalid, Widget? suffix}) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: invalid ? _danger : _lineStrong),
    );
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: _faint, fontSize: 13, fontFamily: null, letterSpacing: 0),
      filled: true,
      fillColor: _surface,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      suffixIcon: suffix,
      suffixIconConstraints: const BoxConstraints(minWidth: 50, minHeight: 44),
      enabledBorder: border,
      focusedBorder: border.copyWith(borderSide: BorderSide(color: invalid ? _danger : _accent, width: 1.2)),
      errorBorder: border,
      focusedErrorBorder: border,
    );
  }

  Widget _buildError(String message) {
    return Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Text(message, style: const TextStyle(color: _danger, fontSize: 11, height: 1.5)),
    );
  }

  static bool _isValid(String value) => RegExp(r'^[A-Za-z0-9]{32}$').hasMatch(value);

  Future<void> _save() async {
    final key = _keyController.text.trim();
    final jscode = _jscodeController.text.trim();
    setState(() {
      _keyInvalid = !_isValid(key);
      _jscodeInvalid = !_isValid(jscode);
    });
    if (_keyInvalid || _jscodeInvalid) return;

    final config = AmapConfig(key: key, jscode: jscode);
    await config.save();
    if (!mounted) return;
    Navigator.of(context).pop(config);
  }

  Future<void> _clear() async {
    await AmapConfig.clear();
    if (!mounted) return;
    setState(() {
      _configured = false;
      _keyController.clear();
      _jscodeController.clear();
      _keyInvalid = false;
      _jscodeInvalid = false;
    });
  }
}

class const _MapPreviewPainter() extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 350;
    final sy = size.height / 132;
    canvas.save();
    canvas.scale(sx, sy);
    final rect = const Rect.fromLTWH(0, 0, 350, 132);
    canvas.drawRect(rect, Paint()..color = const Color(0xFFF1F0EA));

    final park = Path()
      ..moveTo(-10, 94)
      ..cubicTo(50, 72, 86, 91, 128, 66)
      ..cubicTo(172, 40, 210, 46, 253, 25)
      ..cubicTo(283, 11, 313, 9, 360, 17)
      ..lineTo(360, 132)
      ..lineTo(-10, 132)
      ..close();
    canvas.drawPath(park, Paint()..color = const Color(0xFFDDE7DC));

    final water = Path()
      ..moveTo(-10, 108)
      ..cubicTo(48, 91, 82, 106, 120, 88)
      ..cubicTo(160, 69, 181, 77, 214, 63)
      ..cubicTo(248, 48, 286, 50, 360, 70)
      ..lineTo(360, 132)
      ..lineTo(-10, 132)
      ..close();
    canvas.drawPath(water, Paint()..color = const Color(0xFFD7E6EF));

    final grid = Paint()
      ..color = const Color(0xFFD8D5CD)
      ..strokeWidth = 1;
    for (final x in [18.0, 74.0, 132.0, 196.0, 256.0, 314.0]) {
      canvas.drawLine(Offset(x, 0), Offset(x, 132), grid);
    }
    for (final y in [26.0, 72.0, 112.0]) {
      canvas.drawLine(Offset(0, y), Offset(350, y), grid);
    }

    canvas.drawPath(
      Path()
        ..moveTo(-8, 48)
        ..cubicTo(46, 56, 92, 52, 146, 62)
        ..cubicTo(196, 72, 246, 64, 298, 54)
        ..cubicTo(320, 50, 338, 51, 354, 56),
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      Path()
        ..moveTo(38, 140)
        ..cubicTo(62, 92, 90, 64, 126, 40)
        ..cubicTo(156, 20, 174, 0, 188, -30),
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      Path()
        ..moveTo(84, 140)
        ..cubicTo(94, 106, 112, 82, 138, 64)
        ..cubicTo(164, 46, 196, 34, 232, 24),
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      Path()
        ..moveTo(-4, 118)
        ..cubicTo(46, 104, 88, 108, 128, 118)
        ..cubicTo(168, 128, 212, 126, 254, 114)
        ..cubicTo(286, 105, 316, 105, 354, 112),
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
    // marker ring
    canvas.drawCircle(const Offset(217, 66), 8, Paint()..color = const Color(0x222563EB));

    final block = Paint()..color = const Color(0xFFE7E4DC);
    for (final r in [
      const Rect.fromLTWH(20, 60, 38, 22),
      const Rect.fromLTWH(86, 66, 34, 20),
      const Rect.fromLTWH(154, 18, 36, 22),
      const Rect.fromLTWH(214, 28, 40, 24),
      const Rect.fromLTWH(270, 64, 36, 24),
      const Rect.fromLTWH(264, 112, 44, 22),
    ]) {
      canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(3)), block);
    }

    _label(canvas, '西湖', const Offset(28, 86), const Color(0xFF5F6E5B));
    _label(canvas, '北山街', const Offset(116, 30), const Color(0xFF6F6C64), angle: 0.42);
    _label(canvas, '龙井路', const Offset(90, 102), const Color(0xFF6F6C64), angle: -0.49);
    canvas.restore();
  }

  void _label(Canvas canvas, String text, Offset offset, Color color, {double angle = 0}) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: TextStyle(color: color, fontSize: 11, letterSpacing: 0.22)),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas.save();
    canvas.translate(offset.dx, offset.dy);
    canvas.rotate(angle);
    painter.paint(canvas, Offset.zero);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MapPreviewPainter oldDelegate) => false;
}
