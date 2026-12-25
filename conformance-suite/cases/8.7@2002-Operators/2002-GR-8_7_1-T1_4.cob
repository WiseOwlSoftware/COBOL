      *>--- conformance-case
      *> id: 2002-GR-8_7_1-T1_4
      *> rules: [2002-GR-8.7.1-T1.4, 2014-GR-8.7.1-T1, GR-8.7.1-T1.4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.7.1 Table 1 row 4 (Operators). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> 8.7.1: '/ | Division'. 84/4=21, 90/3=30, 100/5/2=10. The values
      *> are right, but the program DISPLAYs unedited numeric item C,
      *> against the portability rule; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVOP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) VALUE 84.
       01 B PIC 9(3) VALUE 4.
       01 C PIC 9(3) VALUE 0.
       01 E PIC ZZ9.
       PROCEDURE DIVISION.
           COMPUTE C = A / B.
           MOVE C TO E.
           DISPLAY E.
           COMPUTE C = 90 / 3.
           MOVE C TO E.
           DISPLAY E.
           COMPUTE C = 100 / 5 / 2.
           MOVE C TO E.
           DISPLAY E.
           STOP RUN.
