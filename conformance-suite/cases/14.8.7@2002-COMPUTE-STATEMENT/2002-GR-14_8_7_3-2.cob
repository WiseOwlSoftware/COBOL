      *>--- conformance-case
      *> id: 2002-GR-14_8_7_3-2
      *> rules: [2002-GR-14.8.7.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.7.3 GR2 (COMPUTE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMPT1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 99.
       01 Y PIC 99.
       PROCEDURE DIVISION.
           COMPUTE X = (2 + 3) * 4
           COMPUTE Y = 2 + 3 * 4
           DISPLAY X
           DISPLAY Y
           STOP RUN.
