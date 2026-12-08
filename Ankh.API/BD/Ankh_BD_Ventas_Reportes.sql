USE MacrobioticaDB;

GO



IF COL_LENGTH('dbo.Ventas', 'ClienteDocumento') IS NULL
    ALTER TABLE [dbo].[Ventas] ADD [ClienteDocumento] VARCHAR(30) NULL;
GO

IF COL_LENGTH('dbo.Ventas', 'ClienteNombre') IS NULL
    ALTER TABLE [dbo].[Ventas] ADD [ClienteNombre] VARCHAR(150) NULL;
GO

IF COL_LENGTH('dbo.Ventas', 'ClienteCorreo') IS NULL
    ALTER TABLE [dbo].[Ventas] ADD [ClienteCorreo] VARCHAR(150) NULL;
GO

IF COL_LENGTH('dbo.Ventas', 'Subtotal') IS NULL
    ALTER TABLE [dbo].[Ventas] ADD [Subtotal] DECIMAL(14,2) NOT NULL CONSTRAINT [DF_Ventas_Subtotal] DEFAULT (0);
GO

IF COL_LENGTH('dbo.Ventas', 'PorcentajeDescuento') IS NULL
    ALTER TABLE [dbo].[Ventas] ADD [PorcentajeDescuento] DECIMAL(5,2) NOT NULL CONSTRAINT [DF_Ventas_PorcDesc] DEFAULT (0);
GO

IF COL_LENGTH('dbo.Ventas', 'MontoDescuento') IS NULL
    ALTER TABLE [dbo].[Ventas] ADD [MontoDescuento] DECIMAL(14,2) NOT NULL CONSTRAINT [DF_Ventas_MontoDesc] DEFAULT (0);
GO

IF COL_LENGTH('dbo.Facturas', 'ClienteDocumento') IS NULL
    ALTER TABLE [dbo].[Facturas] ADD [ClienteDocumento] VARCHAR(30) NULL;
GO

IF COL_LENGTH('dbo.Facturas', 'ClienteNombre') IS NULL
    ALTER TABLE [dbo].[Facturas] ADD [ClienteNombre] VARCHAR(150) NULL;
GO

IF COL_LENGTH('dbo.Facturas', 'ClienteCorreo') IS NULL
    ALTER TABLE [dbo].[Facturas] ADD [ClienteCorreo] VARCHAR(150) NULL;
GO

IF COL_LENGTH('dbo.Facturas', 'Subtotal') IS NULL
    ALTER TABLE [dbo].[Facturas] ADD [Subtotal] DECIMAL(14,2) NOT NULL CONSTRAINT [DF_Facturas_Subtotal] DEFAULT (0);
GO

IF COL_LENGTH('dbo.Facturas', 'PorcentajeDescuento') IS NULL
    ALTER TABLE [dbo].[Facturas] ADD [PorcentajeDescuento] DECIMAL(5,2) NOT NULL CONSTRAINT [DF_Facturas_PorcDesc] DEFAULT (0);
GO

IF COL_LENGTH('dbo.Facturas', 'MontoDescuento') IS NULL
    ALTER TABLE [dbo].[Facturas] ADD [MontoDescuento] DECIMAL(14,2) NOT NULL CONSTRAINT [DF_Facturas_MontoDesc] DEFAULT (0);
GO

IF COL_LENGTH('dbo.Facturas', 'Reimpresiones') IS NULL
    ALTER TABLE [dbo].[Facturas] ADD [Reimpresiones] INT NOT NULL CONSTRAINT [DF_Facturas_Reimp] DEFAULT (0);
GO


UPDATE [dbo].[Ventas] SET Subtotal = Total WHERE Subtotal = 0 AND Total > 0;
UPDATE [dbo].[Facturas] SET Subtotal = Total WHERE Subtotal = 0 AND Total > 0;
GO

