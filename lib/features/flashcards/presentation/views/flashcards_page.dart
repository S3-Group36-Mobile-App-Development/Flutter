import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zenmind/core/theme/app_colors.dart';
import 'package:zenmind/features/flashcards/domain/entities/flashcard_tema.dart';

import '../viewmodels/flashcard_view_model.dart';
import 'tema_detail_page.dart';

class FlashcardsPage extends StatefulWidget {
  final FlashcardViewModel viewModel;

  const FlashcardsPage({super.key, required this.viewModel});

  @override
  State<FlashcardsPage> createState() => _FlashcardsPageState();
}

class _FlashcardsPageState extends State<FlashcardsPage> {
  late final FlashcardViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = widget.viewModel;
    _viewModel.initialize();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _openTema(FlashcardTema tema) {
    return Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TemaDetailPage(temaId: tema.id, viewModel: _viewModel),
      ),
    );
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
          listenable: _viewModel,
          builder: (context, _) {
            if (_viewModel.isLoading && _viewModel.temas.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.clay),
              );
            }

            return Column(
              children: [
                const SizedBox(height: 8),
                Text(
                  'F L A S H C A R D S',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.shortStack(
                    fontSize: 18,
                    color: AppColors.coffe,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Elige un grupo y descárgalo para tenerlo a mano',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.livvic(
                    fontSize: 14,
                    color: AppColors.coffe,
                  ),
                ),
                const SizedBox(height: 12),
                if (!_viewModel.isOnline) _buildOfflineBanner(),
                if (_viewModel.message != null) _buildMessageBanner(),
                Expanded(child: _buildList()),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildList() {
    final temas = _viewModel.temas;

    if (temas.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      color: AppColors.clay,
      onRefresh: _viewModel.load,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        itemCount: temas.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) => _buildTemaCard(temas[index]),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.style_rounded, size: 56, color: AppColors.clay),
            const SizedBox(height: 16),
            Text(
              'No hay grupos disponibles.\n'
              'Conéctate a internet para descargarlos.',
              textAlign: TextAlign.center,
              style: GoogleFonts.livvic(fontSize: 15, color: AppColors.coffe),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTemaCard(FlashcardTema tema) {
    final isSaved = _viewModel.isSaved(tema.id);

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => _openTema(tema),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.peach.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.clay.withValues(alpha: 0.4)),
        ),
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              height: 46,
              width: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.clay.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                tema.iconType == 'heart'
                    ? Icons.favorite_rounded
                    : Icons.menu_book_rounded,
                color: AppColors.coffe,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tema.titulo,
                    style: GoogleFonts.shortStack(
                      fontSize: 17,
                      color: AppColors.coffe,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${tema.categoria} · ${tema.cardsCount} tarjetas',
                    style: GoogleFonts.livvic(
                      fontSize: 13,
                      color: AppColors.coffe,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            _buildSaveControl(tema, isSaved),
          ],
        ),
      ),
    );
  }

  Widget _buildSaveControl(FlashcardTema tema, bool isSaved) {
    if (isSaved) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 32,
            width: 32,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.clay,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check, size: 20, color: AppColors.ivory),
          ),
          const SizedBox(height: 4),
          Text(
            'Descargado',
            style: GoogleFonts.livvic(fontSize: 11, color: AppColors.coffe),
          ),
        ],
      );
    }

    return IconButton(
      onPressed: () => _viewModel.toggleSaved(tema),
      icon: const Icon(Icons.download_rounded, color: AppColors.coffe),
      tooltip: 'Descargar grupo',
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
              'Sin conexión. Solo se muestran los grupos que tienes descargados.',
              style: GoogleFonts.livvic(fontSize: 13, color: AppColors.coffe),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBanner() {
    final hasError = _viewModel.hasError;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: hasError ? Colors.red : AppColors.clay),
        color: hasError
            ? Colors.red.withValues(alpha: 0.08)
            : AppColors.peach.withValues(alpha: 0.4),
      ),
      child: Row(
        children: [
          Icon(
            hasError ? Icons.error_outline : Icons.info_outline,
            color: hasError ? Colors.red : AppColors.coffe,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _viewModel.message!,
              style: GoogleFonts.livvic(fontSize: 13, color: AppColors.coffe),
            ),
          ),
        ],
      ),
    );
  }
}
