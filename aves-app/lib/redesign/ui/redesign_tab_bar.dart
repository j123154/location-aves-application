// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables, prefer_const_declarations, unnecessary_brace_in_string_interps
import 'package:aves/redesign/theme/redesign_theme.dart';
import 'package:aves/theme/icons.dart';
import 'package:material_ui/material_ui.dart';

enum RedesignTab { photos, albums, settings }

class const RedesignTabBar({
  super.key,
  required final RedesignTab active,
  required final ValueChanged<RedesignTab> onSelected,
}) extends StatelessWidget {
  static Color get _bg => RedesignTheme.palette.bg;
  static Color get _muted => RedesignTheme.palette.muted;
  static Color get _line => RedesignTheme.palette.line;
  static Color get _accent => RedesignTheme.palette.accent;

  @override
  Widget build(BuildContext context) {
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
          _item(RedesignTab.photos, AIcons.image, '媒体集'),
          _item(RedesignTab.albums, AIcons.album, '相簿'),
          _item(RedesignTab.settings, AIcons.settings, '设置'),
        ],
      ),
    );
  }

  Widget _item(RedesignTab tab, IconData icon, String label) {
    final selected = active == tab;
    final color = selected ? _accent : _muted;
    return Expanded(
      child: InkWell(
        onTap: () => onSelected(tab),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 23, color: color),
            SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: color, fontSize: 11, height: 1.2, letterSpacing: 0.11),
            ),
          ],
        ),
      ),
    );
  }
}
