# SAP ABAP R2R (Record-to-Report) Project

This project implements a complete SAP ABAP Record-to-Report (R2R) solution for ABC Distribution Ltd., providing comprehensive financial reporting and period close functionality.

## Project Structure

```
src/
├── programs/
│   ├── ZFIR001.abap          # Main R2R Period Close Dashboard
│   ├── ZFIR002.abap          # Trial Balance ALV Report
│   ├── ZFIR003.abap          # AR/AP Aging Report
│   └── ZFIR004.abap          # Bank Reconciliation Report
├── includes/
│   ├── ZFIR001_TOP.abap      # Global declarations
│   ├── ZFIR001_SEL.abap      # Selection screen
│   ├── ZFIR001_FORMS.abap    # FORM routines
│   └── ZFIR001_ALV.abap      # ALV display routines
├── function_groups/
│   └── ZFIR_UTILS/
│       ├── ZFIR_FORMAT_AMOUNT.abap
│       └── ZFIR_GET_PERIOD_DESC.abap
├── structures/
│   ├── ZFIR_S_TB_LINE.txt    # Trial Balance structure
│   ├── ZFIR_S_AGING.txt      # AR/AP Aging structure
│   └── ZFIR_S_RECON.txt      # Reconciliation structure
├── table_types/
│   ├── ZFIR_T_TB_LINE.txt
│   ├── ZFIR_T_AGING.txt
│   └── ZFIR_T_RECON.txt
├── data_elements/
│   ├── ZFIR_BUKRS.txt
│   ├── ZFIR_GJAHR.txt
│   └── ZFIR_MONAT.txt
├── message_class/
│   └── ZFIR_MSG.txt
└── ZFIR_TEST_DATA.abap       # Test data creation script
```

## Key Features

### ZFIR001 - Main Dashboard
- **Trial Balance**: GL account balances with variance analysis
- **AR Aging**: Customer receivables bucketed by aging periods
- **AP Aging**: Vendor payables bucketed by aging periods
- **Reconciliation Status**: GL vs sub-ledger reconciliation
- **Period Close Checklist**: 16-step month-end close process

### ZFIR002 - Trial Balance Report
- Standalone trial balance with filtering options
- Variance analysis against previous periods
- Alert flags for significant variances

### ZFIR003 - AR/AP Aging Report
- Aging analysis for receivables/payables
- Risk flagging for overdue items (>90 days)
- Customer/Vendor name resolution

### ZFIR004 - Bank Reconciliation
- GL balance vs bank statement reconciliation
- Outstanding items tracking
- Deposits in transit and outstanding checks

## SAP Objects to Create

### Data Dictionary (SE11)
1. **Structures**:
   - ZFIR_S_TB_LINE (Trial Balance)
   - ZFIR_S_AGING (AR/AP Aging)
   - ZFIR_S_RECON (Reconciliation)

2. **Table Types**:
   - ZFIR_T_TB_LINE
   - ZFIR_T_AGING
   - ZFIR_T_RECON

3. **Data Elements** (reuse existing domains):
   - ZFIR_BUKRS (domain BUKRS)
   - ZFIR_GJAHR (domain GJAHR)
   - ZFIR_MONAT (domain MONAT)

### Message Class (SE91)
- **ZFIR_MSG**: Error and status messages

### Function Group (SE37)
- **ZFIR_UTILS**: Utility functions
  - ZFIR_FORMAT_AMOUNT
  - ZFIR_GET_PERIOD_DESC

### Transaction Codes (SE93)
- ZFIR001: R2R Period Close Dashboard
- ZFIR002: Trial Balance Report
- ZFIR003: AR/AP Aging Report
- ZFIR004: Bank Reconciliation Report

## Configuration

### Company Code Setup
- Company Code: ABCD (ABC Distribution Ltd.)
- Currency: INR
- Chart of Accounts: ABCD
- Fiscal Year: April-March

### GL Account Mapping
| Account | Description          | Type |
|---------|----------------------|------|
| 100000  | Cash in Bank         | Asset|
| 110000  | Accounts Receivable  | Asset|
| 120000  | Inventory            | Asset|
| 200000  | Accounts Payable     | Liability|
| 400000  | Sales Revenue        | Revenue|
| 500000  | Cost of Goods Sold   | Expense|
| 600000  | Personnel Costs      | Expense|
| 700000  | Other Operating Exp  | Expense|

## Installation Steps

1. **Create Data Dictionary Objects** (SE11)
2. **Create Message Class** (SE91)
3. **Create Function Group** (SE37)
4. **Upload Programs** (SE38)
5. **Create Transaction Codes** (SE93)
6. **Test with Sample Data** (ZFIR_TEST_DATA)

## Usage

### Main Dashboard (ZFIR001)
1. Execute transaction ZFIR001
2. Enter parameters:
   - Company Code: ABCD
   - Fiscal Year: 2024
   - Period: 10 (October)
   - Currency: INR
3. Select report view (Trial Balance, AR Aging, etc.)
4. Review results in ALV grid

### Individual Reports
- **ZFIR002**: Trial Balance with filtering
- **ZFIR003**: AR/AP Aging analysis
- **ZFIR004**: Bank reconciliation

## Testing

Run `ZFIR_TEST_DATA.abap` to create sample financial postings for testing.

## Dependencies

- SAP ECC 6.0 or S/4HANA
- Standard FI tables (BSIS, BSID, BSIK, etc.)
- ALV functionality (REUSE_ALV_GRID_DISPLAY)

## Author

[Your Name] | Roll No: [Your Roll No] | Batch: [Batch]

## Submission Requirements

- All ABAP programs created and tested
- Screenshots of each report output
- Data dictionary objects created
- Transaction codes assigned
- Documentation completed