-- --------------------------------------------------------
-- script_funciones_gr_docume_delete
-- Script PLPGSQL para la creación de las funciones de 
-- "delete" del modulo de gestion documental y calidad. 
-- Autores: Celso Andres Martinez & Jonathan David Marquez
-- --------------------------------------------------------

------------------------------------------------------------------------------------
-- TABLA DE ROLES
-- Catálogo de roles funcionales del sistema.
-- Controlan permisos lógicos dentro del ERP (ADMIN, AUDITOR, EDITOR, etc.)
------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fun_delete_tab_roles(wid_rol gedcal.tab_roles.id_rol%TYPE) RETURNS BOOLEAN AS
$BODY$
-- DECLARAMOS LAS VARIABLES QUE VAMOS A UTILIZAR
    DECLARE wwid_rol gedcal.tab_roles.id_rol%TYPE; -- Variable para almacenar el ID del rol a eliminar, se utiliza para validar su existencia antes de intentar eliminarlo.
-- Empezamos con el desarrollo
    BEGIN
-- Validación básica de existencia de la llave primaria
        SELECT a.id_rol INTO wwid_rol FROM gedcal.tab_roles AS a WHERE a.id_rol = wid_rol;
        IF NOT FOUND THEN
            RAISE NOTICE 'El rol % no existe, no se puede eliminar...', wid_rol;
            RETURN FALSE;
        END IF;
-- ACA SE VA A BORRAR 
        DELETE FROM gedcal.tab_roles WHERE id_rol = wid_rol;
-- Comprobación de si la eliminación fue exitosa
        IF NOT FOUND THEN
            RETURN FALSE;
        ELSE
            RETURN TRUE;
        END IF;
    END;
$BODY$
LANGUAGE PLPGSQL;
------------------------------------------------------------------------------------
-- TABLA DE USUARIO
-- Registra los usuarios internos del sistema (personas naturales).
-- Mantiene datos personales, ubicación, estado y ciudad asociada.
------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fun_delete_tab_usuario(wid_usuario gedcal.tab_usuario.id_usuario%TYPE) RETURNS BOOLEAN AS
$BODY$
-- DECLARAMOS LAS VARIABLES QUE VAMOS A UTILIZAR
    DECLARE wwid_usuario gedcal.tab_usuario.id_usuario%TYPE; -- Variable para almacenar el ID del usuario a eliminar, se utiliza para validar su existencia antes de intentar eliminarlo.
-- Empezamos con el desarrollo 
    BEGIN
-- Validación básica de existencia de la llave primaria
        SELECT a.id_usuario INTO wwid_usuario FROM gedcal.tab_usuario AS a WHERE a.id_usuario = wid_usuario;
        IF NOT FOUND THEN
            RAISE NOTICE 'El id de usuario % no existe, no se puede eliminar...', wid_usuario;
            RETURN FALSE;
        END IF;
-- ACA SE VA A BORRAR 
        DELETE FROM gedcal.tab_usuario WHERE id_usuario = wid_usuario;
-- Comprobación de si la eliminación fue exitosa
        IF NOT FOUND THEN
            RETURN FALSE;
        ELSE
            RETURN TRUE;
        END IF;
    END;
$BODY$
LANGUAGE PLPGSQL;
------------------------------------------------------------------------------------
-- TABLA DE JEFES
-- Catálogo de jefes responsables por área.
------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fun_delete_tab_jefes(wid_jefe gedcal.tab_jefes.id_jefe%TYPE) RETURNS BOOLEAN AS
$BODY$
-- DECLARAMOS LAS VARIABLES QUE VAMOS A UTILIZAR
    DECLARE wwid_jefe gedcal.tab_jefes.id_jefe%TYPE; -- Variable para almacenar el ID del jefe a eliminar, se utiliza para validar su existencia antes de intentar eliminarlo.
-- Empezamos con el desarrollo
    BEGIN
-- Validación básica de existencia de la llave primaria
        SELECT a.id_jefe INTO wwid_jefe FROM gedcal.tab_jefes AS a WHERE a.id_jefe = wid_jefe;
        IF NOT FOUND THEN
            RAISE NOTICE 'El id de jefe % no existe, no se puede eliminar...', wid_jefe;
            RETURN FALSE;
        END IF;
-- ACA SE VA A BORRAR 
        DELETE FROM gedcal.tab_jefes WHERE id_jefe = wid_jefe;
