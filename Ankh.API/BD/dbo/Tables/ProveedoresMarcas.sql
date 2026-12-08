-- RF-22: marcas que suministra cada proveedor
CREATE TABLE [dbo].[ProveedoresMarcas] (
    [IdProveedor] UNIQUEIDENTIFIER NOT NULL,
    [IdMarca]     UNIQUEIDENTIFIER NOT NULL,
    CONSTRAINT [PK_ProveedoresMarcas] PRIMARY KEY CLUSTERED ([IdProveedor] ASC, [IdMarca] ASC),
    CONSTRAINT [FK_ProveedoresMarcas_Proveedores] FOREIGN KEY ([IdProveedor]) REFERENCES [dbo].[Proveedores] ([Id]),
    CONSTRAINT [FK_ProveedoresMarcas_Marcas] FOREIGN KEY ([IdMarca]) REFERENCES [dbo].[Marcas] ([Id])
);
