import '../../domain/datasources/iot_datasource.dart';
import '../../domain/entities/iot_device.dart';
import '../../domain/repositories/iot_repository.dart';

class IoTRepositoryImpl implements IoTRepository {
  final IoTDatasource datasource;

  IoTRepositoryImpl(this.datasource);

  @override
  Future<List<IoTDevice>> getDevices() => datasource.getDevices();

  @override
  Future<void> toggleDevice(String id, bool status) => datasource.toggleDevice(id, status);
}
