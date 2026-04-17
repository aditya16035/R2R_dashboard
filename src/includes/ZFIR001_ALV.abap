" === File: ZFIR001_ALV (Include) ===

*-----------------------------------------------------------------------
* FORM: DISPLAY_DASHBOARD
* Main display coordinator — shows tabbed ALV
*-----------------------------------------------------------------------
FORM display_dashboard.

  " For a tabbed dashboard, use CL_GUI_DOCKING_CONTAINER + CL_GUI_TABSTRIP
  " For simple single-screen, call ALV for Trial Balance by default

  CASE p_view.
    WHEN '1'.   " Trial Balance
      PERFORM display_trial_balance.
    WHEN '2'.   " AR Aging
      PERFORM display_ar_aging.
    WHEN '3'.   " AP Aging
      PERFORM display_ap_aging.
    WHEN '4'.   " Reconciliation Status
      PERFORM display_recon_status.
    WHEN '5'.   " Period Close Checklist
      PERFORM display_checklist.
    WHEN OTHERS.
      PERFORM display_trial_balance.   " Default
  ENDCASE.

ENDFORM.

*-----------------------------------------------------------------------
* FORM: DISPLAY_TRIAL_BALANCE
* ALV Grid for Trial Balance
*-----------------------------------------------------------------------
FORM display_trial_balance.

  CLEAR: lt_fieldcat, ls_layout.

  " --- Build Field Catalog ---
  PERFORM add_fieldcat USING 'SAKNR'     'GL Account'       'SAKNR'  10 ' ' ' '.
  PERFORM add_fieldcat USING 'TXT50'     'Description'      ' '      30 ' ' ' '.
  PERFORM add_fieldcat USING 'KOSTL'     'Cost Center'      'KOSTL'  10 ' ' ' '.
  PERFORM add_fieldcat USING 'PRCTR'     'Profit Center'    'PRCTR'  10 ' ' ' '.
  PERFORM add_fieldcat USING 'DMBTR_DR'  'Debit'            ' '      15 'X' 'X'.
  PERFORM add_fieldcat USING 'DMBTR_CR'  'Credit'           ' '      15 'X' 'X'.
  PERFORM add_fieldcat USING 'DMBTR_BAL' 'Balance'          ' '      15 'X' 'X'.
  PERFORM add_fieldcat USING 'DMBTR_PRV' 'Prev Period'      ' '      15 'X' 'X'.
  PERFORM add_fieldcat USING 'VAR_PCT'   'Var %'            ' '       8 'X' ' '.
  PERFORM add_fieldcat USING 'ALERT'     'Alert'            ' '       5 ' ' ' '.

  " --- Layout ---
  ls_layout-zebra           = 'X'.
  ls_layout-colwidth_optimize = 'X'.
  ls_layout-info_fieldname  = 'ALERT'.   " Use ALERT field for row coloring
  gv_title = 'Trial Balance | Company: ABCD | Oct 2024'.

  " --- ALV Call ---
  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
    EXPORTING
      i_callback_program = sy-repid
      i_grid_title       = gv_title
      it_fieldcat        = lt_fieldcat
      is_layout          = ls_layout
      i_save             = 'A'
    TABLES
      t_outtab           = lt_tb_data
    EXCEPTIONS
      program_error      = 1
      OTHERS             = 2.

  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

ENDFORM.

