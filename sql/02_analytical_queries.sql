-- ==============================================================================
-- Analytical & Business Intelligence Queries
-- Target: Azure Synapse Analytics / Azure SQL Serverless Pool Views (Gold Layer)
-- ==============================================================================

USE [SalesAnalyticsDB];
GO

-- 1. Total Sales Revenue & Order Volume by Product Category
SELECT 
    pc.Name AS ProductCategory,
    COUNT(DISTINCT soh.SalesOrderID) AS TotalOrders,
    SUM(sod.OrderQty) AS TotalUnitsSold,
    SUM(sod.LineTotal) AS TotalRevenue,
    AVG(sod.UnitPrice) AS AvgUnitPrice
FROM dbo.vw_SalesOrderDetail sod
INNER JOIN dbo.vw_SalesOrderHeader soh ON sod.SalesOrderID = soh.SalesOrderID
INNER JOIN dbo.vw_Product p ON sod.ProductID = p.ProductID
INNER JOIN dbo.vw_ProductCategory pc ON p.ProductCategoryID = pc.ProductCategoryID
GROUP BY pc.Name
ORDER BY TotalRevenue DESC;
GO

-- 2. Top 10 High-Value Customers by Lifetime Spend
SELECT TOP 10
    c.CustomerID,
    c.FirstName + ' ' + c.LastName AS CustomerFullName,
    c.CompanyName,
    c.EmailAddress,
    COUNT(DISTINCT soh.SalesOrderID) AS LifetimeOrders,
    SUM(soh.TotalDue) AS LifetimeSpend
FROM dbo.vw_Customer c
INNER JOIN dbo.vw_SalesOrderHeader soh ON c.CustomerID = soh.CustomerID
GROUP BY 
    c.CustomerID, 
    c.FirstName, 
    c.LastName, 
    c.CompanyName, 
    c.EmailAddress
ORDER BY LifetimeSpend DESC;
GO

-- 3. Monthly Sales Trend Analysis
SELECT 
    FORMAT(CAST(soh.OrderDate AS DATE), 'yyyy-MM') AS OrderMonth,
    COUNT(DISTINCT soh.SalesOrderID) AS MonthlyOrderCount,
    SUM(soh.SubTotal) AS MonthlySubTotal,
    SUM(soh.TaxAmt) AS MonthlyTaxAmount,
    SUM(soh.Freight) AS MonthlyFreight,
    SUM(soh.TotalDue) AS MonthlyGrossRevenue
FROM dbo.vw_SalesOrderHeader soh
GROUP BY FORMAT(CAST(soh.OrderDate AS DATE), 'yyyy-MM')
ORDER BY OrderMonth ASC;
GO

-- 4. Regional Sales Performance Breakdown
SELECT 
    a.CountryRegion,
    a.StateProvince,
    a.City,
    COUNT(DISTINCT soh.SalesOrderID) AS OrdersShipped,
    SUM(soh.TotalDue) AS RegionalRevenue
FROM dbo.vw_SalesOrderHeader soh
INNER JOIN dbo.vw_Address a ON soh.ShipToAddressID = a.AddressID
GROUP BY 
    a.CountryRegion, 
    a.StateProvince, 
    a.City
ORDER BY RegionalRevenue DESC;
GO
