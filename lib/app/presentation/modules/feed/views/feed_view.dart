import 'package:flutter/material.dart';
import 'package:podtube/app/presentation/global/widgets/coming_soon.dart';
import 'package:podtube/app/presentation/global/widgets/tab_scaffold.dart';
import 'package:podtube/app/presentation/routes/app_tab.dart';

class FeedView extends StatelessWidget {
  const FeedView({super.key});

  @override
  Widget build(BuildContext context) =>
      const TabScaffold(tab: AppTab.feed, body: ComingSoon());
}
