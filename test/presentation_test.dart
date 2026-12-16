import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:transcar/data/transcar_repository.dart';
import 'package:transcar/main.dart';
import 'package:transcar/presentation/chat_panel.dart';
import 'package:transcar/presentation/chat_view_model.dart';
import 'package:transcar/presentation/driver_view_model.dart';
import 'package:transcar/presentation/role_screen.dart';
import 'package:transcar/presentation/supervisor_view_model.dart';
import 'package:transcar/presentation/transcar_theme.dart';

class FakeRepository implements TranscarRepository {
  FakeRepository({this.items = const []});
  final List<Map<String, dynamic>> items;

  @override
  Stream<List<Map<String, dynamic>>> messages() => Stream.value(items);

  @override
  Future<RouteEstimate> route(LatLng origin, String key) async =>
      const RouteEstimate(2500, 360);

  @override
  Future<void> sendMessage(String role, String text) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('inicio muestra los dos roles', (tester) async {
    await tester.pumpWidget(TranscarApp(repository: FakeRepository()));
    expect(find.text('Transcar'), findsOneWidget);
    expect(find.text('Entrar como conductor'), findsOneWidget);
    expect(find.text('Entrar como supervisor'), findsOneWidget);
  });

  testWidgets('chat distingue remitentes y agrupa la hora', (tester) async {
    final repository = FakeRepository(
      items: [
        {
          'sender': 'conductor',
          'body': 'Propio',
          'created_at': '2026-12-16T18:00:00Z',
        },
        {
          'sender': 'supervisor',
          'body': 'Respuesta',
          'created_at': '2026-12-16T18:00:10Z',
        },
        {
          'sender': 'sistema',
          'body': 'Alerta del sistema',
          'created_at': '2026-12-16T18:00:20Z',
        },
      ],
    );
    final chat = ChatViewModel(repository, 'conductor');
    await tester.pumpWidget(
      MaterialApp(
        theme: transcarTheme(),
        home: Scaffold(body: ChatPanel(model: chat)),
      ),
    );
    await tester.pump();

    final time = DateTime.parse('2026-12-16T18:00:00Z').toLocal();
    final label =
        '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    expect(find.text(label), findsOneWidget);
    expect(find.text('Supervisor'), findsOneWidget);
    expect(find.text('Alerta del sistema'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Propio')).dx,
      greaterThan(tester.getTopLeft(find.text('Respuesta')).dx),
    );
    expect(
      tester
          .widget<MessageBubble>(
            find.widgetWithText(MessageBubble, 'Alerta del sistema'),
          )
          .sender,
      'sistema',
    );
    await tester.pumpWidget(const SizedBox());
    chat.dispose();
  });

  testWidgets(
    'conductor conserva la entrada en una pantalla pequeña con teclado',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      final repository = FakeRepository();
      final driver = DriverViewModel(repository);
      final chat = ChatViewModel(repository, 'conductor');
      await tester.pumpWidget(
        MaterialApp(
          theme: transcarTheme(),
          home: DriverScreen(model: driver, chat: chat),
        ),
      );
      await tester.pump();
      expect(find.text('Simular frenazo').hitTestable(), findsOneWidget);
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      await tester.pump();
      expect(find.byType(TextField).hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      driver.dispose();
      chat.dispose();
    },
  );

  testWidgets('supervisor mantiene el chat visible con el teclado abierto', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    final repository = FakeRepository();
    final supervisor = SupervisorViewModel(repository, 'key');
    final chat = ChatViewModel(repository, 'supervisor');
    await tester.pumpWidget(
      MaterialApp(
        theme: transcarTheme(),
        home: SupervisorScreen(model: supervisor, chat: chat),
      ),
    );
    await tester.pump();
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    await tester.pump();
    expect(find.byType(TextField).hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    supervisor.dispose();
    chat.dispose();
  });

  testWidgets(
    'chat del supervisor muestra el mensaje reciente y permite abrir el panel',
    (tester) async {
      final repository = FakeRepository(
        items: List.generate(
          30,
          (index) => {
            'sender': 'conductor',
            'body': 'Mensaje $index',
            'created_at': '2026-12-16T18:00:00Z',
          },
        ),
      );
      final supervisor = SupervisorViewModel(repository, 'key');
      final chat = ChatViewModel(repository, 'supervisor');
      await tester.pumpWidget(
        MaterialApp(
          theme: transcarTheme(),
          home: SupervisorScreen(model: supervisor, chat: chat),
        ),
      );
      await tester.pump();
      expect(find.text('Mensaje 29').hitTestable(), findsOneWidget);
      final originalTop = tester.getTopLeft(find.byType(ChatPanel)).dy;
      await tester.drag(find.text('Chat'), const Offset(0, -180));
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.byType(ChatPanel)).dy,
        lessThan(originalTop),
      );
      await tester.pumpWidget(const SizedBox());
      supervisor.dispose();
      chat.dispose();
    },
  );

  testWidgets('conductor mantiene los controles y presenta permiso denegado', (
    tester,
  ) async {
    final repository = FakeRepository();
    final driver = DriverViewModel(repository)
      ..error =
          'La ubicación se necesita para compartir la posición del vehículo con el supervisor.';
    final chat = ChatViewModel(repository, 'conductor');
    await tester.pumpWidget(
      MaterialApp(
        theme: transcarTheme(),
        home: DriverScreen(model: driver, chat: chat),
      ),
    );
    await tester.pump();

    expect(find.text('REAL'), findsOneWidget);
    expect(find.text('Sensor real / Simulador'), findsOneWidget);
    expect(find.byType(Slider), findsOneWidget);
    expect(find.text('Simular frenazo'), findsOneWidget);
    expect(find.textContaining('ubicación se necesita'), findsOneWidget);
    expect(find.text('Chat'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);

    await tester.tap(find.byType(Switch));
    await tester.pump();
    expect(find.text('SIMULADO'), findsOneWidget);
    expect(find.byType(Slider), findsOneWidget);
    expect(find.text('Simular frenazo'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    driver.dispose();
    chat.dispose();
  });

  testWidgets(
    'supervisor muestra alerta, error y chat deslizable; permite reintentar',
    (tester) async {
      final repository = FakeRepository(
        items: [
          {
            'sender': 'sistema',
            'body': 'Alerta de conducción brusca',
            'created_at': '2026-12-16T18:00:00Z',
          },
        ],
      );
      final supervisor = SupervisorViewModel(repository, 'key')
        ..position = const LatLng(-0.2, -78.5)
        ..routeFailed = true
        ..latestAlert = {'created_at': '2026-12-16T18:00:00Z'};
      final chat = ChatViewModel(repository, 'supervisor');
      await tester.pumpWidget(
        MaterialApp(
          theme: transcarTheme(),
          home: SupervisorScreen(model: supervisor, chat: chat),
        ),
      );
      await tester.pump();

      expect(
        find.text('No se pudo calcular el tiempo de llegada'),
        findsOneWidget,
      );
      expect(find.text('Reintentar'), findsOneWidget);
      expect(find.text('Conducción brusca'), findsOneWidget);
      expect(find.text('Alerta de conducción brusca'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);

      final originalTop = tester.getTopLeft(find.byType(ChatPanel)).dy;
      await tester.drag(find.text('Chat'), const Offset(0, -180));
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.byType(ChatPanel)).dy,
        lessThan(originalTop),
      );

      await tester.dragFrom(
        tester.getTopLeft(find.byType(ChatPanel)) + const Offset(30, 20),
        const Offset(0, 300),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reintentar'));
      await tester.pump();
      expect(find.textContaining('2.5 km'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      supervisor.dispose();
      chat.dispose();
    },
  );
}
