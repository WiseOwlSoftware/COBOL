      *>--- conformance-case
      *> id: 2002-GR-8_5_1_5_5-p1
      *> rules: [2002-GR-8.5.1.5.5-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.1.5.5 p1 (Alignment of data items in storage). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ALNSTG.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  T-REC TYPEDEF STRONG.
000600     05  T-A PIC X(3).
000700     05  T-B PIC 9(2).
000800 01  G.
000900     05  G-PAD PIC X.
001000     05  G-REC TYPE T-REC.
001100 01  W-LEN PIC 9(3).
001200 PROCEDURE DIVISION.
001300 MAIN-PARA.
001400     MOVE FUNCTION BYTE-LENGTH(G) TO W-LEN
001500     DISPLAY W-LEN
001600     STOP RUN.
