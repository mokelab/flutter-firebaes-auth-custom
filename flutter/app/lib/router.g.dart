// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'router.dart';

// **************************************************************************
// GoRouterGenerator
// **************************************************************************

List<RouteBase> get $appRoutes => [$topRouteData, $linkAccountRouteData];

RouteBase get $topRouteData =>
    GoRouteData.$route(path: '/', factory: $TopRouteData._fromState);

mixin $TopRouteData on GoRouteData {
  static TopRouteData _fromState(GoRouterState state) => const TopRouteData();

  @override
  String get location => GoRouteData.$location('/');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $linkAccountRouteData => GoRouteData.$route(
  path: '/link-account',
  factory: $LinkAccountRouteData._fromState,
);

mixin $LinkAccountRouteData on GoRouteData {
  static LinkAccountRouteData _fromState(GoRouterState state) =>
      const LinkAccountRouteData();

  @override
  String get location => GoRouteData.$location('/link-account');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}
