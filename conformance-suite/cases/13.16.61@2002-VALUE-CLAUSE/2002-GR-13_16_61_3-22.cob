      *>--- conformance-case
      *> id: 2002-GR-13_16_61_3-22
      *> rules: [2002-GR-13.16.61.3-22, 2014-GR-13.18.63.3-23]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.3 GR22 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> GR22: if condition-1 is false the entry is ignored; 13.16.60.3
      *> GR6: a VALIDATE-STATUS item whose phrase does not take effect
      *> is implicitly INITIALIZEd, so it holds SPACE; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. VALWHEN.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 CTL-AREA.
000600    05 FLAG-X         PIC X VALUE "N".
000700       88 FLAG-ON     VALUE "Y".
000800 01 STAT-AREA.
000900    05 STAT-X         PIC X
001000       VALIDATE-STATUS IS "E" WHEN ERROR ON CONTENT
001100       FOR CODE-X.
001200 01 IN-REC.
001300    05 CODE-X         PIC 9.
001400       88 CODE-BAD    VALUE 5 THRU 9 IS INVALID WHEN FLAG-ON.
001500 PROCEDURE DIVISION.
001600 MAIN-PARA.
001700     MOVE 7 TO CODE-X
001800     MOVE "N" TO FLAG-X
001900     MOVE "N" TO STAT-X
002000     VALIDATE IN-REC
002100     DISPLAY "OFF [" STAT-X "]"
002200     MOVE "Y" TO FLAG-X
002300     MOVE "N" TO STAT-X
002400     VALIDATE IN-REC
002500     DISPLAY "ON [" STAT-X "]"
002600     STOP RUN.
