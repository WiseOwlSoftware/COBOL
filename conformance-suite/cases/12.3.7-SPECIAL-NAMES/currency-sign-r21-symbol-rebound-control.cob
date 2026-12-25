*>--- conformance-case
*> id: currency-sign-r21-symbol-rebound-control
*> rules: [2014-SR-12.3.6.2-21, SR-12.3.7.3-21]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of currency-sign-r21-symbol-rebound:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURR21K.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "USD" WITH PICTURE SYMBOL "U"
           CURRENCY SIGN IS "UAH" WITH PICTURE SYMBOL "H".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM CURR21K.
