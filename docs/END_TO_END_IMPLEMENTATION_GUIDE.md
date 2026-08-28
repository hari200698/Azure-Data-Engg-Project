# End-to-End Azure Data Engineering Solution Guide

This document provides a comprehensive technical walkthrough for deploying and operating the **Sales Data Analytics Platform** on Microsoft Azure.

---

## 1. System Architecture

The architecture implements a modern **Medallion Lakehouse Architecture** on Microsoft Azure:

```mermaid
flowchart LR
    subgraph OnPremises["On-Premises / Source Layer"]
        SQL[("SQL Server (SSMS)\nAdventureWorksLT")]
    end

    subgraph Ingestion["Ingestion & Orchestration"]
        SHIR["Self-Hosted Integration Runtime"]
        ADF["Azure Data Factory\n(Pipelines & Triggers)"]
    end

    subgraph Lakehouse["Azure Data Lake Storage Gen2"]
        Bronze[("Bronze Layer\n(Raw Parquet)")]
        Silver[("Silver Layer\n(Cleaned Delta)")]
        Gold[("Gold Layer\n(Standardized Delta)")]
    end

    subgraph Processing["Compute & Transformation"]
        ADB["Azure Databricks\n(PySpark Engine)"]
    end

    subgraph Serving["Serving & Analytics"]
        Synapse[("Azure Synapse / Serverless SQL\n(Relational Views)")]
    end

    subgraph Presentation["Business Intelligence"]
        PBI["Microsoft Power BI\n(DirectQuery Dashboards)"]
    end

    SQL --> SHIR --> ADF --> Bronze
    Bronze --> ADB --> Silver
    Silver --> ADB --> Gold
    Gold --> Synapse --> PBI
```

---

## 2. Infrastructure Setup & Prerequisites

### Azure Services Required:
- **Resource Group**: `rg-sales-analytics-prod`
- **Azure Data Lake Storage Gen2**: Hierarchical Namespace enabled with 3 containers: `bronze`, `silver`, `gold`
- **Azure Data Factory (V2)**: Integrated with Self-Hosted Integration Runtime (SHIR)
- **Azure Key Vault**: Secure credential and secret management
- **Azure Databricks**: Single-node or standard cluster (Runtime 13.3 LTS or higher)
- **Azure Synapse Analytics (Serverless SQL Pool)** or Azure SQL Server
- **Microsoft Entra ID (formerly Azure AD)**: Security groups and Service Principal authorization

---

## 3. Step-by-Step Implementation Workflow

### Phase 1: On-Premises Database Ingestion (Bronze Layer)
1. **Database Restore**: Restore `AdventureWorksLT2017.bak` into Microsoft SQL Server Management Studio (SSMS).
2. **Integration Runtime Setup**: Install and configure the Self-Hosted Integration Runtime (SHIR) on the local host to bridge on-premises data securely with Azure Data Factory.
3. **Key Vault Configuration**: Store database connection strings and passwords as secrets in Azure Key Vault.
4. **ADF Ingestion Pipeline**:
   - Query system catalog to dynamically discover all user tables in `SalesLT` schema.
   - For each table, execute a **Copy Data activity** writing raw snapshots in **Parquet format** to `abfss://bronze@<storage-account>.dfs.core.windows.net/SalesLT/<TableName>/`.

### Phase 2: Databricks Transformation (Silver & Gold Layers)
1. **Storage Mounting (`notebooks/01_storage_mount.ipynb`)**:
   - Mount `bronze`, `silver`, and `gold` ADLS Gen2 containers to Databricks DBFS (`/mnt/bronze`, `/mnt/silver`, `/mnt/gold`).
2. **Bronze to Silver (`notebooks/02_bronze_to_silver.ipynb`)**:
   - Ingest raw Parquet data.
   - Cast timestamps to UTC and format date columns as ISO-8601 (`yyyy-MM-dd`).
   - Persist as **Delta Lake** tables in `/mnt/silver/SalesLT/`.
3. **Silver to Gold (`notebooks/03_silver_to_gold.ipynb`)**:
   - Standardize column naming conventions to `Snake_Case`.
   - Perform analytical enrichments and save curated Delta tables in `/mnt/gold/SalesLT/`.

### Phase 3: Synapse SQL Serving Layer
1. **Serverless SQL Database Creation**: Create a serverless database (`SalesAnalyticsDB`).
2. **Stored Procedure (`sql/01_create_serverless_views.sql`)**:
   - Deploy `dbo.CreateServerlessView_gold` stored procedure.
   - Execute the procedure dynamically for each Gold table to create `OPENROWSET(DELTA)` SQL views.

### Phase 4: Business Intelligence & Power BI Reporting
1. **Data Model**: Import or DirectQuery tables from Azure Synapse SQL Serverless views.
2. **Star Schema Configuration**: Establish dimensional relationships between Fact (`SalesOrderHeader`, `SalesOrderDetail`) and Dimensions (`Customer`, `Product`, `ProductCategory`, `Address`).
3. **Interactive Reporting**:
   - Key Performance Indicators (Total Revenue, Gross Profit, Order Count, Unit Volumes).
   - Monthly and quarterly trend analysis.
   - Geographic sales distribution maps.
   - Customer segmentation and top product category breakdowns.

### Phase 5: Pipeline Automation & Scheduled Triggers
- Configure a **Schedule Trigger** in Azure Data Factory to automate the end-to-end workflow (Ingestion $\rightarrow$ Databricks Notebooks $\rightarrow$ Synapse Stored Procedures) on a daily recurrence.

---

## 4. Security & Governance

- **Least Privilege Access**: Azure RBAC roles assigned to managed identities and security groups in Microsoft Entra ID.
- **Data Protection**: Encryption in transit (TLS 1.3) and at rest (Microsoft-managed or customer-managed keys in Azure Key Vault).
- **Network Isolation**: Private endpoints and SHIR for secure, egress-free on-premises communication.
