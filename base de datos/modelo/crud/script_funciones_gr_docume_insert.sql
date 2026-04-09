-- --------------------------------------------------------
-- script_funciones_gr_docume_insert
-- Script PLPGSQL para la creación de las funciones de 
-- "insert" del modulo de gestion documental y calidad. 
-- Autores: Celso Andres Martinez & Jonathan David Marquez
-- --------------------------------------------------------

------------------------------------------------------------------------------------
-- TABLA DE ROLES
-- Catálogo de roles funcionales del sistema.
-- Controlan permisos lógicos dentro del ERP (ADMIN, AUDITOR, EDITOR, etc.)
------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fun_insert_tab_roles(wid_rol gedcal.tab_roles.id_rol%TYPE,
                                                wnom_rol gedcal.tab_roles.nom_rol%TYPE,
                                                wany_descripcion gedcal.tab_roles.any_descripcion%TYPE) RETURNS BOOLEAN AS
$BODY$
-- DECLARAMOS LAS VARIABLES QUE VAMOS A UTILIZAR 
    DECLARE wwid_rol gedcal.tab_roles.id_rol%TYPE;
-- Empezamos con el desarrollo
    BEGIN
-- VALIDACIONES BASICAS
-- Validacion de que el campo "id_rol" no sea nulo o vaya vacio
        IF wid_rol IS NULL OR wid_rol = 0 THEN
            RAISE NOTICE 'La casilla del ID (Número identificador) está vacía; por favor, revise...';
            RETURN FALSE;
        END IF;
-- Validacion de que el campo "nom_rol" no sea nulo o vaya vacio
        IF wnom_rol IS NULL OR TRIM(wnom_rol) = '' THEN
            RAISE NOTICE 'La casilla del nombre del rol está vacía; por favor, revise...';
            RETURN FALSE;
        END IF;
-- Validacion de la existencia de la llave primaria 
        SELECT a.id_rol INTO wwid_rol FROM gedcal.tab_roles AS a
        WHERE a.id_rol = wid_rol;
        IF FOUND THEN
            RAISE NOTICE 'El rol % ya existe, revise bien...', wid_rol;
            RETURN FALSE;
        END IF;
-- ACA SE VA A INSERTAR
        INSERT INTO gedcal.tab_roles (id_rol, nom_rol, any_descripcion)
        VALUES(wid_rol, wnom_rol, wany_descripcion);
-- Ultima medida de seguridad para saber que si funciono  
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
CREATE OR REPLACE FUNCTION fun_insert_tab_usuario(wid_usuario gedcal.tab_usuario.id_usuario%TYPE,
                                                  wnom_usuario gedcal.tab_usuario.nom_usuario%TYPE,
                                                  wape_usuario gedcal.tab_usuario.ape_usuario%TYPE,
                                                  wcom_usuario gedcal.tab_usuario.com_usuario%TYPE,
                                                  wid_ciudad gedcal.tab_usuario.id_ciudad%TYPE,
                                                  wval_latitud gedcal.tab_usuario.val_latitud%TYPE,
                                                  wval_longitud gedcal.tab_usuario.val_longitud%TYPE,
                                                  wind_estado gedcal.tab_usuario.ind_estado%TYPE,
                                                  wusr_insert gedcal.tab_usuario.usr_insert%TYPE) RETURNS BOOLEAN AS
$BODY$
-- DECLARAMOS LAS VARIABLES QUE VAMOS A UTILIZAR
    DECLARE wwid_usuario gedcal.tab_usuario.id_usuario%TYPE;
    DECLARE wwid_ciudad  public.tab_ciudades.id_ciudad%TYPE;
-- Empezamos con el desarrollo
    BEGIN
-- VALIDACIONES BASICAS
-- Validacion de que el campo "id_usuario" no sea nulo o vaya vacio
        IF wid_usuario IS NULL OR wid_usuario = 0 THEN
            RAISE NOTICE 'La casilla del ID (Número identificador) está vacía; por favor, revise...';
            RETURN FALSE;
        END IF;
-- Validacion de la existencia de la llave primaria 
        SELECT a.id_usuario INTO wwid_usuario FROM gedcal.tab_usuario AS a
        WHERE a.id_usuario = wid_usuario;
        IF FOUND THEN
            RAISE NOTICE 'El id de usuario % ya existe, revise bien..', wid_usuario;
            RETURN FALSE;
        END IF;
-- Validacion de que los campos "nom_usuario" y "ape_usuario" no sean nulos o vayan vacios
        IF wnom_usuario IS NULL OR wape_usuario IS NULL THEN
            RAISE NOTICE 'El usuario no tiene nombre o apellido; por favor, revise...';
            RETURN FALSE;
-- Unificacion del nombre con el apellido y guardarlo en "com_usuario"
        ELSE
            wcom_usuario = wnom_usuario || ' ' || wape_usuario;
        END IF;
-- Validacion de la existencia de la ciudad  
        SELECT id_ciudad INTO wwid_ciudad FROM public.tab_ciudades WHERE id_ciudad = wid_ciudad;
        IF NOT FOUND THEN
            RAISE NOTICE 'La ciudad no existe... Créela porque el usuario debe ser de alguna...';
            RETURN FALSE;
        END IF;
-- Validacion del indicador de estado
        IF wind_estado IS NULL THEN 
            RAISE NOTICE 'La casilla indicador de estado está vacía; por favor, revise...';
            RETURN FALSE;
        END IF;
-- ACA SE VA A INSERTAR
        INSERT INTO gedcal.tab_usuario (id_usuario, nom_usuario, ape_usuario, com_usuario, id_ciudad, val_latitud, val_longitud, ind_estado, usr_insert)
        VALUES(wid_usuario, wnom_usuario, wape_usuario, wcom_usuario, wid_ciudad, wval_latitud, wval_longitud, wind_estado, wusr_insert);
-- Ultima medida de seguridad para saber que si funciono 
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
CREATE OR REPLACE FUNCTION fun_insert_tab_jefes(wid_jefe gedcal.tab_jefes.id_jefe%TYPE,
                                                wnom_jefe gedcal.tab_jefes.nom_jefe%TYPE,
                                                wape_jefe gedcal.tab_jefes.ape_jefe%TYPE,
                                                wcom_jefe gedcal.tab_jefes.com_jefe%TYPE,
                                                wid_ciudad gedcal.tab_jefes.id_ciudad%TYPE,
                                                wval_latitud gedcal.tab_jefes.val_latitud%TYPE,
                                                wval_longitud gedcal.tab_jefes.val_longitud%TYPE,
                                                wusr_insert gedcal.tab_jefes.usr_insert%TYPE) RETURNS BOOLEAN AS
$BODY$
-- DECLARAMOS LAS VARIABLES QUE VAMOS A UTILIZAR
    DECLARE wwid_jefe   gedcal.tab_jefes.id_jefe%TYPE;
    DECLARE wwid_ciudad public.tab_ciudades.id_ciudad%TYPE;    
-- Empezamos con el desarrollo
    BEGIN
-- VALIDACIONES BASICAS
-- Validacion de que el campo "id_jefe" no sea nulo o vaya vacio
        IF wid_jefe IS NULL OR wid_jefe = 0 THEN
            RAISE NOTICE 'La casilla del ID (Número identificador) está vacía; por favor, revise...';
            RETURN FALSE;
        END IF;
