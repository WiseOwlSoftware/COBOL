*>--- conformance-case
*> id: pb1213-based-variable-length-group-ok
*> rules: [SR-13.18.5.3-2, 2014-SR-13.18.5.2-2]
*> accept: {from: 2014}
*> source-format: free
*>---
      *> The control of pb1213-based-variable-length-group: the same
      *> program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2301D0F2C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G BASED.
          05 A PIC X(3).
          05 GS.
             10 D PIC X(5).
       PROCEDURE DIVISION.
           DISPLAY "DONE".
           STOP RUN.
