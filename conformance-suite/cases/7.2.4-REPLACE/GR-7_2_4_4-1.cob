      *>--- conformance-case
      *> id: GR-7_2_4_4-1
      *> rules: [GR-7.2.4.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.4.4 GR1 (REPLACE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:7.2.4.4 GR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE FLAG AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPL1.
       PROCEDURE DIVISION.
       REPLACE ==DISPLAY "A" DISPLAY "B"== BY ==DISPLAY "AB"==.
           DISPLAY "A"
       >>IF FLAG = 2
           DISPLAY "X"
       >>END-IF
           DISPLAY "B"
           STOP RUN.
