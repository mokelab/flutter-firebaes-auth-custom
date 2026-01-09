import 'package:feature_account/feature_account.dart';
import 'package:feature_login/feature_login.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

part 'router.g.dart';

@TypedGoRoute<TopRouteData>(path: '/')
class TopRouteData extends GoRouteData with $TopRouteData {
  const TopRouteData();
  @override
  Widget build(BuildContext context, GoRouterState state) {
    return LoginTopScreen(
      onNavigateToMain: () {
        const LinkAccountRouteData().go(context);
      },
    );
  }
}

@TypedGoRoute<LinkAccountRouteData>(path: '/link-account')
class LinkAccountRouteData extends GoRouteData with $LinkAccountRouteData {
  const LinkAccountRouteData();
  @override
  Widget build(BuildContext context, GoRouterState state) {
    return LinkAccountScreen(
      onPop: () {
        const TopRouteData().go(context);
      },
    );
  }
}
