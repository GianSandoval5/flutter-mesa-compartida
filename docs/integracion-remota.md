# Sustituir MobileLab por un backend remoto

MobileLab 1.1.0 es el proveedor real en desarrollo y CI, no un servicio alojado. Para producción:

1. Implementa `GatheringRepository` manteniendo los modelos del dominio.
2. Usa HTTPS, identidad y tokens breves fuera del código fuente.
3. Autoriza cada operación por reunión y rol de participante.
4. Añade ETag o una versión explícita para resolver ediciones simultáneas.
5. Define límites, paginación, borrado, auditoría y retención.
6. Inyecta el adaptador remoto desde `main.dart`; conserva MobileLab para pruebas.

Las rutas de producción pueden diferir de `/api/gatherings` y `/api/dish-commitments` mientras respeten el contrato. `--dart-define` no es un almacén de secretos.
