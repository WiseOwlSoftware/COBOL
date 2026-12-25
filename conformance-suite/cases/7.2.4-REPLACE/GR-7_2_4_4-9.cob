      *>--- conformance-case
      *> id: GR-7_2_4_4-9
      *> rules: [GR-7.2.4.4-9, SR-7.2.1-p4, 2014-GR-7.2.3.3-9,
      *>    2014-SR-7.2-p4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:7.2.4.4 GR9 (REPLACE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:7.2.4.4 GR9) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPL1.
       PROCEDURE DIVISION.
           REPLACE ==SHOW-IT== BY ==DISPLAY "COPY *> REPLACE"
                                    DISPLAY "BETA"==.
           SHOW-IT
           REPLACE OFF.
           STOP RUN.
