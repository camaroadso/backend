-- --------------------------------------------------------
-- script_triggers_gr_docume
-- Script PL/pgSQL para la creación de todos los triggers del
-- módulo de gestión documental y calidad (GEDCAL).
-- Autores: Celso Andres Martinez & Jonathan David Marquez
----------------------------------------------------------
-- ============================================================
-- ÍNDICE DE TRIGGERS
-- ============================================================
--- GRUPO 1 — TRAZABILIDAD (fec_update automático)
--   trg_upd_tab_usuario          → tab_usuario
--   trg_upd_tab_jefes            → tab_jefes
--   trg_upd_tab_areas            → tab_areas
--   trg_upd_tab_riesgos          → tab_riesgos
--   trg_upd_tab_normas           → tab_normas
--   trg_upd_tab_certificacion    → tab_certificacion
--   trg_upd_tab_estado_documento → tab_estado_documento
--   trg_upd_tab_roles_usuario    → tab_roles_usuario
--   trg_upd_tab_jefes_areas      → tab_jefes_areas
--   trg_upd_tab_enc_documento    → tab_enc_documento
--   trg_upd_tab_det_documento    → tab_det_documento
--   trg_upd_tab_procesos         → tab_procesos
--   trg_upd_tab_auditorias       → tab_auditorias
--   trg_upd_tab_hallazgo         → tab_hallazgo
--   trg_upd_tab_accion_correctiva→ tab_accion_correctiva

--- GRUPO 2 — NORMALIZACIÓN EN INSERT/UPDATE
--   trg_norm_usuario             → mayúsculas y nombre completo (tab_usuario)
--   trg_norm_jefes               → mayúsculas y nombre completo (tab_jefes)
--   trg_norm_nom_area            → mayúsculas (tab_areas)
--   trg_norm_nom_rol             → mayúsculas (tab_roles)
--   trg_norm_enc_documento       → mayúsculas en tipo_documento (tab_enc_documento)
--   trg_norm_accion_workflow_id  → UPPER/TRIM en id_accion (tab_workflow)
--
--- GRUPO 3 — CICLO DE VIDA DOCUMENTAL
--   trg_estado_enc_documento     → sincroniza ind_vigencia con id_estado (tab_enc_documento)
--   trg_workflow_valida_transicion → valida transiciones de estado permitidas (tab_workflow)
--   trg_workflow_aplica_estado   → aplica id_estado_destino al documento (tab_workflow)
--   trg_nueva_version_workflow   → registra CREAR en workflow al insertar versión (tab_det_documento)

--- GRUPO 4 — INTEGRIDAD DE NEGOCIO
--   trg_bloqueo_workflow         → impide modificar registros de workflow (historial inmutable)
--   trg_certif_vencimiento       → bloquea UPDATE de fec_vencimiento a fecha anterior a hoy
--   trg_accion_correctiva_estado → auto-cierra acción cuando fec_ejecucion es cargada
--   trg_hallazgo_cierre          → cierra hallazgo cuando todas sus acciones están CERRADAS
--   trg_doc_obsoleto_vigencia    → marca obsoleto si hay una versión APROBADA más nueva
-- ============================================================

-- ============================================================
-- ╔══════════════════════════════════════════════════════════╗
-- ║  GRUPO 1 — TRAZABILIDAD                                  ║
-- ║  Función genérica que estampa fec_update = now()         ║
-- ║  en cualquier UPDATE. Cada tabla tiene su propio trigger ║
-- ║  que llama a su función dedicada para claridad.          ║
-- ╚══════════════════════════════════════════════════════════╝
-- ============================================================

-- -------------------------------------------------------
-- FUNCIÓN: fun_trg_set_fec_update
-- PROPÓSITO: Estampa automáticamente la fecha y hora del
--   sistema en fec_update cada vez que una fila es
--   modificada. Evita que el desarrollador olvide hacerlo
--   manualmente y garantiza consistencia en toda la traza.
-- APLICA A: Cualquier tabla con columna fec_update.
-- -------------------------------------------------------
CREATE OR REPLACE FUNCTION gedcal.fun_trg_set_fec_update() 
RETURNS TRIGGER AS
$BODY$
    BEGIN
-- Se sobreescribe siempre con la hora del servidor, ignorando cualquier valor que el caller haya enviado.
        NEW.fec_update := now(); -- estampa la fecha y hora actual del sistema en cada UPDATE
        RETURN NEW;
    END;
