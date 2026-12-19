      *>--- conformance-case
      *> id: SR-13_18_62_3-1
      *> rules: [SR-13.18.62.3-1]
      *> accept: {from: 2023}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.62.3 SR1 (VALIDATE-STATUS clause). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.62.4 GR4) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. VSTAT.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 REC.
000600    05 NUM-N  PIC 9(3) VALUE 0.
000700 01 STATS.
000800    05 ST-ERR PIC X VALUE SPACE
000900       VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT FOR NUM-N.
001000    05 ST-OK  PIC 9 VALUE 0
001100       VALIDATE-STATUS IS 7 WHEN NO ERROR FOR NUM-N.
       01  ST-OK-E PIC X.
001200 PROCEDURE DIVISION.
001300 MAIN-PARA.
001400     MOVE "ABC" TO REC
001500     VALIDATE REC
001600     DISPLAY ST-ERR
001700     MOVE "123" TO REC
001800     VALIDATE REC
           MOVE ST-OK TO ST-OK-E
001900     DISPLAY ST-OK-E
002000     STOP RUN.