*-----------------------------------------------------------------------
* FORM: DISPLAY_AR_AGING
* ALV for AR Aging Report
*-----------------------------------------------------------------------
FORM display_ar_aging.

  CLEAR: lt_fieldcat, ls_layout.

  PERFORM add_fieldcat USING 'PARTY_ID'  'Customer'         'KUNNR'  10 ' ' ' '.
  PERFORM add_fieldcat USING 'NAME1'     'Name'             ' '      25 ' ' ' '.
  PERFORM add_fieldcat USING 'BELNR'     'Invoice No'       'BELNR'  10 ' ' ' '.
  PERFORM add_fieldcat USING 'BLDAT'     'Invoice Date'     ' '      10 ' ' ' '.
  PERFORM add_fieldcat USING 'FAEDT'     'Due Date'         ' '      10 ' ' ' '.
  PERFORM add_fieldcat USING 'DAYS_DUE'  'Days Due'         ' '       8 ' ' ' '.
  PERFORM add_fieldcat USING 'AMT_CURR'  'Current (0-30)'   ' '      15 'X' 'X'.
  PERFORM add_fieldcat USING 'AMT_30'    '31-60 Days'       ' '      15 'X' 'X'.
  PERFORM add_fieldcat USING 'AMT_60'    '61-90 Days'       ' '      15 'X' 'X'.
  PERFORM add_fieldcat USING 'AMT_90P'   '90+ Days'         ' '      15 'X' 'X'.
  PERFORM add_fieldcat USING 'AMT_TOTAL' 'Total'            ' '      15 'X' 'X'.
  PERFORM add_fieldcat USING 'RISK'      'High Risk'        ' '       8 ' ' ' '.

  ls_layout-zebra             = 'X'.
  ls_layout-colwidth_optimize = 'X'.
  gv_title = 'AR Aging Report | ABCD | Oct 2024'.

  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
    EXPORTING
      i_callback_program = sy-repid
      i_grid_title       = gv_title
      it_fieldcat        = lt_fieldcat
      is_layout          = ls_layout
      i_save             = 'A'
    TABLES
      t_outtab           = lt_aging_ar
    EXCEPTIONS
      OTHERS             = 1.

ENDFORM.

*-----------------------------------------------------------------------
* FORM: DISPLAY_AP_AGING
* ALV for AP Aging Report
*-----------------------------------------------------------------------
FORM display_ap_aging.

  CLEAR: lt_fieldcat, ls_layout.

  PERFORM add_fieldcat USING 'PARTY_ID'  'Vendor'           'LIFNR'  10 ' ' ' '.
  PERFORM add_fieldcat USING 'NAME1'     'Name'             ' '      25 ' ' ' '.
  PERFORM add_fieldcat USING 'BELNR'     'Invoice No'       'BELNR'  10 ' ' ' '.
  PERFORM add_fieldcat USING 'BLDAT'     'Invoice Date'     ' '      10 ' ' ' '.
  PERFORM add_fieldcat USING 'FAEDT'     'Due Date'         ' '      10 ' ' ' '.
  PERFORM add_fieldcat USING 'DAYS_DUE'  'Days Due'         ' '       8 ' ' ' '.
  PERFORM add_fieldcat USING 'AMT_CURR'  'Current (0-30)'   ' '      15 'X' 'X'.
  PERFORM add_fieldcat USING 'AMT_30'    '31-60 Days'       ' '      15 'X' 'X'.
  PERFORM add_fieldcat USING 'AMT_60'    '61-90 Days'       ' '      15 'X' 'X'.
  PERFORM add_fieldcat USING 'AMT_90P'   '90+ Days'         ' '      15 'X' 'X'.
  PERFORM add_fieldcat USING 'AMT_TOTAL' 'Total'            ' '      15 'X' 'X'.
  PERFORM add_fieldcat USING 'RISK'      'High Risk'        ' '       8 ' ' ' '.

  ls_layout-zebra             = 'X'.
  ls_layout-colwidth_optimize = 'X'.
  gv_title = 'AP Aging Report | ABCD | Oct 2024'.

  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
    EXPORTING
      i_callback_program = sy-repid
      i_grid_title       = gv_title
      it_fieldcat        = lt_fieldcat
      is_layout          = ls_layout
      i_save             = 'A'
    TABLES
      t_outtab           = lt_aging_ap
    EXCEPTIONS
      OTHERS             = 1.

ENDFORM.

