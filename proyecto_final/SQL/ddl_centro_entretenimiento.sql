-- Proyecto final: Centro de Entretenimiento Familiar (PuellaGame)
-- Archivo: ddl_centro_entretenimiento.sql
-- Esquema de la base de datos: tablas, restricciones, comentarios y vistas.
-- Orden recomendado: ddl -> dml -> progdb -> dql.
--

-- Tablas de entidades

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
    RangoEdad varchar(20),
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

-- Especializacion total disjunta de Empleado: cada subentidad
-- absorbe los atributos comunes de la superentidad.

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

-- Restricciones de entidad y dominio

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

-- Modificacion para borrado logico
ALTER TABLE Cliente ADD COLUMN Estatus varchar(20) DEFAULT 'Activo' NOT NULL;
ALTER TABLE Tarjeta ADD COLUMN Estatus varchar(20) DEFAULT 'Activa' NOT NULL;
ALTER TABLE Sucursal ADD COLUMN Estatus varchar(20) DEFAULT 'Activa' NOT NULL;
ALTER TABLE Juego ADD COLUMN Estatus varchar(20) DEFAULT 'Activo' NOT NULL;
ALTER TABLE Premio ADD COLUMN Estatus varchar(20) DEFAULT 'Activo' NOT NULL;
ALTER TABLE Cajero ADD COLUMN Estatus varchar(20) DEFAULT 'Activo' NOT NULL;
ALTER TABLE Gerente ADD COLUMN Estatus varchar(20) DEFAULT 'Activo' NOT NULL;
ALTER TABLE EncargadoDePremio ADD COLUMN Estatus varchar(20) DEFAULT 'Activo' NOT NULL;
ALTER TABLE Tecnico ADD COLUMN Estatus varchar(20) DEFAULT 'Activo' NOT NULL;

-- Restricciones de dominio

-- Cliente
ALTER TABLE Cliente ADD CONSTRAINT ck_cliente_nombre CHECK (Nombre <> '');
ALTER TABLE Cliente ADD CONSTRAINT ck_cliente_paterno CHECK (Paterno <> '');
ALTER TABLE Cliente ADD CONSTRAINT ck_cliente_sexo CHECK (Sexo IN ('femenino', 'masculino', 'no binario'));
ALTER TABLE Cliente ADD CONSTRAINT ck_cliente_estatus CHECK (Estatus IN ('Activo', 'Inactivo', 'Bloqueado'));

-- Telefonos y correos de clientes
ALTER TABLE Telefono_Cliente ADD CONSTRAINT ck_telefono_cliente CHECK (telefono <> '');
ALTER TABLE Correo_Cliente ADD CONSTRAINT ck_correo_cliente CHECK (correo <> '');

-- Tarjeta
ALTER TABLE Tarjeta ADD CONSTRAINT ck_tarjeta_saldo CHECK (Saldo >= 0);
ALTER TABLE Tarjeta ADD CONSTRAINT ck_tarjeta_estatus CHECK (Estatus IN ('Activa', 'Bloqueada', 'Cancelada'));

-- Recarga
ALTER TABLE Recarga ADD CONSTRAINT ck_recarga_monto CHECK (MontoAbonar > 0);
ALTER TABLE Recarga ADD CONSTRAINT ck_recarga_metodo CHECK (
    MetodoPago IN ('Efectivo', 'Tarjeta Debito', 'Tarjeta Credito', 'Paypal')
);

-- Sucursal
ALTER TABLE Sucursal ADD CONSTRAINT ck_sucursal_campos CHECK (
    Nombre <> '' AND Horario <> '' AND Telefono <> ''
    AND Calle <> '' AND NumExterior <> '' AND NumInterior <> ''
    AND Colonia <> '' AND Estado <> ''
);
ALTER TABLE Sucursal ADD CONSTRAINT ck_sucursal_estatus CHECK (Estatus IN ('Activa', 'Inactiva', 'Cerrada'));

-- Maquina
ALTER TABLE Maquina ADD CONSTRAINT ck_maquina_estado CHECK (Estado IN ('Activa', 'Mantenimiento', 'Baja'));

-- Juego
ALTER TABLE Juego ADD CONSTRAINT ck_juego_nombre CHECK (Nombre <> '');
ALTER TABLE Juego ADD CONSTRAINT ck_juego_tipo CHECK (Tipo IN ('destreza', 'velocidad', 'disparos', 'ritmo'));
ALTER TABLE Juego ADD CONSTRAINT ck_juego_costo CHECK (Costo > 0 AND MOD(Costo, 10) = 0);
ALTER TABLE Juego ADD CONSTRAINT ck_juego_estatus CHECK (Estatus IN ('Activo', 'Descontinuado', 'Archivado'));

-- Partida
ALTER TABLE Partida ADD CONSTRAINT ck_partida_puntaje CHECK (Puntaje >= 0 AND PuntosGanados >= 0);

-- Canje
ALTER TABLE Canje ADD CONSTRAINT ck_canje_puntos CHECK (PuntosUtilizados > 0);

