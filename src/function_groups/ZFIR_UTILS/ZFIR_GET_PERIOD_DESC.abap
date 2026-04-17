*-----------------------------------------------------------------------
* Function Module: ZFIR_GET_PERIOD_DESC
* Return user-friendly period description
*-----------------------------------------------------------------------
FUNCTION zfir_get_period_desc.
  *"-----------------------------------------------------------------------
  *"  Importing
  *"    VALUE(IV_MONAT) TYPE MONAT
  *"    VALUE(IV_GJAHR) TYPE GJAHR
  *"  Exporting
  *"    VALUE(EV_DESCR) TYPE CHAR30
  *"-----------------------------------------------------------------------

  DATA: lv_month_name TYPE char15.

  CASE iv_monat.
    WHEN '01'. lv_month_name = 'January'.
    WHEN '02'. lv_month_name = 'February'.
    WHEN '03'. lv_month_name = 'March'.
    WHEN '04'. lv_month_name = 'April'.
    WHEN '05'. lv_month_name = 'May'.
    WHEN '06'. lv_month_name = 'June'.
    WHEN '07'. lv_month_name = 'July'.
    WHEN '08'. lv_month_name = 'August'.
    WHEN '09'. lv_month_name = 'September'.
    WHEN '10'. lv_month_name = 'October'.
    WHEN '11'. lv_month_name = 'November'.
    WHEN '12'. lv_month_name = 'December'.
    WHEN OTHERS. lv_month_name = 'Special Period'.
  ENDCASE.

  CONCATENATE lv_month_name iv_gjahr INTO ev_descr SEPARATED BY ' '.

ENDFUNCTION.