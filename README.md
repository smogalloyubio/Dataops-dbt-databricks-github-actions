# Databricks DataOps Pipeline with dbt and GitHub Actions

An end-to-end Data Engineering and Analytics Engineering project that uses **Python, Databricks, dbt, and GitHub Actions** to prepare, transform, test, and deploy sales data into production.

The project demonstrates how raw CSV data can be loaded into a Databricks Lakehouse, transformed using dbt's Bronze, Silver, and Gold architecture, and managed through an automated CI/CD workflow.

## Project Overview

This project implements a data transformation pipeline for a retail sales dataset.

Raw customer, order, product, location, and date data are stored as CSV files in the `landing_zone/` directory. Python notebooks support data preparation and loading into Databricks using the Databricks SQL Connector.

Once the source tables are available in Databricks, dbt transforms the data into structured analytical models. GitHub Actions automates validation in the development environment and deployment to the production environment.

### Key Objectives

- Load raw CSV datasets into Databricks.
- Organize data using the Medallion Architecture.
- Transform raw data with dbt and SQL.
- Build reusable and modular data models.
- Apply data quality tests to validate records.
- Automate development validation and production deployment with GitHub Actions.
- Separate development and production Databricks environments.

## Architecture

```mermaid
flowchart TD
    A["Raw CSV Files"] --> B["Python Data Preparation"]
    B --> C["Databricks SQL Connector"]
    C --> D["Databricks Source Schema"]
    D --> E["dbt Bronze Layer"]
    E --> F["dbt Silver Layer"]
    F --> G["dbt Gold Layer"]
    G --> H["Analytics and Reporting"]

    I["GitHub Repository"] --> J["GitHub Actions"]
    J --> K["Development Validation"]
    J --> L["Production Deployment"]
    K --> E
    L --> E
```

### Data Flow

1. **Raw data:** CSV files containing customer, order, product, location, and date records are stored in the landing zone.
2. **Data preparation:** Python notebooks prepare and organize the datasets.
3. **Data ingestion:** The Databricks SQL Connector connects to the Databricks SQL Warehouse and loads the source data into Databricks.
4. **Bronze:** dbt reads the raw source tables and creates structured Bronze models.
5. **Silver:** dbt joins and enriches the data, calculates revenue measures, and derives useful date attributes.
6. **Gold:** dbt generates aggregated analytical tables for customer spending, sales trends, monthly revenue, and product performance.
7. **CI/CD:** GitHub Actions validates dbt models in development and runs the production build when changes are pushed to the main branch.

## Technology Stack

| Technology | Purpose |
|---|---|
| Python 3.12 | Data preparation and ingestion |
| Pandas | CSV data processing |
| Databricks Lakehouse | Data storage and processing |
| Databricks SQL Connector | Python-to-Databricks connectivity |
| dbt Core | SQL-based data transformation |
| dbt-databricks | Databricks adapter for dbt |
| SQL | Data modelling and transformation |
| Git and GitHub | Source control and version management |
| GitHub Actions | CI/CD automation |
| uv | Python dependency and environment management |

