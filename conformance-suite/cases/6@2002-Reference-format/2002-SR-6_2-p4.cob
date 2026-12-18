      *>--- conformance-case
      *> id: 2002-SR-6_2-p4
      *> rules: [2002-SR-6.2-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.2 p4 (Reference format). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. MARGA.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  WS-X PIC X(5) VALUE "HELLO".
000600 PROCEDURE DIVISION.
000700 MAIN-PARA.
000800     PERFORM SUB-PARA
000900     DISPLAY "MAIN"
001000     STOP RUN.
001100 SUB-PARA.
001200     DISPLAY WS-X.
