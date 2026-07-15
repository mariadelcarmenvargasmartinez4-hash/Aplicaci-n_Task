class IoTDevice {
  final String id;
  final String name;
  final String iconType; // 'light' | 'thermostat' | 'smart'
  final bool isOn;

  IoTDevice({
    required this.id,
    required this.name,
    required this.iconType,
    required this.isOn,
  });

  IoTDevice copyWith({
    String? id,
    String? name,
    String? iconType,
    bool? isOn,
  }) {
    return IoTDevice(
      id: id ?? this.id,
      name: name ?? this.name,
      iconType: iconType ?? this.iconType,
      isOn: isOn ?? this.isOn,
    );
  }
}
