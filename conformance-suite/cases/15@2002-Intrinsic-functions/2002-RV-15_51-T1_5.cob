      *>--- conformance-case
      *> id: 2002-RV-15_51-T1_5
      *> rules: [2002-RV-15.51-T1.5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.51 Table 1 row 5 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-L PIC 9.
       01  WS-L-E PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH (FUNCTION UPPER-CASE (N"abc"))
               TO WS-L
           MOVE WS-L TO WS-L-E
           DISPLAY WS-L-E
           STOP RUN.
