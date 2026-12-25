      *>--- conformance-case
      *> id: 2014-SR-12_4_4_11_2-1-2
      *> rules: [2014-SR-12.4.4.11.2-1]
      *> flag: {kind: syntax, at: [2014]}
      *> control: 2014-SR-12_4_4_11_2-1-2-control
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> §2014:12.4.4.11.2 SR1 - "Data-name-1 and data-name-2 shall not
      *> be subscripted": K, an item of the SOURCE phrase, is
      *> subscripted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D11AB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "D11AB.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
<<             RECORD KEY IS PK SOURCE IS D K(1)
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05 T OCCURS 2.
              10 K PIC X(3).
           05 D PIC X(2).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
