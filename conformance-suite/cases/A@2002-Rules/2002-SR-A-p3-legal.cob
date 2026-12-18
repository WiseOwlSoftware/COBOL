      *>--- conformance-case
      *> id: 2002-SR-A-p3-legal
      *> rules: [2002-SR-A-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A p3 (?). An output test: the program must translate and
      *> run at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. COMMPRG.
000300 DATA DIVISION.
000400 COMMUNICATION SECTION.
000500 CD CD-IN FOR INPUT
000600     SYMBOLIC QUEUE IS CD-QUEUE
000700     MESSAGE COUNT IS CD-COUNT.
000800 PROCEDURE DIVISION.
000900 MAIN-PARA.
001000     MOVE "ORDERS" TO CD-QUEUE
001100     MOVE 42 TO CD-COUNT
001200     DISPLAY "[" CD-QUEUE "]"
001300     DISPLAY CD-COUNT
001400     STOP RUN.
