*>--- conformance-case
*> id: pb791-currency-boolean-literal-7-control
*> rules: [SR-12.3.7.3-18, 2014-SR-12.3.6.2-18, 2002-SR-12.2.6.2-18]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb791-currency-boolean-literal-7:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB791FK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN "#" PICTURE SYMBOL "#".
       DATA DIVISION.
       PROCEDURE DIVISION.
           STOP RUN.
