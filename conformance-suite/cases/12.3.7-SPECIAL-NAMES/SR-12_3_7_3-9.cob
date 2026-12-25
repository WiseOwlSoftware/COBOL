      *>--- conformance-case
      *> id: SR-12_3_7_3-9
      *> rules: [SR-12.3.7.3-9, GR-8.3.2.2-p2]
      *> accept: {from: 2023}
      *> requires: [A.3-25, A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.3 SR9 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:12.3.7.3 SR9) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDTST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ORDER TABLE ORD-TAB IS SUITE-ORDER-TABLE.
       PROCEDURE DIVISION.
           IF FUNCTION STANDARD-COMPARE("ABC" "ABC" ORD-TAB) = "="
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
