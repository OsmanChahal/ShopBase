import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../l10n/app_localizations.dart';
import 'brand_loader.dart';

/// Full-screen startup loader: the invaro logo writing and filling itself,
/// with the slogan below.
///
/// Startup has two phases (checking the sign-in, then loading local data),
/// each showing its own StartupLoader. They share one clock, so when the
/// second replaces the first the logo carries on where it was instead of
/// restarting. The clock starts when a loader first becomes visible (its
/// route is on top) and resets once no loader is left.
class StartupLoader extends StatefulWidget {
  const StartupLoader({super.key});

  static final Stopwatch _stopwatch = Stopwatch()..start();
  static Duration _systemNow() => _stopwatch.elapsed;
  static Duration Function() _now = _systemNow;

  /// When the current startup's loader first became visible, by [_now].
  static Duration? _startedAt;

  /// How many StartupLoaders are mounted.
  static int _mounted = 0;

  /// Completes once the logo has been written, filled and held
  /// ([brandLoaderMinimumShow] after the first loader of this startup
  /// became visible), or at once if that time has passed or no loader has
  /// been shown.
  static Future<void> waitForMinimum() async {
    final startedAt = _startedAt;
    if (startedAt == null) return;
    final remaining = brandLoaderMinimumShow - (_now() - startedAt);
    if (remaining > Duration.zero) await Future<void>.delayed(remaining);
  }

  /// Replaces the time source, for tests that need to control it. Pass null
  /// to go back to the real clock.
  @visibleForTesting
  static set debugNow(Duration Function()? now) => _now = now ?? _systemNow;

  /// Forgets any running startup and restores the real clock.
  @visibleForTesting
  static void resetClock() {
    _startedAt = null;
    _mounted = 0;
    _now = _systemNow;
  }

  @override
  State<StartupLoader> createState() => _StartupLoaderState();
}

class _StartupLoaderState extends State<StartupLoader> {
  /// Where in the animation this loader's logo starts; null until visible.
  Duration? _startAt;

  @override
  void initState() {
    super.initState();
    StartupLoader._mounted++;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_startAt != null) return;
    // Under another route (e.g. the login page during sign-in) the loader
    // can't be seen, so its time doesn't count yet.
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    final now = StartupLoader._now();
    final startedAt = StartupLoader._startedAt ??= now;
    _startAt = now - startedAt;
  }

  @override
  void dispose() {
    StartupLoader._mounted--;
    if (StartupLoader._mounted == 0) {
      // A loader that replaces this one in the same frame mounts before this
      // one goes, so the count only stays at 0 when startup is over.
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (StartupLoader._mounted == 0) StartupLoader._startedAt = null;
      });
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final startAt = _startAt;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                BrandLoader(
                  // Rebuilt from scratch when it becomes visible, so it
                  // starts at the shared clock's position.
                  key: ValueKey(startAt != null),
                  width: 180,
                  startAt: startAt ?? Duration.zero,
                ),
                const SizedBox(height: 20),
                Text(
                  AppLocalizations.of(context).startupSlogan,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
