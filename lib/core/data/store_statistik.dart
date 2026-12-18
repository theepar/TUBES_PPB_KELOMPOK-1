part of 'demo_store.dart';

extension DemoStoreStatistik on DemoStore {
  /// Ringkasan usaha penyedia yang sedang login. Kosong untuk role lain.
  StatistikPenyedia statistikPenyedia() {
    if (!isPenyedia) return const StatistikPenyedia();
    return _statistik;
  }
}