IF OBJECT_ID('dbo.NotificacionesInventario', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[NotificacionesInventario] (
    [Id]                UNIQUEIDENTIFIER NOT NULL,
    [Tipo]              VARCHAR(30)      NOT NULL,
    [Asunto]            VARCHAR(200)     NOT NULL,
    [Mensaje]           VARCHAR(1500)    NOT NULL,
    [CantidadProductos] INT              NOT NULL CONSTRAINT [DF_Notif_Cantidad] DEFAULT (1),
    [CorreoEnviado]     BIT              NULL,
    [FechaCreacion]     DATETIME         NOT NULL CONSTRAINT [DF_Notif_Fecha] DEFAULT (GETDATE()),
    [Leida]             BIT              NOT NULL CONSTRAINT [DF_Notif_Leida] DEFAULT (0),
    [FechaLectura]      DATETIME         NULL,
    [IdUsuarioLee]      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_NotificacionesInventario] PRIMARY KEY CLUSTERED ([Id] ASC)
);
END
GO

IF OBJECT_ID('dbo.RegistroContable', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[RegistroContable] (
    [Id]        BIGINT IDENTITY(1,1) NOT NULL,
    [Fecha]     DATETIME         NOT NULL CONSTRAINT [DF_RegContable_Fecha] DEFAULT (GETDATE()),
    [Tipo]      VARCHAR(20)      NOT NULL,
    [Documento] VARCHAR(30)      NOT NULL,
    [Monto]     DECIMAL(14,2)    NOT NULL,
    [Detalle]   VARCHAR(300)     NULL,
    [IdUsuario] UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RegistroContable] PRIMARY KEY CLUSTERED ([Id] ASC)
);
END
GO

INSERT INTO [dbo].[Configuracion] (Clave, Valor, Descripcion)
SELECT v.Clave, v.Valor, v.Descripcion FROM (VALUES
    ('LimiteDescuentoVendedor',      10, 'Porcentaje maximo de descuento que puede aplicar un Vendedor'),
    ('LimiteDescuentoAdministrador', 50, 'Porcentaje maximo de descuento que puede aplicar un Administrador'),
    ('HorasAnulacionFactura',        24, 'Horas permitidas para anular una factura emitida')
) AS v(Clave, Valor, Descripcion)
WHERE NOT EXISTS (SELECT 1 FROM [dbo].[Configuracion] c WHERE c.Clave = v.Clave);
GO

IF OBJECT_ID('dbo.ActualizarClienteVenta') IS NOT NULL DROP PROCEDURE [dbo].[ActualizarClienteVenta];
GO
CREATE PROCEDURE [dbo].[ActualizarClienteVenta]
@IdVenta          UNIQUEIDENTIFIER,
@ClienteDocumento VARCHAR(30),
@ClienteNombre    VARCHAR(150) = NULL,
@ClienteCorreo    VARCHAR(150) = NULL,
@IdUsuario        UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET @ClienteDocumento = NULLIF(LTRIM(RTRIM(@ClienteDocumento)), '');
    SET @ClienteNombre    = NULLIF(LTRIM(RTRIM(@ClienteNombre)), '');
    SET @ClienteCorreo    = NULLIF(LTRIM(RTRIM(@ClienteCorreo)), '');

    IF NOT EXISTS (SELECT 1 FROM [dbo].[Ventas] WHERE Id = @IdVenta)
        THROW 50133, N'La venta no existe', 1;
    IF @ClienteDocumento IS NULL
        THROW 50160, N'Complete los datos obligatorios del cliente (documento de identificación) antes de generar la factura', 1;

    UPDATE [dbo].[Ventas]
    SET ClienteDocumento = @ClienteDocumento,
        ClienteNombre = ISNULL(@ClienteNombre, ClienteNombre),
        ClienteCorreo = ISNULL(@ClienteCorreo, ClienteCorreo),
        Cliente = ISNULL(@ClienteNombre, Cliente)
    WHERE Id = @IdVenta;

    INSERT INTO [dbo].[Bitacora] (IdUsuario, Accion, Detalle)
    SELECT @IdUsuario, 'ACTUALIZAR_CLIENTE_VENTA', Numero FROM [dbo].[Ventas] WHERE Id = @IdVenta;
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

    DECLARE @Estado VARCHAR(20), @IdVenta UNIQUEIDENTIFIER, @Numero VARCHAR(20), @Fecha DATETIME, @Total DECIMAL(14,2),
            @MotivoFinal VARCHAR(300), @Horas INT, @MensajePlazo NVARCHAR(400);
    SELECT @Estado = Estado, @IdVenta = IdVenta, @Numero = Numero, @Fecha = Fecha, @Total = Total
    FROM [dbo].[Facturas] WHERE Id = @IdFactura;

    IF @Estado IS NULL
        THROW 50136, N'La factura no existe', 1;
    IF @Estado = 'Anulada'
        THROW 50137, N'La factura ya está anulada', 1;

    SET @Motivo = NULLIF(LTRIM(RTRIM(@Motivo)), '');
    IF @Motivo IS NULL
        THROW 50161, N'Debe indicar el motivo de la anulación antes de continuar', 1;

    SET @Horas = ISNULL([dbo].[fn_Config]('HorasAnulacionFactura'), 24);
    IF DATEDIFF(MINUTE, @Fecha, GETDATE()) > @Horas * 60
    BEGIN
        SET @MensajePlazo = CONCAT(N'La factura tiene más de ', @Horas, N' horas de emitida y ya no puede anularse. Genere una nota de crédito');
        THROW 50162, @MensajePlazo, 1;
    END

    SET @MotivoFinal = LEFT(CONCAT('Factura ', @Numero, ' anulada: ', @Motivo), 300);

    BEGIN TRAN
        -- restituye el inventario (AnularVenta tambien marca la factura como Anulada)
        EXEC [dbo].[AnularVenta] @IdVenta, @MotivoFinal, @IdUsuario;

        INSERT INTO [dbo].[RegistroContable] (Tipo, Documento, Monto, Detalle, IdUsuario)
        VALUES ('Anulacion', @Numero, -@Total, @MotivoFinal, @IdUsuario);

        INSERT INTO [dbo].[Bitacora] (IdUsuario, Accion, Detalle) VALUES (@IdUsuario, 'ANULAR_FACTURA', @Numero);
    COMMIT TRAN
