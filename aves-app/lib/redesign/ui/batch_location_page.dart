// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables, prefer_const_declarations, unnecessary_brace_in_string_interps
import 'dart:async';
import 'dart:convert';

import 'package:aves/redesign/map/amap_config.dart';
import 'package:aves/redesign/theme/redesign_theme.dart';
import 'package:aves/theme/icons.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

class BatchLocationPage({
  super.key,
  required final AmapConfig config,
  required final int entryCount,
  final LatLng? initialLocation,
}) extends StatefulWidget {
  static const routeName = '/redesign/batch/location';

  @override
  State<BatchLocationPage> createState() => _BatchLocationPageState();
}

class _BatchLocationPageState extends State<BatchLocationPage> {
  static Color get _bg => RedesignTheme.palette.bg;
  static Color get _surface => RedesignTheme.palette.surface;
  static Color get _text => RedesignTheme.palette.text;
  static Color get _muted => RedesignTheme.palette.muted;
  static Color get _line => RedesignTheme.palette.line;
  static Color get _accent => RedesignTheme.palette.accent;
  static Color get _accentSoft => RedesignTheme.palette.accentSoft;

  late final WebViewController _controller;
  late LatLng _selected;
  final _searchController = TextEditingController();
  bool _precise = true;

  static _recent = <(String, String, LatLng)>[
    ('上海 · 武康路', '徐汇区 · 武康路 210 号', LatLng(31.2078, 121.4383)),
    ('三亚 · 海棠湾', '海棠区 · 海棠北路', LatLng(18.3094, 109.7341)),
    ('杭州 · 良渚文化村', '余杭区 · 玉鸟路', LatLng(30.3821, 120.0459)),
  ];

  @override
  void initState() {
    super.initState();
    _selected = widget.initialLocation ?? LatLng(30.2215, 120.1042);
    _controller = WebViewController();
    unawaited(_controller.setJavaScriptMode(JavaScriptMode.unrestricted));
    unawaited(_controller.setBackgroundColor(Color(0xFFF1F0EA)));
    unawaited(_controller.addJavaScriptChannel('AvesLocation', onMessageReceived: _onMessage));
    unawaited(_controller.loadHtmlString(_buildHtml(), baseUrl: 'https://localhost/'));
  }

