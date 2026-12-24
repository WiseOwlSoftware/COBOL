      *>--- conformance-case
      *> id: RV-15_51_4-2
      *> rules: [RV-15.51.4-2, 2014-RV-15.47.3-2]
      *> accept: {from: 2014}
      *> requires: [A.4.9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.51.4 RV2 (LOCALE-COMPARE function). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A  PIC X(8) VALUE "ABC".
       01 B  PIC X(3) VALUE "ABC".
       01 S1 PIC X(5) VALUE SPACES.
       01 S2 PIC X(1) VALUE SPACE.
       PROCEDURE DIVISION.
           DISPLAY FUNCTION LOCALE-COMPARE(A, B)
           DISPLAY FUNCTION LOCALE-COMPARE(S1, S2)
           DISPLAY FUNCTION LOCALE-COMPARE(B, A)
           STOP RUN.
