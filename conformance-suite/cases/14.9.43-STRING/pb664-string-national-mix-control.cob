      *>--- conformance-case
      *> id: pb664-string-national-mix-control
      *> rules: [SR-14.9.43.3-1, 2014-SR-14.9.39.2-1,
      *>    2002-SR-14.8.39.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb664-string-national-mix: identifier-3 is of
      *> class national as well.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB664NEGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NN PIC N(2) VALUE N"AB".
       01 XX PIC N(8).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE SPACES TO XX
           STRING NN DELIMITED BY SIZE INTO XX
           DISPLAY "DONE"
           STOP RUN.
