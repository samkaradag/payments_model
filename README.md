# Payments Model - dbt Transformation Project

A comprehensive dbt project for transforming payment system data from raw sources into a star schema analytics layer using BigQuery.

## Project Overview

This dbt project implements a complete ELT (Extract, Load, Transform) pipeline for payment data with:
- **8 Staging Models** - Raw data cleaning, deduplication, and validation
- **3 Dimension Models** - Customer, Payment Methods, and Time dimensions
- **2 Fact Models** - Transaction facts and daily summaries
- **Comprehensive Testing** - Data quality tests for all models
- **Star Schema Design** - Optimized for analytics and reporting

## Architecture

### Data Flow

```
Raw Data (BigQuery payments_v1 dataset)
    ↓
Staging Layer (stg_* views)
    ↓
Dimension Layer (dim_* tables)
    ↓
Fact Layer (fct_* tables)
    ↓
Analytics & Reporting
```

### Model Layers

#### Staging Layer (models/staging/)
Cleans and deduplicates raw data from source tables:

- **stg_customers** - Customer data with KYC status and risk profiles
- **stg_transactions** - Transaction data with amount validation
- **stg_payment_methods** - Payment method data with type standardization
- **stg_refunds** - Refund data with amount validation
- **stg_disputes** - Dispute data with reason standardization
- **stg_fees** - Fee data with transaction linkage
- **stg_payouts** - Payout data with status tracking
- **stg_mandates** - Mandate data with customer and payment method linkage

**Key Features:**
- Deduplication using `ROW_NUMBER()` with latest-record-wins logic
- Null handling with default values
- Data type casting and validation
- Filtering of deleted records (CDC support)

#### Dimension Layer (models/)
Dimensional tables for analytics:

- **dim_customers** - Customer master data with KYC, risk profile, and contact info
- **dim_payment_methods** - Payment method details with customer relationships
- **dim_time** - Comprehensive date dimension with fiscal attributes (±3 years)

**Key Features:**
- Table materialization for performance
- Unique constraints on primary keys
- Rich date attributes (weekday, month name, quarter, etc.)
- Slowly Changing Dimension (SCD) ready design

#### Fact Layer (models/)
Fact tables for transactional analytics:

- **fct_transactions** - Transaction facts with aggregated fees, refunds, and disputes
- **fct_transaction_summary** - Daily transaction summaries by customer and payment method

**Key Features:**
- Aggregated metrics (fees, refunds, dispute counts)
- Calculated fields (net amount, dispute amounts)
- Grain: One row per transaction (fct_transactions) or per day/customer/method (fct_transaction_summary)
- Support for multi-currency transactions

## Source Tables

The project sources raw data from `prd-dagen.payments_v1` dataset:

| Table | Description | Key Columns |
|-------|-------------|------------|
| customers | Customer master data | customer_id, email, kyc_status, risk_profile |
| transactions | Payment transactions | transaction_id, amount, status, debtor/creditor_customer_id |
| payment_methods | Payment methods | payment_method_id, method_type, is_default |
| refunds | Refund records | refund_id, original_transaction_id, amount, status |
| disputes | Dispute records | dispute_id, transaction_id, amount, reason, status |
| fees | Transaction fees | fee_id, transaction_id, amount, fee_type |
| payouts | Payout records | payout_id, recipient_customer_id, amount, status |
| mandates | Payment mandates | mandate_id, customer_id, payment_method_id, status |

## Data Quality Tests

The project includes comprehensive dbt tests:

### Primary Key Tests
- `unique` - Ensures no duplicate IDs
- `not_null` - Ensures required fields are populated

### Value Tests
- `accepted_values` - Validates status and type enumerations
- `expression_is_true` - Custom validations (e.g., amounts > 0)

### Test Coverage by Model

| Model | Tests |
|-------|-------|
| stg_customers | customer_id: unique, not_null |
| stg_transactions | transaction_id: unique, not_null; amount: not_null, > 0; status: accepted_values |
| stg_payment_methods | payment_method_id: unique, not_null; customer_id: not_null; method_type: accepted_values |
| stg_refunds | refund_id: unique, not_null; original_transaction_id: not_null; amount: not_null, > 0 |
| stg_disputes | dispute_id: unique, not_null; transaction_id: not_null; amount: > 0 |
| stg_fees | fee_id: unique, not_null; transaction_id: not_null; amount: not_null, > 0 |
| stg_payouts | payout_id: unique, not_null; recipient_customer_id: not_null; amount: not_null, > 0 |
| stg_mandates | mandate_id: unique, not_null; customer_id: not_null; payment_method_id: not_null |
| dim_customers | customer_id: unique, not_null |
| dim_payment_methods | payment_method_id: unique, not_null; customer_id: not_null |
| dim_time | date_day: unique, not_null |
| fct_transactions | transaction_id: unique, not_null; transaction_amount: not_null, > 0 |
| fct_transaction_summary | transaction_count: > 0 |

## Configuration

### dbt_project.yml

