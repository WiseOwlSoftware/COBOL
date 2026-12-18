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
      *> from the confirmation pass's redraft (WEAK original) by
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
           CALL "SUBP" USING WS-PTR WS-NUL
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
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
