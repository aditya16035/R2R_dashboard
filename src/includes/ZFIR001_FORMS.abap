" === File: ZFIR001_FORMS (Include) ===

*-----------------------------------------------------------------------
* FORM: INIT_DEFAULTS
* Set default values on selection screen
*-----------------------------------------------------------------------
FORM init_defaults.
  p_bukrs = gc_bukrs.
  p_gjahr = sy-datum(4).    " Current year
  p_monat = sy-datum+4(2).  " Current month
  p_waers = gc_waers.
  p_var   = gc_var_thr.
ENDFORM.

*-----------------------------------------------------------------------
* FORM: VALIDATE_INPUTS
* Validate all selection screen inputs
*-----------------------------------------------------------------------
FORM validate_inputs.
  " Validate company code exists
  SELECT SINGLE bukrs INTO @DATA(lv_bukrs)
    FROM t001
    WHERE bukrs = @p_bukrs.

  IF sy-subrc <> 0.
    MESSAGE e001(zfir_msg) WITH p_bukrs.  " Company code & not found
    STOP.
  ENDIF.

  " Validate fiscal year
  IF p_gjahr < 2000 OR p_gjahr > 2099.
    MESSAGE e002(zfir_msg).
    STOP.
  ENDIF.

  " Validate period (1-16 for SAP special periods)
  IF p_monat < 1 OR p_monat > 16.
    MESSAGE e003(zfir_msg).
    STOP.
  ENDIF.
ENDFORM.

*-----------------------------------------------------------------------
* FORM: FETCH_ALL_DATA
* Master fetch routine — calls all sub-fetches
*-----------------------------------------------------------------------
FORM fetch_all_data.
  PERFORM fetch_trial_balance.
  PERFORM fetch_ar_aging.
  PERFORM fetch_ap_aging.
  PERFORM fetch_recon_status.
  PERFORM build_checklist.
ENDFORM.

*-----------------------------------------------------------------------
* FORM: FETCH_TRIAL_BALANCE
* Fetch GL balances from BSIS/BSAS for the selected period
*-----------------------------------------------------------------------
FORM fetch_trial_balance.

  DATA: lt_bsis  TYPE TABLE OF bsis,
        lt_bsas  TYPE TABLE OF bsas,
        wa_bsis  TYPE bsis,
        wa_bsas  TYPE bsas.

  CLEAR lt_tb_data.

  " Fetch open GL items
  SELECT bukrs saknr kostl prctr dmbtr shkzg waers
    INTO TABLE @DATA(lt_gl_open)
    FROM bsis
    WHERE bukrs = @p_bukrs
      AND gjahr = @p_gjahr
      AND monat = @p_monat.

  " Fetch cleared GL items for same period
  SELECT bukrs saknr kostl prctr dmbtr shkzg waers
    INTO TABLE @DATA(lt_gl_clear)
    FROM bsas
    WHERE bukrs = @p_bukrs
      AND gjahr = @p_gjahr
      AND monat = @p_monat.

  " Get GL Account descriptions
  SELECT saknr txt50
    INTO TABLE @DATA(lt_skat)
    FROM skat
    WHERE spras = @sy-langu
      AND ktopl = 'ABCD'.   " Chart of Accounts for ABCD

  " Combine open + cleared into trial balance
  " Process open items
  LOOP AT lt_gl_open INTO DATA(wa_open).
    READ TABLE lt_tb_data INTO wa_tb WITH KEY saknr = wa_open-saknr.
    IF sy-subrc <> 0.
      CLEAR wa_tb.
      wa_tb-bukrs = wa_open-bukrs.
      wa_tb-saknr = wa_open-saknr.
      wa_tb-kostl = wa_open-kostl.
      wa_tb-prctr = wa_open-prctr.
      wa_tb-waers = wa_open-waers.

      " Get description
      READ TABLE lt_skat INTO DATA(wa_skat) WITH KEY saknr = wa_open-saknr.
      IF sy-subrc = 0.
        wa_tb-txt50 = wa_skat-txt50.
      ENDIF.

      IF wa_open-shkzg = 'S'.
        wa_tb-dmbtr_dr = wa_open-dmbtr.
      ELSE.
        wa_tb-dmbtr_cr = wa_open-dmbtr.
      ENDIF.

      APPEND wa_tb TO lt_tb_data.
    ELSE.
      IF wa_open-shkzg = 'S'.
        wa_tb-dmbtr_dr = wa_tb-dmbtr_dr + wa_open-dmbtr.
      ELSE.
        wa_tb-dmbtr_cr = wa_tb-dmbtr_cr + wa_open-dmbtr.
      ENDIF.
      MODIFY lt_tb_data FROM wa_tb.
    ENDIF.
  ENDLOOP.

  " Calculate net balance and flag alerts
  LOOP AT lt_tb_data INTO wa_tb.
    wa_tb-dmbtr_bal = wa_tb-dmbtr_dr - wa_tb-dmbtr_cr.

    " Calculate variance vs previous period (p_monat - 1)
    " (In real implementation, fetch previous period data separately)
    IF wa_tb-dmbtr_prv <> 0.
      wa_tb-dmbtr_var = wa_tb-dmbtr_bal - wa_tb-dmbtr_prv.
      wa_tb-var_pct   = ( wa_tb-dmbtr_var / wa_tb-dmbtr_prv ) * 100.
    ENDIF.

    " Flag if variance > threshold
    IF abs( wa_tb-var_pct ) > p_var.
      wa_tb-alert = 'X'.
    ENDIF.

    MODIFY lt_tb_data FROM wa_tb.
  ENDLOOP.

  DESCRIBE TABLE lt_tb_data LINES gv_lines.
  WRITE: / 'Trial Balance records fetched:', gv_lines.

