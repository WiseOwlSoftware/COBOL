      *>--- conformance-case
      *> id: 2002-SR-14_7_1_2_2-p2-legal
      *> rules: [2002-SR-14.7.1.2.2-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.1.2.2 p2 (Elementary items). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WEAK:
      *> 14.7.1.2.2 governs BY CONTENT/VALUE arguments; the test passes
      *> its pointers BY REFERENCE (default), which 14.7.1.2.1 p2
      *> governs, so this rule's SET conformance is never reached; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DATA PIC X(5) VALUE "HELLO".
       01 WS-PTR USAGE POINTER.
       01 WS-NUL USAGE POINTER.
       PROCEDURE DIVISION.
           SET WS-PTR TO ADDRESS OF WS-DATA
           SET WS-NUL TO NULL
           CALL "SUBP" USING BY CONTENT WS-PTR WS-NUL
           IF WS-PTR = ADDRESS OF WS-DATA
               DISPLAY "UNCHANGED"
           ELSE
               DISPLAY "CHANGED"
           END-IF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LP USAGE POINTER.
       01 LN USAGE POINTER.
       01 LD PIC X(5).
       PROCEDURE DIVISION USING LP LN.
           SET ADDRESS OF LD TO LP
           DISPLAY LD
           IF LN = NULL
               DISPLAY "NULL"
           ELSE
               DISPLAY "NOT NULL"
           END-IF
           SET LP TO NULL
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
