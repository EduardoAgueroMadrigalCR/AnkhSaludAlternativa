-- Libro de movimientos: TODO cambio de stock (ingresos, ajustes, ventas, conteos, anulaciones) queda aqui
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
GO
CREATE INDEX [IX_Movimientos_Producto] ON [dbo].[MovimientosInventario] ([IdProducto], [Fecha] DESC);
GO
CREATE INDEX [IX_Movimientos_Referencia] ON [dbo].[MovimientosInventario] ([IdReferencia]);
