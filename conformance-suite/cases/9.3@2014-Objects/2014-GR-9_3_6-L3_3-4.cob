      *>--- conformance-case
      *> id: 2014-GR-9_3_6-L3_3-4
      *> rules: [2014-GR-9.3.6-L3.3]
      *> accept: [2014]
      *> requires: [2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:9.3.6 GRL3.3 (Objects). An output test: the program must
      *> translate and run at 2014 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2014 repair-r2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-OO CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OMT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OMK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 T USAGE OBJECT REFERENCE OMK.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO.
       D2.
           DISPLAY "H=" FUNCTION EXCEPTION-STATUS
           RESUME NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M.
           INVOKE OMK "NEW" RETURNING T
           SET U TO T
           INVOKE U "OPT" USING OMITTED
           INVOKE U "REQ" USING OMITTED
           DISPLAY "END"
           STOP RUN.
       END PROGRAM OMT.
       IDENTIFICATION DIVISION.
       CLASS-ID. OMK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. OPT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X.
       PROCEDURE DIVISION USING OPTIONAL L.
           DISPLAY "OPT RUN".
       END METHOD OPT.
       METHOD-ID. REQ.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X.
       PROCEDURE DIVISION USING L.
           DISPLAY "REQ RUN".
       END METHOD REQ.
       END OBJECT.
       END CLASS OMK.
