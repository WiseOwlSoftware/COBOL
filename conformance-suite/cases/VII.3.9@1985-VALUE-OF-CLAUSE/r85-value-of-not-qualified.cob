      *>--- conformance-case
      *> id: r85-value-of-not-qualified
      *> rules: [1985-SR-VII.3.9.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-value-of-not-qualified-control
      *> source-format: fixed
      *>---
      *> §1985:VII.3.9.3 SR1: "Data-name-1 should be qualified when
      *> necessary, but cannot be subscripted, nor can data-name-1 be
      *> an item described with the USAGE IS INDEX clause." Two items
      *> have the name W-N, and the clause does not qualify it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85AKF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85AKF1.DAT".
       DATA DIVISION.
       FILE SECTION.
<<     FD  F1 VALUE OF SUITE-LABEL-ITEM-2 IS W-N.
       01  F1-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  W-A.
           05  W-N PIC X(9) VALUE "FILE1".
       01  W-B.
           05  W-N PIC X(9) VALUE "FILE2".
       01  W-T.
           05  W-E PIC X(9) OCCURS 2 TIMES.
       01  W-IX USAGE IS INDEX.
       01  W-ID PIC X(9) VALUE "FILE3".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
