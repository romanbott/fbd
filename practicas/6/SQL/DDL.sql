-- =======================================
-- Creamos las tablas para las entidades
-- =======================================

CREATE TABLE Cliente (
    idCliente int,
    Nombre varchar(80),
    Paterno varchar(80),
    Materno varchar(80),
    FechaNacimiento date,
    Sexo varchar(10)
);

CREATE TABLE Telefono_Cliente (
    idCliente int,
    telefono varchar(20)
);

CREATE TABLE Correo_Cliente (
    idCliente int,
    correo varchar(150)
);

CREATE TABLE Tarjeta (
    idCliente int,
    idTarjeta int,
    Saldo decimal(8,2),
    rfc_cajero varchar(13)
);

CREATE TABLE Recarga (
    idRecarga int,
    idSucursal int,
    idCliente int,
    idTarjeta int,
    rfc_cajero varchar(13),
    fecha date,
    hora time,
    MontoAbonar decimal(8,2),
    MetodoPago varchar(30)
);

CREATE TABLE Sucursal (
    idSucursal int,
    Nombre varchar(100),
    Horario varchar(50),
    Telefono varchar(20),
    Calle varchar(100),
    NumExterior varchar(10),
    NumInterior varchar(10),
    Colonia varchar(100),
    Estado varchar(50)
);

CREATE TABLE Maquina (
    idMaquina int,
    idSucursal int,
    idJuego int,
    Estado varchar(20)
);

CREATE TABLE Juego (
    idJuego int,
    Nombre varchar(100),
    Tipo varchar(15),
    Costo decimal(8,2)
);

CREATE TABLE Partida (
    idPartida int,
    idMaquina int,
    idCliente int,
    idTarjeta int,
    fecha date,
    hora time,
    Puntaje int,
    PuntosGanados int
);

CREATE TABLE Canje (
    idCanje int,
    idSucursal int,
    idCliente int,
    idPremio int,
    rfc_EncargadoDePremio varchar(13),
    fecha date,
    hora time,
    PuntosUtilizados int,
    CantidadPremiosObtenidos int
);

CREATE TABLE Premio (
    idPremio int,
    PuntosNecesarios int,
    ValorAprox decimal(8,2),
    RangoEdad varchar(10),
    Categoria varchar(10),
    Nombre varchar(100)
);

CREATE TABLE Inventario (
       idSucursal int,
       idArticulo int,
       idPremio int,
       CantidadDisponible int
);

CREATE TABLE Mantenimiento (
       idMaquina int,
       idMantenimiento int,
       fecha date,
       Tipo varchar(50),
       DescripcionProblema varchar(200),
       rfc_Tecnico varchar(13)
);

-- ---------------------------------------------------------------
-- Especializacion total disjunta de Empleado: cada subentidad
-- absorbe los atributos comunes de la superentidad.
-- ---------------------------------------------------------------

CREATE TABLE Cajero (
    rfc varchar(13),
    CURP varchar(18),
    Nombre varchar(80),
    Paterno varchar(80),
    Materno varchar(80),
    FechaNacimiento date,
    FechaContratacion date,
    Salario decimal(8,2),
    HorarioTrabajo varchar(50)
);

CREATE TABLE Gerente (
    rfc varchar(13),
    CURP varchar(18),
    Nombre varchar(80),
    Paterno varchar(80),
    Materno varchar(80),
    FechaNacimiento date,
    FechaContratacion date,
    Salario decimal(8,2),
    idSucursal int,
    CedulaProfesional varchar(20)
);

CREATE TABLE EncargadoDePremio (
    rfc varchar(13),
    CURP varchar(18),
    Nombre varchar(80),
    Paterno varchar(80),
    Materno varchar(80),
    FechaNacimiento date,
    FechaContratacion date,
    Salario decimal(8,2),
    HorarioTrabajo varchar(50)
);

CREATE TABLE Tecnico (
    rfc varchar(13),
    CURP varchar(18),
    Nombre varchar(80),
    Paterno varchar(80),
    Materno varchar(80),
    FechaNacimiento date,
    FechaContratacion date,
    Salario decimal(8,2),
    AreaEspecialidad varchar(50)
);

-- Telefonos y correos: una tabla por subentidad (atributos multivaluados).

CREATE TABLE CajeroTelefono (
    rfc varchar(13),
    telefono varchar(20)
);

CREATE TABLE CajeroCorreo (
    rfc varchar(13),
    correo varchar(150)
);

CREATE TABLE GerenteTelefono (
    rfc varchar(13),
    telefono varchar(20)
);

CREATE TABLE GerenteCorreo (
    rfc varchar(13),
    correo varchar(150)
);

CREATE TABLE EncargadoDePremioTelefono (
    rfc varchar(13),
    telefono varchar(20)
);

CREATE TABLE EncargadoDePremioCorreo (
    rfc varchar(13),
    correo varchar(150)
);

CREATE TABLE TecnicoTelefono (
    rfc varchar(13),
    telefono varchar(20)
);

CREATE TABLE TecnicoCorreo (
    rfc varchar(13),
    correo varchar(150)
);

CREATE TABLE Certificacion_Tecnico (
    rfcTecnico varchar(13),
    certificacion varchar(50)
);

-- ====================================
-- Restricciones de Entidad y Dominio
--=====================================

-- Para cliente
ALTER TABLE Cliente ADD CONSTRAINT pk_cliente PRIMARY KEY (idCliente);
ALTER TABLE Cliente ALTER COLUMN Nombre SET NOT NULL;
ALTER TABLE Cliente ALTER COLUMN Paterno SET NOT NULL;
ALTER TABLE Cliente ALTER COLUMN FechaNacimiento SET NOT NULL;

-- Para Telefono_Cliente
ALTER TABLE Telefono_Cliente ADD CONSTRAINT pk_telefono_cliente PRIMARY KEY (idCliente, telefono);
ALTER TABLE Telefono_Cliente ALTER COLUMN telefono SET NOT NULL;

-- Para Correo_Cliente
ALTER TABLE Correo_Cliente ADD CONSTRAINT pk_correo_cliente PRIMARY KEY (idCliente, correo);
ALTER TABLE Correo_Cliente ALTER COLUMN correo SET NOT NULL;

-- Para Tarjeta
ALTER TABLE Tarjeta ADD CONSTRAINT pk_tarjeta PRIMARY KEY (idCliente, idTarjeta);
ALTER TABLE Tarjeta ALTER COLUMN idTarjeta SET NOT NULL;
ALTER TABLE Tarjeta ALTER COLUMN Saldo SET NOT NULL;
ALTER TABLE Tarjeta ALTER COLUMN rfc_cajero SET NOT NULL;

-- Para Recarga
ALTER TABLE Recarga ADD CONSTRAINT pk_recarga PRIMARY KEY (idRecarga);
ALTER TABLE Recarga ALTER COLUMN MontoAbonar SET NOT NULL;
ALTER TABLE Recarga ALTER COLUMN fecha SET NOT NULL;
ALTER TABLE Recarga ALTER COLUMN hora SET NOT NULL;
ALTER TABLE Recarga ALTER COLUMN MetodoPago SET NOT NULL;
ALTER TABLE Recarga ALTER COLUMN idSucursal SET NOT NULL;
ALTER TABLE Recarga ALTER COLUMN idCliente SET NOT NULL;
ALTER TABLE Recarga ALTER COLUMN idTarjeta SET NOT NULL;
ALTER TABLE Recarga ALTER COLUMN rfc_cajero SET NOT NULL;

