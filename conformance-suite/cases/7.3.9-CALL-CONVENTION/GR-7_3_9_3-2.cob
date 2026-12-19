      *>--- conformance-case
      *> id: GR-7_3_9_3-2
      *> rules: [GR-7.3.9.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.9.3 GR2 (CALL-CONVENTION directive). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:7.3.9.3 GR2a) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>CALL-CONVENTION COBOL
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       PROCEDURE DIVISION.
           CALL "SUB1"
           CALL "SUB1"
           CANCEL "SUB1"
           CALL "SUB1"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUB1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CNT PIC 9 VALUE 0.
       01  WS-CNT-E PIC X.
       PROCEDURE DIVISION.
           ADD 1 TO WS-CNT
           MOVE WS-CNT TO WS-CNT-E
           DISPLAY WS-CNT-E
           GOBACK.
       END PROGRAM SUB1.
       END PROGRAM MAINPROG.
