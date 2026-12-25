      *>--- conformance-case
      *> id: 2014-SR-8_4_2_3_2-4-control
      *> rules: [2014-SR-8.4.2.3.2-4, 2002-SR-8.4.2.3.2-4,
      *>    SR-8.4.3.3.3-4, 1985-SR-IV.4.3.8.4.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2014-SR-8_4_2_3_2-4:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S9SR4L-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XE PIC X(4) VALUE "0002".
       01 W  PIC X(5) VALUE "ABCDE".
       01 R  PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           MOVE W(1:2) TO R
           DISPLAY R
           STOP RUN.
