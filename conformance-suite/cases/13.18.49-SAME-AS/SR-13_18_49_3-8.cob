      *>--- conformance-case
      *> id: SR-13_18_49_3-8
      *> rules: [SR-13.18.49.3-8, 2014-SR-13.18.49.2-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.49.3 SR8 (SAME AS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SAMEAS77.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  SRC-NUM    PIC 9(3).
000600 01  SRC-ALP    PIC X(4).
000700 77  TGT-NUM    SAME AS SRC-NUM.
000800 77  TGT-ALP    SAME AS SRC-ALP.
       01  TGT-NUM-E PIC X(3).
       01  TGT-ALP-E PIC X(4).
000900 PROCEDURE DIVISION.
001000     MOVE 1234 TO TGT-NUM
001100     MOVE "ABCDEF" TO TGT-ALP
           MOVE TGT-NUM TO TGT-NUM-E
001200     DISPLAY TGT-NUM-E
           MOVE TGT-ALP TO TGT-ALP-E
001300     DISPLAY TGT-ALP-E
           MOVE TGT-ALP TO TGT-ALP-E
001400     DISPLAY "[" TGT-ALP-E "]"
001500     STOP RUN.
