*>--- conformance-case
*> id: pb7705-constant-record-class-ok
*> rules: [2014-SR-13.16.2-13, SR-13.16.3-13]
*> accept: {from: 2014}
*> requires: [A.4.14]
*> source-format: free
*>---
*> The control of pb7705-constant-record-class:
*> the same program with the violation removed.
      *> The marked line: the same clause stands outside the constant
      *> record, where the rule allows it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7705A-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C CONSTANT RECORD.
          05 X PIC X VALUE "1".
01 G.
    05 Y PIC X VALUE "1" CLASS IS NUMERIC. *> <<
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY C
           STOP RUN.
