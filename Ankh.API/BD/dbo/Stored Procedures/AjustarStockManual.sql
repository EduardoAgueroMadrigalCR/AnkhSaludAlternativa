-- RF-16: incremento manual con motivo obligatorio; si supera el limite, el encargado necesita aprobacion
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
    -- RF-16 escenario 2
    IF NULLIF(LTRIM(RTRIM(@Motivo)), '') IS NULL
        THROW 50122, N'El motivo del ajuste es obligatorio', 1;
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Productos] WHERE Id = @IdProducto)
        THROW 50083, N'El producto no existe', 1;

    DECLARE @Limite INT = ISNULL([dbo].[fn_Config]('LimiteAjusteManual'), 50);

    -- RF-16 escenario 3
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
