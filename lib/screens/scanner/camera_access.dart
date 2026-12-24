import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

// CameraX and the external receipt picker must finish releasing the camera
// before another route starts a camera operation.
class CameraAccess {
  static Future<void>? _tail;

  static Future<T> run<T>(Future<T> Function() operation) {
    final result = (_tail ?? Future<void>.value()).then((_) => operation());
    final pending = result.then<void>((_) {}, onError: (Object error) {
      debugPrint('Camera operation failed: $error');
    });
    _tail = pending;
    pending.whenComplete(() {
      if (identical(_tail, pending)) _tail = null;
    });
    return result;
  }

  // Only access the owner inside run(). Navigation can mount the next
  // screen before Flutter disposes the previous route.
  static Future<void> Function()? _release;

  static Future<void> claim(Future<void> Function() stop) async {
    if (_release == stop) return;
    await release();
    _release = stop;
  }

  static Future<void> release([Future<void> Function()? stop]) async {
    if (stop != null && stop != _release) return;
    final previous = _release;
    if (previous == null) return;
    await previous();
    _release = null;
  }

  static Future<PermissionStatus> permission({required bool request}) async {
    // Other platforms use the scanner or image picker's native permission flow.
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return PermissionStatus.granted;
    }
    final status = await Permission.camera.status;
    final result = request && status.isDenied ? await Permission.camera.request() : status;
    debugPrint('Camera permission: ${result.name}');
    return result;
  }
}
