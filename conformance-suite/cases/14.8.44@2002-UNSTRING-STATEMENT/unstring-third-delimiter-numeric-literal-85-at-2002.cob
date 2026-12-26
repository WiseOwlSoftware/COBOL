      *>--- conformance-case
      *> id: unstring-third-delimiter-numeric-literal-85-at-2002
      *> rules: [2002-SR-14.8.44.2-1, 2014-SR-14.9.44.2-1,
      *>    SR-14.9.48.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: unstring-later-operands-85-control-at-2002
      *> source-format: fixed
      *>---
      *> §1985:VI.6.27.3 SR1: "Literal-1 and literal-2 must be
      *> nonnumeric literals and neither can be a figurative constant
      *> that begins with the word ALL." The third delimiter of the
      *> marked statement, in the second OR phrase, is a numeric
      *> literal. Fails if the OR phrase is checked only the first time.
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
<<         UNSTRING SRC DELIMITED BY "," OR ";" OR 5 INTO R1 R2.
           UNSTRING SRC DELIMITED BY ";" INTO R1 R2.
           UNSTRING SRC DELIMITED BY "," INTO R1 COUNT IN CI.
           UNSTRING SRC DELIMITED BY "," INTO R1 R2 TALLYING IN TA.
           MOVE CI TO CI-E.
           MOVE TA TO TA-E.
           DISPLAY R1 "|" R2 "|" CI-E "|" TA-E.
           STOP RUN.
