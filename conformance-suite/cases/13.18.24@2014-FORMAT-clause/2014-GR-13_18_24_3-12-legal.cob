      *>--- conformance-case
      *> id: 2014-GR-13_18_24_3-12-legal
      *> rules: [2014-GR-13.18.24.3-12]
      *> accept: [2014]
      *> requires: [2014-A.4.7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.24.3 GR12 (FORMAT clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Control: the same phrases in either order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D12A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d12.dat" ORGANIZATION SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F IS EXTERNAL
           RECORD VARYING FROM 1 TO 40 CHARACTERS
           FORMAT CHARACTER NUMERIC DATA.
       01  F-REC PIC X(20).
       PROCEDURE DIVISION.
       MAIN.
           CALL "D12B"
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D12B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d12.dat" ORGANIZATION SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F IS EXTERNAL
           RECORD VARYING FROM 1 TO 40 CHARACTERS
           FORMAT NUMERIC CHARACTER DATA.
       01  F-REC PIC X(20).
       PROCEDURE DIVISION.
       MAIN.
           EXIT PROGRAM.
       END PROGRAM D12B.
       END PROGRAM D12A.