-- Para Sucursal
ALTER TABLE Sucursal ADD CONSTRAINT pk_sucursal PRIMARY KEY (idSucursal);
ALTER TABLE Sucursal ALTER COLUMN Nombre SET NOT NULL;
ALTER TABLE Sucursal ALTER COLUMN Calle SET NOT NULL;
ALTER TABLE Sucursal ALTER COLUMN NumExterior SET NOT NULL;
ALTER TABLE Sucursal ALTER COLUMN NumInterior SET NOT NULL;
ALTER TABLE Sucursal ALTER COLUMN Colonia SET NOT NULL;
ALTER TABLE Sucursal ALTER COLUMN Estado SET NOT NULL;
ALTER TABLE Sucursal ALTER COLUMN Telefono SET NOT NULL;
ALTER TABLE Sucursal ALTER COLUMN Horario SET NOT NULL;

-- Para Maquina
ALTER TABLE Maquina ADD CONSTRAINT pk_maquina PRIMARY KEY (idMaquina);
ALTER TABLE Maquina ALTER COLUMN Estado SET NOT NULL;
ALTER TABLE Maquina ALTER COLUMN idSucursal SET NOT NULL;
ALTER TABLE Maquina ALTER COLUMN idJuego SET NOT NULL;

-- Para Juego
ALTER TABLE Juego ADD CONSTRAINT pk_juego PRIMARY KEY (idJuego);
ALTER TABLE Juego ALTER COLUMN Nombre SET NOT NULL;
ALTER TABLE Juego ALTER COLUMN Tipo SET NOT NULL;
ALTER TABLE Juego ALTER COLUMN Costo SET NOT NULL;

-- Para Partida
ALTER TABLE Partida ADD CONSTRAINT pk_partida PRIMARY KEY (idPartida);
ALTER TABLE Partida ALTER COLUMN Puntaje SET NOT NULL;
ALTER TABLE Partida ALTER COLUMN PuntosGanados SET NOT NULL;
ALTER TABLE Partida ALTER COLUMN fecha SET NOT NULL;
ALTER TABLE Partida ALTER COLUMN hora SET NOT NULL;
ALTER TABLE Partida ALTER COLUMN idMaquina SET NOT NULL;
ALTER TABLE Partida ALTER COLUMN idCliente SET NOT NULL;
ALTER TABLE Partida ALTER COLUMN idTarjeta SET NOT NULL;

-- Para Canje
ALTER TABLE Canje ADD CONSTRAINT pk_canje PRIMARY KEY (idCanje);
ALTER TABLE Canje ALTER COLUMN fecha SET NOT NULL;
ALTER TABLE Canje ALTER COLUMN hora SET NOT NULL;
ALTER TABLE Canje ALTER COLUMN PuntosUtilizados SET NOT NULL;
ALTER TABLE Canje ALTER COLUMN CantidadPremiosObtenidos SET NOT NULL;
ALTER TABLE Canje ALTER COLUMN idSucursal SET NOT NULL;
ALTER TABLE Canje ALTER COLUMN idCliente SET NOT NULL;
ALTER TABLE Canje ALTER COLUMN idPremio SET NOT NULL;
ALTER TABLE Canje ALTER COLUMN rfc_EncargadoDePremio SET NOT NULL;

-- Para Premio
ALTER TABLE Premio ADD CONSTRAINT pk_premio PRIMARY KEY (idPremio);
ALTER TABLE Premio ALTER COLUMN Nombre SET NOT NULL;
ALTER TABLE Premio ALTER COLUMN RangoEdad SET NOT NULL;
ALTER TABLE Premio ALTER COLUMN Categoria SET NOT NULL;
ALTER TABLE Premio ALTER COLUMN PuntosNecesarios SET NOT NULL;
ALTER TABLE Premio ALTER COLUMN ValorAprox SET NOT NULL;

-- Para Inventario
ALTER TABLE Inventario ADD CONSTRAINT pk_inventario PRIMARY KEY (idSucursal, idArticulo);
ALTER TABLE Inventario ALTER COLUMN CantidadDisponible SET NOT NULL;
ALTER TABLE Inventario ALTER COLUMN idPremio SET NOT NULL;

-- Para Mantenimiento
ALTER TABLE Mantenimiento ADD CONSTRAINT pk_mantenimiento PRIMARY KEY (idMaquina, idMantenimiento);
ALTER TABLE Mantenimiento ALTER COLUMN fecha SET NOT NULL;
ALTER TABLE Mantenimiento ALTER COLUMN Tipo SET NOT NULL;
ALTER TABLE Mantenimiento ALTER COLUMN DescripcionProblema SET NOT NULL;
ALTER TABLE Mantenimiento ALTER COLUMN rfc_Tecnico SET NOT NULL;

-- Para Cajero
ALTER TABLE Cajero ADD CONSTRAINT pk_cajero PRIMARY KEY (rfc);
ALTER TABLE Cajero ALTER COLUMN CURP SET NOT NULL;
ALTER TABLE Cajero ALTER COLUMN Nombre SET NOT NULL;
ALTER TABLE Cajero ALTER COLUMN Paterno SET NOT NULL;
ALTER TABLE Cajero ALTER COLUMN FechaNacimiento SET NOT NULL;
ALTER TABLE Cajero ALTER COLUMN FechaContratacion SET NOT NULL;
ALTER TABLE Cajero ALTER COLUMN Salario SET NOT NULL;
ALTER TABLE Cajero ALTER COLUMN HorarioTrabajo SET NOT NULL;

-- Para Gerente
ALTER TABLE Gerente ADD CONSTRAINT pk_gerente PRIMARY KEY (rfc);
ALTER TABLE Gerente ADD CONSTRAINT uq_gerente_sucursal UNIQUE (idSucursal);
ALTER TABLE Gerente ALTER COLUMN CURP SET NOT NULL;
ALTER TABLE Gerente ALTER COLUMN Nombre SET NOT NULL;
ALTER TABLE Gerente ALTER COLUMN Paterno SET NOT NULL;
ALTER TABLE Gerente ALTER COLUMN FechaNacimiento SET NOT NULL;
ALTER TABLE Gerente ALTER COLUMN FechaContratacion SET NOT NULL;
ALTER TABLE Gerente ALTER COLUMN Salario SET NOT NULL;
ALTER TABLE Gerente ALTER COLUMN idSucursal SET NOT NULL;
ALTER TABLE Gerente ALTER COLUMN CedulaProfesional SET NOT NULL;

-- Para EncargadoDePremio
ALTER TABLE EncargadoDePremio ADD CONSTRAINT pk_encargadodepremio PRIMARY KEY (rfc);
ALTER TABLE EncargadoDePremio ALTER COLUMN CURP SET NOT NULL;
ALTER TABLE EncargadoDePremio ALTER COLUMN Nombre SET NOT NULL;
ALTER TABLE EncargadoDePremio ALTER COLUMN Paterno SET NOT NULL;
ALTER TABLE EncargadoDePremio ALTER COLUMN FechaNacimiento SET NOT NULL;
ALTER TABLE EncargadoDePremio ALTER COLUMN FechaContratacion SET NOT NULL;
ALTER TABLE EncargadoDePremio ALTER COLUMN Salario SET NOT NULL;
ALTER TABLE EncargadoDePremio ALTER COLUMN HorarioTrabajo SET NOT NULL;

