      *>--- conformance-case
      *> id: 2002-GR-8_4_4-p1
      *> rules: [2002-GR-8.4.4-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.4 p1 (References). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WRONG: An implicit
      *> reference occurs when the identifier in the VARYING or UNTIL
      *> phrase is initialized, modified, or evaluated by the PERFORM
      *> control mechanism; I goes 1, 2, 3; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. REFTEST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 I   PIC 9  VALUE 7.
000550 01 E   PIC Z.
000600 PROCEDURE DIVISION.
000700 MAIN-PARA.
000800     PERFORM BODY-PARA
000900         VARYING I FROM 1 BY 1 UNTIL I > 2
000950     MOVE I TO E
001000     DISPLAY "I=" E
001100     STOP RUN.
001200 BODY-PARA.
001250     MOVE I TO E
001300     DISPLAY E.
