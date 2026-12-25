      *>--- conformance-case
      *> id: 2002-GR-8_4_2_4_3-1
      *> rules: [2002-GR-8.4.2.4.3-1, 2014-GR-8.4.2.4.3-1,
      *>    2014-SR-8.4.2.4.2-3, 2014-SR-8.3.2-4, 2014-SR-8.3.2-7,
      *>    2014-GR-9.3.6-p4, 2002-SR-8.3.2-4, 2002-SR-8.3.2-7,
      *>    2002-GR-9.3.5-p4]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.4.3 GR1 (Inline method invocation). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability rules forbid DISPLAYing an unedited numeric item;
      *> the test DISPLAYs Y (PIC 9(4)) twice, whose device form
      *> 14.9.11.4 GR1 leaves to the implementor; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CALC.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. TWICE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING N RETURNING R.
           COMPUTE R = N * 2
           GOBACK.
       END METHOD TWICE.
       END FACTORY.
       END CLASS CALC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CALC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(4) VALUE 21.
       01 Y PIC 9(4) VALUE 0.
       01 E PIC Z(3)9.
       01 A PIC X(6).
       PROCEDURE DIVISION.
           MOVE CALC :: "TWICE" (X) TO Y
           MOVE Y TO E
           DISPLAY E
           COMPUTE Y = CALC :: "TWICE" (X) + 1
           MOVE Y TO E
           DISPLAY E
           MOVE CALC :: "TWICE" (X) TO A
           DISPLAY "[" A "]"
           STOP RUN.
       END PROGRAM MAINP.
