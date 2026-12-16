# Verificación

| Funcionalidad | Escenario | Cómo lo probé | Resultado | Evidencia |
|---|---|---|---|---|
| Selección de rol | Entrar como conductor o supervisor | Hay una pantalla con botones para ingresar a cada pantalla correspondiente a cada rol, entonces seleccioné cada uno y me abrió la pantalla correcta| Cumple | |
| Selección de rol | Salir del rol y detener el envío de posiciones | Interactuando con un botón de Salir que se encuentra en la parte superior derecha de cada rol | Cumple | |
| Detección de frenazos | Lectura actualizada del sensor e indicación de fuente real o simulada | Revisando la lectura en la pantalla de conductor y como esta se actualiza | Cumple | |
| Detección de frenazos | Frenazo aislado guardado con posición, sin aviso al supervisor | Simulando un frenazo se muestra como guardado  | Cumple | |
| Detección de frenazos | Dos frenazos en menos de un minuto generan aviso y mensaje del sistema | Simulando dos frenazos y revisando la alerta | Cumple | |
| Detección de frenazos | Frenazos separados por más de un minuto no generan aviso | Simulando un frenazo y luego otro después de un minuto | Cumple | |
| Posición en el mapa | Posición guardada cada 15 segundos y marcador actualizado sin recargar |  | | |
| Posición en el mapa | Permiso de ubicación denegado muestra explicación sin cerrar la aplicación | | | |
| Tiempo estimado de llegada | Consulta de distancia y tiempo por carretera al entrar o actualizar | | | |
| Tiempo estimado de llegada | Falla de la API muestra error y permite reintentar | | | |
| Chat | Mensajes entre roles aparecen en tiempo real | | | |
| Chat | Historial ordenado con mensajes del sistema diferenciados | | | |
