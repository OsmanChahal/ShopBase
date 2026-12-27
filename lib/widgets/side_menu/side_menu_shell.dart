import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';

/// Opens and closes the side menu. Reach it with [SideMenuScope.of].
class SideMenuController extends ChangeNotifier {
  SideMenuController._(this._shell);

  final _SideMenuShellState _shell;

  /// Whether any part of the menu is showing (open, opening or closing).
  bool get isOpen => _shell._t > 0;

  void open() => _shell._settle(1);

  /// Closes the menu; with [animate] false it snaps shut at once, as when a
  /// menu item opens a page on top.
  void close({bool animate = true}) =>
      animate ? _shell._settle(0) : _shell._jump(0);

  void _changed() => notifyListeners();
}

/// Gives the widgets under a [SideMenuShell] its [SideMenuController].
class SideMenuScope extends InheritedWidget {
  const SideMenuScope({
    super.key,
    required this.controller,
    required super.child,
  });

  final SideMenuController controller;

  static SideMenuController? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SideMenuScope>()?.controller;

  static SideMenuController of(BuildContext context) {
    final controller = maybeOf(context);
    assert(controller != null, 'No SideMenuShell above this context');
    return controller!;
  }

  @override
  bool updateShouldNotify(SideMenuScope oldWidget) =>
      controller != oldWidget.controller;
}

/// The "floating panel" side menu: opening it shrinks [child] and slides it
/// toward the end edge, revealing [menu] on a dark ground behind it.
///
/// With [edgeSwipeEnabled], a drag from the start edge opens it. While open,
/// a sideways drag anywhere moves it, a tap on [child] or Back closes it.
class SideMenuShell extends StatefulWidget {
  const SideMenuShell({
    super.key,
    required this.menu,
    required this.child,
    this.edgeSwipeEnabled = false,
  });

  final Widget menu;
  final Widget child;
  final bool edgeSwipeEnabled;

  /// How far [child] moves when open: two thirds of the width, at most 300.
  static double openOffset(double width) => math.min(width * 0.67, 300);

  @override
  State<SideMenuShell> createState() => _SideMenuShellState();
}

class _SideMenuShellState extends State<SideMenuShell>
    with SingleTickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 420);
  static const _curve = Cubic(0.2, 0.9, 0.25, 1);

  /// Width of the edge strip that starts a swipe, inside any system gesture
  /// zone (the same rule as Material's Drawer).
  static const _edgeWidth = 24.0;

  /// A release faster than this (logical px per second) decides the side.
  static const _flingVelocity = 365.0;

  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: _duration,
  )..addListener(_onTick);
  late final SideMenuController _controller = SideMenuController._(this);

  bool _wasOpen = false;
  bool _dragging = false;
  double _openX = 300;

  double get _t => _anim.value;

  void _onTick() {
    final open = _t > 0;
    if (open != _wasOpen) {
      _wasOpen = open;
      _controller._changed();
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _jump(double target) {
    _anim.stop();
    _anim.value = target;
  }

  void _settle(double target) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _jump(target);
    } else {
      _anim.animateTo(target, curve: _curve);
    }
  }

  double get _dir =>
      Directionality.of(context) == TextDirection.rtl ? -1.0 : 1.0;

  void _dragStart(DragStartDetails _) {
    _anim.stop();
    setState(() => _dragging = true);
  }

  void _dragUpdate(DragUpdateDetails d) {
    _anim.value += _dir * (d.primaryDelta ?? 0) / _openX;
  }

  void _dragEnd(DragEndDetails d) {
    setState(() => _dragging = false);
    final v = _dir * (d.primaryVelocity ?? 0);
    if (v.abs() > _flingVelocity) {
      _settle(v > 0 ? 1 : 0);
    } else {
      _settle(_t > 0.45 ? 1 : 0);
    }
  }

  void _dragCancel() {
    setState(() => _dragging = false);
    _settle(_t > 0.45 ? 1 : 0);
  }

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final insets = MediaQuery.systemGestureInsetsOf(context);
    final edge = _edgeWidth + (rtl ? insets.right : insets.left);

    return SideMenuScope(
      controller: _controller,
      child: LayoutBuilder(
        builder: (context, constraints) {
          _openX = SideMenuShell.openOffset(constraints.maxWidth);
          return AnimatedBuilder(
            animation: _anim,
            child: widget.child,
            builder: (context, child) => _build(child!, edge),
          );
        },
      ),
    );
  }

  // Every wrapper below stays in the tree whether the menu is open or not,
  // so the app under it keeps its state; only their values change.
  Widget _build(Widget child, double edge) {
    final t = _t;
    final open = t > 0;
    final dir = _dir;
    final canDrag = open || _dragging;

    return PopScope(
      canPop: !open,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _settle(0);
      },
      child: GestureDetector(
        onHorizontalDragStart: canDrag ? _dragStart : null,
        onHorizontalDragUpdate: canDrag ? _dragUpdate : null,
        onHorizontalDragEnd: canDrag ? _dragEnd : null,
        onHorizontalDragCancel: canDrag ? _dragCancel : null,
        child: Stack(
          children: [
            // The menu, on its dark ground.
            Positioned.fill(
              child: Offstage(
                offstage: !open,
                child: TickerMode(
                  enabled: open,
                  child: AnnotatedRegion<SystemUiOverlayStyle>(
                    value: SystemUiOverlayStyle.light,
                    child: Material(
                      color: AppColors.menuBackground,
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: SizedBox(
                          width: _openX - 4,
                          child: Opacity(
                            opacity: (0.25 + 0.75 * t).clamp(0.0, 1.0),
                            child: Transform.translate(
                              offset: Offset(dir * (t - 1) * 48, 0),
                              child: widget.menu,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // The app, shrunk and moved aside while open.
            Positioned.fill(
              child: Transform(
                alignment: AlignmentDirectional.centerStart,
                transform: Matrix4.translationValues(dir * t * _openX, 0, 0)
                  ..multiply(
                    Matrix4.diagonal3Values(1 - 0.16 * t, 1 - 0.16 * t, 1),
                  ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(36 * t),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.45 * t),
                        blurRadius: 60,
                        offset: const Offset(0, 30),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(36 * t),
                    clipBehavior: open ? Clip.antiAlias : Clip.none,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: IgnorePointer(
                            ignoring: open,
                            child: ExcludeSemantics(
                              excluding: open,
                              child: child,
                            ),
                          ),
                        ),
                        if (open)
                          Positioned.fill(
                            child: Semantics(
                              label: AppLocalizations.of(context).menuClose,
                              button: true,
                              onTap: () => _settle(0),
                              child: GestureDetector(
                                key: const Key('side-menu-barrier'),
                                behavior: HitTestBehavior.opaque,
                                excludeFromSemantics: true,
                                onTap: () => _settle(0),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Edge strip that starts a swipe while closed.
            if (widget.edgeSwipeEnabled && (!open || _dragging))
              PositionedDirectional(
                start: 0,
                top: 0,
                bottom: 0,
                width: edge,
                child: GestureDetector(
                  key: const Key('side-menu-edge'),
                  behavior: HitTestBehavior.translucent,
                  excludeFromSemantics: true,
                  onHorizontalDragStart: _dragStart,
                  onHorizontalDragUpdate: _dragUpdate,
                  onHorizontalDragEnd: _dragEnd,
                  onHorizontalDragCancel: _dragCancel,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
