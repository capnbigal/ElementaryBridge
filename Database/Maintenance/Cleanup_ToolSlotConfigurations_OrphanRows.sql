/*
    ============================================================================
    ElementaryBridge - Remove orphan ToolSlotConfigurations rows + reseed
    ----------------------------------------------------------------------------
    Purpose:
        After IDENTITY_CACHE was disabled (see
        Fix_ToolSlotConfigurations_IdentityGap.sql), there may still be one or
        more "orphan" rows whose CID jumped past the previous good values
        (e.g. 1, 2, 3, 4, 5, 6, 7, 1002). This script removes those orphans
        and reseeds the identity so the next INSERT continues from the highest
        good CID + 1.

    How to use:
        1. Set @MaxGoodCid below to the highest CID you want to KEEP.
           Any row with CID > @MaxGoodCid will be deleted.
        2. The DELETE will fire the audit trigger and produce DELETE rows in
           dbo.ToolSlotConfigurationAudits for the removed records. That is
           expected and accurate.

    Safety:
        - Wrapped in a transaction. The script previews what would be deleted
          first; if anything looks wrong, hit cancel before COMMIT.
        - Idempotent: re-running is a no-op once the orphans are gone.
        - Does NOT alter the dbo.ToolSlotConfigurations schema.
    ============================================================================
*/

USE ElementaryDB;
GO

SET NOCOUNT ON;
GO

DECLARE @MaxGoodCid int = 8;   -- <-- EDIT THIS to the highest CID you want to keep

BEGIN TRANSACTION;

-- 1. Preview the rows that will be deleted.
SELECT
    CID,
    FAMILY,
    MT_CODE,
    DESTINATION,
    IsActive
FROM dbo.ToolSlotConfigurations
WHERE CID > @MaxGoodCid
ORDER BY CID;

-- 2. Delete the orphan rows.
DELETE FROM dbo.ToolSlotConfigurations
WHERE CID > @MaxGoodCid;

PRINT CONCAT(N'Deleted ', @@ROWCOUNT, N' orphan row(s) with CID > ', @MaxGoodCid, N'.');

-- 3. Reseed identity to the new MAX(CID) so the next INSERT is MAX(CID) + 1.
--    If the table is empty after the delete, reseed to 0 so next INSERT is 1.
DECLARE @MaxCid int = (SELECT ISNULL(MAX(CID), 0) FROM dbo.ToolSlotConfigurations);
DBCC CHECKIDENT (N'dbo.ToolSlotConfigurations', RESEED, @MaxCid);

COMMIT TRANSACTION;
GO

-- 4. Verify.
SELECT
    IDENT_CURRENT(N'dbo.ToolSlotConfigurations')                 AS NewIdentitySeed_NextWillBeThisPlusOne,
    (SELECT MAX(CID) FROM dbo.ToolSlotConfigurations)            AS MaxCidInTable,
    (SELECT COUNT(*) FROM dbo.ToolSlotConfigurations)            AS RowCountInTable;

SELECT name AS Setting, value AS Value
FROM sys.database_scoped_configurations
WHERE name = N'IDENTITY_CACHE';
GO