-- Para Tecnico
ALTER TABLE Tecnico ADD CONSTRAINT pk_tecnico PRIMARY KEY (rfc);
ALTER TABLE Tecnico ALTER COLUMN CURP SET NOT NULL;
ALTER TABLE Tecnico ALTER COLUMN Nombre SET NOT NULL;
ALTER TABLE Tecnico ALTER COLUMN Paterno SET NOT NULL;
ALTER TABLE Tecnico ALTER COLUMN FechaNacimiento SET NOT NULL;
ALTER TABLE Tecnico ALTER COLUMN FechaContratacion SET NOT NULL;
ALTER TABLE Tecnico ALTER COLUMN Salario SET NOT NULL;
ALTER TABLE Tecnico ALTER COLUMN AreaEspecialidad SET NOT NULL;

-- Para las tablas de telefonos y correos por subentidad
ALTER TABLE CajeroTelefono ADD CONSTRAINT pk_cajerotelefono PRIMARY KEY (rfc, telefono);
ALTER TABLE CajeroTelefono ALTER COLUMN telefono SET NOT NULL;
ALTER TABLE CajeroCorreo ADD CONSTRAINT pk_cajerocorreo PRIMARY KEY (rfc, correo);
ALTER TABLE CajeroCorreo ALTER COLUMN correo SET NOT NULL;

ALTER TABLE GerenteTelefono ADD CONSTRAINT pk_gerentetelefono PRIMARY KEY (rfc, telefono);
ALTER TABLE GerenteTelefono ALTER COLUMN telefono SET NOT NULL;
ALTER TABLE GerenteCorreo ADD CONSTRAINT pk_gerentecorreo PRIMARY KEY (rfc, correo);
ALTER TABLE GerenteCorreo ALTER COLUMN correo SET NOT NULL;

ALTER TABLE EncargadoDePremioTelefono ADD CONSTRAINT pk_encargadodepremiotelefono PRIMARY KEY (rfc, telefono);
ALTER TABLE EncargadoDePremioTelefono ALTER COLUMN telefono SET NOT NULL;
ALTER TABLE EncargadoDePremioCorreo ADD CONSTRAINT pk_encargadodepremiocorreo PRIMARY KEY (rfc, correo);
ALTER TABLE EncargadoDePremioCorreo ALTER COLUMN correo SET NOT NULL;

ALTER TABLE TecnicoTelefono ADD CONSTRAINT pk_tecnicotelefono PRIMARY KEY (rfc, telefono);
ALTER TABLE TecnicoTelefono ALTER COLUMN telefono SET NOT NULL;
ALTER TABLE TecnicoCorreo ADD CONSTRAINT pk_tecnicocorreo PRIMARY KEY (rfc, correo);
ALTER TABLE TecnicoCorreo ALTER COLUMN correo SET NOT NULL;

-- Para Certificacion_Tecnico
ALTER TABLE Certificacion_Tecnico ADD CONSTRAINT pk_certificacion_tecnico PRIMARY KEY (rfcTecnico, certificacion);
ALTER TABLE Certificacion_Tecnico ALTER COLUMN certificacion SET NOT NULL;

-- ====================================
-- Restricciones Referenciales
-- ====================================

-- Para Telefono_Cliente
ALTER TABLE Telefono_Cliente ADD CONSTRAINT fk_telefono_cliente FOREIGN KEY (idCliente) REFERENCES Cliente(idCliente);

-- Para Correo_Cliente
ALTER TABLE Correo_Cliente ADD CONSTRAINT fk_correo_cliente FOREIGN KEY (idCliente) REFERENCES Cliente(idCliente);

-- Para tarjeta
ALTER TABLE Tarjeta ADD CONSTRAINT fk_tarjeta_cliente FOREIGN KEY (idCliente) REFERENCES Cliente(idCliente);
ALTER TABLE Tarjeta ADD CONSTRAINT fk_tarjeta_cajero  FOREIGN KEY (rfc_cajero) REFERENCES Cajero(rfc);

-- Para Recarga
ALTER TABLE Recarga ADD CONSTRAINT fk_recarga_sucursal FOREIGN KEY (idSucursal) REFERENCES Sucursal(idSucursal);
ALTER TABLE Recarga ADD CONSTRAINT fk_recarga_tarjeta FOREIGN KEY (idCliente, idTarjeta) REFERENCES Tarjeta(idCliente, idTarjeta);
ALTER TABLE Recarga ADD CONSTRAINT fk_recarga_cajero FOREIGN KEY (rfc_cajero) REFERENCES Cajero(rfc);

-- Para Maquina
ALTER TABLE Maquina ADD CONSTRAINT fk_maquina_sucursal FOREIGN KEY (idSucursal) REFERENCES Sucursal(idSucursal);
ALTER TABLE Maquina ADD CONSTRAINT fk_maquina_juego FOREIGN KEY (idJuego) REFERENCES Juego(idJuego);

-- Para Partida
ALTER TABLE Partida ADD CONSTRAINT fk_partida_maquina FOREIGN KEY (idMaquina) REFERENCES Maquina(idMaquina);
ALTER TABLE Partida ADD CONSTRAINT fk_partida_tarjeta FOREIGN KEY (idCliente, idTarjeta) REFERENCES Tarjeta(idCliente, idTarjeta);

-- Para Canje
ALTER TABLE Canje ADD CONSTRAINT fk_canje_sucursal FOREIGN KEY (idSucursal) REFERENCES Sucursal(idSucursal);
ALTER TABLE Canje ADD CONSTRAINT fk_canje_cliente FOREIGN KEY (idCliente) REFERENCES Cliente(idCliente);
ALTER TABLE Canje ADD CONSTRAINT fk_canje_premio FOREIGN KEY (idPremio) REFERENCES Premio(idPremio);
ALTER TABLE Canje ADD CONSTRAINT fk_canje_encargado FOREIGN KEY (rfc_EncargadoDePremio) REFERENCES EncargadoDePremio(rfc);

-- Para Inventario
ALTER TABLE Inventario ADD CONSTRAINT fk_inventario_sucursal FOREIGN KEY (idSucursal) REFERENCES Sucursal(idSucursal);
ALTER TABLE Inventario ADD CONSTRAINT fk_inventario_premio FOREIGN KEY (idPremio) REFERENCES Premio(idPremio);

-- Para Mantenimiento
ALTER TABLE Mantenimiento ADD CONSTRAINT fk_mantenimiento_maquina FOREIGN KEY (idMaquina) REFERENCES Maquina(idMaquina);
ALTER TABLE Mantenimiento ADD CONSTRAINT fk_mantenimiento_tecnico FOREIGN KEY (rfc_Tecnico) REFERENCES Tecnico(rfc);

-- Para Gerente
ALTER TABLE Gerente ADD CONSTRAINT fk_gerente_sucursal FOREIGN KEY (idSucursal) REFERENCES Sucursal(idSucursal);

-- Para los telefonos y correos de cada subentidad
ALTER TABLE CajeroTelefono ADD CONSTRAINT fk_cajerotelefono_cajero FOREIGN KEY (rfc) REFERENCES Cajero(rfc);
ALTER TABLE CajeroCorreo ADD CONSTRAINT fk_cajerocorreo_cajero FOREIGN KEY (rfc) REFERENCES Cajero(rfc);

