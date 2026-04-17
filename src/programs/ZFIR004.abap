*-----------------------------------------------------------------------
* Program      : ZFIR004
* T-Code       : ZFIR004
* Description  : Bank Reconciliation Report
*-----------------------------------------------------------------------

REPORT zfir004 TITLE 'R2R Bank Reconciliation - ABCD'.

TABLES: bsis, bsas.

TYPES: BEGIN OF ty_bank_recon,
  item_type   TYPE char30,   " GL ITEM / BANK ITEM / RECONCILING ITEM
  description TYPE char60,
  ref_doc     TYPE char20,
  post_date   TYPE sydatum,
  amount      TYPE dmbtr,
  status      TYPE char15,   " MATCHED / OUTSTANDING
  waers       TYPE waers,
END OF ty_bank_recon.

DATA: lt_recon_lines TYPE TABLE OF ty_bank_recon,
      wa_recon_line  TYPE ty_bank_recon,
      lv_gl_balance  TYPE dmbtr,
      lv_bank_bal    TYPE dmbtr,
      lv_difference  TYPE dmbtr.

SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE TEXT-001.
  PARAMETERS: p_bukrs TYPE bukrs  DEFAULT 'ABCD',
              p_gjahr TYPE gjahr  DEFAULT '2024',
              p_monat TYPE monat  DEFAULT '10',
              p_saknr TYPE saknr  DEFAULT '100000'.  " Cash GL
SELECTION-SCREEN END OF BLOCK b1.

START-OF-SELECTION.

  " Step 1: Get GL Balance
  SELECT SUM( dmbtr ) INTO lv_gl_balance
    FROM bsis
    WHERE bukrs = p_bukrs
      AND saknr = p_saknr
      AND gjahr = p_gjahr
      AND monat = p_monat.

  " Step 2: Simulate bank statement items (in real system, upload via FEBAN)
  " For demo, create manual entries
  wa_recon_line-item_type   = 'GL BALANCE'.
  wa_recon_line-description = 'GL Account 100000 - October 2024'.
  wa_recon_line-amount      = lv_gl_balance.
  wa_recon_line-status      = 'SYSTEM'.
  wa_recon_line-waers       = 'INR'.
  APPEND wa_recon_line TO lt_recon_lines.

  " Step 3: Deposits in Transit (manual entry for demo)
  CLEAR wa_recon_line.
  wa_recon_line-item_type   = 'RECONCILING ITEM'.
  wa_recon_line-description = 'Deposit in Transit - Customer Payment Oct 31'.
  wa_recon_line-post_date   = '20241031'.
  wa_recon_line-amount      = 50000.
  wa_recon_line-status      = 'OUTSTANDING'.
  wa_recon_line-waers       = 'INR'.
  APPEND wa_recon_line TO lt_recon_lines.

  " Step 4: Outstanding Checks
  CLEAR wa_recon_line.
  wa_recon_line-item_type   = 'RECONCILING ITEM'.
  wa_recon_line-description = 'Outstanding Check #101 - Vendor Payment'.
  wa_recon_line-post_date   = '20241028'.
  wa_recon_line-amount      = -50000.
  wa_recon_line-status      = 'OUTSTANDING'.
  wa_recon_line-waers       = 'INR'.
  APPEND wa_recon_line TO lt_recon_lines.

  " Step 5: Show ALV
  DATA: lt_fc TYPE slis_t_fieldcat_alv,
        ls_fc TYPE slis_fieldcat_alv,
        ls_ly TYPE slis_layout_alv.

  DEFINE fill_fc.
    CLEAR ls_fc.
    ls_fc-fieldname = &1.
    ls_fc-seltext_m = &2.
    ls_fc-outputlen = &3.
    APPEND ls_fc TO lt_fc.
  END-OF-DEFINITION.

  fill_fc: 'ITEM_TYPE'   'Type'         25,
           'DESCRIPTION' 'Description'  50,
           'REF_DOC'     'Reference'    20,
           'POST_DATE'   'Date'         10,
           'AMOUNT'      'Amount'       15,
           'STATUS'      'Status'       15.

  ls_ly-zebra = 'X'.
  ls_ly-colwidth_optimize = 'X'.

  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
    EXPORTING
      i_grid_title = 'Bank Reconciliation | GL 100000 | Oct 2024'
      it_fieldcat  = lt_fc
      is_layout    = ls_ly
    TABLES
      t_outtab     = lt_recon_lines.