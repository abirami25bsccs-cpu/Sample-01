import 'package:flutter/material.dart';

import '../app.dart';
import '../models/tank.dart';

class TankSelectorSheet extends StatefulWidget {
  const TankSelectorSheet({
    super.key,
    required this.tanks,
    required this.selectedTankId,
    required this.onSelect,
    required this.onAdd,
  });

  final List<Tank> tanks;
  final String selectedTankId;
  final ValueChanged<String> onSelect;
  final Future<void> Function(TankDraft draft) onAdd;

  @override
  State<TankSelectorSheet> createState() => _TankSelectorSheetState();
}

class _TankSelectorSheetState extends State<TankSelectorSheet> {
  bool _adding = false;
  final _name = TextEditingController();
  final _volume = TextEditingController(text: '60');
  final _minPh = TextEditingController(text: '6.5');
  final _maxPh = TextEditingController(text: '7.5');
  final _minTemp = TextEditingController(text: '24');
  final _maxTemp = TextEditingController(text: '27');
  WaterType _waterType = WaterType.freshwater;
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _name.dispose();
    _volume.dispose();
    _minPh.dispose();
    _maxPh.dispose();
    _minTemp.dispose();
    _maxTemp.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await widget.onAdd(TankDraft(
      name: _name.text.trim(),
      volumeLiters: double.parse(_volume.text),
      waterType: _waterType,
      minPh: double.parse(_minPh.text),
      maxPh: double.parse(_maxPh.text),
      minTempC: double.parse(_minTemp.text),
      maxTempC: double.parse(_maxTemp.text),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Your tanks', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => setState(() => _adding = !_adding),
                  icon: Icon(_adding ? Icons.close : Icons.add),
                  label: Text(_adding ? 'Cancel' : 'Add tank'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...widget.tanks.map((tank) {
              final selected = tank.id == widget.selectedTankId;
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  onTap: () => widget.onSelect(tank.id),
                  leading: CircleAvatar(
                    child: Icon(tank.waterType == WaterType.freshwater ? Icons.water_drop : Icons.waves),
                  ),
                  title: Text(tank.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('${tank.volumeLiters.toStringAsFixed(0)} L • pH ${tank.minPh}-${tank.maxPh} • ${tank.minTempC}-${tank.maxTempC}°C'),
                  trailing: selected ? const Icon(Icons.check_circle, color: Color(0xFF2E7D5B)) : const Icon(Icons.chevron_right),
                ),
              );
            }),
            if (_adding) ...[
              const Divider(height: 28),
              Text('Add a tank', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _name,
                      decoration: const InputDecoration(labelText: 'Tank name', hintText: 'e.g. Bedroom shrimp tank'),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a name' : null,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _volume,
                            decoration: const InputDecoration(labelText: 'Volume (L)'),
                            keyboardType: TextInputType.number,
                            validator: _positive,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<WaterType>(
                            initialValue: _waterType,
                            decoration: const InputDecoration(labelText: 'Water type'),
                            items: const [
                              DropdownMenuItem(value: WaterType.freshwater, child: Text('Freshwater')),
                              DropdownMenuItem(value: WaterType.saltwater, child: Text('Saltwater')),
                            ],
                            onChanged: (v) => setState(() => _waterType = v ?? WaterType.freshwater),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: TextFormField(controller: _minPh, decoration: const InputDecoration(labelText: 'Min pH'), keyboardType: TextInputType.number, validator: _positive)),
                        const SizedBox(width: 10),
                        Expanded(child: TextFormField(controller: _maxPh, decoration: const InputDecoration(labelText: 'Max pH'), keyboardType: TextInputType.number, validator: _positive)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: TextFormField(controller: _minTemp, decoration: const InputDecoration(labelText: 'Min temp °C'), keyboardType: TextInputType.number, validator: _number)),
                        const SizedBox(width: 10),
                        Expanded(child: TextFormField(controller: _maxTemp, decoration: const InputDecoration(labelText: 'Max temp °C'), keyboardType: TextInputType.number, validator: _number)),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(onPressed: _submit, icon: const Icon(Icons.check), label: const Text('Save tank')),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String? _positive(String? v) {
    final n = double.tryParse(v ?? '');
    if (n == null || n <= 0) return 'Enter a positive number';
    return null;
  }

  String? _number(String? v) {
    if (double.tryParse(v ?? '') == null) return 'Enter a number';
    return null;
  }
}
