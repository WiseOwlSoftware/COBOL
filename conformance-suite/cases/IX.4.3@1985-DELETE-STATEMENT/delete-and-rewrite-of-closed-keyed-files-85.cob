      *>--- conformance-case
      *> id: delete-and-rewrite-of-closed-keyed-files-85
      *> rules: [1985-GR-IX.4.3.4-1, 1985-GR-IX.4.6.4-1,
      *>    1985-GR-VIII.4.6.4-1]
      *> accept: [85]
      *> requires: [A.3-31, A.3-32, A.3-34, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.3.4 GR1 (DELETE), §1985:IX.4.6.4 GR1 (REWRITE) and
      *> §1985:VIII.4.6.4 GR1 (REWRITE, relative): the file "must be
      *> open in the I-O mode at the time of" the "execution of this
      *> statement." Each file was open in the I-O mode and is closed
      *> again when the statement names its record, so the statement is
      *> unsuccessful: §1985:IX.1.3.4 and §1985:VIII.1.3.4 give the I-O
      *> status 49 to a DELETE or REWRITE statement "attempted on a
      *> file not open in the I-O mode".
      *> The USE procedure of each file shows the status and executes
      *> the next statement, for a file that no USE procedure in
      *> progress belongs to. Fails if the mode of the last OPEN
      *> statement still counts after the CLOSE: a line that begins
      *> with SUCCESSFUL is shown, or the status is another.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRWCLOS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT X1 ASSIGN TO "DRWCLO1.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS X1-K
               FILE STATUS IS S1.
           SELECT X2 ASSIGN TO "DRWCLO2.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS X2-K
               FILE STATUS IS S2.
           SELECT R1 ASSIGN TO "DRWCLO3.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS S3.
       DATA DIVISION.
       FILE SECTION.
       FD  X1.
       01  X1-R.
           05 X1-K PIC X(2).
           05 X1-V PIC X(2).
       FD  X2.
       01  X2-R.
           05 X2-K PIC X(2).
           05 X2-V PIC X(2).
       FD  R1.
       01  R1-R PIC X(4).
       WORKING-STORAGE SECTION.
       01  S1 PIC XX.
       01  S2 PIC XX.
       01  S3 PIC XX.
       01  RK PIC 9(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON X1.
       D1-P.
           DISPLAY "DELETE OF A CLOSED INDEXED FILE " S1.
           MOVE "K1V2" TO X2-R.
           REWRITE X2-R.
           DISPLAY "SUCCESSFUL: REWRITE OF A CLOSED INDEXED FILE".
           STOP RUN.
       D2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON X2.
       D2-P.
           DISPLAY "REWRITE OF A CLOSED INDEXED FILE " S2.
           MOVE 1 TO RK.
           MOVE "K1V2" TO R1-R.
           REWRITE R1-R.
           DISPLAY "SUCCESSFUL: REWRITE OF A CLOSED RELATIVE FILE".
           STOP RUN.
       D3 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON R1.
       D3-P.
           DISPLAY "REWRITE OF A CLOSED RELATIVE FILE " S3.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT X1.
           MOVE "K1V1" TO X1-R.
           WRITE X1-R.
           CLOSE X1.
           OPEN OUTPUT X2.
           MOVE "K1V1" TO X2-R.
           WRITE X2-R.
           CLOSE X2.
           OPEN OUTPUT R1.
           MOVE 1 TO RK.
           MOVE "K1V1" TO R1-R.
           WRITE R1-R.
           CLOSE R1.
           OPEN I-O X1 X2 R1.
           DISPLAY "I-O " S1 " " S2 " " S3.
           CLOSE X1 X2 R1.
           DISPLAY "CLOSED " S1 " " S2 " " S3.
           MOVE "K1" TO X1-K.
           DELETE X1 RECORD.
           DISPLAY "SUCCESSFUL: DELETE OF A CLOSED INDEXED FILE".
           STOP RUN.
