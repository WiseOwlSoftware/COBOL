      *>--- conformance-case
      *> id: 2002-GR-14_7_1_2-p1
      *> rules: [2002-GR-14.7.1.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.1.2 p1 (Parameters). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG: Suite
      *> rule: never DISPLAY an unedited numeric item. Line 9 DISPLAYs A
      *> PIC 9(3), whose device form is implementor's (14.9.11.4 GR 1).
      *> MOVE it to numeric-edited first; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) VALUE 1.
       01 B PIC X(3) VALUE "ABC".
       01 A-ED PIC ZZ9.
       PROCEDURE DIVISION.
           CALL "SUBP" USING BY REFERENCE A BY CONTENT B
           MOVE A TO A-ED
           DISPLAY A-ED
           DISPLAY B
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 9(3).
       01 Y PIC X(3).
       PROCEDURE DIVISION USING X Y.
           ADD 100 TO X
           DISPLAY Y
           MOVE "XYZ" TO Y
           GOBACK.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
