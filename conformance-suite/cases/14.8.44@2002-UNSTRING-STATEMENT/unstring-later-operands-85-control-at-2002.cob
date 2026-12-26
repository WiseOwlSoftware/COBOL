      *>--- conformance-case
      *> id: unstring-later-operands-85-control-at-2002
      *> rules: [2002-SR-14.8.44.2-1, 2014-SR-14.9.44.2-1,
      *>    SR-14.9.48.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of the five refused UNSTRING statements that differ
      *> from it in one operand. The last statement leaves AB in R1, and
      *> in R2 the first four characters of the rest CD;EF; it adds 2 to
      *> TA. The one before it sets CI to the two characters of AB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSLO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SRC PIC X(8) VALUE "AB,CD;EF".
       01  XS PIC X(5) VALUE "AB,CD".
       01  XE PIC XXBXX VALUE "AB CD".
       01  R1 PIC X(4).
       01  R2 PIC X(4).
       01  ED PIC ZZ9.
       01  CI PIC 99.
       01  CX PIC XX.
       01  TA PIC 99 VALUE 0.
       01  CI-E PIC Z9.
       01  TA-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           UNSTRING XS DELIMITED BY "," INTO R1.
           UNSTRING SRC DELIMITED BY "," OR ";" OR "5" INTO R1 R2.
           UNSTRING SRC DELIMITED BY ";" INTO R1 R2.
           UNSTRING SRC DELIMITED BY "," INTO R1 COUNT IN CI.
           UNSTRING SRC DELIMITED BY "," INTO R1 R2 TALLYING IN TA.
           MOVE CI TO CI-E.
           MOVE TA TO TA-E.
           DISPLAY R1 "|" R2 "|" CI-E "|" TA-E.
           STOP RUN.
