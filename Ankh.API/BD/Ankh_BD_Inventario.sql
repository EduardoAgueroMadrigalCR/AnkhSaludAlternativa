
USE MacrobioticaDB;
GO

IF OBJECT_ID('dbo.Proveedores', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[Proveedores] (
    [Id]                       UNIQUEIDENTIFIER NOT NULL,
    [RazonSocial]              VARCHAR(150)     NOT NULL,
    [IdentificacionTributaria] VARCHAR(30)      NOT NULL,
    [ContactoNombre]           VARCHAR(100)     NULL,
    [Telefono]                 VARCHAR(30)      NOT NULL,
    [Correo]                   VARCHAR(150)     NOT NULL,
    [Direccion]                VARCHAR(250)     NULL,
    [Ubicacion]                VARCHAR(100)     NULL,
    [FechaCreacion]            DATETIME         NOT NULL CONSTRAINT [DF_Proveedores_FechaCreacion] DEFAULT (GETDATE()),
    [FechaModificacion]        DATETIME         NULL,
    [UsuarioCrea]              UNIQUEIDENTIFIER NULL,
    [UsuarioModifica]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_Proveedores] PRIMARY KEY CLUSTERED ([Id] ASC),
    CONSTRAINT [UQ_Proveedores_Identificacion] UNIQUE ([IdentificacionTributaria])
);
END
GO

IF OBJECT_ID('dbo.ProveedoresMarcas', 'U') IS NULL
BEGIN

CREATE TABLE [dbo].[ProveedoresMarcas] (
    [IdProveedor] UNIQUEIDENTIFIER NOT NULL,
    [IdMarca]     UNIQUEIDENTIFIER NOT NULL,
    CONSTRAINT [PK_ProveedoresMarcas] PRIMARY KEY CLUSTERED ([IdProveedor] ASC, [IdMarca] ASC),
    CONSTRAINT [FK_ProveedoresMarcas_Proveedores] FOREIGN KEY ([IdProveedor]) REFERENCES [dbo].[Proveedores] ([Id]),
    CONSTRAINT [FK_ProveedoresMarcas_Marcas] FOREIGN KEY ([IdMarca]) REFERENCES [dbo].[Marcas] ([Id])
);
END
GO

IF OBJECT_ID('dbo.Ingresos', 'U') IS NULL
BEGIN

CREATE TABLE [dbo].[Ingresos] (
    [Id]              UNIQUEIDENTIFIER NOT NULL,
    [Consecutivo]     INT IDENTITY(1,1) NOT NULL,
    [Numero]          AS ('ENT-' + RIGHT('000000' + CAST([Consecutivo] AS VARCHAR(10)), 6)) PERSISTED,
    [IdProveedor]     UNIQUEIDENTIFIER NOT NULL,
    [IdProducto]      UNIQUEIDENTIFIER NOT NULL,
    [Cantidad]        INT              NOT NULL,
    [PrecioCompra]    DECIMAL(12,2)    NOT NULL,
    [Fecha]           DATETIME         NOT NULL CONSTRAINT [DF_Ingresos_Fecha] DEFAULT (GETDATE()),
    [IdUsuario]       UNIQUEIDENTIFIER NULL,
    [Estado]          VARCHAR(20)      NOT NULL CONSTRAINT [DF_Ingresos_Estado] DEFAULT ('Registrada'),
    [FechaAnulacion]  DATETIME         NULL,
    [MotivoAnulacion] VARCHAR(300)     NULL,
    [IdUsuarioAnula]  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_Ingresos] PRIMARY KEY CLUSTERED ([Id] ASC),
    CONSTRAINT [UQ_Ingresos_Consecutivo] UNIQUE ([Consecutivo]),
    CONSTRAINT [FK_Ingresos_Proveedores] FOREIGN KEY ([IdProveedor]) REFERENCES [dbo].[Proveedores] ([Id]),
    CONSTRAINT [FK_Ingresos_Productos] FOREIGN KEY ([IdProducto]) REFERENCES [dbo].[Productos] ([Id]),
    CONSTRAINT [CK_Ingresos_Cantidad] CHECK ([Cantidad] > 0),
    CONSTRAINT [CK_Ingresos_Precio] CHECK ([PrecioCompra] > 0)
);
END
GO

IF OBJECT_ID('dbo.MovimientosInventario', 'U') IS NULL
BEGIN

CREATE TABLE [dbo].[MovimientosInventario] (
    [Id]            BIGINT IDENTITY(1,1) NOT NULL,
    [IdProducto]    UNIQUEIDENTIFIER NOT NULL,
    [Tipo]          VARCHAR(30)      NOT NULL,
    [Cantidad]      INT              NOT NULL,
    [StockAnterior] INT              NOT NULL,
    [StockNuevo]    INT              NOT NULL,
    [Motivo]        VARCHAR(300)     NULL,
    [IdReferencia]  UNIQUEIDENTIFIER NULL,
    [NumeroFactura] VARCHAR(30)      NULL,
    [Revertido]     BIT              NOT NULL CONSTRAINT [DF_Movimientos_Revertido] DEFAULT (0),
    [Fecha]         DATETIME         NOT NULL CONSTRAINT [DF_Movimientos_Fecha] DEFAULT (GETDATE()),
    [IdUsuario]     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_MovimientosInventario] PRIMARY KEY CLUSTERED ([Id] ASC),
    CONSTRAINT [FK_Movimientos_Productos] FOREIGN KEY ([IdProducto]) REFERENCES [dbo].[Productos] ([Id])
);
END
GO

IF OBJECT_ID('dbo.SolicitudesAjuste', 'U') IS NULL
BEGIN

CREATE TABLE [dbo].[SolicitudesAjuste] (
    [Id]              UNIQUEIDENTIFIER NOT NULL,
    [IdProducto]      UNIQUEIDENTIFIER NOT NULL,
    [Cantidad]        INT              NOT NULL,
    [Motivo]          VARCHAR(300)     NOT NULL,
    [IdSolicitante]   UNIQUEIDENTIFIER NULL,
    [FechaSolicitud]  DATETIME         NOT NULL CONSTRAINT [DF_SolicitudesAjuste_Fecha] DEFAULT (GETDATE()),
    [Estado]          VARCHAR(20)      NOT NULL CONSTRAINT [DF_SolicitudesAjuste_Estado] DEFAULT ('Pendiente'),
    [IdResolutor]     UNIQUEIDENTIFIER NULL,
    [FechaResolucion] DATETIME         NULL,
    CONSTRAINT [PK_SolicitudesAjuste] PRIMARY KEY CLUSTERED ([Id] ASC),
    CONSTRAINT [FK_SolicitudesAjuste_Productos] FOREIGN KEY ([IdProducto]) REFERENCES [dbo].[Productos] ([Id])
);
END
GO

IF OBJECT_ID('dbo.AlertasInventario', 'U') IS NULL
BEGIN

CREATE TABLE [dbo].[AlertasInventario] (
    [Id]                UNIQUEIDENTIFIER NOT NULL,
    [Tipo]              VARCHAR(30)      NOT NULL,
    [Destino]           VARCHAR(20)      NOT NULL,
    [IdProducto]        UNIQUEIDENTIFIER NULL,
    [Mensaje]           VARCHAR(400)     NOT NULL,
    [Estado]            VARCHAR(20)      NOT NULL CONSTRAINT [DF_Alertas_Estado] DEFAULT ('Abierta'),
    [FechaCreacion]     DATETIME         NOT NULL CONSTRAINT [DF_Alertas_Fecha] DEFAULT (GETDATE()),
    [FechaResolucion]   DATETIME         NULL,
    [IdUsuarioResuelve] UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_AlertasInventario] PRIMARY KEY CLUSTERED ([Id] ASC)
);
END
GO

IF OBJECT_ID('dbo.ConteosProgramados', 'U') IS NULL
BEGIN

CREATE TABLE [dbo].[ConteosProgramados] (
    [Id]              UNIQUEIDENTIFIER NOT NULL,
    [Nombre]          VARCHAR(100)     NOT NULL,
    [FechaProgramada] DATE             NOT NULL,
    [IdCategoria]     UNIQUEIDENTIFIER NULL,
    [Estado]          VARCHAR(20)      NOT NULL CONSTRAINT [DF_ConteosProgramados_Estado] DEFAULT ('Programado'),
    [FechaHabilitado] DATETIME         NULL,
    [FechaCompletado] DATETIME         NULL,
    [UsuarioCrea]     UNIQUEIDENTIFIER NULL,
    [FechaCreacion]   DATETIME         NOT NULL CONSTRAINT [DF_ConteosProgramados_Fecha] DEFAULT (GETDATE()),
    CONSTRAINT [PK_ConteosProgramados] PRIMARY KEY CLUSTERED ([Id] ASC)
);
END
GO

