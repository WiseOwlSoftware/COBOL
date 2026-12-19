      *>--- conformance-case
      *> id: 2002-AR-15_46_2-1
      *> rules: [2002-AR-15.46.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.46.2 AR1 (LOWEST-ALGEBRAIC function). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOWALG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SIGNED     PIC S9(3) VALUE 5.
       01 WS-UNSIGNED   PIC 9(3)  VALUE 5.
       01 WS-DEC        PIC S9V99 VALUE 1.
       01 OUT-INT       PIC -9(3).
       01 OUT-UNS       PIC 9(3).
       01 OUT-DEC       PIC -9.99.
       01  OUT-UNS-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION LOWEST-ALGEBRAIC (WS-SIGNED) TO OUT-INT
           DISPLAY OUT-INT
           MOVE FUNCTION LOWEST-ALGEBRAIC (WS-UNSIGNED) TO OUT-UNS
           MOVE OUT-UNS TO OUT-UNS-E
           DISPLAY OUT-UNS-E
           MOVE FUNCTION LOWEST-ALGEBRAIC (WS-DEC) TO OUT-DEC
           DISPLAY OUT-DEC
           STOP RUN.
