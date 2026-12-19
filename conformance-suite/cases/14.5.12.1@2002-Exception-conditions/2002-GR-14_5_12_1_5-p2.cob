      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-p2
      *> rules: [2002-GR-14.5.12.1.5-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 p2 (Exception conditions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> FUNCTION TRIM is not among the 2002 intrinsic function names,
      *> so the program uses language the 2002 standard does not define.
      *> Fix: MOVE EXCEPTION-STATUS to PIC X(19) and DISPLAY it; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXNAME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 5.
       01 B PIC 9 VALUE 0.
       01 C PIC 9 VALUE 0.
       01 W PIC X(19) VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ZD SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       ZD-P.
           MOVE FUNCTION EXCEPTION-STATUS TO W
           DISPLAY W
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DIVIDE A BY B GIVING C
           DISPLAY "NO EXCEPTION"
           STOP RUN.
