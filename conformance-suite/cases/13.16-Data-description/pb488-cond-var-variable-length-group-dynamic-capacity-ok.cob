*>--- conformance-case
*> id: pb488-cond-var-variable-length-group-dynamic-capacity-ok
*> rules: [2014-SR-13.16.2-24, SR-13.16.3-24]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of pb488-cond-var-variable-length-group-dynamic-capacity:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-COND-VAR-VLG-DYNCAP-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
       88 G-COND VALUE "AB".
          05 E PIC X(2).
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
