      *>--- conformance-case
      *> id: g2-value-sr17-back-ws-ok
      *> rules: [2002-SR-13.16.61.2-17, 2014-SR-13.18.63.2-18,
      *>    SR-13.18.63.3-21, 2002-FMT-13.16.61.1, 2014-FMT-13.18.63.1,
      *>    FMT-13.18.63.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2-value-sr17-back-ws: the same program without the
      *> violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C23CE93FA3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T2.
           05 R OCCURS 3.
              10 C PIC X OCCURS 2 VALUE "A" FROM (1 2) TO (2 1).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
