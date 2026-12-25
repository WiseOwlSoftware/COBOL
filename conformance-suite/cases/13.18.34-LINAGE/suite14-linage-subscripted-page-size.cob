      *>--- conformance-case
      *> id: suite14-linage-subscripted-page-size
      *> rules: [SR-13.18.34.3-1, 2014-SR-13.18.34.2-1]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite14_linage_four_data_names
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.34.2 SR1: "Data-name-1, data-name-2,
      *> data-name-3, and data-name-4 shall not be subscripted."
      *> (§2023:13.18.34.3 SR1: they "shall not be subject to any
      *> OCCURS clauses".) Data-name-1 is N (1), an element of a
      *> table.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14LSB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "S14LSBF".
       DATA DIVISION.
       FILE SECTION.
<<     FD  F LINAGE IS N (1) LINES.
       01  F-REC PIC X.
       WORKING-STORAGE SECTION.
       01  T.
           05  N PIC 99 OCCURS 4 VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "MAIN"
           STOP RUN.
