      *>--- conformance-case
      *> id: SR-14_9_48_3-10
      *> rules: [SR-14.9.48.3-10]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.48.3 SR10 (UNSTRING statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:14.9.48.3 SR10) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. UNSTRGR.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-SRC-G.
000600    05 WS-SRC-A  PIC X(4) VALUE "AB,C".
000700    05 WS-SRC-B  PIC X(4) VALUE "DE,F".
000800 01 WS-DLM-G.
000900    05 WS-DLM-X  PIC X    VALUE ",".
001000 01 WS-TGT-G.
001100    05 WS-T1     PIC X(3).
001200    05 WS-T2     PIC X(3).
001300 01 WS-OUT-G.
001400    05 WS-O1     PIC X(2).
001500    05 WS-O2     PIC X(2).
001600 01 WS-D-G.
001700    05 WS-D-X    PIC X.
001800 PROCEDURE DIVISION.
001900 MAIN-PARA.
002000     UNSTRING WS-SRC-G DELIMITED BY WS-DLM-G
002100         INTO WS-TGT-G DELIMITER IN WS-D-G
002200              WS-OUT-G
002300     END-UNSTRING
002400     DISPLAY "[" WS-TGT-G "][" WS-OUT-G "]"
002500     DISPLAY WS-D-G
002600     STOP RUN.
