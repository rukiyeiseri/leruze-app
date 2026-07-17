import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Collects non-identifying device/app metadata for the admin dashboard
/// (device model, OS version, app version) — no ad IDs, no hardware
/// identifiers.
class DeviceInfoService {
  static Future<Map<String, dynamic>> collect() async {
    final deviceInfo = DeviceInfoPlugin();
    final packageInfo = await PackageInfo.fromPlatform();

    String platform = 'unknown';
    String deviceModel = 'unknown';
    String osVersion = 'unknown';

    try {
      if (kIsWeb) {
        final info = await deviceInfo.webBrowserInfo;
        platform = 'web';
        deviceModel = info.browserName.name;
        osVersion = info.platform ?? 'unknown';
      } else if (defaultTargetPlatform == TargetPlatform.android) {
        final info = await deviceInfo.androidInfo;
        platform = 'android';
        deviceModel = '${info.manufacturer} ${info.model}';
        osVersion = 'Android ${info.version.release} (SDK ${info.version.sdkInt})';
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        final info = await deviceInfo.iosInfo;
        platform = 'ios';
        deviceModel = info.utsname.machine;
        osVersion = '${info.systemName} ${info.systemVersion}';
      }
    } catch (_) {
      // Best-effort only — never block sign-up/login on this.
    }

    return {
      'platform': platform,
      'deviceModel': deviceModel,
      'osVersion': osVersion,
      'appVersion': '${packageInfo.version}+${packageInfo.buildNumber}',
    };
  }
}