END
GO

IF OBJECT_ID('dbo.CalcularVenta') IS NOT NULL DROP PROCEDURE [dbo].[CalcularVenta];
GO
CREATE PROCEDURE [dbo].[CalcularVenta]
@ItemsJson           NVARCHAR(MAX),
@PorcentajeDescuento DECIMAL(5,2) = 0,
@EsAdministrador     BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SET @PorcentajeDescuento = ISNULL(@PorcentajeDescuento, 0);

    DECLARE @Items TABLE (IdProducto UNIQUEIDENTIFIER NOT NULL, Cantidad INT NOT NULL);
    INSERT INTO @Items
    SELECT x.IdProducto, SUM(x.Cantidad)
    FROM (SELECT TRY_CAST(JSON_VALUE([value], '$.idProducto') AS UNIQUEIDENTIFIER) AS IdProducto,
                 TRY_CAST(JSON_VALUE([value], '$.cantidad') AS INT) AS Cantidad
          FROM OPENJSON(@ItemsJson)) x
    WHERE x.IdProducto IS NOT NULL AND x.Cantidad IS NOT NULL AND x.Cantidad > 0
    GROUP BY x.IdProducto;

    IF NOT EXISTS (SELECT 1 FROM @Items)
        THROW 50130, N'La venta no tiene productos', 1;

    DECLARE @Subtotal DECIMAL(14,2), @Monto DECIMAL(14,2), @Limite INT, @Msg NVARCHAR(400);
    SELECT @Subtotal = SUM(i.Cantidad * p.Precio) FROM @Items i INNER JOIN [dbo].[Productos] p ON p.Id = i.IdProducto;
    SET @Subtotal = ISNULL(@Subtotal, 0);

    IF @PorcentajeDescuento < 0 OR @PorcentajeDescuento > 100
        THROW 50164, N'El porcentaje de descuento debe estar entre 0 y 100', 1;

    SET @Limite = ISNULL(CASE WHEN @EsAdministrador = 1 THEN [dbo].[fn_Config]('LimiteDescuentoAdministrador')
                              ELSE [dbo].[fn_Config]('LimiteDescuentoVendedor') END, 0);
    IF @PorcentajeDescuento > @Limite
    BEGIN
        SET @Msg = CASE WHEN @EsAdministrador = 1
            THEN CONCAT(N'El descuento de ', CAST(@PorcentajeDescuento AS VARCHAR(10)), N'% supera el máximo permitido (', @Limite, N'%)')
            ELSE CONCAT(N'El descuento de ', CAST(@PorcentajeDescuento AS VARCHAR(10)), N'% supera el límite autorizado para el Vendedor (', @Limite, N'%). Solicite la autorización de un Administrador')
            END;
        THROW 50163, @Msg, 1;
    END

    SET @Monto = ROUND(@Subtotal * @PorcentajeDescuento / 100.0, 2);
    SELECT @Subtotal AS Subtotal, @PorcentajeDescuento AS PorcentajeDescuento, @Monto AS MontoDescuento,
           @Subtotal - @Monto AS Total, @Limite AS LimiteDescuento;
