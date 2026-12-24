      *>--- conformance-case
      *> id: RV-15_85_4-5
      *> rules: [RV-15.85.4-5, DOC-A.4.9-11, 2014-RV-15.79.3-5]
      *> accept: {from: 2014}
      *> requires: [A.3-25, A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:15.85.4 RV5 (STANDARD-COMPARE function). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:15.85.4 RV5) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDCMP.
       PROCEDURE DIVISION.
           DISPLAY FUNCTION STANDARD-COMPARE("ABC" "ABD")
           DISPLAY FUNCTION STANDARD-COMPARE("ABD" "ABC")
           DISPLAY FUNCTION STANDARD-COMPARE("ABC" "ABC")
           DISPLAY FUNCTION STANDARD-COMPARE("a" "B")
           DISPLAY FUNCTION STANDARD-COMPARE("A" "1")
           STOP RUN.
