*>--- conformance-case
*> id: pb488-cond-var-variable-length-group-dynamic-length-ok
*> rules: [SR-13.16.3-24, 2014-SR-13.16.2-24]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of pb488-cond-var-variable-length-group-dynamic-length: D
*> is of fixed length.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-COND-VAR-VLG-DYNLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
       88 G-COND VALUE "AB".
          05 D PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
