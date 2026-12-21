import 'package:firebase_core/firebase_core.dart';
import 'package:go_router/go_router.dart';

import '../../dev/firebase_check_page.dart';

/// Route paths. Auth redirect logic is added in Phase 3.
abstract final class AppRoutes {
  static const String root = '/';
}

abstract final class AppRouter {
  static GoRouter create() {
    return GoRouter(
      initialLocation: AppRoutes.root,
      routes: [
        GoRoute(
          path: AppRoutes.root,
          // Temporary Phase 1 screen.
          builder: (_, _) => FirebaseCheckPage(
            projectId: Firebase.app().options.projectId,
          ),
        ),
      ],
    );
  }
}
