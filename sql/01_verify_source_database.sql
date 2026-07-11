-- ============================================================
-- Sales OLAP - Script 01: Restore & Verify Source Database
-- ============================================================

USE sales_olap;
GO

-- Verify restored tables and row counts
SELECT
    t.name         AS TableName,
    p.rows         AS [RowCount] -- Removed the extra comma and added brackets
FROM sys.tables     t
JOIN sys.partitions p ON t.object_id = p.object_id
                      AND p.index_id IN (0,1)
WHERE t.is_ms_shipped = 0
ORDER BY t.name;
GO

-- Preview each table (Required for your Project Report)
SELECT TOP 5 * FROM dbo.TimeDim;
SELECT TOP 5 * FROM dbo.ProductDim;
SELECT TOP 5 * FROM dbo.CustomerDim;
SELECT TOP 5 * FROM dbo.SalesmanDim;
SELECT TOP 5 * FROM dbo.ChannelDim;
SELECT TOP 5 * FROM dbo.[Fact Sales];
GO