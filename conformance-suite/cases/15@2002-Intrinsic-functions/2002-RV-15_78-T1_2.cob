      *>--- conformance-case
      *> id: 2002-RV-15_78-T1_2
      *> rules: [2002-RV-15.78-T1.2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.78 Table 1 row 2 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: 15.78 is UPPER-CASE: an alphanumeric argument gives
      *> an alphanumeric function. The test exercises MAX/MIN, whose
      *> results on alphanumeric items read the native collating
      *> sequence; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAXMINAN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A    PIC X(5) VALUE "ab1cd".
       01 WS-RES  PIC X(8) VALUE SPACES.
       PROCEDURE DIVISION.
           MOVE FUNCTION UPPER-CASE(WS-A) TO WS-RES
           DISPLAY "[" WS-RES "]"
           DISPLAY FUNCTION UPPER-CASE(WS-A)
           DISPLAY FUNCTION UPPER-CASE(WS-A)(2:3)
           IF FUNCTION UPPER-CASE(WS-A) = "AB1CD"
               DISPLAY "ALNUM RESULT OK"
           ELSE
               DISPLAY "ALNUM RESULT BAD"
           END-IF
           STOP RUN.
