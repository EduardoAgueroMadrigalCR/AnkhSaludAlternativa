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
