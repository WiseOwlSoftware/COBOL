      *>--- conformance-case
      *> id: SR-14_9_4_3-21
      *> rules: [SR-14.9.4.3-21, 2014-SR-14.9.4.2-21]
      *> accept: {from: 2014}
      *> requires: [A.3-16]
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR21 (CALL statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.4.3 SR21) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALLER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N USAGE BINARY-LONG VALUE 42.
       01 WS-D PIC 9(3).
       01  WS-D-E PIC ZZ9.
       PROCEDURE DIVISION.
           CALL "SUBV" AS NESTED USING BY VALUE WS-N
           MOVE WS-N TO WS-D
           MOVE WS-D TO WS-D-E
           DISPLAY "CALLER " WS-D-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S-D PIC 9(3).
       01  S-D-E PIC ZZ9.
       LINKAGE SECTION.
       01 P USAGE BINARY-LONG.
       PROCEDURE DIVISION USING BY VALUE P.
           ADD 1 TO P
           MOVE P TO S-D
           MOVE S-D TO S-D-E
           DISPLAY "SUBV " S-D-E
           GOBACK.
       END PROGRAM SUBV.
       END PROGRAM CALLER.
