
import 'dart:async';

import 'package:flutter/material.dart' hide Text;
import 'package:nutriverse/core/l10n.dart';
import 'package:nutriverse/features/home/shell.dart';

class NutriAssistant extends StatefulWidget {
  final int currentTabIndex;

  const NutriAssistant({
    super.key,
    required this.currentTabIndex,
  });

  @override
  State<NutriAssistant> createState() => _NutriAssistantState();
}

class _NutriAssistantState extends State<NutriAssistant>
    with SingleTickerProviderStateMixin {
  /// How often Nutri pops up (also the wait before the very first popup).
  static const Duration _popupEvery = Duration(minutes: 5);

  Timer? _popupTimer;
  Timer? _hideTimer;

  late final AnimationController _animationController;

  bool _isVisible = false;

  int _questionIndex = 0;

  final List<String> _questions = [
    'Have you had enough water today? 💧',
    'Looking for a healthy meal idea?',
    'Want to discover something nutritious?',
    'Need help reaching your protein goals?',
    'What are you craving today? 🥑',
    'Want me to help plan your next meal?',
  ];

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    if (widget.currentTabIndex != 2) {
      _scheduleNextPopup(_popupEvery);
    }
  }

  void _scheduleNextPopup(Duration delay) {
    _popupTimer?.cancel();

    if (widget.currentTabIndex == 2) return;

    _popupTimer = Timer(delay, () {
      if (!mounted || widget.currentTabIndex == 2) return;

      setState(() {
        _isVisible = true;
      });

      _animationController.forward(from: 0);

      _hideTimer?.cancel();

      _hideTimer = Timer(const Duration(seconds: 8), () {
        if (!mounted) return;
        _hidePopup();
      });
    });
  }

  void _hidePopup() {
    _animationController.reverse().then((_) {
      if (!mounted) return;

      setState(() {
        _isVisible = false;
        _questionIndex =
            (_questionIndex + 1) % _questions.length;
      });

      _scheduleNextPopup(_popupEvery);
    });
  }

  void _openChat() {
    _popupTimer?.cancel();
    _hideTimer?.cancel();

    setState(() {
      _isVisible = false;
    });

    tabIndex.value = 2;
  }

  void _closePopup() {
    _hideTimer?.cancel();
    _popupTimer?.cancel();

    setState(() {
      _isVisible = false;
      _questionIndex =
          (_questionIndex + 1) % _questions.length;
    });

    _scheduleNextPopup(_popupEvery);
  }

  @override
  void didUpdateWidget(covariant NutriAssistant oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.currentTabIndex == 2) {
      _popupTimer?.cancel();
      _hideTimer?.cancel();

      if (_isVisible) {
        setState(() {
          _isVisible = false;
        });
      }
    } else if (oldWidget.currentTabIndex == 2) {
      _scheduleNextPopup(_popupEvery);
    }
  }

  @override
  void dispose() {
    _popupTimer?.cancel();
    _hideTimer?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Nutri is completely invisible unless it is popping up.
    if (!_isVisible || widget.currentTabIndex == 2) {
      return const SizedBox.shrink();
    }

    return FadeTransition(
      opacity: _animationController,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.3),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeOutBack,
          ),
        ),
        child: SizedBox(
          width: 245,
          height: 180,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomRight,
            children: [
              // Question bubble
              Positioned(
                right: 0,
                bottom: 105,
                child: GestureDetector(
                  onTap: _openChat,
                  child: Container(
                    width: 220,
                    padding: const EdgeInsets.fromLTRB(
                      14, 13, 32, 13,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: const Color(0xFF396C03),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _questions[_questionIndex],
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme.onSurface,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          'Tap Nutri to chat!',
                          style: TextStyle(
                            color: Color(0xFF396C03),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Close button
              Positioned(
                right: 0,
                top: 0,
                child: GestureDetector(
                  onTap: _closePopup,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 5,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.close,
                      size: 16,
                    ),
                  ),
                ),
              ),

              // Full-body mascot image, without a button or circle.
              Positioned(
                right: 12,
                bottom: 0,
                child: GestureDetector(
                  onTap: _openChat,
                  child: Image.asset(
                    'assets/images/nutri_mascot.png',
                    width: 100,
                    height: 115,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
