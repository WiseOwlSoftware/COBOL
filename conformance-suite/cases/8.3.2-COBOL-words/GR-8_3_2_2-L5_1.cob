      *>--- conformance-case
      *> id: GR-8_3_2_2-L5_1
      *> rules: [GR-8.3.2.2-L5.1, GR-8.3.2.2.22-p1,
      *>    2014-GR-8.3.1.1.1-L5.1, GR-8.3.2.2-L2.1,
      *>    2014-GR-8.3.1.1.1.21-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.3.2.2 GRL5.1 (COBOL words). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:8.3.2.2 GRL5.1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG-PROTO AS "SUBPROG" IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-N PIC 9(4).
       PROCEDURE DIVISION USING LK-N.
       END PROGRAM SUBPROG-PROTO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM SUBPROG-PROTO AS "SUBPROG".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(4) VALUE 41.
       01  WS-N-E PIC ZZZ9.
       PROCEDURE DIVISION.
           CALL SUBPROG-PROTO USING WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           DISPLAY "AFTER CALL"
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG AS "SUBPROG".
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-N PIC 9(4).
       PROCEDURE DIVISION USING LK-N.
           ADD 1 TO LK-N
           DISPLAY "IN SUBPROG"
           GOBACK.
       END PROGRAM SUBPROG.
