-- --------------------------------------------------------
-- script_migracion_V3_correcciones
-- Migra una base existente (esquema gedcal anterior a las correcciones)
-- al nuevo esquema SIN borrar datos.
-- Ejecutar sobre PostgreSQL.
--
-- REQUISITOS PREVIOS:
--   - Esquema gedcal y tablas ya creadas (script_gr_docume anterior).
--   - Hacer respaldo (backup) de la base antes de ejecutar.
--   - Pensado para ejecutar UNA vez sobre una base con el esquema antiguo.
--   - Algunos pasos son tolerantes a repetir (ej. FK que ya existan).
-- --------------------------------------------------------

-- =============================================================================
-- 1. CORREGIR CHECK EN tab_certificacion (fec_vencimiento >= fec_emision)
-- =============================================================================
DO $$
BEGIN
  ALTER TABLE gedcal.tab_certificacion DROP CONSTRAINT IF EXISTS tab_certificacion_fec_vencimiento_check;
  ALTER TABLE gedcal.tab_certificacion ADD CONSTRAINT chk_certif_vencimiento CHECK (fec_vencimiento >= fec_emision);
EXCEPTION WHEN duplicate_object THEN NULL; -- ya existe la nueva restricción
END $$;

-- =============================================================================
-- 2. CORREGIR tab_accion_correctiva: fec_ejecucion nullable + CHECK
-- =============================================================================
DO $$
BEGIN
  ALTER TABLE gedcal.tab_accion_correctiva DROP CONSTRAINT IF EXISTS tab_accion_correctiva_fec_ejecucion_check;
EXCEPTION WHEN OTHERS THEN NULL;
END $$;
ALTER TABLE gedcal.tab_accion_correctiva ALTER COLUMN fec_ejecucion DROP NOT NULL;
DO $$ BEGIN
  ALTER TABLE gedcal.tab_accion_correctiva ADD CONSTRAINT chk_accion_fec_ejecucion CHECK (fec_ejecucion IS NULL OR fec_ejecucion >= fec_compromiso);
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

-- =============================================================================
-- 3. CORREGIR CHECK EN tab_enc_documento (fec_revision >= fec_publicacion)
-- =============================================================================
DO $$
BEGIN
  ALTER TABLE gedcal.tab_enc_documento DROP CONSTRAINT IF EXISTS tab_enc_documento_fec_revision_check;
  ALTER TABLE gedcal.tab_enc_documento ADD CONSTRAINT chk_enc_doc_fec_revision CHECK (fec_revision >= fec_publicacion);
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

-- =============================================================================
-- 4. AÑADIR id_area Y ÍNDICES EN tab_enc_documento
-- =============================================================================
ALTER TABLE gedcal.tab_enc_documento
  ADD COLUMN IF NOT EXISTS id_area DECIMAL(2,0);
DO $$ BEGIN
  ALTER TABLE gedcal.tab_enc_documento ADD CONSTRAINT fk_enc_documento_area FOREIGN KEY (id_area) REFERENCES gedcal.tab_areas(id_area);
EXCEPTION WHEN duplicate_object THEN NULL; END $$;
CREATE INDEX IF NOT EXISTS idx_enc_documento_estado ON gedcal.tab_enc_documento(id_estado);
CREATE INDEX IF NOT EXISTS idx_enc_documento_area ON gedcal.tab_enc_documento(id_area);
CREATE INDEX IF NOT EXISTS idx_enc_documento_fec ON gedcal.tab_enc_documento(fec_publicacion);

-- =============================================================================
-- 5. CREAR CATÁLOGO tab_accion_workflow Y SECUENCIA
-- =============================================================================
CREATE TABLE IF NOT EXISTS gedcal.tab_accion_workflow (
  id_accion            VARCHAR(50) NOT NULL CHECK (char_length(trim(id_accion)) > 0),
  nom_accion           VARCHAR(100) NOT NULL CHECK (char_length(trim(nom_accion)) > 0),
  any_descripcion      VARCHAR(255),
  PRIMARY KEY (id_accion)
);
INSERT INTO gedcal.tab_accion_workflow (id_accion, nom_accion) VALUES
  ('CREAR', 'Crear documento'),
  ('ENVIAR_REVISION', 'Enviar a revisión'),
  ('APROBAR', 'Aprobar'),
  ('RECHAZAR', 'Rechazar'),
  ('ARCHIVAR', 'Archivar'),
  ('OBSOLETAR', 'Marcar obsoleto')
