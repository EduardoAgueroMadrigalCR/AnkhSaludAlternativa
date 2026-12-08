CREATE TABLE [dbo].[RegistroContable] (
    [Id]        BIGINT IDENTITY(1,1) NOT NULL,
    [Fecha]     DATETIME         NOT NULL CONSTRAINT [DF_RegContable_Fecha] DEFAULT (GETDATE()),
    [Tipo]      VARCHAR(20)      NOT NULL,
    [Documento] VARCHAR(30)      NOT NULL,
    [Monto]     DECIMAL(14,2)    NOT NULL,
    [Detalle]   VARCHAR(300)     NULL,
    [IdUsuario] UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RegistroContable] PRIMARY KEY CLUSTERED ([Id] ASC)
);
