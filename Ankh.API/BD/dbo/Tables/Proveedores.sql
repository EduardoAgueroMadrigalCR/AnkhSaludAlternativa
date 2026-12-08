CREATE TABLE [dbo].[Proveedores] (
    [Id]                       UNIQUEIDENTIFIER NOT NULL,
    [RazonSocial]              VARCHAR(150)     NOT NULL,
    [IdentificacionTributaria] VARCHAR(30)      NOT NULL,
    [ContactoNombre]           VARCHAR(100)     NULL,
    [Telefono]                 VARCHAR(30)      NOT NULL,
    [Correo]                   VARCHAR(150)     NOT NULL,
    [Direccion]                VARCHAR(250)     NULL,
    [Ubicacion]                VARCHAR(100)     NULL,
    [FechaCreacion]            DATETIME         NOT NULL CONSTRAINT [DF_Proveedores_FechaCreacion] DEFAULT (GETDATE()),
    [FechaModificacion]        DATETIME         NULL,
    [UsuarioCrea]              UNIQUEIDENTIFIER NULL,
    [UsuarioModifica]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_Proveedores] PRIMARY KEY CLUSTERED ([Id] ASC),
    CONSTRAINT [UQ_Proveedores_Identificacion] UNIQUE ([IdentificacionTributaria])
);
