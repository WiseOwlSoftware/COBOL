      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_88
      *> rules: [2002-GR-14.5.12.1.5-T14.88]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 88 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-REPORT-PAGE-LIMIT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECRPL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COUNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       PAGE-LIMIT-HANDLER SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-PAGE-LIMIT.
       PAGE-LIMIT-PARA.
           ADD 1 TO WS-COUNT
           DISPLAY FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           DISPLAY "START"
           RAISE EXCEPTION EC-REPORT-PAGE-LIMIT
           DISPLAY "CONTINUED " WS-COUNT
           STOP RUN.
