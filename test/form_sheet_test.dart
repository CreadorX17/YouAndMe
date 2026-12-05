import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:you_and_me/Widgets/form_sheet.dart';
import 'package:you_and_me/l10n/app_localizations.dart';

void main() {
  testWidgets('a field with visibleIf only shows for the matching choice', (tester) async {
    Map<String, dynamic>? result;
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('es'),
      home: Builder(
        builder: (c) => TextButton(
          onPressed: () async => result = await showFormSheet(c, title: 'T', fields: [
            FieldSpec('rep', 'Repetición', FieldKind.choice,
                initial: 'daily', options: [Opt('daily', 'Cada día'), Opt('weekly', 'Semanal')]),
            FieldSpec('days', 'Días extra', FieldKind.tags, visibleIf: (key: 'rep', any: {'weekly'})),
          ]),
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Días extra'), findsNothing);

    await tester.tap(find.text('Cada día'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Semanal').last);
    await tester.pumpAndSettle();
    expect(find.text('Días extra'), findsOneWidget);

    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(result?['rep'], 'weekly');
  });

  testWidgets('deleting from a form sheet asks first, and cancelling keeps the item', (tester) async {
    Map<String, dynamic>? result;
    var closed = false;
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('es'),
      home: Builder(
        builder: (c) => TextButton(
          onPressed: () async {
            result = await showFormSheet(c, title: 'T', canDelete: true, fields: [FieldSpec('a', 'A', FieldKind.text)]);
            closed = true;
          },
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();
    expect(find.text('¿Eliminar esto?'), findsOneWidget);
    await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Cancelar')));
    await tester.pumpAndSettle();
    expect(closed, false); // la hoja sigue abierta y no se borró nada

    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Eliminar')));
    await tester.pumpAndSettle();
    expect(closed, true);
    expect(result, {deleteKey: true});
  });
}
