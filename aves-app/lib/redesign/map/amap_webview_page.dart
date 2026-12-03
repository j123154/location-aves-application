// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables, prefer_const_declarations, unnecessary_brace_in_string_interps
import 'dart:async';
import 'dart:convert';

import 'package:aves/redesign/map/amap_config.dart';
import 'package:aves/theme/icons.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

class const AmapWebViewPage({
  super.key,
  required final AmapConfig config,
  final LatLng? initialLocation,
}) extends StatefulWidget {
  @override
  State<AmapWebViewPage> createState() => _AmapWebViewPageState();
}

class _AmapWebViewPageState extends State<AmapWebViewPage> {
  late final WebViewController _controller;
  late LatLng _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialLocation ?? const LatLng(30.2741, 120.1551);
    _controller = WebViewController();
    unawaited(_controller.setJavaScriptMode(JavaScriptMode.unrestricted));
    unawaited(_controller.setBackgroundColor(const Color(0xFFFAFAF9)));
    unawaited(
      _controller.addJavaScriptChannel(
        'AvesAmap',
        onMessageReceived: _onMessage,
      ),
    );
    unawaited(
      _controller.loadHtmlString(
        _buildHtml(),
        baseUrl: 'https://localhost/',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAF9),
      body: Stack(
        children: [
          Positioned.fill(child: WebViewWidget(controller: _controller)),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: SafeArea(
              bottom: false,
              child: Container(
                height: 56,
                color: const Color(0xE6FAFAF9),
                child: Row(
                  children: [
                    SizedBox(
                      width: 64,
                      child: IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(AIcons.previous, color: Color(0xFF18181B)),
                        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                      ),
                    ),
                    const Expanded(
                      child: Text(
                        '拍摄位置',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF18181B),
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.17,
                        ),
                      ),
                    ),
                    const SizedBox(width: 64),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                decoration: const BoxDecoration(
                  color: Color(0xF7FAFAF9),
                  border: Border(top: BorderSide(color: Color(0xFFE4E4E7), width: 0.5)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        const Icon(AIcons.location, size: 18, color: Color(0xFF2563EB)),
                        const SizedBox(width: 8),
                        const Text(
                          '在地图上点选位置',
                          style: TextStyle(color: Color(0xFF18181B), fontSize: 14, fontWeight: FontWeight.w500),
                        ),
                        const Spacer(),
                        Text(
                          '${_selected.latitude.toStringAsFixed(5)}, ${_selected.longitude.toStringAsFixed(5)}',
                          style: const TextStyle(color: Color(0xFF6B6B73), fontSize: 11),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context, _selected),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF18181B),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                        ),
                        child: const Text('应用此位置'),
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

  void _onMessage(JavaScriptMessage message) {
    try {
      final data = jsonDecode(message.message) as Map<String, dynamic>;
      final lat = (data['lat'] as num?)?.toDouble();
      final lng = (data['lng'] as num?)?.toDouble();
      if (lat == null || lng == null || !mounted) return;
      if (data['type'] == 'move') {
        setState(() => _selected = LatLng(lat, lng));
      } else {
        Navigator.of(context).pop(LatLng(lat, lng));
      }
    } catch (_) {
      // ignore malformed messages from the web page
    }
  }

  String _buildHtml() {
    final center = widget.initialLocation ?? const LatLng(30.2741, 120.1551);
    final key = Uri.encodeQueryComponent(widget.config.key.trim());
    final jscode = jsonEncode(widget.config.jscode.trim());
    final lat = center.latitude.toStringAsFixed(6);
    final lng = center.longitude.toStringAsFixed(6);

    return '''
<!doctype html>
<html lang="zh-CN">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no">
  <style>
    html, body { height: 100%; margin: 0; background: #f1f0ea; font-family: -apple-system, "PingFang SC", "Microsoft YaHei", sans-serif; }
    #map { position: absolute; inset: 0; }
    #hint { position: absolute; left: 16px; right: 16px; top: 16px; z-index: 2; padding: 10px 14px; border-radius: 12px; background: rgba(255,255,255,.92); box-shadow: 0 8px 24px rgba(24,24,27,.08); font-size: 13px; color: #18181b; }
    #apply { position: absolute; left: 16px; right: 16px; bottom: max(16px, env(safe-area-inset-bottom)); z-index: 2; height: 50px; border: 0; border-radius: 14px; background: #18181b; color: #fff; font-size: 15px; font-weight: 600; }
    #error { display: none; position: absolute; inset: 0; z-index: 3; padding: 24px; background: #fafaf9; color: #dc2626; font-size: 14px; line-height: 1.6; }
    #hint, #apply { display: none; }
  </style>
  <script>
    window._AMapSecurityConfig = { securityJsCode: $jscode };
  </script>
  <script src="https://webapi.amap.com/maps?v=2.0&key=$key&plugin=AMap.Geocoder,AMap.Geolocation"></script>
</head>
<body>
  <div id="map"></div>
  <div id="hint">拖动地图，点一下定位，再应用此位置</div>
  <button id="apply">应用此位置</button>
  <div id="error"></div>
  <script>
    (function () {
      function fail(message) {
        var el = document.getElementById('error');
        el.style.display = 'block';
        el.textContent = message;
      }
      if (!window.AMap) {
        fail('高德地图加载失败。请检查 Web Key、jscode 和域名白名单。');
        return;
      }
      var map = new AMap.Map('map', {
        zoom: 16,
        center: [$lng, $lat],
        viewMode: '2D'
      });
      var marker = new AMap.Marker({
        position: [$lng, $lat],
        draggable: true
      });
      map.add(marker);
      map.on('click', function (e) {
        marker.setPosition(e.lnglat);
        if (window.AvesAmap) {
          AvesAmap.postMessage(JSON.stringify({
            type: 'move',
            lat: e.lnglat.lat,
            lng: e.lnglat.lng
          }));
        }
      });
      document.getElementById('apply').onclick = function () {
        var position = marker.getPosition();
        var body = { lat: position.lat, lng: position.lng };
        var finish = function (address) {
          if (address) body.address = address;
          if (window.AvesAmap) {
            AvesAmap.postMessage(JSON.stringify(body));
          } else {
            fail('原生桥接未就绪。');
          }
        };
        try {
          var geocoder = new AMap.Geocoder();
          geocoder.getAddress(position, function (status, result) {
            finish(status === 'complete' && result.regeocode ? result.regeocode.formattedAddress : '');
          });
        } catch (e) {
          finish('');
        }
      };
    })();
  </script>
</body>
</html>
''';
  }
}
