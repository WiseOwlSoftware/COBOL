      *>--- conformance-case
      *> id: 2014-GR-9_3_9-p2
      *> rules: [2014-GR-9.3.9-p2, 2014-GR-8.6.3-p8]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:9.3.9 p2 (Objects). An output test: the program must
      *> translate and run at 2014 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2014 repair-r2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INH12.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS INHB
           CLASS INHS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 OBJECT REFERENCE INHB.
       01 S1 OBJECT REFERENCE INHS.
       01 S2 OBJECT REFERENCE INHS.
       PROCEDURE DIVISION.
           INVOKE INHB "New" RETURNING B1
           INVOKE INHS "New" RETURNING S1
           INVOKE S1 "BUMP"
           INVOKE INHS "New" RETURNING S2
           INVOKE S1 "SHOWB"
           INVOKE S2 "SHOWB"
           INVOKE B1 "SHOWB"
           INVOKE S1 "SHOWS"
           STOP RUN.
       END PROGRAM INH12.
       IDENTIFICATION DIVISION.
       CLASS-ID. INHB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) VALUE 10.
       PROCEDURE DIVISION.
       METHOD-ID. BUMP.
       PROCEDURE DIVISION.
           ADD 1 TO N.
       END METHOD BUMP.
       METHOD-ID. SHOWB.
       PROCEDURE DIVISION.
           DISPLAY "B=" N.
       END METHOD SHOWB.
       END OBJECT.
       END CLASS INHB.
       IDENTIFICATION DIVISION.
       CLASS-ID. INHS INHERITS FROM INHB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS INHB.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) VALUE 500.
       PROCEDURE DIVISION.
       METHOD-ID. SHOWS.
       PROCEDURE DIVISION.
           DISPLAY "S=" N.
       END METHOD SHOWS.
       END OBJECT.
       END CLASS INHS.
