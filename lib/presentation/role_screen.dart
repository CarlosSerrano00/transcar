import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../data/transcar_repository.dart';
import 'chat_panel.dart';
import 'chat_view_model.dart';
import 'driver_view_model.dart';
import 'supervisor_view_model.dart';
import 'transcar_theme.dart';

class RoleScreen extends StatefulWidget {
  const RoleScreen({
    super.key,
    required this.role,
    required this.repository,
    required this.orsKey,
  });

  final String role;
  final TranscarRepository repository;
  final String orsKey;

  @override
  State<RoleScreen> createState() => _RoleScreenState();
}

class _RoleScreenState extends State<RoleScreen> {
  DriverViewModel? driver;
  SupervisorViewModel? supervisor;
  late final ChatViewModel chat;

  @override
  void initState() {
    super.initState();
    chat = ChatViewModel(widget.repository, widget.role);
    if (widget.role == 'conductor') {
      driver = DriverViewModel(widget.repository)..start();
    } else {
      supervisor = SupervisorViewModel(widget.repository, widget.orsKey)..start();
    }
  }

  @override
  void dispose() {
    driver?.dispose();
    supervisor?.dispose();
    chat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.role == 'conductor'
      ? DriverScreen(model: driver!, chat: chat)
      : SupervisorScreen(model: supervisor!, chat: chat);
}

class RoleHeader extends StatelessWidget {
  const RoleHeader({super.key, required this.title});
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Salir'),
        ),
      ],
    ),
  );
}

class DriverScreen extends StatelessWidget {
  const DriverScreen({super.key, required this.model, required this.chat});
  final DriverViewModel model;
  final ChatViewModel chat;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: TranscarBackground(
      child: SafeArea(
        child: Column(
          children: [
            const RoleHeader(title: 'Conductor'),
            Flexible(
              flex: 5,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: ListenableBuilder(
                  listenable: model,
                  builder: (context, _) => Column(
                    children: [
                      SensorCard(model: model),
                      if (model.error != null) ...[
                        const SizedBox(height: 10),
                        TranscarCard(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.info_outline, size: 20),
                              const SizedBox(width: 10),
                              Expanded(child: Text(model.error!)),
                            ],
                          ),
                        ),
                      ],
                      if (model.status != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(model.status!, style: const TextStyle(color: TranscarColors.muted)),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(flex: 5, child: ChatPanel(model: chat)),
          ],
        ),
      ),
    ),
  );
}

class SensorCard extends StatelessWidget {
  const SensorCard({super.key, required this.model});
  final DriverViewModel model;

  @override
  Widget build(BuildContext context) => TranscarCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text('ACELERÓMETRO', style: TextStyle(color: TranscarColors.muted, fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w700)),
            ),
            TranscarBadge(label: model.simulated ? 'SIMULADO' : 'REAL', alert: model.simulated),
          ],
        ),
        const SizedBox(height: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: model.reading.toStringAsFixed(2), style: const TextStyle(fontSize: 35, fontWeight: FontWeight.w700)),
                const TextSpan(text: ' m/s²', style: TextStyle(fontSize: 16, color: TranscarColors.muted)),
              ],
            ),
          ),
        ),
        Row(
          children: [
            const Expanded(child: Text('Sensor real / Simulador')),
            Switch(
              value: model.simulated,
              onChanged: model.setSimulated,
            ),
          ],
        ),
        Slider(
          value: model.sliderValue,
          min: 0,
          max: 12,
          onChanged: model.setSlider,
        ),
        TranscarButton(
          label: 'Simular frenazo',
          secondary: true,
          onPressed: () {
            if (model.simulated) {
              model.simulateBraking();
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Activa el simulador para simular un frenazo.')),
              );
            }
          },
        ),
      ],
    ),
  );
}

class SupervisorScreen extends StatefulWidget {
  const SupervisorScreen({super.key, required this.model, required this.chat});
  final SupervisorViewModel model;
  final ChatViewModel chat;

  @override
  State<SupervisorScreen> createState() => _SupervisorScreenState();
}

class _SupervisorScreenState extends State<SupervisorScreen> {
  final sheetController = DraggableScrollableController();

