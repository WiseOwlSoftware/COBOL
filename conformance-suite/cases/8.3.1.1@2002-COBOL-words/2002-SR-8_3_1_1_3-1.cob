      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_3-1
      *> rules: [2002-SR-8.3.1.1.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.3 SR1 (COBOL words). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> 8.3.1.1.3 SR1: reserved words shall not begin with digits or X,
      *> Y, Z except ZERO, ZEROES, ZEROS; so XML-CODE, ZERO-FILL,
      *> 1ST-COUNT are user-defined words; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. RSVTEST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  XML-CODE    PIC 9(2) VALUE 12.
000600 01  XML-EVENT   PIC 9(2) VALUE 30.
000700 01  ZERO-FILL   PIC 9(3) VALUE ZERO.
000800 01  1ST-COUNT   PIC 9    VALUE 7.
000900 01  X-OUT3      PIC X(3) VALUE SPACES.
001000 01  X-OUT2      PIC X(2) VALUE SPACES.
001100 01  X-OUT1      PIC X    VALUE SPACE.
001200 PROCEDURE DIVISION.
001300 0100-MAIN.
001400     ADD XML-CODE XML-EVENT GIVING ZERO-FILL
001500     MOVE ZERO-FILL TO X-OUT3
001600     DISPLAY X-OUT3
001700     MOVE 1ST-COUNT TO X-OUT1
001800     DISPLAY X-OUT1
001900     MOVE ZEROES TO XML-CODE
002000     MOVE XML-CODE TO X-OUT2
002100     DISPLAY X-OUT2
002200     STOP RUN.
