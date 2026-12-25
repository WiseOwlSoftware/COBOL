      *>--- conformance-case
      *> id: 2002-RV-15_65-T1_3
      *> rules: [2002-RV-15.65-T1.3, 2014-RV-15.73-T1.3,
      *>    2002-RV-15.5-T22.60]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.65 Table 1 row 3 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REVNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC N(3) VALUE N"ABC".
       PROCEDURE DIVISION.
           IF FUNCTION REVERSE(WS-N) = N"CBA"
               DISPLAY "CBA"
           ELSE
               DISPLAY "WRONG ORDER"
           END-IF
           IF FUNCTION BYTE-LENGTH(FUNCTION REVERSE(WS-N))
              = FUNCTION BYTE-LENGTH(WS-N)
               DISPLAY "SAME"
           END-IF
           STOP RUN.
