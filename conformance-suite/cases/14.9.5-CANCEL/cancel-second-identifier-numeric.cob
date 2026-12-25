      *>--- conformance-case
      *> id: cancel-second-identifier-numeric
      *> rules: [SR-14.9.5.3-1, 2014-SR-14.9.5.2-1, 2002-SR-14.8.5.2-1,
      *>    1985-SR-X.5.3.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: strong14-cancel-identifier-legal
      *> source-format: fixed
      *>---
      *> §2023:14.9.5.3 SR1: "Identifier-1 shall be defined as an
      *> alphanumeric or national data item." (§2014:14.9.5.2 SR1 and
      *> §2002:14.8.5.2 SR1 say the same; §1985:X.5.3.3 SR2:
      *> "Identifier-1 must reference an alphanumeric data item".) The
      *> format repeats the operand. The first one complies and the
      *> second is numeric. The control cancels an alphanumeric one.
      *> Fails if only the first operand of CANCEL is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CANTWO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PN PIC X(8) VALUE "CANTWOX".
       01  NN PIC 9(8) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
<<         CANCEL PN NN.
           DISPLAY "CANCEL".
           STOP RUN.
