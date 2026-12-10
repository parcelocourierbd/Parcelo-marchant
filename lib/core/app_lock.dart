import 'dark_mode.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:local_auth/local_auth.dart';
import '../design/app_theme.dart';

/// Fingerprint / face / phone PIN lock for the app.
/// "PIN" means the phone's own screen lock: the system asks for the
/// fingerprint first and offers the phone PIN or pattern as the fallback.
class AppLock {
  static final _box = GetStorage();
  static final _auth = LocalAuthentication();

  static bool get enabled => _box.read('appLock') == true;
  static bool get loggedIn => (_box.read('storageUser') ?? '').toString().isNotEmpty;

  static Future<bool> supported() async {
    try {
      return await _auth.isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  static Future<bool> authenticate() async {
    try {
      return await _auth.authenticate(
        localizedReason: 'Unlock Parcelo Courier',
        options: const AuthenticationOptions(stickyAuth: true),
      );
    } catch (_) {
      return false;
    }
  }

  /// Turning it on needs one successful unlock, so nobody locks themselves out.
  /// Returns false (and changes nothing) when the phone has no screen lock
  /// or the check failed.
  static Future<bool> setEnabled(bool on) async {
    if (on) {
      if (!await supported()) return false;
      if (!await authenticate()) return false;
    }
    await _box.write('appLock', on);
    return true;
  }
}

/// Covers the whole app with a lock screen on start and after the app was in
/// the background for more than [grace].
class LockGate extends StatefulWidget {
  final Widget child;
  const LockGate({super.key, required this.child});

  @override
  State<LockGate> createState() => _LockGateState();
}

class _LockGateState extends State<LockGate> with WidgetsBindingObserver {
  static const grace = Duration(seconds: 20);
  bool _locked = false;
  bool _busy = false;
  DateTime? _pausedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (AppLock.enabled && AppLock.loggedIn) {
      _locked = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_busy) return; // the system prompt itself pauses the app
    if (state == AppLifecycleState.paused) {
      _pausedAt = DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      final at = _pausedAt;
      _pausedAt = null;
      if (at != null &&
          AppLock.enabled &&
          AppLock.loggedIn &&
          !_locked &&
          DateTime.now().difference(at) > grace) {
        setState(() => _locked = true);
        _unlock();
      }
    }
  }

  Future<void> _unlock() async {
    if (_busy) return;
    _busy = true;
    final ok = await AppLock.authenticate();
    _busy = false;
    if (!mounted) return;
    if (ok) setState(() => _locked = false);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      widget.child,
      if (_locked)
        Positioned.fill(
          child: Material(
            color: AppTokens.bg,
            child: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    DarkSafe(child: Image.asset('assets/images/parcelo_logo.png', height: 56)),
                    const SizedBox(height: 32),
                    const Icon(Icons.lock_outline_rounded, size: 52, color: AppTokens.primary),
                    const SizedBox(height: 12),
                    const Text('App locked',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    const Text('Use your fingerprint, face or phone PIN',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppTokens.textMuted)),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: _unlock,
                      icon: const Icon(Icons.fingerprint),
                      label: const Text('Unlock'),
                    ),
                  ]),
                ),
              ),
            ),
          ),
        ),
    ]);
  }
}
