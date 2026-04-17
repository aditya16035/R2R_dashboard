*-----------------------------------------------------------------------
* Program      : ZFIR001
* T-Code       : ZFIR001
* Description  : R2R Period Close Dashboard - ABC Distribution Ltd.
* Author       : [Your Name] | Roll No: [Your Roll No] | Batch: [Batch]
* Date Created : October 2024
* Module       : FI/CO
*-----------------------------------------------------------------------

REPORT zfir001 TITLE 'R2R Period Close Dashboard - ABC Distribution'.

" Include files
INCLUDE zfir001_top.    " Global declarations
INCLUDE zfir001_sel.    " Selection screen
INCLUDE zfir001_forms.  " FORM routines
INCLUDE zfir001_alv.    " ALV routines

INITIALIZATION.
  PERFORM init_defaults.

START-OF-SELECTION.
  PERFORM validate_inputs.
  PERFORM fetch_all_data.
  PERFORM process_all_data.
  PERFORM display_dashboard.

END-OF-SELECTION.
  PERFORM cleanup.