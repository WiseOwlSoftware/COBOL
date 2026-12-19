      *>--- conformance-case
      *> id: 2002-GR-15-2
      *> rules: [2002-GR-15-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15 GR2 (Intrinsic functions). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability rule: never DISPLAY an unedited numeric item. N is
      *> PIC 9(3) and is DISPLAYed twice; INTEGER and LENGTH are integer
      *> functions (15.38 p2, 15.47 Table 1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3).
       01 E PIC 99.9.
       01 A PIC X(5).
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION INTEGER(7.9) + 1
           MOVE N TO E
           DISPLAY E
           MOVE FUNCTION UPPER-CASE("abcde") TO A
           DISPLAY A
           COMPUTE N = FUNCTION LENGTH("ABC") * 2
           MOVE N TO E
           DISPLAY E
           STOP RUN.