-- Validacion de la existencia de la llave primaria 
        SELECT a.id_jefe INTO wwid_jefe FROM gedcal.tab_jefes AS a
        WHERE a.id_jefe = wid_jefe;
        IF FOUND THEN
            RAISE NOTICE 'El id de jefe % ya existe, revise bien..',wid_jefe;
            RETURN FALSE;
        END IF;
-- Validacion de que los campos "nom_jefe" y "ape_jefe" no sean nulos o vayan vacios
        IF wnom_jefe IS NULL OR wape_jefe IS NULL THEN
            RAISE NOTICE 'El jefe no tiene nombre o apellido; por favor, revise...';
            RETURN FALSE;
-- Unificacion del nombre con el apellido y guardarlo en "com_jefe"
        ELSE
            wcom_jefe = wnom_jefe || ' ' || wape_jefe;
        END IF;
-- Validacion de la existencia de la ciudad  
        SELECT id_ciudad INTO wwid_ciudad FROM public.tab_ciudades WHERE id_ciudad = wid_ciudad;
        IF NOT FOUND THEN
            RAISE NOTICE 'La ciudad no existe... Créela porque el jefe debe ser de alguna...';
            RETURN FALSE;
        END IF;
-- ACA SE VA A INSERTAR
        INSERT INTO gedcal.tab_jefes (id_jefe, nom_jefe, ape_jefe, com_jefe, id_ciudad, val_latitud, val_longitud, usr_insert)
        VALUES(wid_jefe, wnom_jefe, wape_jefe, wcom_jefe, wid_ciudad, wval_latitud, wval_longitud, wusr_insert);
-- Ultima medida de seguridad para saber que si funciono 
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
CREATE OR REPLACE FUNCTION fun_insert_tab_areas(wid_area gedcal.tab_areas.id_area%TYPE,
                                                wnom_area gedcal.tab_areas.nom_area%TYPE) RETURNS BOOLEAN AS
$BODY$
-- DECLARAMOS LAS VARIABLES QUE VAMOS A UTILIZAR
    DECLARE wwid_area gedcal.tab_areas.id_area%TYPE;
-- Empezamos con el desarrollo
    BEGIN
-- VALIDACIONES BASICAS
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
        SELECT a.id_area INTO wwid_area FROM gedcal.tab_areas AS a
        WHERE a.id_area = wid_area;
        IF FOUND THEN
            RAISE NOTICE 'El area % ya existe, revise bien..',wid_area;
            RETURN FALSE;
        END IF;
-- ACA SE VA A INSERTAR
        INSERT INTO gedcal.tab_areas (id_area, nom_area)
        VALUES(wid_area, wnom_area);
-- Ultima medida de seguridad para saber que si funciono 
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
CREATE OR REPLACE FUNCTION fun_insert_tab_riesgos(wid_riesgo gedcal.tab_riesgos.id_riesgo%TYPE,
                                                  wnom_riesgo gedcal.tab_riesgos.nom_riesgo%TYPE,
                                                  wany_descripcion gedcal.tab_riesgos.any_descripcion%TYPE,
                                                  wusr_insert gedcal.tab_riesgos.usr_insert%TYPE) RETURNS BOOLEAN AS
$BODY$
-- DECLARAMOS LAS VARIABLES QUE VAMOS A UTILIZAR
    DECLARE wwid_riesgo gedcal.tab_riesgos.id_riesgo%TYPE;
-- Empezamos con el desarrollo
    BEGIN
-- VALIDACIONES BASICAS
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
        SELECT a.id_riesgo INTO wwid_riesgo FROM gedcal.tab_riesgos AS a
        WHERE a.id_riesgo = wid_riesgo;
        IF FOUND THEN
            RAISE NOTICE 'El riesgo % ya existe, revise bien..',wid_riesgo;
            RETURN FALSE;
        END IF;
-- ACA SE VA A INSERTAR
        INSERT INTO gedcal.tab_riesgos (id_riesgo, nom_riesgo, any_descripcion, usr_insert)
        VALUES(wid_riesgo, wnom_riesgo, wany_descripcion, wusr_insert);
-- Ultima medida de seguridad para saber que si funciono 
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
CREATE OR REPLACE FUNCTION fun_insert_tab_normas(wid_norma gedcal.tab_normas.id_norma%TYPE,
                                                 wnom_norma gedcal.tab_normas.nom_norma%TYPE,
                                                 wany_descripcion gedcal.tab_normas.any_descripcion%TYPE,
                                                 wusr_insert gedcal.tab_normas.usr_insert%TYPE) RETURNS BOOLEAN AS
$BODY$
-- DECLARAMOS LAS VARIABLES QUE VAMOS A UTILIZAR
    DECLARE wwid_norma gedcal.tab_normas.id_norma%TYPE;
-- Empezamos con el desarrollo
    BEGIN
-- VALIDACIONES BASICAS
-- Validacion de que el campo "id_norma" no sea nulo o vaya vacio
        IF wid_norma IS NULL OR TRIM(wid_norma) = '' THEN
            RAISE NOTICE 'La casilla del ID (Número identificador) está vacía; por favor, revise...';
            RETURN FALSE;
        END IF;
-- Validacion de que el campo "nom_norma" no sea nulo o vaya vacio
        IF wnom_norma IS NULL OR TRIM(wnom_norma) = '' THEN
            RAISE NOTICE 'La casilla del nombre de la norma está vacía; por favor, revise...';
            RETURN FALSE;
        END IF;
-- Validacion de la existencia de la llave primaria 
        SELECT a.id_norma INTO wwid_norma FROM gedcal.tab_normas AS a
        WHERE a.id_norma = wid_norma;
        IF FOUND THEN
            RAISE NOTICE 'Esa norma % ya existe, revise bien..',wid_norma;
            RETURN FALSE;
        END IF;
-- ACA SE VA A INSERTAR
        INSERT INTO gedcal.tab_normas (id_norma, nom_norma, any_descripcion, usr_insert)
        VALUES(wid_norma, wnom_norma, wany_descripcion, wusr_insert);
-- Ultima medida de seguridad para saber que si funciono 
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
CREATE OR REPLACE FUNCTION fun_insert_tab_certificacion(wid_certificacion gedcal.tab_certificacion.id_certificacion%TYPE,
                                                        wnom_certificacion gedcal.tab_certificacion.nom_certificacion%TYPE,
                                                        wid_norma gedcal.tab_certificacion.id_norma%TYPE,
                                                        wfec_emision gedcal.tab_certificacion.fec_emision%TYPE,
                                                        wfec_vencimiento gedcal.tab_certificacion.fec_vencimiento%TYPE,
                                                        wusr_insert gedcal.tab_certificacion.usr_insert%TYPE) RETURNS BOOLEAN AS
$BODY$
-- DECLARAMOS LAS VARIABLES QUE VAMOS A UTILIZAR
    DECLARE wwid_certificacion gedcal.tab_certificacion.id_certificacion%TYPE;
-- Empezamos con el desarrollo    
    BEGIN
-- VALIDACIONES BASICAS
-- Validacion de que el campo "id_certificacion" no sea nulo o vaya vacio
        IF wid_certificacion IS NULL OR wid_certificacion = 0 THEN
            RAISE NOTICE 'La casilla del ID (Número identificador) está vacía; por favor, revise...';
            RETURN FALSE;
        END IF;
