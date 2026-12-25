import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:podvidious/app/generated/translations.g.dart';
import 'package:podvidious/app/presentation/global/widgets/video_list.dart';
import 'package:podvidious/app/presentation/modules/search/controller/search_controller.dart';

class SearchView extends HookConsumerWidget {
  const SearchView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final state = ref.watch(videoSearchControllerProvider);
    final controller = ref.read(videoSearchControllerProvider.notifier);
    final text = useTextEditingController(text: state.query);
    final focus = useFocusNode();
    useListenable(text);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: text,
          focusNode: focus,
          autofocus: state.query.isEmpty,
          textInputAction: TextInputAction.search,
          onSubmitted: controller.search,
          decoration: InputDecoration(
            hintText: t.global.searchHint,
            border: InputBorder.none,
          ),
        ),
        actions: [
          if (text.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () {
                text.clear();
                focus.requestFocus();
              },
            ),
        ],
      ),
      body: state.query.isEmpty
          ? const SizedBox.shrink()
          : VideoList(
              // Cada búsqueda empieza arriba.
              key: ValueKey(state.query),
              videos: state.videos,
              loading: state.loading,
              failure: state.failure,
              emptyMessage: t.global.noResults,
              onRetry: controller.retry,
              onEndReached: state.hasMore ? controller.loadMore : null,
            ),
    );
  }
}
