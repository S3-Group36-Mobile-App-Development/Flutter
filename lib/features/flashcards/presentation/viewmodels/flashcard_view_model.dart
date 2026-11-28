import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:zenmind/core/services/conectivity_service.dart';
import 'package:zenmind/features/flashcards/domain/entities/flashcard.dart';
import 'package:zenmind/features/flashcards/domain/entities/flashcard_tema.dart';
import 'package:zenmind/features/flashcards/domain/repositories/flashcard_repository.dart';

class FlashcardViewModel extends ChangeNotifier {
  final FlashcardRepository _repository;
  final ConnectivityService _connectivityService;

  FlashcardViewModel({
    required this._repository,
    required this._connectivityService,
  });

  List<FlashcardTema> _temas = [];
  List<FlashcardTema> get temas => _temas;

  List<String> _savedTemaIds = [];
  List<String> get savedTemaIds => _savedTemaIds;

  final Map<String, List<Flashcard>> _cardsByTema = {};

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isLoadingCards = false;
  bool get isLoadingCards => _isLoadingCards;

  bool _isOnline = false;
  bool get isOnline => _isOnline;

  String? _message;
  String? get message => _message;

  bool _hasError = false;
  bool get hasError => _hasError;

  StreamSubscription<bool>? _connectivitySubscription;
  Timer? _messageTimer;

  bool isSaved(String temaId) => _savedTemaIds.contains(temaId);

  List<Flashcard> cardsOf(String temaId) => _cardsByTema[temaId] ?? const [];

  Future<void> initialize() async {
    try {
      _isOnline = await _connectivityService.isConnected;
    } catch (_) {
      _isOnline = false;
    }

    _connectivitySubscription = _connectivityService.onConnectivityChanged
        .listen(
          _onConnectivityChanged,
          onError: (_) {
            _isOnline = false;
            notifyListeners();
          },
        );

    await load();
  }

  void _onConnectivityChanged(bool connected) {
    final wasOffline = !_isOnline;
    _isOnline = connected;

    if (wasOffline && connected) {
      _message = 'Conexión recuperada. Cargando todos los grupos.';
      _hasError = false;
      _scheduleMessageDismiss();
      load();
    }

    notifyListeners();
  }

  Future<void> load() async {
    if (_isLoading) return;

    _isLoading = true;
    notifyListeners();

    try {
      _temas = await _repository.getTemas();
      _savedTemaIds = await _repository.getSavedTemaIds();
      _hasError = false;
    } catch (e) {
      _message = 'No se pudieron cargar los grupos de flashcards.';
      _hasError = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadCards(String temaId) async {
    _isLoadingCards = true;
    notifyListeners();

    try {
      _cardsByTema[temaId] = await _repository.getCardsByTema(temaId);
      _hasError = false;
    } catch (e) {
      _message = 'No se pudieron cargar las flashcards de este grupo.';
      _hasError = true;
    } finally {
      _isLoadingCards = false;
      notifyListeners();
    }
  }

  Future<void> toggleSaved(FlashcardTema tema) async {
    await _repository.toggleSavedTema(tema);
    _savedTemaIds = await _repository.getSavedTemaIds();

    _message = _savedTemaIds.contains(tema.id)
        ? 'Grupo descargado. Estará disponible sin conexión.'
        : 'Grupo quitado de tus descargas.';
    _hasError = false;
    _scheduleMessageDismiss();

    notifyListeners();
  }

  void _scheduleMessageDismiss() {
    _messageTimer?.cancel();
    _messageTimer = Timer(const Duration(seconds: 10), () {
      _message = null;
      _hasError = false;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _messageTimer?.cancel();
    _connectivitySubscription?.cancel();
    super.dispose();
  }
}
