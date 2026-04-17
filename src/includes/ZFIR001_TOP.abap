*-----------------------------------------------------------------------
* Program      : ZFIR001_TOP
* Description  : Global Data Declarations for R2R Dashboard
* Author       : [Your Name]
* Date         : October 2024
* Company Code : ABCD (ABC Distribution Ltd.)
*-----------------------------------------------------------------------

" --- Standard SAP Tables Referenced ---
TABLES: bseg,      " Accounting Document Segment
        bkpf,      " Accounting Document Header
        ska1,      " GL Account Master (Chart of Accounts)
        skat,      " GL Account Texts
        bsis,      " Open Items GL
        bsas,      " Cleared Items GL
        bsid,      " Open Items Customer
        bsad,      " Cleared Items Customer
        bsik,      " Open Items Vendor
        bsak,      " Cleared Items Vendor
        glpca,     " EC-PCA: Actual Line Items
        t001,      " Company Codes
        kna1,      " Customer Master
        lfa1.      " Vendor Master

" --- Custom Type Pool ---
TYPE-POOLS: slis.   " ALV Type Pool

" --- Type Definitions ---

" Trial Balance Line
TYPES: BEGIN OF ty_tb_line,
  bukrs     TYPE bukrs,          " Company Code
  saknr     TYPE saknr,          " GL Account
  txt50     TYPE txt50,          " Account Description
  kosar     TYPE kosar,          " Account Type
  kostl     TYPE kostl,          " Cost Center
  prctr     TYPE prctr,          " Profit Center
  dmbtr_dr  TYPE dmbtr,          " Debit Total
  dmbtr_cr  TYPE dmbtr,          " Credit Total
  dmbtr_bal TYPE dmbtr,          " Net Balance
  dmbtr_prv TYPE dmbtr,          " Previous Period
  dmbtr_var TYPE dmbtr,          " Variance
  var_pct   TYPE p_prznts,       " Variance %
  waers     TYPE waers,          " Currency
  alert     TYPE xfeld,          " Alert Flag
END OF ty_tb_line.

" AR/AP Aging Line
TYPES: BEGIN OF ty_aging,
  bukrs     TYPE bukrs,
  party_id  TYPE char10,         " Customer or Vendor ID
  name1     TYPE name1,
  belnr     TYPE belnr_d,        " Document Number
  bldat     TYPE bldat,          " Invoice Date
  faedt     TYPE faedt,          " Due Date
  days_due  TYPE i,              " Days Outstanding
  amt_curr  TYPE dmbtr,          " 0-30 Days
  amt_30    TYPE dmbtr,          " 31-60 Days
  amt_60    TYPE dmbtr,          " 61-90 Days
  amt_90p   TYPE dmbtr,          " 90+ Days
  amt_total TYPE dmbtr,          " Total
  waers     TYPE waers,
  risk      TYPE xfeld,          " High Risk Flag
END OF ty_aging.

" Reconciliation Status
TYPES: BEGIN OF ty_recon,
  recon_type TYPE char20,
  descr      TYPE char50,
  gl_bal     TYPE dmbtr,
  ext_bal    TYPE dmbtr,
  diff       TYPE dmbtr,
  status     TYPE char10,        " BALANCED / OPEN / N/A
  done_by    TYPE syuname,
  done_on    TYPE sydatum,
  waers      TYPE waers,
END OF ty_recon.

" Period Close Checklist
TYPES: BEGIN OF ty_checklist,
  step_no   TYPE i,
  category  TYPE char20,         " RECON / ACCRUAL / REPORT / SUBMIT
  task      TYPE char80,
  status    TYPE char15,         " COMPLETE / PENDING / IN PROGRESS
  resp_user TYPE syuname,
  due_date  TYPE sydatum,
  done_date TYPE sydatum,
  remarks   TYPE char100,
END OF ty_checklist.

" Internal Tables
DATA: lt_tb_data    TYPE TABLE OF ty_tb_line,
      lt_aging_ar   TYPE TABLE OF ty_aging,
      lt_aging_ap   TYPE TABLE OF ty_aging,
      lt_recon      TYPE TABLE OF ty_recon,
      lt_checklist  TYPE TABLE OF ty_checklist.

" Work Areas
DATA: wa_tb         TYPE ty_tb_line,
      wa_aging      TYPE ty_aging,
      wa_recon      TYPE ty_recon,
      wa_check      TYPE ty_checklist.

" ALV Structures
DATA: lt_fieldcat   TYPE slis_t_fieldcat_alv,
      ls_fieldcat   TYPE slis_fieldcat_alv,
      ls_layout     TYPE slis_layout_alv,
      lt_events     TYPE slis_t_event,
      ls_event      TYPE slis_alv_event,
      ls_sort       TYPE slis_sortinfo_alv,
      lt_sort       TYPE slis_t_sortinfo_alv.

" General Variables
DATA: gv_repid      TYPE syrepid,
      gv_title      TYPE lvc_title,
      gv_msg        TYPE string,
      gv_lines      TYPE i.

" Constants
CONSTANTS: gc_bukrs   TYPE bukrs   VALUE 'ABCD',
           gc_waers   TYPE waers   VALUE 'INR',
           gc_var_thr TYPE p_prznts VALUE '10.00',  " 10% variance threshold
           gc_age_thr TYPE i        VALUE 90.         " 90 days overdue = high risk