import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../data/team_repository.dart';
import '../../domain/team_models.dart';
import '../../domain/team_uniform.dart';

/// Playera dibujada con código, con el color principal y el
/// secundario (cuello y mangas).
class UniformShirt extends StatelessWidget {
  const UniformShirt({
    super.key,
    required this.primary,
    required this.secondary,
    this.size = 40,
  });

  final String primary;
  final String secondary;
  final double size;

  @override
  Widget build(BuildContext context) {
    final outline = Theme.of(context).colorScheme.outline;
    final main = Color(colorValueFromHex(primary) ?? 0xFFE0E0E0);
    final detail = Color(colorValueFromHex(secondary) ?? main.toARGB32());

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ShirtPainter(main: main, detail: detail, outline: outline),
      ),
    );
  }
}

class _ShirtPainter extends CustomPainter {
  _ShirtPainter({
    required this.main,
    required this.detail,
    required this.outline,
  });

  final Color main;
  final Color detail;
  final Color outline;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final body = Path()
      ..moveTo(w * 0.32, h * 0.08)
      ..lineTo(w * 0.08, h * 0.22)
      ..lineTo(w * 0.16, h * 0.42)
      ..lineTo(w * 0.26, h * 0.37)
      ..lineTo(w * 0.26, h * 0.92)
      ..lineTo(w * 0.74, h * 0.92)
      ..lineTo(w * 0.74, h * 0.37)
      ..lineTo(w * 0.84, h * 0.42)
      ..lineTo(w * 0.92, h * 0.22)
      ..lineTo(w * 0.68, h * 0.08)
      ..quadraticBezierTo(w * 0.5, h * 0.2, w * 0.32, h * 0.08)
      ..close();

    canvas.drawPath(body, Paint()..color = main);

    // Mangas y cuello del color secundario.
    final sleeves = Paint()..color = detail;
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.08, h * 0.22)
        ..lineTo(w * 0.16, h * 0.42)
        ..lineTo(w * 0.21, h * 0.395)
        ..lineTo(w * 0.13, h * 0.195)
        ..close(),
      sleeves,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.92, h * 0.22)
        ..lineTo(w * 0.84, h * 0.42)
        ..lineTo(w * 0.79, h * 0.395)
        ..lineTo(w * 0.87, h * 0.195)
        ..close(),
      sleeves,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.32, h * 0.08)
        ..quadraticBezierTo(w * 0.5, h * 0.2, w * 0.68, h * 0.08)
        ..quadraticBezierTo(w * 0.5, h * 0.27, w * 0.32, h * 0.08)
        ..close(),
      sleeves,
    );

    canvas.drawPath(
      body,
      Paint()
        ..color = outline.withValues(alpha: 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.035
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_ShirtPainter old) =>
      old.main != main || old.detail != detail || old.outline != outline;
}

/// Hoja para editar el uniforme. Devuelve el equipo actualizado.
Future<Team?> showUniformEditor(
  BuildContext context, {
  required Team team,
  TeamRepository? repository,
}) {
  return showModalBottomSheet<Team>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => UniformEditorSheet(team: team, repository: repository),
  );
}

class UniformEditorSheet extends StatefulWidget {
  const UniformEditorSheet({super.key, required this.team, this.repository});

  final Team team;
  final TeamRepository? repository;

  @override
  State<UniformEditorSheet> createState() => _UniformEditorSheetState();
}

class _UniformEditorSheetState extends State<UniformEditorSheet> {
  late final TextEditingController _description = TextEditingController(
    text: widget.team.uniformDescription,
  );

  late String _primary = widget.team.uniformPrimaryColor;
  late String _secondary = widget.team.uniformSecondaryColor;

  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await (widget.repository ?? TeamRepository()).updateUniform(
        team: widget.team,
        description: _description.text,
        primaryColor: _primary,
        secondaryColor: _secondary,
      );

      if (!mounted) return;

      Navigator.of(context).pop(
        widget.team.copyWith(
          uniformDescription: cleanUniformDescription(_description.text),
          uniformPrimaryColor: _primary,
          uniformSecondaryColor: _secondary,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'No se pudo guardar el uniforme. Revisa tu conexión.';
      });
    }
  }

  Widget _palette(String selected, ValueChanged<String> onPick) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final option in uniformPalette)
          Tooltip(
            message: option.label,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: _saving
                  ? null
                  : () => onPick(selected == option.hex ? '' : option.hex),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Color(option.argb),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected == option.hex
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.outlineVariant,
                    width: selected == option.hex ? 3 : 1.5,
                  ),
                ),
                child: selected == option.hex
                    ? Icon(
                        CupertinoIcons.checkmark_alt,
                        size: 18,
                        color:
                            option.hex == '#FFFFFF' || option.hex == '#F9C80E'
                            ? Colors.black
                            : Colors.white,
                      )
                    : null,
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                UniformShirt(
                  primary: _primary,
                  secondary: _secondary,
                  size: 56,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'Uniforme',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Playera', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            _palette(_primary, (value) => setState(() => _primary = value)),
            const SizedBox(height: 16),
            Text('Short y detalles', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            _palette(_secondary, (value) => setState(() => _secondary = value)),
            const SizedBox(height: 16),
            TextField(
              controller: _description,
              enabled: !_saving,
              maxLength: maxUniformDescriptionLength,
              decoration: const InputDecoration(
                labelText: 'Descripción (opcional)',
                hintText: 'Ej. Rojo con franja negra, medias blancas',
                border: OutlineInputBorder(),
              ),
            ),
            if (_error != null)
              Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(CupertinoIcons.checkmark_alt),
                label: const Text('Guardar uniforme'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
