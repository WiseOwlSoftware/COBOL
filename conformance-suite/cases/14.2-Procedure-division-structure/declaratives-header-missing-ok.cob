      *>--- conformance-case
      *> id: declaratives-header-missing-ok
      *> rules: [FMT-14.2.1, 1985-SR-IV.6.4.1.1-p1, 2002-SR-14.2-p1,
      *>    2014-SR-14.3-p1, SR-14.3-p1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of declaratives-header-missing:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DECLNOH-C.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-S SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       ERR-P.
           DISPLAY "D".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "B"
           STOP RUN.
