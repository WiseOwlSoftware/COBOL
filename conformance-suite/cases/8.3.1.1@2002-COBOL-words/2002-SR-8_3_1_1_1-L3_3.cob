      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_1-L3_3
      *> rules: [2002-SR-8.3.1.1.1-L3.3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.1 SRL3.3 (COBOL words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPGM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-VAL PIC 9(2) VALUE 5.
       01  WS-VAL-E PIC Z9.
       PROCEDURE DIVISION.
           CALL "SUBPGM" USING WS-VAL
           MOVE WS-VAL TO WS-VAL-E
           DISPLAY "AFTER " WS-VAL-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPGM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LK-VAL-E PIC Z9.
       LINKAGE SECTION.
       01 LK-VAL PIC 9(2).
       PROCEDURE DIVISION USING LK-VAL.
           MOVE LK-VAL TO LK-VAL-E
           DISPLAY "IN SUBPGM " LK-VAL-E
           ADD 10 TO LK-VAL
           EXIT PROGRAM.
       END PROGRAM SUBPGM.
       END PROGRAM MAINPGM.
