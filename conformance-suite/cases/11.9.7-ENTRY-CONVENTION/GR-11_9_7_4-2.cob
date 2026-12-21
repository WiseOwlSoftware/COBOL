      *>--- conformance-case
      *> id: GR-11_9_7_4-2
      *> rules: [GR-11.9.7.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:11.9.7.4 GR2 (ENTRY-CONVENTION clause). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:11.9.7.4 GR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       OPTIONS.
           ENTRY-CONVENTION IS COBOL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 9(3) VALUE 41.
       PROCEDURE DIVISION.
           CALL "SUBPROG" USING WS-NUM
           DISPLAY "RESULT " WS-NUM
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SubProg.
       OPTIONS.
           ENTRY-CONVENTION IS COBOL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-NUM PIC 9(3).
       PROCEDURE DIVISION USING LK-NUM.
           ADD 1 TO LK-NUM
           DISPLAY "IN SUBPROG"
           GOBACK.
       END PROGRAM SubProg.
