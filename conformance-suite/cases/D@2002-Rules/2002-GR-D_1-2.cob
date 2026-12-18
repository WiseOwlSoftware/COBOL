      *>--- conformance-case
      *> id: 2002-GR-D_1-2
      *> rules: [2002-GR-D.1-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:D.1 GR2 (?). An output test: the program must translate
      *> and run at 2002 and DISPLAY exactly the lines its .out holds,
      *> the outcome the rule requires. Placed from the confirmation
      *> pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CASEMAPN.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-UP   PIC N(5) VALUE N"COBOL".
000600 01 WS-OUT  PIC N(5).
000700 PROCEDURE DIVISION.
000800 MAIN-PARA.
000900     MOVE FUNCTION LOWER-CASE(WS-UP) TO WS-OUT
001000     IF WS-OUT = N"cobol"
001100         DISPLAY "MAPPED"
001200     ELSE
001300         DISPLAY "NOT MAPPED"
001400     END-IF
001500     STOP RUN.
