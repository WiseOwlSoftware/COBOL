      *>--- conformance-case
      *> id: unstring-second-receiver-edited-85
      *> rules: [1985-SR-VI.6.27.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: unstring-later-operands-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.27.3 SR3: "Identifier-4 may be described as either
      *> the category alphabetic, alphanumeric, or numeric". The first
      *> item after INTO is alphanumeric, the second numeric edited.
      *> Fails if only the first receiving item is checked.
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
<<         UNSTRING SRC DELIMITED BY ";" INTO R1 ED.
           UNSTRING SRC DELIMITED BY "," INTO R1 COUNT IN CI.
           UNSTRING SRC DELIMITED BY "," INTO R1 R2 TALLYING IN TA.
           MOVE CI TO CI-E.
           MOVE TA TO TA-E.
           DISPLAY R1 "|" R2 "|" CI-E "|" TA-E.
           STOP RUN.
