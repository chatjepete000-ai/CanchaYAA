import 'package:cancha_ya/core/config/app_info.dart';
import 'package:cancha_ya/features/settings/data/account_deletion_service.dart';
import 'package:cancha_ya/features/settings/domain/privacy_notice.dart';
import 'package:cancha_ya/features/settings/presentation/delete_account_screen.dart';
import 'package:cancha_ya/features/settings/presentation/privacy_notice_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeDeletion extends AccountDeletionService {
  int reauthCalls = 0;
  int deleteCalls = 0;
  String? lastPassword;

  @override
  bool get usesPassword => true;

  @override
  Future<void> reauthenticate({String password = ''}) async {
    reauthCalls++;
    lastPassword = password;
    if (password != 'correcta') {
      throw const AccountDeletionException('La contraseña no es correcta.');
    }
  }

  @override
  Future<void> deleteAccount() async {
    deleteCalls++;
  }
}

void main() {
  test('el aviso de privacidad cubre los temas obligatorios', () {
    final titles = privacyNoticeSections().map((s) => s.title).toList();

    expect(titles, contains('Quién es responsable'));
    expect(titles, contains('Qué datos recabamos'));
    expect(titles, contains('Tus derechos (ARCO)'));

    final text = privacyNoticeSections()
        .expand((s) => s.paragraphs)
        .join(' ');

    expect(text, contains('Foto de la cara'));
    expect(text, contains('Eliminar cuenta'));
    expect(text, contains(AppInfo.privacyEmail));
  });

  testWidgets('el aviso se muestra en 320 px sin desbordes', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: PrivacyNoticeScreen()));

    expect(find.text('Cómo cuidamos tus datos'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('eliminar cuenta exige escribir ELIMINAR y la contraseña',
      (tester) async {
    tester.view.physicalSize = const Size(360, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final service = _FakeDeletion();

    await tester.pumpWidget(
      MaterialApp(home: DeleteAccountScreen(service: service)),
    );

    final button = find.widgetWithText(FilledButton, 'Eliminar mi cuenta');

    expect(tester.widget<FilledButton>(button).onPressed, isNull);

    await tester.enterText(find.byType(TextField).first, 'mala');
    await tester.enterText(find.byType(TextField).last, 'eliminar');
    await tester.pump();

    expect(tester.widget<FilledButton>(button).onPressed, isNotNull);

    await tester.tap(button);
    await tester.pumpAndSettle();

    // Contraseña incorrecta: no se borra nada.
    expect(service.reauthCalls, 1);
    expect(service.deleteCalls, 0);
    expect(find.text('La contraseña no es correcta.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'correcta');
    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(service.lastPassword, 'correcta');
    expect(service.deleteCalls, 1);
    expect(tester.takeException(), isNull);
  });
}
