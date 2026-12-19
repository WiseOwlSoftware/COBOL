      *>--- conformance-case
      *> id: GR-14_9_13_4-1
      *> rules: [GR-14.9.13.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.13.4 GR1 (EVALUATE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:14.9.13.4 GR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC XX VALUE "07".
       PROCEDURE DIVISION.
           EVALUATE WS-A
             WHEN 7
               DISPLAY "MATCH"
             WHEN OTHER
               DISPLAY "NOMATCH"
           END-EVALUATE
           STOP RUN.
