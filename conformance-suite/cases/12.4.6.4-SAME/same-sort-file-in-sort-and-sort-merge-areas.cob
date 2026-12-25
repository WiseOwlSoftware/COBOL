      *>--- conformance-case
      *> id: same-sort-file-in-sort-and-sort-merge-areas
      *> rules: [SR-12.4.6.4.3-1, 2014-SR-12.4.6.2-1,
      *>    2002-SR-12.3.6.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: same-sort-file-in-sort-and-sort-merge-areas-control
      *> source-format: fixed
      *>---
      *> §2023:12.4.6.4.3 SR1 (§2014:12.4.6.2 SR1, §2002:12.3.6.2 SR1):
      *> "SORT and SORT-MERGE are equivalent." So the two clauses have
      *> the same format, and SR6 of the same clause holds over both: a
      *> sort file may be specified "in one sort-merge-area SAME
      *> clause". S is named in one with SORT and in one with
      *> SORT-MERGE.
      *> Fails if the clauses with each word are counted apart, or if
      *> the rules of the format are not applied to the word
      *> SORT-MERGE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420SSM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m420ssmf.dat".
           SELECT G ASSIGN TO "m420ssmg.dat".
           SELECT S ASSIGN TO "m420ssms.dat".
           SELECT T ASSIGN TO "m420ssmt.dat".
       I-O-CONTROL.
<<         SAME SORT AREA FOR S F SAME SORT-MERGE AREA FOR S G.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(6).
       FD  G.
       01  G-REC PIC X(6).
       SD  S.
       01  S-REC PIC X(6).
       SD  T.
       01  T-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "CONTROL".
           STOP RUN.
