      *>--- conformance-case
      *> id: e85-rel-rewrite-size-not-allowed
      *> rules: [1985-GR-VIII.4.6.4-12, 1985-GR-VIII.1.3.4-L2.5,
      *>    1985-GR-VII.3.8.4-10]
      *> accept: [85]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:VII.3.8.4 GR10: a REWRITE with a number of characters in
      *> the DEPENDING ON item that is less than integer-2 or greater
      *> than integer-3 is unsuccessful.
      *> §1985:VIII.4.6.4 GR12, a record larger than the largest or
      *> smaller than the smallest one of the RECORD IS VARYING clause:
      *> "the execution of the REWRITE statement is unsuccessful, the
      *> updating operation does not take place, the contents of the
      *> record area are unaffected". The limits are 4 and 10; the
      *> records have 3 (F1) and 11 (F2) characters. The I-O status is
      *> 44 (§1985:VIII.1.3.4). Each USE procedure shows the status and
      *> the record area, closes its file and reads all of it back: the
      *> one record written before, K1OLD1. A compiler that cuts or
      *> pads the record and does the REWRITE shows it when the file is
      *> read back. The first USE procedure goes on with the second
      *> file and the last one ends the run, so what the implementor
      *> does after a critical status decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85B04.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "E85B04A.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS K1
               FILE STATUS IS ST1.
           SELECT F2 ASSIGN TO "E85B04B.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS K2
               FILE STATUS IS ST2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
               RECORD IS VARYING IN SIZE FROM 4 TO 10 CHARACTERS
               DEPENDING ON L1.
       01  R1.
           05 V1 PIC X(10).
       FD  F2
               RECORD IS VARYING IN SIZE FROM 4 TO 10 CHARACTERS
               DEPENDING ON L2.
       01  R2.
           05 V2 PIC X(10).
       WORKING-STORAGE SECTION.
       01  ST1 PIC XX.
       01  L1 PIC 99.
       01  K1 PIC 9.
       01  ST2 PIC XX.
       01  L2 PIC 99.
       01  K2 PIC 9.
       01  L-X PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D1-P.
           DISPLAY "SIZE 3 " ST1 " " R1.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1 NEXT RECORD AT END DISPLAY "EARLY END".
           MOVE L1 TO L-X.
           DISPLAY "FILE " L-X " " R1 (1:6).
           READ F1 NEXT RECORD
               AT END DISPLAY "END"
               NOT AT END DISPLAY "MORE " R1.
           OPEN I-O F2.
           MOVE 1 TO K2.
           MOVE "K1NEWNEWNE" TO R2.
           MOVE 11 TO L2.
           REWRITE R2.
           DISPLAY "REWRITE OF 11 DONE".
           STOP RUN.
       D2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F2.
       D2-P.
           DISPLAY "SIZE 11 " ST2 " " R2.
           CLOSE F2.
           OPEN INPUT F2.
           READ F2 NEXT RECORD AT END DISPLAY "EARLY END".
           MOVE L2 TO L-X.
           DISPLAY "FILE " L-X " " R2 (1:6).
           READ F2 NEXT RECORD
               AT END DISPLAY "END"
               NOT AT END DISPLAY "MORE " R2.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F1.
           MOVE 1 TO K1.
           MOVE "K1OLD1" TO R1.
           MOVE 6 TO L1.
           WRITE R1 INVALID KEY DISPLAY "LOAD INVALID".
           CLOSE F1.
           OPEN OUTPUT F2.
           MOVE 1 TO K2.
           MOVE "K1OLD1" TO R2.
           MOVE 6 TO L2.
           WRITE R2 INVALID KEY DISPLAY "LOAD INVALID".
           CLOSE F2.
           OPEN I-O F1.
           MOVE 1 TO K1.
           MOVE "K1NEWNEWNE" TO R1.
           MOVE 3 TO L1.
           REWRITE R1.
           DISPLAY "REWRITE OF 3 DONE".
           STOP RUN.
