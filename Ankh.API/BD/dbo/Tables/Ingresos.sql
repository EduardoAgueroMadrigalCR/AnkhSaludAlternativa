-- RF-14 / RF-15: entradas de mercaderia (cada ingreso genera un comprobante con numero unico)
CREATE TABLE [dbo].[Ingresos] (
    [Id]              UNIQUEIDENTIFIER NOT NULL,
    [Consecutivo]     INT IDENTITY(1,1) NOT NULL,
    [Numero]          AS ('ENT-' + RIGHT('000000' + CAST([Consecutivo] AS VARCHAR(10)), 6)) PERSISTED,
    [IdProveedor]     UNIQUEIDENTIFIER NOT NULL,
    [IdProducto]      UNIQUEIDENTIFIER NOT NULL,
    [Cantidad]        INT              NOT NULL,
    [PrecioCompra]    DECIMAL(12,2)    NOT NULL,
    [Fecha]           DATETIME         NOT NULL CONSTRAINT [DF_Ingresos_Fecha] DEFAULT (GETDATE()),
    [IdUsuario]       UNIQUEIDENTIFIER NULL,
    [Estado]          VARCHAR(20)      NOT NULL CONSTRAINT [DF_Ingresos_Estado] DEFAULT ('Registrada'),
    [FechaAnulacion]  DATETIME         NULL,
    [MotivoAnulacion] VARCHAR(300)     NULL,
    [IdUsuarioAnula]  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_Ingresos] PRIMARY KEY CLUSTERED ([Id] ASC),
    CONSTRAINT [UQ_Ingresos_Consecutivo] UNIQUE ([Consecutivo]),
    CONSTRAINT [FK_Ingresos_Proveedores] FOREIGN KEY ([IdProveedor]) REFERENCES [dbo].[Proveedores] ([Id]),
    CONSTRAINT [FK_Ingresos_Productos] FOREIGN KEY ([IdProducto]) REFERENCES [dbo].[Productos] ([Id]),
    CONSTRAINT [CK_Ingresos_Cantidad] CHECK ([Cantidad] > 0),
    CONSTRAINT [CK_Ingresos_Precio] CHECK ([PrecioCompra] > 0)
);