ENDFORM.

*-----------------------------------------------------------------------
* FORM: FETCH_AR_AGING
* Fetch open AR items and bucket by aging
*-----------------------------------------------------------------------
FORM fetch_ar_aging.

  DATA: lv_days TYPE i.

  CLEAR lt_aging_ar.

  " Fetch open customer items
  SELECT kunnr belnr gjahr bldat faedt dmbtr waers bukrs
    INTO TABLE @DATA(lt_ar_open)
    FROM bsid
    WHERE bukrs = @p_bukrs
      AND gjahr = @p_gjahr.

  " Get customer names
  SELECT kunnr name1
    INTO TABLE @DATA(lt_kna1)
    FROM kna1.

  LOOP AT lt_ar_open INTO DATA(wa_ar).
    CLEAR wa_aging.
    wa_aging-bukrs    = wa_ar-bukrs.
    wa_aging-party_id = wa_ar-kunnr.
    wa_aging-belnr    = wa_ar-belnr.
    wa_aging-bldat    = wa_ar-bldat.
    wa_aging-waers    = wa_ar-waers.
    wa_aging-amt_total = wa_ar-dmbtr.

    " Calculate due date (use invoice date if no due date)
    IF wa_ar-faedt IS INITIAL.
      wa_aging-faedt = wa_ar-bldat.
    ELSE.
      wa_aging-faedt = wa_ar-faedt.
    ENDIF.

    " Days outstanding as of period end date
    " Set period end date based on p_monat
    DATA(lv_period_end) = p_gjahr && p_monat && '30'.  " Simplified
    lv_days = sy-datum - wa_aging-faedt.
    wa_aging-days_due = lv_days.

    " Bucket the amounts
    CASE lv_days.
      WHEN 0.
        wa_aging-amt_curr = wa_ar-dmbtr.
      WHEN 1 TO 30.
        wa_aging-amt_curr = wa_ar-dmbtr.
      WHEN 31 TO 60.
        wa_aging-amt_30 = wa_ar-dmbtr.
      WHEN 61 TO 90.
        wa_aging-amt_60 = wa_ar-dmbtr.
      WHEN OTHERS.
        wa_aging-amt_90p = wa_ar-dmbtr.
        wa_aging-risk    = 'X'.    " Flag as high risk
    ENDCASE.

    " Get customer name
    READ TABLE lt_kna1 INTO DATA(wa_kna1) WITH KEY kunnr = wa_ar-kunnr.
    IF sy-subrc = 0.
      wa_aging-name1 = wa_kna1-name1.
    ENDIF.

    APPEND wa_aging TO lt_aging_ar.
  ENDLOOP.

