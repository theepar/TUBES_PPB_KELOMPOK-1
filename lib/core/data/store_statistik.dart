part of 'demo_store.dart';

extension DemoStoreStatistik on DemoStore {
  StatistikPenyedia statistikPenyedia() {
    if (!isPenyedia) return const StatistikPenyedia();
    return _statistik;
  }
}
