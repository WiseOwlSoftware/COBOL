      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-object
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-OO-ARG-OMITTED  (EC-PROGRAM-ARG-OMITTED at 2002) the
      *>     parameter reads as spaces.
      *> EC-OO-EXCEPTION  no exception object is raised.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A163H.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS D14A163HE
           CLASS D14A163HC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U OBJECT REFERENCE.
       01 W PIC 9(4) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE D14A163HC "OMI" USING OMITTED
           INVOKE D14A163HC "THROW"
           DISPLAY "OO-EXCEPTION GOES ON"
           STOP RUN.
       END PROGRAM D14A163H.
       IDENTIFICATION DIVISION.
       CLASS-ID. D14A163HE INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS D14A163HE.
       IDENTIFICATION DIVISION.
       CLASS-ID. D14A163HC INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS D14A163HE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. OMI.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 W PIC X(4) VALUE "WWWW".
       01 N PIC 9(4) VALUE 7.
       LINKAGE SECTION.
       01 A PIC X(4).
       PROCEDURE DIVISION USING OPTIONAL A.
           MOVE A TO W
           DISPLAY "OMITTED [" W "]".
       END METHOD OMI.
       METHOD-ID. THROW.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 E OBJECT REFERENCE D14A163HE.
       PROCEDURE DIVISION RAISING D14A163HE.
           INVOKE D14A163HE "NEW" RETURNING E
           GOBACK RAISING E.
       END METHOD THROW.
       END FACTORY.
       END CLASS D14A163HC.