-- Comprobación de si la eliminación fue exitosa
        IF NOT FOUND THEN
            RETURN FALSE;
        ELSE
            RETURN TRUE;
        END IF;
    END;
$BODY$
LANGUAGE PLPGSQL;
------------------------------------------------------------------------------------
-- TABLA DE ÁREAS
-- Representa áreas organizacionales (Compras, Tesorería, Calidad, etc...)
------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fun_delete_tab_areas(wid_area gedcal.tab_areas.id_area%TYPE) RETURNS BOOLEAN AS
$BODY$
-- DECLARAMOS LAS VARIABLES QUE VAMOS A UTILIZAR
    DECLARE wwid_area gedcal.tab_areas.id_area%TYPE; -- Variable para almacenar el ID del área a eliminar, se utiliza para validar su existencia antes de intentar eliminarla.
-- Empezamos con el desarrollo
    BEGIN
-- Validación básica de existencia de la llave primaria
        SELECT a.id_area INTO wwid_area FROM gedcal.tab_areas AS a WHERE a.id_area = wid_area;
        IF NOT FOUND THEN
            RAISE NOTICE 'El área % no existe, no se puede eliminar...', wid_area;
            RETURN FALSE;
        END IF;
-- ACA SE VA A BORRAR 
        DELETE FROM gedcal.tab_areas WHERE id_area = wid_area;
-- Comprobación de si la eliminación fue exitosa
        IF NOT FOUND THEN
            RETURN FALSE;
        ELSE
            RETURN TRUE;
        END IF;
    END;
$BODY$
LANGUAGE PLPGSQL;
------------------------------------------------------------------------------------
-- TABLA DE RIESGOS
-- Catálogo general de riesgos (operacionales, legales, ambientales, etc.)
------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fun_delete_tab_riesgos(wid_riesgo gedcal.tab_riesgos.id_riesgo%TYPE) RETURNS BOOLEAN AS
$BODY$
-- DECLARAMOS LAS VARIABLES QUE VAMOS A UTILIZAR
    DECLARE wwid_riesgo gedcal.tab_riesgos.id_riesgo%TYPE; -- Variable para almacenar el ID del riesgo a eliminar, se utiliza para validar su existencia antes de intentar eliminarlo.
-- Empezamos con el desarrollo
    BEGIN
-- Validación básica de existencia de la llave primaria
        SELECT a.id_riesgo INTO wwid_riesgo FROM gedcal.tab_riesgos AS a WHERE a.id_riesgo = wid_riesgo;
        IF NOT FOUND THEN
            RAISE NOTICE 'El riesgo % no existe, no se puede eliminar...', wid_riesgo;
            RETURN FALSE;
        END IF;
-- ACA SE VA A BORRAR 
        DELETE FROM gedcal.tab_riesgos
        WHERE id_riesgo = wid_riesgo;
-- Comprobación de si la eliminación fue exitosa
        IF NOT FOUND THEN
            RETURN FALSE;
        ELSE
            RETURN TRUE;
        END IF;
    END;
$BODY$
LANGUAGE PLPGSQL;
------------------------------------------------------------------------------------
-- TABLA DE NORMAS DE CALIDAD
-- Catálogo de normas aplicables (ISO, NTC, etc.)
------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fun_delete_tab_normas(wid_norma gedcal.tab_normas.id_norma%TYPE) RETURNS BOOLEAN AS
$BODY$
-- DECLARAMOS LAS VARIABLES QUE VAMOS A UTILIZAR
    DECLARE wwid_norma gedcal.tab_normas.id_norma%TYPE; -- Variable para almacenar el ID de la norma a eliminar, se utiliza para validar su existencia antes de intentar eliminarla.
-- Empezamos con el desarrollo    
    BEGIN
-- Validación básica de existencia de la llave primaria
        SELECT a.id_norma INTO wwid_norma FROM gedcal.tab_normas AS a WHERE a.id_norma = wid_norma;
        IF NOT FOUND THEN
            RAISE NOTICE 'La norma % no existe, no se puede eliminar...', wid_norma;
            RETURN FALSE;
        END IF;
-- ACA SE VA A BORRAR 
        DELETE FROM gedcal.tab_normas
        WHERE id_norma = wid_norma;
-- Comprobación de si la eliminación fue exitosa
        IF NOT FOUND THEN
            RETURN FALSE;
        ELSE
            RETURN TRUE;
        END IF;
    END;
