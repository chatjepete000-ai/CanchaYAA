import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../core/config/app_info.dart';
import '../domain/privacy_notice.dart';

class PrivacyNoticeScreen extends StatelessWidget {
  const PrivacyNoticeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Aviso de privacidad')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Row(
            children: [
              Icon(CupertinoIcons.lock_shield_fill, color: colors.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Cómo cuidamos tus datos',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Aviso de privacidad integral de ${AppInfo.appName}.',
            style: theme.textTheme.bodyMedium,
          ),
          if (AppInfo.hasPlaceholders) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.errorContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Versión de prueba: faltan el nombre del responsable y el '
                'correo de contacto (lib/core/config/app_info.dart).',
                style: TextStyle(color: colors.onErrorContainer),
              ),
            ),
          ],
          const SizedBox(height: 8),
          for (final section in privacyNoticeSections()) ...[
            const SizedBox(height: 18),
            Text(
              section.title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            for (final paragraph in section.paragraphs) ...[
              const SizedBox(height: 6),
              Text(paragraph, style: theme.textTheme.bodyMedium),
            ],
          ],
        ],
      ),
    );
  }
}