ENDFORM.

*-----------------------------------------------------------------------
* FORM: FETCH_AP_AGING
* Fetch open AP items and bucket by aging (vendor payables)
*-----------------------------------------------------------------------
FORM fetch_ap_aging.

  CLEAR lt_aging_ap.

  " Fetch open vendor items
  SELECT lifnr belnr gjahr bldat faedt dmbtr waers bukrs
    INTO TABLE @DATA(lt_ap_open)
    FROM bsik
    WHERE bukrs = @p_bukrs
      AND gjahr = @p_gjahr.

  " Get vendor names
  SELECT lifnr name1
    INTO TABLE @DATA(lt_lfa1)
    FROM lfa1.

  LOOP AT lt_ap_open INTO DATA(wa_ap).
    CLEAR wa_aging.
    wa_aging-bukrs     = wa_ap-bukrs.
    wa_aging-party_id  = wa_ap-lifnr.
    wa_aging-belnr     = wa_ap-belnr.
    wa_aging-bldat     = wa_ap-bldat.
    wa_aging-waers     = wa_ap-waers.
    wa_aging-amt_total = wa_ap-dmbtr.

    IF wa_ap-faedt IS INITIAL.
      wa_aging-faedt = wa_ap-bldat.
    ELSE.
      wa_aging-faedt = wa_ap-faedt.
    ENDIF.

    DATA(lv_ap_days) = sy-datum - wa_aging-faedt.
    wa_aging-days_due = lv_ap_days.

    CASE lv_ap_days.
      WHEN 0 TO 30.
        wa_aging-amt_curr = wa_ap-dmbtr.
      WHEN 31 TO 60.
        wa_aging-amt_30 = wa_ap-dmbtr.
      WHEN 61 TO 90.
        wa_aging-amt_60 = wa_ap-dmbtr.
      WHEN OTHERS.
        wa_aging-amt_90p = wa_ap-dmbtr.
        wa_aging-risk    = 'X'.
    ENDCASE.

    READ TABLE lt_lfa1 INTO DATA(wa_lfa1) WITH KEY lifnr = wa_ap-lifnr.
    IF sy-subrc = 0.
      wa_aging-name1 = wa_lfa1-name1.
    ENDIF.

    APPEND wa_aging TO lt_aging_ap.
  ENDLOOP.

ENDFORM.