ALTER TABLE GerenteTelefono ADD CONSTRAINT fk_gerentetelefono_gerente FOREIGN KEY (rfc) REFERENCES Gerente(rfc);
ALTER TABLE GerenteCorreo ADD CONSTRAINT fk_gerentecorreo_gerente FOREIGN KEY (rfc) REFERENCES Gerente(rfc);

ALTER TABLE EncargadoDePremioTelefono ADD CONSTRAINT fk_encargadodepremiotelefono_encargado FOREIGN KEY (rfc) REFERENCES EncargadoDePremio(rfc);
ALTER TABLE EncargadoDePremioCorreo ADD CONSTRAINT fk_encargadodepremiocorreo_encargado FOREIGN KEY (rfc) REFERENCES EncargadoDePremio(rfc);

ALTER TABLE TecnicoTelefono ADD CONSTRAINT fk_tecnicotelefono_tecnico FOREIGN KEY (rfc) REFERENCES Tecnico(rfc);
ALTER TABLE TecnicoCorreo ADD CONSTRAINT fk_tecnicocorreo_tecnico FOREIGN KEY (rfc) REFERENCES Tecnico(rfc);

-- Para Certificacion_Tecnico
ALTER TABLE Certificacion_Tecnico ADD CONSTRAINT fk_certificacion_tecnico FOREIGN KEY (rfcTecnico) REFERENCES Tecnico(rfc);


-- Práctica 06: políticas de mantenimiento de llaves foráneas

-- Columnas de estatus para el borrado lógico.
ALTER TABLE Cliente ADD COLUMN Estatus varchar(20) NOT NULL DEFAULT 'Activo';
ALTER TABLE Tarjeta ADD COLUMN Estatus varchar(20) NOT NULL DEFAULT 'Activa';
ALTER TABLE Sucursal ADD COLUMN Estatus varchar(20) NOT NULL DEFAULT 'Activa';
ALTER TABLE Juego ADD COLUMN Estatus varchar(20) NOT NULL DEFAULT 'Activo';
ALTER TABLE Premio ADD COLUMN Estatus varchar(20) NOT NULL DEFAULT 'Activo';
ALTER TABLE Cajero ADD COLUMN Estatus varchar(20) NOT NULL DEFAULT 'Activo';
ALTER TABLE Gerente ADD COLUMN Estatus varchar(20) NOT NULL DEFAULT 'Activo';
ALTER TABLE EncargadoDePremio ADD COLUMN Estatus varchar(20) NOT NULL DEFAULT 'Activo';
ALTER TABLE Tecnico ADD COLUMN Estatus varchar(20) NOT NULL DEFAULT 'Activo';

-- La máquina reutiliza Estado como estatus lógico.
ALTER TABLE Maquina ALTER COLUMN Estado SET DEFAULT 'Activa';

-- Políticas de llaves foráneas.
-- Todas actualizan en cascada.
-- El borrado se restringe o se propaga según el tipo de dependencia.
ALTER TABLE Telefono_Cliente
  DROP CONSTRAINT fk_telefono_cliente,
  ADD CONSTRAINT fk_telefono_cliente
    FOREIGN KEY (idCliente) REFERENCES Cliente(idCliente)
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE Correo_Cliente
  DROP CONSTRAINT fk_correo_cliente,
  ADD CONSTRAINT fk_correo_cliente
    FOREIGN KEY (idCliente) REFERENCES Cliente(idCliente)
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE Tarjeta
  DROP CONSTRAINT fk_tarjeta_cliente,
  ADD CONSTRAINT fk_tarjeta_cliente
    FOREIGN KEY (idCliente) REFERENCES Cliente(idCliente)
    ON DELETE CASCADE ON UPDATE CASCADE,
  DROP CONSTRAINT fk_tarjeta_cajero,
  ADD CONSTRAINT fk_tarjeta_cajero
    FOREIGN KEY (rfc_cajero) REFERENCES Cajero(rfc)
    ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE Recarga
  DROP CONSTRAINT fk_recarga_sucursal,
  ADD CONSTRAINT fk_recarga_sucursal
    FOREIGN KEY (idSucursal) REFERENCES Sucursal(idSucursal)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  DROP CONSTRAINT fk_recarga_tarjeta,
  ADD CONSTRAINT fk_recarga_tarjeta
    FOREIGN KEY (idCliente, idTarjeta) REFERENCES Tarjeta(idCliente, idTarjeta)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  DROP CONSTRAINT fk_recarga_cajero,
  ADD CONSTRAINT fk_recarga_cajero
    FOREIGN KEY (rfc_cajero) REFERENCES Cajero(rfc)
    ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE Maquina
  DROP CONSTRAINT fk_maquina_sucursal,
  ADD CONSTRAINT fk_maquina_sucursal
    FOREIGN KEY (idSucursal) REFERENCES Sucursal(idSucursal)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  DROP CONSTRAINT fk_maquina_juego,
  ADD CONSTRAINT fk_maquina_juego
    FOREIGN KEY (idJuego) REFERENCES Juego(idJuego)
    ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE Partida
  DROP CONSTRAINT fk_partida_maquina,
  ADD CONSTRAINT fk_partida_maquina
    FOREIGN KEY (idMaquina) REFERENCES Maquina(idMaquina)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  DROP CONSTRAINT fk_partida_tarjeta,
  ADD CONSTRAINT fk_partida_tarjeta
    FOREIGN KEY (idCliente, idTarjeta) REFERENCES Tarjeta(idCliente, idTarjeta)
    ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE Canje
  DROP CONSTRAINT fk_canje_sucursal,
  ADD CONSTRAINT fk_canje_sucursal
    FOREIGN KEY (idSucursal) REFERENCES Sucursal(idSucursal)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  DROP CONSTRAINT fk_canje_cliente,
  ADD CONSTRAINT fk_canje_cliente
    FOREIGN KEY (idCliente) REFERENCES Cliente(idCliente)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  DROP CONSTRAINT fk_canje_premio,
  ADD CONSTRAINT fk_canje_premio
    FOREIGN KEY (idPremio) REFERENCES Premio(idPremio)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  DROP CONSTRAINT fk_canje_encargado,
  ADD CONSTRAINT fk_canje_encargado
    FOREIGN KEY (rfc_EncargadoDePremio) REFERENCES EncargadoDePremio(rfc)
    ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE Inventario
  DROP CONSTRAINT fk_inventario_sucursal,
  ADD CONSTRAINT fk_inventario_sucursal
    FOREIGN KEY (idSucursal) REFERENCES Sucursal(idSucursal)
    ON DELETE CASCADE ON UPDATE CASCADE,
  DROP CONSTRAINT fk_inventario_premio,
  ADD CONSTRAINT fk_inventario_premio
    FOREIGN KEY (idPremio) REFERENCES Premio(idPremio)
    ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE Mantenimiento
  DROP CONSTRAINT fk_mantenimiento_maquina,
  ADD CONSTRAINT fk_mantenimiento_maquina
    FOREIGN KEY (idMaquina) REFERENCES Maquina(idMaquina)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  DROP CONSTRAINT fk_mantenimiento_tecnico,
  ADD CONSTRAINT fk_mantenimiento_tecnico
    FOREIGN KEY (rfc_Tecnico) REFERENCES Tecnico(rfc)
    ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE Gerente
  DROP CONSTRAINT fk_gerente_sucursal,
  ADD CONSTRAINT fk_gerente_sucursal
    FOREIGN KEY (idSucursal) REFERENCES Sucursal(idSucursal)
    ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE CajeroTelefono
  DROP CONSTRAINT fk_cajerotelefono_cajero,
  ADD CONSTRAINT fk_cajerotelefono_cajero
    FOREIGN KEY (rfc) REFERENCES Cajero(rfc)
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE CajeroCorreo
  DROP CONSTRAINT fk_cajerocorreo_cajero,
  ADD CONSTRAINT fk_cajerocorreo_cajero
    FOREIGN KEY (rfc) REFERENCES Cajero(rfc)
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE GerenteTelefono
  DROP CONSTRAINT fk_gerentetelefono_gerente,
  ADD CONSTRAINT fk_gerentetelefono_gerente
    FOREIGN KEY (rfc) REFERENCES Gerente(rfc)
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE GerenteCorreo
  DROP CONSTRAINT fk_gerentecorreo_gerente,
  ADD CONSTRAINT fk_gerentecorreo_gerente
    FOREIGN KEY (rfc) REFERENCES Gerente(rfc)
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE EncargadoDePremioTelefono
  DROP CONSTRAINT fk_encargadodepremiotelefono_encargado,
  ADD CONSTRAINT fk_encargadodepremiotelefono_encargado
    FOREIGN KEY (rfc) REFERENCES EncargadoDePremio(rfc)
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE EncargadoDePremioCorreo
  DROP CONSTRAINT fk_encargadodepremiocorreo_encargado,
  ADD CONSTRAINT fk_encargadodepremiocorreo_encargado
    FOREIGN KEY (rfc) REFERENCES EncargadoDePremio(rfc)
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE TecnicoTelefono
  DROP CONSTRAINT fk_tecnicotelefono_tecnico,
  ADD CONSTRAINT fk_tecnicotelefono_tecnico
    FOREIGN KEY (rfc) REFERENCES Tecnico(rfc)
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE TecnicoCorreo
  DROP CONSTRAINT fk_tecnicocorreo_tecnico,
  ADD CONSTRAINT fk_tecnicocorreo_tecnico
    FOREIGN KEY (rfc) REFERENCES Tecnico(rfc)
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE Certificacion_Tecnico
  DROP CONSTRAINT fk_certificacion_tecnico,
  ADD CONSTRAINT fk_certificacion_tecnico
    FOREIGN KEY (rfcTecnico) REFERENCES Tecnico(rfc)
    ON DELETE CASCADE ON UPDATE CASCADE;