-- Validacion de que el campo "nom_certificacion" no sea nulo o vaya vacio
        IF wnom_certificacion IS NULL OR TRIM(wnom_certificacion) = '' THEN
            RAISE NOTICE 'La casilla del nombre de la certificación está vacía; por favor, revise...';
            RETURN FALSE;
        END IF;
-- Validacion de la fecha de emision
        IF wfec_emision IS NULL THEN
            RAISE NOTICE 'La casilla de la fecha de emisión está vacía; por favor, revise...';
            RETURN FALSE;
        END IF; 
-- Validacion de la fecha de vencimiento (debe ser >= emision)
        IF wfec_vencimiento IS NULL OR wfec_vencimiento < wfec_emision THEN 
            RAISE NOTICE 'La fecha de vencimiento está vacía o es anterior a la de emisión; por favor, revise...';
            RETURN FALSE;
        END IF;
-- Validacion de la existencia de la llave primaria    
        SELECT a.id_certificacion INTO wwid_certificacion FROM gedcal.tab_certificacion AS a
        WHERE a.id_certificacion = wid_certificacion;
        IF FOUND THEN
            RAISE NOTICE 'Esa certificación % ya existe, revise bien..',wid_certificacion;
            RETURN FALSE;
        END IF;
-- ACA SE VA A INSERTAR
        INSERT INTO gedcal.tab_certificacion (id_certificacion, nom_certificacion, id_norma, fec_emision, fec_vencimiento, usr_insert)
        VALUES(wid_certificacion, wnom_certificacion, wid_norma, wfec_emision, wfec_vencimiento, wusr_insert);
-- Ultima medida de seguridad para saber que si funciono 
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
CREATE OR REPLACE FUNCTION fun_insert_tab_estado_documento(wid_estado gedcal.tab_estado_documento.id_estado%TYPE,
                                                           wval_estado gedcal.tab_estado_documento.val_estado%TYPE,
                                                           wany_descripcion gedcal.tab_estado_documento.any_descripcion%TYPE) RETURNS BOOLEAN AS
$BODY$
-- DECLARAMOS LAS VARIABLES QUE VAMOS A UTILIZAR
    DECLARE wwid_estado gedcal.tab_estado_documento.id_estado%TYPE;
-- Empezamos con el desarrollo
    BEGIN
-- VALIDACIONES BASICAS
-- Validacion de que el campo "id_estado" no sea nulo o vaya vacio
        IF wid_estado IS NULL OR wid_estado = 0 THEN
            RAISE NOTICE 'La casilla del ID (Número identificador) está vacía; por favor, revise...';
            RETURN FALSE;
        END IF;
-- Validacion de que el campo "val_estado" no sea nulo o vaya vacio
        IF wval_estado IS NULL OR TRIM(wval_estado) = '' THEN
            RAISE NOTICE 'La casilla del valor del estado está vacía; por favor, revise...';
            RETURN FALSE;
        END IF;
-- Validacion de la existencia de la llave primaria 
        SELECT a.id_estado INTO wwid_estado FROM gedcal.tab_estado_documento AS a
        WHERE a.id_estado = wid_estado;
        IF FOUND THEN
            RAISE NOTICE 'El estado % ya existe, revise bien..',wid_estado;
            RETURN FALSE;
        END IF;
-- ACA SE VA A INSERTAR
        INSERT INTO gedcal.tab_estado_documento (id_estado, val_estado, any_descripcion)
        VALUES(wid_estado, wval_estado, wany_descripcion);
-- Ultima medida de seguridad para saber que si funciono 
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
CREATE OR REPLACE FUNCTION fun_insert_tab_roles_usuario(wid_rol gedcal.tab_roles_usuario.id_rol%TYPE,
                                                        wid_usuario gedcal.tab_roles_usuario.id_usuario%TYPE,
                                                        wusr_insert gedcal.tab_roles_usuario.usr_insert%TYPE) RETURNS BOOLEAN AS
$BODY$
-- DECLARAMOS LAS VARIABLES QUE VAMOS A UTILIZAR
    DECLARE
        wwid_rol gedcal.tab_roles.id_rol%TYPE;
        wwid_usuario gedcal.tab_usuario.id_usuario%TYPE;
        wcount INTEGER;
-- Empezamos con el desarrollo
    BEGIN
-- VALIDACIONES BÁSICAS 
-- Validacion de que los IDs no sean nulos
        IF wid_rol IS NULL OR wid_usuario IS NULL THEN
            RAISE NOTICE 'Ambos IDs (Número identificadores) son obligatorios; por favor, revise...';
            RETURN FALSE;
        END IF;
-- Validacion de la existencia del rol en la tabla referenciada
        SELECT id_rol INTO wwid_rol FROM gedcal.tab_roles WHERE id_rol = wid_rol;
        IF NOT FOUND THEN
            RAISE NOTICE 'El ID de rol % no existe. Inserte el rol primero...', wid_rol;
            RETURN FALSE;
        END IF;
-- Validacion de la existencia del usuario en la tabla referenciada
        SELECT id_usuario INTO wwid_usuario FROM gedcal.tab_usuario WHERE id_usuario = wid_usuario;
        IF NOT FOUND THEN
            RAISE NOTICE 'El ID de Usuario % no existe. Inserte el usuario primero...', wid_usuario;
            RETURN FALSE;
        END IF;
-- Validacion de no duplicidad
        SELECT COUNT(id_rol, id_usuario) INTO wcount FROM gedcal.tab_roles_usuario
        WHERE id_rol = wid_rol AND id_usuario = wid_usuario;
        IF wcount > 0 THEN
            RAISE NOTICE 'La relación entre Rol % y Usuario % ya existe. No se puede duplicar.', wid_rol, wid_usuario;
            RETURN FALSE;
        END IF;
-- ACA SE VA A INSERTAR
        INSERT INTO gedcal.tab_roles_usuario (id_rol, id_usuario, usr_insert)
        VALUES (wid_rol, wid_usuario, wusr_insert);
-- Ultima medida de seguridad para saber que si funciono
        IF NOT FOUND THEN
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
CREATE OR REPLACE FUNCTION fun_insert_tab_jefes_areas(wid_jefe gedcal.tab_jefes_areas.id_jefe%TYPE,
                                                      wid_area gedcal.tab_jefes_areas.id_area%TYPE,
                                                      wid_rol gedcal.tab_jefes_areas.id_rol%TYPE,
                                                      wusr_insert gedcal.tab_jefes_areas.usr_insert%TYPE) RETURNS BOOLEAN AS
$BODY$
-- DECLARAMOS LAS VARIABLES QUE VAMOS A UTILIZAR
    DECLARE
        wwid_jefe gedcal.tab_jefes.id_jefe%TYPE;
        wwid_area gedcal.tab_areas.id_area%TYPE;
        wcount INTEGER;
-- Empezamos con el desarrollo
    BEGIN
-- VALIDACIONES BÁSICAS
-- Validacion de que los IDs no sean nulos
        IF wid_jefe IS NULL OR wid_area IS NULL THEN
            RAISE NOTICE 'Ambos IDs (Número identificadores) son obligatorios; por favor, revise...';
            RETURN FALSE;
        END IF;
-- Validacion de la existencia del jefe en la tabla referenciada 
        SELECT id_jefe INTO wwid_jefe FROM gedcal.tab_jefes WHERE id_jefe = wid_jefe;
        IF NOT FOUND THEN
            RAISE NOTICE 'El ID de Jefe % no existe. Inserte el registro del jefe primero.', wid_jefe;
            RETURN FALSE;
        END IF;
