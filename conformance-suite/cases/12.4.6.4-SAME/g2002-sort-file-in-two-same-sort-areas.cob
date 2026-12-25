      *>--- conformance-case
      *> id: g2002-sort-file-in-two-same-sort-areas
      *> rules: [SR-12.4.6.4.3-6, 2014-SR-12.4.6.2-6,
      *>    2002-SR-12.3.6.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2002-sort-file-in-two-same-sort-areas-control
      *> source-format: fixed
      *>---
      *> §2023:12.4.6.4.3 SR6 - "may be specified in one record-area
      *> format SAME clause and in one sort-merge-area SAME clause": two
      *> SAME SORT AREA clauses name the sort file S1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMESRTDB.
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
