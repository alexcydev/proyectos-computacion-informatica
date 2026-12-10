USE master;
GO

IF DB_ID('BD_PIZZERIA') IS NOT NULL
BEGIN
    ALTER DATABASE BD_IMPASTO SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE BD_IMPASTO;
END
GO

CREATE DATABASE BD_IMPASTO;
GO

USE BD_IMPASTO;
GO

CREATE TABLE Usuarios (
    IdUsuario INT IDENTITY(1,1) PRIMARY KEY,
    NombreUsuario VARCHAR(30) NOT NULL UNIQUE,
    ClaveHash VARBINARY(32) NOT NULL,
    NombreCompleto NVARCHAR(100) NOT NULL,
    Estado BIT NOT NULL DEFAULT 1
);
GO

CREATE TABLE Categorias (
    IdCategoria INT IDENTITY(1,1) PRIMARY KEY,
    Nombre NVARCHAR(50) NOT NULL UNIQUE,
    TieneTamanio BIT NOT NULL DEFAULT 0
);
GO

CREATE TABLE Tamanios (
    IdTamanio INT IDENTITY(1,1) PRIMARY KEY,
    Nombre NVARCHAR(20) NOT NULL UNIQUE
);
GO

CREATE TABLE Productos (
    IdProducto INT IDENTITY(1,1) PRIMARY KEY,
    IdCategoria INT NOT NULL REFERENCES Categorias(IdCategoria),
    IdTamanio INT NULL REFERENCES Tamanios(IdTamanio),
    Nombre NVARCHAR(100) NOT NULL,
    Descripcion NVARCHAR(250) NULL,
    Precio DECIMAL(10,2) NOT NULL CHECK (Precio > 0),
    Stock INT NOT NULL DEFAULT 0 CHECK (Stock >= 0),
    Estado BIT NOT NULL DEFAULT 1,
    CONSTRAINT UQ_Productos_Nombre_Tamanio UNIQUE (Nombre, IdTamanio)
);
GO

CREATE TABLE PromocionDetalle (
    IdPromocion INT NOT NULL REFERENCES Productos(IdProducto),
    IdProducto INT NOT NULL REFERENCES Productos(IdProducto),
    Cantidad INT NOT NULL CHECK (Cantidad > 0),
    PRIMARY KEY (IdPromocion, IdProducto),
    CHECK (IdPromocion <> IdProducto)
);
GO

CREATE TABLE Clientes (
    IdCliente INT IDENTITY(1,1) PRIMARY KEY,
    Dni CHAR(8) NOT NULL UNIQUE CHECK (Dni NOT LIKE '%[^0-9]%' AND LEN(Dni) = 8),
    Nombres NVARCHAR(60) NOT NULL,
    Apellidos NVARCHAR(60) NOT NULL
);
GO

CREATE TABLE Correlativos (
    Serie CHAR(4) PRIMARY KEY,
    UltimoNumero INT NOT NULL DEFAULT 0
);
GO

CREATE TABLE Ventas (
    IdVenta INT IDENTITY(1,1) PRIMARY KEY,
    NumeroBoleta VARCHAR(15) NULL,
    FechaVenta DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
    IdCliente INT NULL REFERENCES Clientes(IdCliente),
    IdUsuario INT NOT NULL REFERENCES Usuarios(IdUsuario),
    TipoAtencion VARCHAR(12) NOT NULL CHECK (TipoAtencion IN ('En local', 'Para llevar')),
    MetodoPago VARCHAR(10) NOT NULL CHECK (MetodoPago IN ('Efectivo', 'Yape/Plin', 'Tarjeta')),
    Subtotal DECIMAL(10,2) NOT NULL,
    Igv DECIMAL(10,2) NOT NULL,
    Total DECIMAL(10,2) NOT NULL,
    MontoRecibido DECIMAL(10,2) NULL,
    Vuelto DECIMAL(10,2) NULL,
    CHECK (NumeroBoleta IS NULL OR IdCliente IS NOT NULL)
);
GO

CREATE UNIQUE INDEX UX_Ventas_NumeroBoleta
ON Ventas(NumeroBoleta)
WHERE NumeroBoleta IS NOT NULL;
GO

