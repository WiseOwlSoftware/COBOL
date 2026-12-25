      *>--- conformance-case
      *> id: 2002-GR-9_3_13-p4
      *> rules: [2002-GR-9.3.13-p4, 2014-FMT-12.3.7.1, 2002-FMT-12.2.7.1]
      *> accept: [2002, 2014]
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:9.3.13 p4 (Objects). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WRONG: INTERFACE-ID
      *> PIntf USING T: each parameter-name must be named by a
      *> class-specifier or interface-specifier in the interface's
      *> REPOSITORY paragraph (11.5.2 SR4); T is not; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Box INHERITS FROM Base.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Base.
       END CLASS Box.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PIntf USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GetName.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(5).
       PROCEDURE DIVISION RETURNING R.
       END METHOD GetName.
       END INTERFACE PIntf.
       IDENTIFICATION DIVISION.
       CLASS-ID. Impl INHERITS FROM Base.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Base
           CLASS Box
           INTERFACE PIntf
           INTERFACE IBox AS "IBOX" EXPANDS PIntf USING Box.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IBox.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GetName.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(5).
       PROCEDURE DIVISION RETURNING R.
           MOVE "IMPL1" TO R
           GOBACK.
       END METHOD GetName.
       END OBJECT.
       END CLASS Impl.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MainProg.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Box
           CLASS Impl
           INTERFACE PIntf
           INTERFACE IBox AS "IBOX" EXPANDS PIntf USING Box.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X USAGE OBJECT REFERENCE IBox.
       01 W PIC X(5).
       PROCEDURE DIVISION.
           INVOKE Impl "New" RETURNING X
           INVOKE X "GetName" RETURNING W
           DISPLAY W
           STOP RUN.
       END PROGRAM MainProg.
