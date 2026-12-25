*>--- conformance-case
*> id: currency-symbol-alphanumeric-under-national-group-control
*> rules: [SR-12.3.7.3-28, 2002-SR-12.2.6.2-24, 2014-SR-12.3.6.2-28]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of currency-symbol-alphanumeric-under-national-group:
*> the same program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. CURINHAK.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURRENCY SIGN IS "YEN" WITH PICTURE SYMBOL "Y".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G1.
   02 G2 PIC Y99.
PROCEDURE DIVISION.
    STOP RUN.
