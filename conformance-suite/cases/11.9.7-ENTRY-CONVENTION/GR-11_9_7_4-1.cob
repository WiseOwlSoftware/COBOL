      *>--- conformance-case
      *> id: GR-11_9_7_4-1
      *> rules: [GR-11.9.7.4-1, SR-8.10-T1.25, 2014-GR-11.9.6.3-1,
      *>    2014-FMT-11.9.6.1, 2014-SR-8.10-T1.18]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:11.9.7.4 GR1 (ENTRY-CONVENTION clause). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:11.9.7.4 GR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       OPTIONS.
           ENTRY-CONVENTION IS COBOL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(3) VALUE 5.
       01  WS-A-E PIC ZZ9.
       PROCEDURE DIVISION.
           CALL "SUBPROG" USING WS-A
           MOVE WS-A TO WS-A-E
           DISPLAY "A=" WS-A-E
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       OPTIONS.
           ENTRY-CONVENTION IS COBOL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-A PIC 9(3).
       PROCEDURE DIVISION USING LK-A.
           ADD 1 TO LK-A
           GOBACK.
       END PROGRAM SUBPROG.
