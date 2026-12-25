      *>--- conformance-case
      *> id: stop-not-last-in-its-sentence-control
      *> rules: [SR-14.9.42.3-1, 2014-SR-14.9.38.2-1,
      *>    2002-SR-14.8.38.2-1, 1985-SR-VI.6.24.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of stop-not-last-in-its-sentence: STOP RUN is the last
      *> statement of the sentence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STPOUTR.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "FIRST".
           DISPLAY "SECOND" STOP RUN.
