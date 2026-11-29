# Instrucciones para trabajar en FitLife

- Sigue el [contrato técnico](docs/CONTRACT.md) y la fase activa de la hoja de ruta del equipo (`FITLIFE_ROADMAP.md`, compartida con el encargo).
- Conserva Flutter/Dart, Provider, repositorios, SQLite y SharedPreferences. Usa español en la interfaz e inglés en los identificadores.
- Prioriza Android y conserva las plataformas existentes. Identifica qué plataformas y dispositivos se probaron.
- Trabaja en la carpeta principal de FitLife. Si una fase necesita una rama de Git, úsala en ese mismo directorio. Evita crear carpetas o directorios de trabajo vinculados por fase.
- Mantén los cambios acotados a la fase actual. Justifica las dependencias y migraciones propuestas. Conserva los datos existentes y verifica las migraciones con bases de prueba de la versión anterior.
- Ejecuta `flutter analyze` y `flutter test` antes de proponer la integración. Añade pruebas de regresión donde hagan falta. Registra los resultados reales, los fallos y las verificaciones pendientes.
- Usa datos ficticios en pruebas, capturas y registros. Excluye credenciales e información personal o de salud del repositorio y de los informes.
- Actualiza la documentación afectada y explica cómo se reproduce y cómo funciona cada cambio para que el equipo pueda mantenerlo y defenderlo.
