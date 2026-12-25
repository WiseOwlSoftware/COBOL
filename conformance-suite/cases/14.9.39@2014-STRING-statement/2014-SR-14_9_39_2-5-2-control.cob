      *>--- conformance-case
      *> id: 2014-SR-14_9_39_2-5-2-control
      *> rules: [2014-SR-14.9.39.2-5, SR-14.9.43.3-5,
      *>    2002-SR-14.8.39.2-4, 1985-SR-VI.6.25.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of 2014-SR-14_9_39_2-5-2: identifier-3 is not described
      *> with the JUSTIFIED clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S063J.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5).
       01 J PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE SPACES TO J
           STRING "AB" DELIMITED BY SIZE INTO J.
           DISPLAY J.
           STOP RUN.
