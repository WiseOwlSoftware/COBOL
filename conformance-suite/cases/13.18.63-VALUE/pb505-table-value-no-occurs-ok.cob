*>--- conformance-case
*> id: pb505-table-value-no-occurs-ok
*> rules: [SR-13.18.63.3-18, 2002-SR-13.16.61.2-14,
*>    2014-SR-13.18.63.2-15]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> The control of pb505-table-value-no-occurs: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2288B2E67.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY X
           STOP RUN.
