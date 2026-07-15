import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/smartwatch_providers.dart';

class AlertsView extends ConsumerWidget {
  const AlertsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alertsState = ref.watch(alertsProvider);

    return alertsState.when(
      data: (alerts) {
        if (alerts.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.check_circle_outline,
                  color: Color(0xFF00C853),
                  size: 40,
                ),
                SizedBox(height: 8),
                Text(
                  '¡Todo al día!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'No hay tareas pendientes',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          );
        }

        // Mostrar la alerta más antigua/alta de prioridad primero
        final currentAlert = alerts.first;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22.0), // Incrementado para alejar los botones de los bordes del círculo
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 10),
              // Título de la alerta
              Text(
                currentAlert.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15, // Ligeramente más compacto
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 3),
              // Asignación
              Text(
                'Asignado a: ${currentAlert.assignedTo}',
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 12),
              // Botones de acción rápida
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Botón Hecho
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.only(right: 4), // Reducido para dar más espacio interno
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00C853), // Verde
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          elevation: 0,
                        ),
                        onPressed: () {
                          ref.read(alertsProvider.notifier).markAsDone(currentAlert.id);
                        },
                        icon: const Icon(Icons.check_box_outlined, size: 12),
                        label: const Text(
                          'Hecho',
                          style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                  // Botón Posponer
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.only(left: 4),
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1E2738), // Fondo oscuro
                          foregroundColor: Colors.white70,
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                          side: const BorderSide(color: Colors.white12, width: 1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          elevation: 0,
                        ),
                        onPressed: () {
                          ref.read(alertsProvider.notifier).snoozeAlert(currentAlert.id);
                        },
                        icon: const Icon(Icons.access_time, size: 12, color: Color(0xFFFF5252)),
                        label: const Text(
                          'Posponer',
                          style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
      loading: () => const Center(
        child: CircularProgressIndicator(
          color: Color(0xFF9C27B0),
        ),
      ),
      error: (error, _) => Center(
        child: Text(
          'Error: $error',
          style: const TextStyle(color: Colors.red, fontSize: 10),
        ),
      ),
    );
  }
}