IF OBJECT_ID('dbo.ConteosFisicos', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[ConteosFisicos] (
    [Id]                  UNIQUEIDENTIFIER NOT NULL,
    [IdConteoProgramado]  UNIQUEIDENTIFIER NULL,
    [Fecha]               DATETIME         NOT NULL CONSTRAINT [DF_ConteosFisicos_Fecha] DEFAULT (GETDATE()),
    [IdUsuario]           UNIQUEIDENTIFIER NULL,
    [TotalProductos]      INT              NOT NULL CONSTRAINT [DF_ConteosFisicos_Total] DEFAULT (0),
    [Discrepancias]       INT              NOT NULL CONSTRAINT [DF_ConteosFisicos_Disc] DEFAULT (0),
    CONSTRAINT [PK_ConteosFisicos] PRIMARY KEY CLUSTERED ([Id] ASC)
);
END
GO

IF OBJECT_ID('dbo.ConteosFisicosDetalle', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[ConteosFisicosDetalle] (
    [Id]              BIGINT IDENTITY(1,1) NOT NULL,
    [IdConteo]        UNIQUEIDENTIFIER NOT NULL,
    [IdProducto]      UNIQUEIDENTIFIER NOT NULL,
    [StockSistema]    INT              NOT NULL,
    [CantidadContada] INT              NOT NULL,
    [Diferencia]      INT              NOT NULL,
    CONSTRAINT [PK_ConteosFisicosDetalle] PRIMARY KEY CLUSTERED ([Id] ASC),
    CONSTRAINT [FK_ConteosDetalle_Conteos] FOREIGN KEY ([IdConteo]) REFERENCES [dbo].[ConteosFisicos] ([Id]),
    CONSTRAINT [FK_ConteosDetalle_Productos] FOREIGN KEY ([IdProducto]) REFERENCES [dbo].[Productos] ([Id])
);
END
GO

IF OBJECT_ID('dbo.Ventas', 'U') IS NULL
BEGIN

CREATE TABLE [dbo].[Ventas] (
    [Id]              UNIQUEIDENTIFIER NOT NULL,
    [Consecutivo]     INT IDENTITY(1,1) NOT NULL,
    [Numero]          AS ('VEN-' + RIGHT('000000' + CAST([Consecutivo] AS VARCHAR(10)), 6)) PERSISTED,
    [Fecha]           DATETIME         NOT NULL CONSTRAINT [DF_Ventas_Fecha] DEFAULT (GETDATE()),
    [IdUsuario]       UNIQUEIDENTIFIER NULL,
    [Cliente]         VARCHAR(150)     NULL,
    [Total]           DECIMAL(14,2)    NOT NULL CONSTRAINT [DF_Ventas_Total] DEFAULT (0),
    [Estado]          VARCHAR(20)      NOT NULL CONSTRAINT [DF_Ventas_Estado] DEFAULT ('Confirmada'),
    [FechaAnulacion]  DATETIME         NULL,
    [MotivoAnulacion] VARCHAR(300)     NULL,
    [IdUsuarioAnula]  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_Ventas] PRIMARY KEY CLUSTERED ([Id] ASC),
    CONSTRAINT [UQ_Ventas_Consecutivo] UNIQUE ([Consecutivo])
);
END
GO

IF OBJECT_ID('dbo.VentasDetalle', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[VentasDetalle] (
    [Id]             BIGINT IDENTITY(1,1) NOT NULL,
    [IdVenta]        UNIQUEIDENTIFIER NOT NULL,
    [IdProducto]     UNIQUEIDENTIFIER NOT NULL,
    [Cantidad]       INT              NOT NULL,
    [PrecioUnitario] DECIMAL(12,2)    NOT NULL,
    CONSTRAINT [PK_VentasDetalle] PRIMARY KEY CLUSTERED ([Id] ASC),
    CONSTRAINT [FK_VentasDetalle_Ventas] FOREIGN KEY ([IdVenta]) REFERENCES [dbo].[Ventas] ([Id]),
    CONSTRAINT [FK_VentasDetalle_Productos] FOREIGN KEY ([IdProducto]) REFERENCES [dbo].[Productos] ([Id]),
    CONSTRAINT [CK_VentasDetalle_Cantidad] CHECK ([Cantidad] > 0)
);
END
GO

IF OBJECT_ID('dbo.Facturas', 'U') IS NULL
BEGIN

CREATE TABLE [dbo].[Facturas] (
    [Id]              UNIQUEIDENTIFIER NOT NULL,
    [Consecutivo]     INT IDENTITY(1,1) NOT NULL,
    [Numero]          AS ('FAC-' + RIGHT('000000' + CAST([Consecutivo] AS VARCHAR(10)), 6)) PERSISTED,
    [IdVenta]         UNIQUEIDENTIFIER NOT NULL,
    [Fecha]           DATETIME         NOT NULL CONSTRAINT [DF_Facturas_Fecha] DEFAULT (GETDATE()),
    [Total]           DECIMAL(14,2)    NOT NULL CONSTRAINT [DF_Facturas_Total] DEFAULT (0),
    [Estado]          VARCHAR(20)      NOT NULL CONSTRAINT [DF_Facturas_Estado] DEFAULT ('Emitida'),
    [FechaAnulacion]  DATETIME         NULL,
    [MotivoAnulacion] VARCHAR(300)     NULL,
    [IdUsuario]       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_Facturas] PRIMARY KEY CLUSTERED ([Id] ASC),
    CONSTRAINT [UQ_Facturas_Consecutivo] UNIQUE ([Consecutivo]),
    CONSTRAINT [FK_Facturas_Ventas] FOREIGN KEY ([IdVenta]) REFERENCES [dbo].[Ventas] ([Id])
);
END
GO

IF OBJECT_ID('dbo.FacturasDetalle', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[FacturasDetalle] (
    [Id]             BIGINT IDENTITY(1,1) NOT NULL,
    [IdFactura]      UNIQUEIDENTIFIER NOT NULL,
    [IdProducto]     UNIQUEIDENTIFIER NOT NULL,
    [Cantidad]       INT              NOT NULL,
    [PrecioUnitario] DECIMAL(12,2)    NOT NULL,
    CONSTRAINT [PK_FacturasDetalle] PRIMARY KEY CLUSTERED ([Id] ASC),
    CONSTRAINT [FK_FacturasDetalle_Facturas] FOREIGN KEY ([IdFactura]) REFERENCES [dbo].[Facturas] ([Id]),
    CONSTRAINT [FK_FacturasDetalle_Productos] FOREIGN KEY ([IdProducto]) REFERENCES [dbo].[Productos] ([Id])
);
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Movimientos_Producto')
    CREATE INDEX [IX_Movimientos_Producto] ON [dbo].[MovimientosInventario] ([IdProducto], [Fecha] DESC);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Movimientos_Referencia')
    CREATE INDEX [IX_Movimientos_Referencia] ON [dbo].[MovimientosInventario] ([IdReferencia]);
GO


IF COL_LENGTH('dbo.Productos', 'StockMinimo') IS NULL
    ALTER TABLE [dbo].[Productos] ADD [StockMinimo] INT NOT NULL CONSTRAINT [DF_Productos_StockMinimo] DEFAULT (5);
GO


INSERT INTO [dbo].[Configuracion] (Clave, Valor, Descripcion)
SELECT v.Clave, v.Valor, v.Descripcion FROM (VALUES
    ('LimiteAjusteManual',   50, 'Unidades maximas de un ajuste manual sin aprobacion del administrador (RF-16)'),
    ('HorasAnulacionIngreso', 24, 'Horas permitidas para anular un comprobante de entrada (RF-15)')
) AS v(Clave, Valor, Descripcion)
WHERE NOT EXISTS (SELECT 1 FROM [dbo].[Configuracion] c WHERE c.Clave = v.Clave);
GO


IF NOT EXISTS (SELECT 1 FROM [dbo].[Modulos] WHERE Nombre = 'Proveedores')
    INSERT INTO [dbo].[Modulos] (Nombre) VALUES ('Proveedores');
GO
INSERT INTO [dbo].[RolesxModulo] (IdRol, IdModulo)
SELECT r.Id, m.Id FROM [dbo].[Roles] r CROSS JOIN [dbo].[Modulos] m
WHERE m.Nombre = 'Proveedores' AND r.Nombre IN ('Administrador', 'Encargado de Inventario')
  AND NOT EXISTS (SELECT 1 FROM [dbo].[RolesxModulo] x WHERE x.IdRol = r.Id AND x.IdModulo = m.Id);
GO

IF OBJECT_ID('dbo.RegistrarMovimientoInventario') IS NOT NULL DROP PROCEDURE [dbo].[RegistrarMovimientoInventario];
GO

CREATE PROCEDURE [dbo].[RegistrarMovimientoInventario]
@IdProducto    UNIQUEIDENTIFIER,
@Tipo          VARCHAR(30),
@Cantidad      INT,                 
@Motivo        VARCHAR(300) = NULL,
@IdReferencia  UNIQUEIDENTIFIER = NULL,
@IdUsuario     UNIQUEIDENTIFIER = NULL,
@NumeroFactura VARCHAR(30) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Anterior INT, @Nuevo INT, @Nombre VARCHAR(150), @Msg NVARCHAR(400);

    SELECT @Anterior = Stock, @Nombre = Nombre
    FROM [dbo].[Productos] WITH (UPDLOCK, ROWLOCK) WHERE Id = @IdProducto;

    IF @Anterior IS NULL
        THROW 50083, N'El producto no existe', 1;

    SET @Nuevo = @Anterior + @Cantidad;
    IF @Nuevo < 0
    BEGIN
        SET @Msg = CONCAT(N'Stock insuficiente para "', @Nombre, N'". Disponible: ', @Anterior);
        THROW 50120, @Msg, 1;
    END

    UPDATE [dbo].[Productos]
    SET Stock = @Nuevo, FechaModificacion = GETDATE(), UsuarioModifica = @IdUsuario
    WHERE Id = @IdProducto;

    INSERT INTO [dbo].[MovimientosInventario]
        (IdProducto, Tipo, Cantidad, StockAnterior, StockNuevo, Motivo, IdReferencia, NumeroFactura, IdUsuario)
    VALUES
        (@IdProducto, @Tipo, @Cantidad, @Anterior, @Nuevo, @Motivo, @IdReferencia, @NumeroFactura, @IdUsuario);

    EXEC [dbo].[EvaluarAlertaStock] @IdProducto;
END
GO

IF OBJECT_ID('dbo.EvaluarAlertaStock') IS NOT NULL DROP PROCEDURE [dbo].[EvaluarAlertaStock];
GO

CREATE PROCEDURE [dbo].[EvaluarAlertaStock]
@IdProducto UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Stock INT, @Minimo INT, @Nombre VARCHAR(150), @Descontinuado BIT, @Msg VARCHAR(400);

    SELECT @Stock = Stock, @Minimo = StockMinimo, @Nombre = Nombre, @Descontinuado = Descontinuado
    FROM [dbo].[Productos] WHERE Id = @IdProducto;

    IF @Stock IS NULL RETURN;

    IF @Descontinuado = 0 AND @Stock < @Minimo
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM [dbo].[AlertasInventario]
                       WHERE IdProducto = @IdProducto AND Tipo = 'StockBajo' AND Estado = 'Abierta')
        BEGIN
            SET @Msg = CONCAT('Reabastecer "', @Nombre, '": quedan ', @Stock, ' unidades (minimo ', @Minimo, ')');
            INSERT INTO [dbo].[AlertasInventario] (Id, Tipo, Destino, IdProducto, Mensaje)
            VALUES (NEWID(), 'StockBajo', 'Inventario', @IdProducto, @Msg);
        END
    END
    ELSE
    BEGIN
        UPDATE [dbo].[AlertasInventario]
        SET Estado = 'Resuelta', FechaResolucion = GETDATE()
        WHERE IdProducto = @IdProducto AND Tipo = 'StockBajo' AND Estado = 'Abierta';
    END
END
GO

IF OBJECT_ID('dbo.VerificarInventario') IS NOT NULL DROP PROCEDURE [dbo].[VerificarInventario];
GO

CREATE PROCEDURE [dbo].[VerificarInventario]
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Creadas INT = 0, @Habilitados INT = 0;


    INSERT INTO [dbo].[AlertasInventario] (Id, Tipo, Destino, IdProducto, Mensaje)
    SELECT NEWID(), 'StockBajo', 'Inventario', p.Id,
           CONCAT('Reabastecer "', p.Nombre, '": quedan ', p.Stock, ' unidades (minimo ', p.StockMinimo, ')')
    FROM [dbo].[Productos] p
    WHERE p.Descontinuado = 0 AND p.Stock < p.StockMinimo
      AND NOT EXISTS (SELECT 1 FROM [dbo].[AlertasInventario] a
                      WHERE a.IdProducto = p.Id AND a.Tipo = 'StockBajo' AND a.Estado = 'Abierta');
    SET @Creadas = @@ROWCOUNT;


    UPDATE a
    SET a.Estado = 'Resuelta', a.FechaResolucion = GETDATE()
    FROM [dbo].[AlertasInventario] a
    INNER JOIN [dbo].[Productos] p ON p.Id = a.IdProducto
    WHERE a.Tipo = 'StockBajo' AND a.Estado = 'Abierta'
      AND (p.Descontinuado = 1 OR p.Stock >= p.StockMinimo);


    DECLARE @Habilitar TABLE (Id UNIQUEIDENTIFIER, Nombre VARCHAR(100));
    UPDATE [dbo].[ConteosProgramados]
    SET Estado = 'Habilitado', FechaHabilitado = GETDATE()
    OUTPUT inserted.Id, inserted.Nombre INTO @Habilitar
    WHERE Estado = 'Programado' AND FechaProgramada <= CAST(GETDATE() AS DATE);
    SET @Habilitados = @@ROWCOUNT;

    INSERT INTO [dbo].[AlertasInventario] (Id, Tipo, Destino, Mensaje)
    SELECT NEWID(), 'ConteoProgramado', 'Inventario',
           CONCAT('Inicio el conteo ciclico "', Nombre, '": ya puede registrar el conteo fisico')
    FROM @Habilitar;

    SELECT @Creadas AS AlertasStockCreadas, @Habilitados AS ConteosHabilitados;
END
GO

IF OBJECT_ID('dbo.CrearProveedor') IS NOT NULL DROP PROCEDURE [dbo].[CrearProveedor];
GO

CREATE PROCEDURE [dbo].[CrearProveedor]
@RazonSocial              VARCHAR(150),
@IdentificacionTributaria VARCHAR(30),
@ContactoNombre           VARCHAR(100) = NULL,
@Telefono                 VARCHAR(30),
@Correo                   VARCHAR(150),
@Direccion                VARCHAR(250) = NULL,
@Ubicacion                VARCHAR(100) = NULL,
@Marcas                   VARCHAR(MAX) = NULL,   
@IdUsuario                UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NULLIF(LTRIM(RTRIM(@RazonSocial)), '') IS NULL OR NULLIF(LTRIM(RTRIM(@IdentificacionTributaria)), '') IS NULL
       OR NULLIF(LTRIM(RTRIM(@Telefono)), '') IS NULL OR NULLIF(LTRIM(RTRIM(@Correo)), '') IS NULL
        THROW 50100, N'Complete la razón social, la identificación tributaria y los datos de contacto (teléfono y correo)', 1;


    IF EXISTS (SELECT 1 FROM [dbo].[Proveedores] WHERE IdentificacionTributaria = @IdentificacionTributaria)
        THROW 50101, N'El proveedor ya está registrado', 1;

    DECLARE @Id UNIQUEIDENTIFIER = NEWID();
    BEGIN TRAN
        INSERT INTO [dbo].[Proveedores]
            (Id, RazonSocial, IdentificacionTributaria, ContactoNombre, Telefono, Correo, Direccion, Ubicacion, UsuarioCrea)
        VALUES
            (@Id, @RazonSocial, @IdentificacionTributaria, @ContactoNombre, @Telefono, @Correo, @Direccion, @Ubicacion, @IdUsuario);

        IF NULLIF(LTRIM(RTRIM(@Marcas)), '') IS NOT NULL
            INSERT INTO [dbo].[ProveedoresMarcas] (IdProveedor, IdMarca)
            SELECT DISTINCT @Id, m.Id
            FROM STRING_SPLIT(@Marcas, ',') s
            INNER JOIN [dbo].[Marcas] m ON m.Id = TRY_CAST(LTRIM(RTRIM(s.value)) AS UNIQUEIDENTIFIER);

        INSERT INTO [dbo].[Bitacora] (IdUsuario, Accion, Detalle)
        VALUES (@IdUsuario, 'CREAR_PROVEEDOR', LEFT(@RazonSocial, 300));
    COMMIT TRAN

    SELECT @Id AS Id;
END
GO

IF OBJECT_ID('dbo.ActualizarProveedor') IS NOT NULL DROP PROCEDURE [dbo].[ActualizarProveedor];
GO

CREATE PROCEDURE [dbo].[ActualizarProveedor]
@Id             UNIQUEIDENTIFIER,
@RazonSocial    VARCHAR(150),
@ContactoNombre VARCHAR(100) = NULL,
@Telefono       VARCHAR(30),
@Correo         VARCHAR(150),
@Direccion      VARCHAR(250) = NULL,
@Ubicacion      VARCHAR(100) = NULL,
@Marcas         VARCHAR(MAX) = NULL,   -- NULL = no cambiar; '' = quitar todas
@IdUsuario      UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS (SELECT 1 FROM [dbo].[Proveedores] WHERE Id = @Id)
        THROW 50102, N'El proveedor no existe', 1;
    IF NULLIF(LTRIM(RTRIM(@RazonSocial)), '') IS NULL
       OR NULLIF(LTRIM(RTRIM(@Telefono)), '') IS NULL OR NULLIF(LTRIM(RTRIM(@Correo)), '') IS NULL
        THROW 50100, N'Complete la razón social, la identificación tributaria y los datos de contacto (teléfono y correo)', 1;

    BEGIN TRAN
        UPDATE [dbo].[Proveedores]
        SET RazonSocial = @RazonSocial, ContactoNombre = @ContactoNombre, Telefono = @Telefono, Correo = @Correo,
            Direccion = @Direccion, Ubicacion = @Ubicacion, FechaModificacion = GETDATE(), UsuarioModifica = @IdUsuario
        WHERE Id = @Id;

        IF @Marcas IS NOT NULL
        BEGIN
            DELETE FROM [dbo].[ProveedoresMarcas] WHERE IdProveedor = @Id;
            IF NULLIF(LTRIM(RTRIM(@Marcas)), '') IS NOT NULL
                INSERT INTO [dbo].[ProveedoresMarcas] (IdProveedor, IdMarca)
            SELECT DISTINCT @Id, m.Id
            FROM STRING_SPLIT(@Marcas, ',') s
            INNER JOIN [dbo].[Marcas] m ON m.Id = TRY_CAST(LTRIM(RTRIM(s.value)) AS UNIQUEIDENTIFIER);
        END

        INSERT INTO [dbo].[Bitacora] (IdUsuario, Accion, Detalle)
        VALUES (@IdUsuario, 'ACTUALIZAR_PROVEEDOR', LEFT(@RazonSocial, 300));
    COMMIT TRAN
END
GO

IF OBJECT_ID('dbo.ObtenerProveedorPorId') IS NOT NULL DROP PROCEDURE [dbo].[ObtenerProveedorPorId];
GO

CREATE PROCEDURE [dbo].[ObtenerProveedorPorId]
@Id UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Id, RazonSocial, IdentificacionTributaria, ContactoNombre, Telefono, Correo, Direccion, Ubicacion
    FROM [dbo].[Proveedores] WHERE Id = @Id;

    SELECT m.Id, m.Nombre
    FROM [dbo].[ProveedoresMarcas] pm
    INNER JOIN [dbo].[Marcas] m ON m.Id = pm.IdMarca
    WHERE pm.IdProveedor = @Id
    ORDER BY m.Nombre;
END
GO

IF OBJECT_ID('dbo.BuscarProveedores') IS NOT NULL DROP PROCEDURE [dbo].[BuscarProveedores];
GO

CREATE PROCEDURE [dbo].[BuscarProveedores]
@Texto     VARCHAR(150)     = NULL,
@IdMarca   UNIQUEIDENTIFIER = NULL,
@Ubicacion VARCHAR(100)     = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT p.Id, p.RazonSocial, p.IdentificacionTributaria, p.ContactoNombre, p.Telefono, p.Correo, p.Direccion, p.Ubicacion,
           STUFF((SELECT ', ' + m.Nombre
                  FROM [dbo].[ProveedoresMarcas] pm
                  INNER JOIN [dbo].[Marcas] m ON m.Id = pm.IdMarca
                  WHERE pm.IdProveedor = p.Id
                  ORDER BY m.Nombre
                  FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 2, '') AS Marcas,
           (SELECT COUNT(*)
            FROM [dbo].[Ingresos] i
            INNER JOIN [dbo].[Productos] pr ON pr.Id = i.IdProducto
            WHERE i.IdProveedor = p.Id AND i.Estado = 'Registrada'
              AND (@IdMarca IS NULL OR pr.IdMarca = @IdMarca)) AS Compras
    FROM [dbo].[Proveedores] p
    WHERE (@Texto IS NULL OR p.RazonSocial LIKE '%' + @Texto + '%' OR p.IdentificacionTributaria LIKE '%' + @Texto + '%')
      AND (@IdMarca IS NULL OR EXISTS (SELECT 1 FROM [dbo].[ProveedoresMarcas] pm WHERE pm.IdProveedor = p.Id AND pm.IdMarca = @IdMarca))
      AND (@Ubicacion IS NULL OR p.Ubicacion LIKE '%' + @Ubicacion + '%')
    ORDER BY Compras DESC, p.RazonSocial;
END
GO

IF OBJECT_ID('dbo.ObtenerHistorialProveedor') IS NOT NULL DROP PROCEDURE [dbo].[ObtenerHistorialProveedor];
GO

CREATE PROCEDURE [dbo].[ObtenerHistorialProveedor]
@IdProveedor UNIQUEIDENTIFIER,
@Desde       DATE = NULL,
@Hasta       DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Proveedores] WHERE Id = @IdProveedor)
        THROW 50102, N'El proveedor no existe', 1;

    SELECT i.Id, i.Numero, i.Fecha, pr.CodigoProducto, pr.Nombre AS Producto, i.Cantidad, i.PrecioCompra,
           CAST(i.Cantidad * i.PrecioCompra AS DECIMAL(14,2)) AS Monto,
           CASE i.Estado WHEN 'Registrada' THEN 'Cumplida' ELSE 'Anulada' END AS Estado
    FROM [dbo].[Ingresos] i
    INNER JOIN [dbo].[Productos] pr ON pr.Id = i.IdProducto
    WHERE i.IdProveedor = @IdProveedor
      AND (@Desde IS NULL OR i.Fecha >= @Desde)
      AND (@Hasta IS NULL OR i.Fecha < DATEADD(DAY, 1, CAST(@Hasta AS DATETIME)))
    ORDER BY i.Fecha DESC;
