// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class AppLoading extends StatefulWidget {
  final double size;
  final VoidCallback? onFinished;

  const AppLoading({
    super.key,
    this.size = 300,
    this.onFinished,
  });

  @override
  State<AppLoading> createState() => AppLoadingState();
}

class AppLoadingState extends State<AppLoading>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fadeController;

  static const _displayDuration = Duration(seconds: 2);
  static const _fadeDuration = Duration(milliseconds: 450);

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      vsync: this,
      duration: _fadeDuration,
      value: 1.0,
    );

    if (widget.onFinished != null) {
      _startSequence();
    }
  }

  Future<void> _startSequence() async {
    await Future.delayed(_displayDuration);

    if (!mounted) return;

    await _fadeController.reverse();

    if (!mounted) return;

    widget.onFinished?.call();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeController,
      child: Container(
        color: Colors.white,
        child: Center(
          child: Image.asset(
            'assets/yd-logo-preloader.gif',
            width: widget.size,
            height: widget.size,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}