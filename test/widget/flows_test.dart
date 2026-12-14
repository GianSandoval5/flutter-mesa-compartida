import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mesa_compartida/features/gatherings/presentation/app.dart';
import 'package:mesa_compartida/features/gatherings/presentation/gathering_store.dart';
import '../support/fixtures.dart';

void main() {
  testWidgets('valida y guarda una nueva reunión', (tester) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = MemoryRepository();
    final store = GatheringStore(repository);
    await tester
        .pumpWidget(MaterialApp(home: GatheringFormScreen(store: store)));
    await tester.tap(find.byKey(const Key('save-gathering')));
    await tester.pump();
    expect(find.text('Escribe al menos 3 caracteres.'), findsOneWidget);
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Nombre de la reunión'),
        'Cena de equipo');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Lugar'), 'Patio');
    await tester.tap(find.byKey(const Key('save-gathering')));
    await tester.pumpAndSettle();
    expect(repository.gatherings, hasLength(1));
  });
  testWidgets('muestra carga fallida y reintento', (tester) async {
    final store =
        GatheringStore(MemoryRepository(failure: Exception('sin servicio')));
    await tester
        .pumpWidget(SharedTableApp(store: store, endpoint: 'http://local'));
    await tester.pumpAndSettle();
    expect(find.textContaining('sin servicio'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
  });
}
