import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zenmind/core/theme/app_colors.dart';
import 'package:zenmind/features/flashcards/domain/entities/flashcard.dart';

class FlippableCard extends StatefulWidget {
  final Flashcard flashcard;

  const FlippableCard({super.key, required this.flashcard});

  @override
  State<FlippableCard> createState() => _FlippableCardState();
}

class _FlippableCardState extends State<FlippableCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void didUpdateWidget(covariant FlippableCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.flashcard.id != widget.flashcard.id) {
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _flip() {
    if (_controller.isAnimating) return;
    if (_controller.value < 0.5) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _flip,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, _) {
          final angle = _animation.value * math.pi;
          final isBack = angle > math.pi / 2;

          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(angle),
            child: isBack
                ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()..rotateY(math.pi),
                    child: _buildFace(
                      texto: widget.flashcard.contenido,
                      esReverso: true,
                    ),
                  )
                : _buildFace(texto: widget.flashcard.titulo, esReverso: false),
          );
        },
      ),
    );
  }

  Widget _buildFace({required String texto, required bool esReverso}) {
    final fuente = widget.flashcard.fuente;

    return Container(
      decoration: BoxDecoration(
        color: esReverso
            ? AppColors.leucal.withValues(alpha: 0.9)
            : AppColors.peach.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.clay.withValues(alpha: 0.5)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                child: Text(
                  texto,
                  textAlign: TextAlign.center,
                  style: esReverso
                      ? GoogleFonts.livvic(
                          fontSize: 17,
                          height: 1.5,
                          color: AppColors.coffe,
                        )
                      : GoogleFonts.shortStack(
                          fontSize: 22,
                          color: AppColors.coffe,
                        ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (esReverso && fuente != null && fuente.isNotEmpty)
            Text(
              'Fuente: $fuente',
              textAlign: TextAlign.center,
              style: GoogleFonts.livvic(
                fontSize: 12,
                fontStyle: FontStyle.italic,
                color: AppColors.coffe,
              ),
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.touch_app_outlined,
                  size: 16,
                  color: AppColors.coffe.withValues(alpha: 0.7),
                ),
                const SizedBox(width: 6),
                Text(
                  'Toca para girar',
                  style: GoogleFonts.livvic(
                    fontSize: 12,
                    color: AppColors.coffe.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
