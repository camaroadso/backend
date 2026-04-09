-- --------------------------------------------------------
-- script_gr_docume_V4
-- Script DDL para la creación de la estructura del modulo
-- de gestion documental y calidad. 
-- Autores: Celso Andres Martinez & Jonathan David Marquez
-- --------------------------------------------------------

------------------------------------------------------------------------------------
-- ELIMINACION DE LAS TABLAS 
-- La eliminación se realiza en orden inverso a la creación para respetar 
-- las dependencias entre tablas (primero las tablas que tienen FK hacia otras, 
-- luego las tablas referenciadas).
------------------------------------------------------------------------------------
DROP TABLE IF EXISTS gedcal.tab_workflow;
DROP SEQUENCE IF EXISTS gedcal.seq_workflow; -- Eliminar secuencia antes de eliminar la tabla que la utiliza (En este caso la tabla de workflow)
DROP TABLE IF EXISTS gedcal.tab_accion_workflow;
DROP TABLE IF EXISTS gedcal.tab_accion_correctiva;
DROP TABLE IF EXISTS gedcal.tab_doc_anexo;
DROP TABLE IF EXISTS gedcal.tab_hallazgo;
DROP TABLE IF EXISTS gedcal.tab_auditorias;
DROP TABLE IF EXISTS gedcal.tab_procesos;
DROP TABLE IF EXISTS gedcal.tab_doc_archivo;
DROP TABLE IF EXISTS gedcal.tab_doc_norma;
DROP TABLE IF EXISTS gedcal.tab_det_documento;
DROP TABLE IF EXISTS gedcal.tab_enc_documento;
DROP TABLE IF EXISTS gedcal.tab_jefes_areas; 
DROP TABLE IF EXISTS gedcal.tab_roles_usuario;
DROP TABLE IF EXISTS gedcal.tab_estado_documento;
DROP TABLE IF EXISTS gedcal.tab_certificacion;
DROP TABLE IF EXISTS gedcal.tab_normas;
DROP TABLE IF EXISTS gedcal.tab_riesgos;
DROP TABLE IF EXISTS gedcal.tab_areas;
DROP TABLE IF EXISTS gedcal.tab_jefes;
DROP TABLE IF EXISTS gedcal.tab_usuario;
DROP TABLE IF EXISTS gedcal.tab_roles;
------------------------------------------------------------------------------------
-- TABLA DE ROLES
-- Catálogo de roles funcionales del sistema.
-- Controlan permisos lógicos dentro del ERP (ADMIN, AUDITOR, EDITOR, etc.)
------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gedcal.tab_roles 
(
  id_rol               DECIMAL(2,0) 				NOT NULL CHECK (id_rol >= 1 AND id_rol <= 99), -- Identificador del rol
  nom_rol              VARCHAR      				NOT NULL CHECK (char_length(trim(nom_rol)) > 0), -- Nombre del rol
  any_descripcion      VARCHAR(255), -- Descripción opcional del rol
  usr_insert           VARCHAR(60)              NOT NULL DEFAULT SESSION_USER, -- insercion de usarios 
  fec_insert           TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(), -- fecha de insercion 
  usr_update           VARCHAR(60), -- usuario quien actualiza 
  fec_update           TIMESTAMP WITH TIME ZONE,-- fecha de actualización 
  PRIMARY KEY(id_rol)
);
--Inserción de roles por defecto del sistema (para mayor control y estandarización de permisos)
INSERT INTO gedcal.tab_roles VALUES(1,'ADMIN');			
INSERT INTO gedcal.tab_roles VALUES(2,'AUDITOR');			
INSERT INTO gedcal.tab_roles VALUES(3,'EDITOR');			
INSERT INTO gedcal.tab_roles VALUES(4,'RECEPTOR');			
INSERT INTO gedcal.tab_roles VALUES(5,'REVISOR');
INSERT INTO gedcal.tab_roles VALUES(6,'ARCHIVISTA');
INSERT INTO gedcal.tab_roles VALUES(7,'EMISOR');
------------------------------------------------------------------------------------
-- TABLA DE USUARIO
-- Registra los usuarios internos del sistema (personas naturales).
-- Mantiene datos personales, ubicación, estado y ciudad asociada.
------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gedcal.tab_usuario 
(
  id_usuario           DECIMAL(10,0)            NOT NULL CHECK(id_usuario >=10000000 AND id_usuario<=9999999999), -- numero identificar de usuario validado por rango
  nom_usuario          VARCHAR                  NOT NULL CHECK(char_length(trim(nom_usuario)) > 0),  -- Nombre identificar de usuario
  ape_usuario          VARCHAR                  NOT NULL CHECK(char_length(trim(ape_usuario)) > 0),  -- Apellido identificar de usuario
  com_usuario          VARCHAR                  NOT NULL, -- Nombre completo del usuario
  datos_residencia     public.DATOS_UBICACION, -- TYPE compuesto con dirección
  id_ciudad	           VARCHAR	                NOT NULL CHECK(LENGTH(id_ciudad) = 5), -- FK ciudad con longitud fija
  val_latitud          DECIMAL(12,10)         	NOT NULL CHECK(val_latitud >= -4 AND val_latitud <= 80), -- Valor de latitud (coordenadas)
  val_longitud         DECIMAL(12,10)           NOT NULL CHECK(val_longitud >= -80 AND val_longitud <= -50), -- Valor de longitud (coordenadas)
  ind_estado		       BOOLEAN		              NOT NULL CHECK(ind_estado IN (TRUE,FALSE)), -- TRUE: Activo / FALSE: Inactivo
  usr_insert           VARCHAR(60)              NOT NULL DEFAULT SESSION_USER, -- insercion de usarios 
  fec_insert           TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(), -- fecha de insercion 
  usr_update           VARCHAR(60), -- usuario quien actualiza 
  fec_update           TIMESTAMP WITH TIME ZONE,-- fecha de actualización 
  PRIMARY KEY (id_usuario),
  FOREIGN KEY (id_ciudad) REFERENCES public.tab_ciudades(id_ciudad)
);
------------------------------------------------------------------------------------
-- TABLA DE JEFES
-- Catálogo de jefes responsables por área.
------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gedcal.tab_jefes 
(
  id_jefe              DECIMAL(10,0)            NOT NULL CHECK(id_jefe >=10000000 AND id_jefe<=9999999999), -- identificador de jefes  
  nom_jefe             VARCHAR                  NOT NULL CHECK(char_length(trim(nom_jefe)) > 0), -- nombre del jefe 
  ape_jefe             VARCHAR                  NOT NULL CHECK(char_length(trim(ape_jefe)) > 0), -- apellido del jefe 
  com_jefe             VARCHAR                  NOT NULL, -- Nombre completo del jefe
  id_ciudad	           VARCHAR	                NOT NULL CHECK(LENGTH(id_ciudad) = 5), -- FK ciudad con longitud fija			
  otros_jefes		       public.DATOS_UBICACION,  -- Dirección / contacto -- otros jefes 
  val_latitud          DECIMAL(12,10)           NOT NULL CHECK(val_latitud >= -4 AND val_latitud <= 80), -- valor de latitud 
  val_longitud         DECIMAL(12,10)           NOT NULL CHECK(val_longitud >= -80 AND val_longitud <= -50), -- valor de longitud
  usr_insert           VARCHAR(60)              NOT NULL DEFAULT SESSION_USER, -- insercion de usarios 
  fec_insert           TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(), -- fecha de insercion 
  usr_update           VARCHAR(60), -- usuario quien actualiza 
  fec_update           TIMESTAMP WITH TIME ZONE,-- fecha de actualización 
  PRIMARY KEY (id_jefe),
  FOREIGN KEY (id_ciudad) REFERENCES public.tab_ciudades(id_ciudad)
);
------------------------------------------------------------------------------------
-- TABLA DE ÁREAS
-- Representa áreas organizacionales (Compras, Tesorería, Calidad, etc...)
------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gedcal.tab_areas 
(
  id_area              DECIMAL(2,0)             NOT NULL CHECK (id_area >= 1 AND id_area <= 99), -- Código del área -- identificador de areas 
  nom_area             VARCHAR                  NOT NULL CHECK (char_length(trim(nom_area)) > 0), -- Nombre corto -- nombre de area 
  usr_insert           VARCHAR(60)              NOT NULL DEFAULT SESSION_USER, -- insercion de usarios 
  fec_insert           TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(), -- fecha de insercion 
  usr_update           VARCHAR(60), -- usuario quien actualiza 
  fec_update           TIMESTAMP WITH TIME ZONE,-- fecha de actualización            TIMESTAMP WITH TIME ZONE, -- fecha de actualización
  PRIMARY KEY (id_area)
);
-- Índice para búsqueda rápida (por nombre de área, que es un campo común de consulta)
CREATE INDEX idx_nom_area ON gedcal.tab_areas(nom_area);
-- Inserción de áreas base (para estandarizar la gestión documental por áreas funcionales dentro de la organización)
INSERT INTO gedcal.tab_areas VALUES(1,'FACCAR'); -- Facturación y Cartera
INSERT INTO gedcal.tab_areas VALUES(2,'COMPRO'); -- Compras y Proveedores
INSERT INTO gedcal.tab_areas VALUES(3,'TESCXP'); -- Tesorería y Cuentas por Pagar
INSERT INTO gedcal.tab_areas VALUES(4,'MARCOM'); -- Marketing y Comercial
INSERT INTO gedcal.tab_areas VALUES(5,'CONPRE'); -- Contabilidad y Presupuesto
INSERT INTO gedcal.tab_areas VALUES(6,'GEHNOM'); -- Gestión Humana y Nómina
INSERT INTO gedcal.tab_areas VALUES(7,'GEDCAL'); -- Gestión Documental y Calidad
INSERT INTO gedcal.tab_areas VALUES(8,'SESATR'); -- Seguridad y Salud en el Trabajo
INSERT INTO gedcal.tab_areas VALUES(9,'SECURE'); -- Seguridad
------------------------------------------------------------------------------------
-- TABLA DE RIESGOS
-- Catálogo general de riesgos (operacionales, legales, ambientales, etc.)
------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gedcal.tab_riesgos 
(
  id_riesgo            VARCHAR                  NOT NULL CHECK (char_length(trim(id_riesgo)) > 0), -- identificador de riesgos 
  nom_riesgo           VARCHAR                  NOT NULL CHECK (char_length(trim(nom_riesgo)) > 0), -- nombres de los riesgos 
  any_descripcion      VARCHAR(255), -- descripcion de los riesgos 
  usr_insert           VARCHAR(60)              NOT NULL DEFAULT SESSION_USER, -- insercion de usarios 
  fec_insert           TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(), -- fecha de insercion 
  usr_update           VARCHAR(60), -- usuario quien actualiza 
  fec_update           TIMESTAMP WITH TIME ZONE,-- fecha de actualización 
  PRIMARY KEY(id_riesgo)
);
------------------------------------------------------------------------------------
-- TABLA DE NORMAS DE CALIDAD
-- Catálogo de normas aplicables (ISO, NTC, etc.)
------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gedcal.tab_normas 
(
  id_norma             VARCHAR                  NOT NULL CHECK (char_length(trim(id_norma)) > 0), -- identificador de normal 
  nom_norma            VARCHAR                  NOT NULL CHECK (char_length(trim(nom_norma)) > 0), -- nombre de normal 
  any_descripcion      VARCHAR(255), -- descripcion de la norma 
  usr_insert           VARCHAR(60)              NOT NULL DEFAULT SESSION_USER, -- insercion de usuario 
  fec_insert           TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(), -- fecha de insercion 
  usr_update           VARCHAR(60), -- usuario quien actualiza 
  fec_update           TIMESTAMP WITH TIME ZONE, -- fecha de actualización 
  PRIMARY KEY(id_norma)
);
------------------------------------------------------------------------------------
-- TABLA DE CERTIFICACIONES
-- Registra certificaciones obtenidas (ISO 9001, ISO 27001, etc.)
------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gedcal.tab_certificacion 
(
  id_certificacion     DECIMAL(6)               NOT NULL CHECK(id_certificacion >=1 AND id_certificacion<=999999), -- identificador de certificacion 
  nom_certificacion    VARCHAR                  NOT NULL CHECK(char_length(trim(nom_certificacion)) > 0), -- nombre de las certificaciones 
  id_norma             VARCHAR                  NOT NULL CHECK(char_length(trim(id_norma)) > 0), -- FK hacia norma -- identificador de las normas 
  fec_emision          DATE                     NOT NULL, -- fecha de emision 
  fec_vencimiento      DATE                     NOT NULL CHECK(fec_vencimiento >= fec_emision), -- fecha de vencimiento 
  usr_insert           VARCHAR(60)              NOT NULL DEFAULT SESSION_USER, -- insercion ususario 
  fec_insert           TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(), -- fecha de insercion 
  usr_update           VARCHAR(60), -- usuario quien actualiza  
  fec_update           TIMESTAMP WITH TIME ZONE, -- fecha de actualización 
  PRIMARY KEY(id_certificacion),
  FOREIGN KEY (id_norma) REFERENCES gedcal.tab_normas(id_norma)
);
-- Índice para búsqueda rápida (por nombre de certificación, que es un campo común de consulta)
CREATE INDEX idx_nom_certificacion ON gedcal.tab_certificacion(nom_certificacion);
------------------------------------------------------------------------------------
-- TABLA DE ESTADOS DOCUMENTALES
-- Catálogo de estados en el ciclo de vida de los documentos.
------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gedcal.tab_estado_documento 
(
  id_estado            DECIMAL(2,0)             NOT NULL CHECK (id_estado >= 1 AND id_estado <= 99), -- identificador de estado 
  val_estado           VARCHAR                  NOT NULL CHECK (char_length(trim(val_estado)) > 0), -- Estado VARCHAR(255)ual -- valor del estado 
  any_descripcion      VARCHAR(255), -- descripcion  del estado 
  usr_insert           VARCHAR(60)              NOT NULL DEFAULT SESSION_USER, -- insercion de usarios 
  fec_insert           TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(), -- fecha de insercion 
  usr_update           VARCHAR(60), -- usuario quien actualiza 
  fec_update           TIMESTAMP WITH TIME ZONE,-- fecha de actualización 
  PRIMARY KEY(id_estado)
);
-- Estados base del ciclo de vida documental (para estandarizar el flujo de vida de los documentos dentro del sistema)
INSERT INTO gedcal.tab_estado_documento VALUES (1,'BORRADOR');
INSERT INTO gedcal.tab_estado_documento VALUES (2,'REVISION');
INSERT INTO gedcal.tab_estado_documento VALUES (3,'APROBADO');
INSERT INTO gedcal.tab_estado_documento VALUES (4,'OBSOLETO');
INSERT INTO gedcal.tab_estado_documento VALUES (5,'ARCHIVADO');
------------------------------------------------------------------------------------
-- TABLA DE ACCIONES DE WORKFLOW (catálogo)
-- Acciones posibles en el flujo de vida del documento.
------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gedcal.tab_accion_workflow
(
  id_accion            VARCHAR(50)             NOT NULL CHECK (char_length(trim(id_accion)) > 0),
  nom_accion           VARCHAR(100)            NOT NULL CHECK (char_length(trim(nom_accion)) > 0),
  any_descripcion      VARCHAR(255),
  usr_insert           VARCHAR(60)              NOT NULL DEFAULT SESSION_USER, -- insercion de usarios 
  fec_insert           TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(), -- fecha de insercion 
  usr_update           VARCHAR(60), -- usuario quien actualiza 
  fec_update           TIMESTAMP WITH TIME ZONE,-- fecha de actualización 
  PRIMARY KEY (id_accion)
);
-- Acciones base del flujo de vida documental (para estandarizar las acciones disponibles en el sistema y facilitar la gestión de permisos y roles asociados a cada acción)
INSERT INTO gedcal.tab_accion_workflow (id_accion, nom_accion) VALUES ('CREAR', 'Crear documento');
INSERT INTO gedcal.tab_accion_workflow (id_accion, nom_accion) VALUES ('ENVIAR_REVISION', 'Enviar a revisión');
INSERT INTO gedcal.tab_accion_workflow (id_accion, nom_accion) VALUES ('APROBAR', 'Aprobar');
INSERT INTO gedcal.tab_accion_workflow (id_accion, nom_accion) VALUES ('RECHAZAR', 'Rechazar');
INSERT INTO gedcal.tab_accion_workflow (id_accion, nom_accion) VALUES ('ARCHIVAR', 'Archivar');
INSERT INTO gedcal.tab_accion_workflow (id_accion, nom_accion) VALUES ('OBSOLETAR', 'Marcar obsoleto');
------------------------------------------------------------------------------------
-- TABLA DE ROLES POR USUARIO
-- Relación 1:N entre usuarios y roles.
-- Permite que un rol tenga múltiples usuarios.
------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gedcal.tab_roles_usuario 
(
  id_rol               DECIMAL(2,0) 		        NOT NULL CHECK (id_rol >= 1 AND id_rol <= 99), -- FK a roles-- identificador de roles 
  id_usuario           DECIMAL(10,0)            NOT NULL CHECK(id_usuario >=10000000 AND id_usuario<=9999999999), -- FK usuario-- identificador de usuario 
  fir_user             VARCHAR, -- Firma / token / referencia interna -- firma del usuario 
  usr_insert           VARCHAR(60)              NOT NULL DEFAULT SESSION_USER, -- insercion de usarios 
  fec_insert           TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(), -- fecha de insercion 
  usr_update           VARCHAR(60), -- usuario quien actualiza 
  fec_update           TIMESTAMP WITH TIME ZONE,-- fecha de actualización 
  PRIMARY KEY (id_rol, id_usuario), -- PK compuesta
  FOREIGN KEY (id_rol)     REFERENCES  gedcal.tab_roles(id_rol),
  FOREIGN KEY (id_usuario) REFERENCES  gedcal.tab_usuario(id_usuario)
);
------------------------------------------------------------------------------------
-- TABLA DE JEFES POR AREAS	
-- Relación N:1 entre jefes y areas.
-- Permite que un area tenga múltiples jefes.
------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gedcal.tab_jefes_areas
(
	id_jefe		     	 DECIMAL(10,0)            NOT NULL CHECK(id_jefe >=10000000 AND id_jefe<=9999999999), -- identificador de jefes 
	id_area 		     DECIMAL(2,0)             NOT NULL, -- identificador de areas 
	id_rol			     DECIMAL(2,0)             NOT NULL, -- identificador de roles 
  usr_insert           VARCHAR(60)              NOT NULL DEFAULT SESSION_USER, -- insercion de usarios 
  fec_insert           TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(), -- fecha de insercion 
  usr_update           VARCHAR(60), -- usuario quien actualiza 
  fec_update           TIMESTAMP WITH TIME ZONE,-- fecha de actualización 
	PRIMARY KEY (id_jefe,id_area),
	FOREIGN KEY (id_jefe)		REFERENCES gedcal.tab_jefes(id_jefe),
	FOREIGN KEY (id_area)		REFERENCES gedcal.tab_areas(id_area),
	FOREIGN KEY (id_rol)		REFERENCES gedcal.tab_roles(id_rol)
);
------------------------------------------------------------------------------------
-- TABLA DE ENCABEZADO DOCUMENTAL
-- Nivel superior del documento (la entidad conceptual del documento).
------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gedcal.tab_enc_documento 
(
  id_documento         VARCHAR                  NOT NULL CHECK (char_length(trim(id_documento)) > 0), -- Identificador único del documento
  nom_titulo           VARCHAR                  NOT NULL, -- nombre del titulo 
  tipo_documento       VARCHAR(100)             NOT NULL CHECK (char_length(trim(tipo_documento)) > 0), -- tipos de documentos 
  id_estado			       DECIMAL(2,0)             NOT NULL, -- identificador del estado 
  id_area              DECIMAL(2,0), -- área responsable del documento (opcional)
  resumen              VARCHAR(255),
  ind_vigencia		     BOOLEAN                  NOT NULL CHECK (ind_vigencia IN (TRUE,FALSE)), -- TRUE=vigente, FALSE=no vigente -- indicador de vigencia 
  fec_publicacion      DATE                     NOT NULL, -- fecha de publicacion 
  fec_revision         DATE                     NOT NULL CHECK (fec_revision >= fec_publicacion), -- fecha de revision 
  id_tercero		       DECIMAL(10,0)	          NOT NULL CHECK(id_tercero >=10000000 AND id_tercero<=9999999999),           
  usr_insert           VARCHAR(60)              NOT NULL DEFAULT SESSION_USER, -- insercion de usarios 
  fec_insert           TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(), -- fecha de insercion 
  usr_update           VARCHAR(60), -- usuario quien actualiza 
  fec_update           TIMESTAMP WITH TIME ZONE,-- fecha de actualización 
  PRIMARY KEY (id_documento),
  FOREIGN KEY (id_estado)   REFERENCES gedcal.tab_estado_documento(id_estado),
  FOREIGN KEY (id_area)     REFERENCES gedcal.tab_areas(id_area),
  FOREIGN KEY (id_tercero)  REFERENCES public.tab_terceros(id_tercero)
);
--- Índices para optimizar consultas frecuentes (por estado, área y fecha de publicación, que son campos comunes de filtro en la gestión documental)
CREATE INDEX idx_enc_documento_estado ON gedcal.tab_enc_documento(id_estado);
CREATE INDEX idx_enc_documento_area ON gedcal.tab_enc_documento(id_area);
CREATE INDEX idx_enc_documento_fec ON gedcal.tab_enc_documento(fec_publicacion);
------------------------------------------------------------------------------------
-- TABLA DE DETALLE DOCUMENTAL
-- Nivel secundario del documento (la unidad versionable del documento)
------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gedcal.tab_det_documento 
(
  id_version           VARCHAR                  NOT NULL CHECK (char_length(trim(id_version)) > 0), -- ID único versión -- identificador de vercion 
  id_documento         VARCHAR                  NOT NULL CHECK (char_length(trim(id_documento)) > 0),  -- FK encabezado -- identificador de documentos 
  num_version          INTEGER                  NOT NULL CHECK (num_version >= 1), -- Número versión 
  any_descripcion      VARCHAR(255),
  id_rol               DECIMAL(2,0) 			      NOT NULL CHECK (id_rol >= 1 AND id_rol <= 99), -- Rol encargado de esta versión -- identificador del roles 
  fec_version          TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(), -- fecha de la version 
  usr_insert           VARCHAR(60)              NOT NULL DEFAULT SESSION_USER, -- insercion de usarios 
  fec_insert           TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(), -- fecha de insercion 
  usr_update           VARCHAR(60), -- usuario quien actualiza 
  fec_update           TIMESTAMP WITH TIME ZONE,-- fecha de actualización  
  PRIMARY KEY (id_version),
  FOREIGN KEY (id_documento) REFERENCES gedcal.tab_enc_documento(id_documento),
  FOREIGN KEY (id_rol)       REFERENCES gedcal.tab_roles(id_rol)
);
------------------------------------------------------------------------------------
-- TABLA DE RELACIÓN DOCUMENTO–NORMA
-- Entidad asociativa de cumplimiento normativo (vincula documentos 
-- con normas aplicables)
------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gedcal.tab_doc_norma
(
  id_documento         VARCHAR                  NOT NULL CHECK (char_length(trim(id_documento)) > 0),   -- fk documento
  id_norma             VARCHAR                  NOT NULL CHECK (char_length(trim(id_norma)) > 0),   -- fk norma
  usr_insert           VARCHAR(60)              NOT NULL DEFAULT SESSION_USER, -- insercion de usarios 
  fec_insert           TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(), -- fecha de insercion 
  usr_update           VARCHAR(60), -- usuario quien actualiza 
  fec_update           TIMESTAMP WITH TIME ZONE,-- fecha de actualización  
  PRIMARY KEY (id_documento, id_norma),
  FOREIGN KEY (id_documento) REFERENCES gedcal.tab_enc_documento(id_documento),
  FOREIGN KEY (id_norma)     REFERENCES gedcal.tab_normas(id_norma)
);
------------------------------------------------------------------------------------
-- TABLA DE ARCHIVO DOCUMENTAL
-- Nivel físico del documento (Almacenado asociado a una versión del documento).
------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gedcal.tab_doc_archivo
(
  id_archivo           VARCHAR                  NOT NULL CHECK (char_length(trim(id_archivo)) > 0),   -- id archivo
  id_version           VARCHAR                  NOT NULL CHECK (char_length(trim(id_version)) > 0),   -- fk version
  nom_archivo          VARCHAR                  NOT NULL CHECK (char_length(trim(nom_archivo)) > 0),   -- nombre archivo
  storage_path         VARCHAR,   -- ruta de almacenamiento (blob o filesystem)
  tamano_bytes         BIGINT,   -- tamaño en bytes (opcional, para control)
  tipo_mime            VARCHAR(100),   -- tipo MIME (ej. application/pdf)
  hash_integridad      VARCHAR(64),   -- hash (ej. SHA-256) para verificación de integridad
  usr_insert           VARCHAR(60)              NOT NULL DEFAULT SESSION_USER, -- insercion de usarios 
  fec_insert           TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(), -- fecha de insercion 
  usr_update           VARCHAR(60), -- usuario quien actualiza 
  fec_update           TIMESTAMP WITH TIME ZONE,-- fecha de actualización  
  PRIMARY KEY (id_archivo),
  FOREIGN KEY (id_version) REFERENCES gedcal.tab_det_documento(id_version)
);
------------------------------------------------------------------------------------
-- TABLA DE PROCESOS DOCUMENTALES
-- Representa procesos auditables y documentados de la organización.
------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gedcal.tab_procesos 
(
  id_proceso           VARCHAR                  NOT NULL CHECK(char_length(trim(id_proceso)) > 0), -- identificador de procesos 
  nom_proceso          VARCHAR(255)             NOT NULL CHECK(char_length(trim(nom_proceso)) > 0), -- nombre del proceso
  objetivo             VARCHAR(255),
  fec_creacion         DATE                     NOT NULL, -- fecha de creacion 
  est_proceso          BOOLEAN		              NOT NULL CHECK(est_proceso IN (TRUE,FALSE)),  -- TRUE = activo -- estado del proceso 
  id_area              DECIMAL(2,0)             NOT NULL CHECK(id_area >= 1 AND id_area <= 99), -- FK área -- identificador de areas 
  usr_insert           VARCHAR(60)              NOT NULL DEFAULT SESSION_USER, -- insercion de usarios 
  fec_insert           TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(), -- fecha de insercion 
  usr_update           VARCHAR(60), -- usuario quien actualiza 
  fec_update           TIMESTAMP WITH TIME ZONE,-- fecha de actualización 
  PRIMARY KEY (id_proceso),
  FOREIGN KEY (id_area) REFERENCES gedcal.tab_areas(id_area)
);
------------------------------------------------------------------------------------
-- TABLA DE AUDITORÍAS
-- Registro de auditorías ejecutadas.
------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gedcal.tab_auditorias
(
  id_auditoria         DECIMAL(6)               NOT NULL CHECK(id_auditoria >=1 AND id_auditoria <=999999), -- identificador de auditoria 
  nom_auditoria        VARCHAR                  NOT NULL CHECK(char_length(trim(nom_auditoria)) > 0), -- nombre de la auditoria 
  id_proceso           VARCHAR                  NOT NULL CHECK(char_length(trim(id_proceso)) > 0),    -- FK proceso -- identificador de procesos 
  tipo_auditoria       VARCHAR(100)             NOT NULL CHECK(tipo_auditoria IN ('INTERNA','EXTERNA DEL CLIENTE','CERTIFICADORA')), -- tipo de auditoria 
  id_certificacion     DECIMAL(6,0), 
  fec_auditoria        DATE                     NOT NULL, -- fecha de auditoria 
  val_resultado        BOOLEAN                  NOT NULL CHECK(val_resultado IN (TRUE,FALSE)),    -- TRUE = aprobado -- valor del resultado 
  usr_insert           VARCHAR(60)              NOT NULL DEFAULT SESSION_USER, -- insercion de usarios 
  fec_insert           TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(), -- fecha de insercion 
  usr_update           VARCHAR(60), -- usuario quien actualiza 
  fec_update           TIMESTAMP WITH TIME ZONE,-- fecha de actualización 
  PRIMARY KEY(id_auditoria),
  FOREIGN KEY (id_proceso) REFERENCES gedcal.tab_procesos(id_proceso),
  FOREIGN KEY (id_certificacion) REFERENCES gedcal.tab_certificacion(id_certificacion)
);
------------------------------------------------------------------------------------
-- TABLA DE HALLAZGOS DE AUDITORÍA
-- Entidad conceptual del hallazgo dentro del proceso de auditoría.
------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gedcal.tab_hallazgo 
(
  id_hallazgo          CHAR(6)                  NOT NULL CHECK(char_length(trim(id_hallazgo)) > 0),   -- ID hallazgo -- identificador de hallasgos 
  id_auditoria         DECIMAL(6)               NOT NULL CHECK(id_auditoria >=1 AND id_auditoria <=999999),    -- FK auditoría -- identificador de auditoria 
  any_descripcion      VARCHAR(255)             NOT NULL, 
  val_severidad        VARCHAR                  NOT NULL CHECK (val_severidad IN ('BAJA','MEDIA','ALTA','CRITICA')), -- Nivel -- valor de lA severidad 
  ind_estado           BOOLEAN                  NOT NULL CHECK(ind_estado IN (TRUE,FALSE)),    -- TRUE = activo -- valor del resultado 
  usr_insert           VARCHAR(60)              NOT NULL DEFAULT SESSION_USER, -- insercion de usarios 
  fec_insert           TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(), -- fecha de insercion 
  usr_update           VARCHAR(60), -- usuario quien actualiza 
  fec_update           TIMESTAMP WITH TIME ZONE,-- fecha de actualización 
  PRIMARY KEY (id_hallazgo),
  FOREIGN KEY (id_auditoria) REFERENCES gedcal.tab_auditorias(id_auditoria)
);
------------------------------------------------------------------------------------
-- TABLA DE ANEXOS DOCUMENTALES
-- Soporte documental complementario (representa archivos o referencias 
-- adicionales asociados a UNO de: documento, versión o hallazgo).
------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gedcal.tab_doc_anexo
(
  id_anexo             VARCHAR                  NOT NULL  CHECK (char_length(trim(id_anexo)) > 0), -- id anexo
  id_documento         VARCHAR                  CHECK (id_documento IS NULL OR char_length(trim(id_documento)) > 0),   -- fk documento (uno de los tres obligatorio)
  id_version           VARCHAR                  CHECK (id_version IS NULL OR char_length(trim(id_version)) > 0),   -- fk version
  id_hallazgo          CHAR(6)                  CHECK (id_hallazgo IS NULL OR char_length(trim(id_hallazgo)) > 0),   -- fk hallazgo
  nom_anexo            VARCHAR                  NOT NULL CHECK(char_length(trim(nom_anexo)) > 0),   -- nombre anexo
  storage_path         VARCHAR,   -- ruta anexo
  usr_insert           VARCHAR(60)              NOT NULL DEFAULT SESSION_USER, -- insercion de usarios 
  fec_insert           TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(), -- fecha de insercion 
  usr_update           VARCHAR(60), -- usuario quien actualiza 
  fec_update           TIMESTAMP WITH TIME ZONE,-- fecha de actualización  
  PRIMARY KEY (id_anexo),
-- Restricción para asegurar que el anexo esté asociado a UNO Y SOLO UNO de los tres posibles padres (documento, versión o hallazgo)
  CONSTRAINT chk_anexo_un_solo_padre CHECK (
    (CASE WHEN id_documento IS NOT NULL THEN 1 ELSE 0 END) +
    (CASE WHEN id_version IS NOT NULL THEN 1 ELSE 0 END) +
    (CASE WHEN id_hallazgo IS NOT NULL THEN 1 ELSE 0 END) = 1
  ),
------------------------------------------------------------------------------------
-- Reglas del negocio: un anexo debe estar asociado a UNO Y SOLO UNO de los tres 
-- posibles padres (documento, versión o hallazgo) para mantener la trazabilidad y 
-- evitar ambigüedades en la gestión documental. Esto se asegura mediante una 
-- restricción CHECK que valida que exactamente uno de los campos de FK no sea NULL. 
-- Además, cada anexo tiene un campo de ruta de almacenamiento (storage_path) 
-- que puede apuntar a un archivo físico o a un blob, dependiendo de la implementación 
-- del sistema de gestión documental.
------------------------------------------------------------------------------------
  FOREIGN KEY (id_documento) REFERENCES gedcal.tab_enc_documento(id_documento),
  FOREIGN KEY (id_version)   REFERENCES gedcal.tab_det_documento(id_version),
  FOREIGN KEY (id_hallazgo)  REFERENCES gedcal.tab_hallazgo(id_hallazgo)
);
------------------------------------------------------------------------------------
-- TABLA DE ACCIONES CORRECTIVAS
-- Entidad operativa derivada del hallazgo (gestiona las acciones definidas 
-- para mitigar, corregir o resolver un hallazgo de auditoría).
------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gedcal.tab_accion_correctiva
(
  id_accion            VARCHAR                  NOT NULL CHECK (char_length(trim(id_accion)) > 0), -- id accion
  id_hallazgo          CHAR(6)                  NOT NULL CHECK(char_length(trim(id_hallazgo)) > 0), -- fk hallazgo
  any_descripcion      VARCHAR(255), -- descripcion accion
  id_tercero		       DECIMAL(10,0)	          NOT NULL CHECK(id_tercero >=10000000 AND id_tercero<=9999999999), -- id responsable
  fec_compromiso       DATE                     NOT NULL, -- fecha compromiso
  fec_ejecucion        DATE                     CHECK(fec_ejecucion IS NULL OR fec_ejecucion >= fec_compromiso), -- fecha ejecucion (NULL si aun no se ejecuta)
  val_estado           VARCHAR                  NOT NULL CHECK(val_estado IN ('ABIERTA','EN_PROCESO','CERRADA','CANCELADA')), -- estado accion
  evidencia_path       VARCHAR, -- evidencia de la accion correctiva (ruta de almacenamiento del archivo de evidencia, puede ser un blob o una ruta en el filesystem)
  usr_insert           VARCHAR(60)              NOT NULL DEFAULT SESSION_USER, -- insercion de usarios 
  fec_insert           TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(), -- fecha de insercion 
  usr_update           VARCHAR(60), -- usuario quien actualiza 
  fec_update           TIMESTAMP WITH TIME ZONE,-- fecha de actualización 
  PRIMARY KEY (id_accion),
  FOREIGN KEY (id_hallazgo)  REFERENCES gedcal.tab_hallazgo(id_hallazgo),
  FOREIGN KEY (id_tercero)	 REFERENCES public.tab_terceros(id_tercero)
);
------------------------------------------------------------------------------------
-- SECUENCIA PARA ID WORKFLOW
-- Genera identificadores únicos para el flujo de trabajo documental.
------------------------------------------------------------------------------------
CREATE SEQUENCE gedcal.seq_workflow START WITH 1 INCREMENT BY 1;
------------------------------------------------------------------------------------
-- TABLA DE FLUJO DE TRABAJO DOCUMENTAL (WORKFLOW)
-- Historial de transiciones del documento (registro operativo 
-- de las acciones y movimientos dentro del flujo de vida del documento).
------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gedcal.tab_workflow
(
  id_workflow          DECIMAL(18,0)            NOT NULL DEFAULT nextval('gedcal.seq_workflow'),   -- id workflow (generado por secuencia), "nextval" asegura unicidad y orden secuencial
  id_documento         VARCHAR                  NOT NULL CHECK (char_length(trim(id_documento)) > 0), 
  id_version           VARCHAR                  NOT NULL CHECK (char_length(trim(id_version)) > 0),   -- fk version
  id_accion            VARCHAR(50)              NOT NULL,   -- fk catálogo de acciones de workflow
  any_comentario       TEXT,   -- comentario
  id_estado_origen     DECIMAL(2,0)             NOT NULL CHECK (id_estado_origen >= 1 AND id_estado_origen <= 99),   -- estado origen
  id_estado_destino    DECIMAL(2,0)             NOT NULL CHECK (id_estado_destino >= 1 AND id_estado_destino <= 99),   -- estado destino (transición)
  usr_insert           VARCHAR(60)              NOT NULL DEFAULT SESSION_USER, -- insercion de usarios 
  fec_insert           TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(), -- fecha de insercion 
  usr_update           VARCHAR(60), -- usuario quien actualiza 
  fec_update           TIMESTAMP WITH TIME ZONE,-- fecha de actualización 
  PRIMARY KEY (id_workflow),
  FOREIGN KEY (id_documento)    REFERENCES gedcal.tab_enc_documento(id_documento),
  FOREIGN KEY (id_version)      REFERENCES gedcal.tab_det_documento(id_version),
  FOREIGN KEY (id_accion)       REFERENCES gedcal.tab_accion_workflow(id_accion),
  FOREIGN KEY (id_estado_origen)  REFERENCES gedcal.tab_estado_documento(id_estado),
  FOREIGN KEY (id_estado_destino) REFERENCES gedcal.tab_estado_documento(id_estado)
);