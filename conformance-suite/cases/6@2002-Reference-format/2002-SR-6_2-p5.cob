      *>--- conformance-case
      *> id: 2002-SR-6_2-p5
      *> rules: [2002-SR-6.2-p5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.2 p5 (Reference format). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> At which character position does margin R lie, so that a
      *> program could observably place text at or beyond it, e.g.
      *> column 73 and later in fixed form? Placed from the audit's
      *> draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. MARGINR.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  WS-TEXT PIC X(11) VALUE "MARGIN R OK".
000600 01  WS-NUM  PIC 9(3) VALUE 123.
000700 PROCEDURE DIVISION.
000800     DISPLAY WS-TEXT.
000900     DISPLAY WS-NUM.
001000     DISPLAY "AREA B TEXT".
001100     STOP RUN.
