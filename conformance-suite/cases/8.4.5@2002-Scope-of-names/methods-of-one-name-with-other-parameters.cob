*>--- conformance-case
*> id: methods-of-one-name-with-other-parameters
*> rules: [2002-SR-8.4.5.4-p2]
*> flag: {kind: syntax, at: [2002]}
*> control: methods-of-one-name-with-other-parameters-control
*> source-format: free
*>---
*> §2002:8.4.5.4: "The methods declared in a class definition shall have unique method-names within that
*> class definition." The two methods SHOW have parameters of different descriptions. At 2014 that makes
*> them two methods, for the rule there is on the method resolution signature; at 2002 the name alone
*> counts.
*> Fails if a compiler applies the rule of 2014 at 2002.
IDENTIFICATION DIVISION.
CLASS-ID. MNDPAR INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. SHOW.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC X(4).
PROCEDURE DIVISION USING P.
    DISPLAY "FIRST " P.
END METHOD SHOW.
METHOD-ID. SHOW. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 Q PIC X(6).
PROCEDURE DIVISION USING Q.
    DISPLAY "SECOND " Q.
END METHOD SHOW.
END OBJECT.
END CLASS MNDPAR.
IDENTIFICATION DIVISION.
PROGRAM-ID. MNDPARM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS MNDPAR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE MNDPAR.
01 A PIC X(4) VALUE "ABCD".
PROCEDURE DIVISION.
MAIN-P.
    INVOKE MNDPAR "NEW" RETURNING O
    INVOKE O "SHOW" USING A
    STOP RUN.
END PROGRAM MNDPARM.
