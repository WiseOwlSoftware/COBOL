      *>--- conformance-case
      *> id: SR-7_2_3_3-7
      *> rules: [SR-7.2.3.3-7, SR-7.2.2.4-p1, 2014-SR-7.2.2.2-7,
      *>    2014-SR-7.2.1.3-p1]
      *> accept: {from: 2014}
      *> files: [CPY7T.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.3 SR7 (COPY statement). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CPYEMP.
000300 PROCEDURE DIVISION.
000400 MAIN-PARA.
000500     COPY CPY7T REPLACING ==DISPLAY "B"== BY == ==.
000600     DISPLAY "END"
000700     STOP RUN.