$BODY$
LANGUAGE PLPGSQL;
-- -------------------------------------------------------
-- TRIGGER: trg_upd_tab_usuario
-- EVENTO: BEFORE UPDATE en tab_usuario
-- -------------------------------------------------------
DROP TRIGGER IF EXISTS trg_upd_tab_usuario ON gedcal.tab_usuario;
CREATE TRIGGER trg_upd_tab_usuario
BEFORE UPDATE ON gedcal.tab_usuario FOR EACH ROW EXECUTE FUNCTION gedcal.fun_trg_set_fec_update();
-- -------------------------------------------------------
-- TRIGGER: trg_upd_tab_jefes
-- EVENTO: BEFORE UPDATE en tab_jefes
-- -------------------------------------------------------
DROP TRIGGER IF EXISTS trg_upd_tab_jefes ON gedcal.tab_jefes;
CREATE TRIGGER trg_upd_tab_jefes
BEFORE UPDATE ON gedcal.tab_jefesFOR EACH ROW EXECUTE FUNCTION gedcal.fun_trg_set_fec_update();
-- -------------------------------------------------------
-- TRIGGER: trg_upd_tab_areas
-- EVENTO: BEFORE UPDATE en tab_areas
-- -------------------------------------------------------
DROP TRIGGER IF EXISTS trg_upd_tab_areas ON gedcal.tab_areas;
CREATE TRIGGER trg_upd_tab_areas
BEFORE UPDATE ON gedcal.tab_areas FOR EACH ROW EXECUTE FUNCTION gedcal.fun_trg_set_fec_update();
-- -------------------------------------------------------
-- TRIGGER: trg_upd_tab_riesgos
-- EVENTO: BEFORE UPDATE en tab_riesgos
-- -------------------------------------------------------
DROP TRIGGER IF EXISTS trg_upd_tab_riesgos ON gedcal.tab_riesgos;
CREATE TRIGGER trg_upd_tab_riesgos
BEFORE UPDATE ON gedcal.tab_riesgos FOR EACH ROW EXECUTE FUNCTION gedcal.fun_trg_set_fec_update();
-- -------------------------------------------------------
-- TRIGGER: trg_upd_tab_normas
-- EVENTO: BEFORE UPDATE en tab_normas
-- -------------------------------------------------------
DROP TRIGGER IF EXISTS trg_upd_tab_normas ON gedcal.tab_normas;
CREATE TRIGGER trg_upd_tab_normas
BEFORE UPDATE ON gedcal.tab_normas FOR EACH ROW EXECUTE FUNCTION gedcal.fun_trg_set_fec_update();
-- -------------------------------------------------------
-- TRIGGER: trg_upd_tab_certificacion
-- EVENTO: BEFORE UPDATE en tab_certificacion
-- -------------------------------------------------------
DROP TRIGGER IF EXISTS trg_upd_tab_certificacion ON gedcal.tab_certificacion;
CREATE TRIGGER trg_upd_tab_certificacion
BEFORE UPDATE ON gedcal.tab_certificacion FOR EACH ROW EXECUTE FUNCTION gedcal.fun_trg_set_fec_update();
-- -------------------------------------------------------
-- TRIGGER: trg_upd_tab_estado_documento
-- EVENTO: BEFORE UPDATE en tab_estado_documento
-- -------------------------------------------------------
DROP TRIGGER IF EXISTS trg_upd_tab_estado_documento ON gedcal.tab_estado_documento;
CREATE TRIGGER trg_upd_tab_estado_documento
BEFORE UPDATE ON gedcal.tab_estado_documento FOR EACH ROW EXECUTE FUNCTION gedcal.fun_trg_set_fec_update();
-- -------------------------------------------------------
-- TRIGGER: trg_upd_tab_roles_usuario
-- EVENTO: BEFORE UPDATE en tab_roles_usuario
-- -------------------------------------------------------
DROP TRIGGER IF EXISTS trg_upd_tab_roles_usuario ON gedcal.tab_roles_usuario;
CREATE TRIGGER trg_upd_tab_roles_usuario
BEFORE UPDATE ON gedcal.tab_roles_usuario FOR EACH ROW EXECUTE FUNCTION gedcal.fun_trg_set_fec_update();
-- -------------------------------------------------------
-- TRIGGER: trg_upd_tab_jefes_areas
-- EVENTO: BEFORE UPDATE en tab_jefes_areas
-- -------------------------------------------------------
DROP TRIGGER IF EXISTS trg_upd_tab_jefes_areas ON gedcal.tab_jefes_areas;
CREATE TRIGGER trg_upd_tab_jefes_areas
BEFORE UPDATE ON gedcal.tab_jefes_areas FOR EACH ROW EXECUTE FUNCTION gedcal.fun_trg_set_fec_update();
-- -------------------------------------------------------
-- TRIGGER: trg_upd_tab_enc_documento
-- EVENTO: BEFORE UPDATE en tab_enc_documento
-- -------------------------------------------------------
DROP TRIGGER IF EXISTS trg_upd_tab_enc_documento ON gedcal.tab_enc_documento;
CREATE TRIGGER trg_upd_tab_enc_documento
BEFORE UPDATE ON gedcal.tab_enc_documento FOR EACH ROW EXECUTE FUNCTION gedcal.fun_trg_set_fec_update();
-- -------------------------------------------------------
-- TRIGGER: trg_upd_tab_det_documento
-- EVENTO: BEFORE UPDATE en tab_det_documento
-- -------------------------------------------------------
DROP TRIGGER IF EXISTS trg_upd_tab_det_documento ON gedcal.tab_det_documento;
CREATE TRIGGER trg_upd_tab_det_documento
BEFORE UPDATE ON gedcal.tab_det_documento FOR EACH ROW EXECUTE FUNCTION gedcal.fun_trg_set_fec_update();
-- -------------------------------------------------------
-- TRIGGER: trg_upd_tab_procesos
-- EVENTO: BEFORE UPDATE en tab_procesos
-- -------------------------------------------------------
DROP TRIGGER IF EXISTS trg_upd_tab_procesos ON gedcal.tab_procesos;
CREATE TRIGGER trg_upd_tab_procesos
BEFORE UPDATE ON gedcal.tab_procesos FOR EACH ROW EXECUTE FUNCTION gedcal.fun_trg_set_fec_update();
-- -------------------------------------------------------
-- TRIGGER: trg_upd_tab_auditorias
-- EVENTO: BEFORE UPDATE en tab_auditorias
-- -------------------------------------------------------
DROP TRIGGER IF EXISTS trg_upd_tab_auditorias ON gedcal.tab_auditorias;
CREATE TRIGGER trg_upd_tab_auditorias
BEFORE UPDATE ON gedcal.tab_auditorias FOR EACH ROW EXECUTE FUNCTION gedcal.fun_trg_set_fec_update();
-- -------------------------------------------------------
-- TRIGGER: trg_upd_tab_hallazgo
-- EVENTO: BEFORE UPDATE en tab_hallazgo
-- -------------------------------------------------------
DROP TRIGGER IF EXISTS trg_upd_tab_hallazgo ON gedcal.tab_hallazgo;
CREATE TRIGGER trg_upd_tab_hallazgo
BEFORE UPDATE ON gedcal.tab_hallazgo FOR EACH ROW EXECUTE FUNCTION gedcal.fun_trg_set_fec_update();
-- -------------------------------------------------------
-- TRIGGER: trg_upd_tab_accion_correctiva
-- EVENTO: BEFORE UPDATE en tab_accion_correctiva
-- -------------------------------------------------------
DROP TRIGGER IF EXISTS trg_upd_tab_accion_correctiva ON gedcal.tab_accion_correctiva;
CREATE TRIGGER trg_upd_tab_accion_correctiva
BEFORE UPDATE ON gedcal.tab_accion_correctiva FOR EACH ROW EXECUTE FUNCTION gedcal.fun_trg_set_fec_update();
-- ============================================================
-- ╔══════════════════════════════════════════════════════════╗
-- ║  GRUPO 2 — NORMALIZACIÓN                                 ║
-- ║  Estandariza texto en UPPERCASE y elimina espacios       ║
-- ║  sobrantes antes de persistir para garantizar            ║
-- ║  consistencia en búsquedas y reportes.                   ║
-- ╚══════════════════════════════════════════════════════════╝
-- ============================================================

