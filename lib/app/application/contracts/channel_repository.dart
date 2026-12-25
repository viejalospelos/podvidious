import 'package:podvidious/app/core/either/either.dart';
import 'package:podvidious/app/core/failure/failure.dart';
import 'package:podvidious/app/application/models/channel.dart';
import 'package:podvidious/app/application/models/session.dart';
import 'package:podvidious/app/application/models/video_page.dart';
import 'package:podvidious/app/application/services/channel_timeline.dart';

abstract class ChannelRepository {
  /// Canales suscritos, por orden alfabético.
  Future<Either<Failure, List<Channel>>> subscriptions(
    String instanceUrl,
    Session session,
  );

  Future<Either<Failure, void>> subscribe(
    String instanceUrl,
    Session session,
    String channelId,
  );

  Future<Either<Failure, void>> unsubscribe(
    String instanceUrl,
    Session session,
    String channelId,
  );

  /// Vídeos o directos de un canal, del más reciente al más antiguo.
  Future<Either<Failure, VideoPage>> videos(
    String instanceUrl,
    String channelId, {
    ChannelSource source = ChannelSource.videos,
    String? continuation,
  });

  /// URL del avatar, o `null` si no se puede obtener.
  Future<String?> avatar(String instanceUrl, String channelId);
}
