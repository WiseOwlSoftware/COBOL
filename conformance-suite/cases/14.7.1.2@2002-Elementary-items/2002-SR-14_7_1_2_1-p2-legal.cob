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
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DATA PIC X(5) VALUE "HELLO".
       01 WS-PTR USAGE POINTER.
       PROCEDURE DIVISION.
           SET WS-PTR TO ADDRESS OF WS-DATA
           CALL "SUBP" USING BY REFERENCE WS-PTR
           DISPLAY WS-DATA
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-PTR USAGE POINTER.
       01 LS-DATA PIC X(5).
       PROCEDURE DIVISION USING LS-PTR.
           SET ADDRESS OF LS-DATA TO LS-PTR
           DISPLAY LS-DATA
           MOVE "WORLD" TO LS-DATA
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
