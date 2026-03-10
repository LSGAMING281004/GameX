/// SoundManager — stub implementation.
///
/// No external audio dependency is required. If sound assets and the
/// `audioplayers` package are added in the future, replace this stub
/// with the full implementation.
class SoundManager {
  SoundManager._();

  /// Call once at app start. Currently a no-op.
  static Future<void> init() async {}

  /// Play a named sound file (e.g. 'click.mp3').
  /// Currently a no-op — sounds are not yet implemented.
  static Future<void> play(String fileName) async {}
}