-- -------------------------------------------------------
-- FUNCIÓN: fun_trg_norm_usuario
-- PROPÓSITO: Normaliza nombre, apellido y nombre completo
-- del usuario a UPPERCASE con TRIM para evitar
-- inconsistencias como "juan" vs "JUAN" en reportes.
-- También recalcula com_usuario para garantizar que
-- siempre refleje nom_usuario + ape_usuario actuales.
-- EVENTO: BEFORE INSERT OR UPDATE en tab_usuario
-- -------------------------------------------------------
CREATE OR REPLACE FUNCTION gedcal.fun_trg_norm_usuario()
RETURNS TRIGGER AS
$BODY$
    BEGIN
-- Normalizar nombre: eliminar espacios extremos y pasar a mayúsculas
        NEW.nom_usuario := UPPER(TRIM(NEW.nom_usuario)); -- normalizar a mayúsculas y eliminar espacios extra
-- Normalizar apellido: eliminar espacios extremos y pasar a mayúsculas
        NEW.ape_usuario := UPPER(TRIM(NEW.ape_usuario)); -- normalizar a mayúsculas y eliminar espacios extra
-- Reconstruir nombre completo siempre desde los campos normalizados
-- para evitar que com_usuario quede desincronizado tras un UPDATE parcial
        NEW.com_usuario := NEW.nom_usuario || ' ' || NEW.ape_usuario;
        RETURN NEW;
    END;
$BODY$
LANGUAGE PLPGSQL;
-- Eliminar trigger previo si existía para evitar duplicados
DROP TRIGGER IF EXISTS trg_norm_usuario ON gedcal.tab_usuario;
-- Crear el trigger que llama a la función de normalización en cada INSERT o UPDATE
CREATE TRIGGER trg_norm_usuario
BEFORE INSERT OR UPDATE ON gedcal.tab_usuario FOR EACH ROW EXECUTE FUNCTION gedcal.fun_trg_norm_usuario();
-- -------------------------------------------------------
-- FUNCIÓN: fun_trg_norm_jefes
-- PROPÓSITO: Igual que el anterior pero para tab_jefes.
-- Normaliza nom_jefe, ape_jefe y recalcula com_jefe.
-- EVENTO: BEFORE INSERT OR UPDATE en tab_jefes
-- -------------------------------------------------------
CREATE OR REPLACE FUNCTION gedcal.fun_trg_norm_jefes()
RETURNS TRIGGER AS
$BODY$
    BEGIN
-- Normalizar nombre del jefe a mayúsculas sin espacios extra
        NEW.nom_jefe := UPPER(TRIM(NEW.nom_jefe)); -- normalizar a mayúsculas y eliminar espacios extra
-- Normalizar apellido del jefe a mayúsculas sin espacios extra
        NEW.ape_jefe := UPPER(TRIM(NEW.ape_jefe)); -- normalizar a mayúsculas y eliminar espacios extra
-- Reconstruir nombre completo del jefe siempre desde los campos base
        NEW.com_jefe := NEW.nom_jefe || ' ' || NEW.ape_jefe;
        RETURN NEW;
    END;
$BODY$
LANGUAGE PLPGSQL;
-- Eliminar trigger previo si existía para evitar duplicados
DROP TRIGGER IF EXISTS trg_norm_jefes ON gedcal.tab_jefes;
-- Crear el trigger que llama a la función de normalización en cada INSERT o UPDATE
CREATE TRIGGER trg_norm_jefes
BEFORE INSERT OR UPDATE ON gedcal.tab_jefes FOR EACH ROW EXECUTE FUNCTION gedcal.fun_trg_norm_jefes();
-- -------------------------------------------------------
-- FUNCIÓN: fun_trg_norm_nom_area
-- PROPÓSITO: Normaliza el nombre del área a UPPERCASE con
-- 'TRIM' para garantizar consistencia en catálogos y
-- evitar duplicados silenciosos como "gedcal" vs "GEDCAL".
-- EVENTO: BEFORE INSERT OR UPDATE en tab_areas
-- -------------------------------------------------------
CREATE OR REPLACE FUNCTION gedcal.fun_trg_norm_nom_area()
RETURNS TRIGGER AS
$BODY$
    BEGIN
-- Pasar el nombre del área a mayúsculas y eliminar espacios extremos
        NEW.nom_area := UPPER(TRIM(NEW.nom_area)); -- normalizar a mayúsculas y eliminar espacios extra
        RETURN NEW;
    END;
$BODY$
LANGUAGE PLPGSQL;
-- Eliminar trigger previo si existía para evitar duplicados
DROP TRIGGER IF EXISTS trg_norm_nom_area ON gedcal.tab_areas;
-- Crear el trigger que llama a la función de normalización en cada INSERT o UPDATE
CREATE TRIGGER trg_norm_nom_area
BEFORE INSERT OR UPDATE ON gedcal.tab_areas FOR EACH ROW EXECUTE FUNCTION gedcal.fun_trg_norm_nom_area();
-- -------------------------------------------------------
-- FUNCIÓN: fun_trg_norm_nom_rol
-- PROPÓSITO: Normaliza el nombre del rol a UPPERCASE.
-- Garantiza que roles como "admin" y "ADMIN" no coexistan.
-- EVENTO: BEFORE INSERT OR UPDATE en tab_roles
-- -------------------------------------------------------
CREATE OR REPLACE FUNCTION gedcal.fun_trg_norm_nom_rol()
RETURNS TRIGGER AS
$BODY$
    BEGIN
-- Pasar el nombre del rol a mayúsculas y eliminar espacios extremos
        NEW.nom_rol := UPPER(TRIM(NEW.nom_rol)); -- normalizar a mayúsculas y eliminar espacios extra
        RETURN NEW;
    END;
$BODY$
LANGUAGE PLPGSQL;
-- Eliminar trigger previo si existía para evitar duplicados
DROP TRIGGER IF EXISTS trg_norm_nom_rol ON gedcal.tab_roles;
-- Crear el trigger que llama a la función de normalización en cada INSERT o UPDATE
CREATE TRIGGER trg_norm_nom_rol
BEFORE INSERT OR UPDATE ON gedcal.tab_roles FOR EACH ROW EXECUTE FUNCTION gedcal.fun_trg_norm_nom_rol();
-- -------------------------------------------------------
-- FUNCIÓN: fun_trg_norm_enc_documento
-- PROPÓSITO: Normaliza tipo_documento e id_documento a
-- UPPERCASE con TRIM. Los IDs de documento son códigos
-- de referencia y deben ser siempre consistentes en
-- mayúsculas para evitar FK rotas por casing.
-- EVENTO: BEFORE INSERT OR UPDATE en tab_enc_documento
-- -------------------------------------------------------
CREATE OR REPLACE FUNCTION gedcal.fun_trg_norm_enc_documento()
RETURNS TRIGGER AS
$BODY$
    BEGIN
