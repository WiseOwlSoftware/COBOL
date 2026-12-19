      *>--- conformance-case
      *> id: 2002-SR-14_7_1_2_1-3
      *> rules: [2002-SR-14.7.1.2.1-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.1.2.1 SR3 (Elementary items). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Formal P and argument OBJ are both OBJECT REFERENCE CNT, the
      *> same class-name, which SR3 permits. But DISPLAY R shows an
      *> unedited numeric item, which breaks the portability rule; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CNT INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. BUMP.
       PROCEDURE DIVISION.
           ADD 1 TO N.
       END METHOD BUMP.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC 9.
       PROCEDURE DIVISION RETURNING V.
           MOVE N TO V.
       END METHOD GETN.
       END OBJECT.
       END CLASS CNT.
       IDENTIFICATION DIVISION.
       CLASS-ID. HLP INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS CNT.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. DOIT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE CNT.
       PROCEDURE DIVISION USING P.
           INVOKE P "BUMP".
       END METHOD DOIT.
       END FACTORY.
       END CLASS HLP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CNT
           CLASS HLP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE CNT.
       01 R PIC 9.
       01 RE PIC Z.
       PROCEDURE DIVISION.
           INVOKE CNT "NEW" RETURNING OBJ
           INVOKE OBJ "BUMP"
           INVOKE HLP "DOIT" USING OBJ
           INVOKE OBJ "GETN" RETURNING R
           MOVE R TO RE
           DISPLAY RE
           STOP RUN.
       END PROGRAM MAINP.
