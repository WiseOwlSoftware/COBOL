      *>--- conformance-case
      *> id: 2002-GR-8_6_3-p10
      *> rules: [2002-GR-8.6.3-p10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.6.3 p10 (Scope and life cycle of data). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(3) VALUE 5.
       01 WS-B PIC 9(3) VALUE 50.
       01  WS-A-E PIC ZZ9.
       01  WS-B-E PIC ZZ9.
       PROCEDURE DIVISION.
           CALL "SUBP" USING WS-A
           CALL "SUBP" USING WS-B
           MOVE WS-A TO WS-A-E
           DISPLAY WS-A-E
           MOVE WS-B TO WS-B-E
           DISPLAY WS-B-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LK-VAL-E PIC ZZ9.
       LINKAGE SECTION.
       01 LK-VAL PIC 9(3).
       PROCEDURE DIVISION USING LK-VAL.
           MOVE LK-VAL TO LK-VAL-E
           DISPLAY LK-VAL-E
           ADD 10 TO LK-VAL
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