$BODY$
LANGUAGE PLPGSQL;
------------------------------------------------------------------------------------
-- TABLA DE CERTIFICACIONES
-- Registra certificaciones obtenidas (ISO 9001, ISO 27001, etc.)
------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fun_delete_tab_certificacion(wid_certificacion gedcal.tab_certificacion.id_certificacion%TYPE) RETURNS BOOLEAN AS
$BODY$
-- DECLARAMOS LAS VARIABLES QUE VAMOS A UTILIZAR
    DECLARE wwid_certificacion gedcal.tab_certificacion.id_certificacion%TYPE; -- Variable para almacenar el ID de la certificación a eliminar, se utiliza para validar su existencia antes de intentar eliminarla.
-- Empezamos con el desarrollo
    BEGIN
-- Validación básica de existencia de la llave primaria
        SELECT a.id_certificacion INTO wwid_certificacion FROM gedcal.tab_certificacion AS a WHERE a.id_certificacion = wid_certificacion;
        IF NOT FOUND THEN
            RAISE NOTICE 'La certificación % no existe, no se puede eliminar...', wid_certificacion;
            RETURN FALSE;
        END IF;
-- ACA SE VA A BORRAR 
        DELETE FROM gedcal.tab_certificacion
        WHERE id_certificacion = wid_certificacion;
-- Comprobación de si la eliminación fue exitosa
        IF NOT FOUND THEN
            RETURN FALSE;
        ELSE
            RETURN TRUE;
        END IF;
    END;
$BODY$
LANGUAGE PLPGSQL;
------------------------------------------------------------------------------------
-- TABLA DE ESTADOS DOCUMENTALES
-- Catálogo de estados en el ciclo de vida de los documentos.
------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fun_delete_tab_estado_documento(wid_estado gedcal.tab_estado_documento.id_estado%TYPE) RETURNS BOOLEAN AS
$BODY$
-- DECLARAMOS LAS VARIABLES QUE VAMOS A UTILIZAR
    DECLARE wwid_estado gedcal.tab_estado_documento.id_estado%TYPE; -- Variable para almacenar el ID del estado documental a eliminar, se utiliza para validar su existencia antes de intentar eliminarlo.
-- Empezamos con el desarrollo
    BEGIN
-- Validación básica de existencia de la llave primaria    
        SELECT a.id_estado INTO wwid_estado FROM gedcal.tab_estado_documento AS a WHERE a.id_estado = wid_estado;
        IF NOT FOUND THEN
            RAISE NOTICE 'El estado documental % no existe, no se puede eliminar...', wid_estado;
            RETURN FALSE;
        END IF;
-- ACA SE VA A BORRAR 
        DELETE FROM gedcal.tab_estado_documento
        WHERE id_estado = wid_estado;
-- Comprobación de si la eliminación fue exitosa
        IF NOT FOUND THEN
            RETURN FALSE;
        ELSE
            RETURN TRUE;
        END IF;
    END;
$BODY$
LANGUAGE PLPGSQL;
------------------------------------------------------------------------------------
-- TABLA DE ROLES POR USUARIO
-- Relación 1:N entre usuarios y roles.
-- Permite que un rol tenga múltiples usuarios.
------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fun_delete_tab_roles_usuario(wid_rol gedcal.tab_roles_usuario.id_rol%TYPE,
                                                        wid_usuario gedcal.tab_roles_usuario.id_usuario%TYPE) RETURNS BOOLEAN AS
$BODY$
-- Empezamos con el desarrollo
    BEGIN
-- ACA SE VA A BORRAR 
        DELETE FROM gedcal.tab_roles_usuario WHERE id_rol = wid_rol AND id_usuario = wid_usuario;
-- Comprobación de si la eliminación fue exitosa
        IF NOT FOUND THEN
            RAISE NOTICE 'La relación Rol % - Usuario % no existe.', wid_rol, wid_usuario;
            RETURN FALSE;
        ELSE
            RETURN TRUE;
        END IF;
    END;
$BODY$
LANGUAGE PLPGSQL;
------------------------------------------------------------------------------------
-- TABLA DE JEFES POR AREAS	
-- Relación N:1 entre jefes y areas.
-- Permite que un area tenga múltiples jefes.
------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fun_delete_tab_jefes_areas(wid_jefe gedcal.tab_jefes_areas.id_jefe%TYPE,
                                                      wid_area gedcal.tab_jefes_areas.id_area%TYPE) RETURNS BOOLEAN AS
$BODY$
-- Empezamos con el desarrollo
    BEGIN