-- Validacion de la existencia del area en la tabla referenciada
        SELECT id_area INTO wwid_area FROM gedcal.tab_areas WHERE id_area = wid_area;
        IF NOT FOUND THEN
            RAISE NOTICE 'El ID de Área % no existe. Inserte el catálogo de área primero.', wid_area;
            RETURN FALSE;
        END IF;
-- Validacion de la existencia del rol
        IF NOT EXISTS (SELECT 1 FROM gedcal.tab_roles WHERE id_rol = wid_rol) THEN
            RAISE NOTICE 'El ID de Rol % no existe.', wid_rol;
            RETURN FALSE;
        END IF;
-- Validacion de no duplicidad
        SELECT COUNT(id_jefe, id_area) INTO wcount FROM gedcal.tab_jefes_areas
        WHERE id_jefe = wid_jefe AND id_area = wid_area;
        IF wcount > 0 THEN
            RAISE NOTICE 'La relación entre Jefe % y Área % ya existe. No se puede duplicar.', wid_jefe, wid_area;
            RETURN FALSE;
        END IF;
-- ACA SE VA A INSERTAR
        INSERT INTO gedcal.tab_jefes_areas (id_jefe, id_area, id_rol, usr_insert)
        VALUES (wid_jefe, wid_area, wid_rol, wusr_insert);
-- Ultima medida de seguridad para saber que si funciono
        IF NOT FOUND THEN
            RETURN FALSE;
        ELSE
            RETURN TRUE;
        END IF;
    END;
$BODY$
LANGUAGE PLPGSQL;
------------------------------------------------------------------------------------
-- CREACION EXHAUSTIVA DEL DOCUMENTO
-- Nivel superior e inferior del documento, con todo lo que le incumbe.
-- Crea encabezado (tab_enc_documento), versión inicial (tab_det_documento)
-- y registra la acción 'CREAR' en el workflow (tab_workflow).
------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fun_insert_documento(wid_documento     gedcal.tab_enc_documento.id_documento%TYPE,
                                                wnom_titulo       gedcal.tab_enc_documento.nom_titulo%TYPE,
                                                wtipo_documento   gedcal.tab_enc_documento.tipo_documento%TYPE,
                                                wresumen          gedcal.tab_enc_documento.resumen%TYPE,
                                                wfec_publicacion  gedcal.tab_enc_documento.fec_publicacion%TYPE,
                                                wfec_revision     gedcal.tab_enc_documento.fec_revision%TYPE,
                                                wid_tercero       gedcal.tab_enc_documento.id_tercero%TYPE,
                                                wid_rol_version   gedcal.tab_roles.id_rol%TYPE,
                                                wany_desc_version gedcal.tab_det_documento.any_descripcion%TYPE,
                                                wusr_insert       gedcal.tab_enc_documento.usr_insert%TYPE,
                                                wid_area          gedcal.tab_enc_documento.id_area%TYPE DEFAULT NULL) RETURNS BOOLEAN AS
$BODY$
-- DECLARACIÓN DE VARIABLES PARA USO INTERNO
DECLARE
    wwid_documento   gedcal.tab_enc_documento.id_documento%TYPE;
    wwid_tercero     public.tab_terceros.id_tercero%TYPE;
    wwid_rol         gedcal.tab_roles.id_rol%TYPE;
    -- Valores fijos para la primera versión/estado
    wid_estado          gedcal.tab_estado_documento.id_estado%TYPE := 1; 
    wnum_version_inicial INTEGER := 1; 
    wid_version_nueva    VARCHAR;
-- Empezamos con el desarrollo
    BEGIN
-- VALIDACIONES BASICAS
-- Validacion de que el campo "id_documento" no sea nulo o vaya vacio
        IF wid_documento IS NULL OR TRIM(wid_documento) = '' THEN
            RAISE NOTICE 'La casilla del ID (Número identificador) está vacía; por favor, revise...';
            RETURN FALSE;
        END IF;
-- Validacion de la existencia de la llave primaria    
        SELECT a.id_documento INTO wwid_documento FROM gedcal.tab_enc_documento AS a
        WHERE a.id_documento = wid_documento;
        IF FOUND THEN
            RAISE NOTICE 'Ese documento % ya existe, revise bien..', wid_documento;
            RETURN FALSE;
        END IF;
-- Validacion de que el campo "nom_titulo" no sea nulo o vaya vacio
        IF wnom_titulo IS NULL OR TRIM(wnom_titulo) = '' THEN
            RAISE NOTICE 'La casilla del título está vacía; por favor, revise...';
            RETURN FALSE;
        END IF;
-- Validacion de la fecha de publicacion
        IF wfec_publicacion IS NULL THEN
            RAISE NOTICE 'La casilla de la fecha de publicacion está vacía; por favor, revise...';
            RETURN FALSE;
        END IF; 
-- Validacion de la fecha de revision (debe ser >= publicacion)
        IF wfec_revision IS NULL OR wfec_revision < wfec_publicacion THEN 
            RAISE NOTICE 'La fecha de revisión está vacía o es anterior a la de publicación; por favor, revise...';
            RETURN FALSE;
        END IF;
-- Validacion de existencia de tercero
        IF NOT EXISTS(SELECT 1 FROM public.tab_terceros WHERE id_tercero = wid_tercero) THEN
            RAISE NOTICE 'El tercero responsable % no existe.', wid_tercero;
            RETURN FALSE;
        END IF;
-- Validacion de la existencia del rol
        SELECT id_rol INTO wwid_rol FROM gedcal.tab_roles WHERE id_rol = wid_rol_version;
        IF NOT FOUND THEN
            RAISE NOTICE 'El rol % para la versión no existe.', wid_rol_version;
            RETURN FALSE;
        END IF;
-- ACA SE VA A HACER LA INSERCIÓN DEL ENCABEZADO DOCUMENTAL  
        INSERT INTO gedcal.tab_enc_documento (id_documento, nom_titulo, tipo_documento, id_estado, id_area, resumen, ind_vigencia, fec_publicacion, fec_revision, id_tercero, usr_insert)
        VALUES (wid_documento, wnom_titulo, wtipo_documento, wid_estado, wid_area, wresumen, TRUE, wfec_publicacion, wfec_revision, wid_tercero, wusr_insert);
-- Generar ID de Versión (ejemplo: ID_DOCUMENTO-1)
        wid_version_nueva := wid_documento || '-' || wnum_version_inicial;
-- ACA SE VA A HACER LA INSERCIÓN DEL DETALLE/VERSIÓN INICIAL (tab_det_documento)
        INSERT INTO gedcal.tab_det_documento (id_version, id_documento, num_version, any_descripcion, id_rol, usr_insert)
        VALUES (wid_version_nueva, wid_documento, wnum_version_inicial, wany_desc_version, wid_rol_version, wusr_insert);
-- REGISTRO EN EL FLUJO DE TRABAJO (tab_workflow): id_workflow por secuencia, id_accion del catálogo ('CREAR')
        INSERT INTO gedcal.tab_workflow (id_documento, id_version, id_accion, any_comentario, id_estado_origen, id_estado_destino, usr_insert)
        VALUES (wid_documento, wid_version_nueva, 'CREAR', 'Documento creado y version inicial ' || wid_version_nueva, wid_estado, wid_estado, wusr_insert);
