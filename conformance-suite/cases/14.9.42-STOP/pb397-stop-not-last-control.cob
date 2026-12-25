      *>--- conformance-case
      *> id: pb397-stop-not-last-control
      *> rules: [SR-14.9.42.3-1, 2014-SR-14.9.38.2-1,
      *>    2002-SR-14.8.38.2-1, 1985-SR-VI.6.24.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of pb397-stop-not-last: STOP is the last statement of
      *> its sequence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB397NEG3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           IF WS-A = 1 DISPLAY "IN-IF" STOP RUN END-IF.
