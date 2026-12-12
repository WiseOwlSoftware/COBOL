      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VII_4_2_2-use-85
      *> rules: [1985-FMT-VII.4.2.2]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.1.3.5: "an OPEN statement is attempted on a file
      *> previously closed with lock"
      *> The CLOSE formats (WITH NO REWIND, WITH LOCK) and the lock:
      *> OPEN of a file closed with lock ends 38, shown in the USE
      *> procedure of F2.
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
           EXIT PROGRAM.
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
               CLOSE F1 UNIT FOR REMOVAL.
           CLOSE F1 F2 WITH LOCK.
           DISPLAY "CLOSED " ST1 ST2.
           OPEN INPUT F2.
           EXIT PROGRAM.
       END PROGRAM CLOSETF.
      *>--- test
      *> id: pb140_close_status-use-85
      *> rules: [1985-GR-VII.4.2.4-1, 1985-GR-VII.4.2.4-5, 1985-GR-VII.4.2.4-7]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.2.4 GR1: "A CLOSE statement may only be executed
      *> for a file in an open mode"
      *> §1985:VII.4.2.4 GR7: "the file is removed from the open
      *> mode"
      *> §1985:VII.4.2.4 GR5: "no end-of-file or reel/unit processing
      *> is performed for the file"
      *> §1985:VII.1.3.5: "A CLOSE statement is attempted for a file
      *> not in the open mode"
      *> A CLOSE without REEL or UNIT removes the file from the open
      *> mode (it may be opened again), CLOSE UNIT leaves it open (a
      *> CLOSE follows it successfully), CLOSE of an optional absent
      *> file is successful, and a CLOSE of a file that is not open
      *> ends 42. CLOSE UNIT shows only its status class, 0: it is 07
      *> on a non-reel/unit medium and 00 on a reel/unit one
      *> (§1985:VII.1.3.5, "the referenced file is on a non-reel/unit
      *> medium"), and which medium the ASSIGN literal names is the
      *> implementor's (§1985:VII.2.3.4 GR3).
      *> Sibling of the withdrawn pb140_close_status (kb/Work PB6880,
      *> PB6883, PB6888): the critical I-O status is displayed inside
      *> a USE procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB140CSU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "pb140csu.dat"
               FILE STATUS IS WS-ST.
           SELECT OPTIONAL G ASSIGN TO "pb140csug.dat"
               FILE STATUS IS WS-GT.
       DATA DIVISION.
       FILE SECTION.
       FD S.
       01 S-REC PIC X(8).
       FD G.
       01 G-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 WS-ST PIC XX.
       01 WS-GT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON S.
       D1-P.
           DISPLAY "USE " WS-ST.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-1.
           OPEN OUTPUT S
           DISPLAY "OPENS=" WS-ST
           MOVE "DATA0001" TO S-REC
           WRITE S-REC
           CLOSE S
           DISPLAY "CLOSE1=" WS-ST
           OPEN INPUT S
           DISPLAY "REOPEN=" WS-ST
           CLOSE S UNIT
           DISPLAY "UNIT CLASS " WS-ST (1:1)
           CLOSE S
           DISPLAY "CLOSE3=" WS-ST
           OPEN INPUT G
           DISPLAY "OPTG=" WS-GT
           CLOSE G UNIT
           DISPLAY "GUNIT CLASS " WS-GT (1:1)
           CLOSE G
           DISPLAY "GCLOSE CLASS " WS-GT (1:1)
           CLOSE S
           DISPLAY "UNREACHED"
           EXIT PROGRAM.
       END PROGRAM PB140CSU.
      *>--- test
      *> id: 1985-GR-VII_4_2_4-3
      *> rules: [1985-GR-VII.4.2.4-3]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VII.4.2.4 GR3 (THE CLOSE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLOSET.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO DISKF1
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS F1-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD.
       01  R1 PIC X(7).
       WORKING-STORAGE SECTION.
       01  F1-ST PIC XX.
       01  EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       F1-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F1.
       F1-ERR-P.
           DISPLAY "USE " F1-ST.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-PARA.
           OPEN OUTPUT F1.
           MOVE "REC-ONE" TO R1.
           WRITE R1.
           CLOSE F1 UNIT.
           MOVE "REC-TWO" TO R1.
           WRITE R1.
           CLOSE F1 REEL FOR REMOVAL.
           MOVE "REC-TRE" TO R1.
           WRITE R1.
           CLOSE F1 WITH NO REWIND.
           OPEN INPUT F1.
           PERFORM READ-PARA UNTIL EOF-SW = "Y".
           CLOSE F1 WITH LOCK.
           DISPLAY "LOCK " F1-ST.
           OPEN INPUT F1.
           EXIT PROGRAM.
       READ-PARA.
           READ F1 AT END MOVE "Y" TO EOF-SW.
           IF EOF-SW = "N" DISPLAY R1.
       END PROGRAM CLOSET.
