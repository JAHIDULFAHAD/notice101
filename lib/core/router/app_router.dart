import 'package:go_router/go_router.dart';

import '../../features/notices/presentation/notices_screen.dart';

// Only one screen for now. Opening a notice happens in place,
// so there is no detail route.
final appRouter = GoRouter(
  routes: [GoRoute(path: '/', builder: (_, _) => const NoticesScreen())],
);