-- ============================================================
-- Comentarios de tablas, columnas y restricciones (COMMENT ON)
-- ============================================================

COMMENT ON TABLE Cliente IS 'Clientes registrados en el sistema.';
COMMENT ON TABLE Telefono_Cliente IS 'Teléfonos de contacto de los clientes.';
COMMENT ON TABLE Correo_Cliente IS 'Correos electrónicos de los clientes.';
COMMENT ON TABLE Tarjeta IS 'Tarjetas de cliente asociadas a un saldo.';
COMMENT ON TABLE Recarga IS 'Recargas de saldo realizadas por los clientes.';
COMMENT ON TABLE Sucursal IS 'Sucursales del negocio.';
COMMENT ON TABLE Maquina IS 'Máquinas de juego instaladas en las sucursales.';
COMMENT ON TABLE Juego IS 'Catálogo de juegos disponibles.';
COMMENT ON TABLE Partida IS 'Partidas jugadas por los clientes.';
COMMENT ON TABLE Canje IS 'Canjes de puntos por premios.';
COMMENT ON TABLE Premio IS 'Catálogo de premios canjeables.';
COMMENT ON TABLE Inventario IS 'Inventario de premios por sucursal.';
COMMENT ON TABLE Mantenimiento IS 'Mantenimientos realizados a las máquinas.';
COMMENT ON TABLE Cajero IS 'Empleados con rol de cajero.';
COMMENT ON TABLE Gerente IS 'Empleados con rol de gerente.';
COMMENT ON TABLE EncargadoDePremio IS 'Empleados encargados de entregar premios.';
COMMENT ON TABLE Tecnico IS 'Empleados con rol de técnico.';
COMMENT ON TABLE CajeroTelefono IS 'Teléfonos de los cajeros.';
COMMENT ON TABLE CajeroCorreo IS 'Correos de los cajeros.';
COMMENT ON TABLE GerenteTelefono IS 'Teléfonos de los gerentes.';
COMMENT ON TABLE GerenteCorreo IS 'Correos de los gerentes.';
COMMENT ON TABLE EncargadoDePremioTelefono IS 'Teléfonos de los encargados de premios.';
COMMENT ON TABLE EncargadoDePremioCorreo IS 'Correos de los encargados de premios.';
COMMENT ON TABLE TecnicoTelefono IS 'Teléfonos de los técnicos.';
COMMENT ON TABLE TecnicoCorreo IS 'Correos de los técnicos.';
COMMENT ON TABLE Certificacion_Tecnico IS 'Certificaciones de los técnicos.';

