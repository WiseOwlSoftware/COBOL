      *>--- conformance-case
      *> id: g2-value-sr17-count-ws-ok
      *> rules: [2002-SR-13.16.61.2-17, 2014-SR-13.18.63.2-18,
      *>    SR-13.18.63.3-21]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2-value-sr17-count-ws: the same program without
      *> the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2D3865F35.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T2.
           05 R OCCURS 3.
              10 C PIC X OCCURS 2 VALUE "A" FROM (1 1) TO (2 1).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
