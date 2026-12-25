      *>--- conformance-case
      *> id: strong14-cancel-identifier-legal
      *> rules: [SR-14.9.5.3-1, 2014-SR-14.9.5.2-1,
      *>    2002-SR-14.8.5.2-1, 1985-SR-X.5.3.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:14.9.5.3 SR1: "Identifier-1 shall be defined as an
      *> alphanumeric or national data item." (The 2014 and 2002 CANCEL
      *> statements state the same, and 1985: "Identifier-1 must
      *> reference an alphanumeric data item".) Identifier-1 is an
      *> alphanumeric item naming no program of the run unit. The
      *> control of the flagged test. Fails if the statement is
      *> refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CAN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PN PIC X(8) VALUE "S14CANX".
       01 NN PIC 9(8) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           CANCEL PN.
           DISPLAY "CANCEL".
           EXIT PROGRAM.
