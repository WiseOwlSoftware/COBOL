      *>--- conformance-case
      *> id: 2002-SR-13_16_2_2-3
      *> rules: [2002-SR-13.16.2.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.2.2 SR3 (ANY LENGTH clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: SR3:
      *> in a function the ANY LENGTH subject 'shall be referenced ...
      *> as a formal parameter with the BY REFERENCE phrase'; GR1 b)
      *> makes its length that of the argument; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. LENF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-ARG PIC X ANY LENGTH.
       01 LK-RES PIC 9(4).
       PROCEDURE DIVISION USING BY REFERENCE LK-ARG RETURNING LK-RES.
           MOVE FUNCTION LENGTH(LK-ARG) TO LK-RES
           GOBACK.
       END FUNCTION LENF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION LENF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "HELLO".
       01 WS-B PIC X(12) VALUE "ABCDEFGHIJKL".
       01 WS-N PIC 9(4).
       01 WS-E PIC Z(3)9.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENF(WS-A) TO WS-N
           MOVE WS-N TO WS-E
           DISPLAY WS-E
           MOVE FUNCTION LENF(WS-B) TO WS-N
           MOVE WS-N TO WS-E
           DISPLAY WS-E
           STOP RUN.
       END PROGRAM MAINP.
