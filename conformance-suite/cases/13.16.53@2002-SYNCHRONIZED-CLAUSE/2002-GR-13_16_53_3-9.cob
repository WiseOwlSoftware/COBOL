      *>--- conformance-case
      *> id: 2002-GR-13_16_53_3-9
      *> rules: [2002-GR-13.16.53.3-9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.53.3 GR9 (SYNCHRONIZED clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYNCGR9.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A PIC X VALUE "A".
          05 B PIC 9(4) VALUE 1234.
          05 C PIC X(3) VALUE "XYZ".
       01 N PIC 99.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(REC) TO N
           MOVE N TO N-E
           DISPLAY N-E
           DISPLAY REC
           STOP RUN.