CREATE TABLE DetalleVentas (
    IdDetalle INT IDENTITY(1,1) PRIMARY KEY,
    IdVenta INT NOT NULL REFERENCES Ventas(IdVenta),
    IdProducto INT NOT NULL REFERENCES Productos(IdProducto),
    Cantidad INT NOT NULL CHECK (Cantidad BETWEEN 1 AND 20),
    PrecioUnitario DECIMAL(10,2) NOT NULL,
    Subtotal DECIMAL(10,2) NOT NULL
);
GO

CREATE TABLE PedidosCocina (
    IdPedido INT IDENTITY(1,1) PRIMARY KEY,
    IdVenta INT NOT NULL UNIQUE REFERENCES Ventas(IdVenta),
    Estado VARCHAR(10) NOT NULL DEFAULT 'Pendiente'
        CHECK (Estado IN ('Pendiente', 'En horno', 'Listo', 'Entregado')),
    FechaCreacion DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
    FechaActualizacion DATETIME2(0) NULL
);
GO

INSERT INTO Usuarios (NombreUsuario, ClaveHash, NombreCompleto) VALUES
('cajero1', HASHBYTES('SHA2_256', N'Caja123*'), N'Cajero Uno'),
('cajero2', HASHBYTES('SHA2_256', N'Caja123*'), N'Cajero Dos');
GO

INSERT INTO Categorias (Nombre, TieneTamanio) VALUES
(N'Pizzas', 1),
(N'Bebidas', 0),
(N'Acompañamientos', 0),
(N'Promociones', 0);
GO

INSERT INTO Tamanios (Nombre) VALUES
(N'Personal'),
(N'Mediana'),
(N'Familiar');
GO

INSERT INTO Correlativos (Serie, UltimoNumero) VALUES ('B001', 0);
GO

INSERT INTO Productos (IdCategoria, IdTamanio, Nombre, Descripcion, Precio, Stock) VALUES
(1, 1, N'Pizza Pepperoni', N'Salsa de tomate, queso mozzarella y pepperoni', 18.90, 50),
(1, 2, N'Pizza Pepperoni', N'Salsa de tomate, queso mozzarella y pepperoni', 32.90, 50),
(1, 3, N'Pizza Pepperoni', N'Salsa de tomate, queso mozzarella y pepperoni', 44.90, 50),
(1, 1, N'Pizza Hawaiana', N'Salsa de tomate, queso mozzarella, jamón y piña', 17.90, 50),
(1, 2, N'Pizza Hawaiana', N'Salsa de tomate, queso mozzarella, jamón y piña', 31.90, 50),
(1, 3, N'Pizza Hawaiana', N'Salsa de tomate, queso mozzarella, jamón y piña', 43.90, 50),
(2, NULL, N'Gaseosa 500 ml', NULL, 4.50, 100),
(2, NULL, N'Gaseosa 1.5 L', NULL, 9.50, 80),
(2, NULL, N'Agua mineral 625 ml', NULL, 3.50, 100),
(3, NULL, N'Pan al ajo', N'Seis unidades con mantequilla de ajo', 9.90, 40),
(3, NULL, N'Papas fritas', N'Porción grande', 10.90, 40),
(3, NULL, N'Rollos de pepperoni', N'Ocho unidades con salsa', 14.90, 30),
(3, NULL, N'Alitas BBQ', N'Seis alitas con salsa BBQ', 16.90, 30),
(4, NULL, N'Promo Pareja', N'Pizza Pepperoni mediana, gaseosa 1.5 L y pan al ajo', 46.90, 0),
(4, NULL, N'Promo Familiar', N'Pizza Hawaiana familiar, dos gaseosas 1.5 L y papas fritas', 64.90, 0);
GO

INSERT INTO PromocionDetalle (IdPromocion, IdProducto, Cantidad) VALUES
(14, 2, 1),
(14, 8, 1),
(14, 10, 1),
(15, 6, 1),
(15, 8, 2),
(15, 11, 1);
GO

INSERT INTO Clientes (Dni, Nombres, Apellidos) VALUES
('70123456', N'Carlos', N'Ramírez'),
('45678912', N'Lucía', N'Torres');
GO

SELECT p.IdProducto, c.Nombre AS Categoria, p.Nombre, t.Nombre AS Tamanio, p.Precio, p.Stock, p.Estado
FROM Productos p
INNER JOIN Categorias c ON c.IdCategoria = p.IdCategoria
LEFT JOIN Tamanios t ON t.IdTamanio = p.IdTamanio
ORDER BY p.IdProducto;
GO