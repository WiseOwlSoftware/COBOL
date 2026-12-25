      *>--- conformance-case
      *> id: 1985-SR-VII_2_12_3-3
      *> rules: [1985-SR-VII.2.12.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-VII_2_12_3-3-control
      *> requires: [A.3-28]
      *> source-format: fixed
      *>---
      *> §1985:VII.2.12.3 SR3: "When either the integer-1 RECORDS
      *> phrase or the integer-2 CLOCK-UNITS phrase is specified,
      *> implementor-name-1 must be given in the RERUN clause." The
      *> RECORDS phrase stands in a clause without an implementor-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85A7F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85A7F1.DAT".
           SELECT CKPT ASSIGN TO "R85A7F2.DAT".
       I-O-CONTROL.
<<         RERUN EVERY 100 RECORDS OF F1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(5).
       FD  CKPT.
       01  CKPT-REC PIC X(80).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