-- Ultima medida de seguridad para saber que si funciono 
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
CREATE OR REPLACE FUNCTION fun_insert_tab_doc_norma(wid_documento gedcal.tab_doc_norma.id_documento%TYPE,
                                                    wid_norma gedcal.tab_doc_norma.id_norma%TYPE,
                                                    wusr_insert gedcal.tab_doc_norma.usr_insert%TYPE) RETURNS BOOLEAN AS
$BODY$
-- DECLARAMOS LAS VARIABLES QUE VAMOS A UTILIZAR
    DECLARE
        wwid_documento gedcal.tab_enc_documento.id_documento%TYPE;
        wwid_norma gedcal.tab_normas.id_norma%TYPE;
        wcount INTEGER;
-- Empezamos con el desarrollo
    BEGIN
-- VALIDACIONES BÁSICAS 
        IF wid_documento IS NULL OR wid_norma IS NULL THEN
            RAISE NOTICE 'Ambos IDs (Número identificadores) son obligatorios; por favor, revise...';
            RETURN FALSE;
        END IF;
-- Validacion de la existencia del documento
        SELECT id_documento INTO wwid_documento FROM gedcal.tab_enc_documento WHERE id_documento = wid_documento;
        IF NOT FOUND THEN
            RAISE NOTICE 'El ID de Documento % no existe. Cree el encabezado del documento primero.', wid_documento;
            RETURN FALSE;
        END IF;
-- Validacion de la existencia de la norma
        SELECT id_norma INTO wwid_norma FROM gedcal.tab_normas WHERE id_norma = wid_norma;
        IF NOT FOUND THEN
            RAISE NOTICE 'El ID de Norma % no existe en el catálogo de normas. Revise.', wid_norma;
            RETURN FALSE;
        END IF;
-- Validacion de no duplicidad
        SELECT COUNT(id_documento, id_norma) INTO wcount FROM gedcal.tab_doc_norma
        WHERE id_documento = wid_documento AND id_norma = wid_norma;
        IF wcount > 0 THEN
            RAISE NOTICE 'La asociación entre Documento % y Norma % ya existe. No se puede duplicar.', wid_documento, wid_norma;
            RETURN FALSE;
        END IF;
-- ACA SE VA A INSERTAR
        INSERT INTO gedcal.tab_doc_norma (id_documento, id_norma, usr_insert)
        VALUES (wid_documento, wid_norma, wusr_insert);
-- Ultima medida de seguridad para saber que si funciono
        IF NOT FOUND THEN
            RETURN FALSE;
        ELSE
            RETURN TRUE;
        END IF;
    END;
$BODY$
LANGUAGE PLPGSQL;
------------------------------------------------------------------------------------
-- TABLA DE ARCHIVO DOCUMENTAL
-- Nivel físico del documento (Almacenado asociado a una versión del documento).
------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fun_insert_tab_doc_archivo(wid_archivo gedcal.tab_doc_archivo.id_archivo%TYPE,
                                                      wid_version gedcal.tab_doc_archivo.id_version%TYPE,
                                                      wnom_archivo gedcal.tab_doc_archivo.nom_archivo%TYPE,
                                                      wusr_insert gedcal.tab_doc_archivo.usr_insert%TYPE,
                                                      wstorage_path gedcal.tab_doc_archivo.storage_path%TYPE DEFAULT NULL,
                                                      wtamano_bytes gedcal.tab_doc_archivo.tamano_bytes%TYPE DEFAULT NULL,
                                                      wtipo_mime gedcal.tab_doc_archivo.tipo_mime%TYPE DEFAULT NULL) RETURNS BOOLEAN AS
$BODY$
-- DECLARAMOS LAS VARIABLES QUE VAMOS A UTILIZAR
    DECLARE
        wwid_archivo gedcal.tab_doc_archivo.id_archivo%TYPE;
        wwid_version gedcal.tab_det_documento.id_version%TYPE;
-- Empezamos con el desarrollo
    BEGIN
-- VALIDACIONES BÁSICAS
-- Validacion de que el campo "id_archivo" no sea nulo o vaya vacio
        IF wid_archivo IS NULL OR TRIM(wid_archivo) = '' THEN
            RAISE NOTICE 'La casilla del ID (Número identificador) está vacía; por favor, revise...';
            RETURN FALSE;
        END IF;
-- Validacion de la existencia de la llave primaria  
        SELECT a.id_archivo INTO wwid_archivo FROM gedcal.tab_doc_archivo AS a
        WHERE a.id_archivo = wid_archivo;
        IF FOUND THEN
            RAISE NOTICE 'El ID de archivo % ya existe, revise bien.', wid_archivo;
            RETURN FALSE;
        END IF;
-- Validacion de la existencia de la version en la tabla referenciada 
        SELECT id_version INTO wwid_version FROM gedcal.tab_det_documento WHERE id_version = wid_version;
        IF NOT FOUND THEN
            RAISE NOTICE 'La Versión del Documento % a la que intenta adjuntar el archivo no existe.', wid_version;
            RETURN FALSE;
        END IF;
-- ACA SE VA A INSERTAR
        INSERT INTO gedcal.tab_doc_archivo (id_archivo, id_version, nom_archivo, usr_insert, storage_path, tamano_bytes, tipo_mime)
        VALUES (wid_archivo, wid_version, wnom_archivo, wusr_insert, wstorage_path, wtamano_bytes, wtipo_mime);
-- Ultima medida de seguridad para saber que si funciono
        IF NOT FOUND THEN
            RETURN FALSE;
        ELSE
            RETURN TRUE;
        END IF;
    END;
$BODY$
LANGUAGE PLPGSQL;
------------------------------------------------------------------------------------
-- TABLA DE PROCESOS DOCUMENTALES
-- Representa procesos auditables y documentados de la organización.
------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fun_insert_tab_procesos(wid_proceso gedcal.tab_procesos.id_proceso%TYPE,
                                                   wnom_proceso gedcal.tab_procesos.nom_proceso%TYPE,
                                                   wfec_creacion gedcal.tab_procesos.fec_creacion%TYPE,
                                                   west_proceso gedcal.tab_procesos.est_proceso%TYPE,
                                                   wid_area gedcal.tab_procesos.id_area%TYPE,
                                                   wusr_insert gedcal.tab_procesos.usr_insert%TYPE) RETURNS BOOLEAN AS
$BODY$
-- DECLARAMOS LAS VARIABLES QUE VAMOS A UTILIZAR
    DECLARE
        wwid_proceso gedcal.tab_procesos.id_proceso%TYPE;
        wwid_area    gedcal.tab_areas.id_area%TYPE;
-- Empezamos con el desarrollo
    BEGIN
-- VALIDACIONES BÁSICAS
-- Validacion de que el campo "id_proceso" no sea nulo o vaya vacio
        IF wid_proceso IS NULL OR TRIM(wid_proceso) = '' THEN
            RAISE NOTICE 'La casilla del ID del Proceso está vacía; por favor, revise...';
            RETURN FALSE;
        END IF;
-- Validacion de la existencia de la llave primaria  
        SELECT a.id_proceso INTO wwid_proceso FROM gedcal.tab_procesos AS a
        WHERE a.id_proceso = wid_proceso;
        IF FOUND THEN
            RAISE NOTICE 'El ID de Proceso % ya existe, revise bien.', wid_proceso;
            RETURN FALSE;
        END IF;
