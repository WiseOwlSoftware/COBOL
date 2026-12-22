      *>--- conformance-case
      *> id: GR-7_2_4_4-4
      *> rules: [GR-7.2.4.4-4, 2014-GR-7.2.3.3-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.4.4 GR4 (REPLACE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPLSTK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 VAL-B PIC X(2) VALUE "B0".
       PROCEDURE DIVISION.
           REPLACE ==VAL-A== BY =="A1"==.
           REPLACE ALSO ==VAL-B== BY =="B1"==.
           DISPLAY VAL-B
           REPLACE LAST OFF.
           DISPLAY VAL-B
           DISPLAY VAL-A
           REPLACE OFF.
           STOP RUN.
