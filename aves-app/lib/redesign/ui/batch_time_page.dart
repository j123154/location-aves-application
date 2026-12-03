// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables, prefer_const_declarations, unnecessary_brace_in_string_interps
import 'package:aves/model/entry/entry.dart';
import 'package:aves/model/metadata/date_modifier.dart';
import 'package:aves/theme/icons.dart';
import 'package:material_ui/material_ui.dart';

class const BatchTimePage({
  super.key,
  required final AvesEntry entry,
  required final int entryCount,
}) extends StatefulWidget {
  static const routeName = '/redesign/batch/time';

  @override
  State<BatchTimePage> createState() => _BatchTimePageState();
}

class _BatchTimePageState extends State<BatchTimePage> {
  static const _bg = Color(0xFFFAFAF9);
  static const _surface = Color(0xFFFFFFFF);
  static const _surface2 = Color(0xFFF4F4F2);
  static const _text = Color(0xFF18181B);
  static const _muted = Color(0xFF6B6B73);
  static const _line = Color(0xFFE4E4E7);

  late DateTime _date;
  _TimeMode _mode = _TimeMode.unified;
  int _shiftSeconds = 0;

  late final FixedExtentScrollController _yearController;
  late final FixedExtentScrollController _monthController;
  late final FixedExtentScrollController _dayController;
  late final FixedExtentScrollController _hourController;
  late final FixedExtentScrollController _minuteController;

  int get _year => _date.year;
  int get _month => _date.month;
  int get _day => _date.day;
  int get _hour => _date.hour;
  int get _minute => _date.minute;

  @override
  void initState() {
    super.initState();
    _date = widget.entry.bestDate ?? DateTime.now();
    _yearController = FixedExtentScrollController(initialItem: _year - 1970);
    _monthController = FixedExtentScrollController(initialItem: _month - 1);
    _dayController = FixedExtentScrollController(initialItem: _day - 1);
    _hourController = FixedExtentScrollController(initialItem: _hour);
    _minuteController = FixedExtentScrollController(initialItem: _minute);
  }

