import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/iot_device.dart';
import '../providers/smartwatch_providers.dart';

class IoTHomeView extends ConsumerWidget {
  const IoTHomeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final devicesState = ref.watch(iotDevicesProvider);

    return devicesState.when(
      data: (devices) {
        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18.0),
            child: Column(
              children: [
                const SizedBox(height: 4),
                // Título "HOGAR INTELIGENTE"
                const Text(
                  'HOGAR INTELIGENTE',
                  style: TextStyle(
                    color: Color(0xFFBA68C8), // Violeta/Morado claro
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 8),
                // Lista de interruptores
                ...devices.map((device) => _buildDeviceRow(context, ref, device)),
                const SizedBox(height: 12),
              ],
            ),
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

  Widget _buildDeviceRow(BuildContext context, WidgetRef ref, IoTDevice device) {
    final bool isOn = device.isOn;

    // Define context-aware colors
    Color activeColor;
    Widget iconWidget;
    switch (device.iconType) {
      case 'light':
        activeColor = const Color(0xFF10B981); // Green
        iconWidget = Text('💡', style: TextStyle(fontSize: 14, color: isOn ? Colors.yellow : Colors.grey));
        break;
      case 'thermostat':
        activeColor = const Color(0xFFEF4444); // Red
        iconWidget = Text('🌡️', style: TextStyle(fontSize: 14, color: isOn ? Colors.redAccent : Colors.grey));
        break;
      case 'smart':
        activeColor = const Color(0xFF3B82F6); // Blue
        iconWidget = Text('📺', style: TextStyle(fontSize: 14, color: isOn ? Colors.blueAccent : Colors.grey));
        break;
      default:
        activeColor = const Color(0xFFA855F7); // Purple fallback
        iconWidget = const Icon(Icons.device_unknown, size: 14, color: Colors.grey);
    }

    return GestureDetector(
      onTap: () {
        ref.read(iotDevicesProvider.notifier).toggleDevice(device.id, !isOn);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12), // Taller row
        decoration: BoxDecoration(
          color: isOn ? activeColor.withValues(alpha: 26) : const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isOn ? activeColor.withValues(alpha: 128) : Colors.white10,
            width: 1,
          ),
          boxShadow: isOn
              ? [
                  BoxShadow(
                    color: activeColor.withValues(alpha: 51),
                    blurRadius: 8,
                    spreadRadius: 1,
                  )
                ]
              : [],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Icono y Nombre
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: isOn ? activeColor.withValues(alpha: 51) : Colors.white.withValues(alpha: 13),
                    shape: BoxShape.circle,
                  ),
                  child: iconWidget,
                ),
                const SizedBox(width: 10),
                Text(
                  device.name,
                  style: TextStyle(
                    color: isOn ? Colors.white : Colors.white54,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            // Estado ON / OFF (Custom Switch Look)
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: isOn ? activeColor : const Color(0xFF333333),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                isOn ? 'ON' : 'OFF',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
