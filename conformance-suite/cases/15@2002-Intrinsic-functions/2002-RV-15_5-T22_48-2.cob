      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_48-2
      *> rules: [2002-RV-15.5-T22.48, 2014-RV-15.6-T22.55]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 48 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Its expected outcome rests on the implementor's
      *> determination D-N1 (a national character position occupies two
      *> bytes), not on the rule alone. Placed from written and run by
      *> inventory-2002 w3 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATOF2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-L PIC 9(2).
       PROCEDURE DIVISION.
           COMPUTE WS-L =
               FUNCTION BYTE-LENGTH(FUNCTION NATIONAL-OF("ABC"))
           DISPLAY WS-L
           COMPUTE WS-L = FUNCTION LENGTH(FUNCTION NATIONAL-OF("ABC"))
           DISPLAY WS-L
           STOP RUN.
