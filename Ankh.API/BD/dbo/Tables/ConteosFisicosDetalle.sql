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
