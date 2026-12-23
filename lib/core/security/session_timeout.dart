import 'package:management_app/import_bindings.dart';

/// Logs the user out after [timeout] without a touch, or when the app comes
/// back from the background after more than [timeout]. A null [timeout]
/// turns it off.
class SessionTimeout extends StatefulWidget {
  const SessionTimeout({super.key, required this.timeout, required this.onTimeout, required this.child});

  final Duration? timeout;
  final VoidCallback onTimeout;
  final Widget child;

  @override
  State<SessionTimeout> createState() => _SessionTimeoutState();
}

class _SessionTimeoutState extends State<SessionTimeout> with WidgetsBindingObserver {
  Timer? _timer;
  DateTime? _pausedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _restart();
  }

  @override
  void didUpdateWidget(SessionTimeout oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.timeout != widget.timeout) _restart();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  void _restart() {
    _timer?.cancel();
    final timeout = widget.timeout;
    if (timeout != null) _timer = Timer(timeout, widget.onTimeout);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final timeout = widget.timeout;
    if (timeout == null) return;

    switch (state) {
      case AppLifecycleState.paused:
        _pausedAt = DateTime.now();
        _timer?.cancel();
      case AppLifecycleState.resumed:
        final pausedAt = _pausedAt;
        _pausedAt = null;
        if (pausedAt != null && DateTime.now().difference(pausedAt) >= timeout) {
          widget.onTimeout();
        } else {
          _restart();
        }
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _restart(),
      child: widget.child,
    );
  }
}
