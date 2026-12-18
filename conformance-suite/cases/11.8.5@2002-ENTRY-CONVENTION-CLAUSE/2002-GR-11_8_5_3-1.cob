      *>--- conformance-case
      *> id: 2002-GR-11_8_5_3-1
      *> rules: [2002-GR-11.8.5.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.8.5.3 GR1 (ENTRY-CONVENTION clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECMAIN.
       OPTIONS.
           ENTRY-CONVENTION IS COBOL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 9(3) VALUE 5.
       01 WS-TXT PIC X(5) VALUE SPACES.
       PROCEDURE DIVISION.
           CALL "ECSUB" USING WS-NUM WS-TXT
           DISPLAY WS-NUM
           DISPLAY WS-TXT
           STOP RUN.
       END PROGRAM ECMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECSUB.
       OPTIONS.
           ENTRY-CONVENTION IS COBOL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-NUM PIC 9(3).
       01 LK-TXT PIC X(5).
       PROCEDURE DIVISION USING LK-NUM LK-TXT.
           DISPLAY "IN SUB " LK-NUM
           ADD 37 TO LK-NUM
           MOVE "DONE" TO LK-TXT
           GOBACK.
       END PROGRAM ECSUB.
