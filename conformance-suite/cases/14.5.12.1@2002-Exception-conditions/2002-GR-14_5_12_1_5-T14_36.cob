      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_36
      *> rules: [2002-GR-14.5.12.1.5-T14.36]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 36 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. UNDECIDED: the confirmation pass asked whether the
      *> text decides the outcome: Which EC-IMP-suffix names does the
      *> implementor define, and which statement or condition raises
      *> each, so a program could observably trigger a declarative
      *> naming one? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ECIMP.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-N PIC 9(2) VALUE 7.
000600 PROCEDURE DIVISION.
000700 DECLARATIVES.
000800 IMP-HANDLER SECTION.
000900     USE AFTER EXCEPTION CONDITION EC-IMP.
001000 IMP-PARA.
001100     DISPLAY "HANDLER".
001200 END DECLARATIVES.
001300 MAIN-LOGIC SECTION.
001400 MAIN-PARA.
001500     DISPLAY "START".
001600     ADD 5 TO WS-N.
001700     DISPLAY WS-N.
001800     DISPLAY "DONE".
001900     STOP RUN.
