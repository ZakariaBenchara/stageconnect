import 'package:flutter/material.dart';
import '../app_theme.dart';

class FilterBar extends StatelessWidget {
  final List<String> domains;
  final String selectedDomain;
  final ValueChanged<String> onDomainSelected;
  final List<String> durations;
  final String selectedDuration;
  final ValueChanged<String> onDurationSelected;

  const FilterBar({
    super.key,
    required this.domains,
    required this.selectedDomain,
    required this.onDomainSelected,
    required this.durations,
    required this.selectedDuration,
    required this.onDurationSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ChoiceRow(
          values: domains,
          current: selectedDomain,
          onSelected: onDomainSelected,
        ),
        const SizedBox(height: 8),
        _ChoiceRow(
          values: durations,
          current: selectedDuration,
          onSelected: onDurationSelected,
        ),
      ],
    );
  }
}

class _ChoiceRow extends StatelessWidget {
  final List<String> values;
  final String current;
  final ValueChanged<String> onSelected;

  const _ChoiceRow({
    required this.values,
    required this.current,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    const ink = Lagune.ink;
    const teal = Lagune.primary;
    const line = Lagune.line;

    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: values.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final value = values[index];
          final selected = value == current;
          return ChoiceChip(
            label: Text(value),
            selected: selected,
            onSelected: (_) => onSelected(value),
            showCheckmark: false,
            shape: const StadiumBorder(),
            side: BorderSide(color: selected ? teal : line),
            selectedColor: teal,
            backgroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 9),
            labelStyle: TextStyle(
              color: selected ? Colors.white : ink,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          );
        },
      ),
    );
  }
}
