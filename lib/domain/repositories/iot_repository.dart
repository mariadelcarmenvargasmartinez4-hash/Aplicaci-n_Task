import '../entities/iot_device.dart';

abstract class IoTRepository {
  Future<List<IoTDevice>> getDevices();
  Future<void> toggleDevice(String id, bool status);
}
