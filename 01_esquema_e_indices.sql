/*
  TEC - BA1002 Introducción a la Administración de Datos
  Proyecto II: Tienda de tecnologia
  Estudiantes: Yara Pérez Gutiérrez
               Santiago Mora Zúñiga
               Rodrigo Arroyo Acuña

  SCRIPT 01: ESQUEMA E ÍNDICES
  - Crea TIENDA_TECNOLOGIA, sus 20 tablas con restricciones y cuatro índices no agrupados.

  REGLAS DEL NEGOCIO
  - Cada línea registra un producto por pedido, su cantidad y su precio, costo y descuento históricos.
  - Una venta corresponde a un pedido Confirmado, En preparación, Enviado o Entregado.
  - El ingreso de una línea es Cantidad * PrecioUnitario - DescuentoLinea, sin incluir el envío.
  - La baja lógica marca el registro como inactivo para preservar su historial.
*/


/* ====================================================================
   PASO 0: CREACIÓN DE LA BASE DE DATOS
   ==================================================================== */
CREATE DATABASE TIENDA_TECNOLOGIA
GO

USE TIENDA_TECNOLOGIA
GO


/* ====================================================================
   GRUPO 1: CLIENTES, ACCESOS Y ROLES
   ==================================================================== */

CREATE TABLE ROL (
    IdRol   INT IDENTITY(1,1) NOT NULL,
    Nombre  VARCHAR(30) NOT NULL,
    CONSTRAINT PK_ROL PRIMARY KEY (IdRol),
    CONSTRAINT UQ_ROL_Nombre UNIQUE (Nombre)
);

CREATE TABLE CLIENTE (
    IdCliente      INT IDENTITY(1,1) NOT NULL,
    Nombre         VARCHAR(80)  NOT NULL,
    Apellido       VARCHAR(80)  NOT NULL,
    Correo         VARCHAR(120) NOT NULL,
    Telefono       VARCHAR(20)  NULL,
    FechaRegistro  DATE NOT NULL CONSTRAINT DF_CLIENTE_FechaRegistro DEFAULT CAST(GETDATE() AS DATE),
    Activo         BIT  NOT NULL CONSTRAINT DF_CLIENTE_Activo DEFAULT 1,   -- baja lógica
    CONSTRAINT PK_CLIENTE PRIMARY KEY (IdCliente),
    CONSTRAINT UQ_CLIENTE_Correo UNIQUE (Correo)
);

-- USUARIO: acceso al sistema (empleados o clientes), cada uno con un rol
CREATE TABLE USUARIO (
    IdUsuario      INT IDENTITY(1,1) NOT NULL,
    Correo         VARCHAR(120) NOT NULL,
    IdRol          INT NOT NULL,
    IdCliente      INT NULL,                                  -- NULL si el usuario no está asociado a un cliente.
    Activo         BIT NOT NULL CONSTRAINT DF_USUARIO_Activo DEFAULT 1,
    FechaCreacion  DATETIME NOT NULL CONSTRAINT DF_USUARIO_FechaCreacion DEFAULT GETDATE(),
    CONSTRAINT PK_USUARIO PRIMARY KEY (IdUsuario),
    CONSTRAINT UQ_USUARIO_Correo UNIQUE (Correo),
    CONSTRAINT FK_USUARIO_ROL FOREIGN KEY (IdRol) REFERENCES ROL (IdRol),
    CONSTRAINT FK_USUARIO_CLIENTE FOREIGN KEY (IdCliente) REFERENCES CLIENTE (IdCliente)
);

-- DIRECCIÓN: direcciones de envío de cada cliente (un cliente puede tener varias)
CREATE TABLE DIRECCION (
    IdDireccion  INT IDENTITY(1,1) NOT NULL,
    IdCliente    INT NOT NULL,
    Provincia    VARCHAR(30)  NOT NULL,
    Canton       VARCHAR(50)  NOT NULL,
    Detalle      VARCHAR(200) NOT NULL,
    Activa       BIT NOT NULL CONSTRAINT DF_DIRECCION_Activa DEFAULT 1,
    CONSTRAINT PK_DIRECCION PRIMARY KEY (IdDireccion),
    CONSTRAINT FK_DIRECCION_CLIENTE FOREIGN KEY (IdCliente) REFERENCES CLIENTE (IdCliente)
);


