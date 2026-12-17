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
       PROCEDURE DIVISION.
           CALL "SUBP" USING WS-A
           CALL "SUBP" USING WS-B
           DISPLAY WS-A
           DISPLAY WS-B
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-VAL PIC 9(3).
       PROCEDURE DIVISION USING LK-VAL.
           DISPLAY LK-VAL
           ADD 10 TO LK-VAL
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
