      *>--- conformance-case
      *> id: FMT-15_85_2
      *> rules: [FMT-15.85.2]
      *> accept: {from: 2023}
      *> requires: [A.3-25, A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:15.85.2 (STANDARD-COMPARE function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:15.85.3 AR5) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDCMP.
       PROCEDURE DIVISION.
           IF FUNCTION STANDARD-COMPARE ("ABC" "ABD") =
              FUNCTION STANDARD-COMPARE ("ABC" "ABD")
               DISPLAY "TWO-ARGUMENT FORM ACCEPTED"
           ELSE
               DISPLAY "MISMATCH"
           END-IF
           STOP RUN.
