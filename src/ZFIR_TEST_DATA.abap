*-----------------------------------------------------------------------
* Program      : ZFIR_TEST_DATA
* Description  : Create sample FI postings for demo purposes
*                Run ONLY in sandbox/training system
*-----------------------------------------------------------------------

REPORT zfir_test_data.

DATA: lv_belnr TYPE belnr_d.

" Post a sample vendor invoice (FB60)
CALL FUNCTION 'BAPI_ACC_DOCUMENT_POST'
  EXPORTING
    documentheader = VALUE bapiache09(
      username  = sy-uname
      header_txt = 'Test Vendor Invoice Oct 2024'
      comp_code  = 'ABCD'
      doc_date   = '20241015'
      pstng_date = '20241015'
      doc_type   = 'KR'    " Vendor Invoice
    )
  TABLES
    accountgl    = VALUE bapiaccgl09_tab( (
      itemno_acc = '0000000001'
      gl_account = '120000'     " Inventory
      comp_code  = 'ABCD'
      costcenter = 'CC200'
      debitcredit = 'S'
      currency   = 'INR'
      amt_doccur = '140000'
    ) )
    accountpayable = VALUE bapiaccap09_tab( (
      itemno_acc = '0000000002'
      vendor_no  = 'V001'
      comp_code  = 'ABCD'
      debitcredit = 'H'
      currency   = 'INR'
      amt_doccur = '140000'
    ) )
  IMPORTING
    obj_key = lv_belnr.

WRITE: / 'Posted document:', lv_belnr.