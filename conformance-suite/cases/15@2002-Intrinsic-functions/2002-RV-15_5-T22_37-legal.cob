      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_37-legal
      *> rules: [2002-RV-15.5-T22.37]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 37 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCTIME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-TIME   PIC X(6) VALUE "101010".
       01  WS-RES    PIC X(80) VALUE ALL "*".
       01  WS-LEN    PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION LOCALE-TIME (WS-TIME) TO WS-RES
           COMPUTE WS-LEN =
               FUNCTION LENGTH (FUNCTION LOCALE-TIME (WS-TIME))
           IF WS-LEN > 0
               DISPLAY "NONEMPTY"
           ELSE
               DISPLAY "EMPTY"
           END-IF
           IF WS-RES NOT = ALL "*"
               DISPLAY "MOVED"
           ELSE
               DISPLAY "NOT MOVED"
           END-IF
           STOP RUN.
