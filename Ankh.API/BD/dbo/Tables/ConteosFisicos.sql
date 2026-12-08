CREATE TABLE [dbo].[ConteosFisicos] (
    [Id]                  UNIQUEIDENTIFIER NOT NULL,
    [IdConteoProgramado]  UNIQUEIDENTIFIER NULL,
    [Fecha]               DATETIME         NOT NULL CONSTRAINT [DF_ConteosFisicos_Fecha] DEFAULT (GETDATE()),
    [IdUsuario]           UNIQUEIDENTIFIER NULL,
    [TotalProductos]      INT              NOT NULL CONSTRAINT [DF_ConteosFisicos_Total] DEFAULT (0),
    [Discrepancias]       INT              NOT NULL CONSTRAINT [DF_ConteosFisicos_Disc] DEFAULT (0),
    CONSTRAINT [PK_ConteosFisicos] PRIMARY KEY CLUSTERED ([Id] ASC)
);
