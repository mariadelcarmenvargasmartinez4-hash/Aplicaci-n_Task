import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/domain.dart';
import '../../infrastructure/infrastructure.dart';

// Repositorios
final alertsRepositoryProvider = Provider<AlertsRepository>((ref) {
  return AlertsRepositoryImpl(AlertsDatasourceImpl());
});

final iotRepositoryProvider = Provider<IoTRepository>((ref) {
  return IoTRepositoryImpl(IoTDatasourceImpl());
});

final progressRepositoryProvider = Provider<ProgressRepository>((ref) {
  return ProgressRepositoryImpl(ProgressDatasourceImpl());
});

// Notificador de Alertas
class AlertsNotifier extends StateNotifier<AsyncValue<List<AlertTask>>> {
  final AlertsRepository _repository;
  final Ref _ref;

  AlertsNotifier(this._repository, this._ref) : super(const AsyncValue.loading()) {
    loadAlerts();
  }

  Future<void> loadAlerts() async {
    state = const AsyncValue.loading();
    try {
      final alerts = await _repository.getPendingAlerts();
      state = AsyncValue.data(alerts);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> markAsDone(String id) async {
    try {
      await _repository.markAsDone(id);
      // Al hacer una tarea, premiamos al usuario con 15 puntos.
      await _ref.read(progressProvider.notifier).addPoints(15);
      await loadAlerts();
    } catch (e) {
      // Error silencioso
    }
  }

  Future<void> snoozeAlert(String id) async {
    try {
      await _repository.snoozeAlert(id);
      await loadAlerts();
    } catch (e) {
      // Error silencioso
    }
  }
}

final alertsProvider = StateNotifierProvider<AlertsNotifier, AsyncValue<List<AlertTask>>>((ref) {
  final repo = ref.watch(alertsRepositoryProvider);
  return AlertsNotifier(repo, ref);
});

// Notificador de Dispositivos IoT
class IoTDevicesNotifier extends StateNotifier<AsyncValue<List<IoTDevice>>> {
  final IoTRepository _repository;

  IoTDevicesNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadDevices();
  }

  Future<void> loadDevices() async {
    state = const AsyncValue.loading();
    try {
      final devices = await _repository.getDevices();
      state = AsyncValue.data(devices);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> toggleDevice(String id, bool status) async {
    try {
      if (state.hasValue) {
        final currentList = state.value!;
        state = AsyncValue.data(
          currentList.map((dev) => dev.id == id ? dev.copyWith(isOn: status) : dev).toList(),
        );
      }
      await _repository.toggleDevice(id, status);
      // Recargar para confirmar estado real
      loadDevices();
    } catch (e) {
      loadDevices();
    }
  }
}

final iotDevicesProvider = StateNotifierProvider<IoTDevicesNotifier, AsyncValue<List<IoTDevice>>>((ref) {
  final repo = ref.watch(iotRepositoryProvider);
  return IoTDevicesNotifier(repo);
});

// Notificador de Progreso
class ProgressNotifier extends StateNotifier<AsyncValue<UserProgress>> {
  final ProgressRepository _repository;

  ProgressNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadProgress();
  }

  Future<void> loadProgress() async {
    state = const AsyncValue.loading();
    try {
      final progress = await _repository.getProgress();
      state = AsyncValue.data(progress);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> addPoints(int points) async {
    try {
      await _repository.addPoints(points);
      loadProgress();
    } catch (e) {
      // Error silencioso
    }
  }
}

final progressProvider = StateNotifierProvider<ProgressNotifier, AsyncValue<UserProgress>>((ref) {
  final repo = ref.watch(progressRepositoryProvider);
  return ProgressNotifier(repo);
});