Key configurations:
- **Profile**: `payments_model`
- **BigQuery Project**: `prd-dagen`
- **Default Schema**: `payments_v1`
- **Staging Schema**: `staging` (staging models)
- **Marts Schema**: `marts` (dimension and fact models)

### Model Materialization

| Layer | Materialization | Reason |
|-------|-----------------|--------|
| Staging | View | Lightweight, no storage overhead |
| Dimensions | Table | Optimized for repeated joins |
| Facts | Table | Optimized for aggregations |

## Running the Project

### Setup

1. Install dbt and BigQuery adapter:
```bash
pip install dbt-bigquery
```

2. Configure profiles.yml with your BigQuery credentials:
```yaml
payments_model:
  target: dev
  outputs:
    dev:
      type: bigquery
      project: prd-dagen
      dataset: payments_v1
      threads: 4
      timeout_seconds: 300
      priority: interactive
      retries: 1
```

### Execute

```bash
# Run all models
dbt run

# Run specific model
dbt run --models stg_customers

# Run models by tag
dbt run --select tag:staging
dbt run --select tag:dimension
dbt run --select tag:fact

# Run models and tests
dbt run && dbt test

# Generate documentation
dbt docs generate
dbt docs serve
```

### Testing

```bash
# Run all tests
dbt test

# Run tests for specific model
dbt test --models stg_customers

# Run tests by tag
dbt test --select tag:staging
```

### Documentation

```bash
# Generate docs
dbt docs generate

# Serve docs locally
dbt docs serve
```

## Model Dependencies

```
Staging Models:
  stg_customers
  stg_transactions
  stg_payment_methods
  stg_refunds
  stg_disputes
  stg_fees
  stg_payouts
  stg_mandates

Dimension Models:
  dim_customers (← stg_customers)
  dim_payment_methods (← stg_payment_methods)
  dim_time (standalone)

Fact Models:
  fct_transactions (← stg_transactions, stg_fees, stg_refunds, stg_disputes)
  fct_transaction_summary (← fct_transactions)
```

## Star Schema Design

### Dimensions
- **dim_customers**: Customer master with KYC and risk attributes
- **dim_payment_methods**: Payment method types and defaults
- **dim_time**: Comprehensive date attributes for time-based analysis

### Facts
- **fct_transactions**: Granular transaction data with linked dimensions
- **fct_transaction_summary**: Pre-aggregated daily summaries for performance

### Key Metrics
- Transaction amounts and counts
- Fee totals and averages
- Refund amounts and counts
- Dispute counts and amounts
- Net transaction amounts

## Data Quality & Validation

### Staging Layer Validation
- Deduplication: Latest record wins based on `updated_at`
- Null handling: Default values for critical fields
- Type casting: Numeric validation for amounts
- Status standardization: Uppercase, known values only
- Deletion handling: Filter out CDC-marked deletions

### Dimension Layer Validation
- Surrogate key uniqueness
- Referential integrity (customer_id in payment_methods)
- Temporal attributes (date ranges for time dimension)

### Fact Layer Validation
- Primary key uniqueness
- Amount positivity constraints
- Referential integrity to dimensions
- Aggregation correctness (sum/count/avg)

## Performance Considerations

### Optimization Strategies
1. **Staging as Views**: Minimal storage, inline during fact/dimension queries
2. **Dimensions as Tables**: Pre-materialized for repeated joins
3. **Facts as Tables**: Pre-aggregated summaries reduce query time
4. **Partitioning**: Consider date-based partitioning for large fact tables
5. **Clustering**: Cluster facts by customer_id and payment_method_id

### Recommended Indexes/Clustering
```sql
-- For fct_transactions
CLUSTER BY debtor_customer_id, payment_method_id, transaction_date

-- For fct_transaction_summary
CLUSTER BY transaction_date, debtor_customer_id
```

## Maintenance

### Regular Tasks
- Monitor test failures and investigate data quality issues
- Update staging models if source schema changes
- Refresh time dimension annually (currently ±3 years)
- Archive old fact data if needed

### Monitoring
- Set up alerts for failed dbt runs
- Monitor table size growth
- Track query performance on fact tables
- Monitor data freshness (last update timestamps)

## Future Enhancements

- [ ] Slowly Changing Dimension (SCD Type 2) for customer changes
- [ ] Incremental materialization for large fact tables
- [ ] Snapshot models for historical tracking
- [ ] dbt Cloud integration for scheduling
- [ ] Custom macros for common transformations
- [ ] Data lineage tracking
- [ ] Cost optimization analysis

## Project Metadata

- **Created**: 2025-12-10
- **dbt Version**: 1.0+
- **BigQuery Version**: Latest
- **Data Freshness**: Daily (via Airbyte pipeline)
- **SLA**: 2:00 AM UTC daily refresh

## Support & Contact

For questions or issues:
1. Check dbt documentation: https://docs.getdbt.com
2. Review model YAML documentation in `models/schema.yml`
3. Check Git commit history for recent changes
4. Review dbt logs in `target/logs/dbt.log`

## License

Internal use only - Payment Systems Team