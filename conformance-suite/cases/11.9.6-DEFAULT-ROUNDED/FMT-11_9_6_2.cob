      *>--- conformance-case
      *> id: FMT-11_9_6_2
      *> rules: [FMT-11.9.6.2, 2014-FMT-11.9.5.1]
      *> accept: {from: 2014}
      *> requires: [A.3-9]
      *> source-format: fixed
      *>---
      *> §2023:11.9.6.2 (DEFAULT ROUNDED clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:11.9.6.3 GR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFRND2.
       OPTIONS.
           DEFAULT ROUNDED NEAREST-EVEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9.
       01 Y PIC 9.
       01  X-E PIC X.
       01  Y-E PIC X.
       PROCEDURE DIVISION.
           COMPUTE X ROUNDED = 2.5
           COMPUTE Y ROUNDED = 3.5
           MOVE X TO X-E
           DISPLAY X-E
           MOVE Y TO Y-E
           DISPLAY Y-E
           STOP RUN.
