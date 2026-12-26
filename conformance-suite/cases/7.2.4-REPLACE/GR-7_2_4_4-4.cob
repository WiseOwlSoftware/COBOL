      *>--- conformance-case
      *> id: GR-7_2_4_4-4
      *> rules: [GR-7.2.4.4-4, 2014-GR-7.2.3.3-4, GR-7.2.4.4-5,
      *>    2014-GR-7.2.3.3-5, GR-7.2.4.4-8]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:7.2.4.4 GR4 (REPLACE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Fails if the inactive statement is lost (VAL-A is not defined
      *> after LAST OFF), or the canceled one still replaces (B1 for
      *> B0).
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
