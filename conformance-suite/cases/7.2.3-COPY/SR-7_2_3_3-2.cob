      *>--- conformance-case
      *> id: SR-7_2_3_3-2
      *> rules: [SR-7.2.3.3-2, 2014-SR-7.2.2.2-2]
      *> accept: {from: 2014}
      *> files: [CPYA.cpy, CPYB.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.3 SR2 (COPY statement). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CPYTST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 COPY CPYA.
000600 01 WS-B PIC X(3) VALUE "ABC". COPY CPYB.
       01  WS-C-E PIC X.
000700 PROCEDURE DIVISION.
000800     DISPLAY WS-A
           MOVE WS-C TO WS-C-E
000900     DISPLAY WS-B WS-C-E
001000     STOP RUN.
