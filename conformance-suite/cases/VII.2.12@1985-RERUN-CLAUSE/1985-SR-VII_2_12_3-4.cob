      *>--- conformance-case
      *> id: 1985-SR-VII_2_12_3-4
      *> rules: [1985-SR-VII.2.12.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-VII_2_12_3-4-control
      *> requires: [A.3-28]
      *> source-format: fixed
      *>---
      *> §1985:VII.2.12.3 SR4: "When multiple integer-1 RECORDS phrases
      *> are specified, no two of them may specify the same
      *> file-name-2." Two RECORDS phrases specify F1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85A9F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85A9F1.DAT".
           SELECT CKPT ASSIGN TO "R85A9F2.DAT".
       I-O-CONTROL.
<<         RERUN ON C EVERY 9 RECORDS F1 RERUN ON C EVERY 8 RECORDS F1.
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
