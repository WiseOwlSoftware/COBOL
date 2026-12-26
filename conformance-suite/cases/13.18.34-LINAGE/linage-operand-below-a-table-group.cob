      *>--- conformance-case
      *> id: linage-operand-below-a-table-group
      *> rules: [SR-13.18.34.3-1]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: suite14_linage_four_data_names
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.34.3 SR1: "Data-name-1, data-name-2, data-name-3,
      *> and data-name-4 shall not be subject to any OCCURS clauses." N
      *> has no OCCURS clause of its own: the group G, to which it is
      *> subordinate, has one. N is written with its subscript, which
      *> "Each table element reference shall be subscripted"
      *> (§2023:8.4.2.3.3 SR5) asks for and data-name-1 may have: it
      *> stands for a "User-defined word, including qualification and
      *> subscripting if needed" (§2023:5.2.4). So SR1 alone refuses
      *> the marked line. Fails if only an item whose own entry has the
      *> OCCURS clause is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINOCCG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "LINOCCGF".
       DATA DIVISION.
       FILE SECTION.
<<     FD  F LINAGE IS N (1) LINES.
       01  F-REC PIC X.
       WORKING-STORAGE SECTION.
       01  T.
           05  G OCCURS 3.
               10  N PIC 99 VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "MAIN"
           STOP RUN.
