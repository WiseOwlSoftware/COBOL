      *>--- conformance-case
      *> id: 1985-SR-IV_4_2_2_1_1-L2_11
      *> rules: [1985-SR-IV.4.2.2.1.1-L2.11, 1985-SR-IV.4.2.2.1.1-p4]
      *> flag: {kind: syntax, at: [85], conflict: "a report-name and
      *>    a data-name are the same word"}
      *> control: 1985-SR-IV_4_2_2_1_1-L2_11-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:IV.4.2.2.1.1 p4: "All user-defined words, except
      *> segment-numbers and level-numbers, can belong to one and only
      *> one of these disjoint sets."
      *> ZQ is a report-name and a data-name, which
      *> are in two of the sets. Fails if the names of the one set are
      *> not compared with those of the other.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DS11-REPORT-DATA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "DS11.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1 REPORT IS ZQ.
       WORKING-STORAGE SECTION.
<<     01  ZQ PIC X VALUE "Z".
       REPORT SECTION.
<<     RD  ZQ.
       01  TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       P0.
           DISPLAY "NO".
           STOP RUN.