![dbt dag](https://github.com/smogalloyubio/Dataops-dbt-databricks-github-actions/blob/main/projectfile/Screenshot%202026-12-04%20at%2004.27.05.png)

## Repository Structure

```text
Dataops-dbt-databricks-github-actions/
│
├── .github/
│   └── workflows/
│       └── dbt-pipeline.yml
│
├── landing_zone/
│   ├── raw_customers.csv
│   ├── raw_dates.csv
│   ├── raw_locations.csv
│   ├── raw_orders.csv
│   └── raw_products.csv
│
├── src/
│   └── dataops_dbt_databricks_github_actions/
│
├── ubioworo/
│   ├── analyses/
│   ├── macros/
│   │   └── generate_schema_name.sql
│   │
│   ├── models/
│   │   ├── source/
│   │   │   └── sources.yml
│   │   │
│   │   ├── bronze/
│   │   │   ├── bronze_dim_customers.sql
│   │   │   ├── bronze_dim_date.sql
│   │   │   ├── bronze_dim_locations.sql
│   │   │   ├── bronze_dim_orders.sql
│   │   │   ├── bronze_dim_products.sql
│   │   │   └── properties.yml
│   │   │
│   │   ├── silver/
│   │   │   ├── silver_dim_orders_customers.sql
│   │   │   └── properties.yml
│   │   │
│   │   └── gold/
│   │       ├── gold_customer_spend_summary.sql
│   │       ├── gold_day_of_week_sales.sql
│   │       ├── gold_monthly_revenue_performance.sql
│   │       └── gold_product_category_performance.sql
│   │
│   ├── tests/
│   │   └── generic/
│   │       ├── product_equals.sql
│   │       ├── test_between_values.sql
│   │       ├── test_non_negative.sql
│   │       └── test_positive_value.sql
│   │
│   ├── seeds/
│   ├── snapshots/
│   ├── dbt_project.yml
│   └── packages.yml
│
├── cleandata.ipynb
├── load_date.ipynb
├── clean_orders.csv
├── pyproject.toml
├── uv.lock
├── .python-version
└── README.md
```

## Data Ingestion

The project uses Python notebooks and the Databricks SQL Connector to prepare and load the raw datasets into Databricks.

### Source Datasets

| Dataset | Description |
|---|---|
| `raw_customers.csv` | Customer details, email addresses, and customer tiers |
| `raw_orders.csv` | Order transactions, quantities, prices, and discounts |
| `raw_products.csv` | Product names, categories, and prices |
| `raw_locations.csv` | City, region, and country information |
| `raw_dates.csv` | Calendar dates and date attributes |

### Ingestion Process

The ingestion notebooks use:

- Pandas for reading and processing CSV files.
- Python for preparing the data and defining table structures.
- Databricks SQL Connector for connecting to Databricks.
- Environment variables for Databricks connection credentials.

The raw datasets are loaded into the Databricks catalog and `source` schema. The dbt source configuration references these tables.

**Important:** Run the data preparation and ingestion process before running the dbt transformations for the first time. The GitHub Actions workflow currently automates dbt validation and deployment, not the execution of the ingestion notebooks.

## Medallion Architecture and dbt Transformations

The project follows the Medallion Architecture to progressively transform raw data into analytical datasets.

### 1. Bronze Layer

The Bronze layer contains the initial structured models created from the raw Databricks source tables.

Models:

- `bronze_dim_customers`
- `bronze_dim_date`
- `bronze_dim_locations`
- `bronze_dim_orders`
- `bronze_dim_products`

Transformations include:

- Standardizing customer names.
- Splitting customer names into first and last names.
- Converting email addresses to lowercase.
- Standardizing customer tiers and location attributes.
- Preparing source records for downstream transformations.

The Bronze models are materialized as tables.

### 2. Silver Layer

The Silver layer combines and enriches data from the Bronze models.

Model:

`silver_dim_orders_customers`

Key transformations include:

- Joining orders with customer information.
- Joining order records with product information.
- Enriching transaction records with customer and product attributes.
- Extracting month, day name, and year from order dates.
- Working with gross amounts, discounts, and net amounts.
- Calculating total revenue using quantity and unit price.

This layer produces a more consistent and analysis-ready dataset.

### 3. Gold Layer

The Gold layer contains business-focused analytical models built from the Silver layer.

| Model | Business Purpose |
|---|---|
| `gold_customer_spend_summary` | Customer spending and discount analysis |
| `gold_day_of_week_sales` | Sales performance by day of the week |
| `gold_monthly_revenue_performance` | Monthly gross revenue, net revenue, and discount analysis |
| `gold_product_category_performance` | Product and category sales performance |

These models are designed to support downstream reporting, dashboards, and business analysis.

All three model layers are configured for table materialization.

## Data Quality and Testing

Data quality is an important part of the transformation process.

The project uses dbt tests to validate data integrity and prevent invalid records from silently progressing through the pipeline.

### Built-in dbt Tests

The project uses:

- `not_null` – checks that required fields do not contain NULL values.
- `unique` – checks uniqueness of key fields.
- `accepted_values` – ensures columns contain expected values.
- `relationships` – validates relationships between related models.

### Custom Generic Tests

Custom tests are implemented in `ubioworo/tests/generic/`.

| Test | Purpose |
|---|---|
| `positive_value` | Checks that numerical values are greater than zero |
| `non_negative` | Checks that values are not negative |
| `between_values` | Checks whether values fall within defined minimum and maximum limits |
| `product_equals` | Checks whether a calculated value matches the expected product of two factors within a tolerance |

These tests are applied to relevant columns across the Bronze and Silver models.

The GitHub Actions workflow uses `dbt build`, which executes model builds and associated tests.

## GitHub Actions CI/CD Pipeline

The project uses GitHub Actions to automate dbt validation and production deployment.

Workflow file:

`.github/workflows/dbt-pipeline.yml`

### Workflow Triggers

The pipeline supports three execution events:

| Event | Action |
|---|---|
| Pull request targeting `main` | Runs development validation |
| Push to `main` | Runs production deployment |
| Manual `workflow_dispatch` | Runs production deployment |

### CI – Development Validation

When a pull request is created against the `main` branch, GitHub Actions:

1. Checks out the repository.
2. Sets up Python 3.12.
3. Installs the dbt Databricks adapter.
4. Installs dbt packages using `dbt deps`.
5. Creates a temporary `profiles.yml` using development credentials.
6. Validates the Databricks connection using `dbt debug`.
7. Executes `dbt build --target dev`.

This validates the dbt project and builds the development models with their associated tests.

### CD – Production Deployment

When changes are pushed to `main`, or the workflow is manually triggered, GitHub Actions:

1. Checks out the repository.
2. Sets up Python 3.12.
3. Installs the dbt Databricks adapter.
4. Installs project dependencies.
5. Creates a production `profiles.yml` using production credentials.
6. Validates the production connection using `dbt debug`.
7. Executes `dbt build --target prod`.

The production job runs under the GitHub Actions `prod` environment.

### CI/CD Workflow Diagram
![gitaction workflow](https://github.com/smogalloyubio/Dataops-dbt-databricks-github-actions/blob/main/projectfile/Screenshot%202026-11-28%20at%2011.16.03.png)

```mermaid
flowchart TD
    A["Developer Pushes Changes"] --> B["GitHub Repository"]
    B --> C{"GitHub Event"}
    C -->|"Pull Request to main"| D["CI: Development"]
    C -->|"Push to main"| E["CD: Production"]
    C -->|"Manual Trigger"| E

    D --> F["Install Python and dbt"]
    F --> G["Configure Development Profile"]
    G --> H["dbt debug"]
    H --> I["dbt build --target dev"]

    E --> J["Install Python and dbt"]
    J --> K["Configure Production Profile"]
    K --> L["dbt debug"]
    L --> M["dbt build --target prod"]
    M --> N["Production Databricks Models"]
```

## Development and Production Environments

The workflow separates development and production Databricks environments.

| Configuration | Development | Production |
|---|---|---|
| dbt target | `dev` | `prod` |
| Catalog | `dbt_com_dev` | `dbt_com_prod` |
| Schema | `source` | `source` |
| Databricks credentials | Development secrets | Production secrets |
| Threads | 2 | 4 |

The dbt project uses `ubioworo` as its profile name.

The workflow creates the `profiles.yml` file dynamically during execution, avoiding the need to commit Databricks credentials to the repository.

## Environment Variables and GitHub Secrets

Configure the following secrets in your GitHub repository.

Navigate to:

**Settings → Secrets and variables → Actions → New repository secret**
![gitaction workflo](https://github.com/smogalloyubio/Dataops-dbt-databricks-github-actions/blob/main/projectfile/Screenshot%202026-11-28%20at%2011.16.22.png)

### Development Secrets

| Secret | Description |
|---|---|
| `DATABRICKS_DEV_HOST` | Development Databricks workspace hostname |
| `DATABRICKS_DEV_HTTP_PATH` | Development SQL Warehouse HTTP path |
| `DATABRICKS_DEV_TOKEN` | Development Databricks access token |

### Production Secrets

| Secret | Description |
|---|---|
| `DATABRICKS_PROD_HOSTS` | Production Databricks workspace hostname |
| `DATABRICKS_PROD_HTTP_PATHS` | Production SQL Warehouse HTTP path |
| `DATABRICKS_PROD_TOKEN` | Production Databricks access token |

The production secret names above intentionally match the current workflow YAML.

**Security:** Never commit Databricks access tokens, passwords, or other credentials to GitHub. Use GitHub Secrets and environment protection rules for sensitive production deployments.

## Local Development Setup

### Prerequisites

Before running the project locally, install:

- Python 3.12
- Git
- uv
- Access to a Databricks workspace
- A Databricks SQL Warehouse
- A Databricks access token

### 1. Clone the Repository

```bash
git clone https://github.com/smogalloyubio/Dataops-dbt-databricks-github-actions.git

cd Dataops-dbt-databricks-github-actions
```

### 2. Create a Python Environment

Using uv:

```bash
uv python install 3.12

uv sync
```

Activate the environment:

```bash
source .venv/bin/activate
```

### 3. Configure Databricks Credentials

Create a `.env` file in the project root for the Python ingestion notebook.

```env
DATABRICKS_HOST=your-databricks-workspace-host
DATABRICKS_HTTP_PATH=your-sql-warehouse-http-path
DATABRICKS_TOKEN=your-databricks-access-token

DATABRICKS_CATALOG=dbt_com_dev
DATABRICKS_SCHEMA=source
```

Use your actual Databricks workspace hostname, SQL Warehouse HTTP path, and access token.

Do not commit the `.env` file.

### 4. Prepare and Load the Data

Run the notebooks in the appropriate order:

1. `cleandata.ipynb` – prepares the sample datasets.
2. `load_date.ipynb` – contains the Databricks connection and data-loading operations.

Confirm that the five raw source tables exist in the Databricks `source` schema before continuing.

### 5. Install dbt Dependencies

Move into the dbt project directory:

```bash
cd ubioworo
```

Install the dbt packages:

```bash
dbt deps
```

### 6. Configure dbt Profile

Create a local `profiles.yml` file inside the `ubioworo/` directory.

```yaml
ubioworo:
  target: dev

  outputs:
    dev:
      type: databricks
      catalog: dbt_com_dev
      schema: source
      host: "{{ env_var('DATABRICKS_DEV_HOST') }}"
      http_path: "{{ env_var('DATABRICKS_DEV_HTTP_PATH') }}"
      token: "{{ env_var('DATABRICKS_DEV_TOKEN') }}"
      threads: 2
```

Set the corresponding environment variables in your shell before running dbt, or configure them through your local environment.

### 7. Validate the Connection

```bash
dbt debug --target dev --profiles-dir .
```

### 8. Build the dbt Models

```bash
dbt build --target dev --profiles-dir .
```

### 9. Run Data Quality Tests Separately

```bash
dbt test --target dev --profiles-dir .
```

### 10. Generate dbt Documentation

```bash
dbt docs generate --target dev --profiles-dir .
```

Serve the documentation locally:

```bash
dbt docs serve --profiles-dir .
```
![gitaction workflow](https://github.com/smogalloyubio/Dataops-dbt-databricks-github-actions/blob/main/projectfile/Screenshot%202026-11-28%20at%2011.16.03.png)
## Useful dbt Commands

| Command | Description |
|---|---|
| `dbt debug` | Checks the dbt and Databricks connection |
| `dbt deps` | Installs dbt package dependencies |
| `dbt parse` | Parses the dbt project |
| `dbt compile` | Compiles dbt SQL models |
| `dbt run` | Builds dbt models |
| `dbt test` | Executes data quality tests |
| `dbt build` | Builds models and runs associated tests |
| `dbt docs generate` | Generates dbt documentation |
| `dbt clean` | Removes generated project artifacts |

## Engineering Concepts Demonstrated

This project demonstrates practical experience with:

- Data ingestion using Python and Databricks SQL Connector.
- Databricks Lakehouse architecture.
- dbt SQL transformation and modular data modelling.
- Bronze, Silver, and Gold Medallion Architecture.
- Data quality validation and custom dbt tests.
- Development and production environment separation.
- Git-based version control.
- GitHub Actions CI/CD automation.
- Environment-based credential management.
- Automated data model builds and production deployment.


---

**Project:** [Dataops-dbt-databricks-github-actions](https://github.com/smogalloyubio/Dataops-dbt-databricks-github-actions)

*Building reliable data pipelines through Python, Databricks, dbt, and automated CI/CD.*
