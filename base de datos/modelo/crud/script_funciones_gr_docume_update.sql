-- ========================================================
-- script_funciones_gr_docume_update
-- Script PL/pgSQL para la creación de las funciones de 
-- actualización del módulo de gestión documental y calidad. 
-- Autores: Celso Andres Martinez & Jonathan David Marquez
-- ========================================================

------------------------------------------------------------------------------------
-- TABLA DE ROLES
-- Catálogo de roles funcionales del sistema.
-- Controlan permisos lógicos dentro del ERP (ADMIN, AUDITOR, EDITOR, etc.)
------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fun_update_tab_roles(wid_rol gedcal.tab_roles.id_rol%TYPE,
                                                wnom_rol gedcal.tab_roles.nom_rol%TYPE,
                                                wany_descripcion gedcal.tab_roles.any_descripcion%TYPE) RETURNS BOOLEAN AS
$BODY$
-- DECLARACIÓN DE VARIABLES LOCALES O A UTILIZAR EN LA FUNCIÓN
    DECLARE wexistencias INTEGER; -- Variable para validar la existencia del rol a actualizar
-- Empezamos la función propiamente dicha
    BEGIN
-- Validación: El ID no debe ser nulo ni cero
        IF wid_rol IS NULL OR wid_rol = 0 THEN
            RAISE NOTICE 'Debe proporcionar un ID de rol válido.';
            RETURN FALSE;
        END IF;
-- Validación: El nombre no debe estar vacío
        IF wnom_rol IS NULL OR TRIM(wnom_rol) = '' THEN
            RAISE NOTICE 'El nombre del rol es obligatorio.';
            RETURN FALSE;
        END IF;
-- Verificación de existencia
        SELECT COUNT(id_rol) INTO wexistencias FROM gedcal.tab_roles WHERE id_rol = wid_rol;
        IF wexistencias = 0 THEN
            RAISE NOTICE 'El rol % no existe.', wid_rol;
            RETURN FALSE;
        END IF;
-- Actualización de datos
        UPDATE gedcal.tab_roles SET nom_rol = wnom_rol,
                                    any_descripcion = wany_descripcion
        WHERE id_rol = wid_rol;
-- Verificación de que la actualización se realizó correctamente
        IF FOUND THEN
            RETURN TRUE;
        END IF;
-- Si no se encontró el rol para actualizar, se retorna FALSE
        RETURN FALSE;
    END;
$BODY$
LANGUAGE PLPGSQL;
------------------------------------------------------------------------------------
-- TABLA DE USUARIOS
-- Registra los usuarios internos del sistema (personas naturales).
-- Mantiene datos personales, ubicación, estado y ciudad asociada.
------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fun_update_tab_usuario(wid_usuario gedcal.tab_usuario.id_usuario%TYPE,
                                                  wnom_usuario gedcal.tab_usuario.nom_usuario%TYPE,
                                                  wape_usuario gedcal.tab_usuario.ape_usuario%TYPE,
                                                  wcom_usuario gedcal.tab_usuario.com_usuario%TYPE,
                                                  wid_ciudad gedcal.tab_usuario.id_ciudad%TYPE,
                                                  wind_estado gedcal.tab_usuario.ind_estado%TYPE,
                                                  wusr_update gedcal.tab_usuario.usr_update%TYPE) RETURNS BOOLEAN AS
$BODY$
-- DECLARACIÓN DE VARIABLES LOCALES O A UTILIZAR EN LA FUNCIÓN
    DECLARE wexistencias INTEGER; -- Variable para validar la existencia del usuario a actualizar
    DECLARE wcompleto gedcal.tab_usuario.com_usuario%TYPE; -- Variable para almacenar el nombre completo del usuario (com_usuario)
-- Empezamos la función propiamente dicha
    BEGIN
-- Validaciones de campos requeridos
        IF wid_usuario IS NULL OR wid_usuario = 0 THEN
            RAISE NOTICE 'Debe proporcionar un ID de usuario válido.';
            RETURN FALSE;
        END IF;
-- Validación de que el nombre y apellido no sean nulos o vacíos
        IF wnom_usuario IS NULL OR TRIM(wnom_usuario) = '' OR wape_usuario IS NULL OR TRIM(wape_usuario) = '' THEN
            RAISE NOTICE 'El nombre y apellido del usuario son obligatorios.';
            RETURN FALSE;
        END IF;
-- Verificación de existencia
        SELECT COUNT(id_usuario) INTO wexistencias FROM gedcal.tab_usuario WHERE id_usuario = wid_usuario;
        IF wexistencias = 0 THEN
            RAISE NOTICE 'El usuario % no existe.', wid_usuario;
            RETURN FALSE;
        END IF;
-- Composición de nombre completo
        IF wcom_usuario IS NULL OR TRIM(wcom_usuario) = '' THEN
            wcompleto := TRIM(wnom_usuario) || ' ' || TRIM(wape_usuario);
        ELSE
            wcompleto := wcom_usuario;
        END IF;
-- Actualización de datos
        UPDATE gedcal.tab_usuario SET nom_usuario = wnom_usuario,
                                      ape_usuario = wape_usuario,
                                      com_usuario = wcompleto,
                                      id_ciudad   = wid_ciudad,
                                      ind_estado  = wind_estado,
                                      usr_update  = wusr_update,
                                      fec_update  = now()
        WHERE id_usuario = wid_usuario;
-- Verificación de que la actualización se realizó correctamente
        IF FOUND THEN
            RETURN TRUE;
        END IF;
-- Si no se encontró el usuario para actualizar, se retorna FALSE
        RETURN FALSE;
    END;
