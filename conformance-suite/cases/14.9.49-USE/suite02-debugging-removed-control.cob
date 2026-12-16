      *>--- conformance-case
      *> id: suite02-debugging-removed-control
      *> rules: [FMT-14.9.49.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of suite02-debugging-removed-flagged: the program
      *> without the USE FOR DEBUGGING declarative; the declarative is
      *> a USE AFTER STANDARD ERROR procedure. It displays MAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW2DBC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WATCHED PIC X VALUE SPACE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SECT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       ERR-PARA.
           DISPLAY "ERROR".
       END DECLARATIVES.
       MAIN SECTION.
       P0.
           MOVE "X" TO WATCHED.
           DISPLAY "MAIN".
           STOP RUN.
