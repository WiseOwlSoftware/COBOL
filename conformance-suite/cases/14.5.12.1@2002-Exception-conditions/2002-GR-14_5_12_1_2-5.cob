      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_2-5
      *> rules: [2002-GR-14.5.12.1.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.2 GR5 (Exception conditions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires.
      *> UNDECIDED: the confirmation pass asked whether the text decides
      *> the outcome: With checking not enabled, when e.g.
      *> EC-BOUND-SUBSCRIPT occurs, does execution continue, how, and
      *> what do receiving operands get? The draft never raises an
      *> exception, so its output does not test this. Placed from the
      *> audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXCNOCHK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-TAB.
           05  WS-ELT PIC 9(2) OCCURS 3 TIMES.
       01  WS-IDX PIC 9 VALUE 2.
       01  WS-SUM PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 10 TO WS-ELT (1)
           MOVE 20 TO WS-ELT (2)
           MOVE 30 TO WS-ELT (3)
           ADD WS-ELT (WS-IDX) TO WS-SUM
           ADD WS-ELT (3) TO WS-SUM
           DISPLAY "SUM=" WS-SUM
           DISPLAY "ELT2=" WS-ELT (WS-IDX)
           STOP RUN.
