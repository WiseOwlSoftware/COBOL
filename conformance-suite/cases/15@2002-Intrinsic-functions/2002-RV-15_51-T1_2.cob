      *>--- conformance-case
      *> id: 2002-RV-15_51-T1_2
      *> rules: [2002-RV-15.51-T1.2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.51 Table 1 row 2 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAXALTYP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A    PIC X(3) VALUE "ABC".
       01 WS-B    PIC X(3) VALUE "ABD".
       01 WS-RES  PIC X(5).
       PROCEDURE DIVISION.
           DISPLAY FUNCTION MAX(WS-A WS-B)(3:1)
           MOVE FUNCTION MAX(WS-A WS-B) TO WS-RES
           DISPLAY "[" WS-RES "]"
           IF FUNCTION MAX(WS-A WS-B) = "ABD"
               DISPLAY "ALNUM"
           END-IF
           STOP RUN.