-- Normalizar el identificador del documento a mayúsculas
        NEW.id_documento   := UPPER(TRIM(NEW.id_documento)); -- normalizar a mayúsculas y eliminar espacios extra
-- Normalizar el tipo de documento a mayúsculas
        NEW.tipo_documento := UPPER(TRIM(NEW.tipo_documento)); -- normalizar a mayúsculas y eliminar espacios extra
-- Normalizar el título eliminando espacios extremos (no se fuerza UPPER porque los títulos pueden tener casing intencional)
        NEW.nom_titulo     := TRIM(NEW.nom_titulo); -- solo eliminar espacios extra, no cambiar el casing del título
        RETURN NEW;
    END;
$BODY$
LANGUAGE PLPGSQL;
-- Eliminar trigger previo si existía para evitar duplicados
DROP TRIGGER IF EXISTS trg_norm_enc_documento ON gedcal.tab_enc_documento;
CREATE TRIGGER trg_norm_enc_documento
BEFORE INSERT OR UPDATE ON gedcal.tab_enc_documento FOR EACH ROW EXECUTE FUNCTION gedcal.fun_trg_norm_enc_documento();
-- -------------------------------------------------------
-- FUNCIÓN: fun_trg_norm_accion_workflow_id
-- PROPÓSITO: Normaliza id_accion en tab_workflow a
-- UPPER+TRIM antes de insertar, para que siempre
-- coincida con las claves del catálogo tab_accion_workflow
-- aunque el caller envíe "crear" en lugar de "CREAR".
-- EVENTO: BEFORE INSERT en tab_workflow
-- -------------------------------------------------------
CREATE OR REPLACE FUNCTION gedcal.fun_trg_norm_accion_workflow_id()
RETURNS TRIGGER AS
$BODY$
    BEGIN
-- Normalizar el código de acción para que la FK no falle por casing
        NEW.id_accion := UPPER(TRIM(NEW.id_accion)); -- normalizar a mayúsculas y eliminar espacios extra
        RETURN NEW;
    END;
$BODY$
LANGUAGE PLPGSQL;
-- Eliminar trigger previo si existía para evitar duplicados
DROP TRIGGER IF EXISTS trg_norm_accion_workflow_id ON gedcal.tab_workflow;
-- Crear el trigger que llama a la función de normalización en cada INSERT
CREATE TRIGGER trg_norm_accion_workflow_id
BEFORE INSERT ON gedcal.tab_workflow FOR EACH ROW EXECUTE FUNCTION gedcal.fun_trg_norm_accion_workflow_id();
-- ============================================================
-- ╔══════════════════════════════════════════════════════════╗
-- ║  GRUPO 3 — CICLO DE VIDA DOCUMENTAL                      ║
-- ║  Automatiza las transiciones de estado y mantiene la     ║
-- ║  coherencia entre el historial de workflow y el estado   ║
-- ║  vigente del documento.                                  ║
-- ╚══════════════════════════════════════════════════════════╝
-- ============================================================

-- -------------------------------------------------------
-- FUNCIÓN: fun_trg_estado_enc_documento
-- PROPÓSITO: Mantiene sincronizado ind_vigencia con
-- id_estado del encabezado documental.
-- Regla de negocio:
-- APROBADO (3)  → ind_vigencia = TRUE
-- Cualquier otro estado → ind_vigencia = FALSE
-- Esto evita que un documento OBSOLETO o BORRADOR
-- aparezca como vigente en reportes de cumplimiento.
-- EVENTO: BEFORE INSERT OR UPDATE en tab_enc_documento
-- -------------------------------------------------------
CREATE OR REPLACE FUNCTION gedcal.fun_trg_estado_enc_documento()
RETURNS TRIGGER AS
$BODY$
    BEGIN
-- Cuando el estado cambia a APROBADO (id_estado = 3) el documento es oficialmente vigente; cualquier otro estado lo marca inactivo.
        IF NEW.id_estado = 3 THEN
            NEW.ind_vigencia := TRUE; -- Solo APROBADO es vigente
        ELSE
            NEW.ind_vigencia := FALSE; -- Cualquier otro estado no es vigente
        END IF;
        RETURN NEW;
    END;
$BODY$
LANGUAGE PLPGSQL;
-- Eliminar trigger previo si existía para evitar duplicados
DROP TRIGGER IF EXISTS trg_estado_enc_documento ON gedcal.tab_enc_documento;
-- Crear el trigger que llama a la función de sincronización de estado e ind_vigencia
CREATE TRIGGER trg_estado_enc_documento
BEFORE INSERT OR UPDATE OF id_estado ON gedcal.tab_enc_documento FOR EACH ROW EXECUTE FUNCTION gedcal.fun_trg_estado_enc_documento();
-- -------------------------------------------------------
-- FUNCIÓN: fun_trg_workflow_valida_transicion
-- PROPÓSITO: Valida que la transición de estado registrada
-- en un nuevo evento de workflow sea coherente con las
-- reglas del ciclo de vida documental.

--   Matriz de transiciones permitidas:
--   BORRADOR(1)  → REVISION(2)             [ENVIAR_REVISION]
--   REVISION(2)  → APROBADO(3), BORRADOR(1)[APROBAR, RECHAZAR]
--   APROBADO(3)  → OBSOLETO(4), ARCHIVADO(5)[OBSOLETAR, ARCHIVAR]
--   OBSOLETO(4)  → ARCHIVADO(5)            [ARCHIVAR]
--   ARCHIVADO(5) → (sin transiciones salientes; estado final)
--   Cualquier estado → mismo estado con acción CREAR
--   (para el registro inicial del documento)

-- EVENTO: BEFORE INSERT en tab_workflow
-- -------------------------------------------------------
CREATE OR REPLACE FUNCTION gedcal.fun_trg_workflow_valida_transicion()
RETURNS TRIGGER AS
$BODY$
    BEGIN
