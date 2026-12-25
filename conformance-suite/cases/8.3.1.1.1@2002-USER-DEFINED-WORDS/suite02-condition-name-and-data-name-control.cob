      *>--- conformance-case
      *> id: suite02-condition-name-and-data-name-control
      *> rules: [SR-8.3.2.2-p3, 2002-SR-8.3.1.1.1-p3,
      *>    2014-SR-8.3.1.1.1-p3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of suite02-condition-name-and-data-name-flagged:
      *> the program with the data item given another name. It displays
      *> MAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW3CNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R1.
           05  F PIC 9 VALUE 1.
               88  X VALUE 1.
       01  R2.
           05  Y PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
