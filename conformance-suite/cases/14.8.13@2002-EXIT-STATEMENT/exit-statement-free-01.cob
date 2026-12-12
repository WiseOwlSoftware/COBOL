*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: g2-exit-raising-active-class-factory
*> rules: [2002-SR-14.8.13.2-5]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
*> kb/Work PB5716 - §2002:14.8.13.2 SR5c: "If the data description entry of
*> identifier-1 specifies an ACTIVE-CLASS phrase, the class of the object
*> containing the EXIT statement or one of the superclasses of that class is
*> specified in the RAISING phrase of the procedure division header of the
*> source element containing this EXIT statement." Unlike a) and b), c) has no
*> FACTORY agreement. X is OBJECT REFERENCE ACTIVE-CLASS (no FACTORY), the
*> method header says RAISING FACTORY OF G2XAC: the class G2XAC is specified, so
*> the syntax rule is met and the program is accepted. §2002:14.5.12.1.4
*> (EXIT / GOBACK, item 1) then decides at run time: the raised object is not
*> "an object whose class is specified ... and the presence or absence of the
*> FACTORY phrase is the same", so "execution of the EXIT ... statement is as
*> if EXCEPTION EC-OO-EXCEPTION were specified in the RAISING phrase ...
*> instead of an exception object". The main program enables EC-OO-EXCEPTION
*> and its declarative reports the condition; RESUME AT NEXT STATEMENT
*> continues after the INVOKE.
*> EXPECTED (derived): BEFORE, CAUGHT=EC-OO-EXCEPTION, AFTER.
>>TURN EC-OO-EXCEPTION CHECKING ON
IDENTIFICATION DIVISION.
CLASS-ID. G2XAC INHERITS FROM BASE.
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
PROCEDURE DIVISION RAISING FACTORY OF G2XAC.
P1.
    SET X TO SELF.
    EXIT METHOD RAISING X.
END METHOD M1.
END OBJECT.
END CLASS G2XAC.
IDENTIFICATION DIVISION.
PROGRAM-ID. G2XACM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS G2XAC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B USAGE OBJECT REFERENCE G2XAC.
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
    INVOKE G2XAC "NEW" RETURNING B
    DISPLAY "BEFORE"
    INVOKE B "M1"
    DISPLAY "AFTER"
    STOP RUN.
END PROGRAM G2XACM.
