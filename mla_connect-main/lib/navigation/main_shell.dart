import 'package:flutter/material.dart';
import 'package:mla_connect_/government%20scheme/government_scheme.dart';
import 'package:mla_connect_/home%20dashboard/home_dashboard.dart';
import 'package:mla_connect_/providers/complaint_provider.dart';
import 'package:mla_connect_/providers/dashboard_provider.dart';
import 'package:mla_connect_/providers/scheme_provider.dart';
import 'package:mla_connect_/quick%20access/quick_access.dart';
import 'package:mla_connect_/recent%20complaint%20page/recent_complaint.dart';
import 'package:provider/provider.dart';

class AppNavigation {
  AppNavigation._();

  static const int homeTab = 0;
  static const int complaintsTab = 1;
  static const int schemesTab = 2;
  static const int menuTab = 3;

  static final ValueNotifier<int> tabIndex = ValueNotifier<int>(homeTab);

  /// Switches to [index] in [MainShell].
  ///
  /// When called inside [MainShell], updates the active tab in place.
  /// When called from a pushed sub-screen, pops back to [MainShell] (or
  /// replaces with [MainShell] if it isn't on the stack) at [index].
  static void switchTab(BuildContext context, int index) {
    final scope = MainShellScope.maybeOf(context);
    if (scope != null) {
      scope.setIndex(index);
      return;
    }

    tabIndex.value = index;
    bool foundShell = false;
    Navigator.of(context).popUntil((route) {
      if (route.settings.name == MainShell.routeName) {
        foundShell = true;
        return true;
      }
      return route.isFirst;
    });

    if (!foundShell) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          settings: const RouteSettings(name: MainShell.routeName),
          builder: (_) => MainShell(initialIndex: index),
        ),
      );
    }
  }
}

class MainShellScope extends InheritedWidget {
  const MainShellScope({
    super.key,
    required this.currentIndex,
    required this.setIndex,
    required super.child,
  });

  final int currentIndex;
  final ValueChanged<int> setIndex;

  static MainShellScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<MainShellScope>();
  }

  @override
  bool updateShouldNotify(MainShellScope oldWidget) {
    return oldWidget.currentIndex != currentIndex;
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key, this.initialIndex = AppNavigation.homeTab});

  static const String routeName = '/main';

  final int initialIndex;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    AppNavigation.tabIndex.value = _currentIndex;
    AppNavigation.tabIndex.addListener(_onExternalTabChanged);
  }

  @override
  void dispose() {
    AppNavigation.tabIndex.removeListener(_onExternalTabChanged);
    super.dispose();
  }

  void _refreshTabData(int index) {
    if (!mounted) return;
    if (index == AppNavigation.homeTab) {
      context.read<DashboardProvider>().loadDashboard();
    } else if (index == AppNavigation.complaintsTab) {
      context.read<ComplaintProvider>().fetchComplaints();
    } else if (index == AppNavigation.schemesTab) {
      context.read<SchemeProvider>().fetchSchemes(kind: 'scheme');
    }
  }

  void _onExternalTabChanged() {
    final nextIndex = AppNavigation.tabIndex.value;
    if (mounted && nextIndex != _currentIndex) {
      setState(() => _currentIndex = nextIndex);
      _refreshTabData(nextIndex);
    }
  }

  void _setIndex(int index) {
    if (AppNavigation.tabIndex.value != index) {
      AppNavigation.tabIndex.value = index;
    }
    if (_currentIndex != index) {
      setState(() => _currentIndex = index);
    }
    _refreshTabData(index);
  }

  @override
  Widget build(BuildContext context) {
    return MainShellScope(
      currentIndex: _currentIndex,
      setIndex: _setIndex,
      child: IndexedStack(
        index: _currentIndex,
        children: const [
          NagarSevaHomeDashboard(),
          RecentComplaintsPage(),
          GovernmentSchemesPage(),
          QuickAccessMenuPage(),
        ],
      ),
    );
  }
}

class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    super.key,
    required this.selectedIndex,
    this.onTap,
  });

  static const Color _deepTeal = Color(0xFF064E78);
  static const Color _textSecondary = Color(0xFF6B7280);
  static const Color _borderColor = Color(0xFFE4E8EF);

  final int selectedIndex;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) {
    const items = [
      (icon: Icons.home_rounded, label: 'Home'),
      (icon: Icons.assignment_outlined, label: 'Complaints'),
      (icon: Icons.account_balance_wallet_outlined, label: 'Schemes'),
      (icon: Icons.grid_view_rounded, label: 'Menu'),
    ];

    final activeIndex =
        MainShellScope.maybeOf(context)?.currentIndex ?? selectedIndex;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: _borderColor)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (index) {
          final isSelected = activeIndex == index;
          final color = isSelected ? _deepTeal : _textSecondary;
          return Expanded(
            child: InkWell(
              onTap: () {
                if (onTap != null) {
                  onTap!(index);
                } else {
                  AppNavigation.switchTab(context, index);
                }
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(items[index].icon, size: 20, color: color),
                  const SizedBox(height: 3),
                  Text(
                    items[index].label,
                    style: TextStyle(
                      color: color,
                      fontSize: 13,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
