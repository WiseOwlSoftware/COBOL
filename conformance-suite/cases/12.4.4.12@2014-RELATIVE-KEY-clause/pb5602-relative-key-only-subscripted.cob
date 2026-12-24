*>--- conformance-case
*> id: pb5602-relative-key-only-subscripted
*> rules: [2014-SR-12.4.4.7.2-1, 2014-SR-12.4.4.12.2-1]
*> flag: {kind: syntax, at: [2014]}
*> control: pb5602-relative-key-only-subscripted-control
*> source-format: free
*>---
*> Data-name-1 of RELATIVE KEY is subscripted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5602N6.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb5602-relative-key-subscripted-refused.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK(2) *> <<
               .
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(3).
       WORKING-STORAGE SECTION.
       01 RKT.
          05 RK PIC 9(2) OCCURS 3.
       01 FST.
          05 FS PIC XX OCCURS 2.
       01 WS-I   PIC 9 VALUE 1.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           CLOSE F1
           STOP RUN.
