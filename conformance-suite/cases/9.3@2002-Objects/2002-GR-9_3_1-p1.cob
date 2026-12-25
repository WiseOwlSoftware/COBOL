      *>--- conformance-case
      *> id: 2002-GR-9_3_1-p1
      *> rules: [2002-GR-9.3.1-p1, 2014-GR-9.3.1-p1, 2014-GR-10.2-p2,
      *>    2014-SR-10.2-p3, 2002-GR-10.1-p2, 2002-SR-10.1-p3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:9.3.1 p1 (Objects). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CTR INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 VAL PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9.
       PROCEDURE DIVISION USING N.
           MOVE N TO VAL.
       END METHOD SETV.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           MOVE VAL TO R.
       END METHOD GETV.
       END OBJECT.
       END CLASS CTR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE CTR.
       01 B USAGE OBJECT REFERENCE CTR.
       01 X PIC 9.
       01  X-E PIC X.
       PROCEDURE DIVISION.
           INVOKE CTR "NEW" RETURNING A.
           INVOKE CTR "NEW" RETURNING B.
           MOVE 1 TO X.
           INVOKE A "SETV" USING X.
           MOVE 2 TO X.
           INVOKE B "SETV" USING X.
           INVOKE A "GETV" RETURNING X.
           MOVE X TO X-E
           DISPLAY X-E.
           INVOKE B "GETV" RETURNING X.
           MOVE X TO X-E
           DISPLAY X-E.
           GOBACK.
       END PROGRAM MAIN.