-- Validacion de que el campo "nom_proceso" no sea nulo o vaya vacio
        IF wnom_proceso IS NULL OR TRIM(wnom_proceso) = '' THEN
            RAISE NOTICE 'La casilla del nombre del Proceso está vacía; por favor, revise...';
            RETURN FALSE;
        END IF;
-- Validacion de que el campo "fec_creacion" no sea nulo o vaya vacio
        IF wfec_creacion IS NULL THEN
            RAISE NOTICE 'La casilla de la fecha de creación está vacía; por favor, revise...';
            RETURN FALSE;
        END IF;
-- Validacion de que el campo "est_proceso" no sea nulo
        IF west_proceso IS NULL THEN
            RAISE NOTICE 'La casilla del estado del Proceso está vacía; por favor, revise...';
            RETURN FALSE;
        END IF;
-- Validacion de la existencia del area en la tabla referenciada 
        SELECT id_area INTO wwid_area FROM gedcal.tab_areas WHERE id_area = wid_area;
        IF NOT FOUND THEN
            RAISE NOTICE 'El área % al que intenta asociar el proceso no existe.', wid_area;
            RETURN FALSE;
        END IF;
-- ACA SE VA A INSERTAR
        INSERT INTO gedcal.tab_procesos (id_proceso, nom_proceso, fec_creacion, est_proceso, id_area, usr_insert)
        VALUES (wid_proceso, wnom_proceso, wfec_creacion, west_proceso, wid_area, wusr_insert);
-- Ultima medida de seguridad para saber que si funciono
        IF NOT FOUND THEN
            RETURN FALSE;
        ELSE
            RETURN TRUE;
        END IF;
    END;
$BODY$
LANGUAGE PLPGSQL;
------------------------------------------------------------------------------------
-- TABLA DE AUDITORÍAS
-- Registro de auditorías ejecutadas.
------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fun_insert_tab_auditorias(wid_auditoria gedcal.tab_auditorias.id_auditoria%TYPE,
                                                     wnom_auditoria gedcal.tab_auditorias.nom_auditoria%TYPE,
                                                     wid_proceso gedcal.tab_auditorias.id_proceso%TYPE,
                                                     wtipo_auditoria gedcal.tab_auditorias.tipo_auditoria%TYPE,
                                                     wid_certificacion gedcal.tab_auditorias.id_certificacion%TYPE,
                                                     wfec_auditoria gedcal.tab_auditorias.fec_auditoria%TYPE,
                                                     wval_resultado gedcal.tab_auditorias.val_resultado%TYPE,
                                                     wusr_insert gedcal.tab_auditorias.usr_insert%TYPE) RETURNS BOOLEAN AS
$BODY$
-- DECLARAMOS LAS VARIABLES QUE VAMOS A UTILIZAR
    DECLARE
        wwid_auditoria gedcal.tab_auditorias.id_auditoria%TYPE;
        wwid_proceso gedcal.tab_procesos.id_proceso%TYPE;
        wwid_certificacion gedcal.tab_certificacion.id_certificacion%TYPE;
-- Empezamos con el desarrollo
    BEGIN
-- VALIDACIONES BÁSICAS 
-- Validacion de que el campo "id_auditoria" no sea nulo o vaya vacio
        IF wid_auditoria IS NULL OR wid_auditoria = 0 THEN
            RAISE NOTICE 'El ID de Auditoría es obligatorio. Revise.';
            RETURN FALSE;
        END IF;
-- Validacion de la existencia de la llave primaria 
        SELECT a.id_auditoria INTO wwid_auditoria FROM gedcal.tab_auditorias AS a
        WHERE a.id_auditoria = wid_auditoria;
        IF FOUND THEN
            RAISE NOTICE 'El ID de Auditoría % ya existe, revise bien..', wid_auditoria;
            RETURN FALSE;
        END IF;
-- Validacion de que el campo "id_proceso" no sea nulo o vaya vacio
        IF wid_proceso IS NULL OR TRIM(wid_proceso) = '' THEN
            RAISE NOTICE 'El proceso al que pertenece la auditoría es obligatorio. Revise.';
            RETURN FALSE;
        END IF;
-- Validacion de que el campo "fec_auditoria" no sea nulo o vaya vacio
        IF wfec_auditoria IS NULL THEN
            RAISE NOTICE 'La fecha de la auditoría es obligatoria. Revise.';
            RETURN FALSE;
        END IF;
-- Validacion de la existencia del proceso en la tabla referenciada 
        SELECT id_proceso INTO wwid_proceso FROM gedcal.tab_procesos WHERE id_proceso = wid_proceso;
        IF NOT FOUND THEN
            RAISE NOTICE 'El Proceso % asociado a la auditoría no existe.', wid_proceso;
            RETURN FALSE;
        END IF;
-- Validacion de la existencia de la certificacion en la tabla referenciada (opcional)
        IF wid_certificacion IS NOT NULL THEN
            SELECT id_certificacion INTO wwid_certificacion FROM gedcal.tab_certificacion WHERE id_certificacion = wid_certificacion;
            IF NOT FOUND THEN
                RAISE NOTICE 'La Certificación % asociada no existe en el catálogo.', wid_certificacion;
                RETURN FALSE;
            END IF;
        END IF;
-- ACA SE VA A INSERTAR
        INSERT INTO gedcal.tab_auditorias (id_auditoria, nom_auditoria, id_proceso, tipo_auditoria, id_certificacion, fec_auditoria, val_resultado, usr_insert)
        VALUES (wid_auditoria, wnom_auditoria, wid_proceso, wtipo_auditoria, wid_certificacion, wfec_auditoria, wval_resultado, wusr_insert);
-- Ultima medida de seguridad para saber que si funciono
        IF NOT FOUND THEN
            RETURN FALSE;
        ELSE
            RETURN TRUE;
        END IF;
    END;
$BODY$
LANGUAGE PLPGSQL;
------------------------------------------------------------------------------------
-- TABLA DE HALLAZGOS DE AUDITORÍA
-- Entidad conceptual del hallazgo dentro del proceso de auditoría.
------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fun_insert_tab_hallazgo(wid_hallazgo gedcal.tab_hallazgo.id_hallazgo%TYPE,
                                                   wid_auditoria gedcal.tab_hallazgo.id_auditoria%TYPE,
                                                   wany_descripcion gedcal.tab_hallazgo.any_descripcion%TYPE,
                                                   wval_severidad gedcal.tab_hallazgo.val_severidad%TYPE,
                                                   wind_estado gedcal.tab_hallazgo.ind_estado%TYPE,
                                                   wusr_insert gedcal.tab_hallazgo.usr_insert%TYPE) RETURNS BOOLEAN AS
$BODY$
-- DECLARAMOS LAS VARIABLES QUE VAMOS A UTILIZAR
    DECLARE
        wwid_hallazgo gedcal.tab_hallazgo.id_hallazgo%TYPE;
        wwid_auditoria gedcal.tab_auditorias.id_auditoria%TYPE;
-- Empezamos con el desarrollo
    BEGIN
-- VALIDACIONES BÁSICAS 
-- Validacion de que el campo "id_hallazgo" no sea nulo o vaya vacio
        IF wid_hallazgo IS NULL OR TRIM(wid_hallazgo) = '' THEN
            RAISE NOTICE 'El ID de Hallazgo es obligatorio. Revise.';
            RETURN FALSE;
        END IF;
