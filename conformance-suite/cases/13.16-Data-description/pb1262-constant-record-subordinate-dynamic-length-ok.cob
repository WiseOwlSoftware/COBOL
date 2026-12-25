*>--- conformance-case
*> id: pb1262-constant-record-subordinate-dynamic-length-ok
*> rules: [2014-SR-13.16.2-13, SR-13.16.3-13]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of pb1262-constant-record-subordinate-dynamic-length:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1262N5-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C CONSTANT RECORD.
          05 X PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY C.
           STOP RUN.