$BODY$
LANGUAGE PLPGSQL;
------------------------------------------------------------------------------------
-- TABLA DE JEFES
-- Catálogo de jefes responsables por área.
------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fun_update_tab_jefes(wid_jefe gedcal.tab_jefes.id_jefe%TYPE,
                                                wnom_jefe gedcal.tab_jefes.nom_jefe%TYPE,
                                                wape_jefe gedcal.tab_jefes.ape_jefe%TYPE,
                                                wcom_jefe gedcal.tab_jefes.com_jefe%TYPE,
                                                wid_ciudad gedcal.tab_jefes.id_ciudad%TYPE,
                                                wusr_update gedcal.tab_jefes.usr_update%TYPE) RETURNS BOOLEAN AS
$BODY$
-- DECLARACIÓN DE VARIABLES LOCALES O A UTILIZAR EN LA FUNCIÓN
    DECLARE wwid_jefe gedcal.tab_jefes.id_jefe%TYPE; -- Variable para validar la existencia del jefe a actualizar
    DECLARE wcom_jefe gedcal.tab_jefes.com_jefe%TYPE; -- Variable para almacenar el nombre completo del jefe (com_jefe)
-- Empezamos la función propiamente dicha
    BEGIN
-- Validación de que el campo "id_jefe" no sea nulo
        IF wid_jefe IS NULL OR wid_jefe = 0 THEN
            RAISE NOTICE 'La casilla del ID (Número identificador) está vacía; por favor, revise...';
            RETURN FALSE;
        END IF;
-- Validación básica de existencia de la llave primaria
        SELECT a.id_jefe INTO wwid_jefe FROM gedcal.tab_jefes AS a WHERE a.id_jefe = wid_jefe;
        IF NOT FOUND THEN
            RAISE NOTICE 'El id de jefe % no existe, revise bien...', wid_jefe;
            RETURN FALSE;
        END IF;
-- Validación de que los campos "nom_jefe" y "ape_jefe" no sean nulos
        IF wnom_jefe IS NULL OR wape_jefe IS NULL THEN
            RAISE NOTICE 'El jefe no tiene nombre o apellido; por favor, revise...';
            RETURN FALSE;
        ELSE
            wcom_jefe = wnom_jefe || ' ' || wape_jefe;
        END IF;
-- ACA SE VA A ACTUALIZAR
        UPDATE gedcal.tab_jefes SET nom_jefe   = wnom_jefe,
                                    ape_jefe   = wape_jefe,
                                    com_jefe   = wcom_jefe,
                                    id_ciudad  = wid_ciudad,
                                    usr_update = wusr_update,
                                    fec_update = now()
        WHERE id_jefe = wid_jefe;
-- Verificación de que la actualización se realizó correctamente
        IF FOUND THEN
            RETURN TRUE;
        END IF;
-- Si no se encontró el jefe para actualizar, se retorna FALSE
        RETURN FALSE;
    END;
$BODY$
LANGUAGE PLPGSQL;
------------------------------------------------------------------------------------
-- TABLA DE ÁREAS
-- Representa áreas organizacionales (Compras, Tesorería, Calidad, etc...)
------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fun_update_tab_areas(wid_area gedcal.tab_areas.id_area%TYPE,
                                                wnom_area gedcal.tab_areas.nom_area%TYPE,
                                                wusr_update gedcal.tab_areas.usr_update%TYPE) RETURNS BOOLEAN AS
$BODY$
-- DECLARACIÓN DE VARIABLES LOCALES O A UTILIZAR EN LA FUNCIÓN
    DECLARE wwid_area gedcal.tab_areas.id_area%TYPE; -- Variable para validar la existencia del área a actualizar
-- Empezamos la función propiamente dicha
    BEGIN
-- Validacion de que el campo "id_area" no sea nulo o vaya vacio
        IF wid_area IS NULL OR wid_area = 0 THEN
            RAISE NOTICE 'La casilla del ID (Número identificador) está vacía; por favor, revise...';
            RETURN FALSE;
        END IF;
-- Validacion de que el campo "nom_area" no sea nulo o vaya vacio
        IF wnom_area IS NULL OR TRIM(wnom_area) = '' THEN
            RAISE NOTICE 'La casilla del nombre del área está vacía; por favor, revise...';
            RETURN FALSE;
        END IF;
-- Validacion de la existencia de la llave primaria
        SELECT a.id_area INTO wwid_area FROM gedcal.tab_areas AS a WHERE a.id_area = wid_area;
        IF NOT FOUND THEN
            RAISE NOTICE 'El área % no existe, revise bien..', wid_area;
            RETURN FALSE;
        END IF;
-- ACA SE VA A ACTUALIZAR
        UPDATE gedcal.tab_areas SET nom_area   = wnom_area,
                                    usr_update = wusr_update,
                                    fec_update = now()
        WHERE id_area = wid_area;
-- Verificación de que la actualización se realizó correctamente
        IF FOUND THEN
            RETURN TRUE;
        END IF;
-- Si no se encontró el jefe para actualizar, se retorna FALSE
        RETURN FALSE;
    END;
$BODY$
LANGUAGE PLPGSQL;
------------------------------------------------------------------------------------
-- TABLA DE RIESGOS
-- Catálogo general de riesgos (operacionales, legales, ambientales, etc.)
------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fun_update_tab_riesgos(wid_riesgo gedcal.tab_riesgos.id_riesgo%TYPE,
                                                  wnom_riesgo gedcal.tab_riesgos.nom_riesgo%TYPE,
                                                  wany_descripcion gedcal.tab_riesgos.any_descripcion%TYPE,
                                                  wusr_update gedcal.tab_riesgos.usr_update%TYPE) RETURNS BOOLEAN AS
$BODY$
-- DECLARACIÓN DE VARIABLES LOCALES O A UTILIZAR EN LA FUNCIÓN
    DECLARE wwid_riesgo gedcal.tab_riesgos.id_riesgo%TYPE; -- Variable para validar la existencia del riesgo a actualizar
-- Empezamos la función propiamente dicha
    BEGIN
-- Validacion de que el campo "id_riesgo" no sea nulo o vaya vacio
        IF wid_riesgo IS NULL OR TRIM(wid_riesgo) = '' THEN
            RAISE NOTICE 'La casilla del ID (Número identificador) está vacía; por favor, revise...';
            RETURN FALSE;
        END IF;
