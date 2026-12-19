      *>--- conformance-case
      *> id: 2002-SR-8_4_2_4_2-1-legal
      *> rules: [2002-SR-8.4.2.4.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.4.2 SR1 (Inline method invocation). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability rule: never DISPLAY an unedited numeric item. X and
      *> Y are PIC 9(4), so their device form is the implementor's
      *> (14.9.11.4 GR1). MOVE them to numeric-edited items first; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Calc.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Twice.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING N RETURNING R.
           COMPUTE R = N * 2
           GOBACK.
       END METHOD Twice.
       END FACTORY.
       END CLASS Calc.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MainProg.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Calc.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9(4) VALUE 21.
       01 X PIC 9(4) VALUE 0.
       01 Y PIC 9(4) VALUE 0.
       01 E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE Calc :: "Twice" (W) TO X
           MOVE X TO E
           DISPLAY E
           COMPUTE Y = Calc :: "Twice" (W) + 1
           MOVE Y TO E
           DISPLAY E
           STOP RUN.
       END PROGRAM MainProg.
