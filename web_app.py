#!/usr/bin/env python3
"""
R2R Dashboard Web Interface
Flask-based web UI for the R2R Period Close Dashboard
"""

from flask import Flask, render_template_string, request, jsonify
import json
import os
from datetime import datetime
from r2r_dashboard import R2RDashboard

app = Flask(__name__)

# Global dashboard instance
dashboard = None

HTML_TEMPLATE = """
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>R2R Period Close Dashboard</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; background-color: #f5f5f5; }
        .container { max-width: 1200px; margin: 0 auto; background: white; padding: 20px; border-radius: 8px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
        h1 { color: #2c3e50; text-align: center; }
        .summary { display: grid; grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); gap: 20px; margin: 20px 0; }
        .card { background: #f8f9fa; padding: 15px; border-radius: 5px; border-left: 4px solid #3498db; }
        .card h3 { margin-top: 0; color: #2c3e50; }
        .alert { background: #fff3cd; border-left-color: #ffc107; }
        .success { background: #d4edda; border-left-color: #28a745; }
        .warning { background: #fff3cd; border-left-color: #ffc107; }
        .danger { background: #f8d7da; border-left-color: #dc3545; }
        table { width: 100%; border-collapse: collapse; margin: 20px 0; }
        th, td { padding: 12px; text-align: left; border-bottom: 1px solid #ddd; }
        th { background-color: #f8f9fa; font-weight: bold; }
        .status-complete { color: #28a745; }
        .status-pending { color: #ffc107; }
        .status-progress { color: #17a2b8; }
        .form-group { margin: 10px 0; }
        label { display: block; margin-bottom: 5px; font-weight: bold; }
        input, select { width: 100%; padding: 8px; border: 1px solid #ddd; border-radius: 4px; }
        button { background: #3498db; color: white; padding: 10px 20px; border: none; border-radius: 4px; cursor: pointer; }
        button:hover { background: #2980b9; }
        .tabs { display: flex; margin: 20px 0; }
        .tab { padding: 10px 20px; background: #f8f9fa; border: none; cursor: pointer; }
        .tab.active { background: #3498db; color: white; }
        .tab-content { display: none; }
        .tab-content.active { display: block; }
    </style>
</head>
<body>
    <div class="container">
        <h1>R2R Period Close Dashboard - ABC Distribution Ltd.</h1>

        <div class="form-group">
            <label for="company">Company Code:</label>
            <input type="text" id="company" value="{{ company_code }}" readonly>
        </div>

        <div style="display: grid; grid-template-columns: 1fr 1fr 1fr; gap: 10px;">
            <div class="form-group">
                <label for="year">Fiscal Year:</label>
                <input type="number" id="year" value="{{ fiscal_year }}" min="2000" max="2099">
            </div>
            <div class="form-group">
                <label for="period">Period:</label>
                <input type="number" id="period" value="{{ period }}" min="1" max="16">
            </div>
            <div class="form-group">
                <label for="currency">Currency:</label>
                <input type="text" id="currency" value="{{ currency }}" readonly>
            </div>
        </div>

        <div style="display: grid; grid-template-columns: 1fr 1fr 1fr; gap: 10px; margin: 10px 0;">
            <div class="form-group">
                <label for="report-type">Report Type:</label>
                <select id="report-type">
                    <option value="summary">Summary Dashboard</option>
                    <option value="detailed">Detailed Analysis</option>
                    <option value="variance">Variance Analysis</option>
                    <option value="aging">Aging Focus</option>
                    <option value="reconciliation">Reconciliation Only</option>
                </select>
            </div>
            <div class="form-group">
                <label for="business-area">Business Area:</label>
                <select id="business-area">
                    <option value="">All Business Areas</option>
                    <option value="BA01">North America</option>
                    <option value="BA02">Europe</option>
                    <option value="BA03">Asia Pacific</option>
                </select>
            </div>
            <div class="form-group">
                <label for="cost-center">Cost Center:</label>
                <select id="cost-center">
                    <option value="">All Cost Centers</option>
                    <option value="CC100">Sales & Marketing</option>
                    <option value="CC200">Operations</option>
                    <option value="CC300">Finance</option>
                    <option value="CC400">IT</option>
                </select>
            </div>
        </div>

        <div style="display: grid; grid-template-columns: 1fr 1fr 1fr; gap: 10px; margin: 10px 0;">
            <div class="form-group">
                <label for="account-from">GL Account From:</label>
                <input type="text" id="account-from" placeholder="100000" pattern="[0-9]{6}">
            </div>
            <div class="form-group">
                <label for="account-to">GL Account To:</label>
                <input type="text" id="account-to" placeholder="799999" pattern="[0-9]{6}">
            </div>
            <div class="form-group">
                <label for="doc-type">Document Type:</label>
                <select id="doc-type">
                    <option value="">All Types</option>
                    <option value="DR">Customer Invoice</option>
                    <option value="KR">Vendor Invoice</option>
                    <option value="DG">General Ledger</option>
                    <option value="KZ">Payment</option>
                </select>
            </div>
        </div>

        <div style="display: grid; grid-template-columns: 1fr 1fr 1fr; gap: 10px; margin: 10px 0;">
            <div class="form-group">
                <label for="date-from">Date From:</label>
                <input type="date" id="date-from">
            </div>
            <div class="form-group">
                <label for="date-to">Date To:</label>
                <input type="date" id="date-to">
            </div>
            <div class="form-group">
                <label for="output-format">Output Format:</label>
                <select id="output-format">
                    <option value="html">HTML Dashboard</option>
                    <option value="json">JSON Export</option>
                    <option value="csv">CSV Export</option>
                </select>
            </div>
        </div>

        <div style="display: grid; grid-template-columns: 1fr 1fr 1fr; gap: 10px; margin: 10px 0;">
            <div class="form-group">
                <label for="amount-min">Min Amount ($):</label>
                <input type="number" id="amount-min" min="0" step="0.01">
            </div>
            <div class="form-group">
                <label for="amount-max">Max Amount ($):</label>
                <input type="number" id="amount-max" min="0" step="0.01">
            </div>
            <div class="form-group">
                <label for="group-by">Group By:</label>
                <select id="group-by">
                    <option value="none">No Grouping</option>
                    <option value="account">GL Account</option>
                    <option value="costcenter">Cost Center</option>
                    <option value="businessarea">Business Area</option>
                    <option value="doctype">Document Type</option>
                </select>
            </div>
        </div>

        <div style="margin: 10px 0;">
            <label style="display: flex; align-items: center;">
                <input type="checkbox" id="include-zero" checked>
                Include Zero Balances
            </label>
            <label style="display: flex; align-items: center; margin-left: 20px;">
                <input type="checkbox" id="show-alerts-only">
                Show Alerts Only
            </label>
            <label style="display: flex; align-items: center; margin-left: 20px;">
                <input type="checkbox" id="detailed-view">
                Detailed View
            </label>
        </div>

        <button onclick="runDashboard()">Generate Dashboard</button>

        <div id="active-filters" style="margin: 10px 0; padding: 10px; background: #e8f4f8; border-radius: 4px; display: none;">
            <strong>Active Filters:</strong> <span id="filter-summary"></span>
        </div>

        <div id="loading" style="display: none; text-align: center; margin: 20px;">
            <p>Generating dashboard... Please wait.</p>
        </div>

        <div id="dashboard-content">
            {% if trial_balance %}
            <div class="summary">
                <div class="card success">
                    <h3>Trial Balance</h3>
                    <p>Total Debit: ${{ "%.2f"|format(total_debit) }}</p>
                    <p>Total Credit: ${{ "%.2f"|format(total_credit) }}</p>
                    <p>Accounts with Alerts: {{ alerts }}</p>
                    <p><small>Report Type: {{ dashboard.report_type|title }}</small></p>
                </div>

                <div class="card {{ 'warning' if ar_overdue > 0 else 'success' }}">
                    <h3>AR Aging</h3>
                    <p>Total AR: ${{ "%.2f"|format(ar_total) }}</p>
                    <p>Items Overdue: {{ ar_overdue }}</p>
                    {% if dashboard.business_area %}
                    <p><small>Filtered by Business Area: {{ dashboard.business_area }}</small></p>
                    {% endif %}
                </div>

                <div class="card {{ 'warning' if ap_overdue > 0 else 'success' }}">
                    <h3>AP Aging</h3>
                    <p>Total AP: ${{ "%.2f"|format(ap_total) }}</p>
                    <p>Items Overdue: {{ ap_overdue }}</p>
                    {% if dashboard.cost_center %}
                    <p><small>Filtered by Cost Center: {{ dashboard.cost_center }}</small></p>
                    {% endif %}
                </div>

                <div class="card">
                    <h3>Period Close</h3>
                    <p>Completed: {{ complete }}/{{ total }} ({{ "%.1f"|format(complete/total*100) }}%)</p>
                    {% if dashboard.date_from or dashboard.date_to %}
                    <p><small>Date Range: {{ dashboard.date_from or 'Start' }} - {{ dashboard.date_to or 'End' }}</small></p>
                    {% endif %}
                </div>
            </div>

            <div class="tabs">
                <button class="tab active" onclick="showTab('trial-balance', event)">Trial Balance</button>
                <button class="tab" onclick="showTab('ar-aging', event)">AR Aging</button>
                <button class="tab" onclick="showTab('ap-aging', event)">AP Aging</button>
                <button class="tab" onclick="showTab('reconciliation', event)">Reconciliation</button>
                <button class="tab" onclick="showTab('checklist', event)">Checklist</button>
            </div>

            <div id="trial-balance" class="tab-content active">
                <h2>Trial Balance</h2>
                <table>
                    <thead>
                        <tr>
                            <th>GL Account</th>
                            <th>Description</th>
                            <th>Debit</th>
                            <th>Credit</th>
                            <th>Balance</th>
                            <th>Variance %</th>
                            <th>Alert</th>
                        </tr>
                    </thead>
                    <tbody>
                        {% for item in trial_balance %}
                        <tr>
                            <td>{{ item.saknr }}</td>
                            <td>{{ item.txt50 }}</td>
                            <td>${{ "%.2f"|format(item.dmbtr_dr) }}</td>
                            <td>${{ "%.2f"|format(item.dmbtr_cr) }}</td>
                            <td>${{ "%.2f"|format(item.dmbtr_bal) }}</td>
                            <td>{{ "%.2f"|format(item.var_pct) }}%</td>
                            <td>{{ '⚠️' if item.alert else '✅' }}</td>
                        </tr>
                        {% endfor %}
                    </tbody>
                </table>
            </div>

            <div id="ar-aging" class="tab-content">
                <h2>AR Aging</h2>
                <table>
                    <thead>
                        <tr>
                            <th>Customer</th>
                            <th>Document</th>
                            <th>Days Due</th>
                            <th>Current</th>
                            <th>31-60</th>
                            <th>61-90</th>
                            <th>90+</th>
                            <th>Total</th>
                        </tr>
                    </thead>
                    <tbody>
                        {% for item in ar_aging %}
                        <tr>
                            <td>{{ item.name1 }}</td>
                            <td>{{ item.belnr }}</td>
                            <td>{{ item.days_due }}</td>
                            <td>${{ "%.2f"|format(item.amt_curr) }}</td>
                            <td>${{ "%.2f"|format(item.amt_30) }}</td>
                            <td>${{ "%.2f"|format(item.amt_60) }}</td>
                            <td>${{ "%.2f"|format(item.amt_90p) }}</td>
                            <td>${{ "%.2f"|format(item.amt_total) }}</td>
                        </tr>
                        {% endfor %}
                    </tbody>
                </table>
            </div>

            <div id="ap-aging" class="tab-content">
                <h2>AP Aging</h2>
                <table>
                    <thead>
                        <tr>
                            <th>Vendor</th>
                            <th>Document</th>
                            <th>Days Due</th>
                            <th>Current</th>
                            <th>31-60</th>
                            <th>61-90</th>
                            <th>90+</th>
                            <th>Total</th>
                        </tr>
                    </thead>
                    <tbody>
                        {% for item in ap_aging %}
                        <tr>
                            <td>{{ item.name1 }}</td>
                            <td>{{ item.belnr }}</td>
                            <td>{{ item.days_due }}</td>
                            <td>${{ "%.2f"|format(item.amt_curr) }}</td>
                            <td>${{ "%.2f"|format(item.amt_30) }}</td>
                            <td>${{ "%.2f"|format(item.amt_60) }}</td>
                            <td>${{ "%.2f"|format(item.amt_90p) }}</td>
                            <td>${{ "%.2f"|format(item.amt_total) }}</td>
                        </tr>
                        {% endfor %}
                    </tbody>
                </table>
            </div>

            <div id="reconciliation" class="tab-content">
                <h2>Reconciliation Status</h2>
                <table>
                    <thead>
                        <tr>
                            <th>Type</th>
                            <th>Description</th>
                            <th>GL Balance</th>
                            <th>External Balance</th>
                            <th>Difference</th>
                            <th>Status</th>
                        </tr>
                    </thead>
                    <tbody>
                        {% for item in reconciliation %}
                        <tr>
                            <td>{{ item.recon_type }}</td>
                            <td>{{ item.descr }}</td>
                            <td>${{ "%.2f"|format(item.gl_bal) }}</td>
                            <td>${{ "%.2f"|format(item.ext_bal) }}</td>
                            <td>${{ "%.2f"|format(item.diff) }}</td>
                            <td>{{ item.status }}</td>
                        </tr>
                        {% endfor %}
                    </tbody>
                </table>
            </div>

            <div id="checklist" class="tab-content">
                <h2>Period Close Checklist</h2>
                <table>
                    <thead>
                        <tr>
                            <th>Step</th>
                            <th>Category</th>
                            <th>Task</th>
                            <th>Status</th>
                            <th>Responsible</th>
                        </tr>
                    </thead>
                    <tbody>
                        {% for item in checklist %}
                        <tr>
                            <td>{{ item.step_no }}</td>
                            <td>{{ item.category }}</td>
                            <td>{{ item.task }}</td>
                            <td class="status-{{ 'complete' if item.status == 'COMPLETE' else 'pending' if item.status == 'PENDING' else 'progress' }}">
                                {{ item.status }}
                            </td>
                            <td>{{ item.resp_user }}</td>
                        </tr>
                        {% endfor %}
                    </tbody>
                </table>
            </div>
            {% endif %}
        </div>
    </div>

    <script>
        function showTab(tabName, event) {
            // Hide all tab contents
            const contents = document.querySelectorAll('.tab-content');
            contents.forEach(content => content.classList.remove('active'));

            // Remove active class from all tabs
            const tabs = document.querySelectorAll('.tab');
            tabs.forEach(tab => tab.classList.remove('active'));

            // Show selected tab content
            document.getElementById(tabName).classList.add('active');
            if (event && event.target) {
                event.target.classList.add('active');
            }
        }

        async function runDashboard() {
            const loading = document.getElementById('loading');
            const content = document.getElementById('dashboard-content');
            const activeFilters = document.getElementById('active-filters');
            const filterSummary = document.getElementById('filter-summary');

            loading.style.display = 'block';
            content.style.display = 'none';

            // Collect all form parameters
            const params = {
                fiscal_year: parseInt(document.getElementById('year').value),
                period: parseInt(document.getElementById('period').value),
                report_type: document.getElementById('report-type').value,
                business_area: document.getElementById('business-area').value,
                cost_center: document.getElementById('cost-center').value,
                account_from: document.getElementById('account-from').value,
                account_to: document.getElementById('account-to').value,
                doc_type: document.getElementById('doc-type').value,
                date_from: document.getElementById('date-from').value,
                date_to: document.getElementById('date-to').value,
                output_format: document.getElementById('output-format').value,
                amount_min: document.getElementById('amount-min').value ? parseFloat(document.getElementById('amount-min').value) : null,
                amount_max: document.getElementById('amount-max').value ? parseFloat(document.getElementById('amount-max').value) : null,
                group_by: document.getElementById('group-by').value,
                include_zero: document.getElementById('include-zero').checked,
                show_alerts_only: document.getElementById('show-alerts-only').checked,
                detailed_view: document.getElementById('detailed-view').checked
            };

            // Show active filters
            const activeFilterList = [];
            if (params.report_type !== 'summary') activeFilterList.push(`Report: ${params.report_type}`);
            if (params.business_area) activeFilterList.push(`Business Area: ${params.business_area}`);
            if (params.cost_center) activeFilterList.push(`Cost Center: ${params.cost_center}`);
            if (params.account_from || params.account_to) activeFilterList.push(`Accounts: ${params.account_from || '000000'}-${params.account_to || '999999'}`);
            if (params.doc_type) activeFilterList.push(`Doc Type: ${params.doc_type}`);
            if (params.date_from || params.date_to) activeFilterList.push(`Date: ${params.date_from || 'Start'}-${params.date_to || 'End'}`);
            if (params.amount_min || params.amount_max) activeFilterList.push(`Amount: $${params.amount_min || 0}-$${params.amount_max || '∞'}`);
            if (params.group_by !== 'none') activeFilterList.push(`Group By: ${params.group_by}`);
            if (!params.include_zero) activeFilterList.push('Exclude Zero Balances');
            if (params.show_alerts_only) activeFilterList.push('Alerts Only');
            if (params.detailed_view) activeFilterList.push('Detailed View');

            if (activeFilterList.length > 0) {
                filterSummary.textContent = activeFilterList.join(', ');
                activeFilters.style.display = 'block';
            } else {
                activeFilters.style.display = 'none';
            }

            try {
                const response = await fetch('/run_dashboard', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json',
                    },
                    body: JSON.stringify(params)
                });

                const data = await response.json();

                if (data.success) {
                    // Reload the page to show new data
                    window.location.reload();
                } else {
                    alert('Error: ' + data.error);
                }
            } catch (error) {
                alert('Error running dashboard: ' + error.message);
            } finally {
                loading.style.display = 'none';
                content.style.display = 'block';
            }
        }
    </script>
</body>
</html>
"""

