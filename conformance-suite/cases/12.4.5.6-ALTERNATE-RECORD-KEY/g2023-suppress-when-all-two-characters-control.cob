*>--- conformance-case
*> id: g2023-suppress-when-all-two-characters-control
*> rules: [SR-12.4.5.6.3-7]
*> accept: {from: 2023}
*> source-format: free
*>---
*> The control of g2023-suppress-when-all-two-characters:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1072NGCK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB1072NGCK.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS R-KEY
               ALTERNATE RECORD KEY IS R-A1 SUPPRESS WHEN ALL "5"
               ALTERNATE RECORD KEY IS R-A2
               ALTERNATE RECORD KEY IS R-A3.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 R-KEY PIC X(2).
          05 R-A1  PIC X(3).
          05 R-A2  PIC X(3).
          05 R-A3  PIC X(3).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F CLOSE F.
           STOP RUN.
