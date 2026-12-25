*>--- conformance-case
*> id: g2023-suppress-when-other-category
*> rules: [SR-12.4.5.6.3-7]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: g2023-suppress-when-other-category-control
*> source-format: free
*>---
*> §2023:12.4.5.6.3 SR7 - "shall be of the same category as data-name-1 or data-name-2": the literal
*> is national and R-A1 is alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1072NGB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB1072NGB.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS R-KEY
               ALTERNATE RECORD KEY IS R-A1 SUPPRESS WHEN N"5" *> <<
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
