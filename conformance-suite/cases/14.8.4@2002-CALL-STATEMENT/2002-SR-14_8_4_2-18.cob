      *>--- conformance-case
      *> id: 2002-SR-14_8_4_2-18
      *> rules: [2002-SR-14.8.4.2-18]
      *> accept: [2002]
      *> requires: [2002-B.3-4]
      *> source-format: fixed
      *>---
      *> §2002:14.8.4.2 SR18 (CALL statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Formats 1 and 2 of CALL admit only BY REFERENCE and BY CONTENT
      *> in USING. BY VALUE appears only in Format 3, which needs AS
      *> NESTED or AS program-prototype-name-1; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N BINARY-LONG VALUE 42.
       01 WS-OUT PIC ZZ9.
       PROCEDURE DIVISION.
           CALL "SUBP" AS NESTED USING BY VALUE WS-N
           END-CALL
           MOVE WS-N TO WS-OUT
           DISPLAY "AFTER " WS-OUT
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D PIC ZZ9.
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
