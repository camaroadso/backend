-- --------------------------------------------------------
-- script_gr_pqrs
-- Script DDL para la creación de la estructura del módulo
-- de Peticiones, Quejas, Reclamos y Sugerencias (PQRS).
-- Integrado con el módulo de gestión documental y calidad.
-- Schema: gedcal
-- Autores: Celso Andres Martinez & Jonathan David Marquez
-- --------------------------------------------------------

------------------------------------------------------------------------------------
-- ELIMINACION DE LAS TABLAS 
-- La eliminación se realiza en orden inverso a la creación para respetar 
-- las dependencias entre tablas (primero las tablas que tienen FK hacia otras, 
-- luego las tablas referenciadas).
------------------------------------------------------------------------------------
DROP TABLE IF EXISTS gedcal.tab_pqrs_hallazgo;
DROP SEQUENCE IF EXISTS gedcal.seq_seg_pqrs; -- secuencia para el seguimiento de PQRS (tab_seg_pqrs)
DROP SEQUENCE IF EXISTS gedcal.seq_respuesta_pqrs; -- secuencia para las respuestas de PQRS (tab_respuesta_pqrs)
DROP TABLE IF EXISTS gedcal.tab_anexo_pqrs;
DROP TABLE IF EXISTS gedcal.tab_respuesta_pqrs;
DROP TABLE IF EXISTS gedcal.tab_seg_pqrs;
DROP TABLE IF EXISTS gedcal.tab_enc_pqrs;
DROP TABLE IF EXISTS gedcal.tab_motivo_pqrs;       
DROP TABLE IF EXISTS gedcal.tab_param_venc_pqrs;
DROP TABLE IF EXISTS gedcal.tab_estado_pqrs;
DROP TABLE IF EXISTS gedcal.tab_canal_pqrs;
DROP TABLE IF EXISTS gedcal.tab_tipo_pqrs;
------------------------------------------------------------------------------------
-- TABLA DE TIPOS DE PQRS
-- Catálogo de clasificación del tipo de solicitud ingresada.
-- Define la naturaleza de la comunicación recibida por la organización.
------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gedcal.tab_tipo_pqrs
(
  id_tipo_pqrs         DECIMAL(2,0)             NOT NULL CHECK (id_tipo_pqrs >= 1 AND id_tipo_pqrs <= 99), -- Identificador del tipo
  nom_tipo_pqrs        VARCHAR(60)              NOT NULL CHECK (char_length(trim(nom_tipo_pqrs)) > 0),  -- Nombre del tipo
  any_descripcion      VARCHAR(255),  -- Descripción opcional
  ind_estado           BOOLEAN                  NOT NULL CHECK (ind_estado IN (TRUE, FALSE)), -- TRUE: Activo / FALSE: Inactivo
  usr_insert           VARCHAR(60)              NOT NULL DEFAULT SESSION_USER, -- insercion de usarios 
  fec_insert           TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(), -- fecha de insercion 
  usr_update           VARCHAR(60), -- usuario quien actualiza 
  fec_update           TIMESTAMP WITH TIME ZONE,-- fecha de actualización 
  PRIMARY KEY (id_tipo_pqrs)
);
-- Tipos base del sistema PQRS (la organización puede ampliar este catálogo desde la capa de administración)
INSERT INTO gedcal.tab_tipo_pqrs VALUES (1, 'PETICION',     'Solicitud de información, documentos o reconocimiento de un derecho', TRUE);
INSERT INTO gedcal.tab_tipo_pqrs VALUES (2, 'QUEJA',        'Manifestación de inconformidad por conducta irregular de un funcionario o área', TRUE);
INSERT INTO gedcal.tab_tipo_pqrs VALUES (3, 'RECLAMO',      'Exigencia de corrección por incumplimiento de un servicio o producto ofrecido', TRUE);
INSERT INTO gedcal.tab_tipo_pqrs VALUES (4, 'SUGERENCIA',   'Propuesta de mejora frente a procesos, servicios o atención', TRUE);
INSERT INTO gedcal.tab_tipo_pqrs VALUES (5, 'FELICITACION', 'Reconocimiento positivo hacia el servicio, personal o gestión de la organización', TRUE);
INSERT INTO gedcal.tab_tipo_pqrs VALUES (6, 'DENUNCIA',     'Reporte de presuntas irregularidades, fraudes o conductas indebidas', TRUE);
INSERT INTO gedcal.tab_tipo_pqrs VALUES (7, 'CONSULTA',     'Solicitud de orientación o concepto sobre un tema de competencia de la organización', TRUE);
------------------------------------------------------------------------------------
-- TABLA DE PARÁMETROS DE VENCIMIENTO PQRS  
-- Define los días hábiles máximos de respuesta para cada tipo de PQRS,
-- alineados con la legislación colombiana vigente (Ley 1755 de 2015 y Ley 1437 de 2011).
------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gedcal.tab_param_venc_pqrs
(
  id_tipo_pqrs            DECIMAL(2,0)             NOT NULL CHECK (id_tipo_pqrs >= 1 AND id_tipo_pqrs <= 99), -- FK tipo de PQRS
  nom_subtipo             VARCHAR(60)              NOT NULL DEFAULT 'GENERAL'CHECK (char_length(trim(nom_subtipo)) > 0),  -- Subtipo para casos especiales del mismo tipo (ej. PETICION PRIORITARIA)
  dias_habiles_base       DECIMAL(3,0)             NOT NULL CHECK (dias_habiles_base >= 1), -- Días hábiles para respuesta normal
  dias_habiles_prorroga   DECIMAL(3,0)             NOT NULL DEFAULT 0 CHECK (dias_habiles_prorroga >= 0), -- Días adicionales en caso de prórroga
  ind_prorroga_permitida  BOOLEAN                  NOT NULL DEFAULT FALSE CHECK (ind_prorroga_permitida IN (TRUE, FALSE)), -- TRUE si la ley permite prórroga
  base_legal              VARCHAR(255)             NOT NULL CHECK (char_length(trim(base_legal)) > 0), -- Referencia normativa
  any_descripcion         VARCHAR(255), -- Nota aclaratoria
  usr_insert              VARCHAR(60)              NOT NULL DEFAULT SESSION_USER, -- insercion de usarios 
  fec_insert              TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(), -- fecha de insercion 
  usr_update              VARCHAR(60), -- usuario quien actualiza 
  fec_update              TIMESTAMP WITH TIME ZONE,-- fecha de actualización 
  PRIMARY KEY (id_tipo_pqrs, nom_subtipo),
  FOREIGN KEY (id_tipo_pqrs) REFERENCES gedcal.tab_tipo_pqrs(id_tipo_pqrs)
);
-- Días hábiles máximos por tipo de PQRS, alineados con la legislación colombiana:
INSERT INTO gedcal.tab_param_venc_pqrs VALUES (1, 'GENERAL', 15, 15, TRUE,  'Art. 14 Núm. 1, Ley 1755 de 2015', 'Petición general de interés particular o general');
INSERT INTO gedcal.tab_param_venc_pqrs VALUES (1, 'DOCUMENTOS', 10, 10, TRUE,  'Art. 14 Núm. 1, Ley 1755 de 2015', 'Solicitud de documentos o información que obra en poder de la entidad');
INSERT INTO gedcal.tab_param_venc_pqrs VALUES (1, 'PRIORITARIA', 8,  0, FALSE, 'Art. 14, Ley 1755 de 2015', 'Derechos fundamentales: salud y seguridad personal. Plazo de 3 a 8 días hábiles; se registra el máximo legal');
INSERT INTO gedcal.tab_param_venc_pqrs VALUES (2, 'GENERAL', 15, 15, TRUE,  'Art. 14, Ley 1437 de 2011 (CPACA)', 'Queja por conducta irregular. Mismo plazo que la petición general');
INSERT INTO gedcal.tab_param_venc_pqrs VALUES (3, 'GENERAL', 15, 15, TRUE,  'Art. 14, Ley 1437 de 2011 (CPACA)', 'Reclamo por incumplimiento de servicio o producto');
INSERT INTO gedcal.tab_param_venc_pqrs VALUES (4, 'GENERAL', 15,  0, FALSE, 'Art. 14, Ley 1437 de 2011 (CPACA)', 'La ley no fija término especial; se adopta el plazo general como buena práctica');
INSERT INTO gedcal.tab_param_venc_pqrs VALUES (5, 'GENERAL', 15,  0, FALSE, 'Buena práctica organizacional', 'No tiene término legal. Se establece plazo de acuse de recibo como cortesía institucional');
INSERT INTO gedcal.tab_param_venc_pqrs VALUES (6, 'GENERAL', 15, 15, TRUE,  'Art. 14, Ley 1755 de 2015', 'Plazo para acuse y remisión al área competente. La investigación puede extenderse según su complejidad');
INSERT INTO gedcal.tab_param_venc_pqrs VALUES (7, 'GENERAL', 30, 30, TRUE,  'Art. 14 Núm. 2, Ley 1755 de 2015', 'Consultas a autoridades. Plazo de 30 días hábiles');
------------------------------------------------------------------------------------
-- TABLA DE CANALES DE ENTRADA PQRS
-- Catálogo del medio por el cual fue recibida la solicitud.
-- Define los canales oficiales habilitados para la radicación de PQRS y 
-- permite su seguimiento estadístico.
------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gedcal.tab_canal_pqrs
(
  id_canal             DECIMAL(2,0)             NOT NULL CHECK (id_canal >= 1 AND id_canal <= 99), -- Identificador del canal
  nom_canal            VARCHAR(60)              NOT NULL CHECK (char_length(trim(nom_canal)) > 0), -- Nombre del canal
  any_descripcion      VARCHAR(255), -- Descripción opcional
  ind_estado           BOOLEAN                  NOT NULL CHECK (ind_estado IN (TRUE, FALSE)), -- TRUE: Activo / FALSE: Inactivo
  usr_insert           VARCHAR(60)              NOT NULL DEFAULT SESSION_USER, -- insercion de usarios 
  fec_insert           TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(), -- fecha de insercion 
  usr_update           VARCHAR(60), -- usuario quien actualiza 
  fec_update           TIMESTAMP WITH TIME ZONE,-- fecha de actualización 
  PRIMARY KEY (id_canal)
);
-- Canales base de recepción
INSERT INTO gedcal.tab_canal_pqrs VALUES (1, 'PRESENCIAL', 'Radicación directa en oficina o punto de atención', TRUE);
INSERT INTO gedcal.tab_canal_pqrs VALUES (2, 'CORREO_FISICO', 'Carta o documento entregado por correo postal', TRUE);
INSERT INTO gedcal.tab_canal_pqrs VALUES (3, 'CORREO_EMAIL', 'Solicitud recibida por correo electrónico institucional', TRUE);
INSERT INTO gedcal.tab_canal_pqrs VALUES (4, 'TELEFONO', 'Solicitud registrada por llamada telefónica', TRUE);
INSERT INTO gedcal.tab_canal_pqrs VALUES (5, 'WEB', 'Solicitud ingresada a través del portal web o formulario en línea', TRUE);
INSERT INTO gedcal.tab_canal_pqrs VALUES (6, 'APP_MOVIL', 'Solicitud ingresada desde la aplicación móvil',  TRUE);
------------------------------------------------------------------------------------
-- TABLA DE ESTADOS DE PQRS
-- Catálogo del ciclo de vida de una solicitud PQRS.
-- Define las etapas por las que atraviesa un caso desde su radicación hasta su cierre.
------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gedcal.tab_estado_pqrs
(
  id_estado_pqrs       DECIMAL(2,0)             NOT NULL CHECK (id_estado_pqrs >= 1 AND id_estado_pqrs <= 99), -- Identificador del estado
  val_estado_pqrs      VARCHAR(60)              NOT NULL CHECK (char_length(trim(val_estado_pqrs)) > 0), -- Nombre del estado
  any_descripcion      VARCHAR(255), -- Descripción del estado y su significado en el proceso de gestión de PQRS
  usr_insert           VARCHAR(60)              NOT NULL DEFAULT SESSION_USER, -- insercion de usarios 
  fec_insert           TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(), -- fecha de insercion 
  usr_update           VARCHAR(60), -- usuario quien actualiza 
  fec_update           TIMESTAMP WITH TIME ZONE,-- fecha de actualización 
  PRIMARY KEY (id_estado_pqrs)
);
-- Estados base del ciclo de vida PQRS
INSERT INTO gedcal.tab_estado_pqrs VALUES (1, 'RECIBIDA', 'La solicitud ha sido radicada y está pendiente de asignación');
INSERT INTO gedcal.tab_estado_pqrs VALUES (2, 'ASIGNADA', 'La solicitud fue asignada a un área o responsable para su gestión');
INSERT INTO gedcal.tab_estado_pqrs VALUES (3, 'EN_TRAMITE', 'La solicitud está siendo gestionada activamente por el responsable');
INSERT INTO gedcal.tab_estado_pqrs VALUES (4, 'RESPONDIDA', 'Se emitió una respuesta formal al solicitante');
INSERT INTO gedcal.tab_estado_pqrs VALUES (5, 'CERRADA', 'El caso fue cerrado conforme tras confirmación o cierre por proceso');
INSERT INTO gedcal.tab_estado_pqrs VALUES (6, 'VENCIDA', 'El caso superó el tiempo máximo de respuesta sin ser resuelto');
INSERT INTO gedcal.tab_estado_pqrs VALUES (7, 'ANULADA', 'La solicitud fue anulada por duplicidad, error o solicitud del interesado');
INSERT INTO gedcal.tab_estado_pqrs VALUES (8, 'EN_PRORROGA', 'El caso fue acogido bajo prórroga legal antes del vencimiento inicial');
------------------------------------------------------------------------------------
--  TABLA DE MOTIVOS / CATEGORÍAS PQRS 
-- Catálogo de motivos o categorías para clasificar la razón de cada PQRS.
-- Define una jerarquía de motivos con dos niveles: 
-- categorías generales (nivel 1) y subcategorías específicas (nivel 2).
------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gedcal.tab_motivo_pqrs
(
  id_motivo            VARCHAR(20)              NOT NULL CHECK (char_length(trim(id_motivo)) > 0), -- Identificador (ej. 'FAC', 'FAC-01')
  nom_motivo           VARCHAR(100)             NOT NULL CHECK (char_length(trim(nom_motivo)) > 0), -- Nombre descriptivo
  motivo_padre         BOOLEAN                  CHECK (motivo_padre IN (TRUE, FALSE)), -- TRUE si es motivo de nivel 1 (categoría), FALSE si es motivo de nivel 2 (subcategoría)
  id_area              DECIMAL(2,0)             NOT NULL CHECK (id_area >= 1 AND id_area <= 99),  -- FK área responsable
  any_descripcion      VARCHAR(255), -- Descripción detallada del motivo para facilitar su correcta aplicación en la clasificación de PQRS
  ind_estado           BOOLEAN                  NOT NULL CHECK (ind_estado IN (TRUE, FALSE)),  -- TRUE: Activo
  usr_insert           VARCHAR(60)              NOT NULL DEFAULT SESSION_USER, -- insercion de usarios 
  fec_insert           TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(), -- fecha de insercion 
  usr_update           VARCHAR(60), -- usuario quien actualiza 
  fec_update           TIMESTAMP WITH TIME ZONE,-- fecha de actualización 
  PRIMARY KEY (id_motivo),
  FOREIGN KEY (motivo_padre)    REFERENCES gedcal.tab_motivo_pqrs(id_motivo), -- FK autorreferencial para establecer la jerarquía de motivos (nivel 2 referencia al nivel 1)
  FOREIGN KEY (id_area)         REFERENCES gedcal.tab_areas(id_area)
);
-- Índices de búsqueda
CREATE INDEX idx_motivo_pqrs_area   ON gedcal.tab_motivo_pqrs(id_area);
CREATE INDEX idx_motivo_pqrs_padre  ON gedcal.tab_motivo_pqrs(id_motivo_padre); 
-- La organización puede ampliar este catálogo desde la capa de administración, pero se sugieren motivos base alineados con las áreas funcionales comunes en una organización
-- NIVEL 1: Categorías (id_motivo_padre = NULL)
INSERT INTO gedcal.tab_motivo_pqrs VALUES ('FAC', 'Facturación', TRUE,  1, 'Motivos relacionados con facturación y cobros', TRUE);
INSERT INTO gedcal.tab_motivo_pqrs VALUES ('COM', 'Compras y Proveedores', TRUE,  2, 'Motivos relacionados con el proceso de compras', TRUE);
INSERT INTO gedcal.tab_motivo_pqrs VALUES ('GH', 'Gestión Humana', TRUE,  6, 'Motivos relacionados con nómina, contratos y bienestar', TRUE);
INSERT INTO gedcal.tab_motivo_pqrs VALUES ('CAL', 'Calidad y Procesos', TRUE,  7, 'Motivos relacionados con el SGC y procesos documentales', TRUE);
INSERT INTO gedcal.tab_motivo_pqrs VALUES ('SRV', 'Servicio al Cliente', TRUE,  4, 'Motivos relacionados con atención y servicio al cliente', TRUE);
-- NIVEL 2: Subcategorías (id_motivo_padre NOT NULL)
INSERT INTO gedcal.tab_motivo_pqrs VALUES ('FAC-01', 'Error en factura', FALSE, 1, 'Valor, concepto o datos incorrectos en la factura emitida', TRUE);
INSERT INTO gedcal.tab_motivo_pqrs VALUES ('FAC-02', 'Cobro duplicado', FALSE, 1, 'Se realizó un cobro por el mismo concepto más de una vez', TRUE);
INSERT INTO gedcal.tab_motivo_pqrs VALUES ('FAC-03', 'Factura no recibida', FALSE, 1, 'El cliente no recibió la factura en el canal acordado', TRUE);
INSERT INTO gedcal.tab_motivo_pqrs VALUES ('FAC-04', 'Solicitud de devolución', FALSE, 1, 'Reintegro de un pago realizado en exceso o por error', TRUE);
INSERT INTO gedcal.tab_motivo_pqrs VALUES ('COM-01', 'Incumplimiento de proveedor', FALSE, 2, 'Proveedor no cumplió con tiempos, calidad o condiciones', TRUE);
INSERT INTO gedcal.tab_motivo_pqrs VALUES ('COM-02', 'Producto no conforme', FALSE, 2, 'Bien recibido no cumple las especificaciones pactadas', TRUE);
INSERT INTO gedcal.tab_motivo_pqrs VALUES ('GH-01', 'Error en nómina', FALSE,  6, 'Inconsistencia en liquidación de salario, deducciones o prestaciones', TRUE);
INSERT INTO gedcal.tab_motivo_pqrs VALUES ('GH-02', 'Solicitud de certificado', FALSE,  6, 'Certificado laboral, de ingresos u otro documento de RRHH', TRUE);
INSERT INTO gedcal.tab_motivo_pqrs VALUES ('CAL-01', 'No conformidad en proceso', FALSE, 7, 'Desviación detectada frente a un procedimiento documentado',  TRUE);
INSERT INTO gedcal.tab_motivo_pqrs VALUES ('CAL-02', 'Mejora de procedimiento', FALSE, 7, 'Propuesta de optimización a un procedimiento del SGC', TRUE);
INSERT INTO gedcal.tab_motivo_pqrs VALUES ('SRV-01', 'Mala atención', FALSE, 4, 'Inconformidad con el trato recibido por parte de un colaborador', TRUE);
INSERT INTO gedcal.tab_motivo_pqrs VALUES ('SRV-02', 'Demora en atención', FALSE, 4, 'Tiempos de espera o respuesta superiores a los prometidos', TRUE);
INSERT INTO gedcal.tab_motivo_pqrs VALUES ('SRV-03', 'Información incorrecta', FALSE, 4, 'Se suministró información errónea o engañosa al cliente', TRUE);
------------------------------------------------------------------------------------
-- TABLA DE ENCABEZADO PQRS 
-- Entidad principal del módulo. Representa el caso radicado.
-- Contiene la información esencial del caso, su clasificación, estado actual y 
-- datos del solicitante.
------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gedcal.tab_enc_pqrs
(
  id_radicado              VARCHAR(20)              NOT NULL CHECK (char_length(trim(id_radicado)) > 0), -- Número de radicado (ej. PQRS-20250101-0001)
  id_tipo_pqrs             DECIMAL(2,0)             NOT NULL CHECK (id_tipo_pqrs >= 1 AND id_tipo_pqrs <= 99), -- FK tipo de solicitud
  subtipo_vencimiento      VARCHAR(60)              NOT NULL DEFAULT 'GENERAL' CHECK (char_length(trim(subtipo_vencimiento)) > 0),              -- [V2] Subtipo para lookup en tab_param_venc_pqrs
  id_canal                 DECIMAL(2,0)             NOT NULL CHECK (id_canal >= 1 AND id_canal <= 99), -- FK canal de entrada
  id_estado_pqrs           DECIMAL(2,0)             NOT NULL CHECK (id_estado_pqrs >= 1 AND id_estado_pqrs <= 99), -- FK estado actual del caso
  id_motivo                VARCHAR(20)              NOT NULL CHECK (char_length(trim(id_motivo)) > 0), -- FK motivo (debe ser nivel 2 / hoja)
  id_area                  DECIMAL(2,0)             NOT NULL CHECK (id_area >= 1 AND id_area <= 99), -- FK área responsable
  id_tercero               DECIMAL(10,0)            CHECK (id_tercero IS NULL OR (id_tercero >= 10000000 AND id_tercero <= 9999999999)), -- FK tercero externo
  id_usuario               DECIMAL(10,0)            CHECK (id_usuario IS NULL OR (id_usuario >= 10000000 AND id_usuario <= 9999999999)), -- FK usuario interno
  nom_solicitante_libre    VARCHAR(200), -- Nombre libre (externo sin registro)
  asunto                   VARCHAR(255)             NOT NULL CHECK (char_length(trim(asunto)) > 0), -- Asunto breve
  any_descripcion          TEXT                     NOT NULL CHECK (char_length(trim(any_descripcion)) > 0), -- Descripción detallada
  fec_radicado             TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(), -- Fecha y hora de radicación
  fec_vencimiento          DATE                     NOT NULL, -- Fecha límite de respuesta (calculada desde tab_param_venc_pqrs)
  ind_anonimo              BOOLEAN                  NOT NULL DEFAULT FALSE CHECK (ind_anonimo IN (TRUE, FALSE)), -- TRUE si el solicitante es anónimo
  cod_seguimiento_anonimo  VARCHAR(20)              CHECK (cod_seguimiento_anonimo IS NULL OR char_length(trim(cod_seguimiento_anonimo)) >= 8), -- Código de seguimiento para casos anónimos (ej. TOKEN-20250101-0001),
  ind_requiere_respuesta   BOOLEAN                  NOT NULL DEFAULT TRUE CHECK (ind_requiere_respuesta IN (TRUE, FALSE)), -- TRUE si requiere respuesta formal
  usr_insert               VARCHAR(60)              NOT NULL DEFAULT SESSION_USER, -- insercion de usarios 
  fec_insert               TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(), -- fecha de insercion 
  usr_update               VARCHAR(60), -- usuario quien actualiza 
  fec_update               TIMESTAMP WITH TIME ZONE,-- fecha de actualización 
  PRIMARY KEY (id_radicado),
  -- Regla de integridad para garantizar que un caso anónimo tenga un código de seguimiento o un nombre libre, y que no tenga datos de tercero o usuario asociado. Para casos no anónimos, debe tener al menos un dato de contacto (tercero, usuario o nombre libre).
  CONSTRAINT chk_pqrs_solicitante CHECK (ind_anonimo = TRUE OR id_tercero IS NOT NULL OR id_usuario IS NOT NULL OR
                                         (nom_solicitante_libre IS NOT NULL AND char_length(trim(nom_solicitante_libre)) > 0)),
  CONSTRAINT chk_pqrs_token_anonimo CHECK (ind_anonimo = FALSE OR cod_seguimiento_anonimo IS NOT NULL),
  -- Llaves foráneas para garantizar la integridad referencial con los catálogos y entidades relacionadas
  FOREIGN KEY (id_tipo_pqrs, subtipo_vencimiento) REFERENCES gedcal.tab_param_venc_pqrs(id_tipo_pqrs, subtipo),
  FOREIGN KEY (id_tipo_pqrs)   REFERENCES gedcal.tab_tipo_pqrs(id_tipo_pqrs),
  FOREIGN KEY (id_canal)       REFERENCES gedcal.tab_canal_pqrs(id_canal),
  FOREIGN KEY (id_estado_pqrs) REFERENCES gedcal.tab_estado_pqrs(id_estado_pqrs),
  FOREIGN KEY (id_motivo)      REFERENCES gedcal.tab_motivo_pqrs(id_motivo),
  FOREIGN KEY (id_area)        REFERENCES gedcal.tab_areas(id_area),
  FOREIGN KEY (id_tercero)     REFERENCES public.tab_terceros(id_tercero),
  FOREIGN KEY (id_usuario)     REFERENCES gedcal.tab_usuario(id_usuario)
);
-- Índice único sobre el token anónimo: garantiza que no existan dos casos con el mismo código
CREATE UNIQUE INDEX idx_uq_cod_seguimiento_anonimo ON gedcal.tab_enc_pqrs(cod_seguimiento_anonimo) WHERE cod_seguimiento_anonimo IS NOT NULL;
-- Índices de consulta frecuente
CREATE INDEX idx_enc_pqrs_estado   ON gedcal.tab_enc_pqrs(id_estado_pqrs);
CREATE INDEX idx_enc_pqrs_area     ON gedcal.tab_enc_pqrs(id_area);
CREATE INDEX idx_enc_pqrs_tipo     ON gedcal.tab_enc_pqrs(id_tipo_pqrs);
CREATE INDEX idx_enc_pqrs_radicado ON gedcal.tab_enc_pqrs(fec_radicado);
CREATE INDEX idx_enc_pqrs_vence    ON gedcal.tab_enc_pqrs(fec_vencimiento); -- Crítico para alertas de vencimiento
------------------------------------------------------------------------------------
-- SECUENCIA PARA SEGUIMIENTO DE PQRS 
-- Genera IDs únicos para cada registro de seguimiento en tab_seg_pqrs, 
-- que documenta el historial de acciones y transiciones de estado de cada caso PQRS.
------------------------------------------------------------------------------------
CREATE SEQUENCE IF NOT EXISTS gedcal.seq_seg_pqrs START WITH 1 INCREMENT BY 1;
------------------------------------------------------------------------------------
-- TABLA DE SEGUIMIENTO PQRS 
-- Historial de transiciones de estado y acciones sobre un caso PQRS.
-- Cada vez que un caso cambia de estado, se registra un nuevo seguimiento 
-- con el estado de origen, estado destino, responsable de la acción y cualquier 
-- comentario relevante.
------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gedcal.tab_seg_pqrs
(
  id_seguimiento       DECIMAL(18,0)            NOT NULL DEFAULT nextval('gedcal.seq_seg_pqrs'), -- ID autoincremental
  id_radicado          VARCHAR(20)              NOT NULL CHECK (char_length(trim(id_radicado)) > 0), -- FK radicado PQRS
  id_estado_origen     DECIMAL(2,0)             NOT NULL CHECK (id_estado_origen >= 1 AND id_estado_origen <= 99), -- Estado antes de la acción
  id_estado_destino    DECIMAL(2,0)             NOT NULL CHECK (id_estado_destino >= 1 AND id_estado_destino <= 99), -- Estado después de la acción
  id_responsable       DECIMAL(10,0)            NOT NULL CHECK (id_responsable >= 10000000 AND id_responsable <= 9999999999), -- FK usuario que ejecuta la acción
  any_comentario       TEXT, -- Observación de la acción
  fec_accion           TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(), -- Fecha y hora de la acción
  usr_insert           VARCHAR(60)              NOT NULL DEFAULT SESSION_USER, -- insercion de usarios 
  fec_insert           TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(), -- fecha de insercion 
  usr_update           VARCHAR(60), -- usuario quien actualiza 
  fec_update           TIMESTAMP WITH TIME ZONE,-- fecha de actualización 
  PRIMARY KEY (id_seguimiento),
  FOREIGN KEY (id_radicado)       REFERENCES gedcal.tab_enc_pqrs(id_radicado),
  FOREIGN KEY (id_estado_origen)  REFERENCES gedcal.tab_estado_pqrs(id_estado_pqrs),
  FOREIGN KEY (id_estado_destino) REFERENCES gedcal.tab_estado_pqrs(id_estado_pqrs),
  FOREIGN KEY (id_responsable)    REFERENCES gedcal.tab_usuario(id_usuario)
);
-- Índices de consulta frecuente
CREATE INDEX idx_seg_pqrs_radicado ON gedcal.tab_seg_pqrs(id_radicado);
CREATE INDEX idx_seg_pqrs_fecha    ON gedcal.tab_seg_pqrs(fec_accion);
------------------------------------------------------------------------------------
-- SECUENCIA PARA RESPUESTA DE PQRS
-- Genera IDs únicos para cada respuesta formal emitida en tab_respuesta_pqrs,
-- que documenta las respuestas parciales y finales emitidas al solicitante.
------------------------------------------------------------------------------------
CREATE SEQUENCE IF NOT EXISTS gedcal.seq_respuesta_pqrs START WITH 1 INCREMENT BY 1;
------------------------------------------------------------------------------------
-- TABLA DE RESPUESTA PQRS 
-- Respuesta formal emitida al solicitante. Puede haber respuestas parciales
-- y una sola respuesta final que cierra el caso.
------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gedcal.tab_respuesta_pqrs
(
  id_respuesta         DECIMAL(18,0)            NOT NULL DEFAULT nextval('gedcal.seq_respuesta_pqrs'), -- ID autoincremental
  id_radicado          VARCHAR(20)              NOT NULL CHECK (char_length(trim(id_radicado)) > 0), -- FK radicado PQRS
  asunto_respuesta     VARCHAR(255)             NOT NULL CHECK (char_length(trim(asunto_respuesta)) > 0), -- Asunto de la respuesta
  contenido_respuesta  TEXT                     NOT NULL CHECK (char_length(trim(contenido_respuesta)) > 0), -- Cuerpo de la respuesta formal
  canal_respuesta      DECIMAL(2,0)             NOT NULL CHECK (canal_respuesta >= 1 AND canal_respuesta <= 99), -- FK canal de notificación al solicitante
  ind_respuesta_final  BOOLEAN                  NOT NULL DEFAULT FALSE CHECK (ind_respuesta_final IN (TRUE, FALSE)), -- TRUE = respuesta que cierra el caso
  id_responsable       DECIMAL(10,0)            NOT NULL CHECK (id_responsable >= 10000000 AND id_responsable <= 9999999999), -- FK usuario que emite la respuesta
  fec_respuesta        TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(), -- Fecha de emisión
  usr_insert           VARCHAR(60)              NOT NULL DEFAULT SESSION_USER, -- insercion de usarios 
  fec_insert           TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(), -- fecha de insercion 
  usr_update           VARCHAR(60), -- usuario quien actualiza 
  fec_update           TIMESTAMP WITH TIME ZONE,-- fecha de actualización 
  PRIMARY KEY (id_respuesta),
  FOREIGN KEY (id_radicado)     REFERENCES gedcal.tab_enc_pqrs(id_radicado),
  FOREIGN KEY (canal_respuesta) REFERENCES gedcal.tab_canal_pqrs(id_canal),
  FOREIGN KEY (id_responsable)  REFERENCES gedcal.tab_usuario(id_usuario)
);
-- Índice parcial único: una sola respuesta final por radicado (garantizado a nivel BD)
CREATE UNIQUE INDEX idx_uq_respuesta_final_pqrs ON gedcal.tab_respuesta_pqrs(id_radicado) WHERE ind_respuesta_final = TRUE;
CREATE INDEX idx_respuesta_pqrs_radicado ON gedcal.tab_respuesta_pqrs(id_radicado);
------------------------------------------------------------------------------------
-- TABLA DE ANEXOS PQRS
-- Documentos adjuntos a un caso PQRS, que pueden estar relacionados tanto al 
-- caso principal como a una respuesta específica.
------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gedcal.tab_anexo_pqrs
(
  id_anexo_pqrs        VARCHAR                  NOT NULL CHECK (char_length(trim(id_anexo_pqrs)) > 0), -- Identificador único del anexo
  id_radicado          VARCHAR(20)                       CHECK (id_radicado IS NULL OR char_length(trim(id_radicado)) > 0), -- FK radicado (uno de los dos)
  id_respuesta         DECIMAL(18,0)                     CHECK (id_respuesta IS NULL OR id_respuesta >= 1), -- FK respuesta (uno de los dos)
  nom_anexo            VARCHAR                  NOT NULL CHECK (char_length(trim(nom_anexo)) > 0), -- Nombre descriptivo
  storage_path         VARCHAR, -- Ruta física o blob
  tipo_mime            VARCHAR(100), -- Tipo MIME (ej. application/pdf)
  tamano_bytes         BIGINT, -- Tamaño en bytes
  hash_integridad      VARCHAR(64), -- Hash SHA-256
  usr_insert           VARCHAR(60)              NOT NULL DEFAULT SESSION_USER, -- insercion de usarios 
  fec_insert           TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(), -- fecha de insercion 
  usr_update           VARCHAR(60), -- usuario quien actualiza 
  fec_update           TIMESTAMP WITH TIME ZONE,-- fecha de actualización 
  PRIMARY KEY (id_anexo_pqrs),
-- Regla de integridad para garantizar que un anexo esté asociado a un caso o a una respuesta, pero no a ambos ni a ninguno. Además, si es un anexo de respuesta, el radicado se infiere a través de la FK a tab_respuesta_pqrs.
  CONSTRAINT chk_anexo_pqrs_un_padre CHECK ( (CASE WHEN id_radicado IS NOT NULL THEN 1 ELSE 0 END) +
                                             (CASE WHEN id_respuesta IS NOT NULL THEN 1 ELSE 0 END) = 1),
-- Llaves foráneas para garantizar la integridad referencial con los casos y respuestas a las que se adjunta el anexo
  FOREIGN KEY (id_radicado)  REFERENCES gedcal.tab_enc_pqrs(id_radicado),
  FOREIGN KEY (id_respuesta) REFERENCES gedcal.tab_respuesta_pqrs(id_respuesta)
);
----------------------------------------------------------------------------------
-- TABLA ASOCIATIVA PQRS–HALLAZGO 
-- Permite vincular un caso PQRS con uno o varios hallazgos de auditoría,
-- para identificar oportunidades de mejora y acciones correctivas basadas en la
-- información recopilada en las PQRS. Esta tabla refleja la relación de muchos a
-- muchos entre casos PQRS y hallazgos, permitiendo un análisis integrado de la 
-- gestión de calidad y la gestión documental.
------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gedcal.tab_pqrs_hallazgo
(
  id_radicado          VARCHAR(20)              NOT NULL CHECK (char_length(trim(id_radicado)) > 0), -- FK radicado PQRS
  id_hallazgo          CHAR(6)                  NOT NULL CHECK (char_length(trim(id_hallazgo)) > 0), -- FK hallazgo de auditoría
  any_justificacion    VARCHAR(255), -- Por qué se vinculó este caso a este hallazgo
  usr_insert           VARCHAR(60)              NOT NULL DEFAULT SESSION_USER, -- insercion de usarios 
  fec_insert           TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(), -- fecha de insercion 
  usr_update           VARCHAR(60), -- usuario quien actualiza 
  fec_update           TIMESTAMP WITH TIME ZONE,-- fecha de actualización 
  PRIMARY KEY (id_radicado, id_hallazgo),
  FOREIGN KEY (id_radicado) REFERENCES gedcal.tab_enc_pqrs(id_radicado),
  FOREIGN KEY (id_hallazgo) REFERENCES gedcal.tab_hallazgo(id_hallazgo)
);