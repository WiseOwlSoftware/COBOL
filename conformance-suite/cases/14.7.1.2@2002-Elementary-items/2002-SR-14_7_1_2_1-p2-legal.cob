      *>--- conformance-case
      *> id: 2002-SR-14_7_1_2_1-p2-legal
      *> rules: [2002-SR-14.7.1.2.1-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.1.2.1 p2 (Elementary items). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> 14.8.4.2 SR11: if BY REFERENCE is specified or implied for
      *> identifier-2, it shall be neither a strongly-typed group item
      *> nor a data item of class object or pointer; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DATA PIC X(5) VALUE "HELLO".
       01 WS-PTR USAGE POINTER.
       PROCEDURE DIVISION.
           SET WS-PTR TO ADDRESS OF WS-DATA
           CALL "SUBP" USING BY CONTENT WS-PTR
           DISPLAY WS-DATA
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-VIEW PIC X(5) BASED.
       LINKAGE SECTION.
       01 LS-PTR USAGE POINTER.
       PROCEDURE DIVISION USING LS-PTR.
           SET ADDRESS OF WS-VIEW TO LS-PTR
           DISPLAY WS-VIEW
           MOVE "WORLD" TO WS-VIEW
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
