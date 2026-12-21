      *>--- conformance-case
      *> id: GR-7_3_9_3-1
      *> rules: [GR-7.3.9.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.9.3 GR1 (CALL-CONVENTION directive). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:7.3.9.3 GR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC 9 VALUE 1.
       PROCEDURE DIVISION.
           CALL "subp" USING WS-X
           DISPLAY "X=" WS-X
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LX PIC 9.
       PROCEDURE DIVISION USING LX.
           ADD 1 TO LX
           DISPLAY "IN SUBP"
           GOBACK.
       END PROGRAM SUBP.
