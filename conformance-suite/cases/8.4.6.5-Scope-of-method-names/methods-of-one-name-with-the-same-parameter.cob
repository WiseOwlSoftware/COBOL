*>--- conformance-case
*> id: methods-of-one-name-with-the-same-parameter
*> rules: [SR-8.4.6.5-p2, 2014-SR-8.4.5.4-p2, 2002-SR-8.4.5.4-p2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: methods-of-one-name-with-the-same-parameter-control
*> source-format: free
*>---
*> §2023:8.4.6.5 p2: "The methods declared in an object class definition
*> shall have unique method resolution signatures within that object
*> class definition." §2014:8.4.5.4 p2 is the same rule, and
*> §2002:8.4.5.4 p2 asks for unique method-names. The two methods SHOW
*> have one name and one parameter each, of the same description; that
*> the parameters are called P and Q is no part of the signature
*> (§2023:9.3.5.3 item 6).
*> Fails if a compiler compares signatures only of methods without
*> parameters, or takes the names of the parameters into the signature.
IDENTIFICATION DIVISION.
CLASS-ID. SIGDUP INHERITS FROM BASE.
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
01 Q PIC X(4).
PROCEDURE DIVISION USING Q.
    DISPLAY "SECOND " Q.
END METHOD SHOW.
END OBJECT.
END CLASS SIGDUP.
IDENTIFICATION DIVISION.
PROGRAM-ID. SIGDUPM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS SIGDUP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE SIGDUP.
01 A PIC X(4) VALUE "ABCD".
PROCEDURE DIVISION.
MAIN-P.
    INVOKE SIGDUP "NEW" RETURNING O
    INVOKE O "SHOW" USING A
    STOP RUN.
END PROGRAM SIGDUPM.
