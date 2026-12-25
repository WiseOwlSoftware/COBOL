      *>--- conformance-case
      *> id: suite23_raising_table_name_and_subclass
      *> rules: [GR-14.2.3-12]
      *> accept: {from: 2023}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:14.2.3 GR12: "Exception-names defined in Table 13,
      *> Exception-names and exception conditions and user-defined
      *> exception-names may be raised." EC-DATA-CONVERSION is a name of
      *> the table and stands in no RAISING phrase of a header.
      *> GR12: "an object of object-class-name-1 or from a subclass of
      *> object-class-name-1 may be raised": S23RTND is a subclass of the
      *> class the phrase names, S23RTNC. If only an object of the class
      *> itself could be raised, EC-OO-EXCEPTION would exist instead.
       >>TURN EC-DATA-CONVERSION EC-OO-EXCEPTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23RTNM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S23RTNC.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-CONVERSION.
       D1-P.
           DISPLAY "TABLE NAME RAISED".
       D2 SECTION.
           USE AFTER EXCEPTION OBJECT S23RTNC.
       D2-P.
           DISPLAY "SUBCLASS OBJECT RAISED".
       D3 SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-EXCEPTION.
       D3-P.
           DISPLAY "NOT ACCEPTED".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           CALL "S23RTNA"
           DISPLAY "AFTER THE FIRST"
           CALL "S23RTNB"
           DISPLAY "AFTER THE SECOND"
           STOP RUN.
       END PROGRAM S23RTNM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23RTNA.
       PROCEDURE DIVISION.
       SUB-P.
           GOBACK RAISING EXCEPTION EC-DATA-CONVERSION.
       END PROGRAM S23RTNA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23RTNB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S23RTNC
           CLASS S23RTND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE S23RTND.
       PROCEDURE DIVISION RAISING S23RTNC.
       SUB-P.
           INVOKE S23RTND "NEW" RETURNING O
           GOBACK RAISING O.
       END PROGRAM S23RTNB.
       IDENTIFICATION DIVISION.
       CLASS-ID. S23RTNC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS S23RTNC.
       IDENTIFICATION DIVISION.
       CLASS-ID. S23RTND INHERITS FROM S23RTNC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S23RTNC.
       END CLASS S23RTND.
