      *>--- conformance-case
      *> id: 2002-SR-14_1_2-11
      *> rules: [2002-SR-14.1.2-11]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.1.2 SR11 (Procedure division structure). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: The interface and its method prototype are valid
      *> 2002 COBOL, but DISPLAY W shows an unedited numeric item. The
      *> portability rules forbid that; MOVE W to a numeric-edited item
      *> first; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. ICALC.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. ADD-ONE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING N RETURNING R.
       END METHOD ADD-ONE.
       END INTERFACE ICALC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9(4) VALUE 41.
       01 W-ED PIC ZZZ9.
       PROCEDURE DIVISION.
           ADD 1 TO W
           DISPLAY "PROTOTYPE OK"
           MOVE W TO W-ED
           DISPLAY W-ED
           STOP RUN.
       END PROGRAM MAINP.