END
GO

IF OBJECT_ID('dbo.ConfirmarVenta') IS NOT NULL DROP PROCEDURE [dbo].[ConfirmarVenta];
GO

CREATE PROCEDURE [dbo].[ConfirmarVenta]
@ItemsJson           NVARCHAR(MAX),
@Cliente             VARCHAR(150) = NULL,
@IdUsuario           UNIQUEIDENTIFIER = NULL,
@ClienteDocumento    VARCHAR(30) = NULL,
@ClienteNombre       VARCHAR(150) = NULL,
@ClienteCorreo       VARCHAR(150) = NULL,
@PorcentajeDescuento DECIMAL(5,2) = 0,
@EsAdministrador     BIT = 0,
@ExigirDocumento     BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @ClienteDocumento = NULLIF(LTRIM(RTRIM(@ClienteDocumento)), '');
    SET @ClienteNombre    = NULLIF(LTRIM(RTRIM(@ClienteNombre)), '');
    SET @ClienteCorreo    = NULLIF(LTRIM(RTRIM(@ClienteCorreo)), '');
    SET @PorcentajeDescuento = ISNULL(@PorcentajeDescuento, 0);
    IF @ClienteNombre IS NOT NULL SET @Cliente = @ClienteNombre;

    IF @ExigirDocumento = 1 AND @ClienteDocumento IS NULL
        THROW 50160, N'Complete los datos obligatorios del cliente (documento de identificación) antes de generar la factura', 1;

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

    DECLARE @Subtotal DECIMAL(14,2), @MontoDescuento DECIMAL(14,2), @Limite INT;
    SELECT @Subtotal = SUM(i.Cantidad * p.Precio) FROM @Items i INNER JOIN [dbo].[Productos] p ON p.Id = i.IdProducto;

    IF @PorcentajeDescuento < 0 OR @PorcentajeDescuento > 100
        THROW 50164, N'El porcentaje de descuento debe estar entre 0 y 100', 1;

    SET @Limite = ISNULL(CASE WHEN @EsAdministrador = 1 THEN [dbo].[fn_Config]('LimiteDescuentoAdministrador')
                              ELSE [dbo].[fn_Config]('LimiteDescuentoVendedor') END, 0);
    IF @PorcentajeDescuento > @Limite
    BEGIN
        SET @Msg = CASE WHEN @EsAdministrador = 1
            THEN CONCAT(N'El descuento de ', CAST(@PorcentajeDescuento AS VARCHAR(10)), N'% supera el máximo permitido (', @Limite, N'%)')
            ELSE CONCAT(N'El descuento de ', CAST(@PorcentajeDescuento AS VARCHAR(10)), N'% supera el límite autorizado para el Vendedor (', @Limite, N'%). Solicite la autorización de un Administrador')
            END;
        THROW 50163, @Msg, 1;
    END

    SET @MontoDescuento = ROUND(@Subtotal * @PorcentajeDescuento / 100.0, 2);

    DECLARE @IdVenta UNIQUEIDENTIFIER = NEWID(), @Numero VARCHAR(20), @Total DECIMAL(14,2) = @Subtotal - @MontoDescuento;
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

        INSERT INTO [dbo].[Ventas] (Id, IdUsuario, Cliente, ClienteDocumento, ClienteNombre, ClienteCorreo)
        VALUES (@IdVenta, @IdUsuario, @Cliente, @ClienteDocumento, @ClienteNombre, @ClienteCorreo);
        SELECT @Numero = Numero FROM [dbo].[Ventas] WHERE Id = @IdVenta;

        INSERT INTO [dbo].[VentasDetalle] (IdVenta, IdProducto, Cantidad, PrecioUnitario)
        SELECT @IdVenta, i.IdProducto, i.Cantidad, p.Precio
        FROM @Items i INNER JOIN [dbo].[Productos] p ON p.Id = i.IdProducto;

        UPDATE [dbo].[Ventas]
        SET Subtotal = @Subtotal, PorcentajeDescuento = @PorcentajeDescuento, MontoDescuento = @MontoDescuento, Total = @Total
        WHERE Id = @IdVenta;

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

    SELECT @IdVenta AS Id, @Numero AS Numero, @Total AS Total, @Subtotal AS Subtotal, @MontoDescuento AS MontoDescuento;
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

    DECLARE @Estado VARCHAR(20), @NumeroVenta VARCHAR(20), @Documento VARCHAR(30), @NombreCliente VARCHAR(150),
            @CorreoCliente VARCHAR(150), @Cliente VARCHAR(150), @Porcentaje DECIMAL(5,2);
    SELECT @Estado = Estado, @NumeroVenta = Numero, @Documento = ClienteDocumento, @NombreCliente = ClienteNombre,
           @CorreoCliente = ClienteCorreo, @Cliente = Cliente, @Porcentaje = PorcentajeDescuento
    FROM [dbo].[Ventas] WHERE Id = @IdVenta;

    IF @Estado IS NULL
        THROW 50133, N'La venta no existe', 1;
    IF @Estado = 'Anulada'
        THROW 50134, N'La venta está anulada: no se puede facturar', 1;
    IF EXISTS (SELECT 1 FROM [dbo].[Facturas] WHERE IdVenta = @IdVenta AND Estado = 'Emitida')
        THROW 50135, N'La venta ya tiene una factura emitida', 1;
    IF NULLIF(LTRIM(RTRIM(@Documento)), '') IS NULL
        THROW 50160, N'Complete los datos obligatorios del cliente (documento de identificación) antes de generar la factura', 1;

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

    DECLARE @IdFactura UNIQUEIDENTIFIER = NEWID(), @Numero VARCHAR(20), @Subtotal DECIMAL(14,2), @Descuento DECIMAL(14,2),
            @Total DECIMAL(14,2), @Inconsistente BIT = 0, @Detalle NVARCHAR(1500), @Msg VARCHAR(400);

    SELECT @Subtotal = SUM(Cantidad * PrecioUnitario) FROM @Items;
    SET @Descuento = ROUND(@Subtotal * ISNULL(@Porcentaje, 0) / 100.0, 2);
    SET @Total = @Subtotal - @Descuento;

    BEGIN TRAN
        INSERT INTO [dbo].[Facturas] (Id, IdVenta, IdUsuario, ClienteDocumento, ClienteNombre, ClienteCorreo,
                                      Subtotal, PorcentajeDescuento, MontoDescuento, Total)
        VALUES (@IdFactura, @IdVenta, @IdUsuario, LTRIM(RTRIM(@Documento)), ISNULL(@NombreCliente, @Cliente), @CorreoCliente,
                @Subtotal, ISNULL(@Porcentaje, 0), @Descuento, @Total);
        SELECT @Numero = Numero FROM [dbo].[Facturas] WHERE Id = @IdFactura;

        INSERT INTO [dbo].[FacturasDetalle] (IdFactura, IdProducto, Cantidad, PrecioUnitario)
        SELECT @IdFactura, IdProducto, Cantidad, PrecioUnitario FROM @Items;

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

        INSERT INTO [dbo].[RegistroContable] (Tipo, Documento, Monto, Detalle, IdUsuario)
        VALUES ('Emision', @Numero, @Total, LEFT(CONCAT('Factura emitida de la venta ', @NumeroVenta), 300), @IdUsuario);

        INSERT INTO [dbo].[Bitacora] (IdUsuario, Accion, Detalle) VALUES (@IdUsuario, 'EMITIR_FACTURA', @Numero);
    COMMIT TRAN

    SELECT @IdFactura AS Id, @Numero AS Numero, @Total AS Total, @Inconsistente AS Inconsistencia;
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

    IF @Stock > 0 OR @Descontinuado = 1
        UPDATE [dbo].[AlertasInventario]
        SET Estado = 'Resuelta', FechaResolucion = GETDATE()
        WHERE IdProducto = @IdProducto AND Tipo = 'StockCero' AND Estado = 'Abierta';