-- ACA SE VA A BORRAR 
        DELETE FROM gedcal.tab_jefes_areas
        WHERE id_jefe = wid_jefe
          AND id_area = wid_area;
-- Comprobación de si la eliminación fue exitosa
        IF NOT FOUND THEN
            RAISE NOTICE 'La relación Jefe % - Área % no existe.', wid_jefe, wid_area;
            RETURN FALSE;
        ELSE
            RETURN TRUE;
        END IF;
    END;
$BODY$
LANGUAGE PLPGSQL;
------------------------------------------------------------------------------------
-- ELIMINACIÓN EXHAUSTIVA DEL DOCUMENTO
-- Borra en cascada: workflow → versiones (tab_det_documento) → encabezado (tab_enc_documento).
-- Los anexos y archivos asociados deben eliminarse antes (o por CASCADE en BD).
------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fun_delete_documento(wid_documento gedcal.tab_enc_documento.id_documento%TYPE) RETURNS BOOLEAN AS
$BODY$
-- DECLARAMOS LAS VARIABLES QUE VAMOS A UTILIZAR
    DECLARE wwid_documento gedcal.tab_enc_documento.id_documento%TYPE; -- Variable para almacenar el ID del documento a eliminar, se utiliza para validar su existencia antes de intentar eliminarlo.
-- Empezamos con el desarrollo
    BEGIN
-- Validación básica de existencia de la llave primaria
        SELECT a.id_documento INTO wwid_documento FROM gedcal.tab_enc_documento AS a WHERE a.id_documento = wid_documento;
        IF NOT FOUND THEN
            RAISE NOTICE 'El documento % no existe, no se puede eliminar...', wid_documento;
            RETURN FALSE;
        END IF;
-- ACA SE VA A BORRAR
-- Borrado del historial de workflow (referencia id_documento e id_version)
        DELETE FROM gedcal.tab_workflow
        WHERE id_documento = wid_documento;
-- Borrado de anexos asociados a versiones del documento
        DELETE FROM gedcal.tab_doc_anexo
        WHERE id_version IN (
            SELECT id_version FROM gedcal.tab_det_documento WHERE id_documento = wid_documento
        );
-- Borrado de archivos físicos asociados a versiones del documento
        DELETE FROM gedcal.tab_doc_archivo WHERE id_version IN ( 
            SELECT id_version FROM gedcal.tab_det_documento WHERE id_documento = wid_documento -- Subconsulta para obtener las versiones del documento y eliminar los archivos asociados a esas versiones
        );
-- Borrado del detalle/versiones del documento
        DELETE FROM gedcal.tab_det_documento WHERE id_documento = wid_documento;
-- Borrado de anexos asociados directamente al documento
        DELETE FROM gedcal.tab_doc_anexo WHERE id_documento = wid_documento;
-- Borrado de la relación documento-norma
        DELETE FROM gedcal.tab_doc_norma WHERE id_documento = wid_documento;
-- Borrado del encabezado documental
        DELETE FROM gedcal.tab_enc_documento WHERE id_documento = wid_documento;
-- Comprobación de si la eliminación fue exitosa
        IF NOT FOUND THEN
            RETURN FALSE;
        ELSE
            RETURN TRUE;
        END IF;
    END;
$BODY$
LANGUAGE PLPGSQL;
------------------------------------------------------------------------------------
-- TABLA DE RELACIÓN DOCUMENTO–NORMA
-- Entidad asociativa de cumplimiento normativo (vincula documentos 
-- con normas aplicables)
------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fun_delete_doc_norma(wid_documento gedcal.tab_enc_documento.id_documento%TYPE,
                                                wid_norma gedcal.tab_normas.id_norma%TYPE) RETURNS BOOLEAN AS
$BODY$
-- Empezamos con el desarrollo
    BEGIN
-- ACA SE VA A BORRAR
        DELETE FROM gedcal.tab_doc_norma WHERE id_documento = wid_documento
                                         AND   id_norma = wid_norma;
-- Comprobación de si la eliminación fue exitosa
        IF NOT FOUND THEN
            RAISE NOTICE 'La relación Documento % - Norma % no existe.', wid_documento, wid_norma;
            RETURN FALSE;
        ELSE
            RETURN TRUE;
        END IF;
    END;
