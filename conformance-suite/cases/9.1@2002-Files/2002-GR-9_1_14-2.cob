      *>--- conformance-case
      *> id: 2002-GR-9_1_14-2
      *> rules: [2002-GR-9.1.14-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.14 GR2 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHRRO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FW ASSIGN TO "SHRFILE"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-W.
           SELECT F1 ASSIGN TO "SHRFILE"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-1.
           SELECT F2 ASSIGN TO "SHRFILE"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-2.
           SELECT F3 ASSIGN TO "SHRFILE"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-3.
       DATA DIVISION.
       FILE SECTION.
       FD  FW.
       01  RW PIC X(10).
       FD  F1.
       01  R1 PIC X(10).
       FD  F2.
       01  R2 PIC X(10).
       FD  F3.
       01  R3 PIC X(10).
       WORKING-STORAGE SECTION.
       01  ST-W PIC XX.
       01  ST-1 PIC XX.
       01  ST-2 PIC XX.
       01  ST-3 PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FW
           MOVE "ALPHA" TO RW
           WRITE RW
           CLOSE FW
           OPEN INPUT SHARING WITH READ ONLY F1
           IF ST-1 (1:1) = "0"
               DISPLAY "OPEN1 OK"
           ELSE
               DISPLAY "OPEN1 FAILED"
           END-IF
           OPEN INPUT SHARING WITH READ ONLY F2
           IF ST-2 (1:1) = "0"
               DISPLAY "OPEN2 OK"
           ELSE
               DISPLAY "OPEN2 FAILED"
           END-IF
           OPEN I-O SHARING WITH ALL OTHER F3
           IF ST-3 (1:1) = "0"
               DISPLAY "OPEN3 OK"
           ELSE
               DISPLAY "OPEN3 FAILED"
           END-IF
           READ F1
               AT END DISPLAY "F1 EOF"
               NOT AT END DISPLAY R1
           END-READ
           READ F2
               AT END DISPLAY "F2 EOF"
               NOT AT END DISPLAY R2
           END-READ
           CLOSE F1 F2
           STOP RUN.
