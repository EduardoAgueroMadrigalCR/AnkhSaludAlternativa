-- RF-16: ajustes manuales que superan el limite y esperan aprobacion del administrador
CREATE TABLE [dbo].[SolicitudesAjuste] (
    [Id]              UNIQUEIDENTIFIER NOT NULL,
    [IdProducto]      UNIQUEIDENTIFIER NOT NULL,
    [Cantidad]        INT              NOT NULL,
    [Motivo]          VARCHAR(300)     NOT NULL,
    [IdSolicitante]   UNIQUEIDENTIFIER NULL,
    [FechaSolicitud]  DATETIME         NOT NULL CONSTRAINT [DF_SolicitudesAjuste_Fecha] DEFAULT (GETDATE()),
    [Estado]          VARCHAR(20)      NOT NULL CONSTRAINT [DF_SolicitudesAjuste_Estado] DEFAULT ('Pendiente'),
    [IdResolutor]     UNIQUEIDENTIFIER NULL,
    [FechaResolucion] DATETIME         NULL,
    CONSTRAINT [PK_SolicitudesAjuste] PRIMARY KEY CLUSTERED ([Id] ASC),
    CONSTRAINT [FK_SolicitudesAjuste_Productos] FOREIGN KEY ([IdProducto]) REFERENCES [dbo].[Productos] ([Id])
);
