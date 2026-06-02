import 'package:flutter/material.dart';

import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/section_header.dart';

class EnergyScreen extends StatefulWidget {
  const EnergyScreen({super.key});

  @override
  State<EnergyScreen> createState() => _EnergyScreenState();
}

class _EnergyScreenState extends State<EnergyScreen> {
  bool efficientLighting = true;
  bool unplugStandby = false;
  bool coolerThermostat = false;
  double weeklyKwh = 95;

  @override
  Widget build(BuildContext context) {
    final savedKwh =
        (efficientLighting ? 8 : 0) +
        (unplugStandby ? 6 : 0) +
        (coolerThermostat ? 10 : 0);

    return Scaffold(
      appBar: AppBar(title: const Text('Energy Tips')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SectionHeader(title: 'Home estimate'),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${weeklyKwh.round()} kWh per week'),
                Slider(
                  value: weeklyKwh,
                  min: 20,
                  max: 250,
                  divisions: 46,
                  label: '${weeklyKwh.round()} kWh',
                  onChanged: (value) => setState(() => weeklyKwh = value),
                ),
                Text('Potential weekly saving: $savedKwh kWh'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Personalized checklist'),
          _EnergySwitch(
            title: 'Use LED lighting',
            subtitle: 'Replace older bulbs in the rooms you use most.',
            value: efficientLighting,
            onChanged: (value) => setState(() => efficientLighting = value),
          ),
          _EnergySwitch(
            title: 'Unplug standby devices',
            subtitle: 'Switch off chargers, consoles, and unused appliances.',
            value: unplugStandby,
            onChanged: (value) => setState(() => unplugStandby = value),
          ),
          _EnergySwitch(
            title: 'Optimize heating and cooling',
            subtitle: 'Adjust thermostat settings and seal air leaks.',
            value: coolerThermostat,
            onChanged: (value) => setState(() => coolerThermostat = value),
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Tips'),
          const GlassCard(
            child: Text(
              'Run full laundry loads, use natural daylight where possible, clean AC filters, and compare renewable energy plans when available.',
            ),
          ),
        ],
      ),
    );
  }
}

class _EnergySwitch extends StatelessWidget {
  const _EnergySwitch({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        child: SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(title),
          subtitle: Text(subtitle),
          value: value,
          onChanged: onChanged,
        ),
      ),
    );
  }
}
