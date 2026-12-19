      *>--- conformance-case
      *> id: 2002-SR-14_8_4_2-17
      *> rules: [2002-SR-14.8.4.2-17]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.4.2 SR17 (CALL statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> SR17: BY CONTENT shall not be omitted when identifier-4 is
      *> permitted as a receiving operand. Test DISPLAYs unedited
      *> numeric WS-X/WS-Y and never reaches format 3; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC 9(3) VALUE 5.
       01 WS-Y PIC 9(3) VALUE 5.
       01 WS-E PIC ZZ9.
       PROCEDURE DIVISION.
           CALL "SUBP" AS NESTED USING WS-X
           MOVE WS-X TO WS-E
           DISPLAY WS-E
           CALL "SUBP" AS NESTED USING BY CONTENT WS-Y
           MOVE WS-Y TO WS-E
           DISPLAY WS-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-X PIC 9(3).
       PROCEDURE DIVISION USING LK-X.
           MOVE 99 TO LK-X
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
