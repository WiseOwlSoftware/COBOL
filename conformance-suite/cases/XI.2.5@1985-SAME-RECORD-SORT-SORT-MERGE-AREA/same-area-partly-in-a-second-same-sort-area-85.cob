      *>--- conformance-case
      *> id: same-area-partly-in-a-second-same-sort-area-85
      *> rules: [1985-SR-XI.2.5.3-5]
      *> flag: {kind: syntax, at: [85]}
      *> control: same-area-partly-in-a-second-same-sort-area-85-control
      *> source-format: fixed
      *>---
      *> §1985:XI.2.5.3 SR5c: when a file of a SAME clause appears in
      *> "one or more SAME SORT AREA or SAME SORT-MERGE AREA clauses, all
      *> of the files named in that SAME clause must be named in that SAME
      *> SORT AREA or SAME SORT-MERGE AREA clause(s)." F1 and F2 share an
      *> area by the SAME AREA clause. The first SAME SORT AREA clause
      *> names both, the second one F1 without F2. A compiler content with
      *> one SAME SORT AREA clause that names them all accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M21AF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "M21AF1".
           SELECT F2 ASSIGN TO "M21AF2".
           SELECT S1 ASSIGN TO "M21AFA".
           SELECT S2 ASSIGN TO "M21AFB".
       I-O-CONTROL.
<<         SAME AREA F1 F2 SAME SORT AREA S1 F1 F2 SAME SORT AREA S2 F1.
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
       MAIN-PARA.
           DISPLAY "DONE".
           STOP RUN.
