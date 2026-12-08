CREATE TABLE [dbo].[NotificacionesInventario] (
    [Id]                UNIQUEIDENTIFIER NOT NULL,
    [Tipo]              VARCHAR(30)      NOT NULL,
    [Asunto]            VARCHAR(200)     NOT NULL,
    [Mensaje]           VARCHAR(1500)    NOT NULL,
    [CantidadProductos] INT              NOT NULL CONSTRAINT [DF_Notif_Cantidad] DEFAULT (1),
    [CorreoEnviado]     BIT              NULL,
    [FechaCreacion]     DATETIME         NOT NULL CONSTRAINT [DF_Notif_Fecha] DEFAULT (GETDATE()),
    [Leida]             BIT              NOT NULL CONSTRAINT [DF_Notif_Leida] DEFAULT (0),
    [FechaLectura]      DATETIME         NULL,
    [IdUsuarioLee]      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_NotificacionesInventario] PRIMARY KEY CLUSTERED ([Id] ASC)
);
