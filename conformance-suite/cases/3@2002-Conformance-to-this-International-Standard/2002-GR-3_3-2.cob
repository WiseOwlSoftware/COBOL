      *>--- conformance-case
      *> id: 2002-GR-3_3-2
      *> rules: [2002-GR-3.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:3.3 GR2 (Conformance to this International Standard). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Run unit 'complies with the explicitly stated
      *> provisions ... with respect to the runtime behavior'; but
      *> DISPLAY B shows an unedited numeric item, whose device form is
      *> the implementor's; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONFRU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) VALUE 123.
       01 B PIC 9(3) VALUE 0.
       01 E PIC ZZ9.
       01 X PIC X(4) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 7 TO A GIVING B
           MOVE B TO E
           DISPLAY E
           MOVE "AB" TO X
           DISPLAY "[" X "]"
           STOP RUN.