-- Premio
ALTER TABLE Premio ADD CONSTRAINT ck_premio_puntos CHECK (PuntosNecesarios >= 20 AND ValorAprox >= 0);
ALTER TABLE Premio ADD CONSTRAINT ck_premio_rango CHECK (RangoEdad IN ('3-12 Infantil', '13-17 Juvenil', '18+ Adulto'));
ALTER TABLE Premio ADD CONSTRAINT ck_premio_categoria CHECK (Categoria IN ('Bajo', 'Medio', 'Grande'));
ALTER TABLE Premio ADD CONSTRAINT ck_premio_categoria_puntos CHECK (
    (Categoria = 'Bajo' AND PuntosNecesarios BETWEEN 20 AND 1000)
    OR (Categoria = 'Medio' AND PuntosNecesarios BETWEEN 1001 AND 3999)
    OR (Categoria = 'Grande' AND PuntosNecesarios >= 4000)
);
ALTER TABLE Premio ADD CONSTRAINT ck_premio_nombre CHECK (Nombre <> '');
ALTER TABLE Premio ADD CONSTRAINT ck_premio_estatus CHECK (Estatus IN ('Activo', 'Descontinuado', 'Archivado'));

-- Inventario
ALTER TABLE Inventario ADD CONSTRAINT ck_inventario_cantidad CHECK (CantidadDisponible >= 0);

-- Mantenimiento
ALTER TABLE Mantenimiento ADD CONSTRAINT ck_mantenimiento_campos CHECK (
    Tipo <> '' AND DescripcionProblema <> ''
);

-- Empleados
ALTER TABLE Cajero ADD CONSTRAINT ck_cajero_campos CHECK (
    rfc <> '' AND CURP <> '' AND Nombre <> ''
    AND Paterno <> '' AND HorarioTrabajo <> ''
);
ALTER TABLE Cajero ADD CONSTRAINT ck_cajero_salario CHECK (Salario > 0);
ALTER TABLE Cajero ADD CONSTRAINT ck_cajero_estatus CHECK (Estatus IN ('Activo', 'Inactivo', 'Baja'));

ALTER TABLE Gerente ADD CONSTRAINT ck_gerente_campos CHECK (
    rfc <> '' AND CURP <> '' AND Nombre <> ''
    AND Paterno <> '' AND CedulaProfesional <> ''
);
ALTER TABLE Gerente ADD CONSTRAINT ck_gerente_salario CHECK (Salario > 0);
ALTER TABLE Gerente ADD CONSTRAINT ck_gerente_estatus CHECK (Estatus IN ('Activo', 'Inactivo', 'Baja'));

ALTER TABLE EncargadoDePremio ADD CONSTRAINT ck_encargado_campos CHECK (
    rfc <> '' AND CURP <> '' AND Nombre <> ''
    AND Paterno <> '' AND HorarioTrabajo <> ''
);
ALTER TABLE EncargadoDePremio ADD CONSTRAINT ck_encargado_salario CHECK (Salario > 0);
ALTER TABLE EncargadoDePremio ADD CONSTRAINT ck_encargado_estatus CHECK (Estatus IN ('Activo', 'Inactivo', 'Baja'));

ALTER TABLE Tecnico ADD CONSTRAINT ck_tecnico_campos CHECK (
    rfc <> '' AND CURP <> '' AND Nombre <> ''
    AND Paterno <> '' AND AreaEspecialidad <> ''
);
ALTER TABLE Tecnico ADD CONSTRAINT ck_tecnico_salario CHECK (Salario > 0);
ALTER TABLE Tecnico ADD CONSTRAINT ck_tecnico_estatus CHECK (Estatus IN ('Activo', 'Inactivo', 'Baja'));

-- Contactos de empleados
ALTER TABLE CajeroTelefono ADD CONSTRAINT ck_cajerotelefono CHECK (telefono <> '');
ALTER TABLE CajeroCorreo ADD CONSTRAINT ck_cajerocorreo CHECK (correo <> '');
ALTER TABLE GerenteTelefono ADD CONSTRAINT ck_gerentetelefono CHECK (telefono <> '');
ALTER TABLE GerenteCorreo ADD CONSTRAINT ck_gerentecorreo CHECK (correo <> '');
ALTER TABLE EncargadoDePremioTelefono ADD CONSTRAINT ck_encargadotelefono CHECK (telefono <> '');
ALTER TABLE EncargadoDePremioCorreo ADD CONSTRAINT ck_encargadocorreo CHECK (correo <> '');
ALTER TABLE TecnicoTelefono ADD CONSTRAINT ck_tecnicotelefono CHECK (telefono <> '');
ALTER TABLE TecnicoCorreo ADD CONSTRAINT ck_tecnicocorreo CHECK (correo <> '');

-- Certificacion
ALTER TABLE Certificacion_Tecnico ADD CONSTRAINT ck_certificacion CHECK (certificacion <> '');

-- Restricciones referenciales con politica de mantenimiento

-- Dependencias existenciales (CASCADE)

-- Para Telefono_Cliente
ALTER TABLE Telefono_Cliente ADD CONSTRAINT fk_telefono_cliente FOREIGN KEY (idCliente) REFERENCES Cliente(idCliente)
    ON DELETE CASCADE ON UPDATE CASCADE;

-- Para Correo_Cliente
ALTER TABLE Correo_Cliente ADD CONSTRAINT fk_correo_cliente FOREIGN KEY (idCliente) REFERENCES Cliente(idCliente)
    ON DELETE CASCADE ON UPDATE CASCADE;

-- Para Tarjeta (entidad debil de Cliente)
ALTER TABLE Tarjeta ADD CONSTRAINT fk_tarjeta_cliente FOREIGN KEY (idCliente) REFERENCES Cliente(idCliente)
    ON DELETE CASCADE ON UPDATE CASCADE;

-- Para Inventario (entidad debil de Sucursal)
ALTER TABLE Inventario ADD CONSTRAINT fk_inventario_sucursal FOREIGN KEY (idSucursal) REFERENCES Sucursal(idSucursal)
    ON DELETE CASCADE ON UPDATE CASCADE;

