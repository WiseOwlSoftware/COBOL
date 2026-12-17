      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_16
      *> rules: [2002-RV-15.5-T22.16]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 16 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DISPOF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAT PIC N(3) USAGE NATIONAL VALUE N"ABC".
       01 WS-ALP PIC X(3).
       PROCEDURE DIVISION.
           MOVE FUNCTION DISPLAY-OF(WS-NAT) TO WS-ALP
           DISPLAY WS-ALP
           STOP RUN.
