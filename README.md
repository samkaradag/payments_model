# Payments Data Warehouse - dbt Project

A comprehensive dbt project for building a modern data warehouse for payment processing systems. This project implements a multi-layer architecture for clean data transformation and business intelligence.

## 📋 Project Overview

This dbt project transforms raw payment transaction data from PostgreSQL into a well-organized, analytics-ready data warehouse in BigQuery. The project follows industry best practices with a layered architecture:

- **Raw Data**: Ingested from PostgreSQL via Airbyte
- **Staging Layer**: Data cleaning and standardization
- **Intermediate Layer**: Business logic and enrichment
- **Analytics Layer**: Star schema dimensional model
- **Mart Layer**: Business-specific data products

## 🏗️ Project Architecture

### Layer 1: Staging Models (`stg_*`)
Clean and standardize raw data from the source systems.

| Model | Purpose |
|-------|---------|
| `stg_customers` | Cleaned customer data with demographics |
| `stg_transactions` | Transaction data with proper type casting |
| `stg_payment_methods` | Standardized payment method information |
| `stg_transaction_legs` | Transaction leg details (debit/credit) |
| `stg_refunds` | Refund transaction data |
| `stg_disputes` | Dispute/chargeback data |
| `stg_fees` | Transaction fee data |
| `stg_payouts` | Payout/settlement data |
| `stg_mandates` | Payment mandate data |

**Materialization**: Views (lightweight, no storage)
**Refresh**: Real-time (views always show latest data)

### Layer 2: Intermediate Models (`int_*`)
Apply business logic and create enriched datasets.

| Model | Purpose |
|-------|---------|
| `int_customer_metrics` | Customer-level aggregations (LTV, transaction count) |
| `int_transaction_summary` | Transactions enriched with customer and payment method details |
| `int_refund_analysis` | Refund patterns and analysis |
| `int_dispute_analysis` | Dispute metrics and patterns |
| `int_payout_summary` | Payout enrichment and status tracking |

**Materialization**: Tables (persistent storage for performance)
**Refresh**: Daily or on-demand

### Layer 3: Analytics Layer - Fact Tables (`fct_*`)
Core fact tables for analytical queries.

| Model | Purpose | Grain |
|-------|---------|-------|
| `fct_transactions` | Transaction fact table with all dimensions | One row per transaction |
| `fct_daily_metrics` | Daily aggregated metrics for KPIs | One row per day |

**Materialization**: Tables
**Refresh**: Daily

### Layer 3: Analytics Layer - Dimensions (`dim_*`)
Reference dimensions for analytical queries.

| Model | Purpose |
|-------|---------|
| `dim_customers` | Customer dimension with all attributes |
| `dim_payment_methods` | Payment method reference |
| `dim_dates` | Complete date dimension (3 years past, 1 year future) |
| `dim_currency` | Currency reference data |
| `dim_transaction_status` | Transaction status reference |

**Materialization**: Tables
**Refresh**: Daily

### Layer 4: Mart Layer
Business-specific data products for different teams.

| Model | Audience | Purpose |
|-------|----------|---------|
| `mart_finance_kpis` | Finance Team | Daily revenue, transaction volume, refund rates |
| `mart_customer_analytics` | Marketing/Product | Customer LTV, churn, segmentation |
| `mart_risk_management` | Compliance/Risk | Dispute rates, high-risk customers |
| `mart_operational_metrics` | Operations | Payout success rates, processing times |

**Materialization**: Tables
**Refresh**: Daily

## 📊 Data Model

### Star Schema Design

```
                    dim_customers
                          |
                          |
    dim_payment_methods -- fct_transactions -- dim_dates
                          |
                          |
                    dim_transaction_status
                          |
                    dim_currency
```

### Key Metrics

#### Finance KPIs
- Transaction success rate
- Daily transaction volume
- Fee percentage of revenue
- Refund rate and amount
- Dispute rate and amount