-- Para Mantenimiento (entidad debil de Maquina)
ALTER TABLE Mantenimiento ADD CONSTRAINT fk_mantenimiento_maquina FOREIGN KEY (idMaquina) REFERENCES Maquina(idMaquina)
    ON DELETE CASCADE ON UPDATE CASCADE;

-- Para los telefonos y correos de cada subentidad
ALTER TABLE CajeroTelefono ADD CONSTRAINT fk_cajerotelefono_cajero FOREIGN KEY (rfc) REFERENCES Cajero(rfc)
    ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE CajeroCorreo ADD CONSTRAINT fk_cajerocorreo_cajero FOREIGN KEY (rfc) REFERENCES Cajero(rfc)
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE GerenteTelefono ADD CONSTRAINT fk_gerentetelefono_gerente FOREIGN KEY (rfc) REFERENCES Gerente(rfc)
    ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE GerenteCorreo ADD CONSTRAINT fk_gerentecorreo_gerente FOREIGN KEY (rfc) REFERENCES Gerente(rfc)
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE EncargadoDePremioTelefono ADD CONSTRAINT fk_encargadodepremiotelefono_encargado FOREIGN KEY (rfc) REFERENCES EncargadoDePremio(rfc)
    ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE EncargadoDePremioCorreo ADD CONSTRAINT fk_encargadodepremiocorreo_encargado FOREIGN KEY (rfc) REFERENCES EncargadoDePremio(rfc)
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE TecnicoTelefono ADD CONSTRAINT fk_tecnicotelefono_tecnico FOREIGN KEY (rfc) REFERENCES Tecnico(rfc)
    ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE TecnicoCorreo ADD CONSTRAINT fk_tecnicocorreo_tecnico FOREIGN KEY (rfc) REFERENCES Tecnico(rfc)
    ON DELETE CASCADE ON UPDATE CASCADE;

-- Para Certificacion_Tecnico
ALTER TABLE Certificacion_Tecnico ADD CONSTRAINT fk_certificacion_tecnico FOREIGN KEY (rfcTecnico) REFERENCES Tecnico(rfc)
    ON DELETE CASCADE ON UPDATE CASCADE;

-- Transacciones y catalogos operativos (RESTRICT)

-- Para Tarjeta
ALTER TABLE Tarjeta ADD CONSTRAINT fk_tarjeta_cajero FOREIGN KEY (rfc_cajero) REFERENCES Cajero(rfc)
    ON DELETE RESTRICT ON UPDATE CASCADE;

-- Para Recarga
ALTER TABLE Recarga ADD CONSTRAINT fk_recarga_sucursal FOREIGN KEY (idSucursal) REFERENCES Sucursal(idSucursal)
    ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE Recarga ADD CONSTRAINT fk_recarga_tarjeta FOREIGN KEY (idCliente, idTarjeta) REFERENCES Tarjeta(idCliente, idTarjeta)
    ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE Recarga ADD CONSTRAINT fk_recarga_cajero FOREIGN KEY (rfc_cajero) REFERENCES Cajero(rfc)
    ON DELETE RESTRICT ON UPDATE CASCADE;

-- Para Maquina
ALTER TABLE Maquina ADD CONSTRAINT fk_maquina_sucursal FOREIGN KEY (idSucursal) REFERENCES Sucursal(idSucursal)
    ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE Maquina ADD CONSTRAINT fk_maquina_juego FOREIGN KEY (idJuego) REFERENCES Juego(idJuego)
    ON DELETE RESTRICT ON UPDATE CASCADE;

-- Para Partida
ALTER TABLE Partida ADD CONSTRAINT fk_partida_maquina FOREIGN KEY (idMaquina) REFERENCES Maquina(idMaquina)
    ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE Partida ADD CONSTRAINT fk_partida_tarjeta FOREIGN KEY (idCliente, idTarjeta) REFERENCES Tarjeta(idCliente, idTarjeta)
    ON DELETE RESTRICT ON UPDATE CASCADE;

-- Para Canje
ALTER TABLE Canje ADD CONSTRAINT fk_canje_sucursal FOREIGN KEY (idSucursal) REFERENCES Sucursal(idSucursal)
    ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE Canje ADD CONSTRAINT fk_canje_cliente FOREIGN KEY (idCliente) REFERENCES Cliente(idCliente)
    ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE Canje ADD CONSTRAINT fk_canje_premio FOREIGN KEY (idPremio) REFERENCES Premio(idPremio)
    ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE Canje ADD CONSTRAINT fk_canje_encargado FOREIGN KEY (rfc_EncargadoDePremio) REFERENCES EncargadoDePremio(rfc)
    ON DELETE RESTRICT ON UPDATE CASCADE;

-- Para Inventario
ALTER TABLE Inventario ADD CONSTRAINT fk_inventario_premio FOREIGN KEY (idPremio) REFERENCES Premio(idPremio)
    ON DELETE RESTRICT ON UPDATE CASCADE;

-- Para Mantenimiento
ALTER TABLE Mantenimiento ADD CONSTRAINT fk_mantenimiento_tecnico FOREIGN KEY (rfc_Tecnico) REFERENCES Tecnico(rfc)
    ON DELETE RESTRICT ON UPDATE CASCADE;

-- Para Gerente
ALTER TABLE Gerente ADD CONSTRAINT fk_gerente_sucursal FOREIGN KEY (idSucursal) REFERENCES Sucursal(idSucursal)
    ON DELETE RESTRICT ON UPDATE CASCADE;

