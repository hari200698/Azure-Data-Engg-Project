-- ==============================================================================
-- Stored Procedure: CreateServerlessView_gold
-- Description: Dynamically generates or updates Azure Synapse Analytics / 
--              Serverless SQL Pool views over Gold Delta Lake tables in ADLS Gen2.
-- ==============================================================================

USE [SalesAnalyticsDB];
GO

CREATE OR ALTER PROCEDURE dbo.CreateServerlessView_gold
    @ViewName NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @SQL NVARCHAR(MAX);
    DECLARE @StorageAccount NVARCHAR(100) = '<your-storage-account-name>'; -- Replace with storage account name
    DECLARE @DeltaPath NVARCHAR(500);

    -- Construct Delta Lake storage location path
    SET @DeltaPath = 'https://' + @StorageAccount + '.dfs.core.windows.net/gold/SalesLT/' + @ViewName + '/';

    -- Dynamic SQL to create or alter view over Delta Lake tables
    SET @SQL = '
    CREATE OR ALTER VIEW dbo.vw_' + QUOTENAME(@ViewName) + '
    AS
    SELECT *
    FROM OPENROWSET(
        BULK ''' + @DeltaPath + ''',
        FORMAT = ''DELTA''
    ) AS [result];
    ';

    PRINT 'Executing dynamic view creation for table: ' + @ViewName;
    EXEC sp_executesql @SQL;
    PRINT 'View dbo.vw_' + @ViewName + ' created successfully.';
END;
GO
