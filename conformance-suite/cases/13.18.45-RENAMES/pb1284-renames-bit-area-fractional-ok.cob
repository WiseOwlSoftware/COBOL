*>--- conformance-case
*> id: pb1284-renames-bit-area-fractional-ok
*> rules: [SR-13.18.45.3-10, 2014-SR-13.18.45.2-10,
*>    2002-SR-13.16.43.2-9]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> The control of pb1284-renames-bit-area-fractional: the same
      *> program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C250787208.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 A PIC 1(3) USAGE BIT VALUE B"101".
          05 B PIC 1(5) USAGE BIT VALUE B"11011".
          05 C PIC 1(3) USAGE BIT VALUE B"000".
       66 X2 RENAMES A THRU B.
       PROCEDURE DIVISION.
           DISPLAY "DONE".
           STOP RUN.
