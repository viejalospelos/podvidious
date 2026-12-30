import 'package:flutter/material.dart';
import 'package:podvidious/app/presentation/global/widgets/tab_scaffold.dart';
import 'package:podvidious/app/presentation/modules/settings/views/widgets/audio_card.dart';
import 'package:podvidious/app/presentation/modules/settings/views/widgets/appearance_card.dart';
import 'package:podvidious/app/presentation/modules/settings/views/widgets/engine_card.dart';
import 'package:podvidious/app/presentation/modules/settings/views/widgets/instance_card.dart';
import 'package:podvidious/app/presentation/modules/settings/views/widgets/language_card.dart';
import 'package:podvidious/app/presentation/modules/settings/views/widgets/licenses_card.dart';
import 'package:podvidious/app/presentation/modules/settings/views/widgets/session_card.dart';
import 'package:podvidious/app/presentation/routes/app_tab.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return TabScaffold(
      tab: AppTab.settings,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          InstanceCard(),
          SessionCard(),
          AudioCard(),
          AppearanceCard(),
          LanguageCard(),
          EngineCard(),
          LicensesCard(),
        ],
      ),
    );
  }
}
