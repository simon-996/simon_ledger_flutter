import 'dart:async';

import 'package:flutter/material.dart';

import '../network/token_store.dart';
import '../preferences/feature_tip_preference.dart';
import '../preferences/onboarding_preference.dart';
import '../theme/app_theme.dart';

enum AppFeatureTipPlacement { below, above }

/// A single, low-noise coachmark anchored next to a real, still-tappable
/// control. It never paints a barrier or a live blur: the bubble is an opaque
/// hairline card rendered in the root overlay.
class AppFeatureTip extends StatefulWidget {
  const AppFeatureTip({
    super.key,
    required this.tipId,
    required this.message,
    required this.child,
    this.enabled = true,
    this.placement = AppFeatureTipPlacement.below,
    this.requireOnboardingCompleted = false,
  });

  final String tipId;
  final String message;
  final Widget child;
  final bool enabled;
  final AppFeatureTipPlacement placement;
  final bool requireOnboardingCompleted;

  @override
  State<AppFeatureTip> createState() => _AppFeatureTipState();
}

class _AppFeatureTipState extends State<AppFeatureTip> {
  final LayerLink _link = LayerLink();
  OverlayEntry? _entry;
  String? _accountUuid;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    _scheduleCheck();
  }

  @override
  void didUpdateWidget(covariant AppFeatureTip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled != widget.enabled ||
        oldWidget.requireOnboardingCompleted !=
            widget.requireOnboardingCompleted) {
      if (!widget.enabled) {
        _removeEntry();
      } else {
        _scheduleCheck();
      }
    }
  }

  @override
  void dispose() {
    _removeEntry();
    super.dispose();
  }

  void _scheduleCheck() {
    if (!widget.enabled) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_maybeShow());
    });
  }

  Future<void> _maybeShow() async {
    if (!mounted || !widget.enabled || _entry != null || _checking) return;
    _checking = true;
    try {
      if (widget.requireOnboardingCompleted) {
        final completed = await OnboardingPreference.isCompleted();
        if (!completed) return;
      }
      final accountUuid = await TokenStore().readAccountUuid();
      final seen = await FeatureTipPreference.hasSeen(
        accountUuid,
        widget.tipId,
      );
      if (!mounted || !widget.enabled || seen) return;
      if (ModalRoute.of(context)?.isCurrent != true) return;
      _accountUuid = accountUuid;
      _show();
    } finally {
      _checking = false;
    }
  }

  void _show() {
    final overlay = Overlay.of(context, rootOverlay: true);
    final entry = OverlayEntry(builder: _buildBubble);
    _entry = entry;
    overlay.insert(entry);
    setState(() {});
  }

  Widget _buildBubble(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final above = widget.placement == AppFeatureTipPlacement.above;
    final availableWidth =
        MediaQuery.sizeOf(context).width - AppTheme.pagePadding * 2;
    final bubbleWidth = availableWidth < 300 ? availableWidth : 300.0;

    // The Stack keeps this overlay entry shrink-wrapped to the bubble. Without
    // it the entry is laid out full-screen and would swallow taps meant for
    // the page underneath.
    return Stack(
      children: [
        CompositedTransformFollower(
          link: _link,
          showWhenUnlinked: false,
          targetAnchor: above ? Alignment.topCenter : Alignment.bottomCenter,
          followerAnchor: above ? Alignment.bottomCenter : Alignment.topCenter,
          offset: Offset(
            0,
            above ? -AppTheme.spacingSmall : AppTheme.spacingSmall,
          ),
          child: Material(
            color: Colors.transparent,
            child: SizedBox(
              width: bubbleWidth,
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 12, 12, 6),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: colorScheme.outlineVariant.withValues(alpha: 0.9),
                    width: 0.8,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: colorScheme.shadow.withValues(alpha: 0.12),
                      blurRadius: 18,
                      spreadRadius: -6,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      widget.message,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface,
                        height: 1.4,
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => _dismiss(markSeen: true),
                        child: const Text('知道了'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _dismiss({required bool markSeen}) {
    final accountUuid = _accountUuid;
    _removeEntry();
    if (markSeen) {
      unawaited(FeatureTipPreference.markSeen(accountUuid, widget.tipId));
    }
    if (mounted) setState(() {});
  }

  void _removeEntry() {
    _entry?.remove();
    _entry = null;
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _link,
      child: Listener(
        behavior: HitTestBehavior.deferToChild,
        onPointerDown: (_) {
          if (_entry != null) {
            _dismiss(markSeen: true);
          }
        },
        child: widget.child,
      ),
    );
  }
}
