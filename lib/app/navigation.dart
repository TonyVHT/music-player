import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../shared/widgets/common.dart';

const playerRoute = '/player';
const importRoute = '/import';
final navigationProvider = Provider<SessionNavigation>(
  (ref) => SessionNavigation(),
);

class SessionNavigation extends NavigatorObserver {
  final _routes = <Route<dynamic>>[];
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _routes.add(route);
    if (previousRoute != null) closeKeyboard();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _routes.remove(route);
  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _routes.remove(route);
  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (oldRoute == null) return;
    final index = _routes.indexOf(oldRoute);
    if (index >= 0 && newRoute != null) _routes[index] = newRoute;
  }

  bool isOpen(String name) =>
      _routes.any((route) => route.settings.name == name);

  void openPlayer(BuildContext context) {
    final navigator = Navigator.of(context);
    if (isOpen(playerRoute)) {
      navigator.popUntil((route) => route.settings.name == playerRoute);
    } else {
      navigator.pushNamed<void>(playerRoute);
    }
  }
}

void openPlayer(BuildContext context, WidgetRef ref) =>
    ref.read(navigationProvider).openPlayer(context);