  @override
  void dispose() {
    _yearController.dispose();
    _monthController.dispose();
    _dayController.dispose();
    _hourController.dispose();
    _minuteController.dispose();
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
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                children: [
                  _buildModeSwitch(),
                  const SizedBox(height: 16),
                  if (_mode == _TimeMode.unified) _buildUnifiedPicker() else _buildShiftCard(),
                  _buildReference(),
                  _buildSectionHead('时区', '自动读取'),
                  _buildTimezone(),
                  _buildSectionHead('写入选项', ''),
                  _buildWriteOptions(),
                  const SizedBox(height: 16),
                  const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: 1),
                        child: Icon(AIcons.info, size: 14, color: _muted),
                      ),
                      SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '时间将写入 EXIF DateTimeOriginal，并同步更新 IPTC 创建时间。',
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
              icon: const Icon(AIcons.previous),
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            ),
          ),
          const Expanded(
            child: Text(
              '拍摄时间',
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
                minimumSize: const Size(44, 44),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w400),
              ),
              child: const Text('清除'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeSwitch() {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: _surface2, borderRadius: BorderRadius.circular(10)),
      child: Row(
        children: [
          _buildModeButton('统一时间', _TimeMode.unified),
          _buildModeButton('按差值平移', _TimeMode.shift),
        ],
      ),
    );
  }

  Widget _buildModeButton(String label, _TimeMode mode) {
    final active = _mode == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _mode = mode),
        child: Container(
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? _surface : Colors.transparent,
            borderRadius: BorderRadius.circular(7),
            boxShadow: active ? const [BoxShadow(color: Color(0x0F18181B), blurRadius: 2, offset: Offset(0, 1))] : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              color: active ? _text : _muted,
              fontSize: 14,
              fontWeight: active ? FontWeight.w500 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUnifiedPicker() {
    final days = _daysInMonth(_year, _month);
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.only(top: 16),
          padding: const EdgeInsets.fromLTRB(6, 12, 6, 4),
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
                  _label('年', flex: 135),
                  _label('月', flex: 80),
                  _label('日', flex: 80),
                  _label('时', flex: 90),
                  _label('分', flex: 90),
                ],
              ),
              const SizedBox(height: 2),
              SizedBox(
                height: 170,
                child: Stack(
                  children: [
                    Positioned(
                      left: 4,
                      right: 4,
                      top: 68,
                      height: 34,
                      child: const DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border(
                            top: BorderSide(color: _line),
                            bottom: BorderSide(color: _line),
                          ),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        _wheel(
                          flex: 135,
                          values: [for (var y = 1970; y <= 2100; y++) y],
                          selected: _year - 1970,
                          controller: _yearController,
                          onChanged: (index) {
                            final year = 1970 + index;
                            _setDate(year: year);
                            final maxDay = _daysInMonth(year, _month);
                            if (_day > maxDay) {
                              _dayController.jumpToItem(maxDay - 1);
                            }
                          },
                        ),
                        _wheel(
                          flex: 80,
                          values: [for (var m = 1; m <= 12; m++) m],
                          selected: _month - 1,
                          controller: _monthController,
                          onChanged: (index) {
                            final month = index + 1;
                            _setDate(month: month);
                            final maxDay = _daysInMonth(_year, month);
                            if (_day > maxDay) {
                              _dayController.jumpToItem(maxDay - 1);
                            }
                          },
                        ),
                        _wheel(
                          flex: 80,
                          values: [for (var d = 1; d <= days; d++) d],
                          selected: _day - 1,
                          controller: _dayController,
                          onChanged: (index) => _setDate(day: index + 1),
                        ),
                        _wheel(
                          flex: 90,
                          values: [for (var h = 0; h < 24; h++) h],
                          selected: _hour,
                          controller: _hourController,
                          onChanged: (index) => _setDate(hour: index),
                        ),
                        _wheel(
                          flex: 90,
                          values: [for (var m = 0; m < 60; m++) m],
                          selected: _minute,
                          controller: _minuteController,
                          onChanged: (index) => _setDate(minute: index),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 6, left: 4, right: 4),
                padding: const EdgeInsets.only(top: 12),
                decoration: const BoxDecoration(border: Border(top: BorderSide(color: _line))),
                child: Text(
                  '${widget.entryCount} 张照片将使用同一拍摄时间',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: _muted, fontSize: 11, height: 1.5),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _label(String text, {required int flex}) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(color: _muted, fontSize: 11, height: 1.4),
      ),
    );
  }

  Widget _wheel({
    required int flex,
    required List<int> values,
    required int selected,
    required FixedExtentScrollController controller,
    required ValueChanged<int> onChanged,
  }) {
    return Expanded(
      flex: flex,
      child: ListWheelScrollView.useDelegate(
        controller: controller,
        itemExtent: 34,
        diameterRatio: 1.9,
        perspective: 0.003,
        physics: const FixedExtentScrollPhysics(),
        onSelectedItemChanged: onChanged,
        childDelegate: ListWheelChildBuilderDelegate(
          childCount: values.length,
          builder: (context, index) {
            final active = index == selected;
            return Center(
              child: Text(
                values[index].toString().padLeft(values[index] < 10 ? 2 : 1, '0'),
                style: TextStyle(
                  color: active ? _text : _muted,
                  fontSize: active ? 20 : 14,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                  height: 1,
                  letterSpacing: active ? -0.2 : 0,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildShiftCard() {
    final abs = _shiftSeconds.abs();
    final days = abs ~/ 86400;
    final hours = (abs % 86400) ~/ 3600;
    final minutes = (abs % 3600) ~/ 60;
    final sign = _shiftSeconds < 0 ? '-' : '+';
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      decoration: BoxDecoration(
        color: _surface,
        border: Border.all(color: _line),
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [BoxShadow(color: Color(0x0F18181B), blurRadius: 2, offset: Offset(0, 1))],
      ),
      child: Column(
        children: [
          RichText(
            text: TextSpan(
              style: const TextStyle(color: _text, height: 1),
              children: [
                TextSpan(text: sign, style: const TextStyle(color: _muted, fontSize: 20, fontWeight: FontWeight.w500)),
                TextSpan(text: ' $days ', style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w600, letterSpacing: -0.8)),
                const TextSpan(text: '天 ', style: TextStyle(color: _muted, fontSize: 13)),
                TextSpan(
                  text: '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}',
                  style: const TextStyle(color: _muted, fontSize: 20, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            '在每张照片的原始时间上平移\n照片之间的间隔保持不变',
            textAlign: TextAlign.center,
            style: TextStyle(color: _muted, fontSize: 12, height: 1.6),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _stepButton('- 1 天', () => setState(() => _shiftSeconds -= 86400)),
              const SizedBox(width: 8),
              _stepButton('+ 1 小时', () => setState(() => _shiftSeconds += 3600)),
              const SizedBox(width: 8),
              _stepButton('+ 1 天', () => setState(() => _shiftSeconds += 86400)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stepButton(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44, minWidth: 58),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: _surface,
          border: Border.all(color: _line),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(label, style: const TextStyle(color: _text, fontSize: 12)),
      ),
    );
  }

  Widget _buildReference() {
    final date = widget.entry.bestDate;
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _surface,
        border: Border.all(color: _line),
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [BoxShadow(color: Color(0x0F18181B), blurRadius: 2, offset: Offset(0, 1))],
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(color: const Color(0xFFEEF4FF), borderRadius: BorderRadius.circular(8)),
            child: const Icon(AIcons.date, size: 20, color: Color(0xFF2563EB)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('参考第一张照片', style: TextStyle(color: _text, fontSize: 12, height: 1.4)),
                const SizedBox(height: 2),
                Text(
                  date == null ? '无时间' : _formatDateTime(date),
                  style: const TextStyle(color: _muted, fontSize: 12, height: 1.4),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: date == null ? null : () => _useReference(date),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF2563EB),
              minimumSize: const Size(44, 44),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              textStyle: const TextStyle(fontSize: 12),
            ),
            child: const Text('使用'),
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

  Widget _buildTimezone() {
    final offset = DateTime.now().timeZoneOffset;
    final sign = offset.isNegative ? '-' : '+';
    final hours = offset.inHours.abs();
    final minutes = offset.inMinutes.abs() % 60;
    final zone = '${sign}${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: _surface,
        border: Border.all(color: _line),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('照片所在时区', style: TextStyle(color: _text, fontSize: 14, height: 1.4)),
                SizedBox(height: 2),
                Text('跨时区旅行时保持当地时间', style: TextStyle(color: _muted, fontSize: 11, height: 1.45)),
              ],
            ),
          ),
          Text('UTC$zone', style: const TextStyle(color: _muted, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildWriteOptions() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _surface,
        border: Border.all(color: _line),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('保留原始时间', style: TextStyle(color: _text, fontSize: 14, height: 1.4)),
                SizedBox(height: 2),
                Text('另存到「修改时间」字段，便于回退', style: TextStyle(color: _muted, fontSize: 11, height: 1.45)),
              ],
            ),
          ),
          Switch(value: false, onChanged: null),
        ],
      ),
    );
  }

  Widget _buildActionBar(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + (bottom > 34 ? bottom : 34)),
      decoration: BoxDecoration(
        color: _bg.withValues(alpha: 0.96),
        border: const Border(top: BorderSide(color: _line, width: 0.5)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('将应用到所选照片', style: TextStyle(color: _muted, fontSize: 11, height: 1.4)),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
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
              child: const Text('保存时间'),
            ),
          ),
        ],
      ),
    );
  }

  void _setDate({int? year, int? month, int? day, int? hour, int? minute}) {
    setState(() {
      _date = DateTime(
        year ?? _date.year,
        month ?? _date.month,
        day ?? _date.day,
        hour ?? _date.hour,
        minute ?? _date.minute,
      );
    });
  }

  void _useReference(DateTime date) {
    setState(() => _date = date);
    _yearController.jumpToItem(date.year - 1970);
    _monthController.jumpToItem(date.month - 1);
    _dayController.jumpToItem(date.day - 1);
    _hourController.jumpToItem(date.hour);
    _minuteController.jumpToItem(date.minute);
  }

  void _clear() {
    final date = widget.entry.bestDate ?? DateTime.now();
    _useReference(date);
    setState(() => _shiftSeconds = 0);
  }

  void _save() {
    final modifier = _mode == _TimeMode.unified
        ? DateModifier.setCustom(
            fields: const {},
            date: _date,
            timeZoneOffsetMinutes: _date.timeZoneOffset.inMinutes,
          )
        : DateModifier.shift(DateModifier.writableFields.toSet(), _shiftSeconds);
    Navigator.of(context).pop(modifier);
  }

  static int _daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

  static String _formatDateTime(DateTime date) =>
      '${date.year} 年 ${date.month} 月 ${date.day} 日 · ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
}

enum _TimeMode { unified, shift }
