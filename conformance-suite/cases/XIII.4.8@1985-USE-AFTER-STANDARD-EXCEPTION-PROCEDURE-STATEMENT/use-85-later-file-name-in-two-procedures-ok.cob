      *>--- conformance-case
      *> id: use-85-later-file-name-in-two-procedures-ok
      *> rules: [1985-SR-XIII.4.8.3-3]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of
      *> use-85-later-file-name-in-two-procedures: the second USE
      *> statement names one other report file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M6URPC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RF1 ASSIGN TO "M6URPC1.TXT".
           SELECT RF2 ASSIGN TO "M6URPC2.TXT".
           SELECT RF3 ASSIGN TO "M6URPC3.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RF1 REPORT IS R1.
       FD  RF2 REPORT IS R2.
       FD  RF3 REPORT IS R3.
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE IS DETAIL.
           05  LINE NUMBER IS PLUS 1.
               10  COLUMN NUMBER IS 1 PIC X(4) VALUE "LINE".
       RD  R2.
       01  D2 TYPE IS DETAIL.
           05  LINE NUMBER IS PLUS 1.
               10  COLUMN NUMBER IS 1 PIC X(4) VALUE "LINE".
       RD  R3.
       01  D3 TYPE IS DETAIL.
           05  LINE NUMBER IS PLUS 1.
               10  COLUMN NUMBER IS 1 PIC X(4) VALUE "LINE".
       PROCEDURE DIVISION.
       DECLARATIVES.
       A-S SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RF1 RF2.
       A-P.
           CONTINUE.
       B-S SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RF3.
       B-P.
           CONTINUE.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT RF1 RF2 RF3.
           INITIATE R1 R2 R3.
           GENERATE D1.
           GENERATE D2.
           GENERATE D3.
           TERMINATE R1 R2 R3.
           CLOSE RF1 RF2 RF3.
           DISPLAY "DONE".
           STOP RUN.
