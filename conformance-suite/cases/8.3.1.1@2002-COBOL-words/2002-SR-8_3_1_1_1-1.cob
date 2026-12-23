      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_1-1
      *> rules: [2002-SR-8.3.1.1.1-1, 2014-SR-8.3.1.1.1-1,
      *>    2014-SR-8.3.1.1.1-p3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.1 SR1 (COBOL words). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CVNAME.
000300 >>DEFINE ALPHA AS 1
000400 DATA DIVISION.
000500 WORKING-STORAGE SECTION.
000600 01  ALPHA PIC X(4) VALUE "DATA".
000700 PROCEDURE DIVISION.
000800 MAIN-PARA.
000900 >>IF ALPHA = 1
001000     DISPLAY "DEFINED"
001100 >>ELSE
001200     DISPLAY "NOT DEFINED"
001300 >>END-IF
001400     DISPLAY ALPHA
001500     STOP RUN.
