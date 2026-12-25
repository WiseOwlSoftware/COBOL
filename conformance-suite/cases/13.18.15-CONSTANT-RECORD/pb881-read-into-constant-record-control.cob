      *>--- conformance-case
      *> id: pb881-read-into-constant-record-control
      *> rules: [SR-13.18.15.3-2, 2014-SR-13.18.15.2-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of pb881-read-into-constant-record: the same
      *> program; the receiving item is no constant record. Accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB881NRI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb881nri.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR PIC X(5).
       WORKING-STORAGE SECTION.
       01  CA PIC X(5) CONSTANT RECORD VALUE "aaaaa".
       01  WA PIC X(5) VALUE "wwwww".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "fffff" TO FR
           WRITE FR
           CLOSE F
           OPEN INPUT F
           READ F INTO WA AT END DISPLAY "END" END-READ
           CLOSE F
           IF CA = "aaaaa" AND WA = "fffff"
               DISPLAY "THE CONSTANT IS UNCHANGED"
           END-IF
           STOP RUN.
