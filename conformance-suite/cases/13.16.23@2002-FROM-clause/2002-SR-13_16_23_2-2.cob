      *>--- conformance-case
      *> id: 2002-SR-13_16_23_2-2
      *> rules: [2002-SR-13.16.23.2-2]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.16.23.2 SR2 (FROM clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> SR2: FROM's sending category must be MOVE-permissible to the
      *> subject's PICTURE; numeric WS-NUM to PIC 9(3) and "ABC" to PIC
      *> X(5) are permitted; what the text leaves to the implementor,
      *> which this test does not show: B.3 item 1: "the screen section
      *> ... dependent on the functionality of the processor" leaves the
      *> screen section to the processor. The test also DISPLAYs
      *> unedited numeric WS-R1, whose form 14.9.11.4 GR1 leaves open
      *> (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-1); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. FROMCAT.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-NUM      PIC 99    VALUE 7.
000600 01 WS-E        PIC ZZ9.
000700 01 WS-R2       PIC X(5).
000800 SCREEN SECTION.
000900 01 S-1.
001000    05 LINE 1 COLUMN 1 PIC 9(3) FROM WS-NUM.
001100    05 LINE 2 COLUMN 1 PIC X(5) FROM "ABC".
001200 PROCEDURE DIVISION.
001300 MAIN-PARA.
001400     MOVE WS-NUM TO WS-E
001500     MOVE "ABC" TO WS-R2
001600     DISPLAY "[" WS-E "]"
001700     DISPLAY "[" WS-R2 "]"
001800     STOP RUN.
