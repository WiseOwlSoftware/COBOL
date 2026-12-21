      *>--- conformance-case
      *> id: SR-13_18_38_3-24
      *> rules: [SR-13.18.38.3-24]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.38.3 SR24 (OCCURS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCDEP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 3.
       01 GRP.
          05 EL PIC X OCCURS 1 TO 5 TIMES DEPENDING ON N.
       01 L PIC 9.
       PROCEDURE DIVISION.
           MOVE "ABCDE" TO GRP
           DISPLAY GRP
           MOVE FUNCTION LENGTH(GRP) TO L
           DISPLAY L
           MOVE 5 TO N
           MOVE "VWXYZ" TO GRP
           DISPLAY GRP
           DISPLAY EL(5)
           STOP RUN.
