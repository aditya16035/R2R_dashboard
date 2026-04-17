#!/usr/bin/env python3
"""
R2R Period Close Dashboard - Local Python Implementation
Converted from SAP ABAP ZFIR001 for ABC Distribution Ltd.

This script simulates the SAP ABAP R2R (Record-to-Report) financial reporting system
using Python with mock data structures.
"""

import pandas as pd
import numpy as np
from datetime import datetime, timedelta
from typing import List, Dict, Any, Optional
import json
import os

# Constants
DEFAULT_COMPANY_CODE = 'ABCD'
DEFAULT_CURRENCY = 'USD'
VARIANCE_THRESHOLD = 10.0

class SAPDataSimulator:
    """Simulates SAP database tables and structures"""

    def __init__(self):
        self.company_codes = {
            'ABCD': {'name': 'ABC Distribution Ltd.', 'currency': 'USD'}
        }

        # Initialize mock data
        self._create_mock_data()

    def _create_mock_data(self):
        """Create comprehensive mock financial data"""

        # GL Accounts Master
        self.ska1 = pd.DataFrame({
            'saknr': ['100000', '200000', '300000', '400000', '500000', '600000', '700000'],
            'txt50': ['Cash & Cash Equivalents', 'Accounts Receivable', 'Inventory', 'Fixed Assets',
                     'Accounts Payable', 'Revenue', 'Expenses'],
            'kosar': ['A', 'A', 'A', 'A', 'S', 'R', 'E']  # Account types
        })

        # GL Account Texts
        self.skat = pd.DataFrame({
            'saknr': ['100000', '200000', '300000', '400000', '500000', '600000', '700000'],
            'txt50': ['Cash & Cash Equivalents', 'Accounts Receivable', 'Inventory', 'Fixed Assets',
                     'Accounts Payable', 'Revenue', 'Expenses']
        })

        # Customer/Vendor Master
        self.kna1 = pd.DataFrame({
            'kunnr': ['CUST001', 'CUST002', 'CUST003'],
            'name1': ['Tech Solutions Inc.', 'Global Manufacturing', 'Retail Chain Ltd.']
        })

        self.lfa1 = pd.DataFrame({
            'lifnr': ['VEND001', 'VEND002', 'VEND003'],
            'name1': ['Office Supplies Co.', 'Manufacturing Parts Inc.', 'Logistics Services']
        })

        # Generate transaction data
        self._generate_transaction_data()

    def _generate_transaction_data(self):
        """Generate realistic financial transaction data"""

        # Current period transactions
        current_date = datetime.now()
        current_year = current_date.year
        current_month = current_date.month

        # BSIS - Open GL Items
        bsis_data = []
        for i in range(50):
            account = np.random.choice(self.ska1['saknr'].values)
            amount = np.random.uniform(1000, 50000)
            is_debit = np.random.choice([True, False])

            bsis_data.append({
                'bukrs': DEFAULT_COMPANY_CODE,
                'saknr': account,
                'gjahr': current_year,
                'monat': current_month,
                'dmbtr': amount,
                'shkzg': 'S' if is_debit else 'H',  # S=Debit, H=Credit
                'waers': DEFAULT_CURRENCY,
                'kostl': f'CC{np.random.randint(100, 999)}',
                'prctr': f'PC{np.random.randint(100, 999)}',
                'gsber': np.random.choice(['BA01', 'BA02', 'BA03']),  # Business area
                'blart': np.random.choice(['DR', 'KR', 'DG', 'KZ']),  # Document type
                'belnr': f'DOC{1000 + i}',
                'bldat': (current_date - timedelta(days=np.random.randint(1, 30))).strftime('%Y%m%d')
            })

        self.bsis = pd.DataFrame(bsis_data)

        # BSAS - Cleared GL Items (previous periods)
        bsas_data = []
        for i in range(30):
            account = np.random.choice(self.ska1['saknr'].values)
            amount = np.random.uniform(500, 25000)
            is_debit = np.random.choice([True, False])

            bsas_data.append({
                'bukrs': DEFAULT_COMPANY_CODE,
                'saknr': account,
                'gjahr': current_year,
                'monat': current_month - 1 if current_month > 1 else 12,
                'dmbtr': amount,
                'shkzg': 'S' if is_debit else 'H',
                'waers': DEFAULT_CURRENCY,
                'kostl': f'CC{np.random.randint(100, 999)}',
                'prctr': f'PC{np.random.randint(100, 999)}',
                'gsber': np.random.choice(['BA01', 'BA02', 'BA03']),  # Business area
                'blart': np.random.choice(['DR', 'KR', 'DG', 'KZ']),  # Document type
                'belnr': f'CLRD{1000 + i}',
                'bldat': (current_date - timedelta(days=np.random.randint(31, 60))).strftime('%Y%m%d')
            })

        self.bsas = pd.DataFrame(bsas_data)

        # BSID/BSAD - Customer Open/Cleared Items
        bsid_data = []
        for i in range(25):
            customer = np.random.choice(self.kna1['kunnr'].values)
            amount = np.random.uniform(2000, 30000)
            days_old = np.random.randint(1, 120)

            bsid_data.append({
                'bukrs': DEFAULT_COMPANY_CODE,
                'kunnr': customer,
                'gjahr': current_year,
                'monat': current_month,
                'dmbtr': amount,
                'shkzg': 'S',  # Debit (customer invoice)
                'waers': DEFAULT_CURRENCY,
                'kostl': f'CC{np.random.randint(100, 999)}',
                'gsber': np.random.choice(['BA01', 'BA02', 'BA03']),  # Business area
                'blart': 'DR',  # Customer invoice
                'belnr': f'INV{1000 + i}',
                'bldat': (current_date - timedelta(days=days_old)).strftime('%Y%m%d'),
                'faedt': (current_date - timedelta(days=days_old) + timedelta(days=30)).strftime('%Y%m%d')
            })

        self.bsid = pd.DataFrame(bsid_data)

        # BSIK/BSAK - Vendor Open/Cleared Items
        bsik_data = []
        for i in range(20):
            vendor = np.random.choice(self.lfa1['lifnr'].values)
            amount = np.random.uniform(1500, 25000)
            days_old = np.random.randint(1, 90)

            bsik_data.append({
                'bukrs': DEFAULT_COMPANY_CODE,
                'lifnr': vendor,
                'gjahr': current_year,
                'monat': current_month,
                'dmbtr': amount,
                'shkzg': 'H',  # Credit (vendor invoice)
                'waers': DEFAULT_CURRENCY,
                'kostl': f'CC{np.random.randint(100, 999)}',
                'gsber': np.random.choice(['BA01', 'BA02', 'BA03']),  # Business area
                'blart': 'KR',  # Vendor invoice
                'belnr': f'VEN{1000 + i}',
                'bldat': (current_date - timedelta(days=days_old)).strftime('%Y%m%d'),
                'faedt': (current_date - timedelta(days=days_old) + timedelta(days=45)).strftime('%Y%m%d')
            })

        self.bsik = pd.DataFrame(bsik_data)

