import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:podvidious/app/application/models/queue_item.dart';

part 'queue_state.freezed.dart';

@freezed
abstract class QueueState with _$QueueState {
  const factory QueueState({
    @Default(<QueueItem>[]) List<QueueItem> items,

    /// Descargas en marcha, por id de vídeo, de 0 a 1; `null` mientras se
    /// prepara.
    @Default(<String, double?>{}) Map<String, double?> downloading,

    /// El vídeo que sonará en cuanto termine de descargarse.
    String? pendingId,

    /// Vídeos para los que no hubo formato de solo audio.
    @Default(<String>{}) Set<String> noAudio,
  }) = _QueueState;
}
