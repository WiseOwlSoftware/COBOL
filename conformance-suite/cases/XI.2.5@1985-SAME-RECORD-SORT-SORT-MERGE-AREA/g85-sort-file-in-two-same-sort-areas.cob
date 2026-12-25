      *>--- conformance-case
      *> id: g85-sort-file-in-two-same-sort-areas
      *> rules: [1985-SR-XI.2.5.3-5]
      *> flag: {kind: syntax, at: [85]}
      *> control: g85-sort-file-in-two-same-sort-areas-control
      *> source-format: fixed
      *>---
      *> §1985:XI.2.5.3 SR5 - "must not appear in more than one SAME
      *> SORT AREA or SAME SORT-MERGE AREA clause": two SAME SORT AREA
      *> clauses name the sort file S1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMESRTBB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "SAMESRT1".
           SELECT F2 ASSIGN TO "SAMESRT2".
           SELECT S1 ASSIGN TO "SAMESRTS".
       I-O-CONTROL.
<<         SAME SORT AREA F1 S1 SAME SORT AREA F2 S1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(6).
       FD  F2.
       01  F2-REC PIC X(6).
       SD  S1.
       01  S1-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "DONE".
           STOP RUN.