*-----------------------------------------------------------------------
* FORM: DISPLAY_RECON_STATUS
* ALV for Reconciliation Status
*-----------------------------------------------------------------------
FORM display_recon_status.

  CLEAR: lt_fieldcat, ls_layout.

  PERFORM add_fieldcat USING 'RECON_TYPE' 'Type'          ' '  15 ' ' ' '.
  PERFORM add_fieldcat USING 'DESCR'      'Description'   ' '  40 ' ' ' '.
  PERFORM add_fieldcat USING 'GL_BAL'     'GL Balance'    ' '  15 'X' 'X'.
  PERFORM add_fieldcat USING 'EXT_BAL'    'Ext Balance'   ' '  15 'X' 'X'.
  PERFORM add_fieldcat USING 'DIFF'       'Difference'    ' '  15 'X' 'X'.
  PERFORM add_fieldcat USING 'STATUS'     'Status'        ' '  12 ' ' ' '.
  PERFORM add_fieldcat USING 'DONE_BY'    'Completed By'  ' '  12 ' ' ' '.
  PERFORM add_fieldcat USING 'DONE_ON'    'Date'          ' '  10 ' ' ' '.

  ls_layout-zebra             = 'X'.
  ls_layout-colwidth_optimize = 'X'.
  gv_title = 'Reconciliation Status | ABCD | Oct 2024'.

  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
    EXPORTING
      i_callback_program = sy-repid
      i_grid_title       = gv_title
      it_fieldcat        = lt_fieldcat
      is_layout          = ls_layout
      i_save             = 'A'
    TABLES
      t_outtab           = lt_recon
    EXCEPTIONS
      OTHERS             = 1.

ENDFORM.

*-----------------------------------------------------------------------
* FORM: DISPLAY_CHECKLIST
* ALV for Period Close Checklist
*-----------------------------------------------------------------------
FORM display_checklist.

  CLEAR: lt_fieldcat, ls_layout.

  PERFORM add_fieldcat USING 'STEP_NO'   'Step'          ' '   5 ' ' ' '.
  PERFORM add_fieldcat USING 'CATEGORY'  'Category'      ' '  12 ' ' ' '.
  PERFORM add_fieldcat USING 'TASK'      'Task'          ' '  60 ' ' ' '.
  PERFORM add_fieldcat USING 'STATUS'    'Status'        ' '  15 ' ' ' '.
  PERFORM add_fieldcat USING 'RESP_USER' 'Responsible'   ' '  12 ' ' ' '.
  PERFORM add_fieldcat USING 'DUE_DATE'  'Due Date'      ' '  10 ' ' ' '.
  PERFORM add_fieldcat USING 'DONE_DATE' 'Done Date'     ' '  10 ' ' ' '.
  PERFORM add_fieldcat USING 'REMARKS'   'Remarks'       ' '  50 ' ' ' '.

  ls_layout-zebra             = 'X'.
  ls_layout-colwidth_optimize = 'X'.
  gv_title = 'Period Close Checklist | ABCD | Oct 2024'.

  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
    EXPORTING
      i_callback_program = sy-repid
      i_grid_title       = gv_title
      it_fieldcat        = lt_fieldcat
      is_layout          = ls_layout
      i_save             = 'A'
    TABLES
      t_outtab           = lt_checklist
    EXCEPTIONS
      OTHERS             = 1.

ENDFORM.

*-----------------------------------------------------------------------
* FORM: ADD_FIELDCAT
* Generic helper to add a field to field catalog
*-----------------------------------------------------------------------
FORM add_fieldcat USING pv_fieldname TYPE lvc_fname
                        pv_seltext   TYPE lvc_txt_m
                        pv_ref_field TYPE lvc_fname
                        pv_outputlen TYPE lvc_outlen
                        pv_do_sum    TYPE char1
                        pv_no_zero   TYPE char1.

  CLEAR ls_fieldcat.
  ls_fieldcat-fieldname = pv_fieldname.
  ls_fieldcat-seltext_m = pv_seltext.
  ls_fieldcat-outputlen = pv_outputlen.

  IF pv_ref_field IS NOT INITIAL.
    ls_fieldcat-ref_fieldname = pv_ref_field.
  ENDIF.

  IF pv_do_sum = 'X'.
    ls_fieldcat-do_sum = 'X'.
  ENDIF.

  IF pv_no_zero = 'X'.
    ls_fieldcat-no_zero = 'X'.
  ENDIF.

  APPEND ls_fieldcat TO lt_fieldcat.

ENDFORM.