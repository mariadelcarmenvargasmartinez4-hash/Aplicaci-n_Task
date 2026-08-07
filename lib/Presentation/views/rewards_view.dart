import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/smartwatch_providers.dart';

class RewardsView extends ConsumerWidget {
  const RewardsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressState = ref.watch(progressProvider);

    return progressState.when(
      data: (progress) {
        final double percentage = (progress.currentPoints / progress.targetPoints).clamp(0.0, 1.0);

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 6),
              // Icono de trofeo estilizado con resplandor si está completado
              Container(
                decoration: percentage >= 1.0 ? BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFF59E0B).withValues(alpha: 102),
                      blurRadius: 16,
                      spreadRadius: 4,
                    )
                  ],
                ) : null,
                child: const Text(
                  '🏆',
                  style: TextStyle(
                    fontSize: 32,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // Título "Mi Progreso"
              const Text(
                'Mi Progreso',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 12),
              // Barra de progreso animada
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: percentage),
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return Column(
                    children: [
                      // Riel de progreso
                      Container(
                        width: double.infinity,
                        height: 12, // Más gruesa
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E1E1E), // Fondo oscuro
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: Colors.white10, width: 1),
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: value,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFF59E0B), // Amber
                                    Color(0xFFD97706),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(6),
                                boxShadow: [
                                  if (value > 0)
                                    BoxShadow(
                                      color: const Color(0xFFF59E0B).withValues(alpha: 102),
                                      blurRadius: 6,
                                      offset: const Offset(0, 1),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 12),
              // Puntos en display grande
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '${progress.currentPoints}',
                    style: const TextStyle(
                      color: Color(0xFFF59E0B),
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                  Text(
                    ' / ${progress.targetPoints} pts',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 153),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Siguiente: Premio Misterioso', // Placeholder para el premio
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 102),
                  fontSize: 9,
                  fontStyle: FontStyle.italic,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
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
