import 'dart:math';
import 'package:flutter/material.dart';

class RandomPickerScreen extends StatefulWidget {
  const RandomPickerScreen({super.key});

  @override
  State<RandomPickerScreen> createState() => _RandomPickerScreenState();
}

class _RandomPickerScreenState extends State<RandomPickerScreen> {
  final _minController = TextEditingController(text: '1');
  final _maxController = TextEditingController(text: '100');
  int? _result;

  void _generate() {
    final minVal = int.tryParse(_minController.text) ?? 1;
    final maxVal = int.tryParse(_maxController.text) ?? 100;
    if (maxVal < minVal) return;
    setState(() {
      _result = minVal + Random().nextInt(maxVal - minVal + 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Random Number')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _minController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Min', border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _maxController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Max', border: OutlineInputBorder()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _generate,
              icon: const Icon(Icons.shuffle),
              label: const Text('Generate'),
            ),
            const SizedBox(height: 32),
            if (_result != null)
              Text(
                '$_result',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
          ],
        ),
      ),
    );
  }
}

class TextCounterScreen extends StatefulWidget {
  const TextCounterScreen({super.key});

  @override
  State<TextCounterScreen> createState() => _TextCounterScreenState();
}

class _TextCounterScreenState extends State<TextCounterScreen> {
  String _text = '';

  @override
  Widget build(BuildContext context) {
    final words = _text.trim().isEmpty ? 0 : _text.trim().split(RegExp(r'\s+')).length;
    final chars = _text.length;
    return Scaffold(
      appBar: AppBar(title: const Text('Word & Char Counter')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              maxLines: 6,
              decoration: const InputDecoration(
                hintText: 'Type or paste text here...',
                border: OutlineInputBorder(),
              ),
              onChanged: (val) => setState(() => _text = val),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _StatChip(label: 'Words', value: '$words'),
                _StatChip(label: 'Characters', value: '$chars'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  const _StatChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          children: [
            Text(value, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
            Text(label),
          ],
        ),
      ),
    );
  }
}