  @override
  void dispose() {
    _searchController.dispose();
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
                  _buildSearchRow(),
                  SizedBox(height: 16),
                  _buildMapCard(),
                  SizedBox(height: 12),
                  _buildPlaceCard(),
                  _buildSectionHead('最近使用', '3 个地点'),
                  _buildRecent(context),
                  _buildSectionHead('写入选项', ''),
                  _buildWriteOptions(),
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
                          '位置会写入 EXIF GPS 与 IPTC Location，地图与相簿会同步更新。',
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
              '拍摄位置',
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

  Widget _buildSearchRow() {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 50,
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: _search,
              style: TextStyle(color: _text, fontSize: 14),
              decoration: InputDecoration(
                hintText: '搜索地点或输入经纬度',
                hintStyle: TextStyle(color: Color(0xFF97979F), fontSize: 14),
                prefixIcon: Icon(AIcons.search, size: 19, color: _muted),
                filled: true,
                fillColor: _surface,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 14),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Color(0xFFD4D4D8)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: _accent, width: 1.2),
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: 8),
        GestureDetector(
          onTap: _locate,
          child: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: _surface,
              border: Border.all(color: Color(0xFFD4D4D8)),
              borderRadius: BorderRadius.circular(10),
              boxShadow: [BoxShadow(color: Color(0x0F18181B), blurRadius: 2, offset: Offset(0, 1))],
            ),
            child: Icon(AIcons.location, size: 21, color: _text),
          ),
        ),
      ],
    );
  }

  Widget _buildMapCard() {
    return SizedBox(
      height: 252,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Stack(
          children: [
            Positioned.fill(child: WebViewWidget(controller: _controller)),
            Positioned(
              right: 10,
              bottom: 10,
              child: Column(
                children: [
                  _mapControl(AIcons.zoomIn, _zoomIn),
                  Container(height: 1, width: 44, color: _line),
                  _mapControl(AIcons.zoomOut, _zoomOut),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mapControl(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        color: _surface,
        child: Icon(icon, size: 18, color: _text),
      ),
    );
  }

  Widget _buildPlaceCard() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
            children: [
              Text('地图选点', style: TextStyle(color: _text, fontSize: 16, fontWeight: FontWeight.w600, height: 1.4)),
              SizedBox(width: 8),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                decoration: BoxDecoration(border: Border.all(color: _line), borderRadius: BorderRadius.circular(999)),
                child: Text('地图', style: TextStyle(color: _muted, fontSize: 11, height: 1.6)),
              ),
            ],
          ),
          SizedBox(height: 3),
          Text('在地图上轻点，或搜索地点', style: TextStyle(color: _muted, fontSize: 12, height: 1.5)),
          SizedBox(height: 8),
          Text(
            '${_selected.latitude.toStringAsFixed(4)}° ${_selected.latitude >= 0 ? 'N' : 'S'}, ${_selected.longitude.toStringAsFixed(4)}° ${_selected.longitude >= 0 ? 'E' : 'W'} · 高精度',
            style: TextStyle(color: _muted, fontSize: 11, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHead(String title, String meta) {
    return Padding(
      padding: EdgeInsets.only(top: 24, bottom: 12),
      child: Row(
        children: [
          Text(title, style: TextStyle(color: _text, fontSize: 14, fontWeight: FontWeight.w600)),
          Spacer(),
          if (meta.isNotEmpty) Text(meta, style: TextStyle(color: _muted, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildRecent(BuildContext context) {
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
          for (var i = 0; i < _recent.length; i++) ...[
            if (i > 0) Padding(padding: EdgeInsets.only(left: 48), child: Divider(height: 0.5, color: _line)),
            InkWell(
              onTap: () => _useRecent(_recent[i].$3),
              child: SizedBox(
                height: 58,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 32,
                        height: 32,
                        child: Icon(AIcons.place, size: 18, color: _muted),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_recent[i].$1, style: TextStyle(color: _text, fontSize: 14, height: 1.4)),
                            SizedBox(height: 2),
                            Text(_recent[i].$2, style: TextStyle(color: _muted, fontSize: 11, height: 1.4)),
                          ],
                        ),
                      ),
                      Text('使用', style: TextStyle(color: _accent, fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildWriteOptions() {
    return Container(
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
                Text('写入精确坐标', style: TextStyle(color: _text, fontSize: 14, height: 1.4)),
                SizedBox(height: 2),
                Text('关闭后只写入城市与街道名称', style: TextStyle(color: _muted, fontSize: 11, height: 1.45)),
              ],
            ),
          ),
          Switch(value: _precise, onChanged: (value) => setState(() => _precise = value)),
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
              onPressed: () => Navigator.pop(context, _selected),
              style: ElevatedButton.styleFrom(
                backgroundColor: RedesignTheme.palette.action,
                foregroundColor: RedesignTheme.palette.onAction,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                textStyle: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              child: Text('保存位置'),
            ),
          ),
        ],
      ),
    );
  }

  void _onMessage(JavaScriptMessage message) {
    try {
      final data = jsonDecode(message.message) as Map<String, dynamic>;
      final lat = (data['lat'] as num?)?.toDouble();
      final lng = (data['lng'] as num?)?.toDouble();
      if (lat == null || lng == null || !mounted) return;
      setState(() => _selected = LatLng(lat, lng));
    } catch (_) {
      // ignore malformed messages
    }
  }

  void _search(String query) {
    unawaited(_controller.runJavaScript('window.avesSearch(${jsonEncode(query)});'));
  }

  void _locate() {
    unawaited(_controller.runJavaScript('window.avesLocate && window.avesLocate();'));
  }

  void _zoomIn() => unawaited(_controller.runJavaScript('window.avesMap && window.avesMap.zoomIn();'));

  void _zoomOut() => unawaited(_controller.runJavaScript('window.avesMap && window.avesMap.zoomOut();'));

  void _useRecent(LatLng location) {
    setState(() => _selected = location);
    unawaited(_controller.runJavaScript('window.avesSetLocation && window.avesSetLocation(${location.latitude}, ${location.longitude});'));
  }

  String _buildHtml() {
    final key = Uri.encodeQueryComponent(widget.config.key.trim());
    final jscode = jsonEncode(widget.config.jscode.trim());
    final lat = _selected.latitude;
    final lng = _selected.longitude;

    return '''
<!doctype html>
<html lang="zh-CN">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no">
  <style>
    html, body { height: 100%; margin: 0; background: #f1f0ea; font-family: -apple-system, "PingFang SC", "Microsoft YaHei", sans-serif; }
    #map { position: absolute; inset: 0; }
    #error { display: none; position: absolute; inset: 0; z-index: 3; padding: 16px; background: #fafaf9; color: #dc2626; font-size: 12px; line-height: 1.6; }
  </style>
  <script>window._AMapSecurityConfig = { securityJsCode: $jscode };</script>
  <script src="https://webapi.amap.com/maps?v=2.0&key=$key&plugin=AMap.Geocoder,AMap.PlaceSearch,AMap.Geolocation"></script>
</head>
<body>
  <div id="map"></div>
  <div id="error"></div>
  <script>
    (function () {
      function fail(message) {
        var el = document.getElementById('error');
        el.style.display = 'block';
        el.textContent = message;
      }
      if (!window.AMap) {
        fail('高德地图加载失败，请检查 Web Key、jscode 和域名白名单。');
        return;
      }
      var map = new AMap.Map('map', { zoom: 16, center: [$lng, $lat], viewMode: '2D' });
      window.avesMap = map;
      var marker = new AMap.Marker({
        position: [$lng, $lat],
        draggable: true,
        content: '<div style="width:14px;height:14px;border-radius:50%;background:#2563eb;border:3px solid #fff;box-shadow:0 1px 4px rgba(0,0,0,.25)"></div>'
      });
      map.add(marker);
      function post(lat, lng) {
        if (window.AvesLocation) {
          AvesLocation.postMessage(JSON.stringify({ lat: lat, lng: lng }));
        }
      }
      map.on('click', function (e) {
        marker.setPosition(e.lnglat);
        post(e.lnglat.lat, e.lnglat.lng);
      });
      window.avesSetLocation = function (lat, lng) {
        marker.setPosition([lng, lat]);
        map.setCenter([lng, lat]);
        post(lat, lng);
      };
      window.avesSearch = function (query) {
        if (!query) return;
        var geocoder = new AMap.Geocoder();
        geocoder.getLocation(query, function (status, result) {
          if (status === 'complete' && result.geocodes && result.geocodes.length) {
            var location = result.geocodes[0].location;
            window.avesSetLocation(location.lat, location.lng);
            map.setZoom(16);
          }
        });
      };
      window.avesLocate = function () {
        if (!navigator.geolocation) return;
        navigator.geolocation.getCurrentPosition(function (position) {
          window.avesSetLocation(position.coords.latitude, position.coords.longitude);
          map.setZoom(17);
        });
      };
    })();
  </script>
</body>
</html>
''';
  }
}
