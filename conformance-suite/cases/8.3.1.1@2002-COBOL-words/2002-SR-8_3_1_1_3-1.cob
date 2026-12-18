      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_3-1
      *> rules: [2002-SR-8.3.1.1.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.3 SR1 (COBOL words). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. RSVTEST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  XML-CODE    PIC 9(2) VALUE 12.
000600 01  XML-EVENT   PIC 9(2) VALUE 30.
000700 01  ZERO-FILL   PIC 9(3) VALUE ZERO.
000800 01  1ST-COUNT   PIC 9    VALUE 7.
000900 PROCEDURE DIVISION.
001000 0100-MAIN.
001100     ADD XML-CODE XML-EVENT GIVING ZERO-FILL
001200     DISPLAY ZERO-FILL
001300     DISPLAY 1ST-COUNT
001400     MOVE ZEROES TO XML-CODE
001500     DISPLAY XML-CODE
001600     STOP RUN.
