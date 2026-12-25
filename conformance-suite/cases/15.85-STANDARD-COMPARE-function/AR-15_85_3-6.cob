      *>--- conformance-case
      *> id: AR-15_85_3-6
      *> rules: [AR-15.85.3-6,
      *>    RV-15.85.4-5]
      *> accept: {from: 2023}
      *> requires: [A.3-25, A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:15.85.3 AR6 (STANDARD-COMPARE function). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:15.85.3 AR6) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDCMP4.
       PROCEDURE DIVISION.
           DISPLAY FUNCTION STANDARD-COMPARE("a" "A" 1)
           DISPLAY FUNCTION STANDARD-COMPARE("A" "B" 1)
           DISPLAY FUNCTION STANDARD-COMPARE("b" "a" 3)
           STOP RUN.
