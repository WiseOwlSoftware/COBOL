      *>--- conformance-case
      *> id: 2002-GR-8_1_2_1-5
      *> rules: [2002-GR-8.1.2.1-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.1.2.1 GR5 (COBOL character repertoire). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: Substitute graphics may be specified by the
      *> implementor; standard graphics (* / ** > < >= <= ( ) :) are
      *> portable. DISPLAY R shows an unedited numeric item; what the
      *> text leaves to the implementor, which this test does not show:
      *> 'substitute graphics may be specified by the implementor to
      *> replace the characters not represented': which characters lack
      *> graphics and what replaces them is the implementor's, so only
      *> standard graphics are portable; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPCHK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 7.
       01 B PIC 9(4) VALUE 3.
       01 R PIC 9(4) VALUE 0.
       01 R-ED PIC -(5)9.
       01 S PIC X(6) VALUE "QWERTY".
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = (A + B) * 2 - A / 7 + B ** 2.
           MOVE R TO R-ED.
           DISPLAY R-ED.
           IF A > B AND B < A AND A >= 7 AND B <= 3 AND A NOT = B
              DISPLAY "REL-OK"
           ELSE
              DISPLAY "REL-BAD"
           END-IF.
           DISPLAY S(2:3).
           STOP RUN.