-- Validacion de la existencia de la llave primaria 
        SELECT a.id_hallazgo INTO wwid_hallazgo FROM gedcal.tab_hallazgo AS a
        WHERE a.id_hallazgo = wid_hallazgo;
        IF FOUND THEN
            RAISE NOTICE 'El ID de Hallazgo % ya existe, revise bien..', wid_hallazgo;
            RETURN FALSE;
        END IF;
-- Validacion de que el campo "id_auditoria" no sea nulo
        IF wid_auditoria IS NULL THEN
            RAISE NOTICE 'El ID de Auditoría es obligatorio para asociar este hallazgo. Revise.';
            RETURN FALSE;
        END IF;
-- Validacion de que la descripción del hallazgo no sea nula o vacía
        IF wany_descripcion IS NULL OR TRIM(wany_descripcion) = '' THEN
            RAISE NOTICE 'La descripción del Hallazgo es obligatoria. ¿Qué encontró?';
            RETURN FALSE;
        END IF;
-- Validacion de severidad
        IF wval_severidad IS NULL OR TRIM(wval_severidad) = '' THEN
            RAISE NOTICE 'La severidad del hallazgo es obligatoria. Revise.';
            RETURN FALSE;
        END IF;
-- Validacion de la existencia de la auditoria en la tabla referenciada 
        SELECT id_auditoria INTO wwid_auditoria FROM gedcal.tab_auditorias WHERE id_auditoria = wid_auditoria;
        IF NOT FOUND THEN
            RAISE NOTICE 'La Auditoría % a la que intenta asociar el hallazgo no existe.', wid_auditoria;
            RETURN FALSE;
        END IF;
-- ACA SE VA A INSERTAR
        INSERT INTO gedcal.tab_hallazgo (id_hallazgo, id_auditoria, any_descripcion, val_severidad, ind_estado, usr_insert)
        VALUES (wid_hallazgo, wid_auditoria, wany_descripcion, wval_severidad, COALESCE(wind_estado, TRUE), wusr_insert);
-- Ultima medida de seguridad para saber que si funciono
        IF NOT FOUND THEN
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
-- adicionales asociados a documentos, versiones o hallazgos).
-- Exactamente uno de: id_documento, id_version o id_hallazgo debe indicarse.
------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fun_insert_tab_doc_anexo(wid_anexo gedcal.tab_doc_anexo.id_anexo%TYPE,
                                                    wnom_anexo gedcal.tab_doc_anexo.nom_anexo%TYPE,
                                                    wusr_insert gedcal.tab_doc_anexo.usr_insert%TYPE,
                                                    wid_documento gedcal.tab_doc_anexo.id_documento%TYPE DEFAULT NULL,
                                                    wid_version gedcal.tab_doc_anexo.id_version%TYPE DEFAULT NULL,
                                                    wid_hallazgo gedcal.tab_hallazgo.id_hallazgo%TYPE DEFAULT NULL) RETURNS BOOLEAN AS
$BODY$
-- DECLARAMOS LAS VARIABLES QUE VAMOS A UTILIZAR
    DECLARE
        wwid_anexo gedcal.tab_doc_anexo.id_anexo%TYPE;
        wwid_documento gedcal.tab_enc_documento.id_documento%TYPE;
        wwid_version gedcal.tab_det_documento.id_version%TYPE;
        wwid_hallazgo gedcal.tab_hallazgo.id_hallazgo%TYPE;
-- Empezamos con el desarrollo
    BEGIN
-- VALIDACIONES BÁSICAS 
-- Validacion de que el campo "id_anexo" no sea nulo o vaya vacio
        IF wid_anexo IS NULL OR TRIM(wid_anexo) = '' THEN
            RAISE NOTICE 'El ID de Anexo es obligatorio. Revise.';
            RETURN FALSE;
        END IF;
-- Validacion de la existencia de la llave primaria 
        SELECT a.id_anexo INTO wwid_anexo FROM gedcal.tab_doc_anexo AS a
        WHERE a.id_anexo = wid_anexo;
        IF FOUND THEN
            RAISE NOTICE 'El ID de Anexo % ya existe, revise bien.', wid_anexo;
            RETURN FALSE;
        END IF;
        IF wnom_anexo IS NULL OR TRIM(wnom_anexo) = '' THEN
            RAISE NOTICE 'El nombre del Anexo es obligatorio. Revise.';
            RETURN FALSE;
        END IF;
-- Exactamente uno de: documento, versión o hallazgo debe estar informado
        IF (CASE WHEN wid_documento IS NOT NULL AND TRIM(wid_documento) <> '' THEN 1 ELSE 0 END) +
           (CASE WHEN wid_version IS NOT NULL AND TRIM(wid_version) <> '' THEN 1 ELSE 0 END) +
           (CASE WHEN wid_hallazgo IS NOT NULL AND TRIM(wid_hallazgo) <> '' THEN 1 ELSE 0 END) <> 1 THEN
            RAISE NOTICE 'Debe indicar exactamente un padre: documento, versión o hallazgo.';
            RETURN FALSE;
        END IF;
-- Validacion de la existencia del padre indicado
        IF wid_documento IS NOT NULL AND TRIM(wid_documento) <> '' THEN
            SELECT id_documento INTO wwid_documento FROM gedcal.tab_enc_documento WHERE id_documento = wid_documento;
            IF NOT FOUND THEN
                RAISE NOTICE 'El Documento % no existe.', wid_documento;
                RETURN FALSE;
            END IF;
        END IF;
        IF wid_version IS NOT NULL AND TRIM(wid_version) <> '' THEN
            SELECT id_version INTO wwid_version FROM gedcal.tab_det_documento WHERE id_version = wid_version;
            IF NOT FOUND THEN
                RAISE NOTICE 'La versión % no existe.', wid_version;
                RETURN FALSE;
            END IF;
        END IF;
        IF wid_hallazgo IS NOT NULL AND TRIM(wid_hallazgo) <> '' THEN
            SELECT id_hallazgo INTO wwid_hallazgo FROM gedcal.tab_hallazgo WHERE id_hallazgo = wid_hallazgo;
            IF NOT FOUND THEN
                RAISE NOTICE 'El hallazgo % no existe.', wid_hallazgo;
                RETURN FALSE;
            END IF;
        END IF;
-- ACA SE VA A INSERTAR (solo uno de los tres FK; los demás NULL)
        INSERT INTO gedcal.tab_doc_anexo (id_anexo, id_documento, id_version, id_hallazgo, nom_anexo, usr_insert)
        VALUES (
            wid_anexo,
            CASE WHEN wid_documento IS NOT NULL AND TRIM(wid_documento) <> '' THEN TRIM(wid_documento) ELSE NULL END,
            CASE WHEN wid_version IS NOT NULL AND TRIM(wid_version) <> '' THEN TRIM(wid_version) ELSE NULL END,
            CASE WHEN wid_hallazgo IS NOT NULL AND TRIM(wid_hallazgo) <> '' THEN TRIM(wid_hallazgo) ELSE NULL END,
            wnom_anexo,
            wusr_insert
        );
