-- RF-19: facturas de venta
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