END
GO

IF OBJECT_ID('dbo.RegistrarIngreso') IS NOT NULL DROP PROCEDURE [dbo].[RegistrarIngreso];
GO

CREATE PROCEDURE [dbo].[RegistrarIngreso]
@IdProveedor       UNIQUEIDENTIFIER,
@IdProducto        UNIQUEIDENTIFIER,
@Cantidad          INT,
@PrecioCompra      DECIMAL(12,2),
@ConfirmarRelacion BIT = 0,
@IdUsuario         UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @Cantidad IS NULL OR @Cantidad <= 0
        THROW 50110, N'La cantidad debe ser mayor a cero', 1;
    IF @PrecioCompra IS NULL OR @PrecioCompra <= 0
        THROW 50111, N'El precio de compra debe ser mayor a cero', 1;

    DECLARE @RazonSocial VARCHAR(150) = (SELECT RazonSocial FROM [dbo].[Proveedores] WHERE Id = @IdProveedor);
    IF @RazonSocial IS NULL
        THROW 50102, N'El proveedor no existe', 1;

    DECLARE @IdMarca UNIQUEIDENTIFIER, @Nombre VARCHAR(150), @MarcaNombre VARCHAR(100);
    SELECT @IdMarca = p.IdMarca, @Nombre = p.Nombre, @MarcaNombre = m.Nombre
    FROM [dbo].[Productos] p INNER JOIN [dbo].[Marcas] m ON m.Id = p.IdMarca
    WHERE p.Id = @IdProducto;
    IF @IdMarca IS NULL
        THROW 50083, N'El producto no existe', 1;

    DECLARE @Relacionado BIT = CASE WHEN EXISTS (SELECT 1 FROM [dbo].[ProveedoresMarcas]
                                                 WHERE IdProveedor = @IdProveedor AND IdMarca = @IdMarca) THEN 1 ELSE 0 END;
    IF @Relacionado = 0 AND @ConfirmarRelacion = 0
    BEGIN
        DECLARE @Aviso NVARCHAR(400) = CONCAT(N'El producto "', @Nombre, N'" (marca ', @MarcaNombre,
            N') no figura en el catálogo de marcas del proveedor "', @RazonSocial,
            N'". ¿Desea confirmar la relación producto-proveedor?');
        SELECT CAST(1 AS BIT) AS RequiereConfirmacion, @Aviso AS Mensaje,
               CAST(NULL AS UNIQUEIDENTIFIER) AS IdIngreso, CAST(NULL AS VARCHAR(20)) AS Numero, CAST(NULL AS INT) AS StockNuevo;
        RETURN;
    END

    DECLARE @IdIngreso UNIQUEIDENTIFIER = NEWID(), @Numero VARCHAR(20), @StockNuevo INT, @Motivo VARCHAR(300);
    BEGIN TRAN
        IF @Relacionado = 0
            INSERT INTO [dbo].[ProveedoresMarcas] (IdProveedor, IdMarca) VALUES (@IdProveedor, @IdMarca);

        INSERT INTO [dbo].[Ingresos] (Id, IdProveedor, IdProducto, Cantidad, PrecioCompra, IdUsuario)
        VALUES (@IdIngreso, @IdProveedor, @IdProducto, @Cantidad, @PrecioCompra, @IdUsuario);

        SELECT @Numero = Numero FROM [dbo].[Ingresos] WHERE Id = @IdIngreso;
        SET @Motivo = CONCAT('Ingreso ', @Numero, ' - ', @RazonSocial);

        EXEC [dbo].[RegistrarMovimientoInventario] @IdProducto, 'Ingreso', @Cantidad, @Motivo, @IdIngreso, @IdUsuario;
        SELECT @StockNuevo = Stock FROM [dbo].[Productos] WHERE Id = @IdProducto;

        INSERT INTO [dbo].[Bitacora] (IdUsuario, Accion, Detalle) VALUES (@IdUsuario, 'REGISTRAR_INGRESO', @Numero);
    COMMIT TRAN

    SELECT CAST(0 AS BIT) AS RequiereConfirmacion, CAST(NULL AS NVARCHAR(400)) AS Mensaje,
           @IdIngreso AS IdIngreso, @Numero AS Numero, @StockNuevo AS StockNuevo;
