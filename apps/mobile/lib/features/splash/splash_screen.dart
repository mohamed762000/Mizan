import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../design/colors.dart';
import '../../design/mizan_logo.dart';
import '../../design/spacing.dart';
import '../../l10n/gen/app_localizations.dart';

/// Short animated splash (PRD §2). The developer name is not shown here.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller.isAnimating || _controller.isCompleted) return;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      _controller.value = 1;
      WidgetsBinding.instance.addPostFrameCallback((_) => _continue());
    } else {
      _controller.forward().whenComplete(_continue);
    }
  }

  bool _left = false;

  void _continue() {
    if (!mounted || _left) return;
    _left = true;
    context.go(Routes.home);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    // Tapping skips the short animation.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _continue,
      child: Scaffold(
        backgroundColor: MizanColors.navy,
        body: Center(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final t = Curves.easeOutCubic.transform(_controller.value);
              final textOpacity = ((_controller.value - 0.5) * 2).clamp(
                0.0,
                1.0,
              );
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Transform.scale(
                    scale: 0.85 + 0.15 * t,
                    child: MizanLogo(size: 112, progress: t, onDark: true),
                  ),
                  const SizedBox(height: Space.xl),
                  Opacity(
                    opacity: textOpacity,
                    child: Text(
                      l.appName,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: MizanColors.white,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
