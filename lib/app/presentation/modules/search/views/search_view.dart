import 'package:flutter/material.dart';
import 'package:podtube/app/presentation/global/text/texts.dart';
import 'package:podtube/app/presentation/global/widgets/coming_soon.dart';

class SearchView extends StatelessWidget {
  const SearchView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text(searchTitle)),
    body: const ComingSoon(),
  );
}