#### Customer Analytics
- Lifetime value (LTV)
- Total transactions
- Customer status (active/inactive/churned/at_risk)
- Customer segmentation (high/medium/low)
- Customer age and tenure

#### Risk Management
- Dispute count and rate
- Refund count and rate
- Calculated risk level
- KYC status tracking

#### Operational Metrics
- Payout success rate
- Average processing time
- Failed payout tracking
- Daily operational KPIs

## 🚀 Getting Started

### Prerequisites
- dbt 1.0+
- BigQuery project with service account
- PostgreSQL source database (via Airbyte)

### Installation

1. **Clone the repository**
```bash
git clone https://github.com/samkaradag/payments_model.git
cd payments_model
```

2. **Install dbt dependencies**
```bash
dbt deps
```

3. **Configure profiles.yml**
The BigQuery connection is pre-configured with:
- Project: `prd-dagen`
- Dataset: `payments_v1`
- Service account keyfile: `keyfile.json`

4. **Test the connection**
```bash
dbt debug
```

### Running Models

**Compile all models**
```bash
dbt compile
```

**Run all models**
```bash
dbt run
```

**Run specific model**
```bash
dbt run -s stg_customers
```

**Run models by tag**
```bash
dbt run -s tag:staging
dbt run -s tag:intermediate
dbt run -s tag:analytics
dbt run -s tag:marts
```

**Run with specific selector**
```bash
dbt run -s fct_transactions+  # fct_transactions and all downstream
dbt run -s +fct_transactions  # fct_transactions and all upstream
```

### Testing

**Run all tests**
```bash
dbt test
```

**Run tests for specific model**
```bash
dbt test -s stg_customers
```

**Run specific test type**
```bash
dbt test -s tag:not_null
dbt test -s tag:unique
```

## 📈 Model Dependencies

```
Raw Source Tables (PostgreSQL)
    ↓
Staging Models (stg_*)
    ↓
Intermediate Models (int_*)
    ↓
Analytics Models (fct_*, dim_*)
    ↓
Mart Models (mart_*)
```

### Dependency Graph

```
customers → stg_customers → dim_customers → mart_customer_analytics
                         ↘ int_customer_metrics ↗

transactions → stg_transactions → int_transaction_summary → fct_transactions → fct_daily_metrics
                              ↘ int_refund_analysis ↗
                              ↘ int_dispute_analysis ↗

payment_methods → stg_payment_methods → dim_payment_methods

fees → stg_fees → int_transaction_summary

refunds → stg_refunds → int_refund_analysis → mart_finance_kpis
                                           → mart_risk_management

disputes → stg_disputes → int_dispute_analysis → mart_finance_kpis
                                              → mart_risk_management

payouts → stg_payouts → int_payout_summary → mart_operational_metrics

mandates → stg_mandates
```

## 🧪 Data Quality Tests

The project includes comprehensive data quality tests:

### Uniqueness Tests
- `customer_id` in `stg_customers`
- `transaction_id` in `stg_transactions`
- `payment_method_id` in `stg_payment_methods`
- All ID fields in staging models

### Not Null Tests
- Critical identifiers (customer_id, transaction_id, etc.)
- Required business fields (amount, status, created_at)
- Key foreign keys

### Custom Tests
- Transaction status validation
- Amount validation (non-negative)
- Date logic validation
- Referential integrity checks

### Running Tests
```bash
# Run all tests
dbt test

# Run tests with detailed output
dbt test --fail-fast

# Generate test report
dbt test --store-failures
```

## 📚 Documentation

### Generated Documentation
```bash
# Generate dbt documentation
dbt docs generate

# View documentation
dbt docs serve
```

The documentation includes:
- Model descriptions and purposes
- Column definitions and data types
- Test coverage and validation rules
- Lineage and dependency graphs
- Source table metadata

### Model Documentation
Each model includes:
- **Description**: Purpose and business logic
- **Column Comments**: Field definitions
- **Tests**: Data quality checks
- **Tags**: For organization and selection

