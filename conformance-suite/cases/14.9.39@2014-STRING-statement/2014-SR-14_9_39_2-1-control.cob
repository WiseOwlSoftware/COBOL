      *>--- conformance-case
      *> id: 2014-SR-14_9_39_2-1-control
      *> rules: [SR-14.9.43.3-1, 2014-SR-14.9.39.2-1,
      *>    2002-SR-14.8.39.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-14_9_39_2-1, -2 and -3: every operand
      *> is alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S063C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "AB,C".
       01 R PIC X(9) VALUE SPACES.
       01 NR PIC N(9).
       01 ND PIC N VALUE N",".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE SPACES TO NR.
           STRING A DELIMITED BY "," INTO R.
           DISPLAY R.
           STOP RUN.
