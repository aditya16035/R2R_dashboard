*-----------------------------------------------------------------------
* Function Module: ZFIR_FORMAT_AMOUNT
* Format currency amount with INR symbol
*-----------------------------------------------------------------------
FUNCTION zfir_format_amount.
  *"-----------------------------------------------------------------------
  *"  Importing
  *"    VALUE(IV_AMOUNT) TYPE DMBTR
  *"    VALUE(IV_WAERS)  TYPE WAERS DEFAULT 'INR'
  *"  Exporting
  *"    VALUE(EV_FORMATTED) TYPE CHAR20
  *"-----------------------------------------------------------------------

  WRITE iv_amount TO ev_formatted CURRENCY iv_waers.
  CONDENSE ev_formatted.

ENDFUNCTION.