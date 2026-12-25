      *>--- conformance-case
      *> id: r85-file-description-without-period
      *> rules: [1985-SR-VII.3.1.1-p1, 1985-FMT-VII.3.2.2]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-file-description-without-period-control
      *> source-format: fixed
      *>---
      *> §1985:VII.3.1.1: "The entry itself is terminated by a period."
      *> The file description entry of F1 has none: the level-number
      *> stands where the period is owed. Fails if the next
      *> level-number ends the entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A16FNP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "A16FNP.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           RECORD CONTAINS 5 CHARACTERS
<<     01  F1-REC PIC X(5).
       PROCEDURE DIVISION.
       P1.
           DISPLAY "DONE".
           STOP RUN.
