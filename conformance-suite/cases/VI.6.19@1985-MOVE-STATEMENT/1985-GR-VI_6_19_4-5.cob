      *>--- conformance-case
      *> id: 1985-GR-VI_6_19_4-5
      *> rules: [1985-GR-VI.6.19.4-5, 2014-GR-14.9.24.3-4,
      *>    2002-GR-14.8.24.3-2, GR-14.9.25.4-4]
      *> accept: {from: 85}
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
      *> The group G1 to the numeric item NR of the same five
      *> characters leaves them as they are, ABC12. The computational
      *> item BE to the group GB: "there is no conversion of data
      *> from one form of internal representation to another", so BI,
      *> described as BE is, has its value. Fails if BE is converted to
      *> its digits first, as for an elementary alphanumeric item.
      *> G1 to the longer group GP: an alphanumeric to alphanumeric move
      *> fills the rest of the receiving area with spaces. Fails if only
      *> the five characters of G1 are stored.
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
001160 01  GN.
001170     05  NR  PIC 9(3)V99.
001180 01  BE  PIC 9(4) USAGE COMPUTATIONAL VALUE 1234.
001190 01  GB.
001195     05  BI  PIC 9(4) USAGE COMPUTATIONAL.
001196 01  GP VALUE "???????".
001197     05  PX  PIC X(7).
001200 PROCEDURE DIVISION.
001300 P1.
001400     MOVE G1 TO G2.
001500     DISPLAY G2.
001600     DISPLAY D2.
001610     MOVE NV TO G3.
001620     DISPLAY G3.
001630     MOVE G1 TO ED.
001640     DISPLAY GE.
001650     MOVE G1 TO NR.
001660     DISPLAY GN.
001670     MOVE BE TO GB.
001680     IF BI = 1234 DISPLAY "SAME" ELSE DISPLAY "CONVERTED".
001690     MOVE G1 TO GP.
001695     DISPLAY "[" GP "]".
001700     STOP RUN.