-- Validacion de que el campo "nom_riesgo" no sea nulo o vaya vacio
        IF wnom_riesgo IS NULL OR TRIM(wnom_riesgo) = '' THEN
            RAISE NOTICE 'La casilla del nombre del riesgo está vacía; por favor, revise...';
            RETURN FALSE;
        END IF;
-- Validacion de la existencia de la llave primaria
        SELECT a.id_riesgo INTO wwid_riesgo FROM gedcal.tab_riesgos AS a WHERE a.id_riesgo = wid_riesgo;
        IF NOT FOUND THEN
            RAISE NOTICE 'El riesgo % no existe, revise bien..', wid_riesgo;
            RETURN FALSE;
        END IF;
-- ACA SE VA A ACTUALIZAR
        UPDATE gedcal.tab_riesgos SET nom_riesgo      = wnom_riesgo,
                                      any_descripcion = wany_descripcion,
                                      usr_update      = wusr_update,
                                      fec_update      = now()
        WHERE id_riesgo = wid_riesgo;
-- Verificación de que la actualización se realizó correctamente
        IF FOUND THEN
            RETURN TRUE;
        END IF;
-- Si no se encontró el jefe para actualizar, se retorna FALSE
        RETURN FALSE;
    END;
$BODY$
LANGUAGE PLPGSQL;
------------------------------------------------------------------------------------
-- TABLA DE NORMAS DE CALIDAD
-- Catálogo de normas aplicables (ISO, NTC, etc.)
------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fun_update_tab_normas(wid_norma gedcal.tab_normas.id_norma%TYPE,
                                                 wnom_norma gedcal.tab_normas.nom_norma%TYPE,
                                                 wany_descripcion gedcal.tab_normas.any_descripcion%TYPE,
                                                 wusr_update gedcal.tab_normas.usr_update%TYPE) RETURNS BOOLEAN AS
$BODY$
-- DECLARACIÓN DE VARIABLES LOCALES O A UTILIZAR EN LA FUNCIÓN
    DECLARE wexistencias INTEGER; -- Variable para validar la existencia de la norma a actualizar
-- Empezamos la función propiamente dicha
    BEGIN
-- Validacion de que el campo "id_norma" no sea nulo o vaya vacio
        IF wid_norma IS NULL OR TRIM(wid_norma) = '' THEN
            RAISE NOTICE 'Debe proporcionar un ID de norma válido.';
            RETURN FALSE;
        END IF;
-- Validacion de que el campo "nom_norma" no sea nulo o vaya vacio
        IF wnom_norma IS NULL OR TRIM(wnom_norma) = '' THEN
            RAISE NOTICE 'El nombre de la norma es obligatorio.';
            RETURN FALSE;
        END IF;
-- Validacion de la existencia de la llave primaria
        SELECT COUNT(id_norma) INTO wexistencias FROM gedcal.tab_normas WHERE id_norma = wid_norma;
        IF wexistencias = 0 THEN
            RAISE NOTICE 'La norma % no existe.', wid_norma;
            RETURN FALSE;
        END IF;
-- ACA SE VA A ACTUALIZAR
        UPDATE gedcal.tab_normas SET nom_norma       = wnom_norma,
                                     any_descripcion = wany_descripcion,
                                     usr_update      = wusr_update,
                                     fec_update      = now()
        WHERE id_norma = wid_norma;
-- Verificación de que la actualización se realizó correctamente
        IF FOUND THEN
            RETURN TRUE;
        END IF;
-- Si no se encontró la norma para actualizar, se retorna FALSE
        RETURN FALSE;
    END;
$BODY$
LANGUAGE PLPGSQL;
------------------------------------------------------------------------------------
-- TABLA DE CERTIFICACIONES
-- Registra certificaciones obtenidas (ISO 9001, ISO 27001, etc.)
------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fun_update_tab_certificaciones(wid_certificacion gedcal.tab_certificacion.id_certificacion%TYPE,
                                                          wnom_certificacion gedcal.tab_certificacion.nom_certificacion%TYPE,
                                                          wid_norma gedcal.tab_certificacion.id_norma%TYPE,
                                                          wfec_emision gedcal.tab_certificacion.fec_emision%TYPE,
                                                          wfec_vencimiento gedcal.tab_certificacion.fec_vencimiento%TYPE,
                                                          wusr_update gedcal.tab_certificacion.usr_update%TYPE
) RETURNS BOOLEAN AS
$BODY$
-- DECLARACIÓN DE VARIABLES LOCALES O A UTILIZAR EN LA FUNCIÓN
    DECLARE wexistencias INTEGER; -- Variable para validar la existencia de la certificación a actualizar
-- Empezamos la función propiamente dicha
    BEGIN
-- Validacion de que el campo "id_certificacion" no sea nulo o vaya vacio
        IF wid_certificacion IS NULL OR wid_certificacion = 0 THEN
            RAISE NOTICE 'Debe proporcionar un ID de certificación válido.';
            RETURN FALSE;
        END IF;
-- Validacion de que el campo "nom_certificacion" no sea nulo o vaya vacio
        IF wnom_certificacion IS NULL OR TRIM(wnom_certificacion) = '' THEN
            RAISE NOTICE 'El nombre de la certificación es obligatorio.';
            RETURN FALSE;
        END IF;
-- Validacion de que el campo "id_norma" no sea nulo o vaya vacio
        IF wfec_emision IS NULL THEN
            RAISE NOTICE 'La fecha de emisión es obligatoria.';
            RETURN FALSE;
        END IF;
-- Validacion de que el campo "fec_vencimiento" no sea nulo o vaya vacio
        IF wfec_vencimiento IS NULL OR wfec_vencimiento < wfec_emision THEN
            RAISE NOTICE 'La fecha de vencimiento debe ser igual o posterior a la emisión.';
            RETURN FALSE;
        END IF;