END
GO

IF OBJECT_ID('dbo.ListarDestinatariosAlerta') IS NOT NULL DROP PROCEDURE [dbo].[ListarDestinatariosAlerta];
GO
CREATE PROCEDURE [dbo].[ListarDestinatariosAlerta]
AS
BEGIN
    SET NOCOUNT ON;
    SELECT u.Nombre, u.CorreoElectronico
    FROM [dbo].[Usuarios] u INNER JOIN [dbo].[Roles] r ON r.Id = u.IdRol
    WHERE u.Activo = 1
      AND (r.Nombre = 'Encargado de Inventario'
           OR (r.Nombre = 'Administrador' AND NOT EXISTS (SELECT 1 FROM [dbo].[Usuarios] x INNER JOIN [dbo].[Roles] rx ON rx.Id = x.IdRol
                                                           WHERE x.Activo = 1 AND rx.Nombre = 'Encargado de Inventario')));
END
GO

IF OBJECT_ID('dbo.ListarNotificaciones') IS NOT NULL DROP PROCEDURE [dbo].[ListarNotificaciones];
GO
CREATE PROCEDURE [dbo].[ListarNotificaciones]
@Estado VARCHAR(10) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP (200) n.Id, n.Tipo, n.Asunto, n.Mensaje, n.CantidadProductos, n.CorreoEnviado, n.FechaCreacion,
           n.Leida, n.FechaLectura, u.Nombre AS UsuarioLee
    FROM [dbo].[NotificacionesInventario] n
    LEFT JOIN [dbo].[Usuarios] u ON u.Id = n.IdUsuarioLee
    WHERE @Estado IS NULL
       OR (@Estado = 'NoLeida' AND n.Leida = 0)
       OR (@Estado = 'Leida' AND n.Leida = 1)
    ORDER BY n.FechaCreacion DESC;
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
    SELECT v.Id, v.Numero, v.Fecha, v.Cliente, v.ClienteDocumento, v.Subtotal, v.PorcentajeDescuento, v.MontoDescuento,
           v.Total, v.Estado,
           f.Id AS IdFactura, f.Numero AS NumeroFactura, f.Estado AS EstadoFactura, f.Fecha AS FechaFactura
    FROM [dbo].[Ventas] v
    OUTER APPLY (SELECT TOP 1 Id, Numero, Estado, Fecha FROM [dbo].[Facturas] x WHERE x.IdVenta = v.Id ORDER BY x.Fecha DESC) f
    WHERE (@Desde IS NULL OR v.Fecha >= @Desde)
      AND (@Hasta IS NULL OR v.Fecha < DATEADD(DAY, 1, CAST(@Hasta AS DATETIME)))
      AND (@Estado IS NULL OR v.Estado = @Estado)
    ORDER BY v.Fecha DESC;
