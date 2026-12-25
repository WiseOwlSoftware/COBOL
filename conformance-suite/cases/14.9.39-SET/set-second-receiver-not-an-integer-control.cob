      *>--- conformance-case
      *> id: set-second-receiver-not-an-integer-control
      *> rules: [SR-14.9.39.3-1, 2014-SR-14.9.35.2-1,
      *>    2002-SR-14.8.35.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of set-second-receiver-not-an-integer: both receivers
      *> are integer data items and become 3.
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
           SET N M TO IX
           IF N = 3 DISPLAY "FIRST" END-IF
           IF M = 3 DISPLAY "SECOND" END-IF
           STOP RUN.
