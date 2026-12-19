      *>--- conformance-case
      *> id: SR-14_7_7-2
      *> rules: [SR-14.7.7-2]
      *> accept: {from: 2023}
      *> requires: [A.3-16]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.7.7 SR2 (Common phrases and features for statements).
      *> An output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMPOS31.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A        PIC 9(16)V9(15) VALUE 1.5.
       01  B        PIC 9(16)V9(15) VALUE 2.25.
       01  C        USAGE BINARY-LONG VALUE 4.
       01  E        PIC 99.99.
       PROCEDURE DIVISION.
           ADD A TO B
           MOVE B TO E
           DISPLAY E
           ADD C TO B
           MOVE B TO E
           DISPLAY E
           STOP RUN.
