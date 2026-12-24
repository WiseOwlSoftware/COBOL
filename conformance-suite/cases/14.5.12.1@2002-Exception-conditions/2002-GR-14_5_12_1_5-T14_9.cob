      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_9
      *> rules: [2002-GR-14.5.12.1.5-T14.9, 2014-GR-14.6.12.1.5-T14.10]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 9 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-BOUND-REF-MOD CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REFMOD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-STR PIC X(5) VALUE "ABCDE".
       01 WS-POS PIC 9(2) VALUE 7.
       01 WS-OUT PIC X(1) VALUE SPACE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       BAD-REF SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-REF-MOD.
       BAD-REF-PARA.
           DISPLAY "EXCEPTION RAISED"
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           DISPLAY "START"
           MOVE WS-STR(WS-POS:1) TO WS-OUT
           DISPLAY "NOT REACHED"
           STOP RUN.
