      *>--- conformance-case
      *> id: 2002-GR-14_7_1_1-p3
      *> rules: [2002-GR-14.7.1.1-p3]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:14.7.1.1 p3 (Parameters). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> T has 3 elements at each CALL. By reference its maximum
      *> length, 10, is used, so the formal parameter of 10 characters
      *> is as long as it. By content it is a sending item of 3
      *> characters. No element above the count is read.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 99 VALUE 10.
       01 T.
          05 TE PIC X OCCURS 1 TO 10 DEPENDING ON N.
       PROCEDURE DIVISION.
           MOVE "ABCDEFGHIJ" TO T
           MOVE 3 TO N
           CALL "SUBREF" USING BY REFERENCE T
           DISPLAY T
           MOVE 10 TO N
           MOVE "ABCDEFGHIJ" TO T
           MOVE 3 TO N
           CALL "SUBCON" USING BY CONTENT T
           DISPLAY T
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBREF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(10).
       PROCEDURE DIVISION USING L.
           DISPLAY L (1:3)
           MOVE "0123456789" TO L
           DISPLAY L
           EXIT PROGRAM.
       END PROGRAM SUBREF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBCON.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L2 PIC X(3).
       PROCEDURE DIVISION USING L2.
           DISPLAY L2
           MOVE "XYZ" TO L2
           EXIT PROGRAM.
       END PROGRAM SUBCON.
