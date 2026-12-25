      *>--- conformance-case
      *> id: set-second-receiver-not-an-integer
      *> rules: [SR-14.9.39.3-1, 2014-SR-14.9.35.2-1,
      *>    2002-SR-14.8.35.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: set-second-receiver-not-an-integer-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR1 (§2014:14.9.35.2 SR1, §2002:14.8.35.2
      *> SR1), format 1: "Identifier-1 shall reference a data item of
      *> class index or an integer data item." N, the first receiver of
      *> the marked statement, is an integer data item, and R, the
      *> second one, has a decimal place. Fails if only the first
      *> receiver is checked. (The 1985 rule has
      *> set-second-identifier-1-not-an-integer-85.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETINT2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E PIC X OCCURS 9 INDEXED BY IX.
       01  N PIC 9 VALUE 0.
       01  R PIC 9V9 VALUE 0.
       01  M PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 3
<<         SET N R TO IX
           IF N = 3 DISPLAY "FIRST" END-IF
           IF M = 3 DISPLAY "SECOND" END-IF
           STOP RUN.