-- Validacion de la existencia de la llave primaria
        SELECT COUNT(id_certificacion) INTO wexistencias FROM gedcal.tab_certificacion WHERE id_certificacion = wid_certificacion;
        IF wexistencias = 0 THEN
            RAISE NOTICE 'La certificación % no existe.', wid_certificacion;
            RETURN FALSE;
        END IF;
-- ACA SE VA A ACTUALIZAR
        UPDATE gedcal.tab_certificacion SET nom_certificacion = wnom_certificacion,
                                            id_norma          = wid_norma,
                                            fec_emision       = wfec_emision,
                                            fec_vencimiento   = wfec_vencimiento,
                                            usr_update        = wusr_update,
                                            fec_update        = now()
        WHERE id_certificacion = wid_certificacion;
-- Verificación de que la actualización se realizó correctamente
        IF FOUND THEN
            RETURN TRUE;
        END IF;
-- Si no se encontró la certificación para actualizar, se retorna FALSE
        RETURN FALSE;
    END;
$BODY$
LANGUAGE PLPGSQL;
------------------------------------------------------------------------------------
-- TABLA DE ESTADOS DOCUMENTALES
-- Catálogo de estados en el ciclo de vida de los documentos.
------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fun_update_tab_estados_documento(wid_estado gedcal.tab_estado_documento.id_estado%TYPE,
                                                            wval_estado gedcal.tab_estado_documento.val_estado%TYPE,
                                                            wany_descripcion gedcal.tab_estado_documento.any_descripcion%TYPE,
                                                            wusr_update gedcal.tab_estado_documento.usr_update%TYPE) RETURNS BOOLEAN AS
$BODY$
-- DECLARACIÓN DE VARIABLES LOCALES O A UTILIZAR EN LA FUNCIÓN
    DECLARE wexistencias INTEGER; -- Variable para validar la existencia del estado documental a actualizar
-- Empezamos la función propiamente dicha
    BEGIN
-- Validacion de que el campo "id_estado" no sea nulo o vaya vacio
        IF wid_estado IS NULL OR wid_estado = 0 THEN
            RAISE NOTICE 'Debe proporcionar un ID de estado válido.';
            RETURN FALSE;
        END IF;
-- Validacion de que el campo "val_estado" no sea nulo o vaya vacio
        IF wval_estado IS NULL OR TRIM(wval_estado) = '' THEN
            RAISE NOTICE 'El valor de estado es obligatorio.';
            RETURN FALSE;
        END IF;
-- Validacion de la existencia de la llave primaria
        SELECT COUNT(id_estado) INTO wexistencias FROM gedcal.tab_estado_documento WHERE id_estado = wid_estado;
        IF wexistencias = 0 THEN
            RAISE NOTICE 'El estado % no existe.', wid_estado;
            RETURN FALSE;
        END IF;
-- ACA SE VA A ACTUALIZAR
        UPDATE gedcal.tab_estado_documento SET val_estado      = wval_estado,
                                               any_descripcion = wany_descripcion,
                                               usr_update      = wusr_update,
                                               fec_update      = now()
        WHERE id_estado = wid_estado;
-- Verificación de que la actualización se realizó correctamente
        IF FOUND THEN
            RETURN TRUE;
        END IF;
-- Si no se encontró el estado para actualizar, se retorna FALSE
        RETURN FALSE;
    END;
$BODY$
LANGUAGE PLPGSQL;
------------------------------------------------------------------------------------
-- TABLA DE ROLES POR USUARIO
-- Relación 1:N entre usuarios y roles.
-- Permite que un rol tenga múltiples usuarios.
------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fun_update_tab_roles_usuario(wid_rol gedcal.tab_roles_usuario.id_rol%TYPE,
                                                        wid_usuario gedcal.tab_roles_usuario.id_usuario%TYPE,
                                                        wfir_user   gedcal.tab_roles_usuario.fir_user%TYPE,
                                                        wusr_update gedcal.tab_roles_usuario.usr_update%TYPE) RETURNS BOOLEAN AS
$BODY$
-- DECLARACIÓN DE VARIABLES LOCALES O A UTILIZAR EN LA FUNCIÓN
    DECLARE wrol_exists     INTEGER; -- Variable para validar la existencia del rol a actualizar
    DECLARE wusuario_exists INTEGER; -- Variable para validar la existencia del usuario a actualizar
    DECLARE wrel_exists     INTEGER; -- Variable para validar la existencia de la relación rol-usuario a actualizar
-- Empezamos la función propiamente dicha
    BEGIN
-- Validaciones básicas
        IF wid_rol IS NULL OR wid_usuario IS NULL THEN
            RAISE NOTICE 'IDs de rol y usuario son requeridos.';
            RETURN FALSE;
        END IF;
-- Verificación de existencia de rol
        SELECT COUNT(id_rol) INTO wrol_exists FROM gedcal.tab_roles WHERE id_rol = wid_rol;
        IF wrol_exists = 0 THEN
            RAISE NOTICE 'El ID de rol % no existe.', wid_rol;
            RETURN FALSE;
        END IF;
-- Verificación de existencia de usuario
        SELECT COUNT(id_usuario) INTO wusuario_exists FROM gedcal.tab_usuario WHERE id_usuario = wid_usuario;
        IF wusuario_exists = 0 THEN
            RAISE NOTICE 'El ID de usuario % no existe.', wid_usuario;
            RETURN FALSE;
        END IF;
-- Verificación de existencia de la relación
        SELECT COUNT(id_rol, id_usuario) INTO wrel_exists FROM gedcal.tab_roles_usuario
        WHERE id_rol = wid_rol AND id_usuario = wid_usuario;
        IF wrel_exists = 0 THEN
            RAISE NOTICE 'La relación Rol % - Usuario % no existe.', wid_rol, wid_usuario;
            RETURN FALSE;
        END IF;
