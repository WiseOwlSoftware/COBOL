      *>--- conformance-case
      *> id: stop-signed-literal-85-control
      *> rules: [1985-SR-VI.6.24.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> Control of stop-signed-literal-85: the literal of the second
      *> STOP statement is an unsigned integer. Both programs mark the
      *> obsolete element.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STOPSGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = 2
<<             STOP "Y" STOP 1
           END-IF
           DISPLAY "DONE".
           STOP RUN.
