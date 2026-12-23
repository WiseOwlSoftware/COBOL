      *>--- conformance-case
      *> id: SR-13_18_57_3-2
      *> rules: [SR-13.18.57.3-2, SR-8.5.3.2-p2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.57.3 SR2 (TYPE clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPETEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PAIR-T TYPEDEF.
          05 P1 PIC X(2).
          05 P2 PIC X(2).
       01 REC.
          05 G TYPE PAIR-T.
          05 F2 PIC X(3).
       01 LEN PIC 99.
       PROCEDURE DIVISION.
           MOVE "ABCD" TO G.
           MOVE "XYZ" TO F2.
           DISPLAY REC.
           MOVE FUNCTION LENGTH(REC) TO LEN.
           DISPLAY LEN.
           STOP RUN.
