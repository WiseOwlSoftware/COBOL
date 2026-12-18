      *>--- conformance-case
      *> id: 2002-RV-15_69_3-5
      *> rules: [2002-RV-15.69.3-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.69.3 RV5 (STANDARD-COMPARE function). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires.
      *> UNDECIDED: the confirmation pass asked whether the text decides
      *> the outcome: Without argument-3 and argument-4, which ISO/IEC
      *> 14651 ordering table and level does STANDARD-COMPARE use? Must
      *> "a" vs "B" give "<", or may a tailored table give ">"? Placed
      *> from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A        PIC X(5) VALUE "HELLO".
       01  WS-B        PIC X(5) VALUE "HELLO".
       01  WS-R        PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION STANDARD-COMPARE (WS-A WS-B) TO WS-R
           DISPLAY "R1=" WS-R
           MOVE FUNCTION STANDARD-COMPARE (WS-B WS-A) TO WS-R
           DISPLAY "R2=" WS-R
           MOVE FUNCTION STANDARD-COMPARE (WS-A "HELLO") TO WS-R
           DISPLAY "R3=" WS-R
           STOP RUN.