END
GO

IF OBJECT_ID('dbo.AnularIngreso') IS NOT NULL DROP PROCEDURE [dbo].[AnularIngreso];
GO

CREATE PROCEDURE [dbo].[AnularIngreso]
@IdIngreso UNIQUEIDENTIFIER,
@Motivo    VARCHAR(300),
@IdUsuario UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NULLIF(LTRIM(RTRIM(@Motivo)), '') IS NULL
        THROW 50112, N'Indique el motivo de la anulación', 1;

    DECLARE @Estado VARCHAR(20), @Fecha DATETIME, @Cantidad INT, @IdProducto UNIQUEIDENTIFIER, @Numero VARCHAR(20);
    SELECT @Estado = Estado, @Fecha = Fecha, @Cantidad = Cantidad, @IdProducto = IdProducto, @Numero = Numero
    FROM [dbo].[Ingresos] WHERE Id = @IdIngreso;

    IF @Estado IS NULL
        THROW 50113, N'El comprobante no existe', 1;
    IF @Estado = 'Anulada'
        THROW 50114, N'El comprobante ya está anulado', 1;

    DECLARE @Horas INT = ISNULL([dbo].[fn_Config]('HorasAnulacionIngreso'), 24);
    IF DATEADD(HOUR, @Horas, @Fecha) < GETDATE()
    BEGIN
        DECLARE @MsgPlazo NVARCHAR(300) = CONCAT(N'El plazo para anular este comprobante venció (máximo ', @Horas, N' horas desde su registro)');
        THROW 50115, @MsgPlazo, 1;
    END

    DECLARE @StockActual INT = (SELECT Stock FROM [dbo].[Productos] WITH (UPDLOCK) WHERE Id = @IdProducto);
    IF @StockActual < @Cantidad
        THROW 50116, N'No se puede anular: parte de las unidades ya salió del inventario (el stock actual es menor a la cantidad ingresada)', 1;

    DECLARE @Delta INT = -@Cantidad, @MotivoMov VARCHAR(300) = CONCAT('Anulacion de ', @Numero, ': ', @Motivo);
    BEGIN TRAN
        EXEC [dbo].[RegistrarMovimientoInventario] @IdProducto, 'AnulacionIngreso', @Delta, @MotivoMov, @IdIngreso, @IdUsuario;

        UPDATE [dbo].[MovimientosInventario] SET Revertido = 1 WHERE IdReferencia = @IdIngreso AND Tipo = 'Ingreso';
        UPDATE [dbo].[Ingresos]
        SET Estado = 'Anulada', FechaAnulacion = GETDATE(), MotivoAnulacion = @Motivo, IdUsuarioAnula = @IdUsuario
        WHERE Id = @IdIngreso;

        INSERT INTO [dbo].[Bitacora] (IdUsuario, Accion, Detalle) VALUES (@IdUsuario, 'ANULAR_INGRESO', @Numero);
    COMMIT TRAN
END
GO

IF OBJECT_ID('dbo.ListarIngresos') IS NOT NULL DROP PROCEDURE [dbo].[ListarIngresos];
GO

CREATE PROCEDURE [dbo].[ListarIngresos]
@IdIngreso   UNIQUEIDENTIFIER = NULL,
@IdProducto  UNIQUEIDENTIFIER = NULL,
@IdProveedor UNIQUEIDENTIFIER = NULL,
@Desde       DATE = NULL,
@Hasta       DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT i.Id, i.Numero, i.Fecha, i.IdProveedor, pv.RazonSocial AS Proveedor,
           i.IdProducto, pr.CodigoProducto, pr.Nombre AS Producto, i.Cantidad, i.PrecioCompra,
           CAST(i.Cantidad * i.PrecioCompra AS DECIMAL(14,2)) AS Total, i.Estado,
           u.Nombre AS Responsable, i.FechaAnulacion, i.MotivoAnulacion
    FROM [dbo].[Ingresos] i
    INNER JOIN [dbo].[Proveedores] pv ON pv.Id = i.IdProveedor
    INNER JOIN [dbo].[Productos] pr ON pr.Id = i.IdProducto
    LEFT JOIN [dbo].[Usuarios] u ON u.Id = i.IdUsuario
    WHERE (@IdIngreso IS NULL OR i.Id = @IdIngreso)
      AND (@IdProducto IS NULL OR i.IdProducto = @IdProducto)
      AND (@IdProveedor IS NULL OR i.IdProveedor = @IdProveedor)
      AND (@Desde IS NULL OR i.Fecha >= @Desde)
      AND (@Hasta IS NULL OR i.Fecha < DATEADD(DAY, 1, CAST(@Hasta AS DATETIME)))
    ORDER BY i.Fecha DESC;
END
GO

IF OBJECT_ID('dbo.ListarInventario') IS NOT NULL DROP PROCEDURE [dbo].[ListarInventario];
GO
CREATE PROCEDURE [dbo].[ListarInventario]
@SoloBajoMinimo BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SELECT p.Id, p.CodigoProducto, p.Nombre, m.Nombre AS Marca, c.Nombre AS Categoria,
           p.Stock, p.StockMinimo, p.Descontinuado,
           CAST(CASE WHEN p.Stock < p.StockMinimo THEN 1 ELSE 0 END AS BIT) AS BajoMinimo
    FROM [dbo].[Productos] p
    INNER JOIN [dbo].[Marcas] m ON m.Id = p.IdMarca
    INNER JOIN [dbo].[Categorias] c ON c.Id = p.IdCategoria
    WHERE @SoloBajoMinimo = 0 OR p.Stock < p.StockMinimo
    ORDER BY p.Nombre;
END
GO

IF OBJECT_ID('dbo.ActualizarStockMinimo') IS NOT NULL DROP PROCEDURE [dbo].[ActualizarStockMinimo];
GO

