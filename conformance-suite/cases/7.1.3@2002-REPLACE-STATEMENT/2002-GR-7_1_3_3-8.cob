      *>--- conformance-case
      *> id: 2002-GR-7_1_3_3-8
      *> rules: [2002-GR-7.1.3.3-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1.3.3 GR8 (REPLACE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPLTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC X(3) VALUE "AAA".
       01 W-B PIC X(3) VALUE "BBB".
       PROCEDURE DIVISION.
       REPLACE ==DISPLAY W-A== BY ==DISPLAY W-B==.
           display   w-a.
           DISPLAY W-A, W-B.
           STOP RUN.
