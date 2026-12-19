      *>--- conformance-case
      *> id: SR-13_16_3-3
      *> rules: [SR-13.16.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.16.3 SR3 (Data description entry). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEFT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-CODE TYPEDEF PIC X(4).
       01 W-A PIC X(4) VALUE "1234".
       01 W-B REDEFINES W-A PIC 9(4).
       01 W-C TYPE T-CODE VALUE "ABCD".
       01  W-B-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE W-B TO W-B-E
           DISPLAY W-B-E
           ADD 1 TO W-B
           DISPLAY W-A
           DISPLAY W-C
           STOP RUN.