/* ====================================================================
   GRUPO 2: CATÁLOGO
   ==================================================================== */

CREATE TABLE MARCA (
    IdMarca  INT IDENTITY(1,1) NOT NULL,
    Nombre   VARCHAR(50) NOT NULL,
    Activo   BIT NOT NULL CONSTRAINT DF_MARCA_Activo DEFAULT 1,
    CONSTRAINT PK_MARCA PRIMARY KEY (IdMarca),
    CONSTRAINT UQ_MARCA_Nombre UNIQUE (Nombre)
);

CREATE TABLE CATEGORIA (
    IdCategoria  INT IDENTITY(1,1) NOT NULL,
    Nombre       VARCHAR(50) NOT NULL,
    Activo       BIT NOT NULL CONSTRAINT DF_CATEGORIA_Activo DEFAULT 1,
    CONSTRAINT PK_CATEGORIA PRIMARY KEY (IdCategoria),
    CONSTRAINT UQ_CATEGORIA_Nombre UNIQUE (Nombre)
);

-- PRODUCTO: el catálogo
-- - StockMinimo = para el reporte de inventario critico (R6)
CREATE TABLE PRODUCTO (
    IdProducto   INT IDENTITY(1,1) NOT NULL,
    SKU          VARCHAR(20)  NOT NULL,
    Nombre       VARCHAR(120) NOT NULL,
    Descripcion  VARCHAR(300) NULL,
    IdMarca      INT NOT NULL,
    IdCategoria  INT NOT NULL,
    Precio       DECIMAL(12,2) NOT NULL,
    Costo        DECIMAL(12,2) NOT NULL,
    Existencia   INT NOT NULL CONSTRAINT DF_PRODUCTO_Existencia DEFAULT 0,
    StockMinimo  INT NOT NULL CONSTRAINT DF_PRODUCTO_StockMinimo DEFAULT 5,
    Activo       BIT NOT NULL CONSTRAINT DF_PRODUCTO_Activo DEFAULT 1,
    CONSTRAINT PK_PRODUCTO PRIMARY KEY (IdProducto),
    CONSTRAINT UQ_PRODUCTO_SKU UNIQUE (SKU),
    CONSTRAINT FK_PRODUCTO_MARCA FOREIGN KEY (IdMarca) REFERENCES MARCA (IdMarca),
    CONSTRAINT FK_PRODUCTO_CATEGORIA FOREIGN KEY (IdCategoria) REFERENCES CATEGORIA (IdCategoria),
    CONSTRAINT CK_PRODUCTO_Precio CHECK (Precio > 0),
    CONSTRAINT CK_PRODUCTO_Costo CHECK (Costo >= 0),
    CONSTRAINT CK_PRODUCTO_Existencia CHECK (Existencia >= 0),
    CONSTRAINT CK_PRODUCTO_StockMinimo CHECK (StockMinimo >= 0)
);

-- PRODUCTO_IMAGEN: fotos de cada producto (un producto puede tener varias)
CREATE TABLE PRODUCTO_IMAGEN (
    IdImagen     INT IDENTITY(1,1) NOT NULL,
    IdProducto   INT NOT NULL,
    Url          VARCHAR(300) NOT NULL,
    EsPrincipal  BIT NOT NULL CONSTRAINT DF_PRODUCTO_IMAGEN_EsPrincipal DEFAULT 0,
    CONSTRAINT PK_PRODUCTO_IMAGEN PRIMARY KEY (IdImagen),
    CONSTRAINT FK_PRODUCTO_IMAGEN_PRODUCTO FOREIGN KEY (IdProducto) REFERENCES PRODUCTO (IdProducto)
);


/* ====================================================================
   GRUPO 3: PROMOCIONES Y MÉTODOS DE PAGO
   ==================================================================== */

