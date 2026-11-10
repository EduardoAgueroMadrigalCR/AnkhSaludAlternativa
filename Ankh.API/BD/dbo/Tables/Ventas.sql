-- RF-17: ventas confirmadas (descuentan stock en el momento)
CREATE TABLE [dbo].[Ventas] (
    [Id]              UNIQUEIDENTIFIER NOT NULL,
    [Consecutivo]     INT IDENTITY(1,1) NOT NULL,
    [Numero]          AS ('VEN-' + RIGHT('000000' + CAST([Consecutivo] AS VARCHAR(10)), 6)) PERSISTED,
    [Fecha]           DATETIME         NOT NULL CONSTRAINT [DF_Ventas_Fecha] DEFAULT (GETDATE()),
    [IdUsuario]       UNIQUEIDENTIFIER NULL,
    [Cliente]         VARCHAR(150)     NULL,
    [Total]           DECIMAL(14,2)    NOT NULL CONSTRAINT [DF_Ventas_Total] DEFAULT (0),
    [Estado]          VARCHAR(20)      NOT NULL CONSTRAINT [DF_Ventas_Estado] DEFAULT ('Confirmada'),
    [FechaAnulacion]  DATETIME         NULL,
    [MotivoAnulacion] VARCHAR(300)     NULL,
    [IdUsuarioAnula]  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_Ventas] PRIMARY KEY CLUSTERED ([Id] ASC),
    CONSTRAINT [UQ_Ventas_Consecutivo] UNIQUE ([Consecutivo])
);
