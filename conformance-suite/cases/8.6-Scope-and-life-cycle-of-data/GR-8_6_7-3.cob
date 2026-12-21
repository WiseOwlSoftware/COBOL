      *>--- conformance-case
      *> id: GR-8_6_7-3
      *> rules: [GR-8.6.7-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.6.7 GR3 (Scope and life cycle of data). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-VAL PIC 9(3) VALUE 5.
       01  WS-VAL-E PIC ZZ9.
       PROCEDURE DIVISION.
           CALL "SUBPROG" USING BY REFERENCE WS-VAL
           MOVE WS-VAL TO WS-VAL-E
           DISPLAY WS-VAL-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LK-NUM-E PIC ZZ9.
       LINKAGE SECTION.
       01 LK-NUM PIC 9(3).
       PROCEDURE DIVISION USING LK-NUM.
           MOVE LK-NUM TO LK-NUM-E
           DISPLAY LK-NUM-E
           ADD 10 TO LK-NUM
           GOBACK.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