-- Actualización (campos modificables: fir_user, usr_update, fec_update)
        UPDATE gedcal.tab_roles_usuario SET fir_user   = wfir_user,
                                            usr_update = wusr_update,
                                            fec_update = now()
        WHERE id_rol = wid_rol AND id_usuario = wid_usuario;
-- Verificación de que la actualización se realizó correctamente
        IF FOUND THEN
            RETURN TRUE;
        END IF;
-- Si no se encontró la relación para actualizar, se retorna FALSE
        RETURN FALSE;
    END;
$BODY$
LANGUAGE PLPGSQL;
------------------------------------------------------------------------------------
-- TABLA DE JEFES POR AREAS	
-- Relación N:1 entre jefes y áreas. Un jefe puede estar a cargo de varias 
-- áreas, pero cada área tiene un solo jefe.
------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fun_update_tab_jefes_areas(wid_jefe    gedcal.tab_jefes_areas.id_jefe%TYPE,
                                                      wid_area    gedcal.tab_jefes_areas.id_area%TYPE,
                                                      wid_rol     gedcal.tab_jefes_areas.id_rol%TYPE,
                                                      wusr_update gedcal.tab_jefes_areas.usr_update%TYPE) RETURNS BOOLEAN AS
$BODY$
-- DECLARACIÓN DE VARIABLES LOCALES O A UTILIZAR EN LA FUNCIÓN
    DECLARE wjefe_exists INTEGER; -- Variable para validar la existencia del jefe a actualizar
    DECLARE warea_exists INTEGER; -- Variable para validar la existencia del área a actualizar
    DECLARE wrel_exists  INTEGER; -- Variable para validar la existencia de la relación jefe-área a actualizar
-- Empezamos la función propiamente dicha
    BEGIN
-- Validaciones básicas
        IF wid_jefe IS NULL OR wid_area IS NULL THEN
            RAISE NOTICE 'IDs de jefe y área son requeridos.';
            RETURN FALSE;
        END IF;
-- Verificación de existencia de jefe
        SELECT COUNT(id_jefe) INTO wjefe_exists FROM gedcal.tab_jefes WHERE id_jefe = wid_jefe;
        IF wjefe_exists = 0 THEN
            RAISE NOTICE 'El jefe % no existe.', wid_jefe;
            RETURN FALSE;
        END IF;
-- Verificación de existencia de área
        SELECT COUNT(id_area) INTO warea_exists FROM gedcal.tab_areas WHERE id_area = wid_area;
        IF warea_exists = 0 THEN
            RAISE NOTICE 'El área % no existe.', wid_area;
            RETURN FALSE;
        END IF;
-- Verificación de existencia de la relación
        SELECT COUNT(id_jefe, id_area) INTO wrel_exists FROM gedcal.tab_jefes_areas
        WHERE id_jefe = wid_jefe AND id_area = wid_area;
        IF wrel_exists = 0 THEN
            RAISE NOTICE 'La relación Jefe % - Área % no existe.', wid_jefe, wid_area;
            RETURN FALSE;
        END IF;
-- Actualización (campo modificable: id_rol, usr_update, fec_update)
        UPDATE gedcal.tab_jefes_areas SET id_rol     = wid_rol,
                                          usr_update = wusr_update,
                                          fec_update = now()
        WHERE id_jefe = wid_jefe AND id_area = wid_area;
-- Verificación de que la actualización se realizó correctamente
        IF FOUND THEN
            RETURN TRUE;
        END IF;
-- Si no se encontró la relación para actualizar, se retorna FALSE
        RETURN FALSE;
    END;
$BODY$
LANGUAGE PLPGSQL;
------------------------------------------------------------------------------------
-- ACTUALIZACIÓN DE DOCUMENTOS (ENCABEZADO Y DETALLE)
-- Función para actualizar un documento completo (encabezado y detalle) 
-- en una sola operación.
------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fun_update_documento(wid_documento     gedcal.tab_enc_documento.id_documento%TYPE,
                                                wnom_titulo       gedcal.tab_enc_documento.nom_titulo%TYPE,
                                                wtipo_documento   gedcal.tab_enc_documento.tipo_documento%TYPE,
                                                wresumen          gedcal.tab_enc_documento.resumen%TYPE,
                                                wfec_publicacion  gedcal.tab_enc_documento.fec_publicacion%TYPE,
                                                wfec_revision     gedcal.tab_enc_documento.fec_revision%TYPE,
                                                wid_tercero       gedcal.tab_enc_documento.id_tercero%TYPE,
                                                wany_desc_version gedcal.tab_det_documento.any_descripcion%TYPE,
                                                wid_rol           gedcal.tab_roles.id_rol%TYPE,
                                                wusr_update       gedcal.tab_enc_documento.usr_update%TYPE) RETURNS BOOLEAN AS
$BODY$
-- DECLARACIÓN DE VARIABLES LOCALES O A UTILIZAR EN LA FUNCIÓN
    DECLARE wdoc_exists     INTEGER; -- Variable para validar la existencia del documento a actualizar
    DECLARE wtercero_exists INTEGER; -- Variable para validar la existencia del tercero responsable a actualizar
    DECLARE wrol_exists     INTEGER; -- Variable para validar la existencia del rol de versión a actualizar
-- Empezamos la función propiamente dicha
    BEGIN
-- Validaciones principales
        IF wid_documento IS NULL OR TRIM(wid_documento) = '' THEN
            RAISE NOTICE 'Debe proporcionar un ID de documento válido.';
            RETURN FALSE;
        END IF;
-- Validación de campos obligatorios
        IF wnom_titulo IS NULL OR TRIM(wnom_titulo) = '' THEN
            RAISE NOTICE 'El título es obligatorio.';
            RETURN FALSE;
        END IF;
-- Validación de fechas
        IF wfec_publicacion IS NULL THEN
            RAISE NOTICE 'La fecha de publicación es obligatoria.';
            RETURN FALSE;
        END IF;
