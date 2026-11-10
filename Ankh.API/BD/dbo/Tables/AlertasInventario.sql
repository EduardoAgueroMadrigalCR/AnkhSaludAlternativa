-- RF-18 / RF-19 / RF-20: alertas para el encargado (Destino = Inventario) y para el administrador
CREATE TABLE [dbo].[AlertasInventario] (
    [Id]                UNIQUEIDENTIFIER NOT NULL,
    [Tipo]              VARCHAR(30)      NOT NULL,
    [Destino]           VARCHAR(20)      NOT NULL,
    [IdProducto]        UNIQUEIDENTIFIER NULL,
    [Mensaje]           VARCHAR(400)     NOT NULL,
    [Estado]            VARCHAR(20)      NOT NULL CONSTRAINT [DF_Alertas_Estado] DEFAULT ('Abierta'),
    [FechaCreacion]     DATETIME         NOT NULL CONSTRAINT [DF_Alertas_Fecha] DEFAULT (GETDATE()),
    [FechaResolucion]   DATETIME         NULL,
    [IdUsuarioResuelve] UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_AlertasInventario] PRIMARY KEY CLUSTERED ([Id] ASC)
);