## 🔄 Refresh Strategy

| Layer | Materialization | Refresh Frequency |
|-------|-----------------|-------------------|
| Staging | View | Real-time |
| Intermediate | Table | Daily |
| Analytics | Table | Daily |
| Mart | Table | Daily |

### Scheduling
Configure your orchestration tool (Airflow, dbt Cloud, etc.) to run:
```bash
# Daily refresh at 2 AM UTC
dbt run --profiles-dir . --target prod
dbt test --profiles-dir . --target prod
```

## 🔐 Security & Governance

### Data Lineage
- All models track `dbt_updated_at` timestamp
- Source tables documented in `sources/payments_raw.yml`
- Lineage available in dbt docs

### Access Control
- BigQuery dataset: `payments_v1`
- Service account: Restricted to this project
- Row-level security: Implement in downstream BI tools

### Data Retention
- Raw data: 7 years (PostgreSQL)
- Staging: No retention (views)
- Analytics: 3 years rolling
- Marts: As per business requirements

## 🐛 Troubleshooting

### Common Issues

**Connection Errors**
```bash
# Verify BigQuery connection
dbt debug

# Check service account permissions
gcloud auth list
```

**Model Compilation Errors**
```bash
# Compile with verbose output
dbt compile --debug

# Check for circular dependencies
dbt compile --select graph:circular
```

**Test Failures**
```bash
# Run tests with detailed output
dbt test --fail-fast

# Check test queries
dbt show -s test_name
```

## 📝 Contributing

### Adding New Models

1. **Create model file** in appropriate layer directory
2. **Add to schema.yml** with description and tests
3. **Document columns** with business definitions
4. **Add tags** for organization (layer, domain, team)
5. **Run tests** to validate

### Model Naming Convention
- Staging: `stg_<source_table>`
- Intermediate: `int_<business_concept>`
- Fact: `fct_<business_event>`
- Dimension: `dim_<business_entity>`
- Mart: `mart_<team>_<purpose>`

## 📊 Key Metrics Definitions

### Finance KPIs
- **Transaction Success Rate**: (Completed / Total) * 100
- **Fee Percentage**: (Total Fees / Total Volume) * 100
- **Refund Rate**: (Refund Count / Transaction Count) * 100
- **Refund Volume %**: (Refund Amount / Transaction Volume) * 100

### Customer Metrics
- **Lifetime Value (LTV)**: Sum of all transaction amounts
- **Customer Status**: 
  - Active: Last transaction < 7 days
  - Inactive: Last transaction 7-30 days ago
  - At Risk: Last transaction 30-90 days ago
  - Churned: Last transaction > 90 days ago
- **Customer Segment**:
  - High: LTV > $100,000
  - Medium: LTV $10,000-$100,000
  - Low: LTV < $10,000

### Risk Metrics
- **Dispute Rate**: (Dispute Count / Transaction Count) * 100
- **Risk Level**:
  - High: Dispute rate > 5% or explicit high risk profile
  - Medium: Dispute rate 2-5%
  - Low: Dispute rate < 2%

### Operational Metrics
- **Payout Success Rate**: (Successful Payouts / Total Payouts) * 100
- **Processing Time**: Hours from scheduled to executed

## 🔗 Resources

- [dbt Documentation](https://docs.getdbt.com/)
- [BigQuery Documentation](https://cloud.google.com/bigquery/docs)
- [dbt Best Practices](https://docs.getdbt.com/guides/best-practices)
- [Analytics Engineering Guide](https://www.analytics-engineering.guide/)

## 📄 License

This project is proprietary and confidential.

## 👥 Support

For issues or questions:
1. Check the dbt documentation
2. Review model comments and descriptions
3. Check the generated dbt docs
4. Contact the data engineering team

---

**Last Updated**: December 2025
**Version**: 1.0.0
**Status**: Production Ready