@app.route('/')
def index():
    global dashboard
    if dashboard is None:
        dashboard = R2RDashboard()

    return render_template_string(HTML_TEMPLATE,
                                dashboard=dashboard,
                                company_code=dashboard.company_code,
                                fiscal_year=dashboard.fiscal_year,
                                period=dashboard.period,
                                currency=dashboard.currency,
                                trial_balance=dashboard.trial_balance,
                                total_debit=sum(item['dmbtr_dr'] for item in dashboard.trial_balance) if dashboard.trial_balance else 0,
                                total_credit=sum(item['dmbtr_cr'] for item in dashboard.trial_balance) if dashboard.trial_balance else 0,
                                alerts=sum(1 for item in dashboard.trial_balance if item['alert']) if dashboard.trial_balance else 0,
                                ar_total=sum(item['amt_total'] for item in dashboard.ar_aging) if dashboard.ar_aging else 0,
                                ap_total=sum(item['amt_total'] for item in dashboard.ap_aging) if dashboard.ap_aging else 0,
                                ar_overdue=sum(1 for item in dashboard.ar_aging if item['days_due'] > 30) if dashboard.ar_aging else 0,
                                ap_overdue=sum(1 for item in dashboard.ap_aging if item['days_due'] > 30) if dashboard.ap_aging else 0,
                                complete=sum(1 for item in dashboard.checklist if item['status'] == 'COMPLETE') if dashboard.checklist else 0,
                                total=len(dashboard.checklist) if dashboard.checklist else 0,
                                ar_aging=dashboard.ar_aging,
                                ap_aging=dashboard.ap_aging,
                                reconciliation=dashboard.reconciliation,
                                checklist=dashboard.checklist)

