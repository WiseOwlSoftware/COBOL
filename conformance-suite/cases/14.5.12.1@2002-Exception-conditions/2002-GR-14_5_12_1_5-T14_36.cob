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
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: Table 14 row 36: EC-IMP-suffix (implementor
      *> specifies suffix) | Imp. Only the level-2 name EC-IMP is
      *> portable, so a program can show only that USE ... EC-IMP is
      *> accepted; what the text leaves to the implementor, which this
      *> test does not show: "EC-IMP-suffix (implementor specifies
      *> suffix) | Imp": the implementor chooses which level-3 EC-IMP
      *> conditions exist, what raises them, and whether they are fatal.
      *> Also, DISPLAY WS-N shows an unedited numeric item, whose device
      *> form is the implementor's; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ECIMP.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-N PIC 9(2) VALUE 7.
000600 01 WS-E PIC Z9.
000700 PROCEDURE DIVISION.
000800 DECLARATIVES.
000900 IMP-HANDLER SECTION.
001000     USE AFTER EXCEPTION CONDITION EC-IMP.
001100 IMP-PARA.
001200     DISPLAY "HANDLER".
001300 END DECLARATIVES.
001400 MAIN-LOGIC SECTION.
001500 MAIN-PARA.
001600     DISPLAY "START".
001700     ADD 5 TO WS-N.
001800     MOVE WS-N TO WS-E.
001900     DISPLAY WS-E.
002000     DISPLAY "DONE".
002100     STOP RUN.
