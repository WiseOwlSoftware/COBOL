      *>--- conformance-case
      *> id: g2-value-sr17-max-ws-ok
      *> rules: [2002-SR-13.16.61.2-17, 2014-SR-13.18.63.2-18,
      *>    SR-13.18.63.3-21]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2-value-sr17-max-ws: the same program without the
      *> violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2949773B4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05 TE PIC X OCCURS 3 VALUE "P" FROM (1) TO (3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
