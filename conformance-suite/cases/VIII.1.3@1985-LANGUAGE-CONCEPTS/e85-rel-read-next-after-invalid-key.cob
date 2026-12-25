      *>--- conformance-case
      *> id: e85-rel-read-next-after-invalid-key
      *> rules: [1985-GR-VIII.1.3.4-L2.5, 1985-GR-III.2-p108,
      *>    1985-GR-VIII.4.5.4-12]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VIII.1.3.4 GRL2.5 e2: I-O status 46, a sequential READ
      *> is attempted "and no valid next record has been established
      *> because" "The preceding READ statement was unsuccessful but
      *> did not cause an at end condition". The random READ of record
      *> 5, which does not exist, gives the invalid key condition, 23.
      *> READ NEXT then has no valid next record: 46, though record 2
      *> follows record 1. The status is shown in the USE procedure,
      *> which ends the run, so what the implementor does after a
      *> critical status decides nothing. A compiler that keeps the
      *> position of the READ before gives TWO2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85A21.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT L ASSIGN TO "E85A21.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS LK
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  L.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01  LK PIC 99.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON L.
       D1-P.
           DISPLAY "USE " ST.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT L.
           MOVE 1 TO LK.
           MOVE "ONE1" TO R.
           WRITE R INVALID KEY DISPLAY "W1 INVALID".
           MOVE 2 TO LK.
           MOVE "TWO2" TO R.
           WRITE R INVALID KEY DISPLAY "W2 INVALID".
           CLOSE L.
           OPEN INPUT L.
           READ L NEXT RECORD AT END DISPLAY "EARLY END".
           DISPLAY "NEXT " R.
           MOVE 5 TO LK.
           READ L INVALID KEY DISPLAY "RANDOM " ST.
           READ L NEXT RECORD
               AT END DISPLAY "AT END"
               NOT AT END DISPLAY "NEXT " R.
           STOP RUN.
