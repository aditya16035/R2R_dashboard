" === File: ZFIR001_SEL (Include) ===

SELECTION-SCREEN BEGIN OF BLOCK hdr WITH FRAME TITLE TEXT-hdr.
  SELECTION-SCREEN COMMENT /1(60) TEXT-t01.
SELECTION-SCREEN END OF BLOCK hdr.

SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE TEXT-b01.
  PARAMETERS: p_bukrs TYPE bukrs  OBLIGATORY DEFAULT 'ABCD',
              p_gjahr TYPE gjahr  OBLIGATORY DEFAULT '2024',
              p_monat TYPE monat  OBLIGATORY DEFAULT '10',
              p_waers TYPE waers  DEFAULT    'INR'.
SELECTION-SCREEN END OF BLOCK b1.

SELECTION-SCREEN BEGIN OF BLOCK b2 WITH FRAME TITLE TEXT-b02.
  PARAMETERS: p_var   TYPE p_prznts DEFAULT '10.00',
              p_age   TYPE i        DEFAULT 90.
SELECTION-SCREEN END OF BLOCK b2.

SELECTION-SCREEN BEGIN OF BLOCK b3 WITH FRAME TITLE TEXT-b03.
  PARAMETERS: p_view  RADIOBUTTON GROUP grp DEFAULT 'X',  " Trial Balance
              p_view2 RADIOBUTTON GROUP grp,              " AR Aging
              p_view3 RADIOBUTTON GROUP grp,              " AP Aging
              p_view4 RADIOBUTTON GROUP grp,              " Recon Status
              p_view5 RADIOBUTTON GROUP grp.              " Checklist
SELECTION-SCREEN END OF BLOCK b3.

" Text Symbols to define (SE32):
" TEXT-hdr = 'R2R Period Close Dashboard | ABC Distribution Ltd.'
" TEXT-t01 = 'Company Code: ABCD | Currency: INR | FY: April-March'
" TEXT-b01 = 'Selection Parameters'
" TEXT-b02 = 'Alert Thresholds'
" TEXT-b03 = 'View / Report Type'