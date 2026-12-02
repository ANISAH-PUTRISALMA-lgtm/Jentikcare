import 'package:flutter/material.dart';

/// Halaman praktik state lokal JS 7: setState, getter turunan, reset, dan kurangi.
class CounterWadahPage extends StatefulWidget {
  const CounterWadahPage({super.key});

  @override
  State<CounterWadahPage> createState() => _CounterWadahPageState();
}

class _CounterWadahPageState extends State<CounterWadahPage> {
  int _diperiksa = 0;
  int _positif = 0;

  double get _persen => _diperiksa == 0 ? 0 : (_positif / _diperiksa) * 100;

  void _wadahAman() {
    setState(() => _diperiksa++);
  }

  void _wadahPositif() {
    setState(() {
      _diperiksa++;
      _positif++;
    });
  }

  void _kurangi() {
    if (_diperiksa == 0) return;
    setState(() {
      _diperiksa--;
      if (_positif > _diperiksa) _positif = _diperiksa;
    });
  }

  void _reset() {
    setState(() {
      _diperiksa = 0;
      _positif = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final warnaPersen = _persen >= 20 ? Colors.red : Colors.green;

    return Scaffold(
      appBar: AppBar(title: const Text('Penghitung Wadah Penampungan')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.water_drop_outlined, size: 56, color: Colors.teal),
                    const SizedBox(height: 16),
                    Text('Diperiksa: $_diperiksa', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Text('Positif: $_positif', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Text(
                      'Persentase positif: ${_persen.toStringAsFixed(1)}%',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: warnaPersen,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 24),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton(
                          onPressed: _wadahAman,
                          child: const Text('Wadah Aman'),
                        ),
                        FilledButton(
                          onPressed: _wadahPositif,
                          style: FilledButton.styleFrom(backgroundColor: Colors.red),
                          child: const Text('Wadah Positif'),
                        ),
                        OutlinedButton(
                          onPressed: _diperiksa > 0 ? _kurangi : null,
                          child: const Text('Kurangi'),
                        ),
                        OutlinedButton.icon(
                          onPressed: _reset,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Reset'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
