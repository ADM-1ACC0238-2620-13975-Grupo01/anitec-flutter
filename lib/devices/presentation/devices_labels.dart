// Feature context: localized labels and formatting of IoT devices and their readings.

import '../../core/designsystem/status_colors.dart';
import '../../l10n/app_localizations.dart';
import '../domain/device.dart';

/// Localized device type; text the app does not know (the API stores free text) is shown as it is.
String deviceTypeLabel(AppLocalizations l10n, String type) =>
    switch (DeviceTypes.normalize(type)) {
      DeviceTypes.scale => l10n.devicesTypeScale,
      DeviceTypes.smartCollar => l10n.devicesTypeCollar,
      DeviceTypes.rfidTag => l10n.devicesTypeEarTag,
      DeviceTypes.thermalCamera => l10n.devicesTypeThermalCamera,
      DeviceTypes.weatherStation => l10n.devicesTypeWeatherStation,
      DeviceTypes.environmentalSensor => l10n.devicesTypeEnvironmental,
      _ => type,
    };

/// Localized device status; unknown values are shown as they are.
String deviceStatusLabel(AppLocalizations l10n, String status) =>
    switch (DeviceStatuses.normalize(status)) {
      DeviceStatuses.online => l10n.devicesStatusOnline,
      DeviceStatuses.maintenance => l10n.devicesStatusMaintenance,
      DeviceStatuses.offline => l10n.devicesStatusOffline,
      _ => status,
    };

/// Online is green, maintenance amber and anything else grey.
Severity deviceStatusSeverity(String status) =>
    switch (DeviceStatuses.normalize(status)) {
      DeviceStatuses.online => Severity.success,
      DeviceStatuses.maintenance => Severity.warn,
      _ => Severity.neutral,
    };

/// Localized kind of reading; unknown kinds are shown as they are.
String metricTypeLabel(AppLocalizations l10n, String type) =>
    switch (type.toLowerCase()) {
      'weight' => l10n.devicesMetricWeight,
      'temperature' => l10n.devicesMetricTemperature,
      'humidity' => l10n.devicesMetricHumidity,
      'heartrate' => l10n.devicesMetricHeartRate,
      _ => type,
    };

/// The value of a reading without trailing zeros and with its unit, e.g. `455 kg` or `38.5 °C`.
String formatReadingValue(DeviceReading reading) {
  final number = reading.value == reading.value.roundToDouble()
      ? reading.value.toInt().toString()
      : reading.value.toString();
  return [number, reading.unit].where((part) => part.isNotEmpty).join(' ');
}

/// An API date-time (`2026-06-11T10:34:52.518313`) as `2026-06-11 10:34`; text that is not a date-time
/// is returned unchanged.
String formatRecordedAt(String recordedAt) =>
    recordedAt.length >= 16 && recordedAt[10] == 'T'
    ? recordedAt.substring(0, 16).replaceFirst('T', ' ')
    : recordedAt;
