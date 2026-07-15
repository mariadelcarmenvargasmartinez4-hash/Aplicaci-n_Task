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
    final Color statusColor = isOn ? const Color(0xFF00E676) : const Color(0xFF90A4AE);
    final Color borderColor = isOn ? const Color(0xFF00C853).withAlpha(153) : Colors.white12;
    final Color backgroundColor = isOn ? const Color(0xFF00382B).withAlpha(102) : const Color(0xFF1E2738).withAlpha(128);

    // Mapear icono
    Widget iconWidget;
    switch (device.iconType) {
      case 'light':
        iconWidget = Text('💡', style: TextStyle(fontSize: 14, color: isOn ? Colors.yellow : Colors.grey));
        break;
      case 'thermostat':
        iconWidget = Text('🌡️', style: TextStyle(fontSize: 14, color: isOn ? Colors.redAccent : Colors.grey));
        break;
      case 'smart':
        iconWidget = Text('📺', style: TextStyle(fontSize: 14, color: isOn ? Colors.blueAccent : Colors.grey));
        break;
      default:
        iconWidget = const Icon(Icons.device_unknown, size: 14, color: Colors.grey);
    }

    return GestureDetector(
      onTap: () {
        ref.read(iotDevicesProvider.notifier).toggleDevice(device.id, !isOn);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: borderColor,
            width: 1.2,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Icono y Nombre
            Row(
              children: [
                iconWidget,
                const SizedBox(width: 8),
                Text(
                  device.name,
                  style: TextStyle(
                    color: isOn ? Colors.white : Colors.grey.shade400,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            // Estado ON / OFF
            Text(
              isOn ? 'ON' : 'OFF',
              style: TextStyle(
                color: statusColor,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
