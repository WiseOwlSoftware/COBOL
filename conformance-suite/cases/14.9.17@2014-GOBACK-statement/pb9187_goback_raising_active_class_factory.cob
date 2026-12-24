*>--- conformance-case
*> id: pb9187_goback_raising_active_class_factory
*> rules: [2014-SR-14.9.17.2-4, 2014-GR-14.6.12.1.4-L2.1]
*> accept: [2014]
*> requires: [2014-A.4.11]
*> source-format: free
*>---
*> §2014:14.9.17.2 SR4c asks of an identifier-1 described with ACTIVE-CLASS that "the class of the object containing the
*> EXIT statement or one of the superclasses of that class is specified in the RAISING phrase of the procedure division
*> header". SR4a adds, for an object-class-name, that "the presence or absence of the FACTORY phrase is the same"; c) does
*> not. The header names P9187A, so the statement is legal. §2014:14.6.12.1.4 item 1 decides at run time: the FACTORY phrase
*> is in the header and not in the description of X, so "the execution of the EXIT or GOBACK statement is as if EXCEPTION
*> EC-OO-EXCEPTION were specified in the RAISING phrase of that statement instead of an exception object". The declarative of the activating program reports it and
*> resumes after the INVOKE. COBOL-2023 has the FACTORY agreement in its c): pb5716-goback-raising-active-class-factory.
>>TURN EC-OO-EXCEPTION CHECKING ON
IDENTIFICATION DIVISION.
CLASS-ID. P9187A INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. M1.
DATA DIVISION.
LOCAL-STORAGE SECTION.
01 X USAGE OBJECT REFERENCE ACTIVE-CLASS.
PROCEDURE DIVISION RAISING FACTORY OF P9187A.
P1.
    SET X TO SELF.
    GOBACK RAISING X.
END METHOD M1.
END OBJECT.
END CLASS P9187A.
IDENTIFICATION DIVISION.
PROGRAM-ID. P9187AM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS P9187A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B USAGE OBJECT REFERENCE P9187A.
PROCEDURE DIVISION.
DECLARATIVES.
D SECTION.
    USE AFTER EXCEPTION CONDITION EC-OO-EXCEPTION.
D-P.
    DISPLAY "CAUGHT=" FUNCTION EXCEPTION-STATUS.
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
M-P.
    INVOKE P9187A "NEW" RETURNING B
    DISPLAY "BEFORE"
    INVOKE B "M1"
    DISPLAY "AFTER"
    STOP RUN.
END PROGRAM P9187AM.