-- Comentarios de tablas

COMMENT ON TABLE Cliente IS 'Clientes del establecimiento';
COMMENT ON TABLE Telefono_Cliente IS 'Telefonos de los clientes (atributo multivaluado)';
COMMENT ON TABLE Correo_Cliente IS 'Correos electronicos de los clientes (atributo multivaluado)';
COMMENT ON TABLE Tarjeta IS 'Tarjetas de los clientes con las que se da acceso a los juegos. Es una entidad débil de Cliente.';
COMMENT ON TABLE Recarga IS 'Recargas de saldo hechas a una tarjeta';
COMMENT ON TABLE Sucursal IS 'Sucursales del establecimiento';
COMMENT ON TABLE Maquina IS 'Maquinas de juego ubicadas en las sucursales';
COMMENT ON TABLE Juego IS 'Catalogo de juegos disponibles en las maquinas';
COMMENT ON TABLE Partida IS 'Partidas jugadas por los clientes en las maquinas';
COMMENT ON TABLE Canje IS 'Canjes de puntos por premios realizados en una sucursal';
COMMENT ON TABLE Premio IS 'Catalogo de premios que se pueden canjear por puntos';
COMMENT ON TABLE Inventario IS 'Existencias de premios por sucursal. Es una entidad débil de Sucursal.';
COMMENT ON TABLE Mantenimiento IS 'Historial de mantenimientos realizados a las máquinas. Es una entidad débil de Maquina.';
COMMENT ON TABLE Cajero IS 'Empleados cajeros (subentidad de Empleado)';
COMMENT ON TABLE Gerente IS 'Empleados gerentes, uno por sucursal (subentidad de Empleado)';
COMMENT ON TABLE EncargadoDePremio IS 'Empleados encargados de premios (subentidad de Empleado)';
COMMENT ON TABLE Tecnico IS 'Empleados tecnicos de mantenimiento (subentidad de Empleado)';
COMMENT ON TABLE CajeroTelefono IS 'Telefonos de los cajeros (atributo multivaluado)';
COMMENT ON TABLE CajeroCorreo IS 'Correos de los cajeros (atributo multivaluado)';
COMMENT ON TABLE GerenteTelefono IS 'Telefonos de los gerentes (atributo multivaluado)';
COMMENT ON TABLE GerenteCorreo IS 'Correos de los gerentes (atributo multivaluado)';
COMMENT ON TABLE EncargadoDePremioTelefono IS 'Telefonos de los encargados de premio (atributo multivaluado)';
COMMENT ON TABLE EncargadoDePremioCorreo IS 'Correos de los encargados de premio (atributo multivaluado)';
COMMENT ON TABLE TecnicoTelefono IS 'Telefonos de los tecnicos (atributo multivaluado)';
COMMENT ON TABLE TecnicoCorreo IS 'Correos de los tecnicos (atributo multivaluado)';
COMMENT ON TABLE Certificacion_Tecnico IS 'Certificaciones que posee cada tecnico (atributo multivaluado)';

-- Comentarios de columnas

-- Cliente
COMMENT ON COLUMN Cliente.idCliente IS 'Identificador del cliente';
COMMENT ON COLUMN Cliente.Nombre IS 'Nombre(s) del cliente';
COMMENT ON COLUMN Cliente.Paterno IS 'Apellido paterno del cliente';
COMMENT ON COLUMN Cliente.Materno IS 'Apellido materno del cliente';
COMMENT ON COLUMN Cliente.FechaNacimiento IS 'Fecha de nacimiento del cliente';
COMMENT ON COLUMN Cliente.Sexo IS 'Sexo del cliente';
COMMENT ON COLUMN Cliente.Estatus IS 'Estatus del cliente para borrado logico (Activo, Inactivo, Bloqueado)';

-- Telefono_Cliente
COMMENT ON COLUMN Telefono_Cliente.idCliente IS 'Cliente al que pertenece el telefono';
COMMENT ON COLUMN Telefono_Cliente.telefono IS 'Numero telefonico del cliente';

-- Correo_Cliente
COMMENT ON COLUMN Correo_Cliente.idCliente IS 'Cliente al que pertenece el correo';
COMMENT ON COLUMN Correo_Cliente.correo IS 'Correo electronico del cliente';

-- Tarjeta
COMMENT ON COLUMN Tarjeta.idCliente IS 'Cliente dueno de la tarjeta';
COMMENT ON COLUMN Tarjeta.idTarjeta IS 'Identificador de la tarjeta';
COMMENT ON COLUMN Tarjeta.Saldo IS 'Saldo actual disponible en la tarjeta';
COMMENT ON COLUMN Tarjeta.rfc_cajero IS 'RFC del cajero que emitio la tarjeta';
COMMENT ON COLUMN Tarjeta.Estatus IS 'Estatus de la tarjeta para borrado logico (Activa, Bloqueada, Cancelada)';

-- Recarga
COMMENT ON COLUMN Recarga.idRecarga IS 'Identificador de la recarga';
COMMENT ON COLUMN Recarga.idSucursal IS 'Sucursal donde se realizo la recarga';
COMMENT ON COLUMN Recarga.idCliente IS 'Cliente dueno de la tarjeta recargada';
COMMENT ON COLUMN Recarga.idTarjeta IS 'Tarjeta que recibio la recarga';
COMMENT ON COLUMN Recarga.rfc_cajero IS 'RFC del cajero que realizo la recarga';
COMMENT ON COLUMN Recarga.fecha IS 'Fecha de la recarga';
COMMENT ON COLUMN Recarga.hora IS 'Hora de la recarga';
COMMENT ON COLUMN Recarga.MontoAbonar IS 'Monto abonado a la tarjeta';
COMMENT ON COLUMN Recarga.MetodoPago IS 'Metodo de pago utilizado en la recarga';

