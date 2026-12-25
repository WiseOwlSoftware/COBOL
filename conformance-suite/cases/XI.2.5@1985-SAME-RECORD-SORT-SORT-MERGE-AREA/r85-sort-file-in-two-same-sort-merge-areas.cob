      *>--- conformance-case
      *> id: r85-sort-file-in-two-same-sort-merge-areas
      *> rules: [1985-SR-XI.2.5.3-5]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-sort-file-in-two-same-sort-merge-areas-control
      *> source-format: fixed
      *>---
      *> §1985:XI.2.5.3 SR5 b: "A file-name that represents a sort or
      *> merge file must not appear in more than one SAME SORT AREA or
      *> SAME SORT-MERGE AREA clause." The sort-merge file S1 is named in
      *> two SAME SORT-MERGE AREA clauses.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7G01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R7ESMA1".
           SELECT F2 ASSIGN TO "R7ESMA2".
           SELECT S1 ASSIGN TO "R7ESMAS".
       I-O-CONTROL.
           SAME SORT-MERGE AREA F1 S1
<<         SAME SORT-MERGE AREA F2 S1.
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
