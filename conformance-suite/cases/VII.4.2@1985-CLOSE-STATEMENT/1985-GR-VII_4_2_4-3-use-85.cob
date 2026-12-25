      *>--- conformance-case
      *> id: 1985-GR-VII_4_2_4-3-use-85
      *> rules: [1985-GR-VII.4.2.4-3, 1985-FMT-VII.2.3.2,
      *>     1985-GR-VII.4.3.4-5]
      *> accept: [85]
      *> requires: [A.3-28, A.3-29, A.3-30]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.2.4 GR3: "The file is locked and cannot be
      *> opened again during this execution of this run unit"
      *> CLOSE UNIT, CLOSE REEL FOR REMOVAL and CLOSE WITH NO REWIND
      *> per the table; CLOSE WITH LOCK locks the file so that the
      *> OPEN that follows ends 38.
      *> Sibling of the withdrawn 1985-GR-VII_4_2_4-3 (kb/Work
      *> PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLOSETU.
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
           STOP RUN.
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
           STOP RUN.
       READ-PARA.
           READ F1 AT END MOVE "Y" TO EOF-SW.
           IF EOF-SW = "N" DISPLAY R1.