END
GO

IF OBJECT_ID('dbo.MarcarNotificacionEnviada') IS NOT NULL DROP PROCEDURE [dbo].[MarcarNotificacionEnviada];
GO
CREATE PROCEDURE [dbo].[MarcarNotificacionEnviada]
@Id      UNIQUEIDENTIFIER,
@Enviado BIT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE [dbo].[NotificacionesInventario] SET CorreoEnviado = @Enviado WHERE Id = @Id;
END
GO

IF OBJECT_ID('dbo.MarcarNotificacionLeida') IS NOT NULL DROP PROCEDURE [dbo].[MarcarNotificacionLeida];
GO
CREATE PROCEDURE [dbo].[MarcarNotificacionLeida]
@Id        UNIQUEIDENTIFIER,
@IdUsuario UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM [dbo].[NotificacionesInventario] WHERE Id = @Id)
        THROW 50170, N'La notificación no existe', 1;

    UPDATE [dbo].[NotificacionesInventario]
    SET Leida = 1, FechaLectura = GETDATE(), IdUsuarioLee = @IdUsuario
    WHERE Id = @Id AND Leida = 0;

    IF @@ROWCOUNT > 0
        INSERT INTO [dbo].[Bitacora] (IdUsuario, Accion, Detalle) VALUES (@IdUsuario, 'LEER_NOTIFICACION', CAST(@Id AS VARCHAR(40)));
END
GO

IF OBJECT_ID('dbo.ObtenerDashboardVentas') IS NOT NULL DROP PROCEDURE [dbo].[ObtenerDashboardVentas];
GO

