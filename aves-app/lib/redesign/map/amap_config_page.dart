import 'package:aves/redesign/map/amap_config.dart';
import 'package:aves/theme/icons.dart';
import 'package:material_ui/material_ui.dart';

class const AmapConfigPage({super.key, final AmapConfig? initialConfig}) extends StatefulWidget {
  @override
  State<AmapConfigPage> createState() => _AmapConfigPageState();
}

class _AmapConfigPageState extends State<AmapConfigPage> {
  late final TextEditingController _keyController;
  late final TextEditingController _jscodeController;
  bool _obscureJscode = true;

  @override
  void initState() {
    super.initState();
    _keyController = TextEditingController(text: widget.initialConfig?.key ?? '');
    _jscodeController = TextEditingController(text: widget.initialConfig?.jscode ?? '');
  }

  @override
  void dispose() {
    _keyController.dispose();
    _jscodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAF9),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAFAF9),
        surfaceTintColor: Colors.transparent,
        title: const Text('地图服务'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            '高德 Web 端',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w600, letterSpacing: -0.6),
          ),
          const SizedBox(height: 8),
          const Text(
            '批量修改位置需要高德 Web 端 Key 和安全密钥 jscode。Key 需在高德开放平台配置当前 WebView 域名。',
            style: TextStyle(fontSize: 13, height: 1.5, color: Color(0xFF6B6B73)),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _keyController,
            autocorrect: false,
            enableSuggestions: false,
            decoration: const InputDecoration(
              labelText: 'Web 端 Key',
              hintText: '32 位 Key',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _jscodeController,
            obscureText: _obscureJscode,
            autocorrect: false,
            enableSuggestions: false,
            decoration: InputDecoration(
              labelText: '安全密钥 jscode',
              hintText: '32 位 jscode',
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                onPressed: () => setState(() => _obscureJscode = !_obscureJscode),
                icon: Icon(_obscureJscode ? AIcons.show : AIcons.hide),
              ),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _save,
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    final config = AmapConfig(
      key: _keyController.text.trim(),
      jscode: _jscodeController.text.trim(),
    );
    if (!config.isComplete) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Key 和 jscode 都必须是 32 位')),
      );
      return;
    }
    await config.save();
    if (!mounted) return;
    Navigator.of(context).pop(config);
  }
}
