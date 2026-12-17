import 'package:material_ui/material_ui.dart';

import 'converter.dart';

class ConverterScreen extends StatefulWidget {
  const ConverterScreen({super.key});

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  final _input = TextEditingController();

  UnitCategory _category = allCategories.first;
  late Unit _from = _category.units[0];
  late Unit _to = _category.units[1];

  String? _result;
  String? _error;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _changeCategory(UnitCategory? c) {
    if (c == null) return;
    setState(() {
      _category = c;
      _from = c.units[0];
      _to = c.units[1];
      _result = null;
      _error = null;
    });
  }

  void _convert() {
    try {
      final text = Converter(_category).convertText(_input.text, _from, _to);
      setState(() {
        _result = '$text ${_to.name}';
        _error = null;
      });
    } on ConverterException catch (e) {
      setState(() {
        _result = null;
        _error = e.message;
      });
    }
  }

  void _swap() {
    setState(() {
      final t = _from;
      _from = _to;
      _to = t;
      _result = null;
    });
  }

  DropdownButtonFormField<Unit> _unitPicker(
      String label, Unit value, ValueChanged<Unit?> onChanged, Key key) {
    return DropdownButtonFormField<Unit>(
      key: key,
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final u in _category.units)
          DropdownMenuItem(value: u, child: Text(u.name)),
      ],
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Конвертер величин')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<UnitCategory>(
            initialValue: _category,
            decoration: const InputDecoration(labelText: 'Що переводимо'),
            items: [
              for (final c in allCategories)
                DropdownMenuItem(value: c, child: Text(c.name)),
            ],
            onChanged: _changeCategory,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _input,
            keyboardType: const TextInputType.numberWithOptions(
                decimal: true, signed: true),
            decoration: InputDecoration(
              labelText: 'Значення',
              border: const OutlineInputBorder(),
              errorText: _error,
            ),
            onSubmitted: (_) => _convert(),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _unitPicker('З', _from,
                    (u) => setState(() => _from = u ?? _from),
                    ValueKey('from-${_category.name}-${_from.name}')),
              ),
              IconButton(
                onPressed: _swap,
                tooltip: 'Поміняти місцями',
                icon: const Icon(Icons.swap_horiz),
              ),
              Expanded(
                child: _unitPicker('В', _to,
                    (u) => setState(() => _to = u ?? _to),
                    ValueKey('to-${_category.name}-${_to.name}')),
              ),
            ],
          ),
          const SizedBox(height: 24),
          FilledButton(onPressed: _convert, child: const Text('Перерахувати')),
          const SizedBox(height: 24),
          if (_result != null)
            Card(
              color: scheme.secondaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  _result!,
                  key: const Key('result'),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: scheme.onSecondaryContainer,
                      ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
