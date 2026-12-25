      *>--- conformance-case
      *> id: g2str02-usage-packed-control
      *> rules: [2002-SR-14.8.39.2-1, SR-14.9.43.3-1,
      *>    2014-SR-14.9.39.2-1, 1985-SR-VI.6.25.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of g2str02-usage-packed: the sending identifier is of
      *> usage display, and its description says so with a USAGE
      *> clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2STR02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P               PIC 9(3) USAGE IS DISPLAY VALUE 42.
       01  R               PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE SPACES TO R
           STRING "A" P DELIMITED BY SIZE INTO R
           DISPLAY R
           STOP RUN.
