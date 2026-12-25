      *>--- conformance-case
      *> id: 2014-GR-14_9_35_3-6
      *> rules: [2014-GR-14.9.35.3-6, 2014-GR-14.9.35.3-7,
      *>    2002-GR-14.8.35.3-6, GR-14.9.39.4-6, GR-14.9.39.4-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.35.3 GR5 and GR6 and §2023:14.9.39.4 GR6 and GR7 say
      *> the same of the TRUE and of the FALSE phrase.
      *> §2014:14.9.35.3 GR6; §2014:14.9.35.3 GR7 (SET statement). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Each group is read at the count of the SET, whose length it
      *> had: a SET that takes the maximum gives the same characters
      *> there, so what is shown is the value placed, and a length of
      *> zero that stays zero. No element above the count is read,
      *> for its content is undefined (§2014:13.18.38.3 GR7).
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
           DISPLAY "A1=" G
           MOVE 4 TO N
           SET G-ON TO TRUE
           MOVE 2 TO N
           SET G-ON TO FALSE
           DISPLAY "A2=" G
           MOVE 4 TO N
           SET G-ON TO TRUE
           MOVE 0 TO N
           SET G-ON TO FALSE
           DISPLAY "A3=" G
           SET NG-ON TO FALSE
           MOVE 2 TO M
           SET NG-ON TO TRUE
           IF FUNCTION LENGTH (NG) = 2
              AND NG = N"CC"
               DISPLAY "N1 OK"
           ELSE
               DISPLAY "N1 WRONG"
           END-IF
           MOVE 1 TO M
           SET NG-ON TO FALSE
           IF FUNCTION LENGTH (NG) = 1
              AND NG = N"D"
               DISPLAY "N2 OK"
           ELSE
               DISPLAY "N2 WRONG"
           END-IF
           MOVE 0 TO M
           SET NG-ON TO TRUE
           IF FUNCTION LENGTH (NG) = 0
               DISPLAY "N3 OK"
           ELSE
               DISPLAY "N3 WRONG"
           END-IF
           SET BG-ON TO FALSE
           MOVE 2 TO K
           SET BG-ON TO TRUE
           IF FUNCTION LENGTH (BG) = 2
              AND BG = B"11"
               DISPLAY "B1 OK"
           ELSE
               DISPLAY "B1 WRONG"
           END-IF
           MOVE 1 TO K
           SET BG-ON TO FALSE
           IF FUNCTION LENGTH (BG) = 1
              AND BG = B"0"
               DISPLAY "B2 OK"
           ELSE
               DISPLAY "B2 WRONG"
           END-IF
           MOVE 0 TO K
           SET BG-ON TO TRUE
           IF FUNCTION LENGTH (BG) = 0
               DISPLAY "B3 OK"
           ELSE
               DISPLAY "B3 WRONG"
           END-IF
           STOP RUN.
