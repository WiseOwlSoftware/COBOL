      *>--- conformance-case
      *> id: 2002-RV-15_65-T1_2
      *> rules: [2002-RV-15.65-T1.2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.65 Table 1 row 2 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALNUMFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-IN   PIC X(5) VALUE "ABCDE".
       01 WS-OUT  PIC X(5).
       01 WS-LEN  PIC 9(2).
       01  WS-LEN-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE FUNCTION REVERSE(WS-IN) TO WS-OUT
           DISPLAY WS-OUT
           MOVE FUNCTION LENGTH(FUNCTION REVERSE(WS-IN)) TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           IF FUNCTION REVERSE(WS-IN) = "EDCBA"
               DISPLAY "ALPHANUMERIC"
           ELSE
               DISPLAY "OTHER"
           END-IF
           STOP RUN.