-- La acción CREAR siempre se permite: es el registro inicial del
-- documento y el estado origen = destino (sin cambio real de estado).
        IF NEW.id_accion = 'CREAR' THEN
            RETURN NEW;
        END IF;
-- Validar la transición según la matriz de estados:
-- BORRADOR (1) solo puede ir a REVISION (2)
        IF NEW.id_estado_origen = 1 AND NEW.id_estado_destino NOT IN (2) THEN -- si el estado origen es BORRADOR, el destino debe ser REVISION
            RAISE EXCEPTION -- si no es así, se lanza un error con mensaje claro
                'Transición no permitida: BORRADOR solo puede pasar a REVISION. '
                'Estado destino recibido: %', NEW.id_estado_destino;
        END IF;
-- REVISION (2) puede ir a APROBADO (3) o volver a BORRADOR (1)
        IF NEW.id_estado_origen = 2 AND NEW.id_estado_destino NOT IN (1, 3) THEN
            RAISE EXCEPTION -- si no es así, se lanza un error con mensaje claro
                'Transición no permitida: REVISION solo puede pasar a APROBADO o regresar a BORRADOR. '
                'Estado destino recibido: %', NEW.id_estado_destino;
        END IF;
-- APROBADO (3) puede ir a OBSOLETO (4) o ARCHIVADO (5)
        IF NEW.id_estado_origen = 3 AND NEW.id_estado_destino NOT IN (4, 5) THEN
            RAISE EXCEPTION -- si no es así, se lanza un error con mensaje claro
                'Transición no permitida: APROBADO solo puede pasar a OBSOLETO o ARCHIVADO. '
                'Estado destino recibido: %', NEW.id_estado_destino;
        END IF;
-- OBSOLETO (4) solo puede ir a ARCHIVADO (5)
        IF NEW.id_estado_origen = 4 AND NEW.id_estado_destino NOT IN (5) THEN
            RAISE EXCEPTION -- si no es así, se lanza un error con mensaje claro
                'Transición no permitida: OBSOLETO solo puede pasar a ARCHIVADO. '
                'Estado destino recibido: %', NEW.id_estado_destino;
        END IF;
-- ARCHIVADO (5) es un estado final: no puede transicionar
        IF NEW.id_estado_origen = 5 THEN
            RAISE EXCEPTION -- si se intenta transicionar desde ARCHIVADO, se lanza un error porque es un estado final
                'Transición no permitida: ARCHIVADO es un estado final. '
                'El documento % no puede cambiar de estado.', NEW.id_documento;
        END IF;
-- Si se pasa todas las validaciones, la transición es permitida y se deja insertar el registro normalmente.
        RETURN NEW;
    END;
$BODY$
LANGUAGE PLPGSQL;
-- Eliminar trigger previo si existía para evitar duplicados
DROP TRIGGER IF EXISTS trg_workflow_valida_transicion ON gedcal.tab_workflow;
-- Crear el trigger que llama a la función de validación de transiciones antes de insertar un nuevo evento de workflow
CREATE TRIGGER trg_workflow_valida_transicion
BEFORE INSERT ON gedcal.tab_workflow FOR EACH ROW EXECUTE FUNCTION gedcal.fun_trg_workflow_valida_transicion();
-- -------------------------------------------------------
-- FUNCIÓN: fun_trg_workflow_aplica_estado
-- PROPÓSITO: Cuando se registra una nueva transición en
-- el workflow, aplica automáticamente el id_estado_destino
-- al encabezado del documento (tab_enc_documento).
-- Esto garantiza que el estado del documento siempre
-- refleje el último evento del historial sin requerir
-- que el caller haga dos operaciones separadas.
-- El trigger trg_estado_enc_documento se disparará
-- después y sincronizará ind_vigencia.
-- EVENTO: AFTER INSERT en tab_workflow
-- -------------------------------------------------------
CREATE OR REPLACE FUNCTION gedcal.fun_trg_workflow_aplica_estado()
RETURNS TRIGGER AS
$BODY$
    BEGIN
-- Solo actualizar el estado si la acción implica un cambio real de estado
-- (CREAR registra estado_origen = estado_destino, no hay cambio real)
        IF NEW.id_accion <> 'CREAR' THEN
 -- Propagar el estado destino de la transición al encabezado del documento
            UPDATE gedcal.tab_enc_documento SET id_estado  = NEW.id_estado_destino,
                                                usr_update = NEW.usr_insert,
                                                fec_update = now()
            WHERE id_documento = NEW.id_documento;
        END IF;
-- Si la acción es CREAR, no se cambia el estado del documento porque es el registro inicial y el estado ya se estableció al insertar el encabezado.
        RETURN NEW;
    END;
$BODY$
LANGUAGE PLPGSQL;
-- Eliminar trigger previo si existía para evitar duplicados
DROP TRIGGER IF EXISTS trg_workflow_aplica_estado ON gedcal.tab_workflow;
-- Crear el trigger que llama a la función de aplicación de estado después de insertar un nuevo evento de workflow
CREATE TRIGGER trg_workflow_aplica_estado
AFTER INSERT ON gedcal.tab_workflow FOR EACH ROW EXECUTE FUNCTION gedcal.fun_trg_workflow_aplica_estado();
-- -------------------------------------------------------
-- FUNCIÓN: fun_trg_nueva_version_registro_workflow
-- PROPÓSITO: Cada vez que se inserta una nueva versión de
-- un documento (tab_det_documento), se registra
-- automáticamente en el workflow la acción 'CREAR'
-- para esa versión. Así el historial siempre refleja
-- el nacimiento de cada versión sin que el caller
-- lo tenga que hacer explícitamente (excepto cuando
-- ya lo hace fun_insert_documento para la versión 1).

-- Para la versión 1 (num_version = 1) el registro
-- ya lo realiza fun_insert_documento, por lo tanto
-- este trigger solo actúa para versiones > 1.
-- EVENTO: AFTER INSERT en tab_det_documento
-- -------------------------------------------------------
CREATE OR REPLACE FUNCTION gedcal.fun_trg_nueva_version_registro_workflow()
RETURNS TRIGGER AS
$BODY$
    DECLARE
        westado_actual gedcal.tab_enc_documento.id_estado%TYPE;
    BEGIN
-- Solo actuar para versiones superiores a la 1, porque la versión 1
-- ya registra su CREAR desde fun_insert_documento.
        IF NEW.num_version > 1 THEN -- si es una nueva versión (num_version > 1), se registra el evento de workflow; si es la versión 1, se asume que ya se registró desde fun_insert_documento y no se hace nada aquí