CREATE PROCEDURE [dbo].[ActualizarStockMinimo]
@IdProducto  UNIQUEIDENTIFIER,
@StockMinimo INT,
@IdUsuario   UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @StockMinimo IS NULL OR @StockMinimo < 0
        THROW 50125, N'El stock mínimo no puede ser negativo', 1;
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Productos] WHERE Id = @IdProducto)
        THROW 50083, N'El producto no existe', 1;

    UPDATE [dbo].[Productos]
    SET StockMinimo = @StockMinimo, FechaModificacion = GETDATE(), UsuarioModifica = @IdUsuario
    WHERE Id = @IdProducto;

    INSERT INTO [dbo].[Bitacora] (IdUsuario, Accion, Detalle)
    VALUES (@IdUsuario, 'STOCK_MINIMO', LEFT(CONCAT(CAST(@IdProducto AS VARCHAR(36)), ' -> ', @StockMinimo), 300));
END
GO

IF OBJECT_ID('dbo.AjustarStockManual') IS NOT NULL DROP PROCEDURE [dbo].[AjustarStockManual];
GO

CREATE PROCEDURE [dbo].[AjustarStockManual]
@IdProducto      UNIQUEIDENTIFIER,
@Cantidad        INT,
@Motivo          VARCHAR(300),
@EsAdministrador BIT = 0,
@IdUsuario       UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @Cantidad IS NULL OR @Cantidad <= 0
        THROW 50121, N'La cantidad a incrementar debe ser mayor a cero', 1;

    IF NULLIF(LTRIM(RTRIM(@Motivo)), '') IS NULL
        THROW 50122, N'El motivo del ajuste es obligatorio', 1;
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Productos] WHERE Id = @IdProducto)
        THROW 50083, N'El producto no existe', 1;

    DECLARE @Limite INT = ISNULL([dbo].[fn_Config]('LimiteAjusteManual'), 50);

    IF @Cantidad > @Limite AND @EsAdministrador = 0
    BEGIN
        INSERT INTO [dbo].[SolicitudesAjuste] (Id, IdProducto, Cantidad, Motivo, IdSolicitante)
        VALUES (NEWID(), @IdProducto, @Cantidad, @Motivo, @IdUsuario);

        SELECT CAST(0 AS BIT) AS Aplicado, CAST(1 AS BIT) AS RequiereAprobacion, @Limite AS Limite, CAST(NULL AS INT) AS StockNuevo;
        RETURN;
    END

    DECLARE @StockNuevo INT;
    BEGIN TRAN
        EXEC [dbo].[RegistrarMovimientoInventario] @IdProducto, 'AjusteManual', @Cantidad, @Motivo, NULL, @IdUsuario;
        SELECT @StockNuevo = Stock FROM [dbo].[Productos] WHERE Id = @IdProducto;
    COMMIT TRAN

    SELECT CAST(1 AS BIT) AS Aplicado, CAST(0 AS BIT) AS RequiereAprobacion, @Limite AS Limite, @StockNuevo AS StockNuevo;
END
GO

IF OBJECT_ID('dbo.ListarSolicitudesAjuste') IS NOT NULL DROP PROCEDURE [dbo].[ListarSolicitudesAjuste];
GO
CREATE PROCEDURE [dbo].[ListarSolicitudesAjuste]
@Estado VARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT s.Id, s.IdProducto, p.CodigoProducto, p.Nombre AS Producto, s.Cantidad, s.Motivo,
           u.Nombre AS Solicitante, s.FechaSolicitud, s.Estado, s.FechaResolucion
    FROM [dbo].[SolicitudesAjuste] s
    INNER JOIN [dbo].[Productos] p ON p.Id = s.IdProducto
    LEFT JOIN [dbo].[Usuarios] u ON u.Id = s.IdSolicitante
    WHERE @Estado IS NULL OR s.Estado = @Estado
    ORDER BY CASE s.Estado WHEN 'Pendiente' THEN 0 ELSE 1 END, s.FechaSolicitud DESC;
END
GO

IF OBJECT_ID('dbo.ResolverSolicitudAjuste') IS NOT NULL DROP PROCEDURE [dbo].[ResolverSolicitudAjuste];
GO

CREATE PROCEDURE [dbo].[ResolverSolicitudAjuste]
@IdSolicitud UNIQUEIDENTIFIER,
@Aprobar     BIT,
@IdUsuario   UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Estado VARCHAR(20), @IdProducto UNIQUEIDENTIFIER, @Cantidad INT, @Motivo VARCHAR(300), @MotivoMov VARCHAR(300);
    SELECT @Estado = Estado, @IdProducto = IdProducto, @Cantidad = Cantidad, @Motivo = Motivo
    FROM [dbo].[SolicitudesAjuste] WHERE Id = @IdSolicitud;

    IF @Estado IS NULL
        THROW 50123, N'La solicitud no existe', 1;
    IF @Estado <> 'Pendiente'
        THROW 50124, N'La solicitud ya fue resuelta', 1;

    BEGIN TRAN
        IF @Aprobar = 1
        BEGIN
            SET @MotivoMov = LEFT(CONCAT(@Motivo, ' (aprobado por administrador)'), 300);
            EXEC [dbo].[RegistrarMovimientoInventario] @IdProducto, 'AjusteManual', @Cantidad, @MotivoMov, @IdSolicitud, @IdUsuario;
        END

        UPDATE [dbo].[SolicitudesAjuste]
        SET Estado = CASE WHEN @Aprobar = 1 THEN 'Aprobada' ELSE 'Rechazada' END,
            IdResolutor = @IdUsuario, FechaResolucion = GETDATE()
        WHERE Id = @IdSolicitud;
    COMMIT TRAN
END
GO

IF OBJECT_ID('dbo.ListarAlertas') IS NOT NULL DROP PROCEDURE [dbo].[ListarAlertas];
GO
CREATE PROCEDURE [dbo].[ListarAlertas]
@Estado  VARCHAR(20) = 'Abierta',
@Destino VARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Id, Tipo, Destino, IdProducto, Mensaje, Estado, FechaCreacion
    FROM [dbo].[AlertasInventario]
    WHERE (@Estado IS NULL OR Estado = @Estado) AND (@Destino IS NULL OR Destino = @Destino)
    ORDER BY FechaCreacion DESC;
END
GO

IF OBJECT_ID('dbo.ResolverAlerta') IS NOT NULL DROP PROCEDURE [dbo].[ResolverAlerta];
GO
CREATE PROCEDURE [dbo].[ResolverAlerta]
@IdAlerta  UNIQUEIDENTIFIER,
@IdUsuario UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM [dbo].[AlertasInventario] WHERE Id = @IdAlerta)
        THROW 50150, N'La alerta no existe', 1;

    UPDATE [dbo].[AlertasInventario]
    SET Estado = 'Resuelta', FechaResolucion = GETDATE(), IdUsuarioResuelve = @IdUsuario
    WHERE Id = @IdAlerta AND Estado = 'Abierta';
END
GO

IF OBJECT_ID('dbo.ListarMovimientos') IS NOT NULL DROP PROCEDURE [dbo].[ListarMovimientos];
GO
CREATE PROCEDURE [dbo].[ListarMovimientos]
@IdProducto UNIQUEIDENTIFIER = NULL,
@Top        INT = 200
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP (@Top) mv.Id, mv.Fecha, p.CodigoProducto, p.Nombre AS Producto, mv.Tipo, mv.Cantidad,
           mv.StockAnterior, mv.StockNuevo, mv.Motivo, mv.NumeroFactura, mv.Revertido, u.Nombre AS Usuario
    FROM [dbo].[MovimientosInventario] mv
    INNER JOIN [dbo].[Productos] p ON p.Id = mv.IdProducto
    LEFT JOIN [dbo].[Usuarios] u ON u.Id = mv.IdUsuario
    WHERE @IdProducto IS NULL OR mv.IdProducto = @IdProducto
    ORDER BY mv.Fecha DESC, mv.Id DESC;
END
GO

IF OBJECT_ID('dbo.ProgramarConteo') IS NOT NULL DROP PROCEDURE [dbo].[ProgramarConteo];
GO

CREATE PROCEDURE [dbo].[ProgramarConteo]
@Nombre          VARCHAR(100),
@FechaProgramada DATE,
@IdCategoria     UNIQUEIDENTIFIER = NULL,
@IdUsuario       UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF NULLIF(LTRIM(RTRIM(@Nombre)), '') IS NULL
        THROW 50142, N'El nombre del conteo es obligatorio', 1;
    IF @FechaProgramada IS NULL OR @FechaProgramada < CAST(GETDATE() AS DATE)
        THROW 50142, N'La fecha programada no puede ser anterior a hoy', 1;
    IF @IdCategoria IS NOT NULL AND NOT EXISTS (SELECT 1 FROM [dbo].[Categorias] WHERE Id = @IdCategoria)
        THROW 50075, N'La categoría no existe', 1;

    DECLARE @Id UNIQUEIDENTIFIER = NEWID();
    INSERT INTO [dbo].[ConteosProgramados] (Id, Nombre, FechaProgramada, IdCategoria, UsuarioCrea)
    VALUES (@Id, @Nombre, @FechaProgramada, @IdCategoria, @IdUsuario);

    SELECT @Id AS Id;
END
GO

IF OBJECT_ID('dbo.ListarConteosProgramados') IS NOT NULL DROP PROCEDURE [dbo].[ListarConteosProgramados];
GO
CREATE PROCEDURE [dbo].[ListarConteosProgramados]
@Estado VARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT cp.Id, cp.Nombre, cp.FechaProgramada, cp.IdCategoria,
           ISNULL(c.Nombre, 'Todo el inventario') AS Categoria, cp.Estado, cp.FechaHabilitado
    FROM [dbo].[ConteosProgramados] cp
    LEFT JOIN [dbo].[Categorias] c ON c.Id = cp.IdCategoria
    WHERE @Estado IS NULL OR cp.Estado = @Estado
    ORDER BY cp.FechaProgramada DESC;
END
GO

IF OBJECT_ID('dbo.ObtenerProductosConteo') IS NOT NULL DROP PROCEDURE [dbo].[ObtenerProductosConteo];
GO

