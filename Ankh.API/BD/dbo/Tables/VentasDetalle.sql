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
