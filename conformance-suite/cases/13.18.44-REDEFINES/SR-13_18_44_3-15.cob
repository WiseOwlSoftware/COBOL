      *>--- conformance-case
      *> id: SR-13_18_44_3-15
      *> rules: [SR-13.18.44.3-15]
      *> accept: {from: 2023}
      *> requires: [A.3-15]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.44.3 SR15 (REDEFINES clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.44.4 GR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Corrected by hand: Legal (subject and object equally aligned),
      *> but DISPLAY of a BINARY item is implementor-defined
      *> (§2023:14.9.11.4 GR1); route through an unsigned DISPLAY item.
      *> (§2023:13.18.44.4 GR2)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEF2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 X PIC 9(4) BINARY SYNCHRONIZED VALUE 5.
          05 Y REDEFINES X PIC 9(4) BINARY SYNCHRONIZED.
       01 D PIC 9(4).
       01  D-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE Y TO D
           MOVE D TO D-E
           DISPLAY D-E
           MOVE 7 TO Y
           MOVE X TO D
           MOVE D TO D-E
           DISPLAY D-E
           STOP RUN.
