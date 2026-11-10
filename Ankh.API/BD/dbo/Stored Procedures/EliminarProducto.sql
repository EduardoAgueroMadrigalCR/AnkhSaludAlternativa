-- Elimina definitivamente un producto y su historial (para ocultarlo sin perder datos, use DescontinuarProducto)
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

    -- Con movimientos de inventario, ingresos, ventas o conteos ya no se puede borrar: debe descontinuarse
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
