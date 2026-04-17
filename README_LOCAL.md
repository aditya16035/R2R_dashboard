# R2R Period Close Dashboard - Local Python Version

This is a Python implementation of the SAP ABAP R2R (Record-to-Report) financial reporting system, converted for local execution without requiring SAP deployment.

## Features

- **Trial Balance Report**: GL account balances with variance analysis and alerts
- **AR/AP Aging Reports**: Customer and vendor receivable/payable aging analysis
- **Reconciliation Status**: GL vs sub-ledger reconciliation checks
- **Period Close Checklist**: 16-step month-end close process tracking
- **Interactive Web Interface**: Modern web-based dashboard
- **Data Export**: JSON export of all dashboard data

## Installation

1. **Install Python Dependencies**:
   ```bash
   pip install -r requirements.txt
   ```

2. **Run the Console Version**:
   ```bash
   python r2r_dashboard.py
   ```

3. **Run the Web Interface** (Recommended):
   ```bash
   python web_app.py
   ```
   Then open your browser to `http://localhost:5000`

## Project Structure

```
ABBP_project/
├── r2r_dashboard.py      # Main dashboard logic (console version)
├── web_app.py           # Flask web interface
├── requirements.txt     # Python dependencies
├── r2r_dashboard_data.json  # Generated data export
└── src/                 # Original ABAP files (for reference)
    ├── programs/
    ├── includes/
    ├── function_groups/
    └── ...
```

## Key Components

### SAPDataSimulator Class
Simulates SAP database tables with realistic mock financial data:
- **BSIS/BSAS**: GL open/cleared items
- **BSID/BSAD**: Customer open/cleared items
- **BSIK/BSAK**: Vendor open/cleared items
- **SKA1/SKAT**: GL account master data
- **KNA1/LFA1**: Customer/Vendor master data

### R2RDashboard Class
Main business logic equivalent to ZFIR001:
- Trial balance calculation with variance analysis
- AR/AP aging bucket calculations
- Reconciliation status checks
- Period close checklist management

## Usage

### Console Version
Simply run the script - it will generate mock data and display a summary dashboard in the terminal.

### Web Interface
1. Start the Flask server: `python web_app.py`
2. Open `http://localhost:5000` in your browser
3. Modify fiscal year/period parameters if needed
4. Click "Generate Dashboard" to refresh data
5. Use tabs to navigate between different reports

## Data Export

Both versions automatically export all dashboard data to `r2r_dashboard_data.json` for further analysis or integration with other systems.

## Customization

### Modifying Mock Data
Edit the `_generate_transaction_data()` method in `SAPDataSimulator` to change:
- Number of transactions
- Account ranges
- Amount distributions
- Date ranges

### Adding New Reports
Extend the `R2RDashboard` class with new methods following the existing pattern:
1. Create fetch method (e.g., `fetch_custom_report()`)
2. Add data structure to `__init__`
3. Update `run_dashboard()` flow
4. Add display logic to web interface

### Business Logic Changes
Modify calculation logic in the respective fetch methods to match your specific requirements.

## Comparison with SAP ABAP Version

| Feature | ABAP Version | Python Version |
|---------|-------------|----------------|
| Database | SAP HANA/Oracle | Pandas DataFrames |
| UI | SAP ALV Grid | Flask Web Interface |
| Deployment | SAP System | Local Python Environment |
| Data Source | Live SAP Tables | Mock Data Simulation |
| Performance | Enterprise Scale | Development Scale |

## Requirements

- Python 3.8+
- pandas
- numpy
- flask (for web interface)

## License

This project is for educational and demonstration purposes. The original ABAP code structure and business logic have been preserved for learning SAP R2R processes.