      *>--- conformance-case
      *> id: 2002-SR-14_7_1_2_1-L2_1
      *> rules: [2002-SR-14.7.1.2.1-L2.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.1.2.1 SRL2.1 (Elementary items). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "HELLO".
       01 WS-N PIC 9(3) VALUE 123.
       01  WS-N-E PIC ZZ9.
       PROCEDURE DIVISION.
           CALL "INNERP" USING WS-A WS-N
           DISPLAY WS-A
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LK-N-E PIC ZZ9.
       LINKAGE SECTION.
       01 LK-A PIC X(5).
       01 LK-N PIC 9(3).
       PROCEDURE DIVISION USING LK-A LK-N.
           DISPLAY LK-A
           MOVE LK-N TO LK-N-E
           DISPLAY LK-N-E
           MOVE "WORLD" TO LK-A
           ADD 1 TO LK-N
           GOBACK.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