-- Consultar el estado actual del documento para usarlo como
-- estado_origen y estado_destino (CREAR no cambia de estado)
            SELECT id_estado INTO westado_actual FROM gedcal.tab_enc_documento WHERE id_documento = NEW.id_documento;
-- Registrar el evento de creación de la nueva versión en el workflow
            INSERT INTO gedcal.tab_workflow (id_documento, id_version, id_accion, any_comentario, id_estado_origen, id_estado_destino, usr_insert) 
            VALUES (NEW.id_documento, NEW.id_version, 'CREAR', 'Nueva versión ' || NEW.num_version || ' creada para el documento ' || NEW.id_documento, westado_actual, westado_actual, NEW.usr_inser);
        END IF;
-- Si es la versión 1, no se hace nada porque se asume que ya se registró el evento CREAR desde fun_insert_documento.
        RETURN NEW;
    END;
$BODY$
LANGUAGE PLPGSQL;
-- Eliminar trigger previo si existía para evitar duplicados
DROP TRIGGER IF EXISTS trg_nueva_version_registro_workflow ON gedcal.tab_det_documento;
-- Crear el trigger que llama a la función de registro de nueva versión en workflow después de insertar un nuevo detalle de documento
CREATE TRIGGER trg_nueva_version_registro_workflow
AFTER INSERT ON gedcal.tab_det_documento FOR EACH ROW EXECUTE FUNCTION gedcal.fun_trg_nueva_version_registro_workflow();
-- ============================================================
-- ╔══════════════════════════════════════════════════════════╗
-- ║  GRUPO 4 — INTEGRIDAD DE NEGOCIO                         ║
-- ║  Protege reglas que no pueden expresarse solo con        ║
-- ║  CHECK constraints ni con FK, y que requieren lógica     ║
-- ║  procedural para evaluarse correctamente.                ║
-- ╚══════════════════════════════════════════════════════════╝
-- ============================================================

-- -------------------------------------------------------
-- FUNCIÓN: fun_trg_bloqueo_workflow
-- PROPÓSITO: El historial de workflow es un registro
-- auditorial inmutable. Una vez insertado, ningún
-- campo del registro debe poder cambiar porque
-- modificarlo alteraría la traza de quién hizo qué
-- y cuándo. Este trigger bloquea cualquier UPDATE
-- sobre tab_workflow con un error explícito.
-- EVENTO: BEFORE UPDATE en tab_workflow
-- -------------------------------------------------------
CREATE OR REPLACE FUNCTION gedcal.fun_trg_bloqueo_workflow()
RETURNS TRIGGER AS
$BODY$
    BEGIN
-- El único caso admisible es corregir el comentario libre (any_comentario), ya que no forma parte de la traza auditorial crítica. Todo lo demás es bloqueado.
        IF NEW.id_documento       <> OLD.id_documento      OR
           NEW.id_version         <> OLD.id_version        OR
           NEW.id_accion          <> OLD.id_accion         OR
           NEW.id_estado_origen   <> OLD.id_estado_origen  OR
           NEW.id_estado_destino  <> OLD.id_estado_destino OR
           NEW.usr_insert         <> OLD.usr_insert        OR
           NEW.fec_insert         <> OLD.fec_insert        THEN
            RAISE EXCEPTION
                'El registro de workflow % es inmutable. '
                'Solo se permite modificar el comentario (any_comentario).', OLD.id_workflow;
        END IF;
-- Si solo se modificó any_comentario, se permite la actualización sin bloquear, ya que es un campo de texto libre que no afecta la traza crítica.
        RETURN NEW;
    END;
$BODY$
LANGUAGE PLPGSQL;
-- Eliminar trigger previo si existía para evitar duplicados
DROP TRIGGER IF EXISTS trg_bloqueo_workflow ON gedcal.tab_workflow;
-- Crear el trigger que llama a la función de bloqueo de workflow antes de cualquier UPDATE en tab_workflow
CREATE TRIGGER trg_bloqueo_workflow
BEFORE UPDATE ON gedcal.tab_workflow FOR EACH ROW EXECUTE FUNCTION gedcal.fun_trg_bloqueo_workflow();
-- -------------------------------------------------------
-- FUNCIÓN: fun_trg_certif_vencimiento
-- PROPÓSITO: Impide que se registre o modifique una
-- certificación con fec_vencimiento en el pasado.
-- La fecha de vencimiento debe ser siempre igual o
-- posterior a hoy para que la certificación tenga
-- sentido operativo. El CHECK del DDL garantiza que
-- fec_vencimiento >= fec_emision, pero no valida
-- contra la fecha actual del sistema.
-- EVENTO: BEFORE INSERT OR UPDATE en tab_certificacion
-- -------------------------------------------------------
CREATE OR REPLACE FUNCTION gedcal.fun_trg_certif_vencimiento()
RETURNS TRIGGER AS
$BODY$
    BEGIN
-- Solo ejecutar la validación si la fecha de vencimiento fue modificada
-- (en UPDATE) o si es un INSERT nuevo
        IF TG_OP = 'INSERT' OR NEW.fec_vencimiento <> OLD.fec_vencimiento THEN -- si es un INSERT o si se modificó la fecha de vencimiento en un UPDATE, se valida contra la fecha actual
            IF NEW.fec_vencimiento < CURRENT_DATE THEN -- si la fecha de vencimiento es anterior a hoy, se lanza un error para impedir el registro
                RAISE EXCEPTION
                    'La fecha de vencimiento (%) no puede ser anterior a hoy (%). '
                    'Revise la certificación %.', 
                    NEW.fec_vencimiento, CURRENT_DATE, NEW.id_certificacion;
            END IF;
        END IF;
-- Si la validación pasa, se permite el INSERT o UPDATE normalmente.
        RETURN NEW;
    END;
