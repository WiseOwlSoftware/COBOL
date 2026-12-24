*>--- conformance-case
*> id: pb8226_special_names_in_their_positions
*> rules: [2002-GR-8.4.1-p2, 2014-GR-8.4.1-p2, GR-8.4.2.1-p2]
*> accept: {from: 2002}
*> requires: [A.3-25, A.4.9]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8226. The control of the refusals beside it: each name where its format has it. The locale's decimal separator is the
*> period, so NUMVAL-C gives 12.50; A comes before B in the order table, so STANDARD-COMPARE gives the less-than sign
*> (§2023:15.85.4).
IDENTIFICATION DIVISION.
PROGRAM-ID. P8226D.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE LA IS "en_US"
    ORDER TABLE OT IS "ISO14651_2020_TABLE1".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(9) VALUE "12.5".
01 S PIC X(9).
01 N PIC 99.99.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE N = FUNCTION NUMVAL-C(X LOCALE LA)
    DISPLAY N
    DISPLAY FUNCTION STANDARD-COMPARE("A" "B" OT)
    STOP RUN.
