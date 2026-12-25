      *>--- conformance-case
      *> id: 1985-FMT-VII_4_2_2-use-85
      *> rules: [1985-FMT-VII.4.2.2]
      *> accept: [85]
      *> requires: [A.3-28, A.3-29, A.3-30]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.1.3.5: "an OPEN statement is attempted on a file
      *> previously closed with lock"
      *> The CLOSE formats (WITH NO REWIND, WITH LOCK) and the lock:
      *> OPEN of a file closed with lock ends 38, shown in the USE
      *> procedure of F2. FOR is an optional word of [ FOR REMOVAL ];
      *> it is written once and left out once.
      *> Sibling of the withdrawn 1985-FMT-VII_4_2_2 (kb/Work PB6880,
      *> PB6883, PB6888): the critical I-O status is displayed inside
      *> a USE procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLOSETF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "CLOSEF1"
               FILE STATUS IS ST1.
           SELECT F2 ASSIGN TO "CLOSEF2"
               FILE STATUS IS ST2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 LABEL RECORDS ARE STANDARD.
       01  R1 PIC X(5).
       FD  F2 LABEL RECORDS ARE STANDARD.
       01  R2 PIC X(5).
       WORKING-STORAGE SECTION.
       01  ST1 PIC XX.
       01  ST2 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       F2-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F2.
       F2-ERR-1.
           DISPLAY "F2 STATUS " ST2.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       P1.
           OPEN OUTPUT F1 F2.
           MOVE "HELLO" TO R1.
           WRITE R1.
           MOVE "WORLD" TO R2.
           WRITE R2.
           CLOSE F1 WITH NO REWIND F2.
           OPEN INPUT F1 F2.
           READ F1 AT END DISPLAY "EOF1".
           DISPLAY R1.
           READ F2 AT END DISPLAY "EOF2".
           DISPLAY R2.
           IF ST1 = "99"
               CLOSE F1 REEL
               CLOSE F1 REEL REMOVAL
               CLOSE F1 UNIT FOR REMOVAL.
           CLOSE F1 F2 WITH LOCK.
           DISPLAY "CLOSED " ST1 ST2.
           OPEN INPUT F2.
           STOP RUN.
