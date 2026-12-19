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
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> 12.2.7.2 SR14 and the CALL format: a call through a prototype
      *> is CALL [literal-1] AS program-prototype-name-1; plain 'CALL
      *> SUBPROTO' reads SUBPROTO as identifier-1, a data item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROTO AS "SUBPROG" IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-NUM PIC 9(3).
       PROCEDURE DIVISION USING LK-NUM.
       END PROGRAM SUBPROTO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPGM AS "SUBPROG".
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-NUM PIC 9(3).
       PROCEDURE DIVISION USING LK-NUM.
           ADD 1 TO LK-NUM
           DISPLAY "IN SUBPROG"
           GOBACK.
       END PROGRAM SUBPGM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM SUBPROTO AS "SUBPROG".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 9(3) VALUE 41.
       01 WS-ED PIC ZZ9.
       PROCEDURE DIVISION.
           CALL AS SUBPROTO USING WS-NUM
           MOVE WS-NUM TO WS-ED
           DISPLAY WS-ED
           STOP RUN.
       END PROGRAM MAINPROG.
