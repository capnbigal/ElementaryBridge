/*
    ============================================================================
    ElementaryBridge - Tool Slot Configuration Audit table
    ----------------------------------------------------------------------------
    Creates the dbo.ToolSlotConfigurationAudits table that stores per-field
    change history for dbo.ToolSlotConfigurations.

    This script is idempotent: it can be re-run safely. It does NOT alter
    dbo.ToolSlotConfigurations.

    Run this script BEFORE 02_Create_ToolSlotConfigurationAudits_Trigger.sql.
    ============================================================================
*/

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.tables       AS t
    INNER JOIN sys.schemas AS s ON s.schema_id = t.schema_id
    WHERE s.name = N'dbo'
      AND t.name = N'ToolSlotConfigurationAudits'
)
BEGIN
    CREATE TABLE dbo.ToolSlotConfigurationAudits
    (
        AuditId                 bigint        IDENTITY(1,1) NOT NULL,
        ToolSlotConfigurationId int           NOT NULL,
        AuditAction             nvarchar(10)  NOT NULL,
        FieldName               nvarchar(128) NOT NULL,
        OldValue                nvarchar(MAX) NULL,
        NewValue                nvarchar(MAX) NULL,
        ChangedOnUtc            datetime2(3)  NOT NULL
            CONSTRAINT DF_ToolSlotConfigurationAudits_ChangedOnUtc DEFAULT (SYSUTCDATETIME()),
        ChangedBy               nvarchar(256) NOT NULL
            CONSTRAINT DF_ToolSlotConfigurationAudits_ChangedBy DEFAULT (SUSER_SNAME()),
        CONSTRAINT PK_ToolSlotConfigurationAudits PRIMARY KEY CLUSTERED (AuditId),
        CONSTRAINT CK_ToolSlotConfigurationAudits_AuditAction
            CHECK (AuditAction IN (N'INSERT', N'UPDATE', N'DELETE'))
    );
END
GO

-- Lookup by source record (history for a single ToolSlotConfiguration)
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = N'IX_ToolSlotConfigurationAudits_ToolSlotConfigurationId'
      AND object_id = OBJECT_ID(N'dbo.ToolSlotConfigurationAudits')
)
BEGIN
    CREATE INDEX IX_ToolSlotConfigurationAudits_ToolSlotConfigurationId
        ON dbo.ToolSlotConfigurationAudits (ToolSlotConfigurationId)
        INCLUDE (ChangedOnUtc, AuditAction, FieldName);
END
GO

-- Lookup by time (default order on the audit page is ChangedOnUtc DESC)
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = N'IX_ToolSlotConfigurationAudits_ChangedOnUtc'
      AND object_id = OBJECT_ID(N'dbo.ToolSlotConfigurationAudits')
)
BEGIN
    CREATE INDEX IX_ToolSlotConfigurationAudits_ChangedOnUtc
        ON dbo.ToolSlotConfigurationAudits (ChangedOnUtc DESC)
        INCLUDE (ToolSlotConfigurationId, AuditAction, FieldName);
END
GO
