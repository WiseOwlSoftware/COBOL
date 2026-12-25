      *>--- conformance-case
      *> id: sort-file-in-sort-and-sort-merge-areas-85
      *> rules: [1985-SR-XI.2.5.3-5]
      *> flag: {kind: syntax, at: [85]}
      *> control: sort-file-in-sort-and-sort-merge-areas-85-control
      *> source-format: fixed
      *>---
      *> §1985:XI.2.5.3 SR5 b: "A file-name that represents a sort or
      *> merge file must not appear in more than one SAME SORT AREA or
      *> SAME SORT-MERGE AREA clause." The sort file S1 is named in one
      *> clause with SORT and in one with SORT-MERGE.
      *> Fails if the clauses with each word are counted apart.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMTWO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "samtwo1.dat".
           SELECT F2 ASSIGN TO "samtwo2.dat".
           SELECT S1 ASSIGN TO "samtwo3.dat".
           SELECT S2 ASSIGN TO "samtwo4.dat".
       I-O-CONTROL.
           SAME SORT AREA F1 S1
<<         SAME SORT-MERGE AREA F2 S1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(6).
       FD  F2.
       01  F2-REC PIC X(6).
       SD  S1.
       01  S1-REC PIC X(6).
       SD  S2.
       01  S2-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
