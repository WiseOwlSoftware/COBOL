      *>--- conformance-case
      *> id: 2002-GR-14_7_2-p3
      *> rules: [2002-GR-14.7.2-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.2 p3 (Conformance for parameters and returning
      *> items). An output test: the program must translate and run at
      *> 2002 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from the confirmation pass's redraft
      *> (WEAK original) by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-GRP.
          05 WS-A PIC 9(3) VALUE 0.
          05 WS-N PIC 9(2) VALUE 12.
       PROCEDURE DIVISION.
           CALL "SUBP" USING BY REFERENCE WS-GRP
           DISPLAY WS-GRP
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LS-NUM-E PIC ZZZZ9.
       LINKAGE SECTION.
       01 LS-NUM PIC 9(5).
       PROCEDURE DIVISION USING LS-NUM.
           MOVE LS-NUM TO LS-NUM-E
           DISPLAY LS-NUM-E
           ADD 1 TO LS-NUM
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