-- Sucursal
COMMENT ON COLUMN Sucursal.idSucursal IS 'Identificador de la sucursal';
COMMENT ON COLUMN Sucursal.Nombre IS 'Nombre de la sucursal';
COMMENT ON COLUMN Sucursal.Horario IS 'Horario de atencion de la sucursal';
COMMENT ON COLUMN Sucursal.Telefono IS 'Telefono de la sucursal';
COMMENT ON COLUMN Sucursal.Calle IS 'Calle de la direccion de la sucursal';
COMMENT ON COLUMN Sucursal.NumExterior IS 'Numero exterior de la sucursal';
COMMENT ON COLUMN Sucursal.NumInterior IS 'Numero interior de la sucursal';
COMMENT ON COLUMN Sucursal.Colonia IS 'Colonia de la sucursal';
COMMENT ON COLUMN Sucursal.Estado IS 'Estado donde se ubica la sucursal';
COMMENT ON COLUMN Sucursal.Estatus IS 'Estatus de la sucursal para borrado logico (Activa, Inactiva, Cerrada)';

-- Maquina
COMMENT ON COLUMN Maquina.idMaquina IS 'Identificador de la maquina';
COMMENT ON COLUMN Maquina.idSucursal IS 'Sucursal donde se encuentra la maquina';
COMMENT ON COLUMN Maquina.idJuego IS 'Juego que ejecuta la maquina';
COMMENT ON COLUMN Maquina.Estado IS 'Estado operativo de la maquina (Activa, Mantemiento, Baja)';

-- Juego
COMMENT ON COLUMN Juego.idJuego IS 'Identificador del juego';
COMMENT ON COLUMN Juego.Nombre IS 'Nombre del juego';
COMMENT ON COLUMN Juego.Tipo IS 'Tipo del juego';
COMMENT ON COLUMN Juego.Costo IS 'Costo por partida del juego';
COMMENT ON COLUMN Juego.Estatus IS 'Estatus del juego para borrado logico (Activo, Descontinuado, Archivado)';

-- Partida
COMMENT ON COLUMN Partida.idPartida IS 'Identificador de la partida';
COMMENT ON COLUMN Partida.idMaquina IS 'Maquina en la que se jugo la partida';
COMMENT ON COLUMN Partida.idCliente IS 'Cliente que jugo la partida';
COMMENT ON COLUMN Partida.idTarjeta IS 'Tarjeta con la que se pago la partida';
COMMENT ON COLUMN Partida.fecha IS 'Fecha de la partida';
COMMENT ON COLUMN Partida.hora IS 'Hora de la partida';
COMMENT ON COLUMN Partida.Puntaje IS 'Puntaje obtenido en la partida';
COMMENT ON COLUMN Partida.PuntosGanados IS 'Puntos canjeables ganados en la partida';

-- Canje
COMMENT ON COLUMN Canje.idCanje IS 'Identificador del canje';
COMMENT ON COLUMN Canje.idSucursal IS 'Sucursal donde se realizo el canje';
COMMENT ON COLUMN Canje.idCliente IS 'Cliente que realizo el canje';
COMMENT ON COLUMN Canje.idPremio IS 'Premio canjeado';
COMMENT ON COLUMN Canje.rfc_EncargadoDePremio IS 'RFC del encargado de premio que atendio el canje';
COMMENT ON COLUMN Canje.fecha IS 'Fecha del canje';
COMMENT ON COLUMN Canje.hora IS 'Hora del canje';
COMMENT ON COLUMN Canje.PuntosUtilizados IS 'Puntos descontados en el canje';
COMMENT ON COLUMN Canje.CantidadPremiosObtenidos IS 'Cantidad de premios entregados en el canje';

-- Premio
COMMENT ON COLUMN Premio.idPremio IS 'Identificador del premio';
COMMENT ON COLUMN Premio.PuntosNecesarios IS 'Puntos necesarios para canjear el premio';
COMMENT ON COLUMN Premio.ValorAprox IS 'Valor aproximado del premio en pesos';
COMMENT ON COLUMN Premio.RangoEdad IS 'Rango de edad del premio';
COMMENT ON COLUMN Premio.Categoria IS 'Categoria del premio';
COMMENT ON COLUMN Premio.Nombre IS 'Nombre del premio';
COMMENT ON COLUMN Premio.Estatus IS 'Estatus del premio para borrado logico (Activo, Descontinuado, Archivado)';

-- Inventario
COMMENT ON COLUMN Inventario.idSucursal IS 'Sucursal donde se almacena el articulo';
COMMENT ON COLUMN Inventario.idArticulo IS 'Identificador del articulo dentro del inventario de la sucursal';
COMMENT ON COLUMN Inventario.idPremio IS 'Premio al que corresponde el articulo';
COMMENT ON COLUMN Inventario.CantidadDisponible IS 'Cantidad de existencias disponibles';

-- Mantenimiento
COMMENT ON COLUMN Mantenimiento.idMaquina IS 'Maquina que recibio el mantenimiento';
COMMENT ON COLUMN Mantenimiento.idMantenimiento IS 'Identificador del mantenimiento dentro de la maquina';
COMMENT ON COLUMN Mantenimiento.fecha IS 'Fecha del mantenimiento';
COMMENT ON COLUMN Mantenimiento.Tipo IS 'Tipo de mantenimiento (preventivo, correctivo, etc.)';
COMMENT ON COLUMN Mantenimiento.DescripcionProblema IS 'Descripcion del problema atendido';
COMMENT ON COLUMN Mantenimiento.rfc_Tecnico IS 'RFC del tecnico que realizo el mantenimiento';

