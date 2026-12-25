import 'package:podvidious/app/generated/translations.g.dart';
import 'package:podvidious/app/presentation/global/utils/failure_message.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:podvidious/app/presentation/global/controllers/settings/settings_controller.dart';
import 'package:podvidious/app/presentation/modules/setup/controller/setup_controller.dart';

class SetupView extends HookConsumerWidget {
  const SetupView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final current = ref.read(settingsControllerProvider).instanceUrl;
    final urlController = useTextEditingController(text: current);
    final state = ref.watch(setupControllerProvider);

    Future<void> submit() async {
      final saved = await ref
          .read(setupControllerProvider.notifier)
          .submit(urlController.text);
      if (!saved || !context.mounted) return;
      // Desde Configuración se vuelve atrás; en el primer arranque se entra.
      context.canPop() ? context.pop() : context.go('/');
    }

    return Scaffold(
      appBar: AppBar(title: Text(t.setup.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(t.setup.help),
          const SizedBox(height: 16),
          TextField(
            controller: urlController,
            enabled: !state.checking,
            keyboardType: TextInputType.url,
            autocorrect: false,
            onSubmitted: (_) => submit(),
            decoration: InputDecoration(
              labelText: t.setup.instanceLabel,
              hintText: '192.168.1.10:3000',
              errorText: state.failure == null
                  ? null
                  : failureMessage(t, state.failure!),
              errorMaxLines: 4,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          if (state.checking) const LinearProgressIndicator(),
          FilledButton(
            onPressed: state.checking ? null : submit,
            child: Text(t.setup.connect),
          ),
        ],
      ),
    );
  }
}
