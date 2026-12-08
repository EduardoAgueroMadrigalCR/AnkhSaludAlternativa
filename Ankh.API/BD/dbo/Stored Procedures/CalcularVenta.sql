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
