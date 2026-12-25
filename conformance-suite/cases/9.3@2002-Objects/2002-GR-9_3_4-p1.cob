      *>--- conformance-case
      *> id: 2002-GR-9_3_4-p1
      *> rules: [2002-GR-9.3.4-p1, 2014-GR-8.6.5-p5, 2014-GR-9.3.4-p1,
      *>    GR-9.3.4-p1, 2002-GR-8.6.5-p5, GR-8.6.6-p5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:9.3.4 p1 (Objects). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. RECCLS.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. FACT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 LS-N PIC 9(4).
       01 LS-SUB PIC 9(4).
       LINKAGE SECTION.
       01 LK-N PIC 9(4).
       01 LK-R PIC 9(4).
       PROCEDURE DIVISION USING LK-N RETURNING LK-R.
           IF LK-N <= 1
               MOVE 1 TO LK-R
           ELSE
               COMPUTE LS-N = LK-N - 1
               INVOKE SELF "FACT" USING LS-N RETURNING LS-SUB
               COMPUTE LK-R = LK-N * LS-SUB
           END-IF
           GOBACK.
       END METHOD FACT.
       END FACTORY.
       END CLASS RECCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS RECCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N PIC 9(4) VALUE 5.
       01 W-R PIC 9(4).
       01  W-R-E PIC ZZZ9.
       PROCEDURE DIVISION.
           INVOKE RECCLS "FACT" USING W-N RETURNING W-R
           MOVE W-R TO W-R-E
           DISPLAY W-R-E
           STOP RUN.
       END PROGRAM MAINP.
