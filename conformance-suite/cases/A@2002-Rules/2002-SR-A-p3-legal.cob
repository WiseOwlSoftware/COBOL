      *>--- conformance-case
      *> id: 2002-SR-A-p3-legal
      *> rules: [2002-SR-A-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A p3 (?). An output test: the program must translate and
      *> run at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> review pass of the suite-2002 stage 1 (kb/Work PB7257), its
      *> verdict on the earlier test IMPLEMENTOR: Annex A p3: "The
      *> communications facility may be used only in a program
      *> definition." The test uses a CD within a program definition,
      *> which is the permitted form; what the text leaves to the
      *> implementor, which this test does not show: Annex A p2: "The
      *> communications facility is an optional element in this
      *> International Standard". An implementation may omit it, so a
      *> conforming compiler may reject the whole program. DISPLAY
      *> CD-COUNT also leaves the numeric form open; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. COMMPRG.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  WS-COUNT-ED PIC -(5)9.
000600 COMMUNICATION SECTION.
000700 CD CD-IN FOR INPUT
000800     SYMBOLIC QUEUE IS CD-QUEUE
000900     MESSAGE COUNT IS CD-COUNT.
001000 PROCEDURE DIVISION.
001100 MAIN-PARA.
001200     MOVE "ORDERS" TO CD-QUEUE
001300     IF CD-QUEUE = "ORDERS"
001400         DISPLAY "QUEUE OK"
001500     ELSE
001600         DISPLAY "QUEUE BAD"
001700     END-IF
001800     MOVE 42 TO CD-COUNT
001900     MOVE CD-COUNT TO WS-COUNT-ED
002000     DISPLAY "[" WS-COUNT-ED "]"
002100     STOP RUN.
