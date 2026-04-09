/*
    ============================================================================
    ElementaryBridge - Tool Slot Configuration Audit trigger
    ----------------------------------------------------------------------------
    AFTER INSERT, UPDATE, DELETE trigger on dbo.ToolSlotConfigurations.

    Writes one row PER CHANGED FIELD into dbo.ToolSlotConfigurationAudits:
      - INSERT  -> one row per non-null new value
      - DELETE  -> one row per non-null old value
      - UPDATE  -> one row per field where old value <> new value (NULL-safe)

    Set-based, no cursors, multi-row safe. Uses CREATE OR ALTER so the script
    is idempotent. Run AFTER 01_Create_ToolSlotConfigurationAudits_Table.sql.
    ============================================================================
*/

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER TRIGGER dbo.trg_ToolSlotConfigurations_Audit
ON dbo.ToolSlotConfigurations
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @ChangedOnUtc datetime2(3)  = SYSUTCDATETIME();
    DECLARE @ChangedBy    nvarchar(256) = COALESCE(SUSER_SNAME(), N'(unknown)');

    DECLARE @HasInserted bit = CASE WHEN EXISTS (SELECT 1 FROM inserted) THEN 1 ELSE 0 END;
    DECLARE @HasDeleted  bit = CASE WHEN EXISTS (SELECT 1 FROM deleted)  THEN 1 ELSE 0 END;

    /* ---------------------------------------------------------------------- *
     *  INSERT
     * ---------------------------------------------------------------------- */
    IF @HasInserted = 1 AND @HasDeleted = 0
    BEGIN
        INSERT INTO dbo.ToolSlotConfigurationAudits
            (ToolSlotConfigurationId, AuditAction, FieldName, OldValue, NewValue, ChangedOnUtc, ChangedBy)
        SELECT
            i.CID,
            N'INSERT',
            v.FieldName,
            NULL,
            v.NewValue,
            @ChangedOnUtc,
            @ChangedBy
        FROM inserted AS i
        CROSS APPLY (VALUES
            (N'FAMILY',      i.FAMILY),
            (N'MT_CODE',     i.MT_CODE),
            (N'DESTINATION', i.DESTINATION),
            (N'FCL1',        i.FCL1),
            (N'FCL2',        i.FCL2),
            (N'FCR1',        i.FCR1),
            (N'FFL1',        i.FFL1),
            (N'FFL2',        i.FFL2),
            (N'FFR1',        i.FFR1),
            (N'FFR2',        i.FFR2),
            (N'FFR3',        i.FFR3),
            (N'FFR4',        i.FFR4),
            (N'RCL1',        i.RCL1),
            (N'RCR1',        i.RCR1),
            (N'RCR2',        i.RCR2),
            (N'RFL1',        i.RFL1),
            (N'RFR1',        i.RFR1),
            (N'RFR2',        i.RFR2),
            (N'IsActive',    CONVERT(nvarchar(10), i.IsActive))
        ) AS v(FieldName, NewValue)
        WHERE v.NewValue IS NOT NULL;

        RETURN;
    END

    /* ---------------------------------------------------------------------- *
     *  DELETE
     * ---------------------------------------------------------------------- */
    IF @HasInserted = 0 AND @HasDeleted = 1
    BEGIN
        INSERT INTO dbo.ToolSlotConfigurationAudits
            (ToolSlotConfigurationId, AuditAction, FieldName, OldValue, NewValue, ChangedOnUtc, ChangedBy)
        SELECT
            d.CID,
            N'DELETE',
            v.FieldName,
            v.OldValue,
            NULL,
            @ChangedOnUtc,
            @ChangedBy
        FROM deleted AS d
        CROSS APPLY (VALUES
            (N'FAMILY',      d.FAMILY),
            (N'MT_CODE',     d.MT_CODE),
            (N'DESTINATION', d.DESTINATION),
            (N'FCL1',        d.FCL1),
            (N'FCL2',        d.FCL2),
            (N'FCR1',        d.FCR1),
            (N'FFL1',        d.FFL1),
            (N'FFL2',        d.FFL2),
            (N'FFR1',        d.FFR1),
            (N'FFR2',        d.FFR2),
            (N'FFR3',        d.FFR3),
            (N'FFR4',        d.FFR4),
            (N'RCL1',        d.RCL1),
            (N'RCR1',        d.RCR1),
            (N'RCR2',        d.RCR2),
            (N'RFL1',        d.RFL1),
            (N'RFR1',        d.RFR1),
            (N'RFR2',        d.RFR2),
            (N'IsActive',    CONVERT(nvarchar(10), d.IsActive))
        ) AS v(FieldName, OldValue)
        WHERE v.OldValue IS NOT NULL;

        RETURN;
    END

    /* ---------------------------------------------------------------------- *
     *  UPDATE - one row per field that actually changed (NULL-safe compare)
     * ---------------------------------------------------------------------- */
    IF @HasInserted = 1 AND @HasDeleted = 1
    BEGIN
        INSERT INTO dbo.ToolSlotConfigurationAudits
            (ToolSlotConfigurationId, AuditAction, FieldName, OldValue, NewValue, ChangedOnUtc, ChangedBy)
        SELECT
            i.CID,
            N'UPDATE',
            v.FieldName,
            v.OldValue,
            v.NewValue,
            @ChangedOnUtc,
            @ChangedBy
        FROM inserted AS i
        INNER JOIN deleted AS d ON i.CID = d.CID
        CROSS APPLY (VALUES
            (N'FAMILY',      d.FAMILY,                          i.FAMILY),
            (N'MT_CODE',     d.MT_CODE,                         i.MT_CODE),
            (N'DESTINATION', d.DESTINATION,                     i.DESTINATION),
            (N'FCL1',        d.FCL1,                            i.FCL1),
            (N'FCL2',        d.FCL2,                            i.FCL2),
            (N'FCR1',        d.FCR1,                            i.FCR1),
            (N'FFL1',        d.FFL1,                            i.FFL1),
            (N'FFL2',        d.FFL2,                            i.FFL2),
            (N'FFR1',        d.FFR1,                            i.FFR1),
            (N'FFR2',        d.FFR2,                            i.FFR2),
            (N'FFR3',        d.FFR3,                            i.FFR3),
            (N'FFR4',        d.FFR4,                            i.FFR4),
            (N'RCL1',        d.RCL1,                            i.RCL1),
            (N'RCR1',        d.RCR1,                            i.RCR1),
            (N'RCR2',        d.RCR2,                            i.RCR2),
            (N'RFL1',        d.RFL1,                            i.RFL1),
            (N'RFR1',        d.RFR1,                            i.RFR1),
            (N'RFR2',        d.RFR2,                            i.RFR2),
            (N'IsActive',    CONVERT(nvarchar(10), d.IsActive), CONVERT(nvarchar(10), i.IsActive))
        ) AS v(FieldName, OldValue, NewValue)
        WHERE EXISTS (SELECT v.OldValue EXCEPT SELECT v.NewValue);

        RETURN;
    END
END
GO
