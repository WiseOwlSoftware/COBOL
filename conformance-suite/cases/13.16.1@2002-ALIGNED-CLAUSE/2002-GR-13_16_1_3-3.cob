      *>--- conformance-case
      *> id: 2002-GR-13_16_1_3-3
      *> rules: [GR-13.18.1.4-3, 2002-GR-13.16.1.3-3,
      *>    2014-GR-13.18.1.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.1.3 GR3 (ALIGNED clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.1.4 GR3. Fails if B2, which has no ALIGNED clause,
      *> begins at a byte boundary.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALGNBIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  B1 PIC 1(4) USAGE BIT.
           05  B2 PIC 1(4) USAGE BIT.
       PROCEDURE DIVISION.
           IF FUNCTION BYTE-LENGTH(REC) = 1
               DISPLAY "PACKED"
           ELSE
               DISPLAY "NOT PACKED"
           END-IF
           STOP RUN.
