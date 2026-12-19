      *>--- conformance-case
      *> id: SR-7_2_3_3-10
      *> rules: [SR-7.2.3.3-10]
      *> accept: {from: 2023}
      *> files: [CPY10A.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.3.3 SR10 (COPY statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:7.2.3.3 SR10) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CPYPT.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500     COPY CPY10A REPLACING ==WS-ITEM== BY ==WS-NEW==
000600                         =="ABC"== BY =="XYZ"==.
000700 PROCEDURE DIVISION.
000800     DISPLAY WS-NEW
000900     STOP RUN.
