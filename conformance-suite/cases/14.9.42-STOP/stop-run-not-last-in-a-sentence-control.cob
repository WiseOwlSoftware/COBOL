      *>--- conformance-case
      *> id: stop-run-not-last-in-a-sentence-control
      *> rules: [SR-14.9.42.3-1, 2014-SR-14.9.38.2-1,
      *>    2002-SR-14.8.38.2-1, 1985-SR-VI.6.24.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of stop-run-not-last-in-a-sentence: the STOP RUN is
      *> the last statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STOPSENTK.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "B" STOP RUN.