$BODY$
LANGUAGE PLPGSQL;
-- Eliminar trigger previo si existía para evitar duplicados
DROP TRIGGER IF EXISTS trg_certif_vencimiento ON gedcal.tab_certificacion;
-- Crear el trigger que llama a la función de validación de fecha de vencimiento antes de insertar o actualizar una certificación
CREATE TRIGGER trg_certif_vencimiento
BEFORE INSERT OR UPDATE OF fec_vencimiento ON gedcal.tab_certificacion FOR EACH ROW EXECUTE FUNCTION gedcal.fun_trg_certif_vencimiento();
-- -------------------------------------------------------
-- FUNCIÓN: fun_trg_accion_correctiva_estado
-- PROPÓSITO: Cuando se carga la fecha de ejecución real
-- (fec_ejecucion) en una acción correctiva que estaba
-- ABIERTA o EN_PROCESO, el sistema la cierra
-- automáticamente pasándola a CERRADA.
-- Esto evita que el usuario olvide cambiar el estado
-- manualmente tras registrar la ejecución.
-- EVENTO: BEFORE UPDATE en tab_accion_correctiva
-- -------------------------------------------------------
CREATE OR REPLACE FUNCTION gedcal.fun_trg_accion_correctiva_estado()
RETURNS TRIGGER AS
$BODY$
    BEGIN
-- Condición: se acaba de registrar fec_ejecucion (antes era NULL, ahora tiene valor)
-- y el estado actual todavía no es CERRADA ni CANCELADA
        IF OLD.fec_ejecucion IS NULL -- antes no había fecha de ejecución
           AND NEW.fec_ejecucion IS NOT NULL -- ahora se ha registrado una fecha de ejecución
           AND NEW.val_estado NOT IN ('CERRADA', 'CANCELADA') THEN -- y el estado actual no es ni CERRADA ni CANCELADA
-- Cambiar el estado automáticamente a CERRADA
            NEW.val_estado := 'CERRADA'; -- Actualizar también usr_update y fec_update para reflejar que el sistema hizo esta modificación
            NEW.usr_update := NEW.usr_update; -- mantener el mismo usuario que hizo la actualización, ya que es quien registró la fecha de ejecución
            NEW.fec_update := now(); -- actualizar la fecha de modificación al momento actual
            RAISE NOTICE
                'Acción correctiva % cerrada automáticamente al registrar la fecha de ejecución.',
                NEW.id_accion;
        END IF;
-- Si no se cumple la condición, se deja el registro sin modificar el estado.
        RETURN NEW;
    END;
$BODY$
LANGUAGE PLPGSQL;
-- Eliminar trigger previo si existía para evitar duplicados
DROP TRIGGER IF EXISTS trg_accion_correctiva_estado ON gedcal.tab_accion_correctiva;
-- Crear el trigger que llama a la función de actualización de estado antes de actualizar la fecha de ejecución en tab_accion_correctiva
CREATE TRIGGER trg_accion_correctiva_estado
BEFORE UPDATE OF fec_ejecucion ON gedcal.tab_accion_correctiva FOR EACH ROW EXECUTE FUNCTION gedcal.fun_trg_accion_correctiva_estado();
-- -------------------------------------------------------
-- FUNCIÓN: fun_trg_hallazgo_cierre
-- PROPÓSITO: Cuando todas las acciones correctivas
-- asociadas a un hallazgo quedan en estado CERRADA
-- o CANCELADA (ninguna en ABIERTA o EN_PROCESO),
-- el hallazgo se cierra automáticamente
-- (ind_estado = FALSE = cerrado/resuelto).
-- Esto garantiza coherencia entre el estado del
-- hallazgo y el de sus acciones sin intervención manual.
-- EVENTO: AFTER UPDATE en tab_accion_correctiva
-- -------------------------------------------------------
CREATE OR REPLACE FUNCTION gedcal.fun_trg_hallazgo_cierre()
RETURNS TRIGGER AS
$BODY$
    DECLARE
        wacciones_abiertas INTEGER; -- conteo de acciones que siguen abiertas o en proceso
    BEGIN
-- Solo revisar si el estado de la acción cambió hacia CERRADA o CANCELADA
        IF NEW.val_estado IN ('CERRADA', 'CANCELADA') -- si la acción se acaba de cerrar o cancelar
           AND OLD.val_estado NOT IN ('CERRADA', 'CANCELADA') THEN
-- Contar cuántas acciones del mismo hallazgo siguen sin resolver
            SELECT COUNT(id_accion) INTO wacciones_abiertas FROM gedcal.tab_accion_correctiva WHERE id_hallazgo = NEW.id_hallazgo
                                                                                              AND   val_estado IN ('ABIERTA', 'EN_PROCESO');
-- Si no quedan acciones pendientes, cerrar el hallazgo
            IF wacciones_abiertas = 0 THEN
                UPDATE gedcal.tab_hallazgo SET ind_estado = FALSE,
                                               usr_update = NEW.usr_update,
                                               fec_update = now()
                WHERE id_hallazgo = NEW.id_hallazgo;
-- Opcional: registrar un evento de workflow para el cierre del hallazgo, si se tiene un sistema de workflow para hallazgos similar al de documentos
                INSERT INTO gedcal.tab_workflow_hallazgo (id_hallazgo, id_accion, any_comentario, id_estado_origen, id_estado_destino, usr_insert)
                VALUES (NEW.id_hallazgo, 'CIERRE_AUTOMATICO', 'Hallazgo cerrado automáticamente al resolver todas sus acciones correctivas.', TRUE, FALSE, NEW.usr);                
                RAISE NOTICE
                    'Hallazgo % cerrado automáticamente: todas sus acciones correctivas están resueltas.',
                    NEW.id_hallazgo;
            END IF;
        END IF;
-- Si no se cumple la condición, se deja el hallazgo sin modificar su estado.
        RETURN NEW;
    END;
$BODY$
LANGUAGE PLPGSQL;
-- Eliminar trigger previo si existía para evitar duplicados
DROP TRIGGER IF EXISTS trg_hallazgo_cierre ON gedcal.tab_accion_correctiva;
CREATE TRIGGER trg_hallazgo_cierre
AFTER UPDATE OF val_estado ON gedcal.tab_accion_correctiva FOR EACH ROW EXECUTE FUNCTION gedcal.fun_trg_hallazgo_cierre();
-- -------------------------------------------------------
-- FUNCIÓN: fun_trg_version_num_correlativo
-- PROPÓSITO: Garantiza que el número de versión
-- (num_version) de un documento sea siempre correlativo.
-- Cuando se inserta una nueva versión, el trigger
-- calcula automáticamente num_version como el máximo
-- existente + 1, ignorando el valor que venga del caller.
-- Esto previene saltos (1, 3, 5) o duplicados (1, 1, 2)
-- en el historial de versiones.
-- EVENTO: BEFORE INSERT en tab_det_documento
-- -------------------------------------------------------
CREATE OR REPLACE FUNCTION gedcal.fun_trg_version_num_correlativo()
RETURNS TRIGGER AS
$BODY$
-- Esta función se ejecuta antes de insertar un nuevo detalle de documento. Calcula el número de versión como el máximo existente para ese documento + 1, garantizando que siempre sea correlativo y evitando que el caller pueda enviar un num_version incorrecto.
    DECLARE
        wmax_version INTEGER; -- máximo num_version actual del documento
    BEGIN