class R2RDashboard:
    """Main R2R Dashboard class - equivalent to ZFIR001"""

    def __init__(self):
        self.sap = SAPDataSimulator()

        # Selection parameters
        self.company_code = DEFAULT_COMPANY_CODE
        self.fiscal_year = datetime.now().year
        self.period = datetime.now().month
        self.currency = DEFAULT_CURRENCY
        self.variance_threshold = VARIANCE_THRESHOLD

        # New selection parameters
        self.report_type = 'summary'
        self.business_area = ''
        self.cost_center = ''
        self.account_from = ''
        self.account_to = ''
        self.doc_type = ''
        self.date_from = ''
        self.date_to = ''
        self.output_format = 'html'
        self.amount_min = None
        self.amount_max = None
        self.group_by = 'none'
        self.include_zero = True
        self.show_alerts_only = False
        self.detailed_view = False

        # Data containers
        self.trial_balance = []
        self.ar_aging = []
        self.ap_aging = []
        self.reconciliation = []
        self.checklist = []

    def validate_inputs(self) -> bool:
        """Validate selection screen inputs"""
        if self.company_code not in self.sap.company_codes:
            print(f"Error: Company code {self.company_code} not found")
            return False

        if not (2000 <= self.fiscal_year <= 2099):
            print("Error: Invalid fiscal year")
            return False

        if not (1 <= self.period <= 16):
            print("Error: Invalid period (1-16)")
            return False

        return True

    def fetch_trial_balance(self):
        """Fetch and calculate trial balance data"""
        print(f"Fetching Trial Balance data for {self.report_type} report...")

        # Combine BSIS (open) and BSAS (cleared) items
        gl_data = pd.concat([self.sap.bsis, self.sap.bsas], ignore_index=True)

        # Filter by selection criteria
        mask = (
            (gl_data['bukrs'] == self.company_code) &
            (gl_data['gjahr'] == self.fiscal_year) &
            (gl_data['monat'] == self.period)
        )
        period_data = gl_data[mask]

        # Apply additional filters
        if self.account_from:
            period_data = period_data[period_data['saknr'] >= self.account_from]
        if self.account_to:
            period_data = period_data[period_data['saknr'] <= self.account_to]
        if self.business_area:
            period_data = period_data[period_data['gsber'] == self.business_area]
        if self.cost_center:
            period_data = period_data[period_data['kostl'] == self.cost_center]
        if self.doc_type:
            period_data = period_data[period_data['blart'] == self.doc_type]
        if self.date_from:
            period_data = period_data[period_data['bldat'] >= self.date_from.replace('-', '')]
        if self.date_to:
            period_data = period_data[period_data['bldat'] <= self.date_to.replace('-', '')]

        # Group by GL account (or other grouping if specified)
        group_by_field = 'saknr'
        if self.group_by == 'costcenter':
            group_by_field = 'kostl'
        elif self.group_by == 'businessarea':
            group_by_field = 'gsber'
        elif self.group_by == 'doctype':
            group_by_field = 'blart'

        tb_data = []
        for group_value in period_data[group_by_field].unique():
            if pd.isna(group_value) and not self.include_zero:
                continue

            group_data = period_data[period_data[group_by_field] == group_value]

            # Calculate debit/credit totals
            debit_total = group_data[group_data['shkzg'] == 'S']['dmbtr'].sum()
            credit_total = group_data[group_data['shkzg'] == 'H']['dmbtr'].sum()
            net_balance = debit_total - credit_total

            # Apply amount filters
            if self.amount_min is not None and abs(net_balance) < self.amount_min:
                continue
            if self.amount_max is not None and abs(net_balance) > self.amount_max:
                continue

            # Skip zero balances if not requested
            if not self.include_zero and abs(net_balance) < 0.01:
                continue

            # Get account description
            if group_by_field == 'saknr':
                desc_row = self.sap.skat[self.sap.skat['saknr'] == group_value]
                description = desc_row['txt50'].iloc[0] if not desc_row.empty else f"Account {group_value}"
            else:
                description = f"{group_by_field.upper()}: {group_value}"

            # Mock previous period data for variance calculation
            prev_balance = net_balance * (0.9 + np.random.random() * 0.2)  # ±10% variance
            variance = net_balance - prev_balance
            variance_pct = (variance / prev_balance * 100) if prev_balance != 0 else 0

            # Alert if variance exceeds threshold
            alert = abs(variance_pct) > self.variance_threshold

            # Skip non-alert items if alerts-only filter is active
            if self.show_alerts_only and not alert:
                continue

            tb_record = {
                'bukrs': self.company_code,
                'saknr': group_value if group_by_field == 'saknr' else '',
                'txt50': description,
                'kosar': self.sap.ska1[self.sap.ska1['saknr'] == group_value]['kosar'].iloc[0] if group_by_field == 'saknr' and not self.sap.ska1[self.sap.ska1['saknr'] == group_value].empty else '',
                'kostl': group_data['kostl'].iloc[0] if not group_data.empty else '',
                'prctr': group_data['prctr'].iloc[0] if not group_data.empty else '',
                'dmbtr_dr': debit_total,
                'dmbtr_cr': credit_total,
                'dmbtr_bal': net_balance,
                'dmbtr_prv': prev_balance,
                'dmbtr_var': variance,
                'var_pct': variance_pct,
                'waers': self.currency,
                'alert': alert
            }

            tb_data.append(tb_record)

        # Sort by account number or balance based on report type
        if self.report_type == 'variance':
            tb_data.sort(key=lambda x: abs(x['var_pct']), reverse=True)
        elif self.report_type == 'detailed':
            tb_data.sort(key=lambda x: x['saknr'] if x['saknr'] else x['txt50'])
        else:
            tb_data.sort(key=lambda x: abs(x['dmbtr_bal']), reverse=True)

        self.trial_balance = tb_data

    def fetch_ar_aging(self):
        """Fetch AR aging data"""
        print("Fetching AR Aging data...")

        # Use BSID (customer open items)
        ar_data = self.sap.bsid.copy()

        # Filter by selection criteria
        mask = (
            (ar_data['bukrs'] == self.company_code) &
            (ar_data['gjahr'] == self.fiscal_year) &
            (ar_data['monat'] == self.period)
        )
        period_ar = ar_data[mask]

        # Apply additional filters
        if self.business_area:
            period_ar = period_ar[period_ar['gsber'] == self.business_area]
        if self.cost_center:
            period_ar = period_ar[period_ar['kostl'] == self.cost_center]
        if self.doc_type:
            period_ar = period_ar[period_ar['blart'] == self.doc_type]
        if self.date_from:
            period_ar = period_ar[period_ar['bldat'] >= self.date_from.replace('-', '')]
        if self.date_to:
            period_ar = period_ar[period_ar['bldat'] <= self.date_to.replace('-', '')]

        aging_data = []
        for _, row in period_ar.iterrows():
            # Calculate days outstanding
            invoice_date = datetime.strptime(row['bldat'], '%Y%m%d')
            due_date = datetime.strptime(row['faedt'], '%Y%m%d')
            today = datetime.now()
            days_due = (today - due_date).days

            # Bucket amounts by aging
            amount = row['dmbtr']
            amt_curr = amount if days_due <= 30 else 0
            amt_30 = amount if 31 <= days_due <= 60 else 0
            amt_60 = amount if 61 <= days_due <= 90 else 0
            amt_90p = amount if days_due > 90 else 0

            # Apply amount filters
            total_amount = amt_curr + amt_30 + amt_60 + amt_90p
            if self.amount_min is not None and total_amount < self.amount_min:
                continue
            if self.amount_max is not None and total_amount > self.amount_max:
                continue

            # Skip zero amounts if not requested
            if not self.include_zero and total_amount < 0.01:
                continue

            # Get customer name
            cust_row = self.sap.kna1[self.sap.kna1['kunnr'] == row['kunnr']]
            cust_name = cust_row['name1'].iloc[0] if not cust_row.empty else row['kunnr']

            aging_record = {
                'bukrs': row['bukrs'],
                'party_id': row['kunnr'],
                'name1': cust_name,
                'belnr': row['belnr'],
                'bldat': row['bldat'],
                'faedt': row['faedt'],
                'days_due': days_due,
                'amt_curr': amt_curr,
                'amt_30': amt_30,
                'amt_60': amt_60,
                'amt_90p': amt_90p,
                'amt_total': amount,
                'waers': row['waers'],
                'risk': days_due > 90  # High risk if overdue > 90 days
            }

            aging_data.append(aging_record)

        # Sort based on report type
        if self.report_type == 'aging':
            aging_data.sort(key=lambda x: x['days_due'], reverse=True)
        else:
            aging_data.sort(key=lambda x: x['amt_total'], reverse=True)

        self.ar_aging = aging_data

    def fetch_ap_aging(self):
        """Fetch AP aging data"""
        print("Fetching AP Aging data...")

        # Use BSIK (vendor open items)
        ap_data = self.sap.bsik.copy()

        # Filter by selection criteria
        mask = (
            (ap_data['bukrs'] == self.company_code) &
            (ap_data['gjahr'] == self.fiscal_year) &
            (ap_data['monat'] == self.period)
        )
        period_ap = ap_data[mask]

        # Apply additional filters
        if self.business_area:
            period_ap = period_ap[period_ap['gsber'] == self.business_area]
        if self.cost_center:
            period_ap = period_ap[period_ap['kostl'] == self.cost_center]
        if self.doc_type:
            period_ap = period_ap[period_ap['blart'] == self.doc_type]
        if self.date_from:
            period_ap = period_ap[period_ap['bldat'] >= self.date_from.replace('-', '')]
        if self.date_to:
            period_ap = period_ap[period_ap['bldat'] <= self.date_to.replace('-', '')]

        aging_data = []
        for _, row in period_ap.iterrows():
            # Calculate days outstanding
            invoice_date = datetime.strptime(row['bldat'], '%Y%m%d')
            due_date = datetime.strptime(row['faedt'], '%Y%m%d')
            today = datetime.now()
            days_due = (today - due_date).days

            # Bucket amounts by aging
            amount = row['dmbtr']
            amt_curr = amount if days_due <= 30 else 0
            amt_30 = amount if 31 <= days_due <= 60 else 0
            amt_60 = amount if 61 <= days_due <= 90 else 0
            amt_90p = amount if days_due > 90 else 0

            # Apply amount filters
            total_amount = amt_curr + amt_30 + amt_60 + amt_90p
            if self.amount_min is not None and total_amount < self.amount_min:
                continue
            if self.amount_max is not None and total_amount > self.amount_max:
                continue

            # Skip zero amounts if not requested
            if not self.include_zero and total_amount < 0.01:
                continue

            # Get vendor name
            vend_row = self.sap.lfa1[self.sap.lfa1['lifnr'] == row['lifnr']]
            vend_name = vend_row['name1'].iloc[0] if not vend_row.empty else row['lifnr']

            aging_record = {
                'bukrs': row['bukrs'],
                'party_id': row['lifnr'],
                'name1': vend_name,
                'belnr': row['belnr'],
                'bldat': row['bldat'],
                'faedt': row['faedt'],
                'days_due': days_due,
                'amt_curr': amt_curr,
                'amt_30': amt_30,
                'amt_60': amt_60,
                'amt_90p': amt_90p,
                'amt_total': amount,
                'waers': row['waers'],
                'risk': days_due > 90
            }

            aging_data.append(aging_record)

        # Sort based on report type
        if self.report_type == 'aging':
            aging_data.sort(key=lambda x: x['days_due'], reverse=True)
        else:
            aging_data.sort(key=lambda x: x['amt_total'], reverse=True)

        self.ap_aging = aging_data

    def fetch_reconciliation_status(self):
        """Calculate reconciliation status"""
        print("Calculating Reconciliation Status...")

        recon_data = [
            {
                'recon_type': 'GL vs AR',
                'descr': 'General Ledger vs Accounts Receivable',
                'gl_bal': sum(item['dmbtr_bal'] for item in self.trial_balance
                             if item['saknr'].startswith('2')),  # AR accounts
                'ext_bal': sum(item['amt_total'] for item in self.ar_aging),
                'diff': 0,  # Will be calculated
                'status': 'BALANCED',
                'done_by': 'SYSTEM',
                'done_on': datetime.now().strftime('%Y%m%d'),
                'waers': self.currency
            },
            {
                'recon_type': 'GL vs AP',
                'descr': 'General Ledger vs Accounts Payable',
                'gl_bal': sum(item['dmbtr_bal'] for item in self.trial_balance
                             if item['saknr'].startswith('5')),  # AP accounts
                'ext_bal': sum(item['amt_total'] for item in self.ap_aging),
                'diff': 0,
                'status': 'BALANCED',
                'done_by': 'SYSTEM',
                'done_on': datetime.now().strftime('%Y%m%d'),
                'waers': self.currency
            },
            {
                'recon_type': 'Bank Reconciliation',
                'descr': 'Bank Statement vs GL Cash Accounts',
                'gl_bal': sum(item['dmbtr_bal'] for item in self.trial_balance
                             if item['saknr'].startswith('1')),  # Cash accounts
                'ext_bal': 0,  # Would come from bank statement import
                'diff': 0,
                'status': 'OPEN',
                'done_by': '',
                'done_on': '',
                'waers': self.currency
            }
        ]

        # Calculate differences and status
        for item in recon_data:
            item['diff'] = item['gl_bal'] - item['ext_bal']
            if abs(item['diff']) < 0.01:  # Tolerance
                item['status'] = 'BALANCED'
            elif item['ext_bal'] == 0:
                item['status'] = 'N/A'
            else:
                item['status'] = 'OPEN'

        self.reconciliation = recon_data

    def build_checklist(self):
        """Build period close checklist"""
        print("Building Period Close Checklist...")

        checklist_items = [
            {'step_no': 1, 'category': 'RECON', 'task': 'Reconcile GL to AR sub-ledger', 'status': 'COMPLETE'},
            {'step_no': 2, 'category': 'RECON', 'task': 'Reconcile GL to AP sub-ledger', 'status': 'COMPLETE'},
            {'step_no': 3, 'category': 'RECON', 'task': 'Perform bank reconciliation', 'status': 'PENDING'},
            {'step_no': 4, 'category': 'ACCRUAL', 'task': 'Review and post payroll accruals', 'status': 'PENDING'},
            {'step_no': 5, 'category': 'ACCRUAL', 'task': 'Calculate and post interest accruals', 'status': 'COMPLETE'},
            {'step_no': 6, 'category': 'ACCRUAL', 'task': 'Review prepaid expenses', 'status': 'IN PROGRESS'},
            {'step_no': 7, 'category': 'REPORT', 'task': 'Generate trial balance report', 'status': 'COMPLETE'},
            {'step_no': 8, 'category': 'REPORT', 'task': 'Generate AR aging report', 'status': 'COMPLETE'},
            {'step_no': 9, 'category': 'REPORT', 'task': 'Generate AP aging report', 'status': 'COMPLETE'},
            {'step_no': 10, 'category': 'REPORT', 'task': 'Prepare financial statements', 'status': 'PENDING'},
            {'step_no': 11, 'category': 'REPORT', 'task': 'Generate variance analysis', 'status': 'COMPLETE'},
            {'step_no': 12, 'category': 'SUBMIT', 'task': 'Submit reports to management', 'status': 'PENDING'},
            {'step_no': 13, 'category': 'SUBMIT', 'task': 'Archive period data', 'status': 'PENDING'},
            {'step_no': 14, 'category': 'SUBMIT', 'task': 'Update period status', 'status': 'PENDING'},
            {'step_no': 15, 'category': 'SUBMIT', 'task': 'Send notifications', 'status': 'PENDING'},
            {'step_no': 16, 'category': 'SUBMIT', 'task': 'Close period in system', 'status': 'PENDING'}
        ]

        # Add metadata
        today = datetime.now()
        for item in checklist_items:
            item['resp_user'] = 'FINANCE_TEAM' if item['status'] == 'PENDING' else 'SYSTEM'
            item['due_date'] = (today + timedelta(days=5)).strftime('%Y%m%d')
            item['done_date'] = today.strftime('%Y%m%d') if item['status'] == 'COMPLETE' else ''
            item['remarks'] = f"Auto-generated for period {self.period}/{self.fiscal_year}"

        self.checklist = checklist_items

    def display_dashboard(self):
        """Display the R2R dashboard with all reports"""
        print("\n" + "="*80)
        print("R2R PERIOD CLOSE DASHBOARD - ABC DISTRIBUTION LTD.")
        print("="*80)
        print(f"Company Code: {self.company_code}")
        print(f"Fiscal Year: {self.fiscal_year}")
        print(f"Period: {self.period}")
        print(f"Currency: {self.currency}")
        print("="*80)

        # Trial Balance Summary
        print("\nTRIAL BALANCE SUMMARY:")
        print("-" * 40)
        total_debit = sum(item['dmbtr_dr'] for item in self.trial_balance)
        total_credit = sum(item['dmbtr_cr'] for item in self.trial_balance)
        alerts = sum(1 for item in self.trial_balance if item['alert'])

        print(".2f")
        print(".2f")
        print(f"Accounts with alerts: {alerts}")

        # AR/AP Aging Summary
        print("\nAR/AP AGING SUMMARY:")
        print("-" * 40)
        ar_total = sum(item['amt_total'] for item in self.ar_aging)
        ap_total = sum(item['amt_total'] for item in self.ap_aging)
        ar_overdue = sum(1 for item in self.ar_aging if item['days_due'] > 30)
        ap_overdue = sum(1 for item in self.ap_aging if item['days_due'] > 30)

        print(".2f")
        print(".2f")
        print(f"AR items overdue: {ar_overdue}")
        print(f"AP items overdue: {ap_overdue}")

        # Reconciliation Status
        print("\nRECONCILIATION STATUS:")
        print("-" * 40)
        for item in self.reconciliation:
            status_icon = "✅" if item['status'] == 'BALANCED' else "❌" if item['status'] == 'OPEN' else "⏳"
            print(".2f")

        # Period Close Checklist
        print("\nPERIOD CLOSE CHECKLIST:")
        print("-" * 40)
        complete = sum(1 for item in self.checklist if item['status'] == 'COMPLETE')
        total = len(self.checklist)
        print(f"Completed: {complete}/{total} ({complete/total*100:.1f}%)")

        print("\nNext Steps:")
        pending = [item for item in self.checklist if item['status'] != 'COMPLETE']
        for item in pending[:3]:  # Show first 3 pending
            print(f"• Step {item['step_no']}: {item['task']}")

    def export_to_json(self, filename: str = "r2r_dashboard_data.json"):
        """Export all dashboard data to JSON file"""
        data = {
            'metadata': {
                'company_code': self.company_code,
                'fiscal_year': self.fiscal_year,
                'period': self.period,
                'currency': self.currency,
                'generated_on': datetime.now().isoformat()
            },
            'trial_balance': self.trial_balance,
            'ar_aging': self.ar_aging,
            'ap_aging': self.ap_aging,
            'reconciliation': self.reconciliation,
            'checklist': self.checklist
        }

        with open(filename, 'w') as f:
            json.dump(data, f, indent=2, default=str)

        print(f"\nData exported to {filename}")

    def run_dashboard(self):
        """Main execution flow"""
        print("Starting R2R Period Close Dashboard...")

        if not self.validate_inputs():
            return

        # Fetch all data
        self.fetch_trial_balance()
        self.fetch_ar_aging()
        self.fetch_ap_aging()
        self.fetch_reconciliation_status()
        self.build_checklist()

        # Display dashboard
        self.display_dashboard()

        # Export data
        self.export_to_json()

def main():
    """Main function"""
    print("R2R Period Close Dashboard - Local Python Version")
    print("=" * 60)

    # Create dashboard instance
    dashboard = R2RDashboard()

    # Allow user to modify parameters
    print("Current settings:")
    print(f"Company Code: {dashboard.company_code}")
    print(f"Fiscal Year: {dashboard.fiscal_year}")
    print(f"Period: {dashboard.period}")
    print(f"Currency: {dashboard.currency}")

    # Run the dashboard
    dashboard.run_dashboard()

    print("\n" + "="*60)
    print("Dashboard execution complete!")
    print("Check 'r2r_dashboard_data.json' for detailed data export.")

if __name__ == "__main__":
    main()