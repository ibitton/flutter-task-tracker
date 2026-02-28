import 'package:flutter/material.dart';
import '../../../../domain/tasks/task.dart';

/// Animated list item wrapper that handles insert/remove animations.
/// 
/// Usage:
/// ```dart
/// AnimatedTaskItem(
///   task: task,
///   index: index,
///   onRemove: () { /* handle remove */ },
///   child: TaskListItem(...),
/// )
/// ```
class AnimatedTaskItem extends StatefulWidget {
  final Task task;
  final int index;
  final Widget child;
  final VoidCallback? onRemove;

  const AnimatedTaskItem({
    super.key,
    required this.task,
    required this.index,
    required this.child,
    this.onRemove,
  });

  @override
  State<AnimatedTaskItem> createState() => _AnimatedTaskItemState();
}

class _AnimatedTaskItemState extends State<AnimatedTaskItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> animateOut() async {
    await _controller.reverse();
    widget.onRemove?.call();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final value = _animation.value;
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 20),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Animated checkmark that scales and bounces on completion.
class AnimatedCompletionCheck extends StatefulWidget {
  final bool isCompleted;
  final VoidCallback? onComplete;
  final Color? color;

  const AnimatedCompletionCheck({
    super.key,
    required this.isCompleted,
    this.onComplete,
    this.color,
  });

  @override
  State<AnimatedCompletionCheck> createState() => _AnimatedCompletionCheckState();
}

class _AnimatedCompletionCheckState extends State<AnimatedCompletionCheck>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.3), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 1.3, end: 1.0), weight: 1),
    ]).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    ));

    if (widget.isCompleted) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(AnimatedCompletionCheck oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isCompleted && !oldWidget.isCompleted) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = widget.color ?? theme.colorScheme.primary;

    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: widget.isCompleted ? _scaleAnimation.value : 1.0,
          child: IconButton(
            icon: Icon(
              widget.isCompleted ? Icons.check_circle : Icons.circle_outlined,
              color: widget.isCompleted ? color : theme.colorScheme.outline,
            ),
            onPressed: widget.onComplete,
          ),
        );
      },
    );
  }
}

/// Slide transition for page navigation.
class SlidePageTransition extends PageRouteBuilder {
  final Widget child;

  SlidePageTransition({required this.child})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => child,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(1.0, 0.0);
            const end = Offset.zero;
            const curve = Curves.easeInOutCubic;

            var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
            var offsetAnimation = animation.drive(tween);

            return SlideTransition(
              position: offsetAnimation,
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 300),
        );
}

/// Fade transition wrapper for smooth element appearance.
class FadeTransitionWrapper extends StatelessWidget {
  final Widget child;
  final Duration duration;

  const FadeTransitionWrapper({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 200),
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: duration,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: child,
        );
      },
      child: child,
    );
  }
}