-- PROMOCIÓN: descuento por producto o por categoría, con vigencia
-- La vigencia incluye FechaInicio y FechaFin.
-- Debe estar asociada al menos a un producto o a una categoría.
CREATE TABLE PROMOCION (
    IdPromocion           INT IDENTITY(1,1) NOT NULL,
    Nombre                VARCHAR(80) NOT NULL,
    IdProducto            INT NULL,
    IdCategoria           INT NULL,
    PorcentajeDescuento   DECIMAL(5,2) NOT NULL,
    FechaInicio           DATE NOT NULL,
    FechaFin              DATE NOT NULL,
    Activo                BIT NOT NULL CONSTRAINT DF_PROMOCION_Activo DEFAULT 1,
    CONSTRAINT PK_PROMOCION PRIMARY KEY (IdPromocion),
    CONSTRAINT FK_PROMOCION_PRODUCTO FOREIGN KEY (IdProducto) REFERENCES PRODUCTO (IdProducto),
    CONSTRAINT FK_PROMOCION_CATEGORIA FOREIGN KEY (IdCategoria) REFERENCES CATEGORIA (IdCategoria),
    CONSTRAINT CK_PROMOCION_Porcentaje CHECK (PorcentajeDescuento > 0 AND PorcentajeDescuento <= 90),
    CONSTRAINT CK_PROMOCION_Fechas CHECK (FechaFin >= FechaInicio),
    CONSTRAINT CK_PROMOCION_Destino CHECK (IdProducto IS NOT NULL OR IdCategoria IS NOT NULL)
);

CREATE TABLE METODO_PAGO (
    IdMetodoPago  INT IDENTITY(1,1) NOT NULL,
    Nombre        VARCHAR(40) NOT NULL,
    Activo        BIT NOT NULL CONSTRAINT DF_METODO_PAGO_Activo DEFAULT 1,
    CONSTRAINT PK_METODO_PAGO PRIMARY KEY (IdMetodoPago),
    CONSTRAINT UQ_METODO_PAGO_Nombre UNIQUE (Nombre)
);


/* ====================================================================
   GRUPO 4: CARRITO
   ==================================================================== */

-- CARRITO: el carrito guardado de cada cliente
CREATE TABLE CARRITO (
    IdCarrito      INT IDENTITY(1,1) NOT NULL,
    IdCliente      INT NOT NULL,
    FechaCreacion  DATETIME NOT NULL CONSTRAINT DF_CARRITO_FechaCreacion DEFAULT GETDATE(),
    Estado         VARCHAR(15) NOT NULL CONSTRAINT DF_CARRITO_Estado DEFAULT 'ABIERTO',
    CONSTRAINT PK_CARRITO PRIMARY KEY (IdCarrito),
    CONSTRAINT FK_CARRITO_CLIENTE FOREIGN KEY (IdCliente) REFERENCES CLIENTE (IdCliente),
    CONSTRAINT CK_CARRITO_Estado CHECK (Estado IN ('ABIERTO', 'CONVERTIDO', 'ABANDONADO'))
);

-- CARRITO_LINEA: productos dentro del carrito
-- Llave compuesta: un producto aparece UNA vez por carrito (se suma la cantidad)
CREATE TABLE CARRITO_LINEA (
    IdCarrito      INT NOT NULL,
    IdProducto     INT NOT NULL,
    Cantidad       INT NOT NULL,
    FechaAgregado  DATETIME NOT NULL CONSTRAINT DF_CARRITO_LINEA_Fecha DEFAULT GETDATE(),
    CONSTRAINT PK_CARRITO_LINEA PRIMARY KEY (IdCarrito, IdProducto),
    CONSTRAINT FK_CARRITO_LINEA_CARRITO FOREIGN KEY (IdCarrito) REFERENCES CARRITO (IdCarrito),
    CONSTRAINT FK_CARRITO_LINEA_PRODUCTO FOREIGN KEY (IdProducto) REFERENCES PRODUCTO (IdProducto),
    CONSTRAINT CK_CARRITO_LINEA_Cantidad CHECK (Cantidad > 0)
);


/* ====================================================================
   GRUPO 5: PEDIDOS
   ==================================================================== */

