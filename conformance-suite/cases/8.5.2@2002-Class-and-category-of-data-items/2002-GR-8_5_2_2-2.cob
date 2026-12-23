      *>--- conformance-case
      *> id: 2002-GR-8_5_2_2-2
      *> rules: [2002-GR-8.5.2.2-2, 2014-GR-8.5.2.2-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2.2 GR2 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> review pass of the suite-2002 stage 1 (kb/Work PB7257), its
      *> verdict on the earlier test WRONG: 8.5.2.2 GR2 makes WS-A
      *> alphanumeric, but line 11 DISPLAYs WS-LEN, an unedited numeric
      *> item (PIC 99), which the suite's portability rules forbid; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. GR2NOPIC.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-A VALUE "HELLO".
000600 01 WS-LEN PIC Z9.
000700 PROCEDURE DIVISION.
000800 MAIN-PARA.
000900     DISPLAY "[" WS-A "]"
001000     MOVE FUNCTION LENGTH(WS-A) TO WS-LEN
001100     DISPLAY WS-LEN
001200     MOVE "AB" TO WS-A
001300     DISPLAY "[" WS-A "]"
001400     IF WS-A = "AB   "
001500         DISPLAY "ALNUM PADDED"
001600     ELSE
001700         DISPLAY "NOT PADDED"
001800     END-IF
001900     STOP RUN.
