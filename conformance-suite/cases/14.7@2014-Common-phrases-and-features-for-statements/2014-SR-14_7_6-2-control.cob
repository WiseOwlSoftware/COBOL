      *>--- conformance-case
      *> id: 2014-SR-14_7_6-2-control
      *> rules: [2014-SR-14.7.6-2, SR-14.7.7-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-14_7_6-2: the composite of A and C has
      *> 31 digits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMPBREFK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(31) VALUE 6.
       01 B PIC 9V9 VALUE 2.
       01 C PIC 9(5) VALUE 2.
       01 R PIC 9(31).
       PROCEDURE DIVISION.
       MAIN-P.
           ADD 1.0E+0 A C GIVING R
           IF R = 9 DISPLAY "OK" ELSE DISPLAY "NOT 9" END-IF
           STOP RUN.
