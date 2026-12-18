      *>--- conformance-case
      *> id: 2002-GR-14_5_6-6
      *> rules: [2002-GR-14.5.6-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.6 GR6 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Under 2002, which locale is current when the run unit starts,
      *> and what LC_MONETARY content does it have? Without that, how
      *> can a program observe which locale category edited or de-edited
      *> the item? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCMON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ED  PIC $$$$$9.99 LOCALE SIZE IS 30.
       01 WS-NUM PIC 9(6)V99.
       PROCEDURE DIVISION.
           MOVE 1234.56 TO WS-ED
           MOVE WS-ED TO WS-NUM
           DISPLAY WS-NUM
           MOVE 7.05 TO WS-ED
           MOVE WS-ED TO WS-NUM
           DISPLAY WS-NUM
           STOP RUN.
