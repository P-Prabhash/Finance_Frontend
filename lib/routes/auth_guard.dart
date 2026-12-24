import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import 'route_names.dart';

String? authGuard(BuildContext context, GoRouterState state, WidgetRef ref) {
  final authState = ref.read(authProvider);
  final isLoggedIn = authState.status == AuthStatus.authenticated;
  final isPublicRoute = state.matchedLocation == RouteNames.login ||
      state.matchedLocation == RouteNames.register ||
      state.matchedLocation == RouteNames.splash;

  if (!isLoggedIn && !isPublicRoute) {
    return RouteNames.login;
  }

  if (isLoggedIn && (state.matchedLocation == RouteNames.login || state.matchedLocation == RouteNames.register)) {
    return RouteNames.dashboard;
  }

  return null;
}
