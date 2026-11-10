-- RF-14: registra el ingreso, incrementa el stock y vincula el ingreso al proveedor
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

    -- RF-14 escenario 2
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

    -- RF-14 escenario 3: el producto no figura en el catalogo de marcas del proveedor -> pide confirmar la relacion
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
