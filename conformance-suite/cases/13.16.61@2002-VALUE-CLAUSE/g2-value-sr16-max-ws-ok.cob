      *>--- conformance-case
      *> id: g2-value-sr16-max-ws-ok
      *> rules: [2002-SR-13.16.61.2-16, 2014-SR-13.18.63.2-17,
      *>    SR-13.18.63.3-20]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2-value-sr16-max-ws: the same program without the
      *> violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2C7A15094.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A.
           05 E PIC X OCCURS 4 VALUE "A" FROM (4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
