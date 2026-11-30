import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../data/account_deletion_service.dart';

/// Palabra que el usuario escribe para confirmar.
const String deleteAccountConfirmationWord = 'ELIMINAR';

class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key, this.service});

  /// Para pruebas; por defecto usa Firebase.
  final AccountDeletionService? service;

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  late final AccountDeletionService _service =
      widget.service ?? AccountDeletionService();

  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirmation = TextEditingController();

  bool _working = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  bool get _confirmed =>
      _confirmation.text.trim().toUpperCase() == deleteAccountConfirmationWord;

  Future<void> _delete() async {
    if (!_confirmed || _working) return;

    setState(() {
      _working = true;
      _error = null;
    });

    try {
      await _service.reauthenticate(password: _password.text);
      await _service.deleteAccount();

      if (!mounted) return;

      // La sesión ya terminó: la app regresa sola al inicio de sesión.
      Navigator.of(context).popUntil((route) => route.isFirst);
    } on AccountDeletionException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _error = 'No se pudo eliminar la cuenta. Revisa tu conexión '
            'e inténtalo de nuevo.',
      );
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final usesPassword = _service.usesPassword;

    return Scaffold(
      appBar: AppBar(title: const Text('Eliminar cuenta')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Icon(CupertinoIcons.trash, size: 42, color: colors.error),
          const SizedBox(height: 12),
          Text(
            'Esto no se puede deshacer',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 16),
          const _Point(
            icon: CupertinoIcons.person_crop_circle_badge_xmark,
            text: 'Se borran tu perfil, tus avisos y tu cuenta de acceso.',
          ),
          const _Point(
            icon: CupertinoIcons.person_2,
            text: 'Sales de todos tus equipos. Si eres el único encargado, '
                'el administrador de la liga tendrá que invitar a otro.',
          ),
          const _Point(
            icon: CupertinoIcons.sportscourt,
            text: 'Los resultados de partidos ya jugados se conservan, sin '
                'tus datos de contacto.',
          ),
          const _Point(
            icon: CupertinoIcons.photo,
            text: 'Para borrar también tus fotos guardadas, escribe al correo '
                'del aviso de privacidad.',
          ),
          const SizedBox(height: 18),
          if (usesPassword) ...[
            TextField(
              controller: _password,
              obscureText: true,
              enabled: !_working,
              autofillHints: const [AutofillHints.password],
              decoration: const InputDecoration(
                labelText: 'Tu contraseña',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
          ] else
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'Te pediremos confirmar con tu cuenta de Google.',
                style: theme.textTheme.bodySmall,
              ),
            ),
          TextField(
            controller: _confirmation,
            enabled: !_working,
            textCapitalization: TextCapitalization.characters,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Escribe $deleteAccountConfirmationWord para confirmar',
              border: OutlineInputBorder(),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(_error!, style: TextStyle(color: colors.error)),
          ],
          const SizedBox(height: 18),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: colors.onError,
              minimumSize: const Size.fromHeight(52),
            ),
            onPressed: _confirmed && !_working ? _delete : null,
            icon: _working
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(CupertinoIcons.trash),
            label: Text(_working ? 'Eliminando…' : 'Eliminar mi cuenta'),
          ),
        ],
      ),
    );
  }
}

class _Point extends StatelessWidget {
  const _Point({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
