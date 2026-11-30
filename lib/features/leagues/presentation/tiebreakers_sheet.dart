import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../tournaments/domain/tiebreakers.dart';

/// Hoja para elegir y ordenar los criterios de desempate.
/// Devuelve la lista nueva o null si se cancela.
Future<List<Tiebreaker>?> showTiebreakersSheet(
  BuildContext context, {
  required List<Tiebreaker> current,
}) {
  return showModalBottomSheet<List<Tiebreaker>>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => TiebreakersSheet(current: current),
  );
}

class TiebreakersSheet extends StatefulWidget {
  const TiebreakersSheet({super.key, required this.current});

  final List<Tiebreaker> current;

  @override
  State<TiebreakersSheet> createState() => _TiebreakersSheetState();
}

class _TiebreakersSheetState extends State<TiebreakersSheet> {
  // Orden de la lista: primero los activos (en su orden) y luego el resto.
  late final List<Tiebreaker> _order = [
    ...widget.current,
    ...Tiebreaker.values.where((t) => !widget.current.contains(t)),
  ];

  late final Set<Tiebreaker> _enabled = {...widget.current};

  void _move(int index, int delta) {
    final target = index + delta;
    if (target < 0 || target >= _order.length) return;

    setState(() {
      final item = _order.removeAt(index);
      _order.insert(target, item);
    });
  }

  List<Tiebreaker> get _result =>
      [for (final item in _order) if (_enabled.contains(item)) item];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Criterios de desempate',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Si dos equipos empatan en puntos, se aplican en este orden. '
            'Al final siempre se ordena por nombre.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < _order.length; i++)
            Card(
              margin: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Checkbox(
                    value: _enabled.contains(_order[i]),
                    onChanged: (value) => setState(() {
                      if (value == true) {
                        _enabled.add(_order[i]);
                      } else if (_enabled.length > 1) {
                        _enabled.remove(_order[i]);
                      }
                    }),
                  ),
                  Expanded(
                    child: Text(
                      _order[i].label,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: _enabled.contains(_order[i])
                            ? null
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Subir',
                    onPressed: i == 0 ? null : () => _move(i, -1),
                    icon: const Icon(CupertinoIcons.chevron_up),
                  ),
                  IconButton(
                    tooltip: 'Bajar',
                    onPressed:
                        i == _order.length - 1 ? null : () => _move(i, 1),
                    icon: const Icon(CupertinoIcons.chevron_down),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 6),
          Text(
            'Enfrentamiento directo: cuenta solo los partidos entre los '
            'equipos empatados (puntos, luego diferencia y goles).',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              TextButton(
                onPressed: () => setState(() {
                  _enabled
                    ..clear()
                    ..addAll(defaultTiebreakers);
                  _order
                    ..clear()
                    ..addAll([
                      ...defaultTiebreakers,
                      ...Tiebreaker.values
                          .where((t) => !defaultTiebreakers.contains(t)),
                    ]);
                }),
                child: const Text('Restablecer'),
              ),
              const Spacer(),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(_result),
                child: const Text('Guardar'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