COMMENT ON COLUMN Cliente.idCliente IS 'Identificador del cliente.';
COMMENT ON COLUMN Cliente.Nombre IS 'Nombre del cliente.';
COMMENT ON COLUMN Cliente.Paterno IS 'Apellido paterno.';
COMMENT ON COLUMN Cliente.Materno IS 'Apellido materno.';
COMMENT ON COLUMN Cliente.FechaNacimiento IS 'Fecha de nacimiento.';
COMMENT ON COLUMN Cliente.Sexo IS 'Sexo del cliente.';
COMMENT ON COLUMN Cliente.Estatus IS 'Estado lógico del cliente: Activo, Inactivo o Bloqueado.';
COMMENT ON COLUMN Telefono_Cliente.idCliente IS 'Identificador del cliente.';
COMMENT ON COLUMN Telefono_Cliente.telefono IS 'Número telefónico.';
COMMENT ON COLUMN Correo_Cliente.idCliente IS 'Identificador del cliente.';
COMMENT ON COLUMN Correo_Cliente.correo IS 'Correo electrónico.';
COMMENT ON COLUMN Tarjeta.idCliente IS 'Identificador del cliente.';
COMMENT ON COLUMN Tarjeta.idTarjeta IS 'Identificador de la tarjeta del cliente.';
COMMENT ON COLUMN Tarjeta.Saldo IS 'Saldo disponible en la tarjeta.';
COMMENT ON COLUMN Tarjeta.rfc_cajero IS 'RFC del cajero que emitió la tarjeta.';
COMMENT ON COLUMN Tarjeta.Estatus IS 'Estado lógico de la tarjeta: Activa, Bloqueada o Cancelada.';
COMMENT ON COLUMN Recarga.idRecarga IS 'Identificador de la recarga.';
COMMENT ON COLUMN Recarga.idSucursal IS 'Identificador de la sucursal.';
COMMENT ON COLUMN Recarga.idCliente IS 'Identificador del cliente.';
COMMENT ON COLUMN Recarga.idTarjeta IS 'Identificador de la tarjeta del cliente.';
COMMENT ON COLUMN Recarga.rfc_cajero IS 'RFC del cajero que realizó la operación.';
COMMENT ON COLUMN Recarga.fecha IS 'Fecha de la recarga.';
COMMENT ON COLUMN Recarga.hora IS 'Hora de la recarga.';
COMMENT ON COLUMN Recarga.MontoAbonar IS 'Monto abonado en la recarga.';
COMMENT ON COLUMN Recarga.MetodoPago IS 'Método de pago utilizado.';
COMMENT ON COLUMN Sucursal.idSucursal IS 'Identificador de la sucursal.';
COMMENT ON COLUMN Sucursal.Nombre IS 'Nombre de la sucursal.';
COMMENT ON COLUMN Sucursal.Horario IS 'Horario de atención de la sucursal.';
COMMENT ON COLUMN Sucursal.Telefono IS 'Teléfono de la sucursal.';
COMMENT ON COLUMN Sucursal.Calle IS 'Calle de la dirección de la sucursal.';
COMMENT ON COLUMN Sucursal.NumExterior IS 'Número exterior de la dirección.';
COMMENT ON COLUMN Sucursal.NumInterior IS 'Número interior de la dirección.';
COMMENT ON COLUMN Sucursal.Colonia IS 'Colonia de la dirección.';
COMMENT ON COLUMN Sucursal.Estado IS 'Estado de la República donde se ubica la sucursal.';
COMMENT ON COLUMN Sucursal.Estatus IS 'Estado lógico de la sucursal: Activa, Inactiva o Cerrada.';
COMMENT ON COLUMN Maquina.idMaquina IS 'Identificador de la máquina.';
COMMENT ON COLUMN Maquina.idSucursal IS 'Identificador de la sucursal.';
COMMENT ON COLUMN Maquina.idJuego IS 'Identificador del juego.';
COMMENT ON COLUMN Maquina.Estado IS 'Estado operativo de la máquina: Activa, Mantenimiento o Baja.';
COMMENT ON COLUMN Juego.idJuego IS 'Identificador del juego.';
COMMENT ON COLUMN Juego.Nombre IS 'Nombre del juego.';
COMMENT ON COLUMN Juego.Tipo IS 'Tipo de juego.';
COMMENT ON COLUMN Juego.Costo IS 'Costo del juego.';
COMMENT ON COLUMN Juego.Estatus IS 'Estado lógico del juego: Activo, Descontinuado o Archivado.';
COMMENT ON COLUMN Partida.idPartida IS 'Identificador de la partida.';
COMMENT ON COLUMN Partida.idMaquina IS 'Identificador de la máquina.';
COMMENT ON COLUMN Partida.idCliente IS 'Identificador del cliente.';
COMMENT ON COLUMN Partida.idTarjeta IS 'Identificador de la tarjeta del cliente.';
COMMENT ON COLUMN Partida.fecha IS 'Fecha de la partida.';
COMMENT ON COLUMN Partida.hora IS 'Hora de la partida.';
COMMENT ON COLUMN Partida.Puntaje IS 'Puntaje obtenido en la partida.';
COMMENT ON COLUMN Partida.PuntosGanados IS 'Puntos ganados en la partida.';
COMMENT ON COLUMN Canje.idCanje IS 'Identificador del canje.';
COMMENT ON COLUMN Canje.idSucursal IS 'Identificador de la sucursal.';
COMMENT ON COLUMN Canje.idCliente IS 'Identificador del cliente.';
COMMENT ON COLUMN Canje.idPremio IS 'Identificador del premio.';
COMMENT ON COLUMN Canje.rfc_EncargadoDePremio IS 'RFC del encargado que entregó el premio.';
COMMENT ON COLUMN Canje.fecha IS 'Fecha del canje.';
COMMENT ON COLUMN Canje.hora IS 'Hora del canje.';
COMMENT ON COLUMN Canje.PuntosUtilizados IS 'Puntos utilizados en el canje.';
COMMENT ON COLUMN Canje.CantidadPremiosObtenidos IS 'Cantidad de premios obtenidos en el canje.';
COMMENT ON COLUMN Premio.idPremio IS 'Identificador del premio.';
COMMENT ON COLUMN Premio.PuntosNecesarios IS 'Puntos necesarios para canjear el premio.';
COMMENT ON COLUMN Premio.ValorAprox IS 'Valor aproximado del premio.';
COMMENT ON COLUMN Premio.RangoEdad IS 'Rango de edad recomendado para el premio.';
COMMENT ON COLUMN Premio.Categoria IS 'Categoría del premio.';
COMMENT ON COLUMN Premio.Nombre IS 'Nombre del premio.';
COMMENT ON COLUMN Premio.Estatus IS 'Estado lógico del premio: Activo, Descontinuado o Archivado.';
COMMENT ON COLUMN Inventario.idSucursal IS 'Identificador de la sucursal.';
COMMENT ON COLUMN Inventario.idArticulo IS 'Identificador del artículo en inventario.';
COMMENT ON COLUMN Inventario.idPremio IS 'Identificador del premio.';
COMMENT ON COLUMN Inventario.CantidadDisponible IS 'Cantidad disponible en inventario.';
COMMENT ON COLUMN Mantenimiento.idMaquina IS 'Identificador de la máquina.';
COMMENT ON COLUMN Mantenimiento.idMantenimiento IS 'Identificador del mantenimiento.';
COMMENT ON COLUMN Mantenimiento.fecha IS 'Fecha del mantenimiento.';
COMMENT ON COLUMN Mantenimiento.Tipo IS 'Tipo de mantenimiento realizado.';
COMMENT ON COLUMN Mantenimiento.DescripcionProblema IS 'Descripción del problema atendido en el mantenimiento.';
COMMENT ON COLUMN Mantenimiento.rfc_Tecnico IS 'RFC del técnico que realizó el mantenimiento.';
COMMENT ON COLUMN Cajero.rfc IS 'RFC del empleado.';
COMMENT ON COLUMN Cajero.CURP IS 'CURP del empleado.';
COMMENT ON COLUMN Cajero.Nombre IS 'Nombre del cajero.';
COMMENT ON COLUMN Cajero.Paterno IS 'Apellido paterno.';
COMMENT ON COLUMN Cajero.Materno IS 'Apellido materno.';
COMMENT ON COLUMN Cajero.FechaNacimiento IS 'Fecha de nacimiento.';
COMMENT ON COLUMN Cajero.FechaContratacion IS 'Fecha de contratación del empleado.';
COMMENT ON COLUMN Cajero.Salario IS 'Salario del empleado.';
COMMENT ON COLUMN Cajero.HorarioTrabajo IS 'Horario de trabajo del empleado.';
COMMENT ON COLUMN Cajero.Estatus IS 'Estado lógico del cajero: Activo, Inactivo o Baja.';
COMMENT ON COLUMN Gerente.rfc IS 'RFC del empleado.';
COMMENT ON COLUMN Gerente.CURP IS 'CURP del empleado.';
COMMENT ON COLUMN Gerente.Nombre IS 'Nombre del gerente.';
COMMENT ON COLUMN Gerente.Paterno IS 'Apellido paterno.';
COMMENT ON COLUMN Gerente.Materno IS 'Apellido materno.';
COMMENT ON COLUMN Gerente.FechaNacimiento IS 'Fecha de nacimiento.';
COMMENT ON COLUMN Gerente.FechaContratacion IS 'Fecha de contratación del empleado.';
COMMENT ON COLUMN Gerente.Salario IS 'Salario del empleado.';
COMMENT ON COLUMN Gerente.idSucursal IS 'Identificador de la sucursal asignada al gerente.';
COMMENT ON COLUMN Gerente.CedulaProfesional IS 'Cédula profesional del gerente.';
COMMENT ON COLUMN Gerente.Estatus IS 'Estado lógico del gerente: Activo, Inactivo o Baja.';
COMMENT ON COLUMN EncargadoDePremio.rfc IS 'RFC del empleado.';
COMMENT ON COLUMN EncargadoDePremio.CURP IS 'CURP del empleado.';
COMMENT ON COLUMN EncargadoDePremio.Nombre IS 'Nombre del encargado de premios.';
COMMENT ON COLUMN EncargadoDePremio.Paterno IS 'Apellido paterno.';
COMMENT ON COLUMN EncargadoDePremio.Materno IS 'Apellido materno.';
COMMENT ON COLUMN EncargadoDePremio.FechaNacimiento IS 'Fecha de nacimiento.';
COMMENT ON COLUMN EncargadoDePremio.FechaContratacion IS 'Fecha de contratación del empleado.';
COMMENT ON COLUMN EncargadoDePremio.Salario IS 'Salario del empleado.';
COMMENT ON COLUMN EncargadoDePremio.HorarioTrabajo IS 'Horario de trabajo del empleado.';
COMMENT ON COLUMN EncargadoDePremio.Estatus IS 'Estado lógico del encargado: Activo, Inactivo o Baja.';
COMMENT ON COLUMN Tecnico.rfc IS 'RFC del empleado.';
COMMENT ON COLUMN Tecnico.CURP IS 'CURP del empleado.';
COMMENT ON COLUMN Tecnico.Nombre IS 'Nombre del técnico.';
COMMENT ON COLUMN Tecnico.Paterno IS 'Apellido paterno.';
COMMENT ON COLUMN Tecnico.Materno IS 'Apellido materno.';
COMMENT ON COLUMN Tecnico.FechaNacimiento IS 'Fecha de nacimiento.';
COMMENT ON COLUMN Tecnico.FechaContratacion IS 'Fecha de contratación del empleado.';
COMMENT ON COLUMN Tecnico.Salario IS 'Salario del empleado.';
COMMENT ON COLUMN Tecnico.AreaEspecialidad IS 'Área de especialidad del técnico.';
COMMENT ON COLUMN Tecnico.Estatus IS 'Estado lógico del técnico: Activo, Inactivo o Baja.';
COMMENT ON COLUMN CajeroTelefono.rfc IS 'RFC del cajero.';
COMMENT ON COLUMN CajeroTelefono.telefono IS 'Número telefónico.';
COMMENT ON COLUMN CajeroCorreo.rfc IS 'RFC del cajero.';
COMMENT ON COLUMN CajeroCorreo.correo IS 'Correo electrónico.';
COMMENT ON COLUMN GerenteTelefono.rfc IS 'RFC del gerente.';
COMMENT ON COLUMN GerenteTelefono.telefono IS 'Número telefónico.';
COMMENT ON COLUMN GerenteCorreo.rfc IS 'RFC del gerente.';
COMMENT ON COLUMN GerenteCorreo.correo IS 'Correo electrónico.';
COMMENT ON COLUMN EncargadoDePremioTelefono.rfc IS 'RFC del encargado de premios.';
COMMENT ON COLUMN EncargadoDePremioTelefono.telefono IS 'Número telefónico.';
COMMENT ON COLUMN EncargadoDePremioCorreo.rfc IS 'RFC del encargado de premios.';
COMMENT ON COLUMN EncargadoDePremioCorreo.correo IS 'Correo electrónico.';
COMMENT ON COLUMN TecnicoTelefono.rfc IS 'RFC del técnico.';
COMMENT ON COLUMN TecnicoTelefono.telefono IS 'Número telefónico.';
COMMENT ON COLUMN TecnicoCorreo.rfc IS 'RFC del técnico.';
COMMENT ON COLUMN TecnicoCorreo.correo IS 'Correo electrónico.';
COMMENT ON COLUMN Certificacion_Tecnico.rfcTecnico IS 'RFC del técnico certificado.';
COMMENT ON COLUMN Certificacion_Tecnico.certificacion IS 'Certificación obtenida por el técnico.';

