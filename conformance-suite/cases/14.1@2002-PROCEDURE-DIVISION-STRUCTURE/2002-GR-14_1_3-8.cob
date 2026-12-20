      *>--- conformance-case
      *> id: 2002-GR-14_1_3-8
      *> rules: [2002-GR-14.1.3-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.1.3 GR8 (Procedure division structure). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC 9(3) VALUE 5.
       01  WS-X-E PIC ZZ9.
       PROCEDURE DIVISION.
           CALL "SUBP" USING BY REFERENCE WS-X
           MOVE WS-X TO WS-X-E
           DISPLAY WS-X-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LX PIC 9(3).
       PROCEDURE DIVISION USING LX.
           ADD 10 TO LX
           GOBACK.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