-- Validación de fecha de revisión (si se proporciona, debe ser igual o posterior a la publicación)
        IF wfec_revision IS NULL OR wfec_revision < wfec_publicacion THEN
            RAISE NOTICE 'La fecha de revisión debe ser igual o posterior a la publicación.';
            RETURN FALSE;
        END IF;
-- Verificación de existencia de documento
        SELECT COUNT(id_documento) INTO wdoc_exists FROM gedcal.tab_enc_documento WHERE id_documento = wid_documento;
        IF wdoc_exists = 0 THEN
            RAISE NOTICE 'El documento % no existe.', wid_documento;
            RETURN FALSE;
        END IF;
-- Verificar tercero
        SELECT COUNT(id_tercero) INTO wtercero_exists FROM public.tab_terceros WHERE id_tercero = wid_tercero;
        IF wtercero_exists = 0 THEN
            RAISE NOTICE 'El tercero responsable % no existe.', wid_tercero;
            RETURN FALSE;
        END IF;
-- Verificar rol
        SELECT COUNT(id_rol) INTO wrol_exists FROM gedcal.tab_roles WHERE id_rol = wid_rol;
        IF wrol_exists = 0 THEN
            RAISE NOTICE 'El rol % para la versión no existe.', wid_rol;
            RETURN FALSE;
        END IF;
-- Actualización encabezado
        UPDATE gedcal.tab_enc_documento SET nom_titulo      = wnom_titulo,
                                            tipo_documento  = wtipo_documento,
                                            resumen         = wresumen,
                                            fec_publicacion = wfec_publicacion,
                                            fec_revision    = wfec_revision,
                                            id_tercero      = wid_tercero,
                                            usr_update      = wusr_update,
                                            fec_update      = now()
        WHERE id_documento = wid_documento;
-- Actualización de todas las versiones del documento (descripción y rol)
        UPDATE gedcal.tab_det_documento SET any_descripcion = wany_desc_version,
                                            id_rol          = wid_rol,
                                            usr_update      = wusr_update,
                                            fec_update      = now()
        WHERE id_documento = wid_documento;
-- Verificación de que al menos una de las actualizaciones se realizó correctamente
        IF FOUND THEN
            RETURN TRUE;
        END IF;
-- Si no se encontró el documento para actualizar, se retorna FALSE
        RETURN FALSE;
    END;
$BODY$
LANGUAGE PLPGSQL;
------------------------------------------------------------------------------------
-- TABLA DE RELACIÓN DOCUMENTO–NORMA
-- Entidad asociativa de cumplimiento normativo (vincula documentos con normas).
-- Relación 1:N entre documentos y normas (un documento puede estar asociado a 
-- varias normas, pero cada relación es con una sola norma).
------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fun_update_tab_doc_norma(wid_documento     gedcal.tab_doc_norma.id_documento%TYPE,
                                                    wid_norma_antigua gedcal.tab_doc_norma.id_norma%TYPE,
                                                    wid_norma_nueva   gedcal.tab_doc_norma.id_norma%TYPE,
                                                    wusr_update       VARCHAR(60)) RETURNS BOOLEAN AS
$BODY$
-- DECLARACIÓN DE VARIABLES LOCALES O A UTILIZAR EN LA FUNCIÓN
    DECLARE wdoc_exists   INTEGER; -- Variable para validar la existencia del documento a actualizar
    DECLARE wnorma_exists INTEGER; -- Variable para validar la existencia de la nueva norma a actualizar
    DECLARE wrel_exists   INTEGER; -- Variable para validar la existencia de la relación documento-norma a actualizar
-- Empezamos la función propiamente dicha
    BEGIN
-- Validaciones básicas
        IF wid_documento IS NULL OR wid_norma_antigua IS NULL OR wid_norma_nueva IS NULL THEN
            RAISE NOTICE 'Debe proporcionar ID de documento, norma antigua y norma nueva.';
            RETURN FALSE;
        END IF;
-- Verificación de existencia de documento
        SELECT COUNT(id_documento) INTO wdoc_exists FROM gedcal.tab_enc_documento WHERE id_documento = wid_documento;
        IF wdoc_exists = 0 THEN
            RAISE NOTICE 'El documento % no existe.', wid_documento;
            RETURN FALSE;
        END IF;
-- Verificación de existencia de nueva norma
        SELECT COUNT(id_norma) INTO wnorma_exists FROM gedcal.tab_normas WHERE id_norma = wid_norma_nueva;
        IF wnorma_exists = 0 THEN
            RAISE NOTICE 'La nueva norma % no existe.', wid_norma_nueva;
            RETURN FALSE;
        END IF;
-- Verificación de existencia de la relación documento-norma antigua
        SELECT COUNT(id_norma, id_documento) INTO wrel_exists FROM gedcal.tab_doc_norma
        WHERE id_documento = wid_documento AND id_norma = wid_norma_antigua;
        IF wrel_exists = 0 THEN
            RAISE NOTICE 'La relación Documento % - Norma % no existe.', wid_documento, wid_norma_antigua;
            RETURN FALSE;
        END IF;
-- Actualización de la relación documento-norma
        UPDATE gedcal.tab_doc_norma SET id_norma = wid_norma_nueva
        WHERE id_documento = wid_documento AND id_norma = wid_norma_antigua;
-- Verificación de que la actualización se realizó correctamente
        IF FOUND THEN
            RETURN TRUE;
        END IF;
-- Si no se encontró la relación para actualizar, se retorna FALSE
        RETURN FALSE;
    END;
$BODY$
LANGUAGE PLPGSQL;

------------------------------------------------------------------------------------
-- TABLA DE ANEXOS DOCUMENTALES
-- Soporte documental complementario (archivos o referencias 
-- asociadas a documentos, versiones o hallazgos).
-- Exactamente uno de: id_documento, id_version o id_hallazgo debe indicarse.
------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fun_update_tab_anexos(wid_anexo    gedcal.tab_doc_anexo.id_anexo%TYPE,
                                                 wnom_anexo   gedcal.tab_doc_anexo.nom_anexo%TYPE,
                                                 wid_documento gedcal.tab_doc_anexo.id_documento%TYPE DEFAULT NULL,
                                                 wid_version  gedcal.tab_doc_anexo.id_version%TYPE DEFAULT NULL,
                                                 wid_hallazgo gedcal.tab_hallazgo.id_hallazgo%TYPE DEFAULT NULL) RETURNS BOOLEAN AS
