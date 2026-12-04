import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import 'floating_navbar.dart';

/// Kerangka halaman bertab: bisa pindah lewat geser layar (swipe)
/// maupun klik navbar melayang di bawah. Dipakai ManagerShell dan SalesShell.
class TabShell extends StatefulWidget {
  const TabShell({super.key, required this.items, required this.pages});

  final List<NavItem> items;
  final List<Widget> pages;

  @override
  State<TabShell> createState() => _TabShellState();
}

class _TabShellState extends State<TabShell> {
  late final PageController _pageController;
  int _index = 0;
  bool _isTapAnimating = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _index);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _onNavTap(int i) async {
    if (i == _index) return;

    setState(() {
      _index = i;
      _isTapAnimating = true;
    });

    await _pageController.animateToPage(
      i,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );

    if (mounted) {
      _isTapAnimating = false;
    }
  }

  void _onPageChanged(int i) {
    if (_isTapAnimating || i == _index) return;
    HapticFeedback.selectionClick();
    setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Layar tanpa Scaffold sendiri (Order, placeholder) memakai latar ini.
      backgroundColor: context.palette.bg,
      extendBody: true,
      body: PageView(
        controller: _pageController,
        onPageChanged: _onPageChanged,
        children: [
          for (final page in widget.pages) _KeepAlivePage(child: page),
        ],
      ),
      bottomNavigationBar: FloatingNavBar(
        items: widget.items,
        currentIndex: _index,
        onTap: _onNavTap,
      ),
    );
  }
}

/// Menjaga halaman tetap hidup di memori saat digeser keluar layar,
/// supaya data/scroll tidak reset setiap kali pindah tab.
class _KeepAlivePage extends StatefulWidget {
  const _KeepAlivePage({required this.child});

  final Widget child;

  @override
  State<_KeepAlivePage> createState() => _KeepAlivePageState();
}

class _KeepAlivePageState extends State<_KeepAlivePage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}