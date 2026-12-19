      *>--- conformance-case
      *> id: 2002-GR-3_1_8-2
      *> rules: [2002-GR-3.1.8-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:3.1.8 GR2 (A conforming implementation). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR2 lets a conforming implementation give
      *> different functionality to elements 'not required for
      *> conformance' whose standard support 'is not claimed'; no output
      *> can show it; what the text leaves to the implementor, which
      *> this test does not show: 'language elements ... not required
      *> for conformance ... and standard support for that element is
      *> not claimed by the implementor' leaves open which optional
      *> elements behave differently. Also DISPLAY C shows an unedited
      *> numeric item, whose device form is the implementor's; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONF01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) VALUE 125.
       01 B PIC 9(3) VALUE 17.
       01 C PIC 9(4) VALUE 0.
       01 D PIC ZZZ9.
       PROCEDURE DIVISION.
           ADD A B GIVING C
           MOVE C TO D
           DISPLAY "D=" D
           STOP RUN.
