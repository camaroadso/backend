# Modelo GEDCAL – Gestión documental y calidad

## Archivos

| Archivo | Uso |
|--------|-----|
| **script_gr_docume_V3.sql** | Crear el esquema desde cero (borra y recrea tablas). Usar en bases nuevas o cuando no importe perder datos. |
| **script_migracion_V3_correcciones.sql** | Migrar una base **ya existente** al esquema corregido **sin borrar datos**. Solo para PostgreSQL. |

## Cuándo usar cada uno

- **Base nueva o se puede borrar todo** → ejecutar solo `script_gr_docume_V3.sql`.
- **Base con datos que hay que conservar** → hacer **backup**, luego ejecutar `script_migracion_V3_correcciones.sql`.

## Antes de migrar

1. Hacer **copia de seguridad** de la base.
2. Comprobar que el esquema `gedcal` y las tablas existen (versión anterior al script V3 corregido).
3. Ejecutar la migración en ventana de mantenimiento si es producción.

## Después de migrar

En el propio script hay una sección **VERIFICACIÓN POST-MIGRACIÓN** con consultas sugeridas para comprobar conteos, anexos con un solo padre y la secuencia de workflow.

## Cambios que aplica la migración

- Ajuste de CHECK en certificación, acción correctiva y encabezado documental.
- Catálogo de acciones de workflow y FK desde `tab_workflow`.
- Workflow con estado origen y destino y secuencia para `id_workflow`.
- Anexos con un solo padre (documento, versión o hallazgo); prioridad: hallazgo > versión > documento.
- `tab_jefes_areas` sin `val_longitud` y con `usr_insert`.
- Nuevas columnas en `tab_doc_archivo` (ruta, tamaño, MIME, hash).
- Área opcional en documento y FK de auditorías a certificación.
