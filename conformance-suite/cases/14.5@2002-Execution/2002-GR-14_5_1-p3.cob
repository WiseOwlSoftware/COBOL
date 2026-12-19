      *>--- conformance-case
      *> id: 2002-GR-14_5_1-p3
      *> rules: [2002-GR-14.5.1-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.1 p3 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(3) VALUE 12.
       01 WS-B PIC 9(3) VALUE 30.
       01 WS-R PIC 9(3) VALUE 0.
       01  WS-R-E PIC ZZ9.
       01  WS-A-E PIC ZZ9.
       PROCEDURE DIVISION.
           CALL "SUBP" USING BY CONTENT WS-A WS-B
                             BY REFERENCE WS-R
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           MOVE WS-A TO WS-A-E
           DISPLAY WS-A-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC 9(3).
       01 L-B PIC 9(3).
       01 L-R PIC 9(3).
       PROCEDURE DIVISION USING L-A L-B L-R.
           ADD L-A L-B GIVING L-R
           MOVE 999 TO L-A
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
