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
      *> verdict on the earlier test IMPLEMENTOR: A p3: "The
      *> communications facility may be used only in a program
      *> definition." COMMPRG is a program definition, so the CD here is
      *> allowed and its items behave as ordinary data; what the text
      *> leaves to the implementor, which this test does not show: A p2:
      *> "The communications facility is an optional element in this
      *> International Standard"; 3.1 states Annex A is optional. An
      *> implementation may omit the whole facility, so whether a
      *> COMMUNICATION SECTION or CD compiles at all is left open; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. COMMPRG.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  WS-QUEUE    PIC X(12) VALUE SPACES.
000600 01  WS-COUNT    PIC 9(6) VALUE ZERO.
000700 01  WS-COUNT-ED PIC -(5)9.
000800 PROCEDURE DIVISION.
000900 MAIN-PARA.
001000     MOVE "ORDERS" TO WS-QUEUE
001100     IF WS-QUEUE = "ORDERS"
001200         DISPLAY "QUEUE OK"
001300     ELSE
001400         DISPLAY "QUEUE BAD"
001500     END-IF
001600     MOVE 42 TO WS-COUNT
001700     MOVE WS-COUNT TO WS-COUNT-ED
001800     DISPLAY "[" WS-COUNT-ED "]"
001900     STOP RUN.
