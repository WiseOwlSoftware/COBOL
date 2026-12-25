      *>--- conformance-case
      *> id: 2014-SR-14_9_39_2-5-4-control
      *> rules: [2014-SR-14.9.39.2-5, SR-14.9.43.3-5,
      *>    2002-SR-14.8.39.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of 2014-SR-14_9_39_2-5-4: identifier-3 is national and
      *> not edited.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S063NE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC N(5).
       01 E PIC NBN.
       PROCEDURE DIVISION.
       MAIN-P.
           STRING N"AB" DELIMITED BY SIZE INTO X.
           DISPLAY "DONE".
           STOP RUN.