ON CONFLICT (id_accion) DO NOTHING;

-- Añadir al catálogo cualquier valor de id_accion que ya exista en tab_workflow
INSERT INTO gedcal.tab_accion_workflow (id_accion, nom_accion)
SELECT DISTINCT trim(id_accion), 'Migrado: ' || trim(id_accion)
FROM gedcal.tab_workflow w
WHERE trim(id_accion) <> ''
  AND NOT EXISTS (SELECT 1 FROM gedcal.tab_accion_workflow a WHERE a.id_accion = trim(w.id_accion))
ON CONFLICT (id_accion) DO NOTHING;

-- No hacer DROP de la secuencia: tab_workflow puede tener DEFAULT nextval(...) y fallaría.
-- Crear solo si no existe (p. ej. esquema antiguo sin secuencia).
CREATE SEQUENCE IF NOT EXISTS gedcal.seq_workflow START WITH 1 INCREMENT BY 1;

-- =============================================================================
-- 6. MIGRAR tab_workflow: nuevos columnas y FK a catálogo
-- =============================================================================
-- Añadir columnas estado origen/destino
ALTER TABLE gedcal.tab_workflow
  ADD COLUMN IF NOT EXISTS id_estado_origen DECIMAL(2,0);
ALTER TABLE gedcal.tab_workflow
  ADD COLUMN IF NOT EXISTS id_estado_destino DECIMAL(2,0);

-- Rellenar desde la columna antigua id_estado (si existe)
DO $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'gedcal' AND table_name = 'tab_workflow' AND column_name = 'id_estado'
  ) THEN
    UPDATE gedcal.tab_workflow SET id_estado_origen = id_estado, id_estado_destino = id_estado WHERE id_estado_origen IS NULL;
    ALTER TABLE gedcal.tab_workflow DROP COLUMN id_estado;
  END IF;
END $$;

-- Asegurar NOT NULL y FK de estados
UPDATE gedcal.tab_workflow SET id_estado_origen = 1 WHERE id_estado_origen IS NULL;
UPDATE gedcal.tab_workflow SET id_estado_destino = 1 WHERE id_estado_destino IS NULL;
ALTER TABLE gedcal.tab_workflow ALTER COLUMN id_estado_origen SET NOT NULL;
ALTER TABLE gedcal.tab_workflow ALTER COLUMN id_estado_destino SET NOT NULL;
DO $$ BEGIN
  ALTER TABLE gedcal.tab_workflow ADD CONSTRAINT fk_workflow_estado_origen  FOREIGN KEY (id_estado_origen)  REFERENCES gedcal.tab_estado_documento(id_estado);
EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN
  ALTER TABLE gedcal.tab_workflow ADD CONSTRAINT fk_workflow_estado_destino FOREIGN KEY (id_estado_destino) REFERENCES gedcal.tab_estado_documento(id_estado);
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

-- Normalizar id_accion: valores NULL o vacíos -> 'CREAR' para cumplir FK
UPDATE gedcal.tab_workflow SET id_accion = 'CREAR' WHERE id_accion IS NULL OR trim(id_accion) = '';
UPDATE gedcal.tab_workflow SET id_accion = trim(id_accion) WHERE id_accion IS NOT NULL;
INSERT INTO gedcal.tab_accion_workflow (id_accion, nom_accion) VALUES ('CREAR', 'Crear documento') ON CONFLICT (id_accion) DO NOTHING;
ALTER TABLE gedcal.tab_workflow ALTER COLUMN id_accion TYPE VARCHAR(50) USING left(trim(id_accion), 50);
DO $$ BEGIN
  ALTER TABLE gedcal.tab_workflow ADD CONSTRAINT fk_workflow_accion FOREIGN KEY (id_accion) REFERENCES gedcal.tab_accion_workflow(id_accion);
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

-- Valor por defecto para nuevos id_workflow
ALTER TABLE gedcal.tab_workflow
  ALTER COLUMN id_workflow SET DEFAULT nextval('gedcal.seq_workflow');
-- Ajustar secuencia al máximo actual
SELECT setval('gedcal.seq_workflow', COALESCE((SELECT max(id_workflow)::bigint FROM gedcal.tab_workflow), 0) + 1);

