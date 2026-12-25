      *>--- conformance-case
      *> id: 1985-GR-VI_6_19_4-5
      *> rules: [1985-GR-VI.6.19.4-5]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.19.4 GR5 (THE MOVE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The elementary items move without conversion too: the characters
      *> 125 of NV (1.25) to the group G3, and the first three characters
      *> of G1 to ED, of which none is edited (edited: A B).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. GRPMOVE.
000300 ENVIRONMENT DIVISION.
000400 DATA DIVISION.
000500 WORKING-STORAGE SECTION.
000600 01  G1.
000700     05  A1  PIC X(3) VALUE "ABC".
000800     05  B1  PIC 9(2) VALUE 12.
000900 01  G2.
001000     05  C2  PIC 9(2).
001100     05  D2  PIC X(2).
001110 01  NV  PIC 9V99 VALUE 1.25.
001120 01  G3.
001130     05  X3  PIC X(3).
001140 01  GE.
001150     05  ED  PIC XBX.
001200 PROCEDURE DIVISION.
001300 P1.
001400     MOVE G1 TO G2.
001500     DISPLAY G2.
001600     DISPLAY D2.
001610     MOVE NV TO G3.
001620     DISPLAY G3.
001630     MOVE G1 TO ED.
001640     DISPLAY GE.
001700     STOP RUN.
