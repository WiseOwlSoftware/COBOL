      *>--- conformance-case
      *> id: 2002-GR-14_5_11-p1
      *> rules: [2002-GR-14.5.11-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.11 p1 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Which normal-termination operations of 14.5.10 must the runtime
      *> system complete after a fatal EC-BOUND-SUBSCRIPT, and how could
      *> one run unit's DISPLAY output show that, since nothing executes
      *> after termination? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ABTERM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ELEM PIC X OCCURS 3 TIMES.
       01 IX PIC 9 VALUE 5.
       PROCEDURE DIVISION.
           DISPLAY "BEFORE ABNORMAL END"
           MOVE "A" TO ELEM (IX)
           DISPLAY "NOT REACHED"
           STOP RUN.
