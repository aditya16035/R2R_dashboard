*-----------------------------------------------------------------------
* Program      : ZFIR002
* T-Code       : ZFIR002
* Description  : Standalone Trial Balance ALV Report
*-----------------------------------------------------------------------

REPORT zfir002 TITLE 'R2R Trial Balance Report - ABCD'.

INCLUDE zfir001_top.

SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE TEXT-001.
  PARAMETERS: p_bukrs TYPE bukrs DEFAULT 'ABCD',
              p_gjahr TYPE gjahr DEFAULT '2024',
              p_monat TYPE monat DEFAULT '10',
              p_waers TYPE waers DEFAULT 'INR'.
  SELECT-OPTIONS: s_saknr FOR bsis-saknr,
                  s_kostl FOR bsis-kostl,
                  s_prctr FOR glpca-prctr.
SELECTION-SCREEN END OF BLOCK b1.

SELECTION-SCREEN BEGIN OF BLOCK b2 WITH FRAME TITLE TEXT-002.
  PARAMETERS: p_var   TYPE p_prznts DEFAULT '10.00',
              p_alert TYPE xfeld    DEFAULT 'X'.
SELECTION-SCREEN END OF BLOCK b2.

START-OF-SELECTION.
  PERFORM fetch_trial_balance.
  PERFORM display_trial_balance.