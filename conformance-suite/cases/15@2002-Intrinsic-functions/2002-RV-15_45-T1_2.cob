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
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAXAN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(5).
       01 WS-A PIC X(3) VALUE "ABA".
       01 WS-B PIC X(3) VALUE "ABD".
       01 WS-C PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           DISPLAY FUNCTION MAX(WS-A WS-B WS-C)
           MOVE FUNCTION MAX(WS-A WS-B WS-C) TO WS-X
           DISPLAY "[" WS-X "]"
           IF FUNCTION MAX(WS-A WS-C) = "ABC"
               DISPLAY "ALNUM OK"
           ELSE
               DISPLAY "ALNUM BAD"
           END-IF
           STOP RUN.
