      *>--- conformance-case
      *> id: pb6752-seq-write-rewrite-status-use-85
      *> rules: [1985-SR-VII.4.5.3-2, 1985-GR-III.2-p110]
      *> accept: [85]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.5.4 GR2: "must have been a successfully executed
      *> READ statement"
      *> A program contained in the program that describes the file
      *> writes and rewrites its records through the global names
      *> without describing them again, and the I-O status of the
      *> file is updated for them; a REWRITE after OPEN I-O with no
      *> READ ends 43.
      *> Sibling of the withdrawn pb6752-seq-write-rewrite-status
      *> (kb/Work PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6752Z.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "pb6752s.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SST.
       DATA DIVISION.
       FILE SECTION.
       FD  SF.
       01  SREC IS GLOBAL PIC X(8).
       WORKING-STORAGE SECTION.
       01  SST PIC XX.
       01  STAGE PIC X(8) IS GLOBAL.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON SF.
       D1-P.
           DISPLAY "USE " SST.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT SF.
           MOVE "FIRST   " TO STAGE.
           MOVE "ZZ" TO SST.
           CALL "PB6752ZW".
           DISPLAY "W1 " SST.
           MOVE "SECOND  " TO STAGE.
           MOVE "ZZ" TO SST.
           CALL "PB6752ZW".
           DISPLAY "W2 " SST.
           CLOSE SF.
           OPEN I-O SF.
           READ SF AT END DISPLAY "EOF".
           MOVE "ZZ" TO SST.
           CALL "PB6752ZR".
           DISPLAY "R1 " SST.
           CLOSE SF.
           OPEN INPUT SF.
           READ SF AT END DISPLAY "EOF".
           DISPLAY "[" SREC "]".
           READ SF AT END DISPLAY "EOF".
           DISPLAY "[" SREC "]".
           CLOSE SF.
           OPEN I-O SF.
           REWRITE SREC.
           DISPLAY "UNREACHED".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6752ZW.
       PROCEDURE DIVISION.
       WR-PARA.
           MOVE STAGE TO SREC.
           WRITE SREC.
           EXIT PROGRAM.
       END PROGRAM PB6752ZW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6752ZR.
       PROCEDURE DIVISION.
       RW-PARA.
           MOVE "CHANGED " TO SREC.
           REWRITE SREC.
           EXIT PROGRAM.
       END PROGRAM PB6752ZR.
       END PROGRAM PB6752Z.
