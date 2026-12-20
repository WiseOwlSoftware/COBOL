      *>--- conformance-case
      *> id: 2002-GR-14_8_4_3-8
      *> rules: [2002-GR-14.8.4.3-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.4.3 GR8 (CALL statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-NUM PIC S9(3) SIGN LEADING SEPARATE VALUE +7.
       01  W-NUM-E PIC +999.
       PROCEDURE DIVISION.
           CALL "SUBP" USING BY CONTENT W-NUM
           MOVE W-NUM TO W-NUM-E
           DISPLAY W-NUM-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  L-NUM-E PIC +999.
       LINKAGE SECTION.
       01 L-NUM PIC S9(3) SIGN LEADING SEPARATE.
       PROCEDURE DIVISION USING L-NUM.
           MOVE L-NUM TO L-NUM-E
           DISPLAY L-NUM-E
           MOVE 999 TO L-NUM
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
