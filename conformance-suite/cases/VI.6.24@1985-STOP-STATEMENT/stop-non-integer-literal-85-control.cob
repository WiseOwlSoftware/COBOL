      *>--- conformance-case
      *> id: stop-non-integer-literal-85-control
      *> rules: [1985-SR-VI.6.24.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> Control of stop-non-integer-literal-85: the numeric literal is
      *> an integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STOPDEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = 2
               STOP 15
           END-IF
           DISPLAY "DONE".
           STOP RUN.
