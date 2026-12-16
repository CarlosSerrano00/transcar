# Transcar

Aplicación Flutter para demostrar el seguimiento de un traslado, la detección de
movimientos bruscos y el chat entre conductor y supervisor. Utiliza MVVM,
Supabase Realtime, flutter_map/OpenStreetMap y OpenRouteService.

## Diseño

La interfaz Android es vertical y tiene tres pantallas: inicio, conductor y
supervisor. El simulador está en la tarjeta del sensor; el chat es compartido
por ambas pantallas de rol y, en supervisor, se abre arrastrando el panel inferior.
El mapa oscurece los mosaicos visualmente, sin cambiar de proveedor.

La paleta y los componentes reutilizables están en
`lib/presentation/transcar_theme.dart`: fondo negro y marrón (`#100C0B`,
`#50342F`), texto claro (`#F9F4F1`), texto secundario (`#CBBAB2`) y acento
rojo/ámbar (`#EC6A43`) para alertas y la insignia simulada. La tipografía
utiliza Roboto del sistema Android. `chat_panel.dart` contiene las burbujas y
la entrada compartidas.

## Alcance y seguridad

- Solo se mantienen el sensor y el envío de posiciones mientras el rol de
  conductor está abierto. No está implementado el seguimiento en segundo plano.
- El detector utiliza magnitud de aceleración sin gravedad: puede confundir
  baches, curvas o aceleraciones con frenazos. No es un sistema certificado de
  detección de accidentes o infracciones. La posición del evento es la última
  obtenida; si tiene más de 30 segundos, se registra el evento sin posición.
- El esquema permite lectura y escritura anónimas para la demostración. Elegir
  un rol **no autentica** al usuario. No usar con datos reales o sensibles.
- Las claves incluidas con `--dart-define` pueden extraerse del APK. No incluir
  la clave `service_role`, claves secretas de Supabase ni credenciales privadas.
  La clave de OpenRouteService quedará expuesta; limitar su uso según las
  opciones del proveedor.
- Las rutas dependen de conectividad, cobertura y disponibilidad del servicio;
  la duración es una estimación, no necesariamente basada en tráfico en vivo.

## Configuración

1. Crear un proyecto de Supabase destinado a pruebas con datos ficticios.
2. Ejecutar `supabase/schema.sql` en el editor SQL de ese proyecto. El script
   crea las tablas y políticas de demostración, y habilita Realtime para ellas.
   Revisar antes de ejecutarlo; no aplicarlo a una base de datos de producción.
3. Crear una cuenta y una clave de Directions de OpenRouteService. Comprobar
   sus condiciones y la idoneidad de enviar coordenadas al proveedor.
4. En PowerShell, definir las variables en la sesión local, sin publicarlas:

   ```powershell
   $env:SUPABASE_URL = 'URL_DEL_PROYECTO'
   $env:SUPABASE_ANON_KEY = 'CLAVE_PUBLICABLE_O_ANON'
   $env:ORS_API_KEY = 'CLAVE_OPENROUTESERVICE'
   ```

5. Instalar dependencias y ejecutar en Android:

   ```powershell
   flutter pub get
   flutter run --dart-define="SUPABASE_URL=$env:SUPABASE_URL" --dart-define="SUPABASE_ANON_KEY=$env:SUPABASE_ANON_KEY" --dart-define="ORS_API_KEY=$env:ORS_API_KEY"
   ```

Sin la URL y la clave pública de Supabase, la aplicación mostrará un error de
configuración. Sin la clave de rutas, el mapa y el chat pueden funcionar, pero
la consulta de tiempo de llegada fallará de forma explícita.

## APK de prueba en modo release

```powershell
flutter build apk --release --dart-define="SUPABASE_URL=$env:SUPABASE_URL" --dart-define="SUPABASE_ANON_KEY=$env:SUPABASE_ANON_KEY" --dart-define="ORS_API_KEY=$env:ORS_API_KEY"
```

El resultado se genera en `build/app/outputs/flutter-apk/app-release.apk`.
La configuración Android inicial lo firma con la clave de depuración: sirve para
pruebas, no para publicar. Para distribución se necesita configurar una clave
de firma de release propia.

## Pruebas

```powershell
flutter analyze
flutter test
```

Para validar Realtime, el sensor y GPS se necesitan el proyecto Supabase
configurado y dispositivos Android. Completar `VERIFICACION.md` con los
resultados reales y capturas propias en `evidencias/`.
