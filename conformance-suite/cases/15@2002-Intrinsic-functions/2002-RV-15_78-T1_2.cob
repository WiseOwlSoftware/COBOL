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
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAXMINAN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A    PIC X(5) VALUE "APPLE".
       01 WS-B    PIC X(5) VALUE "PEARS".
       01 WS-C    PIC X(5) VALUE "MANGO".
       01 WS-RES  PIC X(5).
       PROCEDURE DIVISION.
           MOVE FUNCTION MAX(WS-A WS-B WS-C) TO WS-RES
           DISPLAY WS-RES
           MOVE FUNCTION MIN(WS-A WS-B WS-C) TO WS-RES
           DISPLAY WS-RES
           IF FUNCTION MAX(WS-A WS-C) = "MANGO"
               DISPLAY "ALNUM COMPARE OK"
           ELSE
               DISPLAY "ALNUM COMPARE BAD"
           END-IF
           STOP RUN.
