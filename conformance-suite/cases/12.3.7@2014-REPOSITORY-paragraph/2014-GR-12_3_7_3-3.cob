      *>--- conformance-case
      *> id: 2014-GR-12_3_7_3-3
      *> rules: [2014-GR-12.3.7.3-3, 2014-GR-9.3.12-p1,
      *>    2014-FMT-12.3.7.1]
      *> accept: [2014]
      *> requires: [2014-A.4.9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.7.3 GR3 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. S021NAMED.
       PROCEDURE DIVISION.
       METHOD-ID. TAG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
       END METHOD TAG.
       END INTERFACE S021NAMED.
       IDENTIFICATION DIVISION.
       CLASS-ID. S021ELEM INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE S021NAMED.
       OBJECT. IMPLEMENTS S021NAMED.
       PROCEDURE DIVISION.
       METHOD-ID. TAG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE "ELEM" TO R.
       END METHOD TAG.
       END OBJECT.
       END CLASS S021ELEM.
       IDENTIFICATION DIVISION.
       CLASS-ID. S021BOX INHERITS BASE USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE T.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 W PIC X(4).
       LINKAGE SECTION.
       01 X USAGE OBJECT REFERENCE T.
       PROCEDURE DIVISION USING X.
           INVOKE X "TAG" RETURNING W
           DISPLAY "SHOW:" W.
       END METHOD SHOW.
       END OBJECT.
       END CLASS S021BOX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S021ELEM
           CLASS S021BOX
           INTERFACE S021NAMED
           CLASS S021MYBOX EXPANDS S021BOX USING S021NAMED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E USAGE OBJECT REFERENCE S021ELEM.
       01 N USAGE OBJECT REFERENCE S021NAMED.
       01 B USAGE OBJECT REFERENCE S021MYBOX.
       PROCEDURE DIVISION.
           INVOKE S021ELEM "NEW" RETURNING E
           INVOKE S021MYBOX "NEW" RETURNING B
           SET N TO E
           INVOKE B "SHOW" USING N
           STOP RUN.
       END PROGRAM S021M.
