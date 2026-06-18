import 'package:arab_contracts/core/router/router_list.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

abstract class AppRouter {
  // Global navigator key for routing
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  // Hold a single GoRouter instance to preserve state across rebuilds/hot reload
  static GoRouter? _router;

  static GoRouter getRouter({
    required bool isNotFirstLogin,
    required String token,
  }) {
    // Return existing instance if already initialized
    if (_router != null) return _router!;

    _router = GoRouter(
      navigatorKey: navigatorKey,
      initialLocation: '/',
      routes: RoutesList.all,
    );

    return _router!;
  }
}
