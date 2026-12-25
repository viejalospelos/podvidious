import 'package:flutter/material.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/generated/translations.g.dart';
import 'package:podvidious/app/presentation/global/utils/failure_message.dart';

/// Un fallo de carga, con opción de reintentar.
class FailureView extends StatelessWidget {
  const FailureView(this.failure, {super.key, required this.onRetry});

  final Failure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final t = context.t;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          Text(failureMessage(t, failure), textAlign: TextAlign.center),
          OutlinedButton(onPressed: onRetry, child: Text(t.global.retry)),
        ],
      ),
    );
  }
}