COMMENT ON CONSTRAINT pk_cliente ON Cliente IS 'Llave primaria de la tabla Cliente.';
COMMENT ON CONSTRAINT pk_telefono_cliente ON Telefono_Cliente IS 'Llave primaria de la tabla Telefono_Cliente.';
COMMENT ON CONSTRAINT pk_correo_cliente ON Correo_Cliente IS 'Llave primaria de la tabla Correo_Cliente.';
COMMENT ON CONSTRAINT pk_tarjeta ON Tarjeta IS 'Llave primaria de la tabla Tarjeta.';
COMMENT ON CONSTRAINT pk_recarga ON Recarga IS 'Llave primaria de la tabla Recarga.';
COMMENT ON CONSTRAINT pk_sucursal ON Sucursal IS 'Llave primaria de la tabla Sucursal.';
COMMENT ON CONSTRAINT pk_maquina ON Maquina IS 'Llave primaria de la tabla Maquina.';
COMMENT ON CONSTRAINT pk_juego ON Juego IS 'Llave primaria de la tabla Juego.';
COMMENT ON CONSTRAINT pk_partida ON Partida IS 'Llave primaria de la tabla Partida.';
COMMENT ON CONSTRAINT pk_canje ON Canje IS 'Llave primaria de la tabla Canje.';
COMMENT ON CONSTRAINT pk_premio ON Premio IS 'Llave primaria de la tabla Premio.';
COMMENT ON CONSTRAINT pk_inventario ON Inventario IS 'Llave primaria de la tabla Inventario.';
COMMENT ON CONSTRAINT pk_mantenimiento ON Mantenimiento IS 'Llave primaria de la tabla Mantenimiento.';
COMMENT ON CONSTRAINT pk_cajero ON Cajero IS 'Llave primaria de la tabla Cajero.';
COMMENT ON CONSTRAINT pk_gerente ON Gerente IS 'Llave primaria de la tabla Gerente.';
COMMENT ON CONSTRAINT uq_gerente_sucursal ON Gerente IS 'Restricción de unicidad de la tabla Gerente.';
COMMENT ON CONSTRAINT pk_encargadodepremio ON EncargadoDePremio IS 'Llave primaria de la tabla EncargadoDePremio.';
COMMENT ON CONSTRAINT pk_tecnico ON Tecnico IS 'Llave primaria de la tabla Tecnico.';
COMMENT ON CONSTRAINT pk_cajerotelefono ON CajeroTelefono IS 'Llave primaria de la tabla CajeroTelefono.';
COMMENT ON CONSTRAINT pk_cajerocorreo ON CajeroCorreo IS 'Llave primaria de la tabla CajeroCorreo.';
COMMENT ON CONSTRAINT pk_gerentetelefono ON GerenteTelefono IS 'Llave primaria de la tabla GerenteTelefono.';
COMMENT ON CONSTRAINT pk_gerentecorreo ON GerenteCorreo IS 'Llave primaria de la tabla GerenteCorreo.';
COMMENT ON CONSTRAINT pk_encargadodepremiotelefono ON EncargadoDePremioTelefono IS 'Llave primaria de la tabla EncargadoDePremioTelefono.';
COMMENT ON CONSTRAINT pk_encargadodepremiocorreo ON EncargadoDePremioCorreo IS 'Llave primaria de la tabla EncargadoDePremioCorreo.';
COMMENT ON CONSTRAINT pk_tecnicotelefono ON TecnicoTelefono IS 'Llave primaria de la tabla TecnicoTelefono.';
COMMENT ON CONSTRAINT pk_tecnicocorreo ON TecnicoCorreo IS 'Llave primaria de la tabla TecnicoCorreo.';
COMMENT ON CONSTRAINT pk_certificacion_tecnico ON Certificacion_Tecnico IS 'Llave primaria de la tabla Certificacion_Tecnico.';
COMMENT ON CONSTRAINT fk_telefono_cliente ON Telefono_Cliente IS 'Llave foránea de Telefono_Cliente hacia Cliente (ON DELETE CASCADE ON UPDATE CASCADE).';
COMMENT ON CONSTRAINT fk_correo_cliente ON Correo_Cliente IS 'Llave foránea de Correo_Cliente hacia Cliente (ON DELETE CASCADE ON UPDATE CASCADE).';
COMMENT ON CONSTRAINT fk_tarjeta_cliente ON Tarjeta IS 'Llave foránea de Tarjeta hacia Cliente (ON DELETE CASCADE ON UPDATE CASCADE).';
COMMENT ON CONSTRAINT fk_tarjeta_cajero ON Tarjeta IS 'Llave foránea de Tarjeta hacia Cajero (ON DELETE RESTRICT ON UPDATE CASCADE).';
COMMENT ON CONSTRAINT fk_recarga_sucursal ON Recarga IS 'Llave foránea de Recarga hacia Sucursal (ON DELETE RESTRICT ON UPDATE CASCADE).';
COMMENT ON CONSTRAINT fk_recarga_tarjeta ON Recarga IS 'Llave foránea de Recarga hacia Tarjeta (ON DELETE RESTRICT ON UPDATE CASCADE).';
COMMENT ON CONSTRAINT fk_recarga_cajero ON Recarga IS 'Llave foránea de Recarga hacia Cajero (ON DELETE RESTRICT ON UPDATE CASCADE).';
COMMENT ON CONSTRAINT fk_maquina_sucursal ON Maquina IS 'Llave foránea de Maquina hacia Sucursal (ON DELETE RESTRICT ON UPDATE CASCADE).';
COMMENT ON CONSTRAINT fk_maquina_juego ON Maquina IS 'Llave foránea de Maquina hacia Juego (ON DELETE RESTRICT ON UPDATE CASCADE).';
COMMENT ON CONSTRAINT fk_partida_maquina ON Partida IS 'Llave foránea de Partida hacia Maquina (ON DELETE RESTRICT ON UPDATE CASCADE).';
COMMENT ON CONSTRAINT fk_partida_tarjeta ON Partida IS 'Llave foránea de Partida hacia Tarjeta (ON DELETE RESTRICT ON UPDATE CASCADE).';
COMMENT ON CONSTRAINT fk_canje_sucursal ON Canje IS 'Llave foránea de Canje hacia Sucursal (ON DELETE RESTRICT ON UPDATE CASCADE).';
COMMENT ON CONSTRAINT fk_canje_cliente ON Canje IS 'Llave foránea de Canje hacia Cliente (ON DELETE RESTRICT ON UPDATE CASCADE).';
COMMENT ON CONSTRAINT fk_canje_premio ON Canje IS 'Llave foránea de Canje hacia Premio (ON DELETE RESTRICT ON UPDATE CASCADE).';
COMMENT ON CONSTRAINT fk_canje_encargado ON Canje IS 'Llave foránea de Canje hacia EncargadoDePremio (ON DELETE RESTRICT ON UPDATE CASCADE).';
COMMENT ON CONSTRAINT fk_inventario_sucursal ON Inventario IS 'Llave foránea de Inventario hacia Sucursal (ON DELETE CASCADE ON UPDATE CASCADE).';
COMMENT ON CONSTRAINT fk_inventario_premio ON Inventario IS 'Llave foránea de Inventario hacia Premio (ON DELETE RESTRICT ON UPDATE CASCADE).';
COMMENT ON CONSTRAINT fk_mantenimiento_maquina ON Mantenimiento IS 'Llave foránea de Mantenimiento hacia Maquina (ON DELETE RESTRICT ON UPDATE CASCADE).';
COMMENT ON CONSTRAINT fk_mantenimiento_tecnico ON Mantenimiento IS 'Llave foránea de Mantenimiento hacia Tecnico (ON DELETE RESTRICT ON UPDATE CASCADE).';
COMMENT ON CONSTRAINT fk_gerente_sucursal ON Gerente IS 'Llave foránea de Gerente hacia Sucursal (ON DELETE RESTRICT ON UPDATE CASCADE).';
COMMENT ON CONSTRAINT fk_cajerotelefono_cajero ON CajeroTelefono IS 'Llave foránea de CajeroTelefono hacia Cajero (ON DELETE CASCADE ON UPDATE CASCADE).';
COMMENT ON CONSTRAINT fk_cajerocorreo_cajero ON CajeroCorreo IS 'Llave foránea de CajeroCorreo hacia Cajero (ON DELETE CASCADE ON UPDATE CASCADE).';
COMMENT ON CONSTRAINT fk_gerentetelefono_gerente ON GerenteTelefono IS 'Llave foránea de GerenteTelefono hacia Gerente (ON DELETE CASCADE ON UPDATE CASCADE).';
COMMENT ON CONSTRAINT fk_gerentecorreo_gerente ON GerenteCorreo IS 'Llave foránea de GerenteCorreo hacia Gerente (ON DELETE CASCADE ON UPDATE CASCADE).';
COMMENT ON CONSTRAINT fk_encargadodepremiotelefono_encargado ON EncargadoDePremioTelefono IS 'Llave foránea de EncargadoDePremioTelefono hacia EncargadoDePremio (ON DELETE CASCADE ON UPDATE CASCADE).';
COMMENT ON CONSTRAINT fk_encargadodepremiocorreo_encargado ON EncargadoDePremioCorreo IS 'Llave foránea de EncargadoDePremioCorreo hacia EncargadoDePremio (ON DELETE CASCADE ON UPDATE CASCADE).';
COMMENT ON CONSTRAINT fk_tecnicotelefono_tecnico ON TecnicoTelefono IS 'Llave foránea de TecnicoTelefono hacia Tecnico (ON DELETE CASCADE ON UPDATE CASCADE).';
COMMENT ON CONSTRAINT fk_tecnicocorreo_tecnico ON TecnicoCorreo IS 'Llave foránea de TecnicoCorreo hacia Tecnico (ON DELETE CASCADE ON UPDATE CASCADE).';
COMMENT ON CONSTRAINT fk_certificacion_tecnico ON Certificacion_Tecnico IS 'Llave foránea de Certificacion_Tecnico hacia Tecnico (ON DELETE CASCADE ON UPDATE CASCADE).';
