      *>--- conformance-case
      *> id: stop-all-literal-85-control
      *> rules: [1985-SR-VI.6.24.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> Control of stop-all-literal-85: the literal is not a figurative
      *> constant beginning with ALL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STOPALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = 2
               STOP "X"
           END-IF
           DISPLAY "DONE".
           STOP RUN.