-- Cajero
COMMENT ON COLUMN Cajero.rfc IS 'RFC del cajero';
COMMENT ON COLUMN Cajero.CURP IS 'CURP del cajero';
COMMENT ON COLUMN Cajero.Nombre IS 'Nombre(s) del cajero';
COMMENT ON COLUMN Cajero.Paterno IS 'Apellido paterno del cajero';
COMMENT ON COLUMN Cajero.Materno IS 'Apellido materno del cajero';
COMMENT ON COLUMN Cajero.FechaNacimiento IS 'Fecha de nacimiento del cajero';
COMMENT ON COLUMN Cajero.FechaContratacion IS 'Fecha de contratacion del cajero';
COMMENT ON COLUMN Cajero.Salario IS 'Salario del cajero';
COMMENT ON COLUMN Cajero.HorarioTrabajo IS 'Horario de trabajo del cajero';
COMMENT ON COLUMN Cajero.Estatus IS 'Estatus del cajero para borrado logico (Activo, Inactivo, Baja)';

-- Gerente
COMMENT ON COLUMN Gerente.rfc IS 'RFC del gerente';
COMMENT ON COLUMN Gerente.CURP IS 'CURP del gerente';
COMMENT ON COLUMN Gerente.Nombre IS 'Nombre(s) del gerente';
COMMENT ON COLUMN Gerente.Paterno IS 'Apellido paterno del gerente';
COMMENT ON COLUMN Gerente.Materno IS 'Apellido materno del gerente';
COMMENT ON COLUMN Gerente.FechaNacimiento IS 'Fecha de nacimiento del gerente';
COMMENT ON COLUMN Gerente.FechaContratacion IS 'Fecha de contratacion del gerente';
COMMENT ON COLUMN Gerente.Salario IS 'Salario del gerente';
COMMENT ON COLUMN Gerente.idSucursal IS 'Sucursal que administra el gerente';
COMMENT ON COLUMN Gerente.CedulaProfesional IS 'Cedula profesional del gerente';
COMMENT ON COLUMN Gerente.Estatus IS 'Estatus del gerente para borrado logico (Activo, Inactivo, Baja)';

-- EncargadoDePremio
COMMENT ON COLUMN EncargadoDePremio.rfc IS 'RFC del encargado de premio';
COMMENT ON COLUMN EncargadoDePremio.CURP IS 'CURP del encargado de premio';
COMMENT ON COLUMN EncargadoDePremio.Nombre IS 'Nombre(s) del encargado de premio';
COMMENT ON COLUMN EncargadoDePremio.Paterno IS 'Apellido paterno del encargado de premio';
COMMENT ON COLUMN EncargadoDePremio.Materno IS 'Apellido materno del encargado de premio';
COMMENT ON COLUMN EncargadoDePremio.FechaNacimiento IS 'Fecha de nacimiento del encargado de premio';
COMMENT ON COLUMN EncargadoDePremio.FechaContratacion IS 'Fecha de contratacion del encargado de premio';
COMMENT ON COLUMN EncargadoDePremio.Salario IS 'Salario del encargado de premio';
COMMENT ON COLUMN EncargadoDePremio.HorarioTrabajo IS 'Horario de trabajo del encargado de premio';
COMMENT ON COLUMN EncargadoDePremio.Estatus IS 'Estatus del encargado de premio para borrado logico (Activo, Inactivo, Baja)';

-- Tecnico
COMMENT ON COLUMN Tecnico.rfc IS 'RFC del tecnico';
COMMENT ON COLUMN Tecnico.CURP IS 'CURP del tecnico';
COMMENT ON COLUMN Tecnico.Nombre IS 'Nombre(s) del tecnico';
COMMENT ON COLUMN Tecnico.Paterno IS 'Apellido paterno del tecnico';
COMMENT ON COLUMN Tecnico.Materno IS 'Apellido materno del tecnico';
COMMENT ON COLUMN Tecnico.FechaNacimiento IS 'Fecha de nacimiento del tecnico';
COMMENT ON COLUMN Tecnico.FechaContratacion IS 'Fecha de contratacion del tecnico';
COMMENT ON COLUMN Tecnico.Salario IS 'Salario del tecnico';
COMMENT ON COLUMN Tecnico.AreaEspecialidad IS 'Area de especialidad del tecnico';
COMMENT ON COLUMN Tecnico.Estatus IS 'Estatus del tecnico para borrado logico (Activo, Inactivo, Baja)';

-- Telefonos y correos de subentidades
COMMENT ON COLUMN CajeroTelefono.rfc IS 'RFC del cajero dueno del telefono';
COMMENT ON COLUMN CajeroTelefono.telefono IS 'Numero telefonico del cajero';
COMMENT ON COLUMN CajeroCorreo.rfc IS 'RFC del cajero dueno del correo';
COMMENT ON COLUMN CajeroCorreo.correo IS 'Correo electronico del cajero';

COMMENT ON COLUMN GerenteTelefono.rfc IS 'RFC del gerente dueno del telefono';
COMMENT ON COLUMN GerenteTelefono.telefono IS 'Numero telefonico del gerente';
COMMENT ON COLUMN GerenteCorreo.rfc IS 'RFC del gerente dueno del correo';
COMMENT ON COLUMN GerenteCorreo.correo IS 'Correo electronico del gerente';