$BODY$
-- DECLARACIÓN DE VARIABLES LOCALES O A UTILIZAR EN LA FUNCIÓN
    DECLARE wanexo_exists INTEGER; -- Variable para validar la existencia del anexo a actualizar
-- Empezamos la función propiamente dicha
    BEGIN
-- Validaciones básicas
        IF wid_anexo IS NULL OR TRIM(wid_anexo) = '' THEN
            RAISE NOTICE 'Debe proporcionar un ID de anexo válido.';
            RETURN FALSE;
        END IF;
-- Validación de campos obligatorios
        IF wnom_anexo IS NULL OR TRIM(wnom_anexo) = '' THEN
            RAISE NOTICE 'El nombre del anexo es obligatorio.';
            RETURN FALSE;
        END IF;
-- Validación de que exactamente uno de los campos padre esté indicado
        SELECT COUNT(id_anexo) INTO wanexo_exists FROM gedcal.tab_doc_anexo WHERE id_anexo = wid_anexo;
        IF wanexo_exists = 0 THEN
            RAISE NOTICE 'El anexo % no existe.', wid_anexo;
            RETURN FALSE;
        END IF;
-- Validar regla de un solo padre (igual que en el INSERT)
        IF (CASE WHEN wid_documento IS NOT NULL AND TRIM(wid_documento) <> '' THEN 1 ELSE 0 END) + -- Validación de documento padre
        (CASE WHEN wid_version IS NOT NULL AND TRIM(wid_version) <> '' THEN 1 ELSE 0 END) + -- Validación de versión padre
        (CASE WHEN wid_hallazgo IS NOT NULL AND TRIM(wid_hallazgo) <> '' THEN 1 ELSE 0 END) <> 1 THEN -- Validación de hallazgo padre
-- Si la suma de padres indicados no es exactamente 1, se muestra un mensaje de error y se retorna FALSE
            RAISE NOTICE 'Debe indicar exactamente un padre: documento, versión o hallazgo.';
            RETURN FALSE;
        END IF;
-- Validar existencia del padre indicado
        IF wid_documento IS NOT NULL AND TRIM(wid_documento) <> '' THEN
            IF NOT EXISTS (SELECT 1 FROM gedcal.tab_enc_documento WHERE id_documento = wid_documento) THEN
                RAISE NOTICE 'El documento % no existe.', wid_documento;
                RETURN FALSE;
            END IF;
        END IF;
-- Validar existencia de versión (si se indicó)
        IF wid_version IS NOT NULL AND TRIM(wid_version) <> '' THEN
            IF NOT EXISTS (SELECT 1 FROM gedcal.tab_det_documento WHERE id_version = wid_version) THEN
                RAISE NOTICE 'La versión % no existe.', wid_version;
                RETURN FALSE;
            END IF;
        END IF;
-- Validar existencia de hallazgo (si se indicó)
        IF wid_hallazgo IS NOT NULL AND TRIM(wid_hallazgo) <> '' THEN
            IF NOT EXISTS (SELECT 1 FROM gedcal.tab_hallazgo WHERE id_hallazgo = wid_hallazgo) THEN
                RAISE NOTICE 'El hallazgo % no existe.', wid_hallazgo;
                RETURN FALSE;
            END IF;
        END IF;
-- Actualización del anexo (campos modificables: id_documento, id_version, id_hallazgo, nom_anexo)
        UPDATE gedcal.tab_doc_anexo SET id_documento = CASE WHEN wid_documento IS NOT NULL AND TRIM(wid_documento) <> '' THEN TRIM(wid_documento) ELSE NULL END, -- Si el nuevo valor de id_documento es nulo o vacío, se establece a NULL
                                        id_version   = CASE WHEN wid_version IS NOT NULL AND TRIM(wid_version) <> '' THEN TRIM(wid_version) ELSE NULL END, -- Si el nuevo valor de id_version es nulo o vacío, se establece a NULL
                                        id_hallazgo  = CASE WHEN wid_hallazgo IS NOT NULL AND TRIM(wid_hallazgo) <> '' THEN TRIM(wid_hallazgo) ELSE NULL END, -- Si el nuevo valor de id_hallazgo es nulo o vacío, se establece a NULL
                                        nom_anexo    = wnom_anexo
        WHERE id_anexo = wid_anexo;
-- Verificación de que la actualización se realizó correctamente
        IF FOUND THEN
            RETURN TRUE;
        END IF;
-- Si no se encontró el anexo para actualizar, se retorna FALSE
        RETURN FALSE;
    END;
$BODY$
LANGUAGE PLPGSQL;
------------------------------------------------------------------------------------
-- TABLA DE ACCIONES CORRECTIVAS
-- Gestión de acciones para mitigar, corregir o resolver hallazgos de auditoría.
------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fun_update_tab_accion_correctiva(wid_accion      gedcal.tab_accion_correctiva.id_accion%TYPE,
                                                            wid_hallazgo    gedcal.tab_accion_correctiva.id_hallazgo%TYPE,
                                                            wid_tercero     public.tab_terceros.id_tercero%TYPE,
                                                            wfec_compromiso gedcal.tab_accion_correctiva.fec_compromiso%TYPE,
                                                            wfec_ejecucion  gedcal.tab_accion_correctiva.fec_ejecucion%TYPE,
                                                            wval_estado     gedcal.tab_accion_correctiva.val_estado%TYPE,
                                                            wany_descripcion gedcal.tab_accion_correctiva.any_descripcion%TYPE,
                                                            wusr_update     gedcal.tab_accion_correctiva.usr_update%TYPE) RETURNS BOOLEAN AS
