      *>--- conformance-case
      *> id: 2002-SR-14_8_42_2-2
      *> rules: [2002-SR-14.8.42.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.42.2 SR2 (TERMINATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE IS GLOBAL
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  RPT-DTL TYPE IS DETAIL.
           05  LINE NUMBER IS PLUS 1.
               10  COLUMN NUMBER IS 1 PIC X(4) VALUE "LINE".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           DISPLAY "INITIATED"
           CALL "INNERP"
           DISPLAY "BACK IN OUTER"
           CLOSE RPT-FILE
           DISPLAY "CLOSED"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       PROCEDURE DIVISION.
       INNER-PARA.
           DISPLAY "IN INNER"
           TERMINATE RPT
           DISPLAY "TERMINATED"
           EXIT PROGRAM.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