CREATE PROCEDURE [dbo].[ObtenerDashboardVentas]
@Desde DATE,
@Hasta DATE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Fin DATETIME = DATEADD(DAY, 1, CAST(@Hasta AS DATETIME));

    SELECT COUNT(*) AS CantidadVentas,
           ISNULL(SUM(v.Total), 0) AS TotalVentas,
           ISNULL(AVG(v.Total), 0) AS TicketPromedio,
           ISNULL(SUM(v.MontoDescuento), 0) AS TotalDescuentos,
           ISNULL((SELECT SUM(d.Cantidad) FROM [dbo].[VentasDetalle] d
                   INNER JOIN [dbo].[Ventas] x ON x.Id = d.IdVenta
                   WHERE x.Estado = 'Confirmada' AND x.Fecha >= @Desde AND x.Fecha < @Fin), 0) AS UnidadesVendidas
    FROM [dbo].[Ventas] v
    WHERE v.Estado = 'Confirmada' AND v.Fecha >= @Desde AND v.Fecha < @Fin;

    SELECT TOP 10 p.CodigoProducto, p.Nombre AS Producto, SUM(d.Cantidad) AS Unidades,
           CAST(SUM(d.Cantidad * d.PrecioUnitario) AS DECIMAL(14,2)) AS Monto
    FROM [dbo].[VentasDetalle] d
    INNER JOIN [dbo].[Ventas] v ON v.Id = d.IdVenta
    INNER JOIN [dbo].[Productos] p ON p.Id = d.IdProducto
    WHERE v.Estado = 'Confirmada' AND v.Fecha >= @Desde AND v.Fecha < @Fin
    GROUP BY p.CodigoProducto, p.Nombre
    ORDER BY SUM(d.Cantidad) DESC, p.Nombre;

    SELECT YEAR(v.Fecha) AS Anio, MONTH(v.Fecha) AS Mes, COUNT(*) AS Cantidad, SUM(v.Total) AS Total
    FROM [dbo].[Ventas] v
    WHERE v.Estado = 'Confirmada' AND v.Fecha >= @Desde AND v.Fecha < @Fin
    GROUP BY YEAR(v.Fecha), MONTH(v.Fecha)
    ORDER BY YEAR(v.Fecha), MONTH(v.Fecha);
END
GO

IF OBJECT_ID('dbo.ObtenerFacturaImpresion') IS NOT NULL DROP PROCEDURE [dbo].[ObtenerFacturaImpresion];
GO

CREATE PROCEDURE [dbo].[ObtenerFacturaImpresion]
@IdFactura UNIQUEIDENTIFIER,
@Copia     BIT = 0,
@IdUsuario UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Numero VARCHAR(20);
    SELECT @Numero = Numero FROM [dbo].[Facturas] WHERE Id = @IdFactura;
    IF @Numero IS NULL
        THROW 50136, N'La factura no existe', 1;

    IF @Copia = 1
    BEGIN
        UPDATE [dbo].[Facturas] SET Reimpresiones = Reimpresiones + 1 WHERE Id = @IdFactura;
        INSERT INTO [dbo].[Bitacora] (IdUsuario, Accion, Detalle) VALUES (@IdUsuario, 'REIMPRIMIR_FACTURA', @Numero);
    END

    SELECT f.Id, f.Numero, f.Fecha, f.Estado, f.MotivoAnulacion, v.Numero AS NumeroVenta,
           f.ClienteDocumento, f.ClienteNombre, f.ClienteCorreo,
           f.Subtotal, f.PorcentajeDescuento, f.MontoDescuento, f.Total, f.Reimpresiones,
           CAST(@Copia AS BIT) AS EsCopia
    FROM [dbo].[Facturas] f INNER JOIN [dbo].[Ventas] v ON v.Id = f.IdVenta
    WHERE f.Id = @IdFactura;

    SELECT p.CodigoProducto, p.Nombre AS Producto, d.Cantidad, d.PrecioUnitario,
           CAST(d.Cantidad * d.PrecioUnitario AS DECIMAL(14,2)) AS Subtotal
    FROM [dbo].[FacturasDetalle] d INNER JOIN [dbo].[Productos] p ON p.Id = d.IdProducto
    WHERE d.IdFactura = @IdFactura
    ORDER BY p.Nombre;
END
GO

