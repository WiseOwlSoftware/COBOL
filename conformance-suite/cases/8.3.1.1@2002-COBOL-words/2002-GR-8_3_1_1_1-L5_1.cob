      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1-L5_1
      *> rules: [2002-GR-8.3.1.1.1-L5.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.1 GRL5.1 (COBOL words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROTO AS "SUBPROG" IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-NUM PIC 9(3).
       PROCEDURE DIVISION USING LK-NUM.
       END PROGRAM SUBPROTO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-NUM PIC 9(3).
       PROCEDURE DIVISION USING LK-NUM.
           ADD 1 TO LK-NUM
           DISPLAY "IN SUBPROG"
           GOBACK.
       END PROGRAM SUBPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM SUBPROTO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 9(3) VALUE 41.
       PROCEDURE DIVISION.
           CALL SUBPROTO USING WS-NUM
           DISPLAY WS-NUM
           STOP RUN.
       END PROGRAM MAINPROG.
