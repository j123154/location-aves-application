// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables, prefer_const_declarations, unnecessary_brace_in_string_interps
import 'dart:async';

import 'package:aves/model/source/collection_source.dart';
import 'package:aves/redesign/theme/redesign_theme.dart';
import 'package:aves/redesign/ui/redesign_albums_page.dart';
import 'package:aves/redesign/ui/redesign_home_page.dart';
import 'package:aves/redesign/ui/redesign_settings_page.dart';
import 'package:aves/redesign/ui/redesign_tab_bar.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Keeps the tab bar outside the three pages, so switching tabs does not
/// animate or rebuild the bar itself.
class const RedesignShell({
  super.key,
  required final CollectionSource source,
}) extends StatefulWidget {
  static const routeName = '/redesign';

  @override
  State<RedesignShell> createState() => _RedesignShellState();
}

class _RedesignShellState extends State<RedesignShell> {
  int _index = 0;
  bool _hideTabBar = false;
  final Set<int> _visited = {0};

  @override
  void initState() {
    super.initState();
    RedesignTheme.mode.addListener(_onThemeChanged);
    unawaited(RedesignTheme.load());
  }

  @override
  void dispose() {
    RedesignTheme.mode.removeListener(_onThemeChanged);
    super.dispose();
  }

  void _onThemeChanged() {
    if (mounted) setState(() {});
  }

  Widget _page(int index) {
    if (!_visited.contains(index)) return SizedBox.shrink();
    return switch (index) {
      0 => RedesignHomePage(
          source: widget.source,
          embedded: true,
          onSelectionModeChanged: (selecting) {
            if (selecting != _hideTabBar) {
              setState(() => _hideTabBar = selecting);
            }
          },
        ),
      1 => RedesignAlbumsPage(source: widget.source, embedded: true),
      _ => RedesignSettingsPage(source: widget.source, embedded: true),
    };
  }

  @override
  Widget build(BuildContext context) {
    final dark = RedesignTheme.mode.value == RedesignThemeMode.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: RedesignTheme.palette.bg,
      body: IndexedStack(
        index: _index,
        children: [_page(0), _page(1), _page(2)],
      ),
      bottomNavigationBar: _hideTabBar
          ? null
          : RedesignTabBar(
              active: switch (_index) {
                0 => RedesignTab.photos,
                1 => RedesignTab.albums,
                _ => RedesignTab.settings,
              },
              onSelected: (tab) {
                if (_hideTabBar) return;
                final next = switch (tab) {
                  RedesignTab.photos => 0,
                  RedesignTab.albums => 1,
                  RedesignTab.settings => 2,
                };
                if (next != _index) {
                  setState(() {
                    _visited.add(next);
                    _index = next;
                  });
                }
              },
            ),
      ),
    );
  }
}
