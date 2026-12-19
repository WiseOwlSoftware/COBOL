      *>--- conformance-case
      *> id: 2002-GR-14_4_1-p2
      *> rules: [2002-GR-14.4.1-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.4.1 p2 (Procedural statements and sentences). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: The test DISPLAYs A (PIC 9) and B (PIC 99),
      *> unedited numeric items. Their device form is the implementor's
      *> (14.9.11.4 GR 1), so the program breaks the suite's portability
      *> rule; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONDPH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 9.
       01 B PIC 99 VALUE 5.
       01 E PIC -(5)9.99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 1 TO A
               ON SIZE ERROR DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "NO SIZE ERROR"
           END-ADD
           IF A = 9
               DISPLAY "A UNCHANGED"
           ELSE
               DISPLAY "A CHANGED"
           END-IF
           ADD 1 TO B
               ON SIZE ERROR DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "NO SIZE ERROR"
           END-ADD
           MOVE B TO E
           DISPLAY E
           STOP RUN.
