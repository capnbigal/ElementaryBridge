/*
    ============================================================================
    ElementaryBridge - Fix identity-cache gap on dbo.ToolSlotConfigurations
    ----------------------------------------------------------------------------
    Symptom:
        Inserting after a SQL Server / LocalDB restart jumps the CID by ~1000
        (e.g. last CID was 7, next INSERT produces 1002).

    Cause:
        SQL Server 2012+ pre-allocates IDENTITY values in batches of 1000 for
        int columns ("identity cache"). If the service stops before that batch
        is fully consumed, the unused values are discarded and the next batch
        starts after them. LocalDB shuts down on idle, so this is very easy
        to trigger during development.

    What this script does:
        1. Reseeds dbo.ToolSlotConfigurations so the next INSERT continues
           from MAX(CID) + 1 instead of from the next cached batch.
        2. Turns IDENTITY_CACHE OFF for the current database so SQL Server
           stops pre-allocating identity batches. New IDENTITY values will
           still be unique and monotonically increasing, but no longer
           jump after a service restart.

    What this script does NOT do:
        - It does not alter the dbo.ToolSlotConfigurations schema.
        - It does not touch existing rows.

    Trade-off:
        IDENTITY_CACHE OFF makes very large bulk INSERTs slightly slower
        because SQL Server has to journal each identity allocation. For a
        configuration table this cost is negligible.

    Run this against ElementaryDB. The script is idempotent and safe to
    re-run at any time.
    ============================================================================
*/

USE ElementaryDB;
GO

SET NOCOUNT ON;
GO

-- 1. Show current state (informational).
SELECT
    IDENT_CURRENT(N'dbo.ToolSlotConfigurations')                                AS CurrentIdentitySeed,
    (SELECT ISNULL(MAX(CID), 0) FROM dbo.ToolSlotConfigurations)                AS MaxCidInTable,
    (SELECT COUNT(*)            FROM dbo.ToolSlotConfigurations)                AS RowCountInTable;
GO

-- 2. Reseed identity so the next INSERT is MAX(CID) + 1.
--    DBCC CHECKIDENT(..., RESEED, N) sets the "next value" to N + 1.
--    If the table is empty we reseed to 0 so the next INSERT produces 1.
DECLARE @MaxCid int = (SELECT ISNULL(MAX(CID), 0) FROM dbo.ToolSlotConfigurations);
DBCC CHECKIDENT (N'dbo.ToolSlotConfigurations', RESEED, @MaxCid);
GO

-- 3. Permanently disable the identity cache for this database.
--    This is the actual fix for the "+1000 gap after restart" symptom.
ALTER DATABASE SCOPED CONFIGURATION SET IDENTITY_CACHE = OFF;
GO

-- 4. Verify.
SELECT
    name                AS Setting,
    value               AS Value,         -- expect 0 (= OFF)
    value_for_secondary AS SecondaryValue
FROM sys.database_scoped_configurations
WHERE name = N'IDENTITY_CACHE';

SELECT
    IDENT_CURRENT(N'dbo.ToolSlotConfigurations') AS NewIdentitySeed_NextWillBeThisPlusOne;
GO