@app.route('/run_dashboard', methods=['POST'])
def run_dashboard():
    global dashboard
    try:
        data = request.get_json()

        if dashboard is None:
            dashboard = R2RDashboard()

        # Update dashboard parameters with new options
        dashboard.fiscal_year = data.get('fiscal_year', datetime.now().year)
        dashboard.period = data.get('period', datetime.now().month)
        dashboard.report_type = data.get('report_type', 'summary')
        dashboard.business_area = data.get('business_area', '')
        dashboard.cost_center = data.get('cost_center', '')
        dashboard.account_from = data.get('account_from', '')
        dashboard.account_to = data.get('account_to', '')
        dashboard.doc_type = data.get('doc_type', '')
        dashboard.date_from = data.get('date_from', '')
        dashboard.date_to = data.get('date_to', '')
        dashboard.output_format = data.get('output_format', 'html')
        dashboard.amount_min = data.get('amount_min')
        dashboard.amount_max = data.get('amount_max')
        dashboard.group_by = data.get('group_by', 'none')
        dashboard.include_zero = data.get('include_zero', True)
        dashboard.show_alerts_only = data.get('show_alerts_only', False)
        dashboard.detailed_view = data.get('detailed_view', False)

        if not dashboard.validate_inputs():
            return jsonify({'success': False, 'error': 'Invalid inputs'})

        dashboard.fetch_trial_balance()
        dashboard.fetch_ar_aging()
        dashboard.fetch_ap_aging()
        dashboard.fetch_reconciliation_status()
        dashboard.build_checklist()

        # Handle different output formats
        if dashboard.output_format == 'json':
            return jsonify({
                'success': True,
                'data': {
                    'trial_balance': dashboard.trial_balance,
                    'ar_aging': dashboard.ar_aging,
                    'ap_aging': dashboard.ap_aging,
                    'reconciliation': dashboard.reconciliation,
                    'checklist': dashboard.checklist
                }
            })
        elif dashboard.output_format == 'csv':
            # For CSV, we'll return JSON with CSV data for now
            # In a real implementation, you'd generate actual CSV files
            return jsonify({
                'success': True,
                'message': 'CSV export would be generated here',
                'data': {
                    'trial_balance': dashboard.trial_balance,
                    'ar_aging': dashboard.ar_aging,
                    'ap_aging': dashboard.ap_aging,
                    'reconciliation': dashboard.reconciliation,
                    'checklist': dashboard.checklist
                }
            })

        return jsonify({'success': True})

    except Exception as e:
        return jsonify({'success': False, 'error': str(e)})

if __name__ == '__main__':
    print("Starting R2R Dashboard Web Interface...")
    print("Open your browser to http://localhost:5000")
    app.run(debug=True, host='0.0.0.0', port=5000)