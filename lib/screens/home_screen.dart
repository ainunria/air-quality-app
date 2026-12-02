import 'package:flutter/material.dart';

import '../models/air_quality.dart';
import '../models/air_quality_exception.dart';
import '../services/air_quality_service.dart';
import '../services/storage_service.dart';
import '../widgets/aqi_card.dart';
import '../widgets/error_view.dart';
import '../widgets/history_chips.dart';
import '../widgets/pollutant_grid.dart';
import '../widgets/weather_row.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AirQualityService _service = AirQualityService();
  final StorageService _storage = StorageService();
  final TextEditingController _controller = TextEditingController();

  // null = belum ada pencarian -> tampilkan beranda
  Future<AirQuality>? _future;
  List<String> _history = [];
  String? _lastCity;
  String _currentCity = '';

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  @override
  void dispose() {
    _controller.dispose();
    _service.dispose();
    super.dispose();
  }

  /// Saat aplikasi dibuka: hanya membaca data lokal (tanpa memanggil API).
  Future<void> _loadSaved() async {
    final lastCity = await _storage.getLastCity();
    final history = await _storage.getHistory();
    if (!mounted) return;
    setState(() {
      _lastCity = lastCity;
      _history = history;
      if (lastCity != null) _controller.text = lastCity;
    });
  }

  /// Ambil data dari API. Jika berhasil, simpan sebagai kota terakhir + riwayat.
  Future<AirQuality> _fetch(String city) async {
    final result = await _service.fetchByCity(city);

    await _storage.saveLastCity(city);
    final history = await _storage.addHistory(city);
    if (mounted) {
      setState(() {
        _lastCity = city;
        _history = history;
      });
    }

    return result;
  }

  void _search(String input) {
    final city = input.trim();
    if (city.isEmpty) return;

    FocusScope.of(context).unfocus();
    _controller.text = city;
    setState(() {
      _currentCity = city;
      _future = _fetch(city);
    });
  }

  Future<void> _refresh() async {
    if (_currentCity.isEmpty) return;
    final future = _fetch(_currentCity);
    setState(() {
      _future = future;
    });
    try {
      await future;
    } catch (_) {
      // Error ditampilkan oleh FutureBuilder.
    }
  }

  Future<void> _clearHistory() async {
    await _storage.clearHistory();
    if (mounted) setState(() => _history = []);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Air Quality'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              _buildSearchBar(),
              const SizedBox(height: 8),
              HistoryChips(
                history: _history,
                onSelected: _search,
                onClear: _clearHistory,
              ),
              const SizedBox(height: 16),
              _buildResult(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            textInputAction: TextInputAction.search,
            onSubmitted: _search,
            decoration: InputDecoration(
              labelText: 'Cari kota',
              hintText: 'mis. Jakarta, Beijing, London',
              prefixIcon: const Icon(Icons.location_city),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          height: 56,
          child: ElevatedButton(
            onPressed: () => _search(_controller.text),
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Icon(Icons.search),
          ),
        ),
      ],
    );
  }

  /// Beranda: tampil saat belum ada pencarian.
  Widget _buildWelcome() {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 16),
      child: Column(
        children: [
          Icon(Icons.air, size: 96, color: colorScheme.primary),
          const SizedBox(height: 16),
          Text(
            'Cek Kualitas Udara',
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Ketik nama kota di atas, lalu tekan tombol cari '
            'untuk melihat indeks kualitas udara (AQI).',
            textAlign: TextAlign.center,
          ),
          if (_lastCity != null) ...[
            const SizedBox(height: 24),
            FilledButton.tonalIcon(
              onPressed: () => _search(_lastCity!),
              icon: const Icon(Icons.history),
              label: Text('Lihat kota terakhir: $_lastCity'),
            ),
          ],
        ],
      ),
    );
  }

  /// FutureBuilder menangani 3 kondisi: Loading, Error, dan Success.
  Widget _buildResult() {
    if (_future == null) return _buildWelcome();

    return FutureBuilder<AirQuality>(
      future: _future,
      builder: (context, snapshot) {
        // 1. LOADING
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 80),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        // 2. ERROR
        if (snapshot.hasError) {
          final error = snapshot.error;
          final message = error is AirQualityException
              ? error.message
              : 'Terjadi kesalahan tak terduga. Coba lagi.';
          return ErrorView(message: message, onRetry: _refresh);
        }

        // 3. SUCCESS
        final data = snapshot.data!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AqiCard(data: data),
            const SizedBox(height: 16),
            WeatherRow(data: data),
            const SizedBox(height: 16),
            PollutantGrid(data: data),
            const SizedBox(height: 16),
            const Text(
              'Sumber data: World Air Quality Index Project (waqi.info)',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12),
            ),
          ],
        );
      },
    );
  }
}
