      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_40
      *> rules: [2002-RV-15.5-T22.40]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 40 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-IN PIC X(10) VALUE "HeLLo 123A".
       PROCEDURE DIVISION.
           DISPLAY FUNCTION LOWER-CASE(WS-IN).
           DISPLAY FUNCTION LOWER-CASE("ABC-xyz").
           STOP RUN.
