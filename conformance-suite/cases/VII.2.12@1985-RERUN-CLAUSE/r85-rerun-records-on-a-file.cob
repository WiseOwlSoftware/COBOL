      *>--- conformance-case
      *> id: r85-rerun-records-on-a-file
      *> rules: [1985-SR-VII.2.12.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-rerun-records-on-a-file-control
      *> requires: [A.3-28]
      *> source-format: fixed
      *>---
      *> §1985:VII.2.12.3 SR3: "When either the integer-1 RECORDS
      *> phrase or the integer-2 CLOCK-UNITS phrase is specified,
      *> implementor-name-1 must be given in the RERUN clause." The ON
      *> phrase is there and names a file, CKPT. Fails if any ON phrase
      *> is enough.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A16RRF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "A16RRF1.DAT".
           SELECT CKPT ASSIGN TO "A16RRF2.DAT".
       I-O-CONTROL.
<<         RERUN ON CKPT EVERY 100 RECORDS OF F1.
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