CREATE PROCEDURE [dbo].[ObtenerProductosConteo]
@IdConteoProgramado UNIQUEIDENTIFIER = NULL,
@IdCategoria        UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @IdConteoProgramado IS NOT NULL
    BEGIN
        DECLARE @Estado VARCHAR(20), @CategoriaConteo UNIQUEIDENTIFIER;
        SELECT @Estado = Estado, @CategoriaConteo = IdCategoria FROM [dbo].[ConteosProgramados] WHERE Id = @IdConteoProgramado;
        IF @Estado IS NULL OR @Estado <> 'Habilitado'
            THROW 50143, N'El conteo programado no está habilitado', 1;
        SET @IdCategoria = @CategoriaConteo;
    END

    SELECT p.Id, p.CodigoProducto, p.Nombre, m.Nombre AS Marca, c.Nombre AS Categoria
    FROM [dbo].[Productos] p
    INNER JOIN [dbo].[Marcas] m ON m.Id = p.IdMarca
    INNER JOIN [dbo].[Categorias] c ON c.Id = p.IdCategoria
    WHERE p.Descontinuado = 0 AND (@IdCategoria IS NULL OR p.IdCategoria = @IdCategoria)
    ORDER BY p.Nombre;
END
GO

IF OBJECT_ID('dbo.RegistrarConteo') IS NOT NULL DROP PROCEDURE [dbo].[RegistrarConteo];
GO

CREATE PROCEDURE [dbo].[RegistrarConteo]
@IdConteoProgramado UNIQUEIDENTIFIER = NULL,
@ItemsJson          NVARCHAR(MAX),
@IdUsuario          UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Raw TABLE (IdProducto UNIQUEIDENTIFIER NULL, Cantidad INT NULL);
    INSERT INTO @Raw
    SELECT TRY_CAST(JSON_VALUE([value], '$.idProducto') AS UNIQUEIDENTIFIER), TRY_CAST(JSON_VALUE([value], '$.cantidad') AS INT)
    FROM OPENJSON(@ItemsJson);

    IF NOT EXISTS (SELECT 1 FROM @Raw)
        THROW 50140, N'Ingrese la cantidad contada de al menos un producto', 1;
    IF EXISTS (SELECT 1 FROM @Raw WHERE IdProducto IS NULL OR Cantidad IS NULL OR Cantidad < 0)
        THROW 50141, N'Hay cantidades inválidas en el conteo (deben ser números enteros iguales o mayores a cero)', 1;

    DECLARE @Items TABLE (IdProducto UNIQUEIDENTIFIER NOT NULL, Cantidad INT NOT NULL);
    INSERT INTO @Items SELECT IdProducto, MAX(Cantidad) FROM @Raw GROUP BY IdProducto;

    IF EXISTS (SELECT 1 FROM @Items i LEFT JOIN [dbo].[Productos] p ON p.Id = i.IdProducto WHERE p.Id IS NULL)
        THROW 50083, N'El producto no existe', 1;

    IF @IdConteoProgramado IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM [dbo].[ConteosProgramados] WHERE Id = @IdConteoProgramado AND Estado = 'Habilitado')
        THROW 50143, N'El conteo programado no está habilitado', 1;

    DECLARE @IdConteo UNIQUEIDENTIFIER = NEWID(), @Total INT = 0, @Disc INT = 0;
    DECLARE @IdProducto UNIQUEIDENTIFIER, @Contada INT, @Stock INT, @Nombre VARCHAR(150), @Dif INT, @Motivo VARCHAR(300), @Msg VARCHAR(400);
    DECLARE @Responsable VARCHAR(100) = ISNULL((SELECT Nombre FROM [dbo].[Usuarios] WHERE Id = @IdUsuario), 'Sistema');

    BEGIN TRAN
        INSERT INTO [dbo].[ConteosFisicos] (Id, IdConteoProgramado, IdUsuario) VALUES (@IdConteo, @IdConteoProgramado, @IdUsuario);

        DECLARE cur CURSOR LOCAL STATIC FORWARD_ONLY FOR
            SELECT i.IdProducto, i.Cantidad, p.Stock, p.Nombre
            FROM @Items i INNER JOIN [dbo].[Productos] p ON p.Id = i.IdProducto;
        OPEN cur;
        FETCH NEXT FROM cur INTO @IdProducto, @Contada, @Stock, @Nombre;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            SET @Dif = @Contada - @Stock;
            SET @Total = @Total + 1;

            INSERT INTO [dbo].[ConteosFisicosDetalle] (IdConteo, IdProducto, StockSistema, CantidadContada, Diferencia)
            VALUES (@IdConteo, @IdProducto, @Stock, @Contada, @Dif);

            IF @Dif <> 0
            BEGIN
                SET @Disc = @Disc + 1;
                SET @Motivo = CONCAT('Conteo fisico: sistema ', @Stock, ', contado ', @Contada);
                EXEC [dbo].[RegistrarMovimientoInventario] @IdProducto, 'AjusteConteo', @Dif, @Motivo, @IdConteo, @IdUsuario;

                SET @Msg = CONCAT('Discrepancia en "', @Nombre, '": sistema ', @Stock, ', conteo fisico ', @Contada,
                                  ' (diferencia ', CASE WHEN @Dif > 0 THEN '+' ELSE '' END, @Dif, '). Ajuste aplicado. Responsable: ', @Responsable);
                INSERT INTO [dbo].[AlertasInventario] (Id, Tipo, Destino, IdProducto, Mensaje)
                VALUES (NEWID(), 'DiscrepanciaConteo', 'Administrador', @IdProducto, @Msg);
            END

            FETCH NEXT FROM cur INTO @IdProducto, @Contada, @Stock, @Nombre;
        END
        CLOSE cur; DEALLOCATE cur;

        UPDATE [dbo].[ConteosFisicos] SET TotalProductos = @Total, Discrepancias = @Disc WHERE Id = @IdConteo;

        IF @IdConteoProgramado IS NOT NULL
            UPDATE [dbo].[ConteosProgramados] SET Estado = 'Completado', FechaCompletado = GETDATE() WHERE Id = @IdConteoProgramado;
    COMMIT TRAN

    SELECT @IdConteo AS Id, @Total AS TotalProductos, @Total - @Disc AS Conformes, @Disc AS Discrepancias;
END
GO

IF OBJECT_ID('dbo.ConfirmarVenta') IS NOT NULL DROP PROCEDURE [dbo].[ConfirmarVenta];
GO

