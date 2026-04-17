# SAP ABAP R2R Project Manifest
# This file lists all SAP objects that need to be created

## Programs (SE38)
- ZFIR001 - R2R Period Close Dashboard
- ZFIR002 - Trial Balance ALV Report
- ZFIR003 - AR/AP Aging Report
- ZFIR004 - Bank Reconciliation Report
- ZFIR_TEST_DATA - Test Data Creation Script

## Includes (SE38)
- ZFIR001_TOP - Global Declarations
- ZFIR001_SEL - Selection Screen
- ZFIR001_FORMS - FORM Routines
- ZFIR001_ALV - ALV Display Routines

## Function Group (SE37)
- ZFIR_UTILS
  - ZFIR_FORMAT_AMOUNT
  - ZFIR_GET_PERIOD_DESC

## Data Dictionary Objects (SE11)

### Structures
- ZFIR_S_TB_LINE - Trial Balance Line
- ZFIR_S_AGING - AR/AP Aging Line
- ZFIR_S_RECON - Reconciliation Status

### Table Types
- ZFIR_T_TB_LINE - Table of ZFIR_S_TB_LINE
- ZFIR_T_AGING - Table of ZFIR_S_AGING
- ZFIR_T_RECON - Table of ZFIR_S_RECON

### Data Elements
- ZFIR_BUKRS - Company Code (domain BUKRS)
- ZFIR_GJAHR - Fiscal Year (domain GJAHR)
- ZFIR_MONAT - Posting Period (domain MONAT)

## Message Class (SE91)
- ZFIR_MSG - 8 messages (001-008)

## Transaction Codes (SE93)
- ZFIR001 - R2R Period Close Dashboard
- ZFIR002 - Trial Balance Report
- ZFIR003 - AR/AP Aging Report
- ZFIR004 - Bank Reconciliation Report

## Authorization Objects
- F_BKPF_BUK - Company Code Authorization

## Dependencies
- SAP ECC 6.0+ or S/4HANA
- FI module activated
- Standard tables: BSIS, BSAS, BSID, BSAD, BSIK, BSAK, BKPF, BSEG, SKA1, SKAT, KNA1, LFA1, T001
- ALV functionality available