# Verificación

| Funcionalidad | Escenario | Cómo lo probé | Resultado | Evidencia |
|---|---|---|---|---|
| Selección de rol | Entrar como conductor o supervisor | Hay una pantalla con botones para ingresar a cada pantalla correspondiente a cada rol, entonces seleccioné cada uno y me abrió la pantalla correcta| Cumple | ![Pantalla de inicio](evidencias/01-inicio.png) |
| Selección de rol | Salir del rol y detener el envío de posiciones | Interactuando con un botón de Salir que se encuentra en la parte superior derecha de cada rol | Cumple | ![Botón Salir](evidencias/02-salir.png) |
| Detección de frenazos | Lectura actualizada del sensor e indicación de fuente real o simulada | Revisando la lectura en la pantalla de conductor y como esta se actualiza | Cumple | ![Lectura del sensor](evidencias/03-sensor.png) |
| Detección de frenazos | Frenazo aislado guardado con posición, sin aviso al supervisor | Simulando un frenazo se muestra como guardado  | Cumple | ![Frenazo guardado](evidencias/04-frenazo.png) |
| Detección de frenazos | Dos frenazos en menos de un minuto generan aviso y mensaje del sistema | Simulando dos frenazos y revisando la alerta | Cumple | ![Aviso de conducción brusca](evidencias/05-alerta.png) |
| Detección de frenazos | Frenazos separados por más de un minuto no generan aviso | Simulando un frenazo y luego otro después de un minuto | Cumple | ![Frenazo guardado](evidencias/04-frenazo.png) |
| Posición en el mapa | Posición guardada cada 15 segundos y marcador actualizado sin recargar | Revisando las posiciones que se muestran en Supervisor | Cumple | ![Tarjeta de tiempo estimado](evidencias/06-ruta.png) |
| Posición en el mapa | Permiso de ubicación denegado muestra explicación sin cerrar la aplicación | Sali de la aplicación y quite el permiso para poder rechazarlo al entrar | Cumple | ![Permiso de ubicación denegado](evidencias/08-permiso.png) |
| Tiempo estimado de llegada | Consulta de distancia y tiempo por carretera al entrar o actualizar | Revisando con el boton de actualizar en supervisor | Cumple | ![Tiempo estimado](evidencias/06-ruta.png) ![Tiempo estimado al actualizar](evidencias/07-ruta.png) |
| Tiempo estimado de llegada | Falla de la API muestra error y permite reintentar | Quitando internet y datos para recibir el mensaje en supervisor | Cumple | ![Error al calcular la ruta](evidencias/09-error-ruta.png) |
| Chat | Mensajes entre roles aparecen en tiempo real | Con dos dispositivos y enviando mensajes en el apartado de chat| Cumple | ![Mensajes en el chat](evidencias/10-chat.png) |
| Chat | Historial ordenado con mensajes del sistema diferenciados | Revisando el chat viendo mensajes pasados | Cumple | ![Historial y mensajes del sistema](evidencias/11-historial.png) |
