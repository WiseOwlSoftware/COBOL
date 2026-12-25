      *>--- conformance-case
      *> id: r85-rerun-clock-units-without-name
      *> rules: [1985-SR-VII.2.12.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-rerun-clock-units-without-name-control
      *> requires: [A.3-28]
      *> source-format: fixed
      *>---
      *> §1985:VII.2.12.3 SR3: "When either the integer-1 RECORDS
      *> phrase or the integer-2 CLOCK-UNITS phrase is specified,
      *> implementor-name-1 must be given in the RERUN clause." The
      *> CLOCK-UNITS phrase stands in a clause without an
      *> implementor-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85A8F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85A8F1.DAT".
           SELECT CKPT ASSIGN TO "R85A8F2.DAT".
       I-O-CONTROL.
<<         RERUN EVERY 10 CLOCK-UNITS.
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
