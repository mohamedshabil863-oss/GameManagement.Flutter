import 'package:management_app/import_bindings.dart';

Future<void> bootstrap(AppFlavor flavor, FutureOr<Widget> Function() builder) async {
  WidgetsFlutterBinding.ensureInitialized();
  AppEnv.init(flavor);

  FlutterError.onError = (details) {
    AppLogger.error(details.exception, details.stack, 'FlutterError');
    if (kDebugMode) FlutterError.presentError(details);
  };
  WidgetsBinding.instance.platformDispatcher.onError = (error, stack) {
    AppLogger.error(error, stack, 'Uncaught');
    return true;
  };
  if (kReleaseMode) {
    // No stack traces or widget names on screen in release.
    ErrorWidget.builder = (_) => const ColoredBox(color: Colors.white);
  }

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // Screenshots stay blocked until a signed-in user is allowed to take them.
  await SecureScreen.protect();
  await AppGuard.start();

  HydratedBloc.storage = await HydratedStorage.build(
    storageDirectory: HydratedStorageDirectory((await getApplicationDocumentsDirectory()).path),
  );

  runApp(await builder());
}