COMMENT ON COLUMN EncargadoDePremioTelefono.rfc IS 'RFC del encargado de premio dueno del telefono';
COMMENT ON COLUMN EncargadoDePremioTelefono.telefono IS 'Numero telefonico del encargado de premio';
COMMENT ON COLUMN EncargadoDePremioCorreo.rfc IS 'RFC del encargado de premio dueno del correo';
COMMENT ON COLUMN EncargadoDePremioCorreo.correo IS 'Correo electronico del encargado de premio';

COMMENT ON COLUMN TecnicoTelefono.rfc IS 'RFC del tecnico dueno del telefono';
COMMENT ON COLUMN TecnicoTelefono.telefono IS 'Numero telefonico del tecnico';
COMMENT ON COLUMN TecnicoCorreo.rfc IS 'RFC del tecnico dueno del correo';
COMMENT ON COLUMN TecnicoCorreo.correo IS 'Correo electronico del tecnico';

-- Certificacion_Tecnico
COMMENT ON COLUMN Certificacion_Tecnico.rfcTecnico IS 'RFC del tecnico que posee la certificacion';
COMMENT ON COLUMN Certificacion_Tecnico.certificacion IS 'Nombre de la certificacion';

-- Comentarios de restricciones (PK y UNIQUE)

COMMENT ON CONSTRAINT pk_cliente ON Cliente IS 'Llave primaria de Cliente';
COMMENT ON CONSTRAINT pk_telefono_cliente ON Telefono_Cliente IS 'Llave primaria compuesta de Telefono_Cliente (cliente, telefono)';
COMMENT ON CONSTRAINT pk_correo_cliente ON Correo_Cliente IS 'Llave primaria compuesta de Correo_Cliente (cliente, correo)';
COMMENT ON CONSTRAINT pk_tarjeta ON Tarjeta IS 'Llave primaria compuesta de Tarjeta (cliente, tarjeta)';
COMMENT ON CONSTRAINT pk_recarga ON Recarga IS 'Llave primaria de Recarga';
COMMENT ON CONSTRAINT pk_sucursal ON Sucursal IS 'Llave primaria de Sucursal';
COMMENT ON CONSTRAINT pk_maquina ON Maquina IS 'Llave primaria de Maquina';
COMMENT ON CONSTRAINT pk_juego ON Juego IS 'Llave primaria de Juego';
COMMENT ON CONSTRAINT pk_partida ON Partida IS 'Llave primaria de Partida';
COMMENT ON CONSTRAINT pk_canje ON Canje IS 'Llave primaria de Canje';
COMMENT ON CONSTRAINT pk_premio ON Premio IS 'Llave primaria de Premio';
COMMENT ON CONSTRAINT pk_inventario ON Inventario IS 'Llave primaria compuesta de Inventario (sucursal, articulo)';
COMMENT ON CONSTRAINT pk_mantenimiento ON Mantenimiento IS 'Llave primaria compuesta de Mantenimiento (maquina, mantenimiento)';
COMMENT ON CONSTRAINT pk_cajero ON Cajero IS 'Llave primaria de Cajero (RFC)';
COMMENT ON CONSTRAINT pk_gerente ON Gerente IS 'Llave primaria de Gerente (RFC)';
COMMENT ON CONSTRAINT uq_gerente_sucursal ON Gerente IS 'Cada sucursal tiene a lo más un gerente.';
COMMENT ON CONSTRAINT pk_encargadodepremio ON EncargadoDePremio IS 'Llave primaria de EncargadoDePremio (RFC)';
COMMENT ON CONSTRAINT pk_tecnico ON Tecnico IS 'Llave primaria de Tecnico (RFC)';
COMMENT ON CONSTRAINT pk_cajerotelefono ON CajeroTelefono IS 'Llave primaria compuesta de CajeroTelefono (rfc, telefono)';
COMMENT ON CONSTRAINT pk_cajerocorreo ON CajeroCorreo IS 'Llave primaria compuesta de CajeroCorreo (rfc, correo)';
COMMENT ON CONSTRAINT pk_gerentetelefono ON GerenteTelefono IS 'Llave primaria compuesta de GerenteTelefono (rfc, telefono)';
COMMENT ON CONSTRAINT pk_gerentecorreo ON GerenteCorreo IS 'Llave primaria compuesta de GerenteCorreo (rfc, correo)';
COMMENT ON CONSTRAINT pk_encargadodepremiotelefono ON EncargadoDePremioTelefono IS 'Llave primaria compuesta de EncargadoDePremioTelefono (rfc, telefono)';
COMMENT ON CONSTRAINT pk_encargadodepremiocorreo ON EncargadoDePremioCorreo IS 'Llave primaria compuesta de EncargadoDePremioCorreo (rfc, correo)';
COMMENT ON CONSTRAINT pk_tecnicotelefono ON TecnicoTelefono IS 'Llave primaria compuesta de TecnicoTelefono (rfc, telefono)';
COMMENT ON CONSTRAINT pk_tecnicocorreo ON TecnicoCorreo IS 'Llave primaria compuesta de TecnicoCorreo (rfc, correo)';
COMMENT ON CONSTRAINT pk_certificacion_tecnico ON Certificacion_Tecnico IS 'Llave primaria compuesta de Certificacion_Tecnico (rfcTecnico, certificacion)';

-- Comentarios de restricciones (FOREIGN KEY)

