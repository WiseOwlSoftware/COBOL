      *>--- conformance-case
      *> id: obsolete-85-use-for-debugging-control
      *> rules: [1985-GR-XV.1.1-p3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of obsolete-85-use-for-debugging: the program
      *> without the obsolete element, which has the place marked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER.
           SUITE-COMPUTER WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DEBUG-S SECTION.
<<         USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       DEBUG-P.
           DISPLAY "DEBUG".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
       NOT-REACHED-P.
           DISPLAY "NO".
