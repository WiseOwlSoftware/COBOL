      *>--- conformance-case
      *> id: 2002-SR-6_2-p5
      *> rules: [2002-SR-6.2-p5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.2 p5 (Reference format). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> Margin R is immediately to the right of the rightmost character
      *> position of the program-text area; what the text leaves to the
      *> implementor, which this test does not show: "The rightmost
      *> character position of the program-text area is a fixed position
      *> defined by the implementor." This leaves open where margin R
      *> falls, so only text kept within columns 8-72 is portable. The
      *> test also DISPLAYs unedited numeric WS-NUM; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. MARGINR.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  WS-TEXT PIC X(11) VALUE "MARGIN R OK".
000600 01  WS-NUM  PIC 9(3) VALUE 123.
000700 01  WS-ED   PIC ZZ9.
000800 PROCEDURE DIVISION.
000900     DISPLAY WS-TEXT.
001000     MOVE WS-NUM TO WS-ED.
001100     DISPLAY WS-ED.
001200     DISPLAY "AREA B TEXT".
001300     STOP RUN.
