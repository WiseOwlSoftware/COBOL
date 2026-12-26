      *>--- conformance-case
      *> id: e85-status-46-after-status-46
      *> rules: [1985-GR-VII.1.3.5-L2.4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5, I-O status 46: "A sequential READ statement is
      *> attempted on a file open in the input or I-O mode and no valid
      *> next record has been established because: 1) The preceding READ
      *> statement was unsuccessful but did not cause an at end
      *> condition, or 2) The preceding READ statement caused an at end
      *> condition."
      *> F is an external file of one record, so programs A and B share
      *> its file connector. A reads the record (00) and the end of the
      *> file (10); its third READ gives 46 by 2). That READ was
      *> unsuccessful and caused no at end condition, so the READ of B
      *> gives 46 by 1), and its AT END phrase does not take it.
      *> Fails if a READ after a READ that ended with 46 tries the file
      *> again and gives 10 (B AT END).
      *> The USE procedure of A calls B before it returns, and the USE
      *> procedure of B, another one (§1985:VII.4.6.4 GR7), ends the
      *> run unit, so what the implementor does after a critical status
      *> decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85S46A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "E85S46.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS STA.
       DATA DIVISION.
       FILE SECTION.
       FD  F IS EXTERNAL.
       01  FR PIC X(4).
       WORKING-STORAGE SECTION.
       01  STA PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DA SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       DA-P.
           DISPLAY "A USE " STA.
           CALL "E85S46B".
           DISPLAY "BACK FROM B".
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F.
           MOVE "REC1" TO FR.
           WRITE FR.
           CLOSE F.
           OPEN INPUT F.
           READ F AT END DISPLAY "EARLY END".
           DISPLAY "A FIRST READ " STA.
           READ F AT END DISPLAY "A AT END " STA.
           READ F AT END DISPLAY "A AT END AGAIN " STA.
           DISPLAY "A GOES ON".
           STOP RUN.
       END PROGRAM E85S46A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85S46B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "E85S46.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS STB.
       DATA DIVISION.
       FILE SECTION.
       FD  F IS EXTERNAL.
       01  FR PIC X(4).
       WORKING-STORAGE SECTION.
       01  STB PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DB SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       DB-P.
           DISPLAY "B USE " STB.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           READ F AT END DISPLAY "B AT END " STB.
           DISPLAY "B GOES ON".
       M2.
           EXIT PROGRAM.
       END PROGRAM E85S46B.
