import 'package:podvidious/app/generated/translations.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:podvidious/app/presentation/global/controllers/session/session_controller.dart';
import 'package:go_router/go_router.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/presentation/global/controllers/queue/queue_controller.dart';
import 'package:podvidious/app/presentation/global/utils/failure_message.dart';
import 'package:podvidious/app/presentation/global/widgets/mini_player.dart';
import 'package:podvidious/app/presentation/routes/app_tab.dart';

/// Marco común: la pestaña actual, el minirreproductor y la barra inferior.
class ShellView extends ConsumerWidget {
  const ShellView({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final tabs = AppTab.visible(hasSession: ref.watch(hasSessionProvider));
    final current = tabs.indexOf(AppTab.values[shell.currentIndex]);

    ref.listen(queueFailuresProvider, (_, failure) {
      if (failure.value case final Failure value) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(failureMessage(t, value))));
      }
    });

    // Las pestañas ocultas siguen vivas, y si tienen algo abierto `go_router`
    // 17 retiene el «atrás» también en las demás. Si en la que se ve no hay
    // nada que cerrar, se sale de la app. Sobra con `go_router` 18.1.4, que
    // pide Flutter 3.44.
    return BackButtonListener(
      onBackButtonPressed: () async {
        if (GoRouter.of(context).canPop()) return false;
        await SystemNavigator.pop();
        return true;
      },
      child: Scaffold(
        body: shell,
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const MiniPlayer(),
            NavigationBar(
              // -1 solo mientras el router redirige al cambiar la sesión.
              selectedIndex: current < 0 ? 0 : current,
              destinations: [
                for (final tab in tabs)
                  NavigationDestination(
                    icon: Icon(tab.icon),
                    label: tab.label(t),
                  ),
              ],
              onDestinationSelected: (index) => shell.goBranch(
                tabs[index].index,
                initialLocation: tabs[index].index == shell.currentIndex,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
