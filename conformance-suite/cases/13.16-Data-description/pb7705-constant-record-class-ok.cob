*>--- conformance-case
*> id: pb7705-constant-record-class-ok
*> rules: [2014-SR-13.16.2-13, SR-13.16.3-13]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of pb7705-constant-record-class:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7705A-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C CONSTANT RECORD.
          05 X PIC X VALUE "1".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY C
           STOP RUN.
