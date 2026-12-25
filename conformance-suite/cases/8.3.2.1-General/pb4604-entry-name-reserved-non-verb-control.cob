      *>--- conformance-case
      *> id: pb4604-entry-name-reserved-non-verb-control
      *> rules: [SR-8.3.2.1-1, SR-13.16.3-4, 2014-SR-8.9-T3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of pb4604-entry-name-reserved-non-verb: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4604B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-G.
          05 TO-A PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD COMPILE"
           STOP RUN.
