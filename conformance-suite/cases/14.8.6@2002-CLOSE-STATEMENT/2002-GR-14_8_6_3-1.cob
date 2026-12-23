      *>--- conformance-case
      *> id: 2002-GR-14_8_6_3-1
      *> rules: [2002-GR-14.8.6.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.6.3 GR1: "If the file connector is not open, the
      *> CLOSE statement is unsuccessful and the I-O status indicator
      *> for the file connector is set to '42'." F1 is opened,
      *> written and closed, status 00; the second CLOSE finds the
      *> file connector not open. The USE procedure shows the status
      *> and ends the run unit, because what follows a critical
      *> status is the implementor's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLOSE42.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "F1DATA"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       F1-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F1.
       F1-ERR-PARA.
           DISPLAY "NOT OPEN " WS-STAT
           STOP RUN.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "RECORD" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           DISPLAY "OPEN " WS-STAT
           CLOSE F1
           DISPLAY "NO DECLARATIVE " WS-STAT
           STOP RUN.
