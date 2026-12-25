      *>--- conformance-case
      *> id: FMT-14_9_6_2
      *> rules: [FMT-14.9.6.2, GR-14.9.6.1-p1]
      *> accept: {from: 2023}
      *> requires: [A.3-28, A.3-29, A.3-30]
      *> source-format: fixed
      *>---
      *> §2023:14.9.6.2, the general format of the CLOSE statement: one
      *> file and several files in one statement, without a phrase, and
      *> with REEL, REMOVAL and NO REWIND, the optional words FOR and
      *> WITH left out.
      *> CLOSE F1 F2 closes both files (status 00), so that both open
      *> again and give their records. CLOSE F1 REEL REMOVAL F2 NO
      *> REWIND is successful: the first character of each status is 0
      *> (the second one depends on the device). REEL does not close F1,
      *> so the CLOSE statement after it is successful too, with status
      *> 00. Fails if a phrase is refused without its optional word, or
      *> if the statement is applied to one of the files only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLOSEMUL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "CLOSEF1.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS S1.
           SELECT F2 ASSIGN TO "CLOSEF2.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS S2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(5).
       FD  F2.
       01  R2 PIC X(5).
       WORKING-STORAGE SECTION.
       01  S1 PIC XX.
       01  S2 PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1 F2
           MOVE "ALPHA" TO R1
           WRITE R1
           MOVE "BRAVO" TO R2
           WRITE R2
           CLOSE F1 F2
           DISPLAY "CLOSE " S1 " " S2
           OPEN INPUT F1 F2
           READ F1
           READ F2
           DISPLAY R1 " " R2
           CLOSE F1 F2
           DISPLAY "CLOSE " S1 " " S2
           OPEN OUTPUT F1 F2
           CLOSE F1 REEL REMOVAL F2 NO REWIND
           DISPLAY "PHRASES " S1(1:1) " " S2(1:1)
           CLOSE F1
           DISPLAY "CLOSE " S1
           STOP RUN.
