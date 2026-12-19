      *>--- conformance-case
      *> id: 2002-RV-15_45-T1_2
      *> rules: [2002-RV-15.45-T1.2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.45 Table 1 row 2 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: 15.45 (LOWER-CASE) Table 1 row 2: an alphanumeric
      *> argument gives an alphanumeric function. The test exercises MAX
      *> (15.47), and MAX of alphanumerics reads the native collating
      *> sequence; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAXAN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(8).
       01 WS-A PIC X(5) VALUE "AbC1D".
       PROCEDURE DIVISION.
           DISPLAY FUNCTION LOWER-CASE(WS-A)
           MOVE FUNCTION LOWER-CASE(WS-A) TO WS-X
           DISPLAY "[" WS-X "]"
           IF FUNCTION LOWER-CASE(WS-A) = "abc1d"
               DISPLAY "ALNUM OK"
           ELSE
               DISPLAY "ALNUM BAD"
           END-IF
           STOP RUN.
