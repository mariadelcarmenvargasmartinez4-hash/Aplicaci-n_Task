import '../../domain/entities/iot_device.dart';

class IoTDeviceModel extends IoTDevice {
  IoTDeviceModel({
    required super.id,
    required super.name,
    required super.iconType,
    required super.isOn,
  });

  factory IoTDeviceModel.fromJson(Map<String, dynamic> json) => IoTDeviceModel(
        id: json['id'] as String,
        name: json['name'] as String,
        iconType: json['iconType'] as String,
        isOn: (json['isOn'] ?? false) as bool,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'iconType': iconType,
        'isOn': isOn,
      };

  static IoTDeviceModel fromEntity(IoTDevice entity) {
    return IoTDeviceModel(
      id: entity.id,
      name: entity.name,
      iconType: entity.iconType,
      isOn: entity.isOn,
    );
  }
}
