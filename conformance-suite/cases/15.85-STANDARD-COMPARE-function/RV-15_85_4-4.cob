      *>--- conformance-case
      *> id: RV-15_85_4-4
      *> rules: [RV-15.85.4-4]
      *> accept: {from: 2023}
      *> requires: [A.3-25, A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:15.85.4 RV4 (STANDARD-COMPARE function). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-SHORT   PIC X(2) VALUE "AB".
       01 W-LONG    PIC X(6) VALUE "AB".
       01 W-SPACES  PIC X(5) VALUE SPACES.
       01 W-ONE     PIC X(1) VALUE SPACE.
       PROCEDURE DIVISION.
           DISPLAY FUNCTION STANDARD-COMPARE(W-SHORT W-LONG)
           DISPLAY FUNCTION STANDARD-COMPARE(W-SPACES W-ONE)
           DISPLAY FUNCTION STANDARD-COMPARE(W-LONG W-SHORT)
           STOP RUN.
