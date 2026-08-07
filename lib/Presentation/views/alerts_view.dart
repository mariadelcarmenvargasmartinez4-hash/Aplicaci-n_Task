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
          return Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 600),
              curve: Curves.elasticOut,
              builder: (context, value, child) {
                return Transform.scale(
                  scale: value,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        color: Color(0xFF10B981), // Electric Green
                        size: 48,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        '¡Todo al día!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'No hay tareas pendientes',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 153),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        }

        // Mostrar la alerta más antigua/alta de prioridad primero
        final currentAlert = alerts.first;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Badge de contador
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFA855F7).withValues(alpha: 51),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFA855F7).withValues(alpha: 128), width: 1),
                ),
                child: Text(
                  '${alerts.length} pendiente${alerts.length > 1 ? 's' : ''}',
                  style: const TextStyle(
                    color: Color(0xFFA855F7),
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // Título de la alerta
              Text(
                currentAlert.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              // Asignación
              Text(
                '👤 ${currentAlert.assignedTo}',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 153),
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 14),
              // Botones de acción rápida
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Botón Hecho
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.only(right: 6),
                      decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF10B981).withValues(alpha: 76),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981), // Electric Green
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
                        icon: const Icon(Icons.check_circle_rounded, size: 14),
                        label: const Text(
                          'Hecho',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                  // Botón Posponer
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.only(left: 6),
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF202020), // Fondo oscuro
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                          side: BorderSide(color: const Color(0xFFEF4444).withValues(alpha: 102), width: 1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          elevation: 0,
                        ),
                        onPressed: () {
                          ref.read(alertsProvider.notifier).snoozeAlert(currentAlert.id);
                        },
                        icon: const Icon(Icons.snooze_rounded, size: 14, color: Color(0xFFEF4444)),
                        label: const Text(
                          'Posp.',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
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
