      *>--- conformance-case
      *> id: 2002-SR-14_8_4_2-18
      *> rules: [2002-SR-14.8.4.2-18]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.4.2 SR18 (CALL statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N BINARY-LONG VALUE 42.
       01 WS-OUT PIC 9(3).
       PROCEDURE DIVISION.
           CALL "SUBP" USING BY VALUE WS-N
           MOVE WS-N TO WS-OUT
           DISPLAY "AFTER " WS-OUT
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D PIC 9(3).
       LINKAGE SECTION.
       01 LS-N BINARY-LONG.
       PROCEDURE DIVISION USING BY VALUE LS-N.
           MOVE LS-N TO WS-D
           DISPLAY "GOT " WS-D
           ADD 1 TO LS-N
           MOVE LS-N TO WS-D
           DISPLAY "NOW " WS-D
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
