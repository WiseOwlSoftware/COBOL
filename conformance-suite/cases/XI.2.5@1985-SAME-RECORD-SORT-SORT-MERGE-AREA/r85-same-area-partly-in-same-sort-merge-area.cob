      *>--- conformance-case
      *> id: r85-same-area-partly-in-same-sort-merge-area
      *> rules: [1985-SR-XI.2.5.3-5]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-same-area-partly-in-same-sort-merge-area-control
      *> source-format: fixed
      *>---
      *> §1985:XI.2.5.3 SR5 c: "all of the files named in that SAME
      *> clause must be named in that SAME SORT AREA or SAME SORT-MERGE
      *> AREA clause(s)." F1 and F2 share an area by the SAME AREA
      *> clause, and the SAME SORT-MERGE AREA clause names F2 without F1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7G02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R7ESMA1".
           SELECT F2 ASSIGN TO "R7ESMA2".
           SELECT S1 ASSIGN TO "R7ESMAS".
       I-O-CONTROL.
           SAME AREA F1 F2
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