*-----------------------------------------------------------------------
* FORM: FETCH_RECON_STATUS
* Build reconciliation status table
*-----------------------------------------------------------------------
FORM fetch_recon_status.

  CLEAR lt_recon.

  " --- 1. Bank Reconciliation ---
  CLEAR wa_recon.
  wa_recon-recon_type = 'BANK'.
  wa_recon-descr      = 'Cash GL 100000 vs Bank Statement'.
  wa_recon-waers      = p_waers.

  " Get GL balance for account 100000
  SELECT SUM( dmbtr ) INTO @wa_recon-gl_bal
    FROM bsis
    WHERE bukrs = @p_bukrs
      AND saknr = '100000'
      AND gjahr = @p_gjahr
      AND monat = @p_monat.

  " In real scenario: fetch bank statement balance via FEBAN or external file
  " For demo, simulate a slight difference
  wa_recon-ext_bal = wa_recon-gl_bal.    " Replace with actual bank balance
  wa_recon-diff    = wa_recon-gl_bal - wa_recon-ext_bal.

  IF wa_recon-diff = 0.
    wa_recon-status = 'BALANCED'.
  ELSE.
    wa_recon-status = 'OPEN'.
  ENDIF.

  APPEND wa_recon TO lt_recon.

  " --- 2. AR Reconciliation ---
  CLEAR wa_recon.
  wa_recon-recon_type = 'AR'.
  wa_recon-descr      = 'AR GL 110000 vs Customer Ledger'.
  wa_recon-waers      = p_waers.

  SELECT SUM( dmbtr ) INTO @wa_recon-gl_bal
    FROM bsis
    WHERE bukrs = @p_bukrs
      AND saknr = '110000'
      AND gjahr = @p_gjahr
      AND monat = @p_monat.

  SELECT SUM( dmbtr ) INTO @wa_recon-ext_bal
    FROM bsid
    WHERE bukrs = @p_bukrs
      AND gjahr = @p_gjahr.

  wa_recon-diff = wa_recon-gl_bal - wa_recon-ext_bal.
  IF wa_recon-diff = 0.
    wa_recon-status = 'BALANCED'.
  ELSE.
    wa_recon-status = 'OPEN'.
  ENDIF.

  APPEND wa_recon TO lt_recon.

  " --- 3. AP Reconciliation ---
  CLEAR wa_recon.
  wa_recon-recon_type = 'AP'.
  wa_recon-descr      = 'AP GL 200000 vs Vendor Ledger'.
  wa_recon-waers      = p_waers.

  SELECT SUM( dmbtr ) INTO @wa_recon-gl_bal
    FROM bsis
    WHERE bukrs = @p_bukrs
      AND saknr = '200000'
      AND gjahr = @p_gjahr
      AND monat = @p_monat.

  SELECT SUM( dmbtr ) INTO @wa_recon-ext_bal
    FROM bsik
    WHERE bukrs = @p_bukrs
      AND gjahr = @p_gjahr.

  wa_recon-diff = wa_recon-gl_bal - wa_recon-ext_bal.
  IF wa_recon-diff = 0.
    wa_recon-status = 'BALANCED'.
  ELSE.
    wa_recon-status = 'OPEN'.
  ENDIF.

  APPEND wa_recon TO lt_recon.

  " --- 4. Inventory Reconciliation ---
  CLEAR wa_recon.
  wa_recon-recon_type = 'INVENTORY'.
  wa_recon-descr      = 'Inventory GL 120000 vs MM Valuation'.
  wa_recon-waers      = p_waers.
  wa_recon-status     = 'BALANCED'.   " Simplified for demo
  APPEND wa_recon TO lt_recon.

ENDFORM.

*-----------------------------------------------------------------------
* FORM: BUILD_CHECKLIST
* Build Period Close Checklist items
*-----------------------------------------------------------------------
FORM build_checklist.

  CLEAR lt_checklist.

  " Task list for Month-End Close
  DATA(lt_tasks) = VALUE TABLE OF ty_checklist(
    ( step_no = 1  category = 'RECON'   task = 'Complete Bank Reconciliation GL 100000'       status = 'PENDING' due_date = sy-datum )
    ( step_no = 2  category = 'RECON'   task = 'Reconcile AR Subledger to GL 110000'          status = 'PENDING' due_date = sy-datum )
    ( step_no = 3  category = 'RECON'   task = 'Reconcile AP Subledger to GL 200000'          status = 'PENDING' due_date = sy-datum )
    ( step_no = 4  category = 'RECON'   task = 'Inventory GL vs MM Valuation'                 status = 'PENDING' due_date = sy-datum )
    ( step_no = 5  category = 'ACCRUAL' task = 'Post Personnel Cost Accruals (GL 600000)'     status = 'PENDING' due_date = sy-datum )
    ( step_no = 6  category = 'ACCRUAL' task = 'Post Depreciation Run (GL 610000)'            status = 'PENDING' due_date = sy-datum )
    ( step_no = 7  category = 'ACCRUAL' task = 'Post Other Operating Expense Accruals'        status = 'PENDING' due_date = sy-datum )
    ( step_no = 8  category = 'ACCRUAL' task = 'Reverse Prior Month Accruals if applicable'   status = 'PENDING' due_date = sy-datum )
    ( step_no = 9  category = 'CLOSE'   task = 'Run GR/IR Clearing (MRBR)'                   status = 'PENDING' due_date = sy-datum )
    ( step_no = 10 category = 'CLOSE'   task = 'Run Foreign Currency Valuation (FAGL_FC_VAL)' status = 'PENDING' due_date = sy-datum )
    ( step_no = 11 category = 'CLOSE'   task = 'Cost Center Allocations (KSU5 / KSV5)'       status = 'PENDING' due_date = sy-datum )
    ( step_no = 12 category = 'CLOSE'   task = 'Lock Prior Period (OB52)'                     status = 'PENDING' due_date = sy-datum )
    ( step_no = 13 category = 'REPORT'  task = 'Generate Trial Balance'                       status = 'PENDING' due_date = sy-datum )
    ( step_no = 14 category = 'REPORT'  task = 'Generate P&L Statement'                      status = 'PENDING' due_date = sy-datum )
    ( step_no = 15 category = 'REPORT'  task = 'Generate Balance Sheet'                      status = 'PENDING' due_date = sy-datum )
    ( step_no = 16 category = 'SUBMIT'  task = 'Submit financials to Management'              status = 'PENDING' due_date = sy-datum )
  ).

  lt_checklist = lt_tasks.

  " Mark items as COMPLETE if reconciliation balanced
  LOOP AT lt_checklist INTO wa_check.
    CASE wa_check-category.
      WHEN 'RECON'.
        READ TABLE lt_recon INTO wa_recon WITH KEY recon_type =
          SWITCH #( wa_check-step_no
            WHEN 1 THEN 'BANK'
            WHEN 2 THEN 'AR'
            WHEN 3 THEN 'AP'
            WHEN 4 THEN 'INVENTORY' ).
        IF sy-subrc = 0 AND wa_recon-status = 'BALANCED'.
          wa_check-status    = 'COMPLETE'.
          wa_check-done_on   = sy-datum.
          wa_check-resp_user = sy-uname.
          MODIFY lt_checklist FROM wa_check.
        ENDIF.
    ENDCASE.
  ENDLOOP.

