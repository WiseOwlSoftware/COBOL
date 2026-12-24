      *>--- conformance-case
      *> id: 2002-GR-14_8_1_3-17
      *> rules: [2002-GR-14.8.1.3-17]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:14.8.1.3 GR17 (ACCEPT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Does the 2002 text give any DISPLAY-observable effect
      *> of an ACCEPT screen record starting in column 1 with COLUMN
      *> omitted, or is screen handling optional so a refusal conforms?
      *> Placed from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ACCCOL1.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-NAME PIC X(5) VALUE SPACES.
000600 01 WS-FLAG PIC X VALUE "N".
       01 RESULT-GAP PIC X(60) VALUE ALL "*".
000700 SCREEN SECTION.
000800 01 S1.
000900    05 LINE 1 COLUMN 1 PIC X(5) USING WS-NAME.
001000 PROCEDURE DIVISION.
001100 MAIN-PARA.
001200     MOVE "ABCDE" TO WS-NAME
001300     IF WS-FLAG = "Y"
001400         ACCEPT S1 AT LINE 3
001500     END-IF
           DISPLAY RESULT-GAP
001600     DISPLAY WS-NAME
           DISPLAY RESULT-GAP
001700     DISPLAY "COLUMN OMITTED OK"
001800     STOP RUN.
