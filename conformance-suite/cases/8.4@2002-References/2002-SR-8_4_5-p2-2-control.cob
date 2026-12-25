      *>--- conformance-case
      *> id: 2002-SR-8_4_5-p2-2-control
      *> rules: [2002-SR-8.4.5-p2, 2014-SR-8.4.5-p2, SR-8.4.6.2.1-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-8_4_5-p2-2:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP-C.
       PROCEDURE DIVISION.
           CALL "INNERP"
           DISPLAY "OUTER"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 INNERX GLOBAL PIC X(5) VALUE "INNER".
       PROCEDURE DIVISION.
           DISPLAY INNERX
           EXIT PROGRAM.
       END PROGRAM INNERP.
       END PROGRAM OUTERP-C.
