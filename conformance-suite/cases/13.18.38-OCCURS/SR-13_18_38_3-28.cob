      *>--- conformance-case
      *> id: SR-13_18_38_3-28
      *> rules: [SR-13.18.38.3-28]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.38.3 SR28 (OCCURS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ODOTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 GRP.
          05 HDR PIC X VALUE "H".
          05 ELT PIC XX OCCURS 0 TO 5 TIMES DEPENDING ON N.
       01 L PIC 99.
       01  L-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(GRP) TO L
           MOVE L TO L-E
           DISPLAY L-E
           MOVE 3 TO N
           MOVE FUNCTION LENGTH(GRP) TO L
           MOVE L TO L-E
           DISPLAY L-E
           STOP RUN.