-- PEDIDO: encabezado de la compra
-- StockReintegrado: marca para devolver el stock UNA sola vez al cancelar
CREATE TABLE PEDIDO (
    IdPedido          INT IDENTITY(1,1) NOT NULL,
    IdCliente         INT NOT NULL,
    IdDireccion       INT NOT NULL,
    IdMetodoPago      INT NOT NULL,
    Fecha             DATETIME NOT NULL CONSTRAINT DF_PEDIDO_Fecha DEFAULT GETDATE(),
    Estado            VARCHAR(20) NOT NULL CONSTRAINT DF_PEDIDO_Estado DEFAULT 'Pendiente',
    Subtotal          DECIMAL(12,2) NOT NULL CONSTRAINT DF_PEDIDO_Subtotal DEFAULT 0,
    Descuento         DECIMAL(12,2) NOT NULL CONSTRAINT DF_PEDIDO_Descuento DEFAULT 0,
    CostoEnvio        DECIMAL(12,2) NOT NULL CONSTRAINT DF_PEDIDO_CostoEnvio DEFAULT 0,
    Total             DECIMAL(12,2) NOT NULL CONSTRAINT DF_PEDIDO_Total DEFAULT 0,
    StockReintegrado  BIT NOT NULL CONSTRAINT DF_PEDIDO_StockReintegrado DEFAULT 0,
    CONSTRAINT PK_PEDIDO PRIMARY KEY (IdPedido),
    CONSTRAINT FK_PEDIDO_CLIENTE FOREIGN KEY (IdCliente) REFERENCES CLIENTE (IdCliente),
    CONSTRAINT FK_PEDIDO_DIRECCION FOREIGN KEY (IdDireccion) REFERENCES DIRECCION (IdDireccion),
    CONSTRAINT FK_PEDIDO_METODO_PAGO FOREIGN KEY (IdMetodoPago) REFERENCES METODO_PAGO (IdMetodoPago),
    CONSTRAINT CK_PEDIDO_Estado CHECK (Estado IN ('Pendiente', 'Confirmado', 'En preparacion',
                                                  'Enviado', 'Entregado', 'Cancelado')),
    CONSTRAINT CK_PEDIDO_Montos CHECK (Subtotal >= 0 AND Descuento >= 0
                                       AND CostoEnvio >= 0 AND Total >= 0)
);

-- PEDIDO_LINEA: el detalle de la compra
-- Conserva el precio, costo y descuento vigentes al registrar el pedido.
CREATE TABLE PEDIDO_LINEA (
    IdPedido         INT NOT NULL,
    NumeroLinea      INT NOT NULL,
    IdProducto       INT NOT NULL,
    Cantidad         INT NOT NULL,
    PrecioUnitario   DECIMAL(12,2) NOT NULL,
    CostoUnitario    DECIMAL(12,2) NOT NULL,
    DescuentoLinea   DECIMAL(12,2) NOT NULL CONSTRAINT DF_PEDIDO_LINEA_Descuento DEFAULT 0,
    CONSTRAINT PK_PEDIDO_LINEA PRIMARY KEY (IdPedido, NumeroLinea),
    CONSTRAINT UQ_PEDIDO_LINEA_Producto UNIQUE (IdPedido, IdProducto),
    CONSTRAINT FK_PEDIDO_LINEA_PEDIDO FOREIGN KEY (IdPedido) REFERENCES PEDIDO (IdPedido),
    CONSTRAINT FK_PEDIDO_LINEA_PRODUCTO FOREIGN KEY (IdProducto) REFERENCES PRODUCTO (IdProducto),
    CONSTRAINT CK_PEDIDO_LINEA_Cantidad CHECK (Cantidad > 0),
    CONSTRAINT CK_PEDIDO_LINEA_Precio CHECK (PrecioUnitario >= 0 AND CostoUnitario >= 0),
    CONSTRAINT CK_PEDIDO_LINEA_Descuento CHECK (DescuentoLinea >= 0
                                               AND DescuentoLinea <= Cantidad * PrecioUnitario)
);

-- PEDIDO_ESTADO_HISTORIAL: cada cambio de estado con fecha y responsable
CREATE TABLE PEDIDO_ESTADO_HISTORIAL (
    IdHistorial     INT IDENTITY(1,1) NOT NULL,
    IdPedido        INT NOT NULL,
    EstadoAnterior  VARCHAR(20) NULL,                         -- NULL al crear el pedido
    EstadoNuevo     VARCHAR(20) NOT NULL,
    Fecha           DATETIME NOT NULL CONSTRAINT DF_HISTORIAL_Fecha DEFAULT GETDATE(),
    Responsable     VARCHAR(80) NOT NULL,
    CONSTRAINT PK_PEDIDO_ESTADO_HISTORIAL PRIMARY KEY (IdHistorial),
    CONSTRAINT FK_HISTORIAL_PEDIDO FOREIGN KEY (IdPedido) REFERENCES PEDIDO (IdPedido)
);


