      *>--- conformance-case
      *> id: e85-idx-statement-not-permitted-in-mode
      *> rules: [1985-GR-IX.4.4.4-4, 1985-GR-IX.1.3.4-L2.5, 1985-GR-IX.4.5.4-1,
      *>    1985-GR-IX.4.7.4-1, 1985-GR-IX.4.6.4-1]
      *> accept: [85]
      *> requires: [A.3-31, A.3-32, A.3-34, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.4.4 GR4. Table 2 of the OPEN statement has an empty
      *> cell for each pair of a statement and an open mode below. The
      *> statement is unsuccessful, and the USE procedure of the file
      *> shows the I-O status (§1985:IX.1.3.4, the logic errors): 47 for
      *> READ and START, 48 for WRITE, 49 for DELETE and REWRITE.
      *> The first digit of the status alone is shown for two statements.
      *> A sequential WRITE to a file open in the I-O mode:
      *> §1985:IX.1.3.4 gives 48 for a file that is not open in the I-O,
      *> output, or extend mode, and this one is open in the I-O mode
      *> (§2002:F.1 item 3: the previous standard does not say which
      *> status it is). A REWRITE in the extend mode: the mode is that of
      *> sequential access, no READ statement can come before the
      *> REWRITE, and 43 describes that too.
      *> Each USE procedure executes the next statement, for a file that
      *> no USE procedure in progress belongs to. A compiler that lets
      *> one of the statements succeed shows a line that begins with
      *> SUCCESSFUL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DIPM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT X1 ASSIGN TO "S7DIPM1.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS X1-K
               FILE STATUS IS S1.
           SELECT X2 ASSIGN TO "S7DIPM2.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS X2-K
               FILE STATUS IS S2.
           SELECT X3 ASSIGN TO "S7DIPM3.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS X3-K
               FILE STATUS IS S3.
           SELECT X4 ASSIGN TO "S7DIPM4.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS X4-K
               FILE STATUS IS S4.
           SELECT X5 ASSIGN TO "S7DIPM5.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS X5-K
               FILE STATUS IS S5.
           SELECT X6 ASSIGN TO "S7DIPM6.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS X6-K
               FILE STATUS IS S6.
           SELECT X7 ASSIGN TO "S7DIPM7.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS X7-K
               FILE STATUS IS S7.
           SELECT X8 ASSIGN TO "S7DIPM8.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS X8-K
               FILE STATUS IS S8.
           SELECT X9 ASSIGN TO "S7DIPM9.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS X9-K
               FILE STATUS IS S9.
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
       FD  X3.
       01  X3-R.
           05 X3-K PIC X(2).
           05 X3-V PIC X(2).
       FD  X4.
       01  X4-R.
           05 X4-K PIC X(2).
           05 X4-V PIC X(2).
       FD  X5.
       01  X5-R.
           05 X5-K PIC X(2).
           05 X5-V PIC X(2).
       FD  X6.
       01  X6-R.
           05 X6-K PIC X(2).
           05 X6-V PIC X(2).
       FD  X7.
       01  X7-R.
           05 X7-K PIC X(2).
           05 X7-V PIC X(2).
       FD  X8.
       01  X8-R.
           05 X8-K PIC X(2).
           05 X8-V PIC X(2).
       FD  X9.
       01  X9-R.
           05 X9-K PIC X(2).
           05 X9-V PIC X(2).
       WORKING-STORAGE SECTION.
       01  S1 PIC XX.
       01  S2 PIC XX.
       01  S3 PIC XX.
       01  S4 PIC XX.
       01  S5 PIC XX.
       01  S6 PIC XX.
       01  S7 PIC XX.
       01  S8 PIC XX.
       01  S9 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON X1.
       D1-P.
           DISPLAY "DELETE FROM INPUT " S1.
           MOVE "K2V2" TO X2-R.
           WRITE X2-R.
           DISPLAY "SUCCESSFUL: WRITE TO INPUT".
           STOP RUN.
       D2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON X2.
       D2-P.
           DISPLAY "WRITE TO INPUT " S2.
           START X3 KEY IS EQUAL TO X3-K.
           DISPLAY "SUCCESSFUL: START ON OUTPUT".
           STOP RUN.
       D3 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON X3.
       D3-P.
           DISPLAY "START ON OUTPUT " S3.
           READ X4.
           DISPLAY "SUCCESSFUL: READ OF OUTPUT".
           STOP RUN.
       D4 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON X4.
       D4-P.
           DISPLAY "READ OF OUTPUT " S4.
           MOVE "K2V2" TO X5-R.
           REWRITE X5-R.
           DISPLAY "SUCCESSFUL: REWRITE TO OUTPUT".
           STOP RUN.
       D5 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON X5.
       D5-P.
           DISPLAY "REWRITE TO OUTPUT " S5.
           MOVE "K2V2" TO X6-R.
           WRITE X6-R.
           DISPLAY "SUCCESSFUL: SEQUENTIAL WRITE TO I-O".
           STOP RUN.
       D6 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON X6.
       D6-P.
           DISPLAY "SEQUENTIAL WRITE TO I-O " S6 (1:1).
           READ X7.
           DISPLAY "SUCCESSFUL: READ OF EXTEND".
           STOP RUN.
       D7 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON X7.
       D7-P.
           DISPLAY "READ OF EXTEND " S7.
           START X8 KEY IS EQUAL TO X8-K.
           DISPLAY "SUCCESSFUL: START ON EXTEND".
           STOP RUN.
       D8 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON X8.
       D8-P.
           DISPLAY "START ON EXTEND " S8.
           MOVE "K2V2" TO X9-R.
           REWRITE X9-R.
           DISPLAY "SUCCESSFUL: REWRITE TO EXTEND".
           STOP RUN.
       D9 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON X9.
       D9-P.
           DISPLAY "REWRITE TO EXTEND " S9 (1:1).
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT X1.
           MOVE "K1V1" TO X1-R.
           WRITE X1-R.
           CLOSE X1.
           OPEN INPUT X1.
           OPEN OUTPUT X2.
           MOVE "K1V1" TO X2-R.
           WRITE X2-R.
           CLOSE X2.
           OPEN INPUT X2.
           OPEN OUTPUT X3.
           OPEN OUTPUT X4.
           OPEN OUTPUT X5.
           OPEN OUTPUT X6.
           MOVE "K1V1" TO X6-R.
           WRITE X6-R.
           CLOSE X6.
           OPEN I-O X6.
           OPEN OUTPUT X7.
           MOVE "K1V1" TO X7-R.
           WRITE X7-R.
           CLOSE X7.
           OPEN EXTEND X7.
           OPEN OUTPUT X8.
           MOVE "K1V1" TO X8-R.
           WRITE X8-R.
           CLOSE X8.
           OPEN EXTEND X8.
           OPEN OUTPUT X9.
           MOVE "K1V1" TO X9-R.
           WRITE X9-R.
           CLOSE X9.
           OPEN EXTEND X9.
           DISPLAY "OPEN " S1 " " S2 " " S3 " " S4 " " S5
               " " S6 " " S7 " " S8 " " S9.
           MOVE "K1V1" TO X1-R.
           DELETE X1 RECORD.
           DISPLAY "SUCCESSFUL: DELETE FROM INPUT".
           STOP RUN.
