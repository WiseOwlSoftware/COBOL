      *>--- conformance-case
      *> id: 2002-SR-14_1_2-6
      *> rules: [2002-SR-14.1.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.1.2 SR6 (Procedure division structure). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Portability rules forbid DISPLAY of an unedited
      *> numeric item; WS-OUT and WS-IN are PIC 9(4), so their displayed
      *> form is the implementor's choice; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-IN PIC 9(4) VALUE 21.
       01 WS-OUT PIC 9(4) VALUE 0.
       01 WS-ED PIC ZZZ9.
       PROCEDURE DIVISION.
           CALL "DOUBLER" USING WS-IN RETURNING WS-OUT
           MOVE WS-OUT TO WS-ED
           DISPLAY WS-ED
           MOVE WS-IN TO WS-ED
           DISPLAY WS-ED
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DOUBLER.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-IN PIC 9(4).
       01 LS-OUT PIC 9(4).
       PROCEDURE DIVISION USING LS-IN RETURNING LS-OUT.
           COMPUTE LS-OUT = LS-IN * 2
           ADD 1 TO LS-IN
           EXIT PROGRAM.
       END PROGRAM DOUBLER.
       END PROGRAM MAINP.