$BODY$
LANGUAGE PLPGSQL;
------------------------------------------------------------------------------------
-- TABLA DE ANEXOS DOCUMENTALES
-- Soporte documental complementario (representa archivos o referencias 
-- adicionales asociados a documentos, versiones o hallazgos)...
------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fun_delete_tab_anexos(wid_anexo gedcal.tab_doc_anexo.id_anexo%TYPE) RETURNS BOOLEAN AS
$BODY$
-- DECLARAMOS LAS VARIABLES QUE VAMOS A UTILIZAR
    DECLARE wwid_anexo gedcal.tab_doc_anexo.id_anexo%TYPE; -- Variable para almacenar el ID del anexo a eliminar, se utiliza para validar su existencia antes de intentar eliminarlo.
-- Empezamos con el desarrollo
    BEGIN
-- Validación básica de existencia de la llave primaria
        SELECT a.id_anexo INTO wwid_anexo FROM gedcal.tab_doc_anexo AS a WHERE a.id_anexo = wid_anexo;
        IF NOT FOUND THEN
            RAISE NOTICE 'El anexo % no existe, no se puede eliminar...', wid_anexo;
            RETURN FALSE;
        END IF;
-- ACA SE VA A BORRAR 
        DELETE FROM gedcal.tab_doc_anexo
        WHERE id_anexo = wid_anexo;
-- Comprobación de si la eliminación fue exitosa
        IF NOT FOUND THEN
            RETURN FALSE;
        ELSE
            RETURN TRUE;
        END IF;
    END;
$BODY$
LANGUAGE PLPGSQL;
------------------------------------------------------------------------------------
-- TABLA DE ACCIONES CORRECTIVAS
-- Entidad operativa derivada del hallazgo (gestiona las acciones definidas 
-- para mitigar, corregir o resolver un hallazgo de auditoría).
------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fun_delete_tab_accion_correctiva(wid_accion gedcal.tab_accion_correctiva.id_accion%TYPE) RETURNS BOOLEAN AS
$BODY$
-- DECLARAMOS LAS VARIABLES QUE VAMOS A UTILIZAR
    DECLARE wwid_accion gedcal.tab_accion_correctiva.id_accion%TYPE; -- Variable para almacenar el ID de la acción correctiva a eliminar, se utiliza para validar su existencia antes de intentar eliminarla.
-- Empezamos con el desarrollo   
    BEGIN
-- Validación básica de existencia de la llave primaria
        SELECT a.id_accion INTO wwid_accion FROM gedcal.tab_accion_correctiva AS a WHERE a.id_accion = wid_accion;
        IF NOT FOUND THEN
            RAISE NOTICE 'La acción correctiva % no existe, no se puede eliminar...', wid_accion;
            RETURN FALSE;
        END IF;
-- ACA SE VA A BORRAR 
        DELETE FROM gedcal.tab_accion_correctiva WHERE id_accion = wid_accion;
-- Comprobación de si la eliminación fue exitosa
        IF NOT FOUND THEN
            RETURN FALSE;
        ELSE
            RETURN TRUE;
        END IF;
    END;
$BODY$
LANGUAGE PLPGSQL;
------------------------------------------------------------------------------------
-- TABLA DE FLUJO DE TRABAJO DOCUMENTAL (WORKFLOW)
-- Historial de transiciones del documento (registro operativo 
-- de las acciones y movimientos dentro del flujo de vida del documento).
------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fun_delete_tab_workflow(wid_workflow gedcal.tab_workflow.id_workflow%TYPE) RETURNS BOOLEAN AS
$BODY$
-- DECLARAMOS LAS VARIABLES QUE VAMOS A UTILIZAR
    DECLARE wwid_workflow gedcal.tab_workflow.id_workflow%TYPE; -- Variable para almacenar el ID del workflow a eliminar, se utiliza para validar su existencia antes de intentar eliminarlo.
-- Empezamos con el desarrollo 
    BEGIN
-- Validación básica de existencia de la llave primaria
        SELECT a.id_workflow INTO wwid_workflow FROM gedcal.tab_workflow AS a WHERE a.id_workflow = wid_workflow;
        IF NOT FOUND THEN
            RAISE NOTICE 'El workflow % no existe, no se puede eliminar...', wid_workflow;
            RETURN FALSE;
        END IF;
-- ACA SE VA A BORRAR 
        DELETE FROM gedcal.tab_workflow
        WHERE id_workflow = wid_workflow;
-- Comprobación de si la eliminación fue exitosa
        IF NOT FOUND THEN
            RETURN FALSE;
        ELSE
            RETURN TRUE;
        END IF;
    END;
$BODY$
LANGUAGE PLPGSQL;