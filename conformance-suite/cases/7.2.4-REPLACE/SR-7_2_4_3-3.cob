      *>--- conformance-case
      *> id: SR-7_2_4_3-3
      *> rules: [SR-7.2.4.3-3, 2014-SR-7.2.3.2-4, 2014-SR-7.2.3.2-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:7.2.4.3 SR3 (REPLACE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:7.2.4.4 GR8c1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPL1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(8) VALUE "ORIGINAL".
       PROCEDURE DIVISION.
           REPLACE ==SHOW-IT , NOW== BY ==DISPLAY "REPLACED"==.
           SHOW-IT NOW
           DISPLAY W
           STOP RUN.
