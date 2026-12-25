      *>--- conformance-case
      *> id: 2014-GR-14_9_45_3-10
      *> rules: [2014-GR-14.9.45.3-10, GR-14.9.49.4-10,
      *>    2002-GR-14.8.45.3-10, 2002-GR-14.5.12.1.5-T14.21, 2014-GR-14.6.12.1.5-T14.26, GR-14.6.13.1.6-T13.37,
      *>    2002-SR-14.8.45.2-10, 2014-SR-14.9.45.2-10,
      *>    SR-14.9.49.3-10]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.11, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:14.9.45.3 GR10 (USE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r23 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-REPORT EC-FLOW-REPORT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLOWRPT3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT1 ASSIGN TO "flow1.rpt".
           SELECT PRT2 ASSIGN TO "flow2.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT1 REPORT IS R1.
       FD  PRT2 REPORT IS R2.
       WORKING-STORAGE SECTION.
       01  WS-BR  PIC 9 VALUE 0.
       01  WS-E   PIC X.
       01  WS-LC  PIC Z9.
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "A".
       RD  R2.
       01  D2 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       DECLARATIVES.
       BR1 SECTION.
           USE BEFORE REPORTING D1.
       BR1-P.
           ADD 1 TO WS-BR
           MOVE WS-BR TO WS-E
           DISPLAY "BEFORE D1 " WS-E.
           IF WS-BR = 1
               PERFORM NEST-I
               PERFORM NEST-T
               PERFORM NEST-G
           END-IF.
       FLW SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-REPORT.
       FLW-P.
           DISPLAY "  " FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       INAC SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-INACTIVE.
       INAC-P.
           DISPLAY "  " FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       NEST SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-ZERO-DIVIDE.
       NEST-I.
           DISPLAY "INITIATE R2"
           INITIATE R2.
       NEST-T.
           DISPLAY "TERMINATE R1"
           TERMINATE R1.
       NEST-G.
           DISPLAY "GENERATE D1"
           GENERATE D1.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT PRT1 PRT2.
           INITIATE R1.
           GENERATE D1.
           MOVE LINE-COUNTER OF R1 TO WS-LC
           DISPLAY "R1 LC=" WS-LC.
           DISPLAY "GENERATE D2"
           GENERATE D2.
           DISPLAY "GENERATE D1 AGAIN"
           GENERATE D1.
           MOVE LINE-COUNTER OF R1 TO WS-LC
           DISPLAY "R1 LC=" WS-LC.
           TERMINATE R1.
           CLOSE PRT1 PRT2.
           STOP RUN.
