import 'package:flutter/services.dart';

/// The Android side: home screen widget and local notifications.
/// Every call is harmless where there is no Android side to answer it.
class FolioNative {
  FolioNative._();

  static const _channel = MethodChannel('folio/native');

  static Future<T?> _call<T>(String method, [Map<String, Object?>? args]) async {
    try {
      return await _channel.invokeMethod<T>(method, args);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  static Future<void> sync({String? bookId, String? title, String? author, int progress = 0, String? coverPath, String? detail}) =>
      _call<void>('sync', {
        'bookId': bookId,
        'title': title,
        'author': author,
        'progress': progress,
        'coverPath': coverPath,
        'detail': detail,
      });

  /// False when this launcher cannot place widgets for an app.
  /// [size] is 'small', 'wide' or 'large'.
  static Future<bool> pinWidget(String size) async => await _call<bool>('pinWidget', {'size': size}) ?? false;

  static Future<bool> requestNotifications() async => await _call<bool>('requestNotifications') ?? false;

  static Future<void> setReminder({required bool enabled, required int hour, required int minute}) =>
      _call<void>('setReminder', {'enabled': enabled, 'hour': hour, 'minute': minute});

  static void Function(bool forward)? _onVolumeKey;
  static VoidCallback? _onSpoken;

  /// Starts the app afresh, to finish restoring a backup.
  static Future<void> restart() => _call<void>('restart');

  /// Reads [text] aloud. [onDone] runs when all of it has been said.
  /// False when the phone has no voice to use.
  static Future<bool> speak(String text, double rate, VoidCallback onDone) async {
    _onSpoken = onDone;
    return await _call<bool>('speak', {'text': text, 'rate': rate}) ?? false;
  }

  static Future<void> stopSpeaking() {
    _onSpoken = null;
    return _call<void>('stopSpeaking');
  }

  /// While [turn] is set, the volume keys call it instead of changing volume.
  static void volumeKeys(void Function(bool forward)? turn) {
    _onVolumeKey = turn;
    _call<void>('volumeKeys', {'on': turn != null});
  }

  static Future<void> keepScreenOn(bool on) => _call<void>('keepScreenOn', {'on': on});

  /// 0 to 1 for this app's screen, or -1 to follow the phone.
  static Future<void> brightness(double value) => _call<void>('brightness', {'value': value});

  static Future<void> shareText(String text) => _call<void>('shareText', {'text': text});

  /// Calls [open] for a book tapped in the widget or a notification.
  static void listen(void Function(String bookId) open) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'openBook') open(call.arguments as String);
      if (call.method == 'volumeKey') _onVolumeKey?.call(call.arguments as bool);
      if (call.method == 'spoken') _onSpoken?.call();
    });
    _call<String>('takeOpenBook').then((id) {
      if (id != null) open(id);
    });
  }
}
