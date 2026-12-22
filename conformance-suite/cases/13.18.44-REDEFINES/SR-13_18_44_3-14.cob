      *>--- conformance-case
      *> id: SR-13_18_44_3-14
      *> rules: [SR-13.18.44.3-14, SR-8.5.3.2-p2, 2014-SR-13.18.44.2-14]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.44.3 SR14 (REDEFINES clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.44.3 SR14) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. REDEF23.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  T-REC TYPEDEF.
000600     05  F1 PIC X(4).
000700 01  W TYPE T-REC.
000800 01  W2 REDEFINES W PIC 9(4).
000900 PROCEDURE DIVISION.
001000     MOVE "1234" TO F1 OF W
001100     DISPLAY W2
001200     MOVE "0042" TO W
001300     DISPLAY W2
001400     STOP RUN.
