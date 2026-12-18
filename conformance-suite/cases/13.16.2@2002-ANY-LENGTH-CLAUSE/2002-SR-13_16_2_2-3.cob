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
      *> from the confirmation pass's redraft (WRONG original) by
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
       PROCEDURE DIVISION.
           MOVE FUNCTION LENF(WS-A) TO WS-N
           DISPLAY WS-N
           MOVE FUNCTION LENF(WS-B) TO WS-N
           DISPLAY WS-N
           STOP RUN.
       END PROGRAM MAINP.