-- Obtener el número de versión más alto que ya existe para este documento
        SELECT COALESCE(MAX(num_version), 0) INTO wmax_version FROM gedcal.tab_det_documento WHERE id_documento = NEW.id_documento;
-- Asignar el siguiente número correlativo, independientemente del valor
-- que haya enviado el caller (se sobreescribe para garantizar integridad)
        NEW.num_version := wmax_version + 1; -- se asigna el siguiente número correlativo, ignorando el valor que venga del caller para evitar inconsistencias en el historial de versiones
-- Si el caller envió un num_version, se ignora y se asigna el correcto para evitar inconsistencias.
        RETURN NEW;
    END;
$BODY$
LANGUAGE PLPGSQL;
-- Eliminar trigger previo si existía para evitar duplicados
DROP TRIGGER IF EXISTS trg_version_num_correlativo ON gedcal.tab_det_documento;
-- Crear el trigger que llama a la función de asignación de número de versión antes de insertar un nuevo detalle de documento
CREATE TRIGGER trg_version_num_correlativo
BEFORE INSERT ON gedcal.tab_det_documento FOR EACH ROW EXECUTE FUNCTION gedcal.fun_trg_version_num_correlativo();
-- -------------------------------------------------------
-- FUNCIÓN: fun_trg_doc_obsoleto_vigencia
-- PROPÓSITO: Cuando un documento es APROBADO (id_estado = 3),
-- busca si existe otro documento del mismo tipo que ya
-- estaba APROBADO y lo marca como OBSOLETO (id_estado = 4)
-- automáticamente, registrando la transición en el
-- workflow. Aplica el principio de que solo debe existir
-- una versión vigente de cada tipo de documento.
-- Si no se desea este comportamiento para un tipo de
-- documento puntual, se puede desactivar el trigger
-- temporalmente con ALTER TABLE ... DISABLE TRIGGER.
-- EVENTO: AFTER UPDATE OF id_estado en tab_enc_documento
-- -------------------------------------------------------
CREATE OR REPLACE FUNCTION gedcal.fun_trg_doc_obsoleto_vigencia()
RETURNS TRIGGER AS
$BODY$
-- Esta función se ejecuta después de actualizar el estado de un documento. Si el nuevo estado es APROBADO, busca otros documentos del mismo tipo que ya estaban APROBADOS y los marca como OBSOLETOS, registrando la transición en el workflow para mantener la trazabilidad.
    DECLARE
        wdoc_anterior RECORD; -- cursor para documentos anteriores aprobados
        wversion_activa gedcal.tab_det_documento.id_version%TYPE; -- última versión activa
    BEGIN
-- Solo actuar cuando el estado CAMBIA a APROBADO
        IF NEW.id_estado = 3 AND OLD.id_estado <> 3 THEN -- si el nuevo estado es APROBADO y el estado anterior no era APROBADO, se ejecuta la lógica de obsoletar documentos anteriores; si el estado ya era APROBADO antes, no se hace nada para evitar loops infinitos
-- Iterar sobre todos los documentos del mismo tipo que estén APROBADOS, excluyendo el documento recién aprobado
            FOR wdoc_anterior IN -- buscar documentos del mismo tipo que ya estaban APROBADOS (id_estado = 3) y no sean el documento actual
                SELECT id_documento, id_estado FROM gedcal.tab_enc_documento WHERE tipo_documento = NEW.tipo_documento
                                                                             AND   id_estado      = 3
                                                                             AND   id_documento  <> NEW.id_documento
            LOOP -- Para cada documento anterior que se encuentra, se procede a marcarlo como OBSOLETO y registrar la transición en el workflow.
-- Obtener la versión más reciente del documento que se va a obsoleter para registrarla en el workflow
                SELECT id_version INTO wversion_activa FROM gedcal.tab_det_documento WHERE id_documento = wdoc_anterior.id_documento
                ORDER BY num_version DESC
                LIMIT 1;
-- Marcar el documento anterior como OBSOLETO
                UPDATE gedcal.tab_enc_documento SET id_estado  = 4,
                                                    usr_update = NEW.usr_update,
                                                    fec_update = now()
                WHERE id_documento = wdoc_anterior.id_documento;
-- Registrar la transición a OBSOLETO en el historial de workflow solo si se encontró una versión activa para referenciar
                IF wversion_activa IS NOT NULL THEN
                    INSERT INTO gedcal.tab_workflow (id_documento, id_version, id_accion, any_comentario, id_estado_origen, id_estado_destino, usr_inser) 
                    VALUES (wdoc_anterior.id_documento, wversion_activa, 'OBSOLETAR', 'Documento obsoletado automáticamente al aprobarse ' || NEW.id_documento, 3, 4, NEW.usr_update); -- se registra la transición en el workflow para mantener la trazabilidad de quién hizo qué y cuándo; se usa NEW.usr_update como usuario que hizo la modificación, ya que es quien aprobó el nuevo documento y causó la obsoletización del anterior
                END IF;
-- Opcional: mostrar un mensaje de aviso en el log del servidor para informar que se obsoletó un documento
                RAISE NOTICE
                    'Documento % marcado como OBSOLETO al aprobarse el nuevo documento %.',
                    wdoc_anterior.id_documento, NEW.id_documento;
            END LOOP;
        END IF;
-- Si el estado no cambió a APROBADO, o si ya estaba APROBADO antes, no se hace nada y se permite la actualización normalmente.
        RETURN NEW;
    END;
$BODY$
LANGUAGE PLPGSQL;
-- Eliminar trigger previo si existía para evitar duplicados
DROP TRIGGER IF EXISTS trg_doc_obsoleto_vigencia ON gedcal.tab_enc_documento;
CREATE TRIGGER trg_doc_obsoleto_vigencia
AFTER UPDATE OF id_estado ON gedcal.tab_enc_documento FOR EACH ROW EXECUTE FUNCTION gedcal.fun_trg_doc_obsoleto_vigencia();