/* ====================================================================
   GRUPO 6: PAGO Y ENVÍO
   ==================================================================== */

-- PAGO: pago simulado (uno por pedido)
CREATE TABLE PAGO (
    IdPago        INT IDENTITY(1,1) NOT NULL,
    IdPedido      INT NOT NULL,
    IdMetodoPago  INT NOT NULL,
    Monto         DECIMAL(12,2) NOT NULL,
    Fecha         DATETIME NOT NULL CONSTRAINT DF_PAGO_Fecha DEFAULT GETDATE(),
    Estado        VARCHAR(15) NOT NULL CONSTRAINT DF_PAGO_Estado DEFAULT 'APROBADO',
    Referencia    VARCHAR(50) NULL,
    CONSTRAINT PK_PAGO PRIMARY KEY (IdPago),
    CONSTRAINT UQ_PAGO_Pedido UNIQUE (IdPedido),
    CONSTRAINT FK_PAGO_PEDIDO FOREIGN KEY (IdPedido) REFERENCES PEDIDO (IdPedido),
    CONSTRAINT FK_PAGO_METODO_PAGO FOREIGN KEY (IdMetodoPago) REFERENCES METODO_PAGO (IdMetodoPago),
    CONSTRAINT CK_PAGO_Monto CHECK (Monto >= 0),
    CONSTRAINT CK_PAGO_Estado CHECK (Estado IN ('APROBADO', 'RECHAZADO', 'REEMBOLSADO'))
);

-- ENVÍO: datos del envío (uno por pedido)
CREATE TABLE ENVIO (
    IdEnvio        INT IDENTITY(1,1) NOT NULL,
    IdPedido       INT NOT NULL,
    IdDireccion    INT NOT NULL,
    Costo          DECIMAL(12,2) NOT NULL CONSTRAINT DF_ENVIO_Costo DEFAULT 0,
    Transportista  VARCHAR(50) NULL,
    FechaEnvio     DATETIME NULL,                                   -- NULL si el envío aún no sale.
    FechaEntrega   DATETIME NULL,                                   -- NULL si el envío aún no se entrega.
    CONSTRAINT PK_ENVIO PRIMARY KEY (IdEnvio),
    CONSTRAINT UQ_ENVIO_Pedido UNIQUE (IdPedido),
    CONSTRAINT FK_ENVIO_PEDIDO FOREIGN KEY (IdPedido) REFERENCES PEDIDO (IdPedido),
    CONSTRAINT FK_ENVIO_DIRECCION FOREIGN KEY (IdDireccion) REFERENCES DIRECCION (IdDireccion),
    CONSTRAINT CK_ENVIO_Costo CHECK (Costo >= 0),
    CONSTRAINT CK_ENVIO_Fechas CHECK (FechaEntrega IS NULL OR (FechaEnvio IS NOT NULL AND FechaEntrega >= FechaEnvio))
);


/* ====================================================================
   GRUPO 7: INVENTARIO, RESEÑAS Y AUDITORÍA
   ==================================================================== */

-- MOVIMIENTO_INVENTARIO: cada entrada, salida o ajuste del stock
-- Cantidad con signo: + entra, - sale
-- IdPedido: se llena cuando el movimiento viene de una venta o cancelación
-- La suma de movimientos por producto debe conciliar con PRODUCTO.Existencia
CREATE TABLE MOVIMIENTO_INVENTARIO (
    IdMovimiento  INT IDENTITY(1,1) NOT NULL,
    IdProducto    INT NOT NULL,
    Tipo          VARCHAR(10) NOT NULL,
    Cantidad      INT NOT NULL,
    Motivo        VARCHAR(150) NOT NULL,
    Responsable   VARCHAR(80)  NOT NULL,
    IdPedido      INT NULL,
    Fecha         DATETIME NOT NULL CONSTRAINT DF_MOVIMIENTO_Fecha DEFAULT GETDATE(),
    CONSTRAINT PK_MOVIMIENTO_INVENTARIO PRIMARY KEY (IdMovimiento),
    CONSTRAINT FK_MOVIMIENTO_PRODUCTO FOREIGN KEY (IdProducto) REFERENCES PRODUCTO (IdProducto),
    CONSTRAINT FK_MOVIMIENTO_PEDIDO FOREIGN KEY (IdPedido) REFERENCES PEDIDO (IdPedido),
    CONSTRAINT CK_MOVIMIENTO_Tipo CHECK (Tipo IN ('ENTRADA', 'SALIDA', 'AJUSTE')),
    CONSTRAINT CK_MOVIMIENTO_Cantidad CHECK (Cantidad <> 0),
    CONSTRAINT CK_MOVIMIENTO_Signo CHECK ((Tipo = 'ENTRADA' AND Cantidad > 0)
                                          OR (Tipo = 'SALIDA' AND Cantidad < 0)
                                          OR Tipo = 'AJUSTE')
);

