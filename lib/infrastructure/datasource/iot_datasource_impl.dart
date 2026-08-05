import '../../domain/datasources/iot_datasource.dart';
import '../../domain/entities/iot_device.dart';
import 'mysql_helper.dart';

class IoTDatasourceImpl implements IoTDatasource {
  @override
  Future<List<IoTDevice>> getDevices() async {
    final result = await MySqlHelper.post('get_devices');
    if (result is List) {
      return result.map((item) {
        final String type = item['type'] as String? ?? 'light';
        return IoTDevice(
          id: item['id'].toString(),
          name: item['name'] as String? ?? '',
          // Mapeamos 'tv' del backend a 'smart' en el smartwatch para usar el emoji correcto
          iconType: type == 'tv' ? 'smart' : type,
          isOn: item['isOn'] as bool? ?? false,
        );
      }).toList();
    }
    return [];
  }

  @override
  Future<void> toggleDevice(String id, bool status) async {
    await MySqlHelper.post('update_device_status', {
      'id': id,
      'is_on': status ? 1 : 0,
    });
  }
}