CREATE PROCEDURE [dbo].[ConfirmarVenta]
@ItemsJson NVARCHAR(MAX),
@Cliente   VARCHAR(150) = NULL,
@IdUsuario UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Raw TABLE (IdProducto UNIQUEIDENTIFIER NULL, Cantidad INT NULL);
    INSERT INTO @Raw
    SELECT TRY_CAST(JSON_VALUE([value], '$.idProducto') AS UNIQUEIDENTIFIER), TRY_CAST(JSON_VALUE([value], '$.cantidad') AS INT)
    FROM OPENJSON(@ItemsJson);

    IF NOT EXISTS (SELECT 1 FROM @Raw)
        THROW 50130, N'La venta no tiene productos', 1;
    IF EXISTS (SELECT 1 FROM @Raw WHERE IdProducto IS NULL OR Cantidad IS NULL OR Cantidad <= 0)
        THROW 50131, N'Las cantidades de la venta deben ser números enteros mayores a cero', 1;

    DECLARE @Items TABLE (IdProducto UNIQUEIDENTIFIER NOT NULL, Cantidad INT NOT NULL);
    INSERT INTO @Items SELECT IdProducto, SUM(Cantidad) FROM @Raw GROUP BY IdProducto;

    DECLARE @Msg NVARCHAR(2000), @Lista NVARCHAR(MAX);

    SET @Lista = STUFF((SELECT '; "' + ISNULL(p.Nombre, 'producto inexistente') + '"'
                        FROM @Items i LEFT JOIN [dbo].[Productos] p ON p.Id = i.IdProducto
                        WHERE p.Id IS NULL OR p.Descontinuado = 1
                        FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 2, '');
    IF @Lista IS NOT NULL
    BEGIN
        SET @Msg = LEFT(CONCAT(N'Productos no disponibles: ', @Lista), 2000);
        THROW 50132, @Msg, 1;
    END

    DECLARE @IdVenta UNIQUEIDENTIFIER = NEWID(), @Numero VARCHAR(20), @Total DECIMAL(14,2);
    DECLARE @IdProducto UNIQUEIDENTIFIER, @Cantidad INT, @Delta INT, @Motivo VARCHAR(300);

    BEGIN TRAN

        SET @Lista = STUFF((SELECT '; "' + p.Nombre + '": disponible ' + CAST(p.Stock AS VARCHAR(10)) + ', solicitado ' + CAST(i.Cantidad AS VARCHAR(10))
                            FROM @Items i
                            INNER JOIN [dbo].[Productos] p WITH (UPDLOCK, HOLDLOCK) ON p.Id = i.IdProducto
                            WHERE p.Stock < i.Cantidad
                            FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 2, '');
        IF @Lista IS NOT NULL
        BEGIN
            SET @Msg = LEFT(CONCAT(N'Stock insuficiente. ', @Lista), 2000);
            THROW 50138, @Msg, 1;
        END

        INSERT INTO [dbo].[Ventas] (Id, IdUsuario, Cliente) VALUES (@IdVenta, @IdUsuario, @Cliente);
        SELECT @Numero = Numero FROM [dbo].[Ventas] WHERE Id = @IdVenta;

        INSERT INTO [dbo].[VentasDetalle] (IdVenta, IdProducto, Cantidad, PrecioUnitario)
        SELECT @IdVenta, i.IdProducto, i.Cantidad, p.Precio
        FROM @Items i INNER JOIN [dbo].[Productos] p ON p.Id = i.IdProducto;

        SELECT @Total = SUM(Cantidad * PrecioUnitario) FROM [dbo].[VentasDetalle] WHERE IdVenta = @IdVenta;
        UPDATE [dbo].[Ventas] SET Total = @Total WHERE Id = @IdVenta;

        SET @Motivo = CONCAT('Venta ', @Numero);
        DECLARE cur CURSOR LOCAL STATIC FORWARD_ONLY FOR SELECT IdProducto, Cantidad FROM @Items;
        OPEN cur;
        FETCH NEXT FROM cur INTO @IdProducto, @Cantidad;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            SET @Delta = -@Cantidad;
            EXEC [dbo].[RegistrarMovimientoInventario] @IdProducto, 'Venta', @Delta, @Motivo, @IdVenta, @IdUsuario;
            FETCH NEXT FROM cur INTO @IdProducto, @Cantidad;
        END
        CLOSE cur; DEALLOCATE cur;
    COMMIT TRAN

    SELECT @IdVenta AS Id, @Numero AS Numero, @Total AS Total;
END
GO

IF OBJECT_ID('dbo.AnularVenta') IS NOT NULL DROP PROCEDURE [dbo].[AnularVenta];
GO

CREATE PROCEDURE [dbo].[AnularVenta]
@IdVenta   UNIQUEIDENTIFIER,
@Motivo    VARCHAR(300) = NULL,
@IdUsuario UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Estado VARCHAR(20), @Numero VARCHAR(20);
    SELECT @Estado = Estado, @Numero = Numero FROM [dbo].[Ventas] WHERE Id = @IdVenta;

    IF @Estado IS NULL
        THROW 50133, N'La venta no existe', 1;
    IF @Estado = 'Anulada'
        THROW 50134, N'La venta ya está anulada', 1;

    IF NULLIF(LTRIM(RTRIM(@Motivo)), '') IS NULL SET @Motivo = 'Venta anulada';

    DECLARE @IdProducto UNIQUEIDENTIFIER, @Cantidad INT, @MotivoMov VARCHAR(300) = LEFT(CONCAT('Anulacion de ', @Numero, ': ', @Motivo), 300);
    BEGIN TRAN
        DECLARE cur CURSOR LOCAL STATIC FORWARD_ONLY FOR
            SELECT IdProducto, Cantidad FROM [dbo].[VentasDetalle] WHERE IdVenta = @IdVenta;
        OPEN cur;
        FETCH NEXT FROM cur INTO @IdProducto, @Cantidad;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            EXEC [dbo].[RegistrarMovimientoInventario] @IdProducto, 'ReversionVenta', @Cantidad, @MotivoMov, @IdVenta, @IdUsuario;
            FETCH NEXT FROM cur INTO @IdProducto, @Cantidad;
        END
        CLOSE cur; DEALLOCATE cur;

        UPDATE [dbo].[MovimientosInventario] SET Revertido = 1 WHERE IdReferencia = @IdVenta AND Tipo = 'Venta';
        UPDATE [dbo].[Ventas]
        SET Estado = 'Anulada', FechaAnulacion = GETDATE(), MotivoAnulacion = @Motivo, IdUsuarioAnula = @IdUsuario
        WHERE Id = @IdVenta;
        UPDATE [dbo].[Facturas]
        SET Estado = 'Anulada', FechaAnulacion = GETDATE(), MotivoAnulacion = @Motivo
        WHERE IdVenta = @IdVenta AND Estado = 'Emitida';

        INSERT INTO [dbo].[Bitacora] (IdUsuario, Accion, Detalle) VALUES (@IdUsuario, 'ANULAR_VENTA', @Numero);
    COMMIT TRAN
END
GO

IF OBJECT_ID('dbo.EmitirFactura') IS NOT NULL DROP PROCEDURE [dbo].[EmitirFactura];
GO

CREATE PROCEDURE [dbo].[EmitirFactura]
@IdVenta   UNIQUEIDENTIFIER,
@ItemsJson NVARCHAR(MAX) = NULL,
@IdUsuario UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Estado VARCHAR(20), @NumeroVenta VARCHAR(20);
    SELECT @Estado = Estado, @NumeroVenta = Numero FROM [dbo].[Ventas] WHERE Id = @IdVenta;

    IF @Estado IS NULL
        THROW 50133, N'La venta no existe', 1;
    IF @Estado = 'Anulada'
        THROW 50134, N'La venta está anulada: no se puede facturar', 1;
    IF EXISTS (SELECT 1 FROM [dbo].[Facturas] WHERE IdVenta = @IdVenta AND Estado = 'Emitida')
        THROW 50135, N'La venta ya tiene una factura emitida', 1;

    DECLARE @Items TABLE (IdProducto UNIQUEIDENTIFIER NOT NULL, Cantidad INT NOT NULL, PrecioUnitario DECIMAL(12,2) NOT NULL);
    IF @ItemsJson IS NULL
        INSERT INTO @Items SELECT IdProducto, SUM(Cantidad), MAX(PrecioUnitario) FROM [dbo].[VentasDetalle] WHERE IdVenta = @IdVenta GROUP BY IdProducto;
    ELSE
    BEGIN
        INSERT INTO @Items
        SELECT x.IdProducto, SUM(x.Cantidad), MAX(ISNULL(x.Precio, p.Precio))
        FROM (SELECT TRY_CAST(JSON_VALUE([value], '$.idProducto') AS UNIQUEIDENTIFIER) AS IdProducto,
                     TRY_CAST(JSON_VALUE([value], '$.cantidad') AS INT) AS Cantidad,
                     TRY_CAST(JSON_VALUE([value], '$.precioUnitario') AS DECIMAL(12,2)) AS Precio
              FROM OPENJSON(@ItemsJson)) x
        INNER JOIN [dbo].[Productos] p ON p.Id = x.IdProducto
        WHERE x.Cantidad IS NOT NULL AND x.Cantidad > 0
        GROUP BY x.IdProducto;

        IF NOT EXISTS (SELECT 1 FROM @Items)
            THROW 50130, N'La factura no tiene productos válidos', 1;
    END

    DECLARE @IdFactura UNIQUEIDENTIFIER = NEWID(), @Numero VARCHAR(20), @Total DECIMAL(14,2), @Inconsistente BIT = 0, @Detalle NVARCHAR(1500), @Msg VARCHAR(400);

    BEGIN TRAN
        INSERT INTO [dbo].[Facturas] (Id, IdVenta, IdUsuario) VALUES (@IdFactura, @IdVenta, @IdUsuario);
        SELECT @Numero = Numero FROM [dbo].[Facturas] WHERE Id = @IdFactura;

        INSERT INTO [dbo].[FacturasDetalle] (IdFactura, IdProducto, Cantidad, PrecioUnitario)
        SELECT @IdFactura, IdProducto, Cantidad, PrecioUnitario FROM @Items;

        SELECT @Total = SUM(Cantidad * PrecioUnitario) FROM @Items;
        UPDATE [dbo].[Facturas] SET Total = @Total WHERE Id = @IdFactura;

        UPDATE [dbo].[MovimientosInventario] SET NumeroFactura = @Numero WHERE IdReferencia = @IdVenta AND Tipo = 'Venta';

        DECLARE @Mov TABLE (IdProducto UNIQUEIDENTIFIER, Cantidad INT);
        INSERT INTO @Mov SELECT IdProducto, SUM(ABS(Cantidad)) FROM [dbo].[MovimientosInventario]
                         WHERE IdReferencia = @IdVenta AND Tipo = 'Venta' GROUP BY IdProducto;

        SET @Detalle = STUFF((SELECT '; ' + ISNULL(p.Nombre, 'producto') + ': facturado ' + CAST(ISNULL(f.Cantidad, 0) AS VARCHAR(10))
                                    + ', inventario ' + CAST(ISNULL(m.Cantidad, 0) AS VARCHAR(10))
                              FROM @Items f
                              FULL OUTER JOIN @Mov m ON m.IdProducto = f.IdProducto
                              INNER JOIN [dbo].[Productos] p ON p.Id = ISNULL(f.IdProducto, m.IdProducto)
                              WHERE ISNULL(f.Cantidad, 0) <> ISNULL(m.Cantidad, 0)
                              FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 2, '');

        IF @Detalle IS NOT NULL
        BEGIN
            SET @Inconsistente = 1;
            SET @Msg = LEFT(CONCAT('Inconsistencia en ', @Numero, ' (venta ', @NumeroVenta, '): ', @Detalle), 400);
            INSERT INTO [dbo].[AlertasInventario] (Id, Tipo, Destino, Mensaje)
            VALUES (NEWID(), 'InconsistenciaFactura', 'Administrador', @Msg);
        END

        INSERT INTO [dbo].[Bitacora] (IdUsuario, Accion, Detalle) VALUES (@IdUsuario, 'EMITIR_FACTURA', @Numero);
    COMMIT TRAN

    SELECT @IdFactura AS Id, @Numero AS Numero, @Total AS Total, @Inconsistente AS Inconsistencia;
END
GO

IF OBJECT_ID('dbo.AnularFactura') IS NOT NULL DROP PROCEDURE [dbo].[AnularFactura];
GO

CREATE PROCEDURE [dbo].[AnularFactura]
@IdFactura UNIQUEIDENTIFIER,
@Motivo    VARCHAR(300) = NULL,
@IdUsuario UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Estado VARCHAR(20), @IdVenta UNIQUEIDENTIFIER, @Numero VARCHAR(20), @MotivoFinal VARCHAR(300);
    SELECT @Estado = Estado, @IdVenta = IdVenta, @Numero = Numero FROM [dbo].[Facturas] WHERE Id = @IdFactura;

    IF @Estado IS NULL
        THROW 50136, N'La factura no existe', 1;
    IF @Estado = 'Anulada'
        THROW 50137, N'La factura ya está anulada', 1;

    SET @MotivoFinal = LEFT(CONCAT('Factura ', @Numero, ' anulada', CASE WHEN NULLIF(LTRIM(RTRIM(@Motivo)), '') IS NULL THEN '' ELSE ': ' + @Motivo END), 300);
    EXEC [dbo].[AnularVenta] @IdVenta, @MotivoFinal, @IdUsuario;
END
GO

IF OBJECT_ID('dbo.ListarVentas') IS NOT NULL DROP PROCEDURE [dbo].[ListarVentas];
GO
CREATE PROCEDURE [dbo].[ListarVentas]
@Desde  DATE = NULL,
@Hasta  DATE = NULL,
@Estado VARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT v.Id, v.Numero, v.Fecha, v.Cliente, v.Total, v.Estado,
           f.Id AS IdFactura, f.Numero AS NumeroFactura, f.Estado AS EstadoFactura
    FROM [dbo].[Ventas] v
    OUTER APPLY (SELECT TOP 1 Id, Numero, Estado FROM [dbo].[Facturas] x WHERE x.IdVenta = v.Id ORDER BY x.Fecha DESC) f
    WHERE (@Desde IS NULL OR v.Fecha >= @Desde)
      AND (@Hasta IS NULL OR v.Fecha < DATEADD(DAY, 1, CAST(@Hasta AS DATETIME)))
      AND (@Estado IS NULL OR v.Estado = @Estado)
    ORDER BY v.Fecha DESC;
END
GO

IF OBJECT_ID('dbo.ObtenerDetalleVenta') IS NOT NULL DROP PROCEDURE [dbo].[ObtenerDetalleVenta];
GO
CREATE PROCEDURE [dbo].[ObtenerDetalleVenta]
@IdVenta UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    SELECT p.CodigoProducto, p.Nombre AS Producto, d.Cantidad, d.PrecioUnitario,
           CAST(d.Cantidad * d.PrecioUnitario AS DECIMAL(14,2)) AS Subtotal
    FROM [dbo].[VentasDetalle] d
    INNER JOIN [dbo].[Productos] p ON p.Id = d.IdProducto
    WHERE d.IdVenta = @IdVenta
    ORDER BY p.Nombre;
END
GO

IF OBJECT_ID('dbo.CrearProducto') IS NOT NULL DROP PROCEDURE [dbo].[CrearProducto];
GO

CREATE PROCEDURE [dbo].[CrearProducto]
@CodigoProducto VARCHAR(30),
@Nombre         VARCHAR(150),
@Descripcion    VARCHAR(500) = NULL,
@IdMarca        UNIQUEIDENTIFIER,
@IdCategoria    UNIQUEIDENTIFIER,
@Precio         DECIMAL(10,2),
@Stock          INT,
@IdUsuario      UNIQUEIDENTIFIER,
@ImagenUrl      VARCHAR(300) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NULLIF(LTRIM(RTRIM(@CodigoProducto)), '') IS NULL OR NULLIF(LTRIM(RTRIM(@Nombre)), '') IS NULL
        THROW 50080, N'El código y el nombre del producto son obligatorios', 1;
    IF @Precio < 0 OR @Stock < 0
        THROW 50081, N'El precio y el stock no pueden ser negativos', 1;
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Marcas] WHERE Id = @IdMarca)
        THROW 50072, N'La marca no existe', 1;
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Categorias] WHERE Id = @IdCategoria)
        THROW 50075, N'La categoría no existe', 1;

    IF EXISTS (SELECT 1 FROM [dbo].[Productos] WHERE CodigoProducto = @CodigoProducto)
        THROW 50082, N'El código de producto ya existe', 1;

    DECLARE @Id UNIQUEIDENTIFIER = NEWID();
    INSERT INTO [dbo].[Productos] (Id, CodigoProducto, Nombre, Descripcion, ImagenUrl, IdMarca, IdCategoria, Precio, Stock, UsuarioCrea)
    VALUES (@Id, @CodigoProducto, @Nombre, @Descripcion, @ImagenUrl, @IdMarca, @IdCategoria, @Precio, @Stock, @IdUsuario);

    IF @Stock > 0
        INSERT INTO [dbo].[MovimientosInventario] (IdProducto, Tipo, Cantidad, StockAnterior, StockNuevo, Motivo, IdReferencia, IdUsuario)
        VALUES (@Id, 'StockInicial', @Stock, 0, @Stock, 'Stock inicial al crear el producto', @Id, @IdUsuario);

    SELECT @Id AS Id;
