      *>--- conformance-case
      *> id: cancel-numeric-second-operand
      *> rules: [2002-SR-14.8.5.2-1, 2014-SR-14.9.5.2-1, SR-14.9.5.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: cancel-numeric-second-operand-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.5.3 SR1 (the same in §2014:14.9.5.2 SR1 and
      *> §2002:14.8.5.2 SR1): "Identifier-1 shall be defined as an
      *> alphanumeric or national data item." PN, the first operand of
      *> the statement, is one; NN, the second, is numeric. Fails if
      *> only the first operand of the CANCEL statement is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KNSOM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PN PIC X(8) VALUE "KNSOX".
       01 QN PIC X(8) VALUE "KNSOY".
       01 NN PIC 9(8) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
<<         CANCEL PN NN.
           DISPLAY "CANCEL".
           STOP RUN.
