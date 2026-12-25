      *>--- conformance-case
      *> id: SR-7_2_3_3-1
      *> rules: [SR-7.2.3.3-1, 2014-SR-7.2.2.2-1, GR-7.2.3.4-6,
      *>    2014-GR-7.2.2.3-6]
      *> accept: {from: 2014}
      *> files: [ADDEND.cpy, MSGLIT.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.3 SR1 (COPY statement). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> §2023:7.2.3.4 GR6: the library text replaces the COPY statement
      *> "beginning with the reserved word COPY and ending with the
      *> separator period, inclusive": the text before it and after it on
      *> the same line stays, 2 + 3 * 10 (5 if the rest of the line is
      *> lost).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CPYPOS.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  WS-N PIC 99.
       01  WS-N-E PIC Z9.
000600 PROCEDURE DIVISION.
000700     COMPUTE WS-N = 2 + COPY ADDEND. * 10
           MOVE WS-N TO WS-N-E
000800     DISPLAY WS-N-E
000900     DISPLAY COPY MSGLIT.
001000     STOP RUN.
