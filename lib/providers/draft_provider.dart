import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

import '../models/draft_listing_model.dart';
import '../repositories/local_draft_repository.dart';
import '../services/local_cache_service.dart';

typedef DraftSyncHandler = Future<void> Function(DraftListingModel draft);

class DraftProvider extends ChangeNotifier {
  DraftProvider({
    LocalDraftRepository? repository,
    LocalCacheService? cacheService,
    Connectivity? connectivity,
    this._syncHandler,
  })  : _repository = repository ?? LocalDraftRepository(),
        _cacheService = cacheService ?? LocalCacheService.instance,
        _connectivity = connectivity ?? Connectivity();

  final LocalDraftRepository _repository;
  final LocalCacheService _cacheService;
  final Connectivity _connectivity;
  DraftSyncHandler? _syncHandler;

  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  List<DraftListingModel> _drafts = [];
  bool _isInitialized = false;
  bool _isLoading = false;
  bool _isSyncing = false;
  bool _isBatchSyncing = false;
  bool _isOffline = false;
  bool _isFromCache = false;
  bool _isDisposed = false;
  String? _syncingDraftId;
  String? _errorMessage;

  List<DraftListingModel> get drafts => List.unmodifiable(_drafts);
  int get pendingCount => _drafts.where((draft) => draft.isPending).length;
  int get failedCount => _drafts.where((draft) => draft.isFailed).length;
  bool get isLoading => _isLoading;
  bool get isSyncing => _isSyncing || _isBatchSyncing;
  bool get isOffline => _isOffline;
  bool get isFromCache => _isFromCache;
  String? get syncingDraftId => _syncingDraftId;
  String? get errorMessage => _errorMessage;

  void setSyncHandler(DraftSyncHandler? handler) {
    _syncHandler = handler;
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    _safeNotify();
  }

  bool _isDisconnected(List<ConnectivityResult> results) {
    return results.isEmpty ||
        results.every((result) => result == ConnectivityResult.none);
  }

  void _safeNotify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  Future<void> initialize() async {
    if (_isInitialized) return;
    _isInitialized = true;

    await loadDrafts();

    try {
      final initialResults = await _connectivity.checkConnectivity();
      _isOffline = _isDisconnected(initialResults);
      _safeNotify();
    } catch (_) {
      _isOffline = false;
    }

    _connectivitySubscription?.cancel();
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      (results) {
        final wasOffline = _isOffline;
        final nowOffline = _isDisconnected(results);
        _isOffline = nowOffline;
        _safeNotify();

        if (wasOffline && !nowOffline && pendingCount > 0) {
          unawaited(syncPendingDrafts());
        }
      },
    );
  }

  Future<void> loadDrafts() async {
    _isLoading = true;
    _errorMessage = null;
    _safeNotify();

    try {
      if (kIsWeb) {
        _drafts = await _cacheService.getDrafts();
        _isFromCache = true;
      } else {
        try {
          _drafts = await _repository.getDrafts();
          if (_drafts.isNotEmpty) {
            await _cacheService.saveDrafts(_drafts);
            _isFromCache = false;
          } else {
            final cached = await _cacheService.getDrafts();
            if (cached.isNotEmpty) {
              _drafts = cached;
              _isFromCache = true;
            } else {
              _isFromCache = false;
            }
          }
        } catch (_) {
          _drafts = await _cacheService.getDrafts();
          _isFromCache = true;
        }
      }
    } catch (_) {
      _errorMessage = 'Gagal memuat draft lokal.';
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  Future<bool> saveDraft(DraftListingModel draft) async {
    _errorMessage = null;
    try {
      final updatedDraft = draft.copyWith(
        updatedAt: DateTime.now(),
        syncStatus: DraftSyncStatus.pending,
        clearErrorMessage: true,
      );
      if (!kIsWeb) {
        try {
          await _repository.saveDraft(updatedDraft);
          _drafts = await _repository.getDrafts();
        } catch (_) {
          _upsertInMemory(updatedDraft);
        }
      } else {
        _upsertInMemory(updatedDraft);
      }
      await _cacheService.saveDrafts(_drafts);
      _safeNotify();
      return true;
    } catch (_) {
      _errorMessage = 'Gagal menyimpan draft lokal.';
      _safeNotify();
      return false;
    }
  }

  Future<bool> deleteDraft(String localId) async {
    _errorMessage = null;
    try {
      if (!kIsWeb) {
        try {
          await _repository.deleteDraft(localId);
          _drafts = await _repository.getDrafts();
        } catch (_) {
          _drafts = _drafts.where((d) => d.localId != localId).toList();
        }
      } else {
        _drafts = _drafts.where((d) => d.localId != localId).toList();
      }
      await _cacheService.saveDrafts(_drafts);
      _safeNotify();
      return true;
    } catch (_) {
      _errorMessage = 'Gagal menghapus draft lokal.';
      _safeNotify();
      return false;
    }
  }

  void _upsertInMemory(DraftListingModel draft) {
    final next = _drafts.where((d) => d.localId != draft.localId).toList();
    next.add(draft);
    next.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    _drafts = next;
  }

  Future<bool> syncDraft(String localId) async {
    final handler = _syncHandler;
    if (handler == null) {
      _errorMessage = 'Layanan sinkronisasi belum dihubungkan.';
      _safeNotify();
      return false;
    }

    if (_isOffline) {
      _errorMessage =
          'Koneksi masih offline. Hubungkan internet untuk mengirim draft.';
      _safeNotify();
      return false;
    }

    final targetIndex = _drafts.indexWhere((d) => d.localId == localId);
    if (targetIndex == -1) return false;

    final target = _drafts[targetIndex];
    _syncingDraftId = localId;
    _isSyncing = true;
    _errorMessage = null;
    _safeNotify();

    try {
      await handler(target);
      if (!kIsWeb) {
        try {
          await _repository.deleteDraft(localId);
          _drafts = await _repository.getDrafts();
        } catch (_) {
          _drafts = _drafts.where((d) => d.localId != localId).toList();
        }
      } else {
        _drafts = _drafts.where((d) => d.localId != localId).toList();
      }
      await _cacheService.saveDrafts(_drafts);
      return true;
    } catch (_) {
      const failureMessage =
          'Gagal mengunggah draft. Periksa koneksi lalu coba lagi.';
      final failedDraft = target.copyWith(
        syncStatus: DraftSyncStatus.failed,
        errorMessage: failureMessage,
        updatedAt: DateTime.now(),
      );
      if (!kIsWeb) {
        try {
          await _repository.updateSyncStatus(
            localId,
            status: DraftSyncStatus.failed,
            errorMessage: failureMessage,
          );
          _drafts = await _repository.getDrafts();
        } catch (_) {
          _upsertInMemory(failedDraft);
        }
      } else {
        _upsertInMemory(failedDraft);
      }
      await _cacheService.saveDrafts(_drafts);
      _errorMessage = failureMessage;
      return false;
    } finally {
      _syncingDraftId = null;
      _isSyncing = false;
      _safeNotify();
    }
  }

  Future<void> syncPendingDrafts() async {
    if (_isBatchSyncing || _isSyncing || _isOffline || _syncHandler == null) {
      return;
    }

    final pendingDrafts = _drafts.where((draft) => draft.isPending).toList();
    if (pendingDrafts.isEmpty) return;

    _isBatchSyncing = true;
    try {
      for (final draft in pendingDrafts) {
        if (_isOffline || _isDisposed) break;
        await syncDraft(draft.localId);
      }
    } finally {
      _isBatchSyncing = false;
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _connectivitySubscription?.cancel();
    super.dispose();
  }
}
