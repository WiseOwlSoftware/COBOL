      *>--- conformance-case
      *> id: 2002-GR-C_2_1-p1
      *> rules: [2002-GR-C.2.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:C.2.1 p1 (?). An output test: the program must translate
      *> and run at 2002 and DISPLAY exactly the lines its .out holds,
      *> the outcome the rule requires. Placed from written and run by
      *> the review pass of the suite-2002 stage 1 (kb/Work PB7257), its
      *> verdict on the earlier test WRONG: Portability: the program
      *> must never DISPLAY an unedited numeric item. Line 10 DISPLAYs
      *> total-amount (PIC 9(3)), whose display form is the
      *> implementor's choice; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. IDCHARS.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 total-amount PIC 9(3) VALUE 12.
000550 01 Edit-Amount PIC ZZ9.
000600 01 Abc-Xyz PIC X(5) VALUE "HELLO".
000700 PROCEDURE DIVISION.
000800 main-para.
000900     ADD 30 TO TOTAL-AMOUNT
001000     MOVE total-amount TO EDIT-AMOUNT
001050     DISPLAY edit-amount
001100     MOVE "WORLD" TO abc-xyz
001200     DISPLAY ABC-XYZ
001300     STOP RUN.
