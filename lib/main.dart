import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'data/transcar_repository.dart';
import 'presentation/role_screen.dart';
import 'presentation/transcar_theme.dart';

const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseKey = String.fromEnvironment('SUPABASE_ANON_KEY');
const orsKey = String.fromEnvironment('ORS_API_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (supabaseUrl.isEmpty || supabaseKey.isEmpty) {
    runApp(const ConfigurationApp());
    return;
  }
  try {
    await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseKey);
    runApp(TranscarApp(repository: TranscarRepository(Supabase.instance.client)));
  } catch (error) {
    runApp(ConfigurationApp(error: error.toString()));
  }
}

class ConfigurationApp extends StatelessWidget {
  const ConfigurationApp({super.key, this.error});

  final String? error;

  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            error == null
                ? 'Falta configurar SUPABASE_URL y SUPABASE_ANON_KEY. Consulta el README.'
                : 'No se pudo iniciar Supabase: $error',
          ),
        ),
      ),
    ),
  );
}

class TranscarApp extends StatelessWidget {
  const TranscarApp({super.key, required this.repository});

  final TranscarRepository repository;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Transcar',
    theme: transcarTheme(),
    home: HomeScreen(repository: repository),
  );
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.repository});

  final TranscarRepository repository;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: TranscarBackground(
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 86,
                    height: 86,
                    decoration: BoxDecoration(
                      color: TranscarColors.surface,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: TranscarColors.border),
                    ),
                    child: const Icon(Icons.directions_car_outlined, size: 46),
                  ),
                  const SizedBox(height: 22),
                  Text('Transcar', style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  const Text('Traslados conectados', style: TextStyle(color: TranscarColors.muted)),
                  const SizedBox(height: 56),
                  TranscarButton(
                    label: 'Entrar como conductor',
                    icon: Icons.directions_car_outlined,
                    onPressed: () => _enter(context, 'conductor'),
                  ),
                  const SizedBox(height: 14),
                  TranscarButton(
                    label: 'Entrar como supervisor',
                    icon: Icons.map_outlined,
                    secondary: true,
                    onPressed: () => _enter(context, 'supervisor'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );

  void _enter(BuildContext context, String role) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => RoleScreen(role: role, repository: repository, orsKey: orsKey),
      ),
    );
  }
}
