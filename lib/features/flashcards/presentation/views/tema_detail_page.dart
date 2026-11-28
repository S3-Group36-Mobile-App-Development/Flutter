import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zenmind/core/theme/app_colors.dart';
import 'package:zenmind/features/flashcards/domain/entities/flashcard.dart';
import 'package:zenmind/features/flashcards/domain/entities/flashcard_tema.dart';

import '../viewmodels/flashcard_view_model.dart';
import '../widgets/flippable_card.dart';

class TemaDetailPage extends StatefulWidget {
  final String temaId;
  final FlashcardViewModel viewModel;

  const TemaDetailPage({
    super.key,
    required this.temaId,
    required this.viewModel,
  });

  @override
  State<TemaDetailPage> createState() => _TemaDetailPageState();
}

class _TemaDetailPageState extends State<TemaDetailPage> {
  final PageController _pageController = PageController(viewportFraction: 0.86);
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    widget.viewModel.loadCards(widget.temaId);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  FlashcardTema? get _tema {
    for (final tema in widget.viewModel.temas) {
      if (tema.id == widget.temaId) return tema;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(
        backgroundColor: AppColors.ivory,
        foregroundColor: AppColors.coffe,
        title: Text('Volver', style: GoogleFonts.shortStack(fontSize: 18)),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.viewModel,
          builder: (context, _) {
            final tema = _tema;
            final cards = widget.viewModel.cardsOf(widget.temaId);

            return Column(
              children: [
                const SizedBox(height: 8),
                Text(
                  tema?.titulo ?? 'Grupo',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.shortStack(
                    fontSize: 20,
                    color: AppColors.coffe,
                  ),
                ),
                if (tema != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    tema.categoria,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.livvic(
                      fontSize: 14,
                      color: AppColors.coffe,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                if (!widget.viewModel.isOnline) _buildOfflineBanner(),
                Expanded(
                  child: widget.viewModel.isLoadingCards && cards.isEmpty
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.clay,
                          ),
                        )
                      : _buildCards(cards),
                ),
                if (tema != null) _buildSaveButton(tema),
                const SizedBox(height: 16),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildCards(List<Flashcard> cards) {
    if (cards.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Este grupo no tiene tarjetas disponibles sin conexión.\n'
            'Descárgalo o conéctate a internet.',
            textAlign: TextAlign.center,
            style: GoogleFonts.livvic(fontSize: 15, color: AppColors.coffe),
          ),
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            itemCount: cards.length,
            onPageChanged: (index) => setState(() => _currentIndex = index),
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 16,
                ),
                child: FlippableCard(flashcard: cards[index]),
              );
            },
          ),
        ),
        _buildIndicator(cards.length),
      ],
    );
  }

  Widget _buildIndicator(int total) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 4),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (int i = 0; i < total; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  height: 8,
                  width: i == _currentIndex ? 20 : 8,
                  decoration: BoxDecoration(
                    color: i == _currentIndex
                        ? AppColors.clay
                        : AppColors.clay.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${_currentIndex + 1} de $total',
            style: GoogleFonts.livvic(fontSize: 12, color: AppColors.coffe),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton(FlashcardTema tema) {
    final isSaved = widget.viewModel.isSaved(tema.id);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton.icon(
          onPressed: () => widget.viewModel.toggleSaved(tema),
          style: ElevatedButton.styleFrom(
            backgroundColor: isSaved ? AppColors.leucal : AppColors.clay,
            foregroundColor: AppColors.coffe,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon: Icon(
            isSaved ? Icons.check_circle_rounded : Icons.download_rounded,
          ),
          label: Text(
            isSaved ? 'Grupo descargado' : 'Descargar grupo',
            style: GoogleFonts.shortStack(fontSize: 16),
          ),
        ),
      ),
    );
  }

  Widget _buildOfflineBanner() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange),
        color: Colors.orange.withValues(alpha: 0.08),
      ),
      child: Row(
        children: [
          const Icon(Icons.wifi_off, color: Colors.orange),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Sin conexión. Si descargaste este grupo, puedes verlo igual.',
              style: GoogleFonts.livvic(fontSize: 13, color: AppColors.coffe),
            ),
          ),
        ],
      ),
    );
  }
}
