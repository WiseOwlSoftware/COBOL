*>--- conformance-case
*> id: g2023-suppress-when-all-two-characters
*> rules: [SR-12.4.5.6.3-7]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: g2023-suppress-when-all-two-characters-control
*> source-format: free
*>---
*> §2023:12.4.5.6.3 SR7 - "If ALL literal is specified, the literal shall be one character long":
*> the literal of ALL "55" has two characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1072NGC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB1072NGC.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS R-KEY
               ALTERNATE RECORD KEY IS R-A1 SUPPRESS WHEN ALL "55" *> <<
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
