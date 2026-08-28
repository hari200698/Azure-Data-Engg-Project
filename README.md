# End-to-End Azure Data Engineering Lakehouse & Analytics Platform

[![Azure Data Factory](https://img.shields.io/badge/Azure-Data%20Factory-0078D4?logo=microsoftazure&logoColor=white)](https://azure.microsoft.com/services/data-factory/)
[![Azure Databricks](https://img.shields.io/badge/Azure-Databricks-FF3621?logo=databricks&logoColor=white)](https://azure.microsoft.com/services/databricks/)
[![Delta Lake](https://img.shields.io/badge/Storage-Delta%20Lake-0052CC?logo=delta&logoColor=white)](https://delta.io/)
[![Azure Synapse](https://img.shields.io/badge/Azure-Synapse%20Analytics-008AD7?logo=microsoftazure&logoColor=white)](https://azure.microsoft.com/services/synapse-analytics/)
[![Power BI](https://img.shields.io/badge/Power%20BI-Data%20Visualization-F2C811?logo=powerbi&logoColor=black)](https://powerbi.microsoft.com/)

A modern, enterprise-grade **End-to-End Data Engineering Lakehouse Solution** designed to ingest, process, transform, and analyze sales transaction data from an on-premises database to cloud data storage and interactive business intelligence dashboards.

---

## 🏗️ Architecture Overview

The solution leverages a modern **Medallion Architecture (Bronze $\rightarrow$ Silver $\rightarrow$ Gold)** deployed on Microsoft Azure:

```mermaid
flowchart LR
    subgraph OnPremises["On-Premises Source"]
        SQL[("SQL Server (SSMS)\nAdventureWorksLT")]
    end

    subgraph Orchestration["Ingestion & Orchestration"]
        SHIR["Self-Hosted Integration Runtime"]
        ADF["Azure Data Factory\n(Pipelines & Schedule Triggers)"]
    end

    subgraph DataLake["Azure Data Lake Storage Gen2"]
        Bronze[("Bronze Layer\n(Raw Parquet)")]
        Silver[("Silver Layer\n(Cleaned Delta Lake)")]
        Gold[("Gold Layer\n(Curated Delta Lake)")]
    end

    subgraph Transformation["Distributed Compute"]
        ADB["Azure Databricks\n(PySpark Engine)"]
    end

    subgraph ServingLayer["Serving Layer"]
        Synapse[("Azure Synapse Analytics\n(Serverless SQL Views)")]
    end

    subgraph BI["Analytics & BI"]
        PBI["Microsoft Power BI\n(DirectQuery Dashboards)"]
    end

    SQL --> SHIR --> ADF --> Bronze
    Bronze --> ADB --> Silver
    Silver --> ADB --> Gold
    Gold --> Synapse --> PBI
```

### High-Level Architecture Diagram
![System Architecture](./docs/images/01_system_architecture.png)

---

## 🚀 Key Features

- **Automated Data Ingestion**: Seamless ingestion from on-premises SQL Server to Azure Data Lake Storage (ADLS) Gen2 using Azure Data Factory with Self-Hosted Integration Runtime (SHIR).
- **Medallion Lakehouse Architecture**:
  - **Bronze Layer (Raw)**: Ingested source data in high-performance **Parquet** format.
  - **Silver Layer (Cleaned & Enriched)**: Data type standardization, UTC timestamp alignment, and conversion to **Delta Lake** tables.
  - **Gold Layer (Curated & Aggregated)**: Schema standardization (`Snake_Case`), dimension/fact modeling, and analytical optimization.
- **Dynamic Serving Layer**: Automated creation of serverless SQL views in Azure Synapse Analytics querying Delta tables via `OPENROWSET`.
- **Interactive BI & Visual Analytics**: Enterprise-grade Power BI dashboards connecting to Synapse views via DirectQuery for near real-time operational insights.
- **Enterprise Security & Governance**: Role-Based Access Control (RBAC), Microsoft Entra ID integration, and secrets stored in Azure Key Vault.
- **Automated Orchestration**: Scheduled triggers in ADF running daily incremental and batch pipeline workflows.

---

## 📁 Repository Structure

```plaintext
azure-data-engineering-project/
│
├── README.md                           # Main project documentation
├── .gitignore                          # Git ignore rules for Azure, Python & Power BI
│
├── dataset/                            # Sample database backup
│   └── AdventureWorksLT2017.bak        # Microsoft AdventureWorksLT sample database
│
├── notebooks/                          # Parameterized Databricks PySpark notebooks
│   ├── 01_storage_mount.ipynb          # Mount ADLS Gen2 containers to DBFS
│   ├── 02_bronze_to_silver.ipynb       # Data cleansing, UTC dates & Delta Lake conversion
│   └── 03_silver_to_gold.ipynb         # Schema normalization (Snake_Case) & Gold Delta tables
│
├── sql/                                # Synapse Analytics Serverless SQL scripts
│   ├── 01_create_serverless_views.sql  # Stored procedure to dynamically build SQL views
│   └── 02_analytical_queries.sql       # Business intelligence & ad-hoc analytical queries
│
├── powerbi/                            # Power BI report definitions and templates
│   ├── Data_Modelling.pbix             # Data relationship and semantic model
│   ├── Sales_Analytics_Report.pbit     # Power BI report template
│   ├── Sales_Analytics_Report.pbix     # Complete Power BI interactive dashboard
│   └── reports/                        # Dashboard visual previews
│       ├── sales_overview_dashboard.png
│       └── customer_analytics_view.png
│
└── docs/                               # Detailed technical guides and screenshots
    ├── END_TO_END_IMPLEMENTATION_GUIDE.md
    └── images/                         # Architecture diagrams and pipeline execution artifacts
        ├── 01_system_architecture.png
        ├── 02_source_database_tables.png
        ├── 03_adf_copy_data_pipeline.png
        ├── 04_adls_mount_setup.png
        ├── 05_adls_containers_mounted.png
        ├── 06_databricks_bronze_silver_etl.png
        ├── 07_databricks_silver_gold_etl.png
        ├── 08_adf_master_pipeline.png
        ├── 09_synapse_stored_procedure_views.png
        ├── 10_powerbi_dashboard_overview.png
        ├── 11_powerbi_star_schema_model.png
        ├── 12_adf_daily_schedule_trigger.png
        ├── 13_pipeline_execution_history.png
        └── 14_pipeline_trigger_success.png
```

---

## 🛠️ Step-by-Step Implementation

### 1. Source Database & Ingestion Setup
1. Restore the `AdventureWorksLT2017` database in Microsoft SQL Server Management Studio (SSMS).
   ![Source Database Tables](./docs/images/02_source_database_tables.png)
2. Provision a **Self-Hosted Integration Runtime (SHIR)** to securely connect your local SQL Server instance to Azure.
3. Configure Azure Data Factory to dynamically iterate over database tables and export them to the **Bronze** container in ADLS Gen2 in **Parquet format**.
   ![ADF Copy Data Pipeline](./docs/images/03_adf_copy_data_pipeline.png)

---

### 2. Azure Databricks Medallion Pipeline
1. **Mount Storage**: Mount `bronze`, `silver`, and `gold` ADLS containers to Databricks DBFS (`notebooks/01_storage_mount.ipynb`).
   ![ADLS Mount Setup](./docs/images/04_adls_mount_setup.png)
   ![ADLS Containers Mounted](./docs/images/05_adls_containers_mounted.png)

2. **Bronze to Silver (`notebooks/02_bronze_to_silver.ipynb`)**:
   - Clean data types and cast timestamps to UTC ISO format (`yyyy-MM-dd`).
   - Store cleaned data as **Delta Lake** tables in the Silver container.
   ![Databricks Bronze to Silver ETL](./docs/images/06_databricks_bronze_silver_etl.png)

3. **Silver to Gold (`notebooks/03_silver_to_gold.ipynb`)**:
   - Normalize column names to standard `Snake_Case`.
   - Write curated analytical Delta Lake tables to the Gold container.
   ![Databricks Silver to Gold ETL](./docs/images/07_databricks_silver_gold_etl.png)

4. **Master ADF Pipeline Orchestration**:
   - Chain ingestion and Databricks notebook activities in Azure Data Factory.
   ![ADF Master Pipeline](./docs/images/08_adf_master_pipeline.png)

---

### 3. Serverless SQL Serving Layer (Azure Synapse)
1. Deploy the stored procedure `dbo.CreateServerlessView_gold` in Azure Synapse Analytics / Serverless SQL Pool ([`sql/01_create_serverless_views.sql`](./sql/01_create_serverless_views.sql)).
2. Dynamically create relational SQL views directly over Gold Delta Lake files.
   ![Synapse Stored Procedure Views](./docs/images/09_synapse_stored_procedure_views.png)

---

### 4. Power BI Dashboard & Visualizations
1. Connect Power BI to Azure Synapse SQL Serverless views using DirectQuery.
2. Establish a Star Schema dimensional model.
   ![Power BI Star Schema Model](./docs/images/11_powerbi_star_schema_model.png)
3. Analyze key sales metrics, regional distribution, top product categories, and customer lifetime value.
   ![Power BI Dashboard Overview](./docs/images/10_powerbi_dashboard_overview.png)

---

### 5. Automated Pipeline Scheduling
- Schedule the ADF master pipeline with a daily recurrence trigger for continuous ETL processing.
  ![ADF Daily Schedule Trigger](./docs/images/12_adf_daily_schedule_trigger.png)
  ![Pipeline Trigger Success](./docs/images/14_pipeline_trigger_success.png)

---

## 🔒 Security & Best Practices

- **Azure Key Vault**: All credentials, tokens, and database passwords are encrypted and managed in Key Vault.
- **Entra ID & RBAC**: Resource access is governed via Microsoft Entra ID security groups and least-privilege role assignments.
- **Delta Lake Optimization**: Delta Lake tables support ACID transactions, time travel, and fast partition pruning.

---

## 📄 License
This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
