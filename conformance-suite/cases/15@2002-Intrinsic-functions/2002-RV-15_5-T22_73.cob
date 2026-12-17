      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_73
      *> rules: [2002-RV-15.5-T22.73]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 73 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UCTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-IN PIC X(10) VALUE "abc-Def 9z".
       PROCEDURE DIVISION.
           DISPLAY FUNCTION UPPER-CASE(WS-IN).
           STOP RUN.
