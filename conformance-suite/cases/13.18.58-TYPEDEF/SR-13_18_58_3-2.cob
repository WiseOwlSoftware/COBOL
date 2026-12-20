      *>--- conformance-case
      *> id: SR-13_18_58_3-2
      *> rules: [SR-13.18.58.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.58.3 SR2 (TYPEDEF clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TDEFTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 INNER-T TYPEDEF.
           05 IN-A PIC X(3).
           05 IN-N PIC 9(2).
       01 OUTER-T TYPEDEF.
           05 OUT-HDR PIC X(2).
           05 OUT-BODY TYPE INNER-T.
       01 REC TYPE OUTER-T.
       PROCEDURE DIVISION.
           MOVE "HD" TO OUT-HDR OF REC
           MOVE "ABC" TO IN-A OF OUT-BODY OF REC
           MOVE 42 TO IN-N OF OUT-BODY OF REC
           DISPLAY REC
           DISPLAY IN-A OF REC
           DISPLAY OUT-BODY OF REC
           STOP RUN.
