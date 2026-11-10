-- RF-20 escenario 3: conteos ciclicos
CREATE TABLE [dbo].[ConteosProgramados] (
    [Id]              UNIQUEIDENTIFIER NOT NULL,
    [Nombre]          VARCHAR(100)     NOT NULL,
    [FechaProgramada] DATE             NOT NULL,
    [IdCategoria]     UNIQUEIDENTIFIER NULL,
    [Estado]          VARCHAR(20)      NOT NULL CONSTRAINT [DF_ConteosProgramados_Estado] DEFAULT ('Programado'),
    [FechaHabilitado] DATETIME         NULL,
    [FechaCompletado] DATETIME         NULL,
    [UsuarioCrea]     UNIQUEIDENTIFIER NULL,
    [FechaCreacion]   DATETIME         NOT NULL CONSTRAINT [DF_ConteosProgramados_Fecha] DEFAULT (GETDATE()),
    CONSTRAINT [PK_ConteosProgramados] PRIMARY KEY CLUSTERED ([Id] ASC)
);
