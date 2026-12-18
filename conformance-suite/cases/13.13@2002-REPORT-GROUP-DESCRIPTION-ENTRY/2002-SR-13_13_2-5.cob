      *>--- conformance-case
      *> id: 2002-SR-13_13_2-5
      *> rules: [2002-SR-13.13.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.13.2 SR5 (Report group description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPEL1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-X      PIC X(5) VALUE "DATA1".
       01  WS-CNT    PIC 9(2) VALUE 0.
       REPORT SECTION.
       RD  R1.
       01  TYPE REPORT HEADING.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(5) VALUE "HEAD1".
       01  DTL TYPE DETAIL.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(5) SOURCE WS-X.
       01  TYPE REPORT FOOTING.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(5) VALUE "FOOT1".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE R1
           GENERATE DTL
           ADD 1 TO WS-CNT
           MOVE "DATA2" TO WS-X
           GENERATE DTL
           ADD 1 TO WS-CNT
           TERMINATE R1
           CLOSE RPT-FILE
           DISPLAY "GENERATED " WS-CNT
           DISPLAY "DONE"
           STOP RUN.
