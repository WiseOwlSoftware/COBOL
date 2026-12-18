      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_2_1-p1
      *> rules: [2002-GR-8.3.1.1.2.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.2.1 p1 (System-names). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Which call-convention-names must a 2002 implementation
      *> define, and what observable mapping of a program-name to its
      *> externalized name does each one give? Placed from the audit's
      *> draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. OUTERPGM.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-VAL PIC 9(2) VALUE 5.
000600 PROCEDURE DIVISION.
000700     CALL "INNERPGM" USING WS-VAL
000800     DISPLAY "OUTER VAL " WS-VAL
000900     STOP RUN.
001000 IDENTIFICATION DIVISION.
001100 PROGRAM-ID. INNERPGM.
001200 DATA DIVISION.
001300 LINKAGE SECTION.
001400 01 LK-VAL PIC 9(2).
001500 PROCEDURE DIVISION USING LK-VAL.
001600     DISPLAY "INNER GOT " LK-VAL
001700     ADD 10 TO LK-VAL
001800     EXIT PROGRAM.
001900 END PROGRAM INNERPGM.
002000 END PROGRAM OUTERPGM.
