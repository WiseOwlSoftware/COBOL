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
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC 9(3) VALUE 5.
       01 WS-Y PIC 9(3) VALUE 5.
       PROCEDURE DIVISION.
           CALL "SUBP" USING WS-X
           DISPLAY WS-X
           CALL "SUBP" USING BY CONTENT WS-Y
           DISPLAY WS-Y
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
