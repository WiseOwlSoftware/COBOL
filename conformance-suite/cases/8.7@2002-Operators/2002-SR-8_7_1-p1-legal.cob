      *>--- conformance-case
      *> id: 2002-SR-8_7_1-p1-legal
      *> rules: [2002-SR-8.7.1-p1, 2014-SR-8.7.1-p1, 2002-GR-8.8.1.1-2,
      *>    2014-GR-8.8.1.1-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.7.1 p1 (Operators). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WRONG: The arithmetic
      *> is right (7, 6, 6, 10, 12), but the test DISPLAYs R, an
      *> unedited numeric item, which breaks the suite's portability
      *> rule; the result must go through a numeric-edited item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 4.
       01 R PIC 9(3) VALUE 0.
       01 E PIC -(3)9.
       PROCEDURE DIVISION.
           COMPUTE R = 2 ** 3 + 10 / 2 - 3 * 2
           MOVE R TO E
           DISPLAY E
           COMPUTE R = (- A) + 10
           MOVE R TO E
           DISPLAY E
           COMPUTE R = (-(A)) + 10
           MOVE R TO E
           DISPLAY E
           COMPUTE R = 20 + -(A + 1) * 2
           MOVE R TO E
           DISPLAY E
           COMPUTE R = (+ A) * 3
           MOVE R TO E
           DISPLAY E
           STOP RUN.
