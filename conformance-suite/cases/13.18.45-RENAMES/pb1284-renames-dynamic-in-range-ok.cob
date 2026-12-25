*>--- conformance-case
*> id: pb1284-renames-dynamic-in-range-ok
*> rules: [SR-13.18.45.3-8, 2014-SR-13.18.45.2-8]
*> accept: {from: 2014}
*> source-format: free
*>---
      *> The control of pb1284-renames-dynamic-in-range: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C25DB02037.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 A PIC X(2) VALUE "AB".
          05 D PIC X.
          05 C PIC X(2) VALUE "CD".
       66 X1 RENAMES A THRU C.
       PROCEDURE DIVISION.
           DISPLAY "DONE".
           STOP RUN.
