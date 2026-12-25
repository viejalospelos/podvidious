import 'package:podtube/app/generated/translations.g.dart';
import 'package:flutter/material.dart';
import 'package:podtube/app/presentation/global/widgets/coming_soon.dart';

class SearchView extends StatelessWidget {
  const SearchView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.t.global.search)),
    body: const ComingSoon(),
  );
}
