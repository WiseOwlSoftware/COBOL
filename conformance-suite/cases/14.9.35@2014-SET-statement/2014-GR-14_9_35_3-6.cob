      *>--- conformance-case
      *> id: 2014-GR-14_9_35_3-6
      *> rules: [2014-GR-14.9.35.3-6, 2014-GR-14.9.35.3-7]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.35.3 GR6; §2014:14.9.35.3 GR7 (SET statement). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR6GRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 4.
       01 G.
          88 G-ON VALUE "AAAA" WHEN SET TO FALSE "BBBB".
          05 E PIC X OCCURS 0 TO 4 TIMES DEPENDING ON N.
       01 M PIC 9 VALUE 4.
       01 NG GROUP-USAGE NATIONAL.
          88 NG-ON VALUE N"CCCC" WHEN SET TO FALSE N"DDDD".
          05 NE PIC N OCCURS 0 TO 4 TIMES DEPENDING ON M.
       01 K PIC 9 VALUE 4.
       01 BG GROUP-USAGE BIT.
          88 BG-ON VALUE B"1111" WHEN SET TO FALSE B"0000".
          05 BE PIC 1 USAGE BIT OCCURS 0 TO 4 TIMES DEPENDING ON K.
       PROCEDURE DIVISION.
           SET G-ON TO FALSE
           MOVE 2 TO N
           SET G-ON TO TRUE
           MOVE 4 TO N
           DISPLAY "A1=" G
           SET G-ON TO TRUE
           MOVE 2 TO N
           SET G-ON TO FALSE
           MOVE 4 TO N
           DISPLAY "A2=" G
           SET G-ON TO TRUE
           MOVE 0 TO N
           SET G-ON TO FALSE
           MOVE 4 TO N
           DISPLAY "A3=" G
           SET NG-ON TO FALSE
           MOVE 2 TO M
           SET NG-ON TO TRUE
           MOVE 4 TO M
           DISPLAY "N1=" NG
           MOVE 1 TO M
           SET NG-ON TO FALSE
           MOVE 4 TO M
           DISPLAY "N2=" NG
           MOVE 0 TO M
           SET NG-ON TO TRUE
           MOVE 4 TO M
           DISPLAY "N3=" NG
           SET BG-ON TO FALSE
           MOVE 2 TO K
           SET BG-ON TO TRUE
           MOVE 4 TO K
           DISPLAY "B1=" BG
           MOVE 1 TO K
           SET BG-ON TO FALSE
           MOVE 4 TO K
           DISPLAY "B2=" BG
           MOVE 0 TO K
           SET BG-ON TO TRUE
           MOVE 4 TO K
           DISPLAY "B3=" BG
           STOP RUN.
