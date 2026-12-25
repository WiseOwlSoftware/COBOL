      *>--- conformance-case
      *> id: pb1029-string-all-literal-control
      *> rules: [2014-SR-14.9.39.2-2, SR-14.9.43.3-2,
      *>    2002-SR-14.8.39.2-2, 1985-SR-VI.6.25.3-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of pb1029-string-all-literal: literal-1 is not a
      *> figurative constant beginning with ALL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1029NSA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(10).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE SPACES TO WS-A
           STRING "AB" DELIMITED BY SIZE INTO WS-A
           END-STRING
           DISPLAY WS-A
           STOP RUN.
