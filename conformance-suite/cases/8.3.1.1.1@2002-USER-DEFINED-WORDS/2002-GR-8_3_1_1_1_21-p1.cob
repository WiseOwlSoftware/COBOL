      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1_21-p1
      *> rules: [2002-GR-8.3.1.1.1.21-p1, 2014-GR-8.3.1.1.1.21-p1,
      *>    2014-SR-8.3.1.1.1-p13, 2002-SR-8.3.1.1.1-p13]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.1.21 p1 (User-defined words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDONE IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-N PIC 9(2).
       PROCEDURE DIVISION USING LK-N.
       END PROGRAM ADDONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM ADDONE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(2) VALUE 41.
       01  WS-N-E PIC Z9.
       PROCEDURE DIVISION.
           CALL ADDONE USING WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDONE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-N PIC 9(2).
       PROCEDURE DIVISION USING LK-N.
           ADD 1 TO LK-N
           GOBACK.
       END PROGRAM ADDONE.
