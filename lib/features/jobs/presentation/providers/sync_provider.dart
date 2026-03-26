import 'package:flutter_riverpod/flutter_riverpod.dart';

// Offline-Sync State
class SyncState {
  final bool isOnline;
  final bool isSyncing;
  final int pendingChanges;
  final String? lastSyncTime;
  final String? syncError;

  SyncState({
    this.isOnline = true,
    this.isSyncing = false,
    this.pendingChanges = 0,
    this.lastSyncTime,
    this.syncError,
  });

  SyncState copyWith({
    bool? isOnline,
    bool? isSyncing,
    int? pendingChanges,
    String? lastSyncTime,
    String? syncError,
  }) =>
      SyncState(
        isOnline: isOnline ?? this.isOnline,
        isSyncing: isSyncing ?? this.isSyncing,
        pendingChanges: pendingChanges ?? this.pendingChanges,
        lastSyncTime: lastSyncTime ?? this.lastSyncTime,
        syncError: syncError ?? this.syncError,
      );
}

class SyncNotifier extends StateNotifier<SyncState> {
  SyncNotifier() : super(SyncState()) {
    _initializeConnectivityListener();
  }

  void _initializeConnectivityListener() {
    // TODO: Mit Connectivity Plus Plugin verbinden
    // connectivity_plus.onConnectivityChanged.listen((result) {
    //   _handleConnectivityChange(result);
    // });
  }

  void recordPendingChange() {
    state = state.copyWith(pendingChanges: state.pendingChanges + 1);
  }

  void clearPendingChanges() {
    state = state.copyWith(pendingChanges: 0);
  }

  Future<void> syncWithServer() async {
    if (!state.isOnline || state.pendingChanges == 0) return;

    state = state.copyWith(isSyncing: true, syncError: null);

    try {
      // Simuliere Sync
      await Future.delayed(const Duration(seconds: 2));

      state = state.copyWith(
        isSyncing: false,
        pendingChanges: 0,
        lastSyncTime: DateTime.now().toString(),
      );
    } catch (e) {
      state = state.copyWith(
        isSyncing: false,
        syncError: 'Sync fehlgeschlagen: $e',
      );
    }
  }

  void setOnlineStatus(bool isOnline) {
    state = state.copyWith(isOnline: isOnline);

    if (isOnline && state.pendingChanges > 0) {
      syncWithServer();
    }
  }
}

final syncProvider = StateNotifierProvider<SyncNotifier, SyncState>(
  (ref) => SyncNotifier(),
);

// Connectivity Status Provider (für UI)
final connectivityProvider = Provider<bool>((ref) {
  final syncState = ref.watch(syncProvider);
  return syncState.isOnline;
});
