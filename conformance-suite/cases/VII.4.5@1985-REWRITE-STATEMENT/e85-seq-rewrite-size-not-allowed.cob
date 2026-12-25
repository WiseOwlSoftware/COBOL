      *>--- conformance-case
      *> id: e85-seq-rewrite-size-not-allowed
      *> rules: [1985-GR-VII.4.5.4-10, 1985-GR-VII.1.3.1-p2,
      *>    1985-GR-VII.1.3.5-L2.4]
      *> accept: [85]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:VII.4.5.4 GR10, "If the number of character positions
      *> specified in the record referenced by record-name-1 is not
      *> equal to the number of character positions in the record being
      *> replaced, the execution of the REWRITE statement is
      *> unsuccessful, the updating operation does not take place, the
      *> content of the record area is unaffected". The record replaced
      *> has 6 characters; the new ones have 5 (F1) and 8 (F2), both
      *> within the limits 4 to 10. The I-O status is 44
      *> (§1985:VII.1.3.5). Each USE procedure shows the status and the
      *> record area, closes its file and reads all of it back: the one
      *> record written before, K1OLD1. A compiler that rewrites the
      *> record shows it when the file is read back. The first USE
      *> procedure goes on with the second file and the last one ends
      *> the run, so what the implementor does after a critical status
      *> decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85B02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "E85B02A.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST1.
           SELECT F2 ASSIGN TO "E85B02B.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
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
       01  ST2 PIC XX.
       01  L2 PIC 99.
       01  L-X PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D1-P.
           DISPLAY "SIZE 5 " ST1 " " R1.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1 AT END DISPLAY "EARLY END".
           MOVE L1 TO L-X.
           DISPLAY "FILE " L-X " " R1 (1:6).
           READ F1
               AT END DISPLAY "END"
               NOT AT END DISPLAY "MORE " R1.
           OPEN I-O F2.
           READ F2 AT END DISPLAY "EARLY END".
           MOVE "K1NEWNEWNE" TO R2.
           MOVE 8 TO L2.
           REWRITE R2.
           DISPLAY "REWRITE OF 8 DONE".
           STOP RUN.
       D2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F2.
       D2-P.
           DISPLAY "SIZE 8 " ST2 " " R2.
           CLOSE F2.
           OPEN INPUT F2.
           READ F2 AT END DISPLAY "EARLY END".
           MOVE L2 TO L-X.
           DISPLAY "FILE " L-X " " R2 (1:6).
           READ F2
               AT END DISPLAY "END"
               NOT AT END DISPLAY "MORE " R2.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F1.
           MOVE "K1OLD1" TO R1.
           MOVE 6 TO L1.
           WRITE R1.
           CLOSE F1.
           OPEN OUTPUT F2.
           MOVE "K1OLD1" TO R2.
           MOVE 6 TO L2.
           WRITE R2.
           CLOSE F2.
           OPEN I-O F1.
           READ F1 AT END DISPLAY "EARLY END".
           MOVE "K1NEWNEWNE" TO R1.
           MOVE 5 TO L1.
           REWRITE R1.
           DISPLAY "REWRITE OF 5 DONE".
           STOP RUN.
