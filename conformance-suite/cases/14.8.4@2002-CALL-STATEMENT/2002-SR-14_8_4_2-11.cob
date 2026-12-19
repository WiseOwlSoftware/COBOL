      *>--- conformance-case
      *> id: 2002-SR-14_8_4_2-11
      *> rules: [2002-SR-14.8.4.2-11]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.4.2 SR11 (CALL statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-GRP.
          05 WS-A PIC X(3) VALUE "ABC".
          05 WS-B PIC 9(3) VALUE 7.
       01 WS-C PIC 9(3) VALUE 5.
       01  WS-B-E PIC ZZ9.
       01  WS-C-E PIC ZZ9.
       PROCEDURE DIVISION.
           CALL "SUBPROG" USING BY REFERENCE WS-GRP WS-C
           DISPLAY WS-A
           MOVE WS-B TO WS-B-E
           DISPLAY WS-B-E
           MOVE WS-C TO WS-C-E
           DISPLAY WS-C-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-GRP.
          05 L-A PIC X(3).
          05 L-B PIC 9(3).
       01 L-C PIC 9(3).
       PROCEDURE DIVISION USING L-GRP L-C.
           MOVE "XYZ" TO L-A
           ADD 1 TO L-B
           ADD 10 TO L-C
           GOBACK.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
