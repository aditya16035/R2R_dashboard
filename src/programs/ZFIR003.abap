*-----------------------------------------------------------------------
* Program      : ZFIR003
* T-Code       : ZFIR003
* Description  : AR and AP Aging Report
*-----------------------------------------------------------------------

REPORT zfir003 TITLE 'R2R AR/AP Aging Analysis - ABCD'.

INCLUDE zfir001_top.

SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE TEXT-001.
  PARAMETERS: p_bukrs TYPE bukrs  DEFAULT 'ABCD',
              p_gjahr TYPE gjahr  DEFAULT '2024',
              p_type  TYPE char2  DEFAULT 'AR'.    " AR or AP
  SELECT-OPTIONS: s_party FOR kna1-kunnr.
SELECTION-SCREEN END OF BLOCK b1.

START-OF-SELECTION.
  IF p_type = 'AR'.
    PERFORM fetch_ar_aging.
    PERFORM display_ar_aging.
  ELSEIF p_type = 'AP'.
    PERFORM fetch_ap_aging.
    PERFORM display_ap_aging.
  ENDIF.