IF OBJECT_ID('dbo.ReporteMovimientos') IS NOT NULL DROP PROCEDURE [dbo].[ReporteMovimientos];
GO
CREATE PROCEDURE [dbo].[ReporteMovimientos]
@Desde DATE,
@Hasta DATE
AS
BEGIN
    SET NOCOUNT ON;
    SELECT mv.Id, mv.Fecha, p.CodigoProducto, p.Nombre AS Producto, mv.Tipo,
           CASE WHEN mv.Tipo LIKE 'Ajuste%' THEN 'Ajuste'
                WHEN mv.Cantidad >= 0 THEN 'Entrada'
                ELSE 'Salida' END AS Clasificacion,
           mv.Cantidad, mv.StockAnterior, mv.StockNuevo, mv.Motivo, mv.NumeroFactura, mv.Revertido, u.Nombre AS Usuario
    FROM [dbo].[MovimientosInventario] mv
    INNER JOIN [dbo].[Productos] p ON p.Id = mv.IdProducto
    LEFT JOIN [dbo].[Usuarios] u ON u.Id = mv.IdUsuario
    WHERE mv.Fecha >= @Desde AND mv.Fecha < DATEADD(DAY, 1, CAST(@Hasta AS DATETIME))
    ORDER BY mv.Fecha, mv.Id;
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

    UPDATE a
    SET a.Estado = 'Resuelta', a.FechaResolucion = GETDATE()
    FROM [dbo].[AlertasInventario] a
    INNER JOIN [dbo].[Productos] p ON p.Id = a.IdProducto
    WHERE a.Tipo = 'StockCero' AND a.Estado = 'Abierta'
      AND (p.Descontinuado = 1 OR p.Stock > 0);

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

IF OBJECT_ID('dbo.VerificarStockCritico') IS NOT NULL DROP PROCEDURE [dbo].[VerificarStockCritico];
GO

CREATE PROCEDURE [dbo].[VerificarStockCritico]
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Nuevos TABLE (IdProducto UNIQUEIDENTIFIER, Codigo VARCHAR(30), Nombre VARCHAR(150));
    DECLARE @Id UNIQUEIDENTIFIER = NEWID(), @Cantidad INT, @Lista NVARCHAR(MAX), @Asunto VARCHAR(200), @Mensaje VARCHAR(1500);

    BEGIN TRAN

        EXEC sp_getapplock @Resource = N'Ankh_StockCritico', @LockMode = 'Exclusive', @LockOwner = 'Transaction', @LockTimeout = 10000;

        INSERT INTO @Nuevos
        SELECT p.Id, p.CodigoProducto, p.Nombre
        FROM [dbo].[Productos] p
        WHERE p.Descontinuado = 0 AND p.Stock <= 0
          AND NOT EXISTS (SELECT 1 FROM [dbo].[AlertasInventario] a
                          WHERE a.IdProducto = p.Id AND a.Tipo = 'StockCero' AND a.Estado = 'Abierta');
        SET @Cantidad = @@ROWCOUNT;

        IF @Cantidad = 0
        BEGIN
            COMMIT TRAN;
            RETURN;
        END

        INSERT INTO [dbo].[AlertasInventario] (Id, Tipo, Destino, IdProducto, Mensaje)
        SELECT NEWID(), 'StockCero', 'Inventario', IdProducto, LEFT(CONCAT('Sin stock: "', Nombre, '" (', Codigo, ') llegó a 0 unidades'), 400)
        FROM @Nuevos;

        SET @Lista = STUFF((SELECT '; ' + Nombre + ' (' + Codigo + ')' FROM @Nuevos ORDER BY Nombre
                            FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 2, '');
        SET @Asunto = CASE WHEN @Cantidad = 1
                           THEN LEFT(CONCAT('Alerta de inventario: ', (SELECT TOP 1 Nombre FROM @Nuevos), ' sin stock'), 200)
                           ELSE CONCAT('Alerta de inventario: ', @Cantidad, ' productos sin stock') END;
        SET @Mensaje = LEFT(CONCAT(CASE WHEN @Cantidad = 1 THEN 'Producto sin existencias: ' ELSE 'Productos sin existencias: ' END, @Lista), 1500);

        INSERT INTO [dbo].[NotificacionesInventario] (Id, Tipo, Asunto, Mensaje, CantidadProductos)
        VALUES (@Id, 'StockCero', @Asunto, @Mensaje, @Cantidad);
    COMMIT TRAN

    SELECT @Id AS Id, @Asunto AS Asunto, @Mensaje AS Mensaje, @Cantidad AS CantidadProductos;
END
GO

PRINT 'Ventas, facturas, descuentos, reportes y alertas listos.';
