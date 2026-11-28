import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zenmind/core/theme/app_colors.dart';
import 'package:zenmind/features/breathing/breathing_factory.dart';
import 'package:zenmind/features/breathing/presentation/views/breathing_page.dart';
import 'package:zenmind/features/games/game_factory.dart';
import 'package:zenmind/features/games/presentation/views/bubble_game_page.dart';
import 'package:zenmind/features/panic/panic_factory.dart';
import 'package:zenmind/features/panic/presentation/views/panic_page.dart';
import 'package:zenmind/features/support/support_factory.dart';
import 'package:zenmind/features/support/presentation/views/support_page.dart';
import 'package:zenmind/features/protocols/protocol_factory.dart';
import 'package:zenmind/features/protocols/presentation/views/protocols_page.dart';
import 'package:zenmind/features/flashcards/flashcard_factory.dart';
import 'package:zenmind/features/flashcards/presentation/views/flashcards_page.dart';
import 'package:zenmind/core/services/telemetry_service.dart';

class HomeButtons extends StatelessWidget {
  final bool isAuthenticated;
  final String? usuarioId;
  final TelemetryService _telemetry = TelemetryService();

  HomeButtons({super.key, this.isAuthenticated = false, this.usuarioId});

  void _registrarUso(String boton) {
    _telemetry.registrarUsoBoton(boton: boton, usuarioId: usuarioId);
  }

  Future<void> _openGame(BuildContext context) async {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
      const Center(child: CircularProgressIndicator(color: AppColors.clay)),
    );

    final viewModel = await buildGameViewModel();

