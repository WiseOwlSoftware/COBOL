      *>--- conformance-case
      *> id: pb7007_linage_violation_latch_2002
      *> rules: [GR-13.18.34.4-6]
      *> accept: {from: 2002}
      *> requires: [A.3-37, A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7007 - the 2002 and later continuation of a LINAGE
      *> violation, the edition twin of
      *> VII.3.7@1985-LINAGE-CLAUSE/pb7007_linage_violation_then_advancing_page_85.
      *> §2023:13.18.34.4 GR6 (cite.py: OK): after a value that does
      *> not conform, "the LINAGE-COUNTER is set to 0 and remains at
      *> that value until the file is closed; and all subsequent WRITE
      *> statements referencing the file cause the EC-I-O-LINAGE
      *> exception condition to continue to exist until the file is
      *> closed" (§2002:13.16.32.3 GR6 the same, cite.py: OK).
      *> No I-O status value is specified for EC-I-O-LINAGE (9.1.13), so
      *> the USE procedure reports any unsuccessful status as ER.
      *> Derivation: O1 00; W1 00, counter 2; W2 (W-N 0) ER, counter
      *> 0; W3 ER; W4 (W-N 5 again, ADVANCING PAGE) ER, counter 0,
      *> since the exception continues to exist; W5 ER; C1 00.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7007B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB7007B.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 LINAGE IS W-N LINES WITH FOOTING AT W-F.
       01  F1R PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       01  W-N PIC 99 VALUE 5.
       01  W-F PIC 99 VALUE 3.
       01  LC PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D1P.
           IF ST = "00"
               DISPLAY "USE 00"
           ELSE
               DISPLAY "USE ER"
               MOVE "ER" TO ST
           END-IF.
       END DECLARATIVES.
       MAIN SECTION.
       P0.
           OPEN OUTPUT F1.
           DISPLAY "O1 " ST.
           MOVE "L1  " TO F1R.
           WRITE F1R.
           MOVE LINAGE-COUNTER OF F1 TO LC.
           DISPLAY "W1 " ST " " LC.
           MOVE 0 TO W-N.
           MOVE "L2  " TO F1R.
           WRITE F1R AFTER ADVANCING PAGE.
           MOVE LINAGE-COUNTER OF F1 TO LC.
           DISPLAY "W2 " ST " " LC.
           MOVE "L3  " TO F1R.
           WRITE F1R.
           MOVE LINAGE-COUNTER OF F1 TO LC.
           DISPLAY "W3 " ST " " LC.
           MOVE 5 TO W-N.
           MOVE "L4  " TO F1R.
           WRITE F1R AFTER ADVANCING PAGE.
           MOVE LINAGE-COUNTER OF F1 TO LC.
           DISPLAY "W4 " ST " " LC.
           MOVE "L5  " TO F1R.
           WRITE F1R.
           MOVE LINAGE-COUNTER OF F1 TO LC.
           DISPLAY "W5 " ST " " LC.
           CLOSE F1.
           DISPLAY "C1 " ST.
           STOP RUN.
