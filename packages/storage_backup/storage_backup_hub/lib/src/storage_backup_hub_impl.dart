import 'package:storage_backup_protocol/storage_backup_protocol.dart';

class StorageBackupHubImpl {
  final List<StorageBackupDriver> _drivers = [];
  final List<PlaylistBackupDriver> _playlistDrivers = [];

  void registerDriver(StorageBackupDriver driver) {
    if (!_drivers.any((d) => d.driverId == driver.driverId)) {
      _drivers.add(driver);
    }
  }

  void registerPlaylistDriver(PlaylistBackupDriver driver) {
    if (!_playlistDrivers.any((d) => d.driverId == driver.driverId)) {
      _playlistDrivers.add(driver);
    }
  }

  List<StorageBackupDriver> get drivers => List.unmodifiable(_drivers);

  List<PlaylistBackupDriver> get playlistDrivers =>
      List.unmodifiable(_playlistDrivers);

  StorageBackupDriver? getDriverById(String driverId) {
    for (final driver in _drivers) {
      if (driver.driverId == driverId) return driver;
    }
    return null;
  }

  PlaylistBackupDriver? getPlaylistDriverById(String driverId) {
    for (final driver in _playlistDrivers) {
      if (driver.driverId == driverId) return driver;
    }
    return null;
  }
}
