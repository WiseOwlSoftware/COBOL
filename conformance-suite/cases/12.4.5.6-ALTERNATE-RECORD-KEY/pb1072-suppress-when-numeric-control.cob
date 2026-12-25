*>--- conformance-case
*> id: pb1072-suppress-when-numeric-control
*> rules: [SR-12.4.5.6.3-7]
*> accept: {from: 2023}
*> source-format: free
*>---
*> The control of pb1072-suppress-when-numeric:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1072NGK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb1072ngK.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS R-KEY
               ALTERNATE RECORD KEY IS R-A1 SUPPRESS WHEN "555"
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