ENDFORM.

*-----------------------------------------------------------------------
* FORM: PROCESS_ALL_DATA
* Any post-fetch processing / enrichments
*-----------------------------------------------------------------------
FORM process_all_data.
  " Sort Trial Balance by GL account
  SORT lt_tb_data BY saknr ASCENDING.

  " Sort AR aging by days_due descending (most overdue first)
  SORT lt_aging_ar BY days_due DESCENDING.

  " Sort AP aging by days_due descending
  SORT lt_aging_ap BY days_due DESCENDING.
ENDFORM.

*-----------------------------------------------------------------------
* FORM: CALC_INCOME_STATEMENT
* Derive P&L summary from Trial Balance data
*-----------------------------------------------------------------------
FORM calc_income_statement USING it_tb TYPE TABLE
                           CHANGING cv_revenue  TYPE dmbtr
                                    cv_cogs     TYPE dmbtr
                                    cv_gross    TYPE dmbtr
                                    cv_opex     TYPE dmbtr
                                    cv_opincome TYPE dmbtr
                                    cv_other    TYPE dmbtr
                                    cv_net      TYPE dmbtr.

  CLEAR: cv_revenue, cv_cogs, cv_gross, cv_opex, cv_opincome, cv_other, cv_net.

  LOOP AT it_tb INTO DATA(wa_line).
    CASE wa_line-saknr.
      WHEN '400000' OR '410000'.    " Revenue accounts
        cv_revenue = cv_revenue + wa_line-dmbtr_bal.
      WHEN '500000'.                " COGS
        cv_cogs = cv_cogs + wa_line-dmbtr_bal.
      WHEN '600000' OR '610000' OR '700000'.  " Operating expenses
        cv_opex = cv_opex + wa_line-dmbtr_bal.
      WHEN '800000' OR '810000'.    " Other income/expense
        cv_other = cv_other + wa_line-dmbtr_bal.
    ENDCASE.
  ENDLOOP.

  cv_gross    = cv_revenue - cv_cogs.
  cv_opincome = cv_gross - cv_opex.
  cv_net      = cv_opincome + cv_other.

ENDFORM.

*-----------------------------------------------------------------------
* FORM: CLEANUP
* Final cleanup
*-----------------------------------------------------------------------
FORM cleanup.
  FREE: lt_tb_data, lt_aging_ar, lt_aging_ap, lt_recon, lt_checklist.
ENDFORM.