    if (!context.mounted) return;
    Navigator.of(context).pop();

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BubbleGamePage(
          viewModel: viewModel,
          isAuthenticated: isAuthenticated,
        ),
      ),
    );
  }

  Future<void> _openProtocols(BuildContext context) async {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
      const Center(child: CircularProgressIndicator(color: AppColors.clay)),
    );

    final viewModel = await buildProtocolViewModel();

    if (!context.mounted) return;
    Navigator.of(context).pop();

    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ProtocolsPage(viewModel: viewModel)),
    );
  }

  Future<void> _openSupport(BuildContext context) async {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          const Center(child: CircularProgressIndicator(color: AppColors.clay)),
    );

    final viewModel = await buildSupportViewModel();

    if (!context.mounted) return;
    Navigator.of(context).pop();

    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => SupportPage(viewModel: viewModel)),
    );
  }

  Future<void> _openPanic(BuildContext context) async {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          const Center(child: CircularProgressIndicator(color: AppColors.clay)),
    );

    final viewModel = await buildPanicViewModel();

    if (!context.mounted) return;
    Navigator.of(context).pop();

    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => PanicPage(viewModel: viewModel)));
  }

  Future<void> _openFlashcards(BuildContext context) async {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          const Center(child: CircularProgressIndicator(color: AppColors.clay)),
    );

    final viewModel = await buildFlashcardViewModel();

    if (!context.mounted) return;
    Navigator.of(context).pop();

    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => FlashcardsPage(viewModel: viewModel)),
    );
  }

  Future<void> _openBreathing(BuildContext context) async {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
      const Center(child: CircularProgressIndicator(color: AppColors.clay)),
    );

    final viewModel = await buildBreathingViewModel();

    if (!context.mounted) return;
    Navigator.of(context).pop();

    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => BreathingPage(viewModel: viewModel)),
    );
  }

  // Micro-optimización: el área de la imagen en cada botón mide ~122 x 110
  // px lógicos, pero los PNG miden hasta 1347 px. Con cacheWidth/cacheHeight
  // Flutter decodifica cada imagen al tamaño en pantalla y no a su tamaño
  // original. Las horizontales se limitan por ancho y las cuadradas o
  // verticales por alto.
  static const double _anchoLogicoImagen = 130;
  static const double _altoLogicoImagen = 110;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final anchoImagen = (_anchoLogicoImagen * dpr).round();
    final altoImagen = (_altoLogicoImagen * dpr).round();

    return Column(
      children: [
        const SizedBox(height: 30),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Column(
              children: [
                SizedBox(
                  child: ElevatedButton(
                    onPressed: () {
                      _registrarUso('home_panico');
                      _openPanic(context);
                    },
                    style: ElevatedButton.styleFrom(
                      fixedSize: const Size(170, 170),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      backgroundColor: AppColors.clay,
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: Image.asset(
                            'lib/core/assets/images/panic_button.png',
                            fit: BoxFit.contain,
                            cacheHeight: altoImagen,
                          ),
                        ),
                        const SizedBox(height: 8),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'P Á N I C O',
                            style: GoogleFonts.shortStack(
                              fontSize: 12,
                              letterSpacing: 2,
                              color: AppColors.coffe,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  child: ElevatedButton(
                    onPressed: () {
                      _registrarUso('home_apoyo');
                      _openSupport(context);
                    },
                    style: ElevatedButton.styleFrom(
                      fixedSize: const Size(170, 170),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      backgroundColor: AppColors.leucal,
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: Image.asset(
                            'lib/core/assets/images/support_button.png',
                            fit: BoxFit.contain,
                            cacheWidth: anchoImagen,
                          ),
                        ),
                        const SizedBox(height: 8),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'A P O Y O',
                            style: GoogleFonts.shortStack(
                              fontSize: 12,
                              letterSpacing: 2,
                              color: AppColors.coffe,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  child: ElevatedButton(
                    onPressed: () {
                      _registrarUso('home_flashcards');
                      _openFlashcards(context);
                    },
                    style: ElevatedButton.styleFrom(
                      fixedSize: const Size(170, 170),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      backgroundColor: AppColors.clay,
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: Image.asset(
                            'lib/core/assets/images/flashcards_button.png',
                            fit: BoxFit.contain,
                            cacheWidth: anchoImagen,
                          ),
                        ),
                        const SizedBox(height: 8),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'F L A S H C A R D S',
                            style: GoogleFonts.shortStack(
                              fontSize: 18,
                              letterSpacing: 2,
                              color: AppColors.coffe,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 20),
            Column(
              children: [
                SizedBox(
                  child: ElevatedButton(
                    onPressed: () {
                      _registrarUso('home_respira');
                      _openBreathing(context);
                    },
                    style: ElevatedButton.styleFrom(
                      fixedSize: const Size(170, 170),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      backgroundColor: AppColors.leucal,
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: Image.asset(
                            'lib/core/assets/images/breathing_button.png',
                            fit: BoxFit.contain,
                            cacheHeight: altoImagen,
                          ),
                        ),
                        const SizedBox(height: 8),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'R E S P I R A',
                            style: GoogleFonts.shortStack(
                              fontSize: 12,
                              letterSpacing: 2,
                              color: AppColors.coffe,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  child: ElevatedButton(
                    onPressed: () {
                      _registrarUso('home_protocolos');
                      _openProtocols(context);
                    },
                    style: ElevatedButton.styleFrom(
                      fixedSize: const Size(170, 170),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      backgroundColor: AppColors.clay,
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: Image.asset(
                            'lib/core/assets/images/protocols_button.png',
                            fit: BoxFit.contain,
                            cacheHeight: altoImagen,
                          ),
                        ),
                        const SizedBox(height: 8),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'P R O T O C O L O S',
                            style: GoogleFonts.shortStack(
                              fontSize: 18,
                              letterSpacing: 2,
                              color: AppColors.coffe,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  child: ElevatedButton(
                    onPressed: () {
                      _registrarUso('home_juegos');
                      _openGame(context);
                    },
                    style: ElevatedButton.styleFrom(
                      fixedSize: const Size(170, 170),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      backgroundColor: AppColors.leucal,
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: Image.asset(
                            'lib/core/assets/images/games_button.png',
                            fit: BoxFit.contain,
                            cacheWidth: anchoImagen,
                          ),
                        ),
                        const SizedBox(height: 8),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'J U E G O S',
                            style: GoogleFonts.shortStack(
                              fontSize: 12,
                              letterSpacing: 2,
                              color: AppColors.coffe,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
