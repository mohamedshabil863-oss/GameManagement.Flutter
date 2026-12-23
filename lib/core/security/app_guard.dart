import 'package:freerasp/freerasp.dart';
import 'package:management_app/import_bindings.dart';

enum SecurityThreat {
  tampered('This copy of the app has been modified. Install the original app from your admin.'),
  hooked('A hacking tool was found on this phone. Remove it and open the app again.'),
  rooted('This app cannot run on a rooted phone.'),
  debugger('A debugger is attached to the app.'),
  emulator('This app cannot run on an emulator.');

  const SecurityThreat(this.message);

  final String message;
}

/// Runtime protection (freeRASP): repackaged APK, root, hooking frameworks,
/// debugger and emulator. Runs in release builds only.
///
/// When a threat is found the saved session is wiped and [threat] is set;
/// [AppShield] then covers the whole app.
///
/// Values come from the env file:
///   packageName      applicationId of the Android app
///   signingCertHash  Base64 SHA-256 of the release signing certificate
///   securityEmail    address for freeRASP's security reports
abstract final class AppGuard {
  static final threat = ValueNotifier<SecurityThreat?>(null);

  static const _packageName = String.fromEnvironment('packageName');
  static const _signingCertHash = String.fromEnvironment('signingCertHash');
  static const _securityEmail = String.fromEnvironment('securityEmail');

  static Future<void> start() async {
    if (!kReleaseMode || defaultTargetPlatform != TargetPlatform.android) return;

    if (_packageName.isEmpty || _signingCertHash.isEmpty) {
      // A production build without these values cannot verify itself.
      if (AppEnv.isProduction) throw StateError('packageName / signingCertHash missing in env');
      return;
    }

    Talsec.instance.attachListener(
      ThreatCallback(
        onAppIntegrity: () => _block(SecurityThreat.tampered),
        onHooks: () => _block(SecurityThreat.hooked),
        onPrivilegedAccess: () => _block(SecurityThreat.rooted),
        onDebug: () => _block(SecurityThreat.debugger),
        onSimulator: () => _block(SecurityThreat.emulator),
        // The APK is distributed directly, so "unofficial store" is expected.
        // Screenshots are handled by SecureScreen.
      ),
    );

    await Talsec.instance.start(
      TalsecConfig(
        androidConfig: AndroidConfig(
          packageName: _packageName,
          certificateHashes: const [_signingCertHash],
        ),
        watcherMail: _securityEmail,
        isProd: true,
        killOnBypass: true,
      ),
    );
  }

  static void _block(SecurityThreat value) {
    threat.value ??= value;
    unawaited(AuthStorage.instance.clear());
  }
}