-- Ultima medida de seguridad para saber que si funciono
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
CREATE OR REPLACE FUNCTION fun_insert_tab_accion_correctiva(wid_accion gedcal.tab_accion_correctiva.id_accion%TYPE,
                                                            wid_hallazgo gedcal.tab_accion_correctiva.id_hallazgo%TYPE,
                                                            wid_tercero public.tab_terceros.id_tercero%TYPE,
                                                            wfec_compromiso gedcal.tab_accion_correctiva.fec_compromiso%TYPE,
                                                            wfec_ejecucion gedcal.tab_accion_correctiva.fec_ejecucion%TYPE,
                                                            wval_estado gedcal.tab_accion_correctiva.val_estado%TYPE,
                                                            wusr_insert gedcal.tab_accion_correctiva.usr_insert%TYPE,
                                                            wany_descripcion gedcal.tab_accion_correctiva.any_descripcion%TYPE DEFAULT NULL) RETURNS BOOLEAN AS
$BODY$
-- DECLARAMOS LAS VARIABLES QUE VAMOS A UTILIZAR
    DECLARE
        wwid_accion gedcal.tab_accion_correctiva.id_accion%TYPE;
        wwid_hallazgo gedcal.tab_hallazgo.id_hallazgo%TYPE;
        wwid_tercero public.tab_terceros.id_tercero%TYPE;
-- Empezamos con el desarrollo
    BEGIN
-- VALIDACIONES BÁSICAS 
-- Validacion de que el campo "id_accion" no sea nulo o vaya vacio    
        IF wid_accion IS NULL OR TRIM(wid_accion) = '' THEN
            RAISE NOTICE 'El ID de Acción Correctiva es obligatorio. Revise.';
            RETURN FALSE;
        END IF;
-- Validacion de la existencia de la llave primaria 
        SELECT a.id_accion INTO wwid_accion FROM gedcal.tab_accion_correctiva AS a
        WHERE a.id_accion = wid_accion;
        IF FOUND THEN
            RAISE NOTICE 'El ID de Acción % ya existe, revise bien.', wid_accion;
            RETURN FALSE;
        END IF;
        IF wid_hallazgo IS NULL THEN
            RAISE NOTICE 'El ID de Hallazgo que dispara esta acción es obligatorio. Revise.';
            RETURN FALSE;
        END IF;
        IF wfec_ejecucion IS NOT NULL AND wfec_ejecucion < wfec_compromiso THEN
            RAISE NOTICE 'La fecha de ejecución no puede ser anterior a la de compromiso. Revise.';
            RETURN FALSE;
        END IF;
-- Validacion de la existencia del hallazgo en la tabla referenciada 
        SELECT id_hallazgo INTO wwid_hallazgo FROM gedcal.tab_hallazgo WHERE id_hallazgo = wid_hallazgo;
        IF NOT FOUND THEN
            RAISE NOTICE 'El Hallazgo % al que intenta asociar la acción no existe.', wid_hallazgo;
            RETURN FALSE;
        END IF;
-- Validacion de la existencia del tercero en la tabla referenciada 
        SELECT id_tercero INTO wwid_tercero FROM public.tab_terceros WHERE id_tercero = wid_tercero;
        IF NOT FOUND THEN
            RAISE NOTICE 'El tercero % al que intenta asociar la acción no existe.', wid_tercero;
            RETURN FALSE;
        END IF;
-- ACA SE VA A INSERTAR
        INSERT INTO gedcal.tab_accion_correctiva (id_accion, id_hallazgo, any_descripcion, id_tercero, fec_compromiso, fec_ejecucion, val_estado, usr_insert)
        VALUES (wid_accion, wid_hallazgo, wany_descripcion, wid_tercero, wfec_compromiso, wfec_ejecucion, wval_estado, wusr_insert);
-- Ultima medida de seguridad para saber que si funciono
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
CREATE OR REPLACE FUNCTION fun_insert_tab_workflow(wid_documento gedcal.tab_workflow.id_documento%TYPE,
                                                   wid_version gedcal.tab_workflow.id_version%TYPE,
                                                   wid_accion gedcal.tab_workflow.id_accion%TYPE,
                                                   wid_estado_origen gedcal.tab_workflow.id_estado_origen%TYPE,
                                                   wid_estado_destino gedcal.tab_workflow.id_estado_destino%TYPE,
                                                   wusr_insert gedcal.tab_workflow.usr_insert%TYPE,
                                                   wany_comentario gedcal.tab_workflow.any_comentario%TYPE DEFAULT NULL) RETURNS BOOLEAN AS
$BODY$
-- DECLARAMOS LAS VARIABLES QUE VAMOS A UTILIZAR
    DECLARE
        wwid_documento gedcal.tab_enc_documento.id_documento%TYPE;
        wwid_version gedcal.tab_det_documento.id_version%TYPE;
        wwid_estado_origen gedcal.tab_estado_documento.id_estado%TYPE;
        wwid_estado_destino gedcal.tab_estado_documento.id_estado%TYPE;
-- Empezamos con el desarrollo
    BEGIN
        IF wid_documento IS NULL OR TRIM(wid_documento) = '' OR wid_version IS NULL OR TRIM(wid_version) = '' THEN
            RAISE NOTICE 'Se necesita el ID del Documento y de la Versión. Revise.';
            RETURN FALSE;
        END IF;
        IF wid_accion IS NULL OR TRIM(wid_accion) = '' THEN
            RAISE NOTICE 'La Acción (id_accion) es obligatoria; debe ser un código del catálogo tab_accion_workflow. Revise.';
            RETURN FALSE;
        END IF;
        IF wid_estado_origen IS NULL OR wid_estado_destino IS NULL THEN
            RAISE NOTICE 'Estado origen y destino son obligatorios. Revise.';
            RETURN FALSE;
        END IF;
        SELECT id_documento INTO wwid_documento FROM gedcal.tab_enc_documento WHERE id_documento = wid_documento;
        IF NOT FOUND THEN
            RAISE NOTICE 'El Documento % no existe.', wid_documento;
            RETURN FALSE;
        END IF;
        SELECT id_version INTO wwid_version FROM gedcal.tab_det_documento WHERE id_version = wid_version;
        IF NOT FOUND THEN
            RAISE NOTICE 'La Versión % no existe.', wid_version;
            RETURN FALSE;
        END IF;
-- Validacion de la existencia del estado origen en la tabla referenciada
        SELECT id_estado INTO wwid_estado_origen FROM gedcal.tab_estado_documento WHERE id_estado = wid_estado_origen;
        IF NOT FOUND THEN
            RAISE NOTICE 'El Estado origen % no existe en el catálogo.', wid_estado_origen;
            RETURN FALSE;
        END IF;
-- Validacion de la existencia del estado destino en la tabla referenciada
        SELECT id_estado INTO wwid_estado_destino FROM gedcal.tab_estado_documento WHERE id_estado = wid_estado_destino;
        IF NOT FOUND THEN
            RAISE NOTICE 'El Estado destino % no existe en el catálogo.', wid_estado_destino;
            RETURN FALSE;
        END IF;
-- id_workflow se genera por secuencia (DEFAULT)
        INSERT INTO gedcal.tab_workflow (id_documento, id_version, id_accion, any_comentario, id_estado_origen, id_estado_destino, usr_insert)
        VALUES (wid_documento, wid_version, TRIM(wid_accion), wany_comentario, wid_estado_origen, wid_estado_destino, wusr_insert);
-- Ultima medida de seguridad para saber que si funciono
        IF NOT FOUND THEN
            RETURN FALSE;
        ELSE
            RETURN TRUE;
        END IF;
    END;
$BODY$
LANGUAGE PLPGSQL;