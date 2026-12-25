import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/student.dart';
import 'id_card_back.dart';
import 'id_card_front.dart';
import 'id_card_surface.dart';
import 'lanyard.dart';

class HangingIdCard extends StatefulWidget {
  const HangingIdCard({super.key, required this.student});

  final Student student;

  @override
  State<HangingIdCard> createState() => _HangingIdCardState();
}

class _HangingIdCardState extends State<HangingIdCard>
    with TickerProviderStateMixin {
  static const _lanyardHeight = 74.0;
  static const _cardOverlap = 24.0;

  late final _flip = AnimationController.unbounded(vsync: this);
  late final _swing = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_swing.isDismissed && !MediaQuery.disableAnimationsOf(context)) {
      _swing.forward();
    }
  }

  @override
  void dispose() {
    _flip.dispose();
    _swing.dispose();
    super.dispose();
  }

  void _turnTo(double side) {
    HapticFeedback.lightImpact();
    _flip.animateTo(
      side,
      duration: const Duration(milliseconds: 620),
      curve: Curves.easeOutCubic,
    );
  }

  void _handleDrag(DragUpdateDetails details) {
    _flip.value += details.primaryDelta! / IdCardSurface.size.width;
  }

  void _handleDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final nudge = velocity.abs() > 400 ? velocity.sign * 0.4 : 0;
    _turnTo((_flip.value + nudge).roundToDouble());
  }

  double get _swingAngle {
    final time = _swing.value;
    if (_swing.isCompleted || _swing.isDismissed) return 0;
    return 0.11 * math.exp(-4 * time) * math.cos(time * math.pi * 5);
  }

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: MediaQuery.withNoTextScaling(
        child: Semantics(
          button: true,
          label: 'Student ID card. Tap to turn it over.',
          child: GestureDetector(
            onTap: () => _turnTo(_flip.value.roundToDouble() + 1),
            onHorizontalDragStart: (_) => _flip.stop(),
            onHorizontalDragUpdate: _handleDrag,
            onHorizontalDragEnd: _handleDragEnd,
            child: AnimatedBuilder(
              animation: Listenable.merge([_flip, _swing]),
              builder: (context, _) => Transform.rotate(
                angle: _swingAngle,
                alignment: Alignment.topCenter,
                child: _buildLanyardAndCard(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSheen(double strength) {
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            begin: Alignment(-2.4 + strength * 3, -1),
            end: Alignment(-0.4 + strength * 3, 1),
            colors: [
              Colors.white.withValues(alpha: 0),
              Colors.white.withValues(alpha: 0.35 * strength),
              Colors.white.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLanyardAndCard() {
    final angle = _flip.value * math.pi;
    final showsFront = math.cos(angle) >= 0;

    return SizedBox(
      width: IdCardSurface.size.width,
      height: IdCardSurface.size.height + _lanyardHeight - _cardOverlap,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            bottom: 0,
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0011)
                ..rotateY(showsFront ? angle : angle + math.pi),
              child: Stack(
                children: [
                  showsFront
                      ? IdCardFront(student: widget.student)
                      : IdCardBack(student: widget.student),
                  Positioned.fill(child: _buildSheen(math.sin(angle).abs())),
                ],
              ),
            ),
          ),
          const Lanyard(height: _lanyardHeight),
        ],
      ),
    );
  }
}
