import '../../domain/datasources/iot_datasource.dart';
import '../../domain/entities/iot_device.dart';

class IoTDatasourceImpl implements IoTDatasource {
  static final List<IoTDevice> _devices = [
    IoTDevice(id: '1', name: 'Luces', iconType: 'light', isOn: true),
    IoTDevice(id: '2', name: 'Termostato', iconType: 'thermostat', isOn: false),
    IoTDevice(id: '3', name: 'Smart', iconType: 'smart', isOn: true),
  ];

  @override
  Future<List<IoTDevice>> getDevices() async {
    await Future.delayed(const Duration(milliseconds: 100));
    return List.from(_devices);
  }

  @override
  Future<void> toggleDevice(String id, bool status) async {
    await Future.delayed(const Duration(milliseconds: 50));
    final index = _devices.indexWhere((dev) => dev.id == id);
    if (index != -1) {
      _devices[index] = _devices[index].copyWith(isOn: status);
    }
  }
}