  @override
  void dispose() {
    sheetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: LayoutBuilder(builder: (context, constraints) {
      final minSheetSize = (190 / constraints.maxHeight).clamp(0.25, 0.8);
      return ListenableBuilder(
      listenable: widget.model,
      builder: (context, _) => Stack(
        fit: StackFit.expand,
        children: [
          VehicleMap(position: widget.model.position),
          Positioned(
            top: MediaQuery.paddingOf(context).top,
            left: 0,
            right: 0,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.6),
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const RoleHeader(title: 'Supervisor'),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        children: [
                          const Align(
                            alignment: Alignment.centerRight,
                            child: DecoratedBox(
                              decoration: BoxDecoration(color: TranscarColors.surfaceDark),
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                child: Text('© OpenStreetMap contributors', style: TextStyle(fontSize: 10)),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          RouteCard(model: widget.model),
                          if (widget.model.error != null) ...[
                            const SizedBox(height: 8),
                            TranscarCard(padding: const EdgeInsets.all(12), child: Text(widget.model.error!)),
                          ],
                          if (widget.model.latestAlert != null) ...[
                            const SizedBox(height: 8),
                            AlertBanner(alert: widget.model.latestAlert!),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          DraggableScrollableSheet(
            controller: sheetController,
            initialChildSize: minSheetSize > 0.32 ? minSheetSize : 0.32,
            minChildSize: minSheetSize,
            maxChildSize: 0.88,
            builder: (context, scrollController) => Container(
              decoration: const BoxDecoration(
                color: TranscarColors.surfaceDark,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                border: Border(top: BorderSide(color: TranscarColors.border)),
              ),
              child: SafeArea(
                top: false,
                child: ChatPanel(
                  model: widget.chat,
                  scrollController: scrollController,
                  draggable: true,
                  onHeaderDrag: (delta) {
                    if (!sheetController.isAttached) return;
                    final height = constraints.maxHeight;
                    if (height == 0) return;
                    sheetController.jumpTo(
                      (sheetController.size - delta / height).clamp(minSheetSize, 0.88),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
      );
    }),
  );
}

class RouteCard extends StatelessWidget {
  const RouteCard({super.key, required this.model});
  final SupervisorViewModel model;

  @override
  Widget build(BuildContext context) => TranscarCard(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Tiempo estimado de llegada', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        if (model.position == null)
          const Text('Esperando la posición del vehículo.', style: TextStyle(color: TranscarColors.muted))
        else if (model.loadingRoute)
          const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
        else if (model.routeFailed)
          const Text('No se pudo calcular el tiempo de llegada')
        else if (model.estimate != null)
          Text(
            '${(model.estimate!.meters / 1000).toStringAsFixed(1)} km  ·  '
            '${(model.estimate!.seconds / 60).ceil()} min',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
        if (model.estimate != null)
          const Text('Ruta: openrouteservice | Datos: OpenStreetMap', style: TextStyle(color: TranscarColors.muted, fontSize: 10)),
        if (model.position != null)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: model.loadingRoute ? null : model.refreshRoute,
              child: Text(model.routeFailed ? 'Reintentar' : 'Actualizar'),
            ),
          ),
      ],
    ),
  );
}

class AlertBanner extends StatelessWidget {
  const AlertBanner({super.key, required this.alert});
  final Map<String, dynamic> alert;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: TranscarColors.alertBackground,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: TranscarColors.alert),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.warning_amber_rounded, color: TranscarColors.alert),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Conducción brusca', style: TextStyle(fontWeight: FontWeight.w700)),
              const Text('Dos frenazos en menos de un minuto.'),
              Text(
                'Registrado: ${DateTime.parse(alert['created_at'] as String).toLocal()}',
                style: const TextStyle(color: TranscarColors.muted, fontSize: 10),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class VehicleMap extends StatefulWidget {
  const VehicleMap({super.key, required this.position});
  final LatLng? position;

  @override
  State<VehicleMap> createState() => _VehicleMapState();
}

class _VehicleMapState extends State<VehicleMap> {
  final MapController controller = MapController();
  bool ready = false;
  bool fitted = false;

  void fitInitialPosition() {
    final position = widget.position;
    if (!ready || fitted || position == null) return;
    fitted = true;
    controller.fitCamera(CameraFit.coordinates(
      coordinates: [destination, position],
      padding: const EdgeInsets.fromLTRB(40, 180, 40, 230),
      maxZoom: 15,
    ));
  }

  @override
  void didUpdateWidget(covariant VehicleMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.position != null && !fitted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) fitInitialPosition();
      });
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FlutterMap(
    mapController: controller,
    options: MapOptions(
      initialCenter: destination,
      initialZoom: 13,
      onMapReady: () {
        ready = true;
        fitInitialPosition();
      },
    ),
    children: [
      ColorFiltered(
        colorFilter: const ColorFilter.matrix([
          0.38, 0, 0, 0, 12,
          0, 0.35, 0, 0, 9,
          0, 0, 0.33, 0, 8,
          0, 0, 0, 1, 0,
        ]),
        child: TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.transcar',
        ),
      ),
      MarkerLayer(markers: [
        const Marker(
          point: destination,
          child: Icon(Icons.location_on, color: TranscarColors.text, size: 36, shadows: [Shadow(blurRadius: 5)]),
        ),
        if (widget.position != null)
          Marker(
            point: widget.position!,
            child: const Icon(Icons.directions_car_filled, color: TranscarColors.text, size: 34, shadows: [Shadow(blurRadius: 5)]),
          ),
      ]),
    ],
  );
}
