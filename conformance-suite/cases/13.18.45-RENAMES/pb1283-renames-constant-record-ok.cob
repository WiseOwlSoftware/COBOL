*>--- conformance-case
*> id: pb1283-renames-constant-record-ok
*> rules: [SR-13.18.45.3-6, 2014-SR-13.18.45.2-6]
*> accept: {from: 2014}
*> source-format: free
*>---
      *> The control of pb1283-renames-constant-record: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2A9D55D2F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 A PIC X(2) VALUE "AB".
          05 B PIC X(2) VALUE "CD".
       66 X1 RENAMES A THRU B.
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