END
GO

IF OBJECT_ID('dbo.ActualizarProducto') IS NOT NULL DROP PROCEDURE [dbo].[ActualizarProducto];
GO

CREATE PROCEDURE [dbo].[ActualizarProducto]
@Id             UNIQUEIDENTIFIER,
@Nombre         VARCHAR(150),
@Descripcion    VARCHAR(500) = NULL,
@IdMarca        UNIQUEIDENTIFIER,
@IdCategoria    UNIQUEIDENTIFIER,
@Precio         DECIMAL(10,2),
@Stock          INT,
@IdUsuario      UNIQUEIDENTIFIER,
@ImagenUrl      VARCHAR(300) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS (SELECT 1 FROM [dbo].[Productos] WHERE Id = @Id)
        THROW 50083, N'El producto no existe', 1;
    IF @Precio < 0 OR @Stock < 0
        THROW 50081, N'El precio y el stock no pueden ser negativos', 1;
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Marcas] WHERE Id = @IdMarca)
        THROW 50072, N'La marca no existe', 1;
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Categorias] WHERE Id = @IdCategoria)
        THROW 50075, N'La categoría no existe', 1;

    DECLARE @Actual TABLE (Nombre VARCHAR(150), Descripcion VARCHAR(500), IdMarca UNIQUEIDENTIFIER,
                           IdCategoria UNIQUEIDENTIFIER, Precio DECIMAL(10,2), Stock INT);
    INSERT INTO @Actual
    SELECT Nombre, Descripcion, IdMarca, IdCategoria, Precio, Stock FROM [dbo].[Productos] WHERE Id = @Id;

    DECLARE @Delta INT = @Stock - (SELECT Stock FROM @Actual);

    BEGIN TRAN

        UPDATE [dbo].[Productos]
        SET Nombre = @Nombre, Descripcion = @Descripcion, ImagenUrl = @ImagenUrl, IdMarca = @IdMarca, IdCategoria = @IdCategoria,
            Precio = @Precio, FechaModificacion = GETDATE(), UsuarioModifica = @IdUsuario
        WHERE Id = @Id;

        INSERT INTO [dbo].[ProductosHistorial] (IdProducto, Campo, ValorAnterior, ValorNuevo, IdUsuario)
        SELECT @Id, 'Nombre', a.Nombre, @Nombre, @IdUsuario FROM @Actual a WHERE a.Nombre <> @Nombre
        UNION ALL
        SELECT @Id, 'Descripcion', a.Descripcion, @Descripcion, @IdUsuario FROM @Actual a
            WHERE ISNULL(a.Descripcion, '') <> ISNULL(@Descripcion, '')
        UNION ALL
        SELECT @Id, 'Precio', CAST(a.Precio AS VARCHAR(30)), CAST(@Precio AS VARCHAR(30)), @IdUsuario
            FROM @Actual a WHERE a.Precio <> @Precio
        UNION ALL
        SELECT @Id, 'Stock', CAST(a.Stock AS VARCHAR(30)), CAST(@Stock AS VARCHAR(30)), @IdUsuario
            FROM @Actual a WHERE a.Stock <> @Stock
        UNION ALL
        SELECT @Id, 'Marca', CAST(a.IdMarca AS VARCHAR(36)), CAST(@IdMarca AS VARCHAR(36)), @IdUsuario
            FROM @Actual a WHERE a.IdMarca <> @IdMarca
        UNION ALL
        SELECT @Id, 'Categoria', CAST(a.IdCategoria AS VARCHAR(36)), CAST(@IdCategoria AS VARCHAR(36)), @IdUsuario
            FROM @Actual a WHERE a.IdCategoria <> @IdCategoria;

        IF @Delta <> 0
            EXEC [dbo].[RegistrarMovimientoInventario] @Id, 'AjusteEdicion', @Delta, 'Ajuste de stock desde la edicion del producto', NULL, @IdUsuario;
    COMMIT TRAN
END
GO

IF OBJECT_ID('dbo.EliminarProducto') IS NOT NULL DROP PROCEDURE [dbo].[EliminarProducto];
GO

CREATE PROCEDURE [dbo].[EliminarProducto]
@Id        UNIQUEIDENTIFIER,
@IdUsuario UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Codigo VARCHAR(30), @Nombre VARCHAR(150);
    SELECT @Codigo = CodigoProducto, @Nombre = Nombre FROM [dbo].[Productos] WHERE Id = @Id;

    IF @Codigo IS NULL
        THROW 50083, N'El producto no existe', 1;

    IF EXISTS (SELECT 1 FROM [dbo].[MovimientosInventario] WHERE IdProducto = @Id)
       OR EXISTS (SELECT 1 FROM [dbo].[Ingresos] WHERE IdProducto = @Id)
       OR EXISTS (SELECT 1 FROM [dbo].[VentasDetalle] WHERE IdProducto = @Id)
       OR EXISTS (SELECT 1 FROM [dbo].[FacturasDetalle] WHERE IdProducto = @Id)
       OR EXISTS (SELECT 1 FROM [dbo].[ConteosFisicosDetalle] WHERE IdProducto = @Id)
       OR EXISTS (SELECT 1 FROM [dbo].[SolicitudesAjuste] WHERE IdProducto = @Id)
        THROW 50091, N'No se puede eliminar el producto porque tiene movimientos de inventario, ventas o conteos registrados. Use "Descontinuar"', 1;

    BEGIN TRAN
        DELETE FROM [dbo].[AlertasInventario] WHERE IdProducto = @Id;
        DELETE FROM [dbo].[ProductosHistorial] WHERE IdProducto = @Id;
        DELETE FROM [dbo].[Productos] WHERE Id = @Id;

        INSERT INTO [dbo].[Bitacora] (IdUsuario, Accion, Detalle)
        VALUES (@IdUsuario, 'ELIMINAR_PRODUCTO', LEFT(CONCAT(@Codigo, ' - ', @Nombre), 300));
    COMMIT TRAN
END
GO

IF OBJECT_ID('dbo.EliminarMarca') IS NOT NULL DROP PROCEDURE [dbo].[EliminarMarca];
GO

CREATE PROCEDURE [dbo].[EliminarMarca]
@Id UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Marcas] WHERE Id = @Id)
        THROW 50072, N'La marca no existe', 1;
    IF EXISTS (SELECT 1 FROM [dbo].[Productos] WHERE IdMarca = @Id)
        THROW 50073, N'No se puede eliminar la marca porque tiene productos asociados. Reasigne los productos a otra marca', 1;

    DELETE FROM [dbo].[ProveedoresMarcas] WHERE IdMarca = @Id;
    DELETE FROM [dbo].[Marcas] WHERE Id = @Id;
END
GO

IF OBJECT_ID('dbo.EliminarCategoria') IS NOT NULL DROP PROCEDURE [dbo].[EliminarCategoria];
GO

CREATE PROCEDURE [dbo].[EliminarCategoria]
@Id UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Categorias] WHERE Id = @Id)
        THROW 50075, N'La categoría no existe', 1;
    IF EXISTS (SELECT 1 FROM [dbo].[Productos] WHERE IdCategoria = @Id)
        THROW 50076, N'No se puede eliminar la categoría porque tiene productos asociados. Reasigne los productos a otra categoría', 1;

    IF EXISTS (SELECT 1 FROM [dbo].[ConteosProgramados] WHERE IdCategoria = @Id AND Estado IN ('Programado', 'Habilitado'))
        THROW 50077, N'No se puede eliminar la categoría porque tiene conteos físicos pendientes', 1;

    DELETE FROM [dbo].[Categorias] WHERE Id = @Id;
END
GO

PRINT 'Inventario, proveedores, ventas y facturas (RF-14 a RF-23) listos.';
