import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../data/league_repository.dart';

/// Crear una liga (solo administrador de plataforma).
class CreateLeagueScreen extends StatefulWidget {
  const CreateLeagueScreen({super.key, this.repository});

  final LeagueRepository? repository;

  @override
  State<CreateLeagueScreen> createState() => _CreateLeagueScreenState();
}

class _CreateLeagueScreenState extends State<CreateLeagueScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _organization = TextEditingController();
  final _city = TextEditingController();
  final _description = TextEditingController();

  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _organization.dispose();
    _city.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await (widget.repository ?? LeagueRepository()).createLeague(
        name: _name.text,
        city: _city.text,
        organizationName: _organization.text,
        description: _description.text,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Liga creada. Ya la puedes administrar.')),
      );
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = error.toString().contains('permission')
            ? 'Solo un administrador de plataforma puede crear ligas.'
            : 'No se pudo crear la liga. Revisa tu conexión.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crear liga')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            TextFormField(
              controller: _name,
              enabled: !_saving,
              maxLength: 80,
              decoration: const InputDecoration(
                labelText: 'Nombre de la liga',
                hintText: 'Ej. Liga Municipal de Montemorelos',
                border: OutlineInputBorder(),
              ),
              validator: (value) => (value ?? '').trim().length < 3
                  ? 'Escribe al menos 3 caracteres.'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _city,
              enabled: !_saving,
              maxLength: 100,
              decoration: const InputDecoration(
                labelText: 'Ciudad',
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  (value ?? '').trim().length < 2 ? 'Escribe la ciudad.' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _organization,
              enabled: !_saving,
              maxLength: 80,
              decoration: const InputDecoration(
                labelText: 'Organización (opcional)',
                hintText: 'Ej. Dirección de Deportes',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _description,
              enabled: !_saving,
              maxLength: 300,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Descripción (opcional)',
                border: OutlineInputBorder(),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(CupertinoIcons.add),
              label: const Text('Crear liga'),
            ),
            const SizedBox(height: 10),
            Text(
              'Quedarás como administrador de la liga. Para agregar a otro '
              'administrador, edítala en la consola de Firebase '
              '(ver docs/SEMANA_10.md).',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
