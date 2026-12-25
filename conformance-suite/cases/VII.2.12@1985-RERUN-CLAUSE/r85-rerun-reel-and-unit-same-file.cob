      *>--- conformance-case
      *> id: r85-rerun-reel-and-unit-same-file
      *> rules: [1985-SR-VII.2.12.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-rerun-reel-and-unit-same-file-control
      *> requires: [A.3-28]
      *> source-format: fixed
      *>---
      *> §1985:VII.2.12.3 SR4: "When multiple END OF REEL or END OF
      *> UNIT phrases are specified, no two of them may specify the
      *> same file-name-2." A REEL phrase and a UNIT phrase specify F1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85D2F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85D2F1.DAT".
           SELECT CKPT ASSIGN TO "R85D2F2.DAT".
       I-O-CONTROL.
<<         RERUN EVERY END OF REEL OF F1 RERUN EVERY END OF UNIT OF F1.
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
