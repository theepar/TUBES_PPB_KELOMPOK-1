import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../location/province.dart';
import '../location/regions.dart';
import '../theme/app_colors.dart';

Future<String?> chooseProvince(
  BuildContext context, {
  required String? current,
  bool filter = false,
}) => showModalBottomSheet<String>(
  context: context,
  useSafeArea: true,
  isScrollControlled: true,
  builder: (_) => ProvincePicker(current: current, filter: filter),
);

class ProvinceField extends StatelessWidget {
  final String? initial;
  final ValueChanged<String> onChanged;
  const ProvinceField({super.key, this.initial, required this.onChanged});

  /// Keeps a stored place that belongs to no known province, so the other
  /// fields of a form can be saved without replacing it.
  String? get _awal {
    final lokasi = (initial ?? '').trim();
    return lokasi.isEmpty ? null : provinceOf(lokasi) ?? lokasi;
  }

  @override
  Widget build(BuildContext context) => FormField<String>(
    initialValue: _awal,
    validator: (v) => v == null ? 'Pilih provinsi' : null,
    builder: (state) => InkWell(
      onTap: () async {
        final result = await chooseProvince(
          context,
          current: provinceOf(state.value ?? ''),
        );
        if (result == null || !state.mounted) return;
        state.didChange(result);
        onChanged(result);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'Provinsi',
          errorText: state.errorText,
          prefixIcon: const Icon(Icons.location_on_outlined),
          suffixIcon: const Icon(Icons.expand_more),
        ),
        child: Text(state.value ?? 'Pilih provinsi'),
      ),
    ),
  );
}

class ProvincePicker extends StatefulWidget {
  final String? current;
  final bool filter;
  final Future<String?> Function() locate;
  const ProvincePicker({
    super.key,
    required this.current,
    this.filter = false,
    this.locate = detectProvince,
  });
  @override
  State<ProvincePicker> createState() => _ProvincePickerState();
}

class _ProvincePickerState extends State<ProvincePicker> {
  late String? selected = widget.current;
  String query = '';
  String? detected, error;
  bool loading = true, manual = false;

  @override
  void initState() {
    super.initState();
    _detect();
  }

  Future<void> _detect() async {
    try {
      final name = await widget.locate();
      if (!mounted) return;
      detected = name;
      if (name == null) {
        error = 'Provinsi belum terdeteksi. Pilih secara manual.';
      } else if (!manual &&
          (widget.current == null || widget.current == allProvinces)) {
        selected = name;
      }
    } on PermissionDeniedException {
      error = 'Izin lokasi ditolak. Pilih provinsi secara manual.';
    } on LocationServiceDisabledException {
      error = 'Lokasi perangkat nonaktif. Pilih provinsi secara manual.';
    } catch (e) {
      error = 'Lokasi tidak tersedia. Pilih provinsi secara manual.';
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void _select(String name) => setState(() {
    manual = true;
    selected = name;
  });

  @override
  Widget build(BuildContext context) {
    final names = [if (widget.filter) allProvinces, ...provinces]
        .where(
          (p) =>
              p.toLowerCase().contains(query) ||
              (query.isNotEmpty && provinceOf(query) == p),
        )
        .toList();
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: FractionallySizedBox(
        heightFactor: 0.91,
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 10, 8),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Pilih provinsi',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Tutup',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Cari provinsi',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (v) =>
                      setState(() => query = v.trim().toLowerCase()),
                ),
              ),
              // Leave room for the results while the keyboard is open.
              if (MediaQuery.viewInsetsOf(context).bottom == 0)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 18),
                  leading: loading
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location),
                  title: Text(
                    loading
                        ? 'Mendeteksi provinsi...'
                        : error ?? 'Lokasi saat ini: $detected',
                    style: const TextStyle(fontSize: 14),
                  ),
                  subtitle: detected == null
                      ? null
                      : Text(
                          selected == detected
                              ? 'Terpilih'
                              : 'Gunakan lokasi ini',
                        ),
                  onTap: detected == null ? null : () => _select(detected!),
                ),
              const Divider(height: 1),
              Expanded(
                child: names.isEmpty
                    ? const Center(child: Text('Provinsi tidak ditemukan'))
                    : ListView.builder(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        itemCount: names.length,
                        itemBuilder: (_, i) => ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                          ),
                          selected: names[i] == selected,
                          title: Text(names[i]),
                          trailing: names[i] == selected
                              ? const Icon(
                                  Icons.check_circle,
                                  color: AppColors.primary,
                                )
                              : null,
                          onTap: () => _select(names[i]),
                        ),
                      ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: selected == null
                        ? null
                        : () => Navigator.pop(context, selected),
                    child: Text(
                      selected == null ? 'Terapkan' : 'Pilih $selected',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
