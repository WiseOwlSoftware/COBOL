      *>--- conformance-case
      *> id: value-of-item-of-an-index-group-85
      *> rules: [1985-SR-VII.3.9.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: value-of-item-of-an-index-group-85-control
      *> source-format: fixed
      *>---
      *> §1985:VII.3.9.3 SR1: "nor can data-name-1 be an item
      *> described with the USAGE IS INDEX clause". A-IX has no USAGE
      *> clause of its own: that of its group "applies to each
      *> elementary item in the group" (§1985:VI.5.14.4 GR1). Fails
      *> if a compiler reads only the clauses of the entry of A-IX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M607VOF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "M607VOF.DAT".
       DATA DIVISION.
       FILE SECTION.
<<     FD  F1 VALUE OF SUITE-LABEL-ITEM-2 IS A-IX.
       01  F1-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  G-IX USAGE IS INDEX.
           05  A-IX.
       01  G-ID USAGE IS DISPLAY.
           05  A-ID PIC X(9) VALUE "FILE3".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