$BODY$
-- DECLARACIÓN DE VARIABLES LOCALES O A UTILIZAR EN LA FUNCIÓN
    DECLARE waccion_exists   INTEGER; -- Variable para validar la existencia de la acción correctiva a actualizar
    DECLARE whallazgo_exists INTEGER; -- Variable para validar la existencia del hallazgo asociado a actualizar
    DECLARE wtercero_exists  INTEGER; -- Variable para validar la existencia del tercero asociado a actualizar
-- Empezamos la función propiamente dicha
    BEGIN
-- Validaciones principales
        IF wid_accion IS NULL OR TRIM(wid_accion) = '' THEN
            RAISE NOTICE 'Debe proporcionar un ID de acción válido.';
            RETURN FALSE;
        END IF;
-- Validación de campos obligatorios
        IF wid_hallazgo IS NULL OR wid_tercero IS NULL THEN
            RAISE NOTICE 'ID de hallazgo y tercero son obligatorios.';
            RETURN FALSE;
        END IF;
-- Validación de fechas de compromiso y ejecución
        IF wfec_compromiso IS NULL THEN
            RAISE NOTICE 'La fecha de compromiso es obligatoria.';
            RETURN FALSE;
        END IF;
-- Validación de fecha de ejecución (si se proporciona, no puede ser anterior a la de compromiso)
        IF wfec_ejecucion IS NOT NULL AND wfec_ejecucion < wfec_compromiso THEN
            RAISE NOTICE 'La fecha de ejecución no puede ser anterior a la de compromiso.';
            RETURN FALSE;
        END IF;
-- Validación de estado
        IF wval_estado IS NULL OR TRIM(wval_estado) = '' THEN
            RAISE NOTICE 'El estado de la acción es obligatorio.';
            RETURN FALSE;
        END IF;
-- Validación de la existencia de la acción correctiva a actualizar
        SELECT COUNT(id_accion) INTO waccion_exists FROM gedcal.tab_accion_correctiva WHERE id_accion = wid_accion;
        IF waccion_exists = 0 THEN
            RAISE NOTICE 'La acción correctiva % no existe.', wid_accion;
            RETURN FALSE;
        END IF;
-- Validación de la existencia del hallazgo asociado a actualizar
        SELECT COUNT(id_hallazgo) INTO whallazgo_exists FROM gedcal.tab_hallazgo WHERE id_hallazgo = wid_hallazgo;
        IF whallazgo_exists = 0 THEN
            RAISE NOTICE 'El hallazgo asociado no existe.', wid_hallazgo;
            RETURN FALSE;
        END IF;
-- Validación de la existencia del tercero asociado a actualizar
        SELECT COUNT(id_tercero) INTO wtercero_exists FROM public.tab_terceros WHERE id_tercero = wid_tercero;
        IF wtercero_exists = 0 THEN
            RAISE NOTICE 'El tercero asociado no existe.', wid_tercero;
            RETURN FALSE;
        END IF;
-- Actualización de la acción correctiva (campos modificables: id_hallazgo, id_tercero, fec_compromiso, fec_ejecucion, val_estado, any_descripcion)
        UPDATE gedcal.tab_accion_correctiva SET id_hallazgo     = wid_hallazgo,
                                                id_tercero      = wid_tercero,
                                                fec_compromiso  = wfec_compromiso,
                                                fec_ejecucion   = wfec_ejecucion,
                                                val_estado      = wval_estado,
                                                any_descripcion = wany_descripcion,
                                                usr_update      = wusr_update,
                                                fec_update      = now()
        WHERE id_accion = wid_accion;
-- Verificación de que la actualización se realizó correctamente
        IF FOUND THEN
            RETURN TRUE;
        END IF;
-- Si no se encontró la acción para actualizar, se retorna FALSE
        RETURN FALSE;
    END;
$BODY$
LANGUAGE PLPGSQL;
------------------------------------------------------------------------------------
-- TABLA DE FLUJO DE TRABAJO DOCUMENTAL (WORKFLOW)
-- Gestión de estados, responsables y comentarios en el ciclo de vida documental.
------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fun_update_tab_workflow(wid_workflow    gedcal.tab_workflow.id_workflow%TYPE,
                                                   wany_comentario gedcal.tab_workflow.any_comentario%TYPE) RETURNS BOOLEAN AS
$BODY$
-- DECLARACIÓN DE VARIABLES LOCALES O A UTILIZAR EN LA FUNCIÓN
    DECLARE wworkflow_exists INTEGER;-- Variable para validar la existencia del workflow a actualizar
-- Empezamos la función propiamente dicha
    BEGIN
-- Validaciones principales
        IF wid_workflow IS NULL OR wid_workflow = 0 THEN
            RAISE NOTICE 'Debe proporcionar un ID de workflow válido.';
            RETURN FALSE;
        END IF;
-- Validación de campos obligatorios
        IF wany_comentario IS NULL OR TRIM(wany_comentario) = '' THEN
            RAISE NOTICE 'El comentario es obligatorio.';
            RETURN FALSE;
        END IF;
-- Validación de la existencia del workflow a actualizar
        SELECT COUNT(id_workflow) INTO wworkflow_exists FROM gedcal.tab_workflow WHERE id_workflow = wid_workflow;
        IF wworkflow_exists = 0 THEN
            RAISE NOTICE 'El workflow % no existe.', wid_workflow;
            RETURN FALSE;
        END IF;
-- Actualización del workflow (campo modificable: any_comentario)
        UPDATE gedcal.tab_workflow SET any_comentario = wany_comentario
        WHERE id_workflow = wid_workflow;
-- Verificación de que la actualización se realizó correctamente
        IF FOUND THEN
            RETURN TRUE;
        END IF;
-- Si no se encontró el workflow para actualizar, se retorna FALSE
        RETURN FALSE;
    END;
$BODY$
LANGUAGE PLPGSQL;