-- CASCADE (dependencias existenciales)
COMMENT ON CONSTRAINT fk_telefono_cliente ON Telefono_Cliente IS 'Los teléfonos de un cliente se eliminan con él.';
COMMENT ON CONSTRAINT fk_correo_cliente ON Correo_Cliente IS 'Los correos de un cliente se eliminan con él.';
COMMENT ON CONSTRAINT fk_tarjeta_cliente ON Tarjeta IS 'La tarjeta es una entidad débil del cliente y solo se elimina si no tiene historial.';
COMMENT ON CONSTRAINT fk_inventario_sucursal ON Inventario IS 'El inventario pertenece a la sucursal y se elimina con ella.';
COMMENT ON CONSTRAINT fk_mantenimiento_maquina ON Mantenimiento IS 'El mantenimiento se elimina con la máquina.';
COMMENT ON CONSTRAINT fk_cajerotelefono_cajero ON CajeroTelefono IS 'Teléfono multivaluado del cajero. Se elimina con él.';
COMMENT ON CONSTRAINT fk_cajerocorreo_cajero ON CajeroCorreo IS 'Correo multivaluado del cajero. Se elimina con él.';
COMMENT ON CONSTRAINT fk_gerentetelefono_gerente ON GerenteTelefono IS 'Teléfono multivaluado del gerente. Se elimina con él.';
COMMENT ON CONSTRAINT fk_gerentecorreo_gerente ON GerenteCorreo IS 'Correo multivaluado del gerente. Se elimina con él.';
COMMENT ON CONSTRAINT fk_encargadodepremiotelefono_encargado ON EncargadoDePremioTelefono IS 'Teléfono multivaluado del encargado. Se elimina con él.';
COMMENT ON CONSTRAINT fk_encargadodepremiocorreo_encargado ON EncargadoDePremioCorreo IS 'Correo multivaluado del encargado. Se elimina con él.';
COMMENT ON CONSTRAINT fk_tecnicotelefono_tecnico ON TecnicoTelefono IS 'Teléfono multivaluado del técnico. Se elimina con él.';
COMMENT ON CONSTRAINT fk_tecnicocorreo_tecnico ON TecnicoCorreo IS 'Correo multivaluado del técnico. Se elimina con él.';
COMMENT ON CONSTRAINT fk_certificacion_tecnico ON Certificacion_Tecnico IS 'Certificación multivaluada del técnico. Se elimina con él.';

-- RESTRICT (transacciones y catalogos operativos)
COMMENT ON CONSTRAINT fk_tarjeta_cajero ON Tarjeta IS 'Conserva al cajero que emitió la tarjeta.';
COMMENT ON CONSTRAINT fk_recarga_sucursal ON Recarga IS 'Conserva el historial de recargas de la sucursal.';
COMMENT ON CONSTRAINT fk_recarga_tarjeta ON Recarga IS 'Conserva el historial de recargas de la tarjeta.';
COMMENT ON CONSTRAINT fk_recarga_cajero ON Recarga IS 'Conserva el historial de recargas del cajero.';
COMMENT ON CONSTRAINT fk_maquina_sucursal ON Maquina IS 'No se puede borrar una sucursal con máquinas.';
COMMENT ON CONSTRAINT fk_maquina_juego ON Maquina IS 'No se puede borrar un juego con máquinas. Se usa Estatus para retirarlo.';
COMMENT ON CONSTRAINT fk_partida_maquina ON Partida IS 'Conserva el historial de partidas de la máquina.';
COMMENT ON CONSTRAINT fk_partida_tarjeta ON Partida IS 'Conserva el historial de partidas de la tarjeta.';
COMMENT ON CONSTRAINT fk_canje_sucursal ON Canje IS 'Conserva el historial de canjes de la sucursal.';
COMMENT ON CONSTRAINT fk_canje_cliente ON Canje IS 'Conserva el historial de canjes del cliente.';
COMMENT ON CONSTRAINT fk_canje_premio ON Canje IS 'Conserva el historial de canjes del premio.';
COMMENT ON CONSTRAINT fk_canje_encargado ON Canje IS 'Conserva el historial de canjes del encargado.';
COMMENT ON CONSTRAINT fk_inventario_premio ON Inventario IS 'No se puede borrar un premio con inventario. Se usa Estatus para retirarlo.';
COMMENT ON CONSTRAINT fk_mantenimiento_tecnico ON Mantenimiento IS 'No se puede borrar un técnico con mantenimientos registrados.';
COMMENT ON CONSTRAINT fk_gerente_sucursal ON Gerente IS 'No se puede borrar una sucursal con gerente asignado.';

-- Vistas derivadas para visitas y VIP

-- Una visita es única por cliente, sucursal y fecha.
CREATE VIEW v_visita AS
SELECT DISTINCT
       p.idCliente,
       m.idSucursal,
       p.fecha
FROM Partida p
JOIN Maquina m ON p.idMaquina = m.idMaquina;

-- Un cliente es VIP en el mes M+1 si tiene al menos 10 visitas en el mes M.
CREATE VIEW v_vip_mensual AS
WITH visitas AS (
    SELECT idCliente,
           EXTRACT(YEAR FROM fecha) AS anio,
           EXTRACT(MONTH FROM fecha) AS mes,
           COUNT(*) AS visitas
    FROM v_visita
    GROUP BY idCliente, anio, mes
)
SELECT idCliente,
       CASE WHEN mes = 12 THEN anio + 1 ELSE anio END AS anio_vip,
       CASE WHEN mes = 12 THEN 1 ELSE mes + 1 END AS mes_vip
FROM visitas
WHERE visitas >= 10;
