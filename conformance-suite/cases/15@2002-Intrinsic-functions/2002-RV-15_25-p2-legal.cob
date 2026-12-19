      *>--- conformance-case
      *> id: 2002-RV-15_25-p2-legal
      *> rules: [2002-RV-15.25-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.25 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WEAK: Rule
      *> §15.25 p2 types EXCEPTION-LOCATION as alphanumeric, but the
      *> test references only EXCEPTION-STATEMENT (§15.27), so it never
      *> reaches the function the rule governs; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T1525.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(3) VALUE ALL "*".
       PROCEDURE DIVISION.
           MOVE FUNCTION EXCEPTION-LOCATION TO W
           DISPLAY "[" W "]"
           IF FUNCTION EXCEPTION-LOCATION = SPACES
               DISPLAY "SP"
           ELSE
               DISPLAY "NS"
           END-IF
           STOP RUN.
