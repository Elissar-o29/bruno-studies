import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';

/// Back arrow on login / register: pop if we came from Startup, else go there.
void goBackToStartup(BuildContext context) =>
    context.canPop() ? context.pop() : context.go(AppRoutes.startup);