-- RESEÑA: calificación de 1 a 5
-- Cada cliente puede reseñar una vez cada producto.
CREATE TABLE RESENA (
    IdResena      INT IDENTITY(1,1) NOT NULL,
    IdCliente     INT NOT NULL,
    IdProducto    INT NOT NULL,
    Calificacion  TINYINT NOT NULL,
    Comentario    VARCHAR(300) NULL,
    Fecha         DATETIME NOT NULL CONSTRAINT DF_RESENA_Fecha DEFAULT GETDATE(),
    CONSTRAINT PK_RESENA PRIMARY KEY (IdResena),
    CONSTRAINT UQ_RESENA_Cliente_Producto UNIQUE (IdCliente, IdProducto),
    CONSTRAINT FK_RESENA_CLIENTE FOREIGN KEY (IdCliente) REFERENCES CLIENTE (IdCliente),
    CONSTRAINT FK_RESENA_PRODUCTO FOREIGN KEY (IdProducto) REFERENCES PRODUCTO (IdProducto),
    CONSTRAINT CK_RESENA_Calificacion CHECK (Calificacion BETWEEN 1 AND 5)
);

-- AUDITORIA_PRODUCTO: la llena el trigger (script 04)
-- Valor anterior, valor nuevo, fecha y usuario
CREATE TABLE AUDITORIA_PRODUCTO (
    IdAuditoria    INT IDENTITY(1,1) NOT NULL,
    IdProducto     INT NOT NULL,
    Campo          VARCHAR(30)  NOT NULL,
    ValorAnterior  VARCHAR(100) NULL,
    ValorNuevo     VARCHAR(100) NULL,
    Fecha          DATETIME NOT NULL CONSTRAINT DF_AUDITORIA_Fecha DEFAULT GETDATE(),
    Usuario        VARCHAR(128) NOT NULL CONSTRAINT DF_AUDITORIA_Usuario DEFAULT CURRENT_USER,
    CONSTRAINT PK_AUDITORIA_PRODUCTO PRIMARY KEY (IdAuditoria)
);
GO


/* ====================================================================
   ÍNDICES NO AGRUPADOS
   Cuatro índices apoyan las consultas por fecha, cliente, producto y categoría.
   Las lecturas lógicas y los planes se comprueban desde 07_2_1_exec_comprobaciones_y_pruebas.sql.
   ==================================================================== */

-- Búsqueda de pedidos por fecha y estado.
CREATE NONCLUSTERED INDEX IX_PEDIDO_Fecha_Estado
ON PEDIDO (Fecha, Estado);

-- Búsqueda de pedidos por cliente.
CREATE NONCLUSTERED INDEX IX_PEDIDO_IdCliente
ON PEDIDO (IdCliente);

-- Búsqueda de líneas de pedido por producto.
CREATE NONCLUSTERED INDEX IX_PEDIDO_LINEA_IdProducto
ON PEDIDO_LINEA (IdProducto);

-- Búsqueda de productos por categoría.
CREATE NONCLUSTERED INDEX IX_PRODUCTO_IdCategoria
ON PRODUCTO (IdCategoria);
GO


/* ====================================================================
   VERIFICACIÓN DEL ESQUEMA
   Resultado esperado: 20 tablas.
   ==================================================================== */
SELECT TABLE_NAME "Tabla"
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;
