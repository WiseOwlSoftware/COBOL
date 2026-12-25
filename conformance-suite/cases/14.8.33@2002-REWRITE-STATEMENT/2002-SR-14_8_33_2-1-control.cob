      *>--- conformance-case
      *> id: 2002-SR-14_8_33_2-1-control
      *> rules: [2002-SR-14.8.33.2-1]
      *> accept: [2002]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-14_8_33_2-1:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWTEST-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "F1DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-REC PIC X(10) VALUE "ABCDEFGHIJ".
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           MOVE SPACE TO F1-REC
           WRITE F1-REC
           CLOSE F1
           OPEN I-O F1
           READ F1
           REWRITE F1-REC FROM WS-REC
           CLOSE F1
           DISPLAY "OK"
           STOP RUN.