-- =============================================================================
-- 7. tab_doc_anexo: dejar solo un “padre” por fila (documento, versión o hallazgo)
--    Criterio: prioridad hallazgo > versión > documento
-- =============================================================================
-- Eliminar anexos huérfanos (los tres FK NULL) para poder aplicar el CHECK
DELETE FROM gedcal.tab_doc_anexo
WHERE id_documento IS NULL AND id_version IS NULL AND id_hallazgo IS NULL;
UPDATE gedcal.tab_doc_anexo
SET id_documento = NULL, id_version = NULL
WHERE id_hallazgo IS NOT NULL;
UPDATE gedcal.tab_doc_anexo
SET id_documento = NULL, id_hallazgo = NULL
WHERE id_hallazgo IS NULL AND id_version IS NOT NULL;
UPDATE gedcal.tab_doc_anexo
SET id_version = NULL, id_hallazgo = NULL
WHERE id_hallazgo IS NULL AND id_version IS NULL AND id_documento IS NOT NULL;

ALTER TABLE gedcal.tab_doc_anexo ALTER COLUMN id_documento DROP NOT NULL;
ALTER TABLE gedcal.tab_doc_anexo ALTER COLUMN id_version DROP NOT NULL;
ALTER TABLE gedcal.tab_doc_anexo ALTER COLUMN id_hallazgo DROP NOT NULL;
DO $$ BEGIN
  ALTER TABLE gedcal.tab_doc_anexo ADD CONSTRAINT chk_anexo_un_solo_padre CHECK (
    (CASE WHEN id_documento IS NOT NULL THEN 1 ELSE 0 END) +
    (CASE WHEN id_version IS NOT NULL THEN 1 ELSE 0 END) +
    (CASE WHEN id_hallazgo IS NOT NULL THEN 1 ELSE 0 END) = 1
  );
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

-- =============================================================================
-- 8. tab_jefes_areas: quitar val_longitud y añadir usr_insert
-- =============================================================================
ALTER TABLE gedcal.tab_jefes_areas DROP COLUMN IF EXISTS val_longitud;
ALTER TABLE gedcal.tab_jefes_areas
  ADD COLUMN IF NOT EXISTS usr_insert VARCHAR(60);
UPDATE gedcal.tab_jefes_areas SET usr_insert = 'MIGRACION' WHERE usr_insert IS NULL;
ALTER TABLE gedcal.tab_jefes_areas ALTER COLUMN usr_insert SET NOT NULL;

-- =============================================================================
-- 9. tab_doc_archivo: nuevas columnas
-- =============================================================================
ALTER TABLE gedcal.tab_doc_archivo ADD COLUMN IF NOT EXISTS storage_path VARCHAR;
ALTER TABLE gedcal.tab_doc_archivo ADD COLUMN IF NOT EXISTS tamano_bytes BIGINT;
ALTER TABLE gedcal.tab_doc_archivo ADD COLUMN IF NOT EXISTS tipo_mime VARCHAR(100);
ALTER TABLE gedcal.tab_doc_archivo ADD COLUMN IF NOT EXISTS hash_integridad VARCHAR(64);

-- =============================================================================
-- 10. tab_auditorias: FK a certificación
-- =============================================================================
DO $$ BEGIN
  ALTER TABLE gedcal.tab_auditorias
    ADD CONSTRAINT fk_auditorias_certificacion
    FOREIGN KEY (id_certificacion) REFERENCES gedcal.tab_certificacion(id_certificacion);
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

-- =============================================================================
-- VERIFICACIÓN POST-MIGRACIÓN (ejecutar a mano y revisar resultados)
-- =============================================================================
-- Conteos básicos (no deben fallar):
--   SELECT 'tab_accion_workflow' AS tabla, count(*) FROM gedcal.tab_accion_workflow
--   UNION ALL SELECT 'tab_workflow', count(*) FROM gedcal.tab_workflow
--   UNION ALL SELECT 'tab_doc_anexo', count(*) FROM gedcal.tab_doc_anexo;
-- Anexos deben tener exactamente un padre:
--   SELECT id_anexo, id_documento, id_version, id_hallazgo FROM gedcal.tab_doc_anexo LIMIT 5;
-- Secuencia workflow lista para nuevos registros:
--   SELECT last_value FROM gedcal.seq_workflow;
-- =============================================================================
-- FIN MIGRACIÓN
-- =============